import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import {
  ClubActor,
  DUPLICATE_KEY_ERROR_CODE,
} from '../club-access/club-access.service';
import { CoachPermission } from '../club-access/coach-permission.enum';
import { ClubPlayersService } from '../club-players/club-players.service';
import { ClubsService } from '../clubs/clubs.service';
import { CoachesService } from '../coaches/coaches.service';
import { profilePhotoUrl } from '../players/players.mapper';
import { PlayersService } from '../players/players.service';
import { UserRole } from '../users/schemas/user.schema';
import {
  CancelPaymentDto,
  RecordPaymentDto,
} from './dto/subscription-payment.dto';
import {
  toPaymentView,
  toSubscriptionView,
} from './player-subscriptions.mapper';
import { PlayerSubscriptionsService } from './player-subscriptions.service';
import {
  PaymentMethod,
  PlayerSubscription,
  PlayerSubscriptionDocument,
} from './schemas/player-subscription.schema';
import { ReceiptCounter } from './schemas/receipt-counter.schema';
import { statusFor, todayInAcademy } from './subscription-dates';

const oid = (id: string) => new Types.ObjectId(id);

/**
 * Money coming in against subscriptions. Each payment lives inside its
 * subscription, so recording one and raising `paidMinor` is a single atomic
 * write: the total can never disagree with the payments behind it.
 */
@Injectable()
export class SubscriptionPaymentsService {
  constructor(
    @InjectModel(PlayerSubscription.name)
    private readonly subscriptionModel: Model<PlayerSubscription>,
    @InjectModel(ReceiptCounter.name)
    private readonly counterModel: Model<ReceiptCounter>,
    private readonly subscriptions: PlayerSubscriptionsService,
    private readonly clubPlayers: ClubPlayersService,
    private readonly players: PlayersService,
    private readonly clubs: ClubsService,
    private readonly coaches: CoachesService,
  ) {}

  /**
   * Who still owes, largest first, and — for the club account only — what
   * came in during [month]. A coach collects; the takings are the club's.
   */
  async overview(actor: ClubActor, month?: string) {
    const period = month ?? todayInAcademy().slice(0, 7);
    const [dues, collected, context] = await Promise.all([
      this.dues(actor),
      actor.actorRole === UserRole.CLUB
        ? this.collectedIn(actor.clubUserId, period)
        : null,
      this.contextFor(actor),
    ]);
    return { month: period, collected, dues, ...context };
  }

  private async dues(actor: ClubActor) {
    const roster = await this.clubPlayers.rosterUserIds(actor.clubUserId);
    if (roster.length === 0) return [];
    const unpaid = await this.subscriptionModel.find({
      clubUserId: oid(actor.clubUserId),
      playerUserId: { $in: roster.map(oid) },
      $expr: { $lt: ['$paidMinor', '$amountMinor'] },
    });
    const owing = [...new Set(unpaid.map((s) => s.playerUserId.toString()))];
    const mayContact = this.mayContact(actor);
    const [profiles, phones] = await Promise.all([
      owing.length ? this.players.findManyByUserIds(owing) : [],
      Promise.all(
        owing.map(async (id) =>
          mayContact
            ? this.subscriptions.whatsAppPhoneFor(actor.clubUserId, id)
            : null,
        ),
      ),
    ]);
    const profileOf = new Map(profiles.map((p) => [p.userId.toString(), p]));
    const phoneOf = new Map(owing.map((id, i) => [id, phones[i]]));
    const today = todayInAcademy();
    return unpaid
      .map((subscription) => {
        const playerUserId = subscription.playerUserId.toString();
        const profile = profileOf.get(playerUserId);
        return {
          subscriptionId: subscription._id.toString(),
          playerUserId,
          firstName: profile?.firstName,
          lastName: profile?.lastName,
          photoUrl: profile ? profilePhotoUrl(profile) : undefined,
          whatsAppPhone: phoneOf.get(playerUserId) ?? null,
          status: statusFor(subscription.endDate, today),
          endDate: subscription.endDate,
          remainingMinor: subscription.amountMinor - subscription.paidMinor,
        };
      })
      .sort((a, b) => b.remainingMinor - a.remainingMinor);
  }

