import mongoose, { Connection, Model, Types } from 'mongoose';
import { toCalendarEventView } from '../calendar-events/calendar-events.mapper';
import {
  AttendanceStatus,
  CalendarEvent,
  CalendarEventSchema,
} from '../calendar-events/schemas/calendar-event.schema';
import { ClubActor } from '../club-access/club-access.service';
import { CoachPermission } from '../club-access/coach-permission.enum';
import {
  addDays,
  todayInAcademy,
} from '../player-subscriptions/subscription-dates';
import { UserRole } from '../users/schemas/user.schema';
import {
  TrainingGroup,
  TrainingGroupSchema,
} from './schemas/training-group.schema';
import {
  SESSIONS_AHEAD_DAYS,
  TrainingGroupsService,
} from './training-groups.service';

// The rules here live in the queries, so they run against a real MongoDB:
//   TEST_MONGODB_URI=mongodb://127.0.0.1:27099 npx jest training-groups
// Skipped without it. Local addresses only — this drops its database.
const uri = process.env.TEST_MONGODB_URI ?? '';
const local = /^mongodb:\/\/(127\.0\.0\.1|localhost)(:\d+)?\/?$/.test(uri);

const { PRESENT, ABSENT, LATE } = AttendanceStatus;
const newId = () => new Types.ObjectId().toString();

