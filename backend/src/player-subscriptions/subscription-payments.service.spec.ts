import mongoose, { Connection, Model, Types } from 'mongoose';
import { ClubActor } from '../club-access/club-access.service';
import { CoachPermission } from '../club-access/coach-permission.enum';
import { UserRole } from '../users/schemas/user.schema';
import {
  toOwnSubscriptionViewOrNull,
  toSubscriptionView,
} from './player-subscriptions.mapper';
import { PlayerSubscriptionsService } from './player-subscriptions.service';
import {
  PaymentCancelReason,
  PaymentMethod,
  PlayerSubscription,
  PlayerSubscriptionSchema,
} from './schemas/player-subscription.schema';
import {
  ReceiptCounter,
  ReceiptCounterSchema,
} from './schemas/receipt-counter.schema';
import { addDays, todayInAcademy } from './subscription-dates';
import { SubscriptionPaymentsService } from './subscription-payments.service';

// The rules here live in the queries, so they run against a real MongoDB:
//   TEST_MONGODB_URI=mongodb://127.0.0.1:27099 npx jest subscription-payments
// Skipped without it. Local addresses only — this drops its database.
const uri = process.env.TEST_MONGODB_URI ?? '';
const local = /^mongodb:\/\/(127\.0\.0\.1|localhost)(:\d+)?\/?$/.test(uri);

const newId = () => new Types.ObjectId().toString();
const today = todayInAcademy();

