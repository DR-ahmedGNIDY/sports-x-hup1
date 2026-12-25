import mongoose, { Connection, Model, Types } from 'mongoose';
import {
  PaymentMethod,
  PlayerSubscription,
  PlayerSubscriptionSchema,
} from '../player-subscriptions/schemas/player-subscription.schema';
import {
  addDays,
  todayInAcademy,
} from '../player-subscriptions/subscription-dates';
import { SubscriptionPaymentsService } from '../player-subscriptions/subscription-payments.service';
import { ClubTreasuryService } from './club-treasury.service';
import {
  TreasuryCategory,
  TreasuryEntry,
  TreasuryEntrySchema,
  TreasuryKind,
} from './schemas/treasury-entry.schema';

// Runs against a real MongoDB, like subscription-payments.service.spec.ts:
//   TEST_MONGODB_URI=mongodb://127.0.0.1:27099 npx jest club-treasury
// Skipped without it. Local addresses only — this drops its database.
const uri = process.env.TEST_MONGODB_URI ?? '';
const local = /^mongodb:\/\/(127\.0\.0\.1|localhost)(:\d+)?\/?$/.test(uri);
const newId = () => new Types.ObjectId().toString();

(local ? describe : describe.skip)('ClubTreasuryService', () => {
  const club = newId();
  const otherClub = newId();
  let connection: Connection;
  let entries: Model<TreasuryEntry>;
  let subs: Model<PlayerSubscription>;
  let service: ClubTreasuryService;
  let request = 0;

  beforeAll(async () => {
    connection = await mongoose
      .createConnection(uri, { dbName: `sxh_test_cash_${process.pid}` })
      .asPromise();
    entries = connection.model<TreasuryEntry>(
      TreasuryEntry.name,
      TreasuryEntrySchema,
    );
    subs = connection.model<PlayerSubscription>(
      PlayerSubscription.name,
      PlayerSubscriptionSchema,
    );
    await entries.init();
    const none = {} as never;
    service = new ClubTreasuryService(
      entries as never,
      new SubscriptionPaymentsService(
        subs as never,
        none,
        none,
        none,
        none,
        none,
        none,
      ),
    );
  });
  afterAll(async () => {
    await connection.dropDatabase();
    await connection.close();
  });
  beforeEach(() => Promise.all([entries.deleteMany({}), subs.deleteMany({})]));

  const entry = (amountMinor: number, over = {}) => ({
    kind: TreasuryKind.EXPENSE,
    category: TreasuryCategory.RENT,
    amountMinor,
    method: PaymentMethod.CASH,
    date: '2026-03-10',
    requestId: `request-id-${String(++request).padStart(8, '0')}`,
    ...over,
  });
  const income = {
    kind: TreasuryKind.INCOME,
    category: TreasuryCategory.SPONSORSHIP,
  };
  const paid = (amountMinor: number, paidOn: string, over = {}) => ({
    _id: new Types.ObjectId(),
    amountMinor,
    paidOn,
    method: PaymentMethod.CASH,
    requestId: `request-id-${String(++request).padStart(8, '0')}`,
    receiptNumber: request,
    receivedByUserId: new Types.ObjectId(club),
    createdAt: new Date(),
    ...over,
  });
  const subscription = (payments: object[], clubUserId = club) =>
    subs.create({
      clubUserId: new Types.ObjectId(clubUserId),
      playerUserId: new Types.ObjectId(),
      plan: 'MONTHLY',
      startDate: '2026-03-01',
      endDate: '2026-03-31',
      amountMinor: 100000,
      // Includes an old balance, which must not count.
      paidMinor: 90000,
      payments,
    });

  it('nets subscription payments and entries for the month', async () => {
    await subscription([
      paid(20000, '2026-03-01'),
      paid(10000, '2026-03-31'),
      paid(5000, '2026-03-05', { cancelledAt: new Date() }),
      paid(7000, '2026-04-01'),
    ]);
    await subscription([paid(99900, '2026-03-02')], otherClub);
    await service.record(club, entry(15000));
    await service.record(club, entry(1000, { date: '2026-03-31' }));
    await service.record(club, entry(4000, { category: TreasuryCategory.KIT }));
    await service.record(club, entry(2500, income));
    await service.record(club, entry(8000, { date: '2026-02-28' }));
    await service.record(otherClub, entry(77700));

    const march = await service.month(club, '2026-03');
    expect(march).toMatchObject({
      incomeMinor: 32500,
      expenseMinor: 20000,
      netMinor: 12500,
      subscriptions: { totalMinor: 30000, count: 2 },
      expensesByCategory: [
        { category: 'RENT', totalMinor: 16000 },
        { category: 'KIT', totalMinor: 4000 },
      ],
    });
    expect(march.entries).toHaveLength(4);
    expect(march.entries[0].date).toBe('2026-03-31');

    const year = await service.year(club, '2026');
    expect(year.months.map((m) => [m.month, m.netMinor])).toEqual([
      ['2026-04', 7000],
      ['2026-03', 12500],
      ['2026-02', -8000],
    ]);
    expect(year).toMatchObject({
      incomeMinor: 39500,
      expenseMinor: 28000,
      netMinor: 11500,
    });
    expect((await service.year(club, '2025')).months).toEqual([]);
  });

  it('keeps a cancelled entry but stops counting it, once', async () => {
    const { id } = await service.record(club, entry(15000));
    await expect(
      service.cancel(otherClub, id, { reason: 'x' }),
    ).rejects.toThrow('Entry not found.');
    await expect(service.cancel(club, 'nope', { reason: 'x' })).rejects.toThrow(
      'Entry not found.',
    );
    await service.cancel(club, id, { reason: 'wrong amount' });
    const march = await service.month(club, '2026-03');
    expect(march).toMatchObject({ expenseMinor: 0, expensesByCategory: [] });
    expect(march.entries[0]).toMatchObject({
      cancelled: true,
      cancelReason: 'wrong amount',
    });
    expect((await service.year(club, '2026')).months).toEqual([]);
    await expect(service.cancel(club, id, { reason: 'x' })).rejects.toThrow(
      'already cancelled',
    );
  });

  it('records the same request once, even sent together', async () => {
    const dto = entry(15000);
    const saved = await Promise.all(
      [1, 2, 3].map(() => service.record(club, dto)),
    );
    expect(new Set(saved.map((s) => s.id)).size).toBe(1);
    expect((await service.record(club, dto)).id).toBe(saved[0].id);
    expect(await entries.countDocuments()).toBe(1);
    // Another club may happen on the same id.
    await service.record(otherClub, dto);
    expect(await entries.countDocuments()).toBe(2);
  });

  it('refuses a future date and a category of the other kind', async () => {
    await expect(
      service.record(club, entry(1, { date: addDays(todayInAcademy(), 1) })),
    ).rejects.toThrow('future');
    await expect(
      service.record(club, entry(1, { kind: TreasuryKind.INCOME })),
    ).rejects.toThrow('does not belong');
    expect(await entries.countDocuments()).toBe(0);
  });
});
