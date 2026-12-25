import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { PlayerSubscriptionsModule } from '../player-subscriptions/player-subscriptions.module';
import { UsersModule } from '../users/users.module';
import { ClubTreasuryController } from './club-treasury.controller';
import { ClubTreasuryService } from './club-treasury.service';
import {
  TreasuryEntry,
  TreasuryEntrySchema,
} from './schemas/treasury-entry.schema';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: TreasuryEntry.name, schema: TreasuryEntrySchema },
    ]),
    PlayerSubscriptionsModule,
    UsersModule,
  ],
  controllers: [ClubTreasuryController],
  providers: [ClubTreasuryService],
})
export class ClubTreasuryModule {}