  private async collectedIn(clubUserId: string, month: string) {
    // Every day of the month sorts between these two strings.
    const inMonth = { $gte: `${month}-01`, $lte: `${month}-31` };
    const rows = await this.subscriptionModel.aggregate<{
      _id: PaymentMethod;
      total: number;
    }>([
      { $match: { clubUserId: oid(clubUserId), 'payments.paidOn': inMonth } },
      { $unwind: '$payments' },
      {
        $match: {
          'payments.paidOn': inMonth,
          'payments.cancelledAt': { $exists: false },
        },
      },
      {
        $group: {
          _id: '$payments.method',
          total: { $sum: '$payments.amountMinor' },
        },
      },
    ]);
    const byMethod = Object.fromEntries(
      Object.values(PaymentMethod).map((method) => [
        method,
        rows.find((row) => row._id === method)?.total ?? 0,
      ]),
    ) as Record<PaymentMethod, number>;
    return {
      totalMinor: rows.reduce((sum, row) => sum + row.total, 0),
      byMethod,
    };
  }

  /**
   * What came in from [from] to [to] ('YYYY-MM', both included), by month.
   * Balances from before payments were recorded have no date, so they are
   * in none of them.
   */
  async takingsByMonth(clubUserId: string, from: string, to: string) {
    const inPeriod = { $gte: `${from}-01`, $lte: `${to}-31` };
    const rows = await this.subscriptionModel.aggregate<{
      _id: string;
      totalMinor: number;
      count: number;
    }>([
      { $match: { clubUserId: oid(clubUserId), 'payments.paidOn': inPeriod } },
      { $unwind: '$payments' },
      {
        $match: {
          'payments.paidOn': inPeriod,
          'payments.cancelledAt': { $exists: false },
        },
      },
      {
        $group: {
          _id: { $substrCP: ['$payments.paidOn', 0, 7] },
          totalMinor: { $sum: '$payments.amountMinor' },
          count: { $sum: 1 },
        },
      },
    ]);
    return new Map(
      rows.map(({ _id, totalMinor, count }) => [_id, { totalMinor, count }]),
    );
  }

  /** One player's periods and payments, as whoever collects sees them. */
  async player(actor: ClubActor, playerUserId: string) {
    const [detail, context] = await Promise.all([
      this.subscriptions.playerDetailForClub(actor.clubUserId, playerUserId),
      this.contextFor(actor),
    ]);
    return {
      ...detail,
      ...context,
      whatsAppPhone: this.mayContact(actor) ? detail.whatsAppPhone : null,
      history: detail.history.map(toSubscriptionView),
    };
  }

  async record(
    actor: ClubActor,
    subscriptionId: string,
    dto: RecordPaymentDto,
  ) {
    const subscription = await this.requireOwned(
      actor.clubUserId,
      subscriptionId,
    );
    const already = subscription.payments.find(
      (p) => p.requestId === dto.requestId,
    );
    if (already) return this.recorded(subscription, already._id);

    if (dto.paidOn > todayInAcademy()) {
      throw new BadRequestException('A payment cannot be dated in the future.');
    }
    // Checked before a receipt number is taken, so an honest mistake leaves
    // no gap in the sequence; the filter below is what enforces it.
    this.assertFits(subscription, dto.amountMinor);

    const paymentId = new Types.ObjectId();
    const payment = {
      _id: paymentId,
      amountMinor: dto.amountMinor,
      method: dto.method,
      paidOn: dto.paidOn,
      note: dto.note?.trim() || undefined,
      requestId: dto.requestId,
      receiptNumber: await this.nextReceiptNumber(actor.clubUserId),
      receivedByUserId: oid(actor.actorUserId),
      receivedByName: await this.nameOf(actor),
      createdAt: new Date(),
    };
    const updated = await this.subscriptionModel.findOneAndUpdate(
      {
        _id: subscription._id,
        'payments.requestId': { $ne: dto.requestId },
        $expr: {
          $lte: [{ $add: ['$paidMinor', dto.amountMinor] }, '$amountMinor'],
        },
      },
      { $push: { payments: payment }, $inc: { paidMinor: dto.amountMinor } },
      { new: true },
    );
    if (updated) return this.recorded(updated, paymentId);

    // Lost a race: to the same request sent twice, or to another payment.
    const now = await this.requireOwned(actor.clubUserId, subscriptionId);
    const twin = now.payments.find((p) => p.requestId === dto.requestId);
    if (twin) return this.recorded(now, twin._id);
    this.assertFits(now, dto.amountMinor);
    throw new BadRequestException(
      'This subscription just changed. Please try again.',
    );
  }

