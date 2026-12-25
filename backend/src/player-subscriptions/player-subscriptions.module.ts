import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { ClubAccessModule } from '../club-access/club-access.module';
import { ClubPlayersModule } from '../club-players/club-players.module';
import { ClubsModule } from '../clubs/clubs.module';
import { CoachesModule } from '../coaches/coaches.module';
import { NotificationsModule } from '../notifications/notifications.module';
import { PlayersModule } from '../players/players.module';
import { UsersModule } from '../users/users.module';
import {
  ClubSubscriptionsController,
  MySubscriptionController,
} from './player-subscriptions.controller';
import { PlayerSubscriptionsScheduler } from './player-subscriptions.scheduler';
import { PlayerSubscriptionsService } from './player-subscriptions.service';
import {
  PlayerSubscription,
  PlayerSubscriptionSchema,
} from './schemas/player-subscription.schema';
import {
  ReceiptCounter,
  ReceiptCounterSchema,
} from './schemas/receipt-counter.schema';
import { SubscriptionPaymentsController } from './subscription-payments.controller';
import { SubscriptionPaymentsService } from './subscription-payments.service';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: PlayerSubscription.name, schema: PlayerSubscriptionSchema },
      { name: ReceiptCounter.name, schema: ReceiptCounterSchema },
    ]),
    ClubAccessModule,
    ClubPlayersModule,
    ClubsModule,
    CoachesModule,
    PlayersModule,
    UsersModule,
    NotificationsModule,
  ],
  controllers: [
    ClubSubscriptionsController,
    MySubscriptionController,
    SubscriptionPaymentsController,
  ],
  providers: [
    PlayerSubscriptionsService,
    PlayerSubscriptionsScheduler,
    SubscriptionPaymentsService,
  ],
  exports: [SubscriptionPaymentsService],
})
export class PlayerSubscriptionsModule {}
