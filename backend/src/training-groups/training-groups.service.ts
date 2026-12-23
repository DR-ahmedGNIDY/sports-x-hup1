import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import {
  AttendanceStatus,
  CalendarEvent,
  CalendarEventDocument,
  CalendarEventRecurrence,
  CalendarEventType,
} from '../calendar-events/schemas/calendar-event.schema';
import {
  ClubAccessService,
  ClubActor,
} from '../club-access/club-access.service';
import { CoachPermission } from '../club-access/coach-permission.enum';
import { ClubPlayersService } from '../club-players/club-players.service';
import { ClubsService } from '../clubs/clubs.service';
import { CoachesService } from '../coaches/coaches.service';
import { toWhatsAppNumber } from '../common/whatsapp-number';
import { NotificationsService } from '../notifications/notifications.service';
import {
  NotificationActorRole,
  NotificationEntityType,
  NotificationType,
} from '../notifications/schemas/notification.schema';
import {
  addDays,
  todayInAcademy,
} from '../player-subscriptions/subscription-dates';
import { profilePhotoUrl } from '../players/players.mapper';
import { PlayersService } from '../players/players.service';
import { PlayerProfileDocument } from '../players/schemas/player-profile.schema';
import { UsersService } from '../users/users.service';
import {
  absenceStreak,
  AttendanceTally,
  FOLLOW_UP_ABSENCES,
  tally,
} from './attendance-stats';
import {
  RecordAttendanceDto,
  TrainingSlotDto,
  UpsertTrainingGroupDto,
} from './dto/training-group.dto';
import {
  TrainingGroup,
  TrainingGroupDocument,
  TrainingSlot,
} from './schemas/training-group.schema';

const DUPLICATE_KEY_ERROR_CODE = 11000;

/** How far ahead a group's sessions exist on the calendar. */
export const SESSIONS_AHEAD_DAYS = 90;

/** Sessions looked back over to find a run of absences. */
const STREAK_LOOKBACK_SESSIONS = 20;

/** Recording an older session than this is catching up, not news. */
const ANNOUNCE_WITHIN_DAYS = 2;

// ObjectId props resolve to Mixed paths here, so Mongoose casts nothing:
// every filter below has to pass real ObjectIds.
const oid = (id: string) => new Types.ObjectId(id);
const dayOf = (date: string) => new Date(`${date}T00:00:00Z`);
const dateString = (date: Date) => date.toISOString().slice(0, 10);

export interface PersonView {
  userId: string;
  name: string;
  photoUrl?: string;
}

export interface PlayerView extends PersonView {
  position?: string;
  birthYear?: number;
}

function fullName(p: { firstName?: string; lastName?: string }): string {
  return [p.firstName, p.lastName].filter(Boolean).join(' ').trim();
}

function toPlayerView(profile: PlayerProfileDocument): PlayerView {
  return {
    userId: profile.userId.toString(),
    name: fullName(profile),
    photoUrl: profilePhotoUrl(profile),
    position: profile.position ?? undefined,
    birthYear: profile.dateOfBirth?.getUTCFullYear(),
  };
}

@Injectable()
export class TrainingGroupsService {
  private readonly logger = new Logger(TrainingGroupsService.name);

  constructor(
    @InjectModel(TrainingGroup.name)
    private readonly groupModel: Model<TrainingGroup>,
    @InjectModel(CalendarEvent.name)
    private readonly eventModel: Model<CalendarEvent>,
    private readonly access: ClubAccessService,
    private readonly clubPlayers: ClubPlayersService,
    private readonly players: PlayersService,
    private readonly coaches: CoachesService,
    private readonly clubs: ClubsService,
    private readonly users: UsersService,
    private readonly notifications: NotificationsService,
  ) {}

  // ------------------------------------------------------------- reading