  /** Never deleted: the row stays, marked, and stops counting. */
  async cancel(
    actor: ClubActor,
    subscriptionId: string,
    paymentId: string,
    dto: CancelPaymentDto,
  ) {
    const subscription = await this.requireOwned(
      actor.clubUserId,
      subscriptionId,
    );
    const payment = subscription.payments.find(
      (p) => p._id.toString() === paymentId,
    );
    if (!payment) throw new NotFoundException('Payment not found.');

    const updated = await this.subscriptionModel.findOneAndUpdate(
      {
        _id: subscription._id,
        payments: {
          $elemMatch: { _id: payment._id, cancelledAt: { $exists: false } },
        },
      },
      {
        $set: {
          'payments.$.cancelledAt': new Date(),
          'payments.$.cancelReason': dto.reason,
        },
        $inc: { paidMinor: -payment.amountMinor },
      },
      { new: true },
    );
    if (!updated) {
      throw new BadRequestException('This payment was already cancelled.');
    }
    return this.recorded(updated, payment._id);
  }

  // ------------------------------------------------------------- helpers

  /** What a receipt is headed with, and who the next one will name. */
  private async contextFor(actor: ClubActor) {
    const [club, recordingAs] = await Promise.all([
      this.clubs.getOrCreateForUser(actor.clubUserId),
      this.nameOf(actor),
    ]);
    return {
      club: { name: club.name, logoUrl: club.logo?.secureUrl },
      recordingAs,
      canCancel: actor.actorRole === UserRole.CLUB,
    };
  }

  private recorded(
    subscription: PlayerSubscriptionDocument,
    paymentId: Types.ObjectId,
  ) {
    const payment = subscription.payments.find((p) => p._id.equals(paymentId))!;
    return {
      subscription: toSubscriptionView(subscription),
      payment: toPaymentView(payment),
    };
  }

  private assertFits(
    subscription: PlayerSubscriptionDocument,
    amountMinor: number,
  ): void {
    if (subscription.paidMinor + amountMinor > subscription.amountMinor) {
      throw new BadRequestException(
        'The payment is more than what is left to pay.',
      );
    }
  }

  private async nextReceiptNumber(clubUserId: string): Promise<number> {
    const next = () =>
      this.counterModel.findOneAndUpdate(
        { _id: oid(clubUserId) },
        { $inc: { seq: 1 } },
        { new: true, upsert: true },
      );
    try {
      return (await next())!.seq;
    } catch (error) {
      // Two first-ever receipts: the loser's upsert finds the row now.
      if ((error as { code?: number }).code !== DUPLICATE_KEY_ERROR_CODE) {
        throw error;
      }
      return (await next())!.seq;
    }
  }

  private async nameOf(actor: ClubActor): Promise<string | undefined> {
    if (actor.actorRole === UserRole.CLUB) {
      return (await this.clubs.getOrCreateForUser(actor.clubUserId)).name;
    }
    const coach = await this.coaches.getOrCreateForUser(actor.actorUserId);
    return (
      [coach.firstName, coach.lastName].filter(Boolean).join(' ').trim() ||
      undefined
    );
  }

  private mayContact(actor: ClubActor): boolean {
    return actor.permissions.includes(CoachPermission.VIEW_PLAYER_CONTACTS);
  }

  private async requireOwned(
    clubUserId: string,
    id: string,
  ): Promise<PlayerSubscriptionDocument> {
    const subscription = Types.ObjectId.isValid(id)
      ? await this.subscriptionModel.findOne({
          _id: oid(id),
          clubUserId: oid(clubUserId),
        })
      : null;
    if (!subscription) throw new NotFoundException('Subscription not found.');
    return subscription;
  }
}