(local ? describe : describe.skip)('SubscriptionPaymentsService', () => {
  const club = newId();
  const otherClub = newId();
  const coach = newId();
  const player = newId();
  const player2 = newId();

  const asClub = (id = club): ClubActor => ({
    clubUserId: id,
    actorUserId: id,
    actorRole: UserRole.CLUB,
    permissions: Object.values(CoachPermission),
  });
  const asCoach = (...extra: CoachPermission[]): ClubActor => ({
    clubUserId: club,
    actorUserId: coach,
    actorRole: UserRole.COACH,
    permissions: [
      CoachPermission.VIEW_SQUAD,
      CoachPermission.RECORD_PAYMENTS,
      ...extra,
    ],
  });

  let connection: Connection;
  let subs: Model<PlayerSubscription>;
  let counters: Model<ReceiptCounter>;
  let subscriptions: PlayerSubscriptionsService;
  let service: SubscriptionPaymentsService;
  let request = 0;

  beforeAll(async () => {
    connection = await mongoose
      .createConnection(uri, { dbName: `sxh_test_pay_${process.pid}` })
      .asPromise();
    subs = connection.model<PlayerSubscription>(
      PlayerSubscription.name,
      PlayerSubscriptionSchema,
    );
    counters = connection.model<ReceiptCounter>(
      ReceiptCounter.name,
      ReceiptCounterSchema,
    );
    const profile = (id: string) => ({
      userId: new Types.ObjectId(id),
      firstName: 'Omar',
      contact: { phone: '01001234567' },
    });
    const clubPlayers = {
      rosterUserIds: () => Promise.resolve([player, player2]),
      clubIdsForPlayer: () => Promise.resolve([club]),
      dialCodeFor: () => Promise.resolve('+20'),
    };
    const players = {
      findManyByUserIds: (ids: string[]) => Promise.resolve(ids.map(profile)),
      getOrCreateForUser: (id: string) => Promise.resolve(profile(id)),
    };
    const clubs = {
      getOrCreateForUser: () => Promise.resolve({ name: 'Zamalek Academy' }),
    };
    subscriptions = new PlayerSubscriptionsService(
      subs as never,
      clubPlayers as never,
      players as never,
      clubs as never,
      { findByIdOrThrow: () => Promise.resolve({}) } as never,
      {} as never,
    );
    service = new SubscriptionPaymentsService(
      subs as never,
      counters as never,
      subscriptions,
      clubPlayers as never,
      players as never,
      clubs as never,
      {
        getOrCreateForUser: () =>
          Promise.resolve({ firstName: 'Karim', lastName: 'Adel' }),
      } as never,
    );
  });

  afterAll(async () => {
    await connection.dropDatabase();
    await connection.close();
  });

  beforeEach(() => Promise.all([subs.deleteMany({}), counters.deleteMany({})]));

  async function subscription(over: Record<string, unknown> = {}) {
    const doc = await subs.create({
      clubUserId: new Types.ObjectId(club),
      playerUserId: new Types.ObjectId(player),
      plan: 'MONTHLY',
      startDate: today,
      endDate: addDays(today, 29),
      amountMinor: 50000,
      paidMinor: 0,
      ...over,
    });
    return doc._id.toString();
  }
  const payment = (amountMinor: number, over = {}) => ({
    amountMinor,
    method: PaymentMethod.CASH,
    paidOn: today,
    requestId: `request-id-${String(++request).padStart(8, '0')}`,
    ...over,
  });

  it('adds up payments and numbers their receipts from 1', async () => {
    const id = await subscription();
    const first = await service.record(asClub(), id, payment(20000));
    const second = await service.record(asClub(), id, payment(30000));

    expect(first.payment).toMatchObject({
      receiptNumber: 1,
      receivedByName: 'Zamalek Academy',
      cancelled: false,
    });
    expect(second.payment.receiptNumber).toBe(2);
    expect(second.subscription).toMatchObject({
      paidMinor: 50000,
      openingMinor: 0,
    });
    expect(second.subscription.payments).toHaveLength(2);
  });

  it('numbers each club on its own', async () => {
    const mine = await subscription();
    const theirs = await subscription({
      clubUserId: new Types.ObjectId(otherClub),
    });
    await service.record(asClub(), mine, payment(100));
    const { payment: p } = await service.record(
      asClub(otherClub),
      theirs,
      payment(100),
    );
    expect(p.receiptNumber).toBe(1);
  });

  it('refuses more than is left, without using up a number', async () => {
    const id = await subscription({ paidMinor: 40000 });
    await expect(service.record(asClub(), id, payment(10001))).rejects.toThrow(
      'The payment is more than what is left to pay.',
    );
    const ok = await service.record(asClub(), id, payment(10000));
    expect(ok.payment.receiptNumber).toBe(1);
  });

  it('refuses a payment dated in the future', async () => {
    const id = await subscription();
    await expect(
      service.record(asClub(), id, payment(100, { paidOn: addDays(today, 1) })),
    ).rejects.toThrow('A payment cannot be dated in the future.');
  });

  it('never goes over the price when payments arrive together', async () => {
    const id = await subscription();
    const results = await Promise.allSettled(
      Array.from({ length: 6 }, () =>
        service.record(asClub(), id, payment(20000)),
      ),
    );
    expect(results.filter((r) => r.status === 'fulfilled')).toHaveLength(2);
    const saved = await subs.findById(id);
    expect(saved!.paidMinor).toBe(40000);
    const numbers = saved!.payments.map((p) => p.receiptNumber);
    expect(new Set(numbers).size).toBe(2);
  });

  it('records a retried or doubled request once', async () => {
    const id = await subscription();
    const dto = payment(10000);
    const answers = await Promise.all([
      service.record(asClub(), id, dto),
      service.record(asClub(), id, dto),
    ]);
    const again = await service.record(asClub(), id, dto);
    expect(answers[0].payment.id).toBe(answers[1].payment.id);
    expect(again.payment.id).toBe(answers[0].payment.id);
    expect((await subs.findById(id))!.paidMinor).toBe(10000);
  });

  it('keeps a cancelled payment, out of the total, its number retired', async () => {
    const id = await subscription({ paidMinor: 5000 });
    const { payment: p } = await service.record(asClub(), id, payment(20000));
    const reason = { reason: PaymentCancelReason.WRONG_AMOUNT };
    const after = await service.cancel(asClub(), id, p.id, reason);

    expect(after.payment).toMatchObject({
      cancelled: true,
      cancelReason: 'WRONG_AMOUNT',
      receiptNumber: 1,
    });
    expect(after.subscription).toMatchObject({
      paidMinor: 5000,
      openingMinor: 5000,
    });
    await expect(service.cancel(asClub(), id, p.id, reason)).rejects.toThrow(
      'This payment was already cancelled.',
    );
    const next = await service.record(asClub(), id, payment(20000));
    expect(next.payment.receiptNumber).toBe(2);
  });

  it('cannot reach another club’s subscription', async () => {
    const id = await subscription();
    const { payment: p } = await service.record(asClub(), id, payment(100));
    await expect(
      service.record(asClub(otherClub), id, payment(100)),
    ).rejects.toThrow('Subscription not found.');
    await expect(
      service.cancel(asClub(otherClub), id, p.id, {
        reason: PaymentCancelReason.OTHER,
      }),
    ).rejects.toThrow('Subscription not found.');
  });

  it('treats an amount from before the ledger as an opening balance', async () => {
    const id = await subscription({ paidMinor: 20000 });
    // As stored before the field existed.
    await subs.collection.updateOne(
      { _id: new Types.ObjectId(id) },
      { $unset: { payments: '' } },
    );
    const { subscription: view } = await service.record(
      asClub(),
      id,
      payment(10000),
    );
    expect(view).toMatchObject({ paidMinor: 30000, openingMinor: 20000 });
    const { collected } = await service.overview(asClub());
    expect(collected!.totalMinor).toBe(10000);
  });

  it('sums the month by method, without cancelled or other months', async () => {
    const id = await subscription({ amountMinor: 100000 });
    await service.record(asClub(), id, payment(10000));
    await service.record(
      asClub(),
      id,
      payment(7000, { method: PaymentMethod.INSTAPAY }),
    );
    await service.record(asClub(), id, payment(3000, { paidOn: '2025-01-31' }));
    const { payment: wrong } = await service.record(asClub(), id, payment(500));
    await service.cancel(asClub(), id, wrong.id, {
      reason: PaymentCancelReason.DUPLICATE,
    });

    const now = await service.overview(asClub());
    expect(now.collected).toEqual({
      totalMinor: 17000,
      byMethod: {
        CASH: 10000,
        INSTAPAY: 7000,
        VODAFONE_CASH: 0,
        BANK_TRANSFER: 0,
      },
    });
    const january = await service.overview(asClub(), '2025-01');
    expect(january.collected!.totalMinor).toBe(3000);
  });

  it('lists who owes, largest first, leaving out the settled', async () => {
    await subscription({ paidMinor: 40000 });
    await subscription({ playerUserId: new Types.ObjectId(player2) });
    await subscription({ paidMinor: 50000 });
    const { dues } = await service.overview(asClub());
    expect(dues.map((d) => [d.playerUserId, d.remainingMinor])).toEqual([
      [player2, 50000],
      [player, 10000],
    ]);
    expect(dues[0].whatsAppPhone).toBe('201001234567');
  });

  it('lets a coach collect without the takings or, ungranted, the phones', async () => {
    const id = await subscription();
    const { payment: p } = await service.record(asCoach(), id, payment(100));
    expect(p.receivedByName).toBe('Karim Adel');

    const seen = await service.overview(asCoach());
    expect(seen.collected).toBeNull();
    expect(seen.dues[0].whatsAppPhone).toBeNull();
    expect((await service.player(asCoach(), player)).whatsAppPhone).toBeNull();
    const granted = asCoach(CoachPermission.VIEW_PLAYER_CONTACTS);
    expect((await service.overview(granted)).dues[0].whatsAppPhone).toBe(
      '201001234567',
    );
  });

  it('only lets payments move the total once there are any', async () => {
    const id = await subscription();
    await subscriptions.update(club, id, { paidMinor: 1000 });
    expect((await subs.findById(id))!.paidMinor).toBe(1000);

    await service.record(asClub(), id, payment(20000));
    // An older app sends the total it last saw along with every edit.
    await subscriptions.update(club, id, { paidMinor: 1000, notes: 'x' });
    expect((await subs.findById(id))!.paidMinor).toBe(21000);
    await expect(
      subscriptions.update(club, id, { amountMinor: 20000 }),
    ).rejects.toThrow();
  });

  it('will not delete a subscription that still holds payments', async () => {
    const id = await subscription();
    const { payment: p } = await service.record(asClub(), id, payment(100));
    await expect(subscriptions.remove(club, id)).rejects.toThrow(
      'Cancel the payments of this subscription before deleting it.',
    );
    await service.cancel(asClub(), id, p.id, {
      reason: PaymentCancelReason.REFUNDED,
    });
    await subscriptions.remove(club, id);
    expect(await subs.findById(id)).toBeNull();
  });

  it('keeps the club’s note on a payment from the player', async () => {
    const id = await subscription();
    await service.record(asClub(), id, payment(100, { note: 'private' }));
    const doc = (await subs.findById(id))!;
    expect(toSubscriptionView(doc).payments[0].note).toBe('private');
    expect(toOwnSubscriptionViewOrNull(doc)!.payments[0].note).toBeUndefined();
  });
});