  async list(actor: ClubActor) {
    const filter: Record<string, unknown> = {
      clubUserId: oid(actor.clubUserId),
    };
    if (!this.managesAll(actor)) filter.coachUserIds = oid(actor.actorUserId);
    const groups = await this.groupModel.find(filter).sort({ name: 1 });
    if (groups.length === 0) return { items: [], todaySessions: [] };

    const today = todayInAcademy();
    const ids = groups.map((g) => g._id);
    const [roster, coaches, recorded, todays] = await Promise.all([
      this.clubPlayers.rosterUserIds(actor.clubUserId),
      this.activeCoaches(actor.clubUserId),
      this.eventModel.find({
        groupId: { $in: ids },
        date: this.monthRange(today.slice(0, 7)),
        attendanceRecordedAt: { $exists: true },
      }),
      this.eventModel
        .find({ groupId: { $in: ids }, date: dayOf(today) })
        .sort({ startTime: 1 }),
    ]);
    const onRoster = new Set(roster);

    return {
      items: groups.map((group) => {
        const members = this.memberIds(group, onRoster);
        const statuses = recorded
          .filter((e) => String(e.groupId) === group._id.toString())
          .flatMap((e) => e.attendance.map((a) => a.status));
        return {
          ...this.summary(group, coaches),
          playersCount: members.length,
          monthRate: tally(statuses).rate,
        };
      }),
      todaySessions: todays.map((e) => this.sessionView(e)),
    };
  }

  async options(clubUserId: string) {
    const [players, coaches] = await Promise.all([
      this.clubPlayers
        .rosterUserIds(clubUserId)
        .then((ids) => this.playerViews(ids)),
      this.activeCoaches(clubUserId),
    ]);
    return { players, coaches: [...coaches.values()] };
  }

  async detail(actor: ClubActor, id: string) {
    const group = await this.requireVisible(actor, id);
    const today = todayInAcademy();
    const [members, coaches, sessions, next] = await Promise.all([
      this.members(group),
      this.activeCoaches(actor.clubUserId),
      this.eventModel
        .find({ groupId: group._id, date: { $lte: dayOf(today) } })
        .sort({ date: -1, startTime: -1 })
        .limit(12),
      this.eventModel
        .findOne({ groupId: group._id, date: { $gt: dayOf(today) } })
        .sort({ date: 1, startTime: 1 }),
    ]);
    return {
      ...this.summary(group, coaches),
      playersCount: members.length,
      players: members,
      // Newest first, today's included: what attendance can be taken for.
      sessions: sessions.map((e) => this.sessionView(e)),
      nextSession: next ? this.sessionView(next) : null,
      canManage: this.managesAll(actor),
    };
  }

  // ------------------------------------------------------------- writing

  async create(actor: ClubActor, dto: UpsertTrainingGroupDto) {
    const slots = this.validSlots(dto.slots);
    const [playerUserIds, coachUserIds] = await Promise.all([
      this.validPlayers(actor.clubUserId, dto.playerUserIds),
      this.validCoaches(actor.clubUserId, dto.coachUserIds),
    ]);
    const group = await this.groupModel.create({
      clubUserId: oid(actor.clubUserId),
      name: dto.name.trim(),
      location: dto.location.trim(),
      slots,
      playerUserIds,
      coachUserIds,
    });
    await this.extendSessions(group);
    return this.detail(actor, group._id.toString());
  }

  async update(actor: ClubActor, id: string, dto: UpsertTrainingGroupDto) {
    const group = await this.requireVisible(actor, id);
    const slots = this.validSlots(dto.slots);
    const [playerUserIds, coachUserIds] = await Promise.all([
      this.validPlayers(actor.clubUserId, dto.playerUserIds),
      this.validCoaches(actor.clubUserId, dto.coachUserIds),
    ]);
    group.playerUserIds = playerUserIds;
    group.coachUserIds = coachUserIds;
    group.name = dto.name.trim();
    group.location = dto.location.trim();

    const slotsChanged = slotsKey(slots) !== slotsKey(group.slots);
    if (slotsChanged) {
      group.slots = slots;
      group.sessionsUntil = undefined;
    }
    await group.save();

    if (slotsChanged) {
      // The old times go; anything attendance was taken for stays.
      await this.eventModel.deleteMany(this.upcoming(group));
      await this.extendSessions(group);
    }
    await this.refreshUpcoming(group);
    return this.detail(actor, id);
  }

  /** The past stays: sessions with attendance are the players' record. */
  async remove(actor: ClubActor, id: string): Promise<void> {
    const group = await this.requireVisible(actor, id);
    await this.groupModel.deleteOne({ _id: group._id });
    await this.eventModel.deleteMany(this.upcoming(group));
  }