(local ? describe : describe.skip)('TrainingGroupsService', () => {
  const club = newId();
  const coach = newId();
  const otherCoach = newId();
  const p1 = newId();
  const p2 = newId();
  const profileIds = new Map([p1, p2].map((p) => [p, new Types.ObjectId()]));

  const asClub: ClubActor = {
    clubUserId: club,
    actorUserId: club,
    actorRole: UserRole.CLUB,
    permissions: Object.values(CoachPermission),
  };
  const asCoach = (id: string): ClubActor => ({
    clubUserId: club,
    actorUserId: id,
    actorRole: UserRole.COACH,
    permissions: [CoachPermission.VIEW_SQUAD],
  });

  let connection: Connection;
  let groups: Model<TrainingGroup>;
  let events: Model<CalendarEvent>;
  let roster: string[];
  let emit: jest.Mock;
  let emitFresh: jest.Mock;
  let service: TrainingGroupsService;

  const today = todayInAcademy();
  const everyDay = (startTime = '17:00', endTime = '18:30') =>
    [0, 1, 2, 3, 4, 5, 6].map((weekday) => ({ weekday, startTime, endTime }));
  const input = (over = {}) => ({
    name: 'U12',
    location: 'Main pitch',
    coachUserIds: [coach],
    playerUserIds: [p1, p2],
    slots: everyDay(),
    ...over,
  });

  beforeAll(async () => {
    connection = await mongoose
      .createConnection(uri, { dbName: `sxh_test_${process.pid}` })
      .asPromise();
    groups = connection.model<TrainingGroup>(
      TrainingGroup.name,
      TrainingGroupSchema,
    );
    events = connection.model<CalendarEvent>(
      CalendarEvent.name,
      CalendarEventSchema,
    );
    await events.syncIndexes();
  });

  afterAll(async () => {
    await connection.dropDatabase();
    await connection.close();
  });

  beforeEach(async () => {
    await Promise.all([groups.deleteMany({}), events.deleteMany({})]);
    roster = [p1, p2];
    emit = jest.fn();
    emitFresh = jest.fn();
    const profile = (userId: string) => ({
      _id: profileIds.get(userId),
      userId: new Types.ObjectId(userId),
      firstName: userId === p1 ? 'Adam' : 'Badr',
      contact: { phone: '01001234567' },
    });
    service = new TrainingGroupsService(
      groups as never,
      events as never,
      {
        listActiveForClub: () =>
          Promise.resolve(
            [coach, otherCoach].map((id) => ({
              coachUserId: new Types.ObjectId(id),
            })),
          ),
      } as never,
      {
        rosterUserIds: () => Promise.resolve(roster),
        clubIdsForPlayer: (id: string) =>
          Promise.resolve(roster.includes(id) ? [club] : []),
        dialCodeFor: () => Promise.resolve('+20'),
      } as never,
      {
        findManyByUserIds: (ids: string[]) => Promise.resolve(ids.map(profile)),
        getOrCreateForUser: (id: string) => Promise.resolve(profile(id)),
      } as never,
      { findManyByUserIds: () => Promise.resolve([]) } as never,
      { getOrCreateForUser: () => Promise.resolve({ name: 'Club' }) } as never,
      { findByIdOrThrow: () => Promise.resolve({}) } as never,
      { emit, emitFresh } as never,
    );
  });

  /** A session in the past, as the nightly job would have left it. */
  async function pastSession(groupId: string, daysAgo: number) {
    const event = await events.create({
      clubUserId: new Types.ObjectId(club),
      type: 'TRAINING',
      groupId: new Types.ObjectId(groupId),
      groupName: 'U12',
      date: new Date(`${addDays(today, -daysAgo)}T00:00:00Z`),
      startTime: '17:00',
      endTime: '18:30',
      location: 'Main pitch',
    });
    return event._id.toString();
  }
  const mark = (s1: AttendanceStatus, s2: AttendanceStatus) => ({
    entries: [
      { playerUserId: p1, status: s1 },
      { playerUserId: p2, status: s2 },
    ],
  });

  it('puts sessions on the calendar with the players on them', async () => {
    await service.create(asClub, input());
    const all = await events.find();
    expect(all).toHaveLength(SESSIONS_AHEAD_DAYS + 1);
    expect(all[0].participants.map((p) => String(p.playerId))).toEqual(
      [p1, p2].map((p) => String(profileIds.get(p))),
    );
  });

  it('never brings back a session the club deleted, nor adds one twice', async () => {
    await service.create(asClub, input());
    await events.deleteOne({
      date: new Date(`${addDays(today, 3)}T00:00:00Z`),
    });
    await service.extendAllSessions();
    expect(await events.countDocuments()).toBe(SESSIONS_AHEAD_DAYS);
  });

  it('tops up the calendar as days pass', async () => {
    await service.create(asClub, input());
    const until = addDays(today, SESSIONS_AHEAD_DAYS - 5);
    await events.deleteMany({ date: { $gt: new Date(`${until}T00:00:00Z`) } });
    await groups.updateMany({}, { $set: { sessionsUntil: until } });
    await service.extendAllSessions();
    expect(await events.countDocuments()).toBe(SESSIONS_AHEAD_DAYS + 1);
  });

  it('moves future sessions when the times change, keeping recorded ones', async () => {
    const group = await service.create(asClub, input());
    const [session] = group.sessions;
    await service.recordAttendance(
      asClub,
      session.eventId,
      mark(PRESENT, LATE),
    );
    await service.update(
      asClub,
      group.id,
      input({ name: 'U13', slots: everyDay('19:00', '20:00') }),
    );
    expect(await events.countDocuments({ startTime: '17:00' })).toBe(1);
    expect(await events.countDocuments({ startTime: '19:00' })).toBe(
      SESSIONS_AHEAD_DAYS + 1,
    );
    expect(await events.countDocuments({ groupName: 'U13' })).toBe(
      SESSIONS_AHEAD_DAYS + 1,
    );
  });

  it('keeps recorded sessions when a group is deleted', async () => {
    const group = await service.create(asClub, input());
    await service.recordAttendance(
      asClub,
      group.sessions[0].eventId,
      mark(PRESENT, ABSENT),
    );
    await service.remove(asClub, group.id);
    expect(await events.countDocuments()).toBe(1);
    const mine = await service.mine(p1);
    expect(mine.records).toHaveLength(1);
  });

  it('shows a coach only the groups they coach', async () => {
    const group = await service.create(asClub, input());
    expect((await service.list(asCoach(coach))).items).toHaveLength(1);
    expect((await service.list(asCoach(otherCoach))).items).toHaveLength(0);
    const { eventId } = group.sessions[0];
    await service.recordAttendance(
      asCoach(coach),
      eventId,
      mark(PRESENT, PRESENT),
    );
    await expect(
      service.recordAttendance(
        asCoach(otherCoach),
        eventId,
        mark(PRESENT, PRESENT),
      ),
    ).rejects.toThrow('You do not coach this group.');
  });

  it('hides a group from another club', async () => {
    const group = await service.create(asClub, input());
    const stranger = { ...asClub, clubUserId: newId() };
    await expect(service.detail(stranger, group.id)).rejects.toThrow(
      'Training group not found.',
    );
  });

  it('refuses the future, and players outside the group', async () => {
    const group = await service.create(asClub, input());
    await expect(
      service.recordAttendance(
        asClub,
        group.nextSession!.eventId,
        mark(PRESENT, PRESENT),
      ),
    ).rejects.toThrow('on or after the training day');
    await expect(
      service.recordAttendance(asClub, group.sessions[0].eventId, {
        entries: [{ playerUserId: newId(), status: PRESENT }],
      }),
    ).rejects.toThrow('not in this group');
  });

  it('refuses players and coaches who are not in the club', async () => {
    await expect(
      service.create(asClub, input({ playerUserIds: [newId()] })),
    ).rejects.toThrow('not in your club');
    await expect(
      service.create(asClub, input({ coachUserIds: [newId()] })),
    ).rejects.toThrow('not found on your staff');
  });

  it('tells the player each time, and the staff once at three in a row', async () => {
    const group = await service.create(asClub, input());
    await service.recordAttendance(
      asClub,
      await pastSession(group.id, 2),
      mark(ABSENT, PRESENT),
    );
    await service.recordAttendance(
      asClub,
      await pastSession(group.id, 1),
      mark(ABSENT, PRESENT),
    );
    expect(emitFresh).not.toHaveBeenCalled();

    const { eventId } = group.sessions[0];
    await service.recordAttendance(asClub, eventId, mark(ABSENT, PRESENT));
    expect(emit.mock.calls.map(([n]) => n.userId)).toEqual([p1, p1, p1]);
    expect(emitFresh.mock.calls.map(([n]) => n.userId)).toEqual([club, coach]);

    // Saving the same sheet again is not news.
    await service.recordAttendance(asClub, eventId, mark(ABSENT, PRESENT));
    expect(emit).toHaveBeenCalledTimes(3);
    expect(emitFresh).toHaveBeenCalledTimes(2);

    const report = await service.report(asClub, group.id);
    const adam = report.players.find((p) => p.userId === p1)!;
    expect(adam.needsFollowUp).toBe(true);
    expect(adam.absenceStreak).toBe(3);
    expect(adam.whatsAppPhone).toBe('201001234567');

    // A coach without the contacts permission sees who, not the number.
    const forCoach = await service.report(asCoach(coach), group.id);
    expect(
      forCoach.players.every((player) => player.whatsAppPhone === null),
    ).toBe(true);
  });

  it('gives a player their own marks and nobody else’s', async () => {
    const group = await service.create(asClub, input());
    const { eventId } = group.sessions[0];
    await service.recordAttendance(asClub, eventId, mark(LATE, ABSENT));
    const mine = await service.mine(p1);
    expect(mine.records.map((r) => r.status)).toEqual([LATE]);
    expect(mine.rate).toBe(100);
    expect(mine.nextSession?.date).toBe(addDays(today, 1));
    expect(JSON.stringify(mine)).not.toContain(p2);
    const event = await events.findById(eventId);
    expect(JSON.stringify(toCalendarEventView(event!))).not.toContain(ABSENT);
  });

  it('drops a player who left the club from the group and what is to come', async () => {
    const group = await service.create(asClub, input());
    roster = [p1];
    await service.extendAllSessions();
    expect((await service.detail(asClub, group.id)).playersCount).toBe(1);
    const next = await events.findById(group.nextSession!.eventId);
    expect(next!.participants).toHaveLength(1);
    expect((await service.mine(p2)).groups).toEqual([]);
  });
});
