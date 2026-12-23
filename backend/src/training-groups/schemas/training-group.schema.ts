import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { HydratedDocument, Types } from 'mongoose';

export type TrainingGroupDocument = HydratedDocument<TrainingGroup>;

/** One fixed weekly training time. */
@Schema({ _id: false, timestamps: false })
export class TrainingSlot {
  /** 0 = Sunday … 6 = Saturday, as in Date#getUTCDay. */
  @Prop({ required: true, min: 0, max: 6 })
  weekday: number;

  /** 'HH:mm'. */
  @Prop({ required: true })
  startTime: string;

  @Prop({ required: true })
  endTime: string;
}
export const TrainingSlotSchema = SchemaFactory.createForClass(TrainingSlot);

// A squad inside a club ("Under 12"): who trains, who coaches them, when.
// Its sessions are ordinary TRAINING calendar events carrying `groupId`,
// created ahead of time by TrainingGroupsService, and attendance is stored
// on those events.
@Schema({ timestamps: true, collection: 'training_groups' })
export class TrainingGroup {
  @Prop({ type: Types.ObjectId, required: true, ref: 'User', index: true })
  clubUserId: Types.ObjectId;

  @Prop({ required: true, trim: true, maxlength: 60 })
  name: string;

  @Prop({ required: true, trim: true, maxlength: 120 })
  location: string;

  @Prop({ type: [Types.ObjectId], default: [] })
  coachUserIds: Types.ObjectId[];

  // May hold someone who has since left the club: every read intersects it
  // with the current roster, so leaving needs no write here.
  @Prop({ type: [Types.ObjectId], default: [] })
  playerUserIds: Types.ObjectId[];

  @Prop({ type: [TrainingSlotSchema], default: [] })
  slots: TrainingSlot[];

  // 'YYYY-MM-DD'. Sessions up to and including this day already exist. The
  // daily job only ever adds days after it, so a session the club deleted
  // (a holiday) is never brought back.
  @Prop()
  sessionsUntil?: string;
}

export const TrainingGroupSchema = SchemaFactory.createForClass(TrainingGroup);