  // ------------------------------------------------------------ sessions

  /** The nightly job. One bad group is a log line, not a skipped run. */
  async extendAllSessions(): Promise<void> {
    const groups = await this.groupModel.find();
    for (const group of groups) {
      try {
        await this.extendSessions(group);
        await this.refreshUpcoming(group);
      } catch {
        this.logger.error(
          `Failed to extend sessions of group ${group._id.toString()}.`,
        );
      }
    }
  }

  private async extendSessions(group: TrainingGroupDocument): Promise<void> {
    const today = todayInAcademy();
    const until = addDays(today, SESSIONS_AHEAD_DAYS);
    const resume = group.sessionsUntil
      ? addDays(group.sessionsUntil, 1)
      : today;
    const from = resume > today ? resume : today;
    if (from > until) return;

    const participants = await this.participants(group);
    const docs: Array<Record<string, unknown>> = [];
    for (let date = from; date <= until; date = addDays(date, 1)) {
      const weekday = dayOf(date).getUTCDay();
      for (const slot of group.slots.filter((s) => s.weekday === weekday)) {
        docs.push({
          clubUserId: group.clubUserId,
          type: CalendarEventType.TRAINING,
          groupId: group._id,
          groupName: group.name,
          date: dayOf(date),
          startTime: slot.startTime,
          endTime: slot.endTime,
          location: group.location,
          recurrence: CalendarEventRecurrence.NONE,
          participants,
          // The group is the roster, so nothing is left to confirm.
          confirmedAt: new Date(),
          matchStats: [],
          attendance: [],
        });
      }
    }
    if (docs.length) {
      try {
        await this.eventModel.insertMany(docs, { ordered: false });
      } catch (error) {
        // The unique index already holds that session (attendance was taken
        // before the times changed, or two runs overlapped).
        if ((error as { code?: number }).code !== DUPLICATE_KEY_ERROR_CODE) {
          throw error;
        }
      }
    }
    await this.groupModel.updateOne(
      { _id: group._id },
      { $set: { sessionsUntil: until } },
    );
    group.sessionsUntil = until;
  }

  /** Puts the group's current name, place and players on what is to come. */
  private async refreshUpcoming(group: TrainingGroupDocument): Promise<void> {
    await this.eventModel.updateMany(this.upcoming(group), {
      $set: {
        groupName: group.name,
        location: group.location,
        participants: await this.participants(group),
      },
    });
  }

  private upcoming(group: TrainingGroupDocument) {
    return {
      groupId: group._id,
      date: { $gte: dayOf(todayInAcademy()) },
      attendanceRecordedAt: { $exists: false },
    };
  }

  private async participants(group: TrainingGroupDocument) {
    const roster = await this.clubPlayers.rosterUserIds(
      group.clubUserId.toString(),
    );
    const ids = this.memberIds(group, new Set(roster));
    if (ids.length === 0) return [];
    const profiles = await this.players.findManyByUserIds(ids);
    return profiles.map((p) => ({
      playerId: p._id,
      position: p.position ?? undefined,
    }));
  }

  // ---------------------------------------------------------- attendance

  async sessionSheet(actor: ClubActor, eventId: string) {
    const { event, group } = await this.requireSession(actor, eventId);
    const members = await this.members(group);
    const marks = new Map(
      event.attendance.map((a) => [a.playerUserId.toString(), a.status]),
    );
    // Someone marked back then who has since changed group still belongs on
    // that day's sheet.
    const known = new Set(members.map((m) => m.userId));
    const former = await this.playerViews(
      [...marks.keys()].filter((userId) => !known.has(userId)),
    );
    return {
      ...this.sessionView(event),
      canRecord: dateString(event.date) <= todayInAcademy(),
      players: [...members, ...former].map((p) => ({
        ...p,
        status: marks.get(p.userId) ?? null,
      })),
    };
  }

