import { Type } from 'class-transformer';
import {
  IsEnum,
  IsInt,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
  Min,
} from 'class-validator';
import {
  PaymentCancelReason,
  PaymentMethod,
} from '../schemas/player-subscription.schema';
import { DATE_PATTERN } from './upsert-subscription.dto';

export class RecordPaymentDto {
  @Type(() => Number)
  @IsInt()
  @Min(1)
  amountMinor: number;

  @IsEnum(PaymentMethod)
  method: PaymentMethod;

  @Matches(DATE_PATTERN, { message: 'paidOn must be YYYY-MM-DD.' })
  paidOn: string;

  @IsOptional()
  @IsString()
  @MaxLength(200)
  note?: string;

  /**
   * Made up by the app when the form opens. Sending the same one again — a
   * retry after a dropped connection — records nothing new.
   */
  @Matches(/^[A-Za-z0-9_-]{16,64}$/)
  requestId: string;
}

export class CancelPaymentDto {
  @IsEnum(PaymentCancelReason)
  reason: PaymentCancelReason;
}

export class PaymentsMonthDto {
  @IsOptional()
  @Matches(/^\d{4}-(0[1-9]|1[0-2])$/, { message: 'month must be YYYY-MM.' })
  month?: string;
}
