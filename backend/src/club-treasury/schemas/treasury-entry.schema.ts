import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { HydratedDocument, Types } from 'mongoose';
import { PaymentMethod } from '../../player-subscriptions/schemas/player-subscription.schema';

export enum TreasuryKind {
  EXPENSE = 'EXPENSE',
  INCOME = 'INCOME',
}

export enum TreasuryCategory {
  RENT = 'RENT',
  SALARIES = 'SALARIES',
  KIT = 'KIT',
  REFEREES = 'REFEREES',
  TRANSPORT = 'TRANSPORT',
  SPONSORSHIP = 'SPONSORSHIP',
  KIT_SALES = 'KIT_SALES',
  TOURNAMENTS = 'TOURNAMENTS',
  DONATIONS = 'DONATIONS',
  OTHER = 'OTHER',
}

export const CATEGORIES_OF: Record<TreasuryKind, TreasuryCategory[]> = {
  [TreasuryKind.EXPENSE]: [
    TreasuryCategory.RENT,
    TreasuryCategory.SALARIES,
    TreasuryCategory.KIT,
    TreasuryCategory.REFEREES,
    TreasuryCategory.TRANSPORT,
    TreasuryCategory.OTHER,
  ],
  [TreasuryKind.INCOME]: [
    TreasuryCategory.SPONSORSHIP,
    TreasuryCategory.KIT_SALES,
    TreasuryCategory.TOURNAMENTS,
    TreasuryCategory.DONATIONS,
    TreasuryCategory.OTHER,
  ],
};

export type TreasuryEntryDocument = HydratedDocument<TreasuryEntry>;

// Money in or out of a club, other than subscriptions — those are counted
// from their own payments and never copied here. Like a payment, an entry is
// never edited or removed: a mistake is cancelled and stops counting.
@Schema({ timestamps: true, collection: 'club_treasury_entries' })
export class TreasuryEntry {
  @Prop({ type: Types.ObjectId, required: true, ref: 'User' })
  clubUserId: Types.ObjectId;

  @Prop({ required: true, enum: TreasuryKind })
  kind: TreasuryKind;

  @Prop({ required: true, enum: TreasuryCategory })
  category: TreasuryCategory;

  /** Piastres, always positive; `kind` says which way it went. */
  @Prop({ required: true, min: 1 })
  amountMinor: number;

  @Prop({ required: true, enum: PaymentMethod })
  method: PaymentMethod;

  /** 'YYYY-MM-DD' in the academy's calendar. */
  @Prop({ required: true })
  date: string;

  @Prop({ trim: true, maxlength: 200 })
  note?: string;

  /** The app's own id for the attempt, so a retry records nothing twice. */
  @Prop({ required: true })
  requestId: string;

  @Prop()
  cancelledAt?: Date;

  @Prop({ trim: true, maxlength: 200 })
  cancelReason?: string;
}

export const TreasuryEntrySchema = SchemaFactory.createForClass(TreasuryEntry);

TreasuryEntrySchema.index({ clubUserId: 1, date: -1 });
TreasuryEntrySchema.index({ clubUserId: 1, requestId: 1 }, { unique: true });