  async recordAttendance(
    actor: ClubActor,
    eventId: string,
    dto: RecordAttendanceDto,
  ) {
    const { event, group } = await this.requireSession(actor, eventId);
    const today = todayInAcademy();
    if (dateString(event.date) > today) {
      throw new BadRequestException(
        'Attendance can only be recorded on or after the training day.',
      );
    }

    const before = new Map(
      event.attendance.map((a) => [a.playerUserId.toString(), a.status]),
    );
    const allowed = new Set([
      ...group.playerUserIds.map(String),
      ...before.keys(),
    ]);
    const entries = new Map(dto.entries.map((e) => [e.playerUserId, e.status]));
    if ([...entries.keys()].some((userId) => !allowed.has(userId))) {
      throw new BadRequestException('This player is not in this group.');
    }

    event.attendance = [...entries].map(([userId, status]) => ({
      playerUserId: oid(userId),
      status,
    }));
    event.attendanceRecordedAt = new Date();
    event.attendanceRecordedBy = oid(actor.actorUserId);
    await event.save();

    if (dateString(event.date) >= addDays(today, -ANNOUNCE_WITHIN_DAYS)) {
      const newlyAbsent = [...entries]
        .filter(
          ([userId, status]) =>
            status === AttendanceStatus.ABSENT &&
            before.get(userId) !== AttendanceStatus.ABSENT,
        )
        .map(([userId]) => userId);
      // Attendance is saved by now; failing to announce it is not a failure
      // to save it.
      try {
        await this.announceAbsences(group, event, newlyAbsent);
      } catch {
        this.logger.error('Failed to announce absences.');
      }
    }
    return this.sessionSheet(actor, eventId);
  }

  async report(actor: ClubActor, id: string, month?: string) {
    const group = await this.requireVisible(actor, id);
    const period = month ?? todayInAcademy().slice(0, 7);
    const [members, recorded, latest] = await Promise.all([
      this.members(group),
      this.eventModel.find({
        groupId: group._id,
        date: this.monthRange(period),
        attendanceRecordedAt: { $exists: true },
      }),
      this.latestRecorded(group._id),
    ]);

    const players = members.map((player) => {
      const statuses = recorded.flatMap((e) =>
        e.attendance
          .filter((a) => a.playerUserId.toString() === player.userId)
          .map((a) => a.status),
      );
      const streak = absenceStreak(statusesOf(latest, player.userId));
      return {
        ...player,
        ...tally(statuses),
        absenceStreak: streak,
        needsFollowUp: streak >= FOLLOW_UP_ABSENCES,
      };
    });
    // Only for the ones to chase, and only to someone who may see contacts.
    const mayContact = actor.permissions.includes(
      CoachPermission.VIEW_PLAYER_CONTACTS,
    );
    const withPhones = await Promise.all(
      players.map(async (player) => ({
        ...player,
        whatsAppPhone:
          player.needsFollowUp && mayContact
            ? await this.whatsAppPhone(actor.clubUserId, player.userId)
            : null,
      })),
    );
    // Best first; nobody's rate is worse than having none.
    withPhones.sort((a, b) => (b.rate ?? -1) - (a.rate ?? -1));

    return {
      month: period,
      sessionsRecorded: recorded.length,
      rate: tally(recorded.flatMap((e) => e.attendance.map((a) => a.status)))
        .rate,
      players: withPhones,
    };
  }

  private async whatsAppPhone(clubUserId: string, playerUserId: string) {
    const [profile, user, dialCode] = await Promise.all([
      this.players.getOrCreateForUser(playerUserId),
      this.users.findByIdOrThrow(playerUserId),
      this.clubPlayers.dialCodeFor(clubUserId, playerUserId),
    ]);
    return toWhatsAppNumber(
      profile.contact?.whatsapp || profile.contact?.phone || user.phone,
      dialCode,
    );
  }

  // -------------------------------------------------------------- player

