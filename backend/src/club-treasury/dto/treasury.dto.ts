import { Transform, Type } from 'class-transformer';
import {
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  Matches,
  Max,
  MaxLength,
  Min,
} from 'class-validator';
import { DATE_PATTERN } from '../../player-subscriptions/dto/upsert-subscription.dto';
import { PaymentMethod } from '../../player-subscriptions/schemas/player-subscription.schema';
import {
  TreasuryCategory,
  TreasuryKind,
} from '../schemas/treasury-entry.schema';

export class RecordEntryDto {
  @IsEnum(TreasuryKind)
  kind: TreasuryKind;

  @IsEnum(TreasuryCategory)
  category: TreasuryCategory;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(100_000_000_000)
  amountMinor: number;

  @IsEnum(PaymentMethod)
  method: PaymentMethod;

  @Matches(DATE_PATTERN, { message: 'date must be YYYY-MM-DD.' })
  date: string;

  @IsOptional()
  @IsString()
  @MaxLength(200)
  note?: string;

  /** Made up by the app when the form opens; the same one records once. */
  @Matches(/^[A-Za-z0-9_-]{16,64}$/)
  requestId: string;
}

export class CancelEntryDto {
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim() : value,
  )
  @IsString()
  @IsNotEmpty()
  @MaxLength(200)
  reason: string;
}

export class TreasuryMonthDto {
  @IsOptional()
  @Matches(/^\d{4}-(0[1-9]|1[0-2])$/, { message: 'month must be YYYY-MM.' })
  month?: string;
}

export class TreasuryYearDto {
  @IsOptional()
  @Matches(/^\d{4}$/, { message: 'year must be YYYY.' })
  year?: string;
}
