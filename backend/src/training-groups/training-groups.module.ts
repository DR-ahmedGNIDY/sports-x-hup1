import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import {
  CalendarEvent,
  CalendarEventSchema,
} from '../calendar-events/schemas/calendar-event.schema';
import { ClubAccessModule } from '../club-access/club-access.module';
import { ClubPlayersModule } from '../club-players/club-players.module';
import { ClubsModule } from '../clubs/clubs.module';
import { CoachesModule } from '../coaches/coaches.module';
import { NotificationsModule } from '../notifications/notifications.module';
import { PlayersModule } from '../players/players.module';
import { UsersModule } from '../users/users.module';
import {
  TrainingGroup,
  TrainingGroupSchema,
} from './schemas/training-group.schema';
import {
  MyAttendanceController,
  TrainingGroupsController,
} from './training-groups.controller';
import { TrainingGroupsScheduler } from './training-groups.scheduler';
import { TrainingGroupsService } from './training-groups.service';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: TrainingGroup.name, schema: TrainingGroupSchema },
      // A group's sessions are calendar events, so they appear on every
      // calendar that already exists.
      { name: CalendarEvent.name, schema: CalendarEventSchema },
    ]),
    ClubAccessModule,
    ClubPlayersModule,
    ClubsModule,
    CoachesModule,
    NotificationsModule,
    PlayersModule,
    UsersModule,
  ],
  controllers: [TrainingGroupsController, MyAttendanceController],
  providers: [TrainingGroupsService, TrainingGroupsScheduler],
})
export class TrainingGroupsModule {}