  async mine(playerUserId: string, month?: string) {
    const today = todayInAcademy();
    const me = oid(playerUserId);
    const period = month ?? today.slice(0, 7);
    const profile = await this.players.getOrCreateForUser(playerUserId);
    const [recorded, next, groups] = await Promise.all([
      this.eventModel
        .find({
          'attendance.playerUserId': me,
          date: this.monthRange(period),
        })
        .sort({ date: -1, startTime: -1 }),
      this.eventModel
        .findOne({
          groupId: { $exists: true },
          'participants.playerId': profile._id,
          date: { $gte: dayOf(today) },
          attendanceRecordedAt: { $exists: false },
        })
        .sort({ date: 1, startTime: 1 }),
      this.groupModel.find({ playerUserIds: me }).sort({ name: 1 }),
    ]);
    const clubIds = new Set(
      await this.clubPlayers.clubIdsForPlayer(playerUserId),
    );
    // Only the player's own mark ever leaves here.
    const records = recorded.map((e) => ({
      ...this.sessionView(e),
      status: e.attendance.find((a) => a.playerUserId.equals(me))!.status,
    }));
    const totals: AttendanceTally = tally(records.map((r) => r.status));
    return {
      month: period,
      ...totals,
      records,
      nextSession: next ? this.sessionView(next) : null,
      groups: groups
        .filter((g) => clubIds.has(g.clubUserId.toString()))
        .map((g) => ({ id: g._id.toString(), name: g.name })),
    };
  }

  // ------------------------------------------------------- announcements

  private async announceAbsences(
    group: TrainingGroupDocument,
    event: CalendarEventDocument,
    playerUserIds: string[],
  ): Promise<void> {
    if (playerUserIds.length === 0) return;
    const clubUserId = group.clubUserId.toString();
    const [club, latest, profiles, coaches] = await Promise.all([
      this.clubs.getOrCreateForUser(clubUserId),
      this.latestRecorded(group._id),
      this.players.findManyByUserIds(playerUserIds),
      this.activeCoaches(clubUserId),
    ]);
    const params = {
      eventName: group.name,
      eventType: CalendarEventType.TRAINING,
      eventDate: dateString(event.date),
      trainingGroupId: group._id.toString(),
    };
    const staff = [
      clubUserId,
      ...group.coachUserIds.map(String).filter((id) => coaches.has(id)),
    ];

    for (const userId of playerUserIds) {
      await this.notifications.emit({
        userId,
        type: NotificationType.ATTENDANCE_ABSENT,
        entityType: NotificationEntityType.CALENDAR_EVENT,
        entityId: event._id,
        params: {
          ...params,
          actorRole: NotificationActorRole.CLUB,
          actorName: club.name,
        },
      });

      // Exactly at the threshold: once per run of absences, not one more
      // for every session it goes on.
      if (absenceStreak(statusesOf(latest, userId)) !== FOLLOW_UP_ABSENCES) {
        continue;
      }
      const profile = profiles.find((p) => p.userId.toString() === userId);
      for (const recipient of staff) {
        await this.notifications.emitFresh({
          userId: recipient,
          type: NotificationType.ATTENDANCE_STREAK,
          entityType: NotificationEntityType.TRAINING_GROUP,
          // The player, so two players of one group are two notifications.
          entityId: userId,
          params: {
            ...params,
            actorRole: NotificationActorRole.PLAYER,
            actorName: (profile && fullName(profile)) || undefined,
          },
        });
      }
    }
  }

  // ------------------------------------------------------------- helpers

  private managesAll(actor: ClubActor): boolean {
    return actor.permissions.includes(CoachPermission.MANAGE_GROUPS);
  }

  private async requireVisible(
    actor: ClubActor,
    id: string | Types.ObjectId,
  ): Promise<TrainingGroupDocument> {
    const group = Types.ObjectId.isValid(id)
      ? await this.groupModel.findOne({
          _id: oid(id.toString()),
          clubUserId: oid(actor.clubUserId),
        })
      : null;
    if (!group) throw new NotFoundException('Training group not found.');
    if (
      !this.managesAll(actor) &&
      !group.coachUserIds.some((c) => c.toString() === actor.actorUserId)
    ) {
      throw new ForbiddenException('You do not coach this group.');
    }
    return group;
  }

  private async requireSession(actor: ClubActor, eventId: string) {
    const event = Types.ObjectId.isValid(eventId)
      ? await this.eventModel.findOne({
          _id: oid(eventId),
          clubUserId: oid(actor.clubUserId),
        })
      : null;
    if (!event?.groupId) {
      throw new NotFoundException('Training session not found.');
    }
    return { event, group: await this.requireVisible(actor, event.groupId) };
  }

  private latestRecorded(groupId: Types.ObjectId) {
    return this.eventModel
      .find({ groupId, attendanceRecordedAt: { $exists: true } })
      .sort({ date: -1, startTime: -1 })
      .limit(STREAK_LOOKBACK_SESSIONS);
  }

