import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Types } from 'mongoose';

// The last receipt number each club handed out. The club's id is the _id, so
// two first payments arriving together cannot start two sequences.
@Schema({ collection: 'club_receipt_counters', versionKey: false })
export class ReceiptCounter {
  @Prop({ type: Types.ObjectId, required: true })
  _id: Types.ObjectId;

  @Prop({ required: true, default: 0 })
  seq: number;
}

export const ReceiptCounterSchema =
  SchemaFactory.createForClass(ReceiptCounter);
