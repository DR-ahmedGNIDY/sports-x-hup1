import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { DUPLICATE_KEY_ERROR_CODE } from '../club-access/club-access.service';
import { todayInAcademy } from '../player-subscriptions/subscription-dates';
import { SubscriptionPaymentsService } from '../player-subscriptions/subscription-payments.service';
import { CancelEntryDto, RecordEntryDto } from './dto/treasury.dto';
import {
  CATEGORIES_OF,
  TreasuryCategory,
  TreasuryEntry,
  TreasuryEntryDocument,
  TreasuryKind,
} from './schemas/treasury-entry.schema';

const oid = (id: string) => new Types.ObjectId(id);

/** What a club took in and spent, month by month. */
@Injectable()
export class ClubTreasuryService {
  constructor(
    @InjectModel(TreasuryEntry.name)
    private readonly entryModel: Model<TreasuryEntry>,
    private readonly payments: SubscriptionPaymentsService,
  ) {}

  async month(clubUserId: string, month = todayInAcademy().slice(0, 7)) {
    const [entries, takings] = await Promise.all([
      this.entryModel
        .find({
          clubUserId: oid(clubUserId),
          date: { $gte: `${month}-01`, $lte: `${month}-31` },
        })
        .sort({ date: -1, _id: -1 }),
      this.payments.takingsByMonth(clubUserId, month, month),
    ]);
    const subscriptions = takings.get(month) ?? { totalMinor: 0, count: 0 };

    let incomeMinor = subscriptions.totalMinor;
    let expenseMinor = 0;
    const spentOn = new Map<TreasuryCategory, number>();
    for (const entry of entries) {
      if (entry.cancelledAt) continue;
      if (entry.kind === TreasuryKind.INCOME) {
        incomeMinor += entry.amountMinor;
      } else {
        expenseMinor += entry.amountMinor;
        spentOn.set(
          entry.category,
          (spentOn.get(entry.category) ?? 0) + entry.amountMinor,
        );
      }
    }
    return {
      month,
      incomeMinor,
      expenseMinor,
      netMinor: incomeMinor - expenseMinor,
      subscriptions,
      expensesByCategory: [...spentOn]
        .map(([category, totalMinor]) => ({ category, totalMinor }))
        .sort((a, b) => b.totalMinor - a.totalMinor),
      entries: entries.map((entry) => this.toView(entry)),
    };
  }

  /** The months of [year] in which money moved, latest first. */
  async year(clubUserId: string, year = todayInAcademy().slice(0, 4)) {
    const [rows, takings] = await Promise.all([
      this.entryModel.aggregate<{
        _id: { month: string; kind: TreasuryKind };
        total: number;
      }>([
        {
          $match: {
            clubUserId: oid(clubUserId),
            date: { $gte: `${year}-01-01`, $lte: `${year}-12-31` },
            cancelledAt: { $exists: false },
          },
        },
        {
          $group: {
            _id: { month: { $substrCP: ['$date', 0, 7] }, kind: '$kind' },
            total: { $sum: '$amountMinor' },
          },
        },
      ]),
      this.payments.takingsByMonth(clubUserId, `${year}-01`, `${year}-12`),
    ]);

    const months = new Map<
      string,
      { incomeMinor: number; expenseMinor: number }
    >();
    const of = (month: string) => {
      const found = months.get(month) ?? { incomeMinor: 0, expenseMinor: 0 };
      months.set(month, found);
      return found;
    };
    for (const [month, { totalMinor }] of takings) {
      of(month).incomeMinor += totalMinor;
    }
    for (const { _id, total } of rows) {
      const row = of(_id.month);
      if (_id.kind === TreasuryKind.INCOME) row.incomeMinor += total;
      else row.expenseMinor += total;
    }
    const list = [...months]
      .map(([month, sums]) => ({
        month,
        ...sums,
        netMinor: sums.incomeMinor - sums.expenseMinor,
      }))
      .sort((a, b) => b.month.localeCompare(a.month));
    const incomeMinor = list.reduce((sum, m) => sum + m.incomeMinor, 0);
    const expenseMinor = list.reduce((sum, m) => sum + m.expenseMinor, 0);
    return {
      year,
      incomeMinor,
      expenseMinor,
      netMinor: incomeMinor - expenseMinor,
      months: list,
    };
  }

  async record(clubUserId: string, dto: RecordEntryDto) {
    const same = { clubUserId: oid(clubUserId), requestId: dto.requestId };
    const already = await this.entryModel.findOne(same);
    if (already) return this.toView(already);

    if (!CATEGORIES_OF[dto.kind].includes(dto.category)) {
      throw new BadRequestException(
        'This category does not belong to this kind of entry.',
      );
    }
    if (dto.date > todayInAcademy()) {
      throw new BadRequestException('An entry cannot be dated in the future.');
    }
    try {
      const entry = await this.entryModel.create({
        ...same,
        kind: dto.kind,
        category: dto.category,
        amountMinor: dto.amountMinor,
        method: dto.method,
        date: dto.date,
        note: dto.note?.trim() || undefined,
      });
      return this.toView(entry);
    } catch (error) {
      if ((error as { code?: number }).code !== DUPLICATE_KEY_ERROR_CODE) {
        throw error;
      }
      // The same request twice at once: the other one saved it.
      const twin = await this.entryModel.findOne(same);
      if (!twin) throw error;
      return this.toView(twin);
    }
  }

  async cancel(clubUserId: string, id: string, dto: CancelEntryDto) {
    if (!Types.ObjectId.isValid(id)) throw this.notFound();
    const mine = { _id: oid(id), clubUserId: oid(clubUserId) };
    const updated = await this.entryModel.findOneAndUpdate(
      { ...mine, cancelledAt: { $exists: false } },
      { $set: { cancelledAt: new Date(), cancelReason: dto.reason } },
      { new: true },
    );
    if (updated) return this.toView(updated);
    if (!(await this.entryModel.exists(mine))) throw this.notFound();
    throw new BadRequestException('This entry was already cancelled.');
  }

  private notFound() {
    return new NotFoundException('Entry not found.');
  }

  private toView(entry: TreasuryEntryDocument) {
    return {
      id: entry._id.toString(),
      kind: entry.kind,
      category: entry.category,
      amountMinor: entry.amountMinor,
      method: entry.method,
      date: entry.date,
      note: entry.note,
      cancelled: entry.cancelledAt != null,
      cancelReason: entry.cancelReason,
    };
  }
}