  private memberIds(group: TrainingGroupDocument, roster: Set<string>) {
    return group.playerUserIds.map(String).filter((id) => roster.has(id));
  }

  private async members(group: TrainingGroupDocument): Promise<PlayerView[]> {
    const roster = await this.clubPlayers.rosterUserIds(
      group.clubUserId.toString(),
    );
    return this.playerViews(this.memberIds(group, new Set(roster)));
  }

  private async playerViews(userIds: string[]): Promise<PlayerView[]> {
    if (userIds.length === 0) return [];
    const profiles = await this.players.findManyByUserIds(userIds);
    return profiles
      .map(toPlayerView)
      .sort((a, b) => a.name.localeCompare(b.name, 'ar'));
  }

  private async activeCoaches(
    clubUserId: string,
  ): Promise<Map<string, PersonView>> {
    const memberships = await this.access.listActiveForClub(clubUserId);
    const ids = memberships.map((m) => m.coachUserId.toString());
    if (ids.length === 0) return new Map();
    const profiles = await this.coaches.findManyByUserIds(ids);
    const byUser = new Map(profiles.map((p) => [p.userId.toString(), p]));
    return new Map(
      ids.map((userId) => {
        const profile = byUser.get(userId);
        return [
          userId,
          {
            userId,
            name: profile ? fullName(profile) : '',
            photoUrl: profile?.profilePhoto?.secureUrl,
          },
        ];
      }),
    );
  }

  private async validPlayers(clubUserId: string, ids: string[]) {
    const roster = new Set(await this.clubPlayers.rosterUserIds(clubUserId));
    const unique = [...new Set(ids)];
    if (unique.some((id) => !roster.has(id))) {
      throw new BadRequestException('This player is not in your club.');
    }
    return unique.map(oid);
  }

  private async validCoaches(clubUserId: string, ids: string[]) {
    const staff = await this.activeCoaches(clubUserId);
    const unique = [...new Set(ids)];
    if (unique.some((id) => !staff.has(id))) {
      throw new BadRequestException('Coach not found on your staff.');
    }
    return unique.map(oid);
  }

  private validSlots(slots: TrainingSlotDto[]): TrainingSlot[] {
    if (slots.some((s) => s.endTime <= s.startTime)) {
      throw new BadRequestException('Training must end after it starts.');
    }
    const starts = slots.map((s) => `${s.weekday} ${s.startTime}`);
    if (new Set(starts).size !== starts.length) {
      throw new BadRequestException('The same training time is listed twice.');
    }
    return slots.map(({ weekday, startTime, endTime }) => ({
      weekday,
      startTime,
      endTime,
    }));
  }

  private monthRange(month: string) {
    const [year, m] = month.split('-').map(Number);
    return {
      $gte: new Date(Date.UTC(year, m - 1, 1)),
      $lt: new Date(Date.UTC(year, m, 1)),
    };
  }

  private summary(
    group: TrainingGroupDocument,
    coaches: Map<string, PersonView>,
  ) {
    return {
      id: group._id.toString(),
      name: group.name,
      location: group.location,
      slots: group.slots.map(({ weekday, startTime, endTime }) => ({
        weekday,
        startTime,
        endTime,
      })),
      coaches: group.coachUserIds
        .map((id) => coaches.get(id.toString()))
        .filter((c): c is PersonView => c !== undefined),
    };
  }

  private sessionView(event: CalendarEventDocument) {
    return {
      eventId: event._id.toString(),
      groupId: event.groupId!.toString(),
      groupName: event.groupName ?? '',
      date: dateString(event.date),
      startTime: event.startTime,
      endTime: event.endTime,
      location: event.location,
      recorded: Boolean(event.attendanceRecordedAt),
    };
  }
}

function slotsKey(slots: TrainingSlot[]): string {
  return slots
    .map((s) => `${s.weekday} ${s.startTime} ${s.endTime}`)
    .sort()
    .join('|');
}

/** One player's marks over [events], in the same order. */
function statusesOf(events: CalendarEventDocument[], userId: string) {
  return events.map(
    (e) =>
      e.attendance.find((a) => a.playerUserId.toString() === userId)?.status,
  );
}
