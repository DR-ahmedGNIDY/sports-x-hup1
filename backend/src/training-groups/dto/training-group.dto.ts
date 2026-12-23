import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  IsEnum,
  IsInt,
  IsMongoId,
  IsNotEmpty,
  IsOptional,
  IsString,
  Matches,
  Max,
  MaxLength,
  Min,
  ValidateNested,
} from 'class-validator';
import { AttendanceStatus } from '../../calendar-events/schemas/calendar-event.schema';

const TIME_PATTERN = /^([01]\d|2[0-3]):([0-5]\d)$/;

export class TrainingSlotDto {
  @IsInt()
  @Min(0)
  @Max(6)
  weekday: number;

  @Matches(TIME_PATTERN, { message: 'startTime must be in HH:mm format.' })
  startTime: string;

  @Matches(TIME_PATTERN, { message: 'endTime must be in HH:mm format.' })
  endTime: string;
}

/** The whole group: an update replaces it, so both use this. */
export class UpsertTrainingGroupDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(60)
  name: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(120)
  location: string;

  @IsArray()
  @ArrayMaxSize(20)
  @IsMongoId({ each: true })
  coachUserIds: string[];

  @IsArray()
  @ArrayMaxSize(300)
  @IsMongoId({ each: true })
  playerUserIds: string[];

  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(14)
  @ValidateNested({ each: true })
  @Type(() => TrainingSlotDto)
  slots: TrainingSlotDto[];
}

export class AttendanceEntryDto {
  @IsMongoId()
  playerUserId: string;

  @IsEnum(AttendanceStatus)
  status: AttendanceStatus;
}

export class RecordAttendanceDto {
  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(400)
  @ValidateNested({ each: true })
  @Type(() => AttendanceEntryDto)
  entries: AttendanceEntryDto[];
}

export class AttendanceMonthDto {
  @IsOptional()
  @Matches(/^\d{4}-(0[1-9]|1[0-2])$/, {
    message: 'month must be in YYYY-MM format.',
  })
  month?: string;
}
