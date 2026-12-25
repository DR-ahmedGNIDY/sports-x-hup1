import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { MongooseModule } from '@nestjs/mongoose';
import { ThrottlerGuard, ThrottlerModule } from '@nestjs/throttler';
import { envValidationSchema } from './config/env.validation';
import { HealthModule } from './health/health.module';
import { AuthModule } from './auth/auth.module';
import { UsersModule } from './users/users.module';
import { SportsModule } from './sports/sports.module';
import { CountriesModule } from './countries/countries.module';
import { PlayersModule } from './players/players.module';
import { VideosModule } from './videos/videos.module';
import { ClubsModule } from './clubs/clubs.module';
import { SavedPlayersModule } from './saved-players/saved-players.module';
import { ClubPlayersModule } from './club-players/club-players.module';
import { InvitationsModule } from './invitations/invitations.module';
import { NotificationsModule } from './notifications/notifications.module';
import { AdminModule } from './admin/admin.module';
import { ContactModule } from './contact/contact.module';
import { PostsModule } from './posts/posts.module';
import { StoreModule } from './store/store.module';
import { CalendarEventsModule } from './calendar-events/calendar-events.module';
import { CoachesModule } from './coaches/coaches.module';
import { CoachInvitationsModule } from './coach-invitations/coach-invitations.module';
import { SiteSettingsModule } from './site-settings/site-settings.module';
import { ClubTreasuryModule } from './club-treasury/club-treasury.module';
import { PlayerSubscriptionsModule } from './player-subscriptions/player-subscriptions.module';
import { ScheduleModule } from '@nestjs/schedule';
import { TrainingGroupsModule } from './training-groups/training-groups.module';
import { TournamentsModule } from './tournaments/tournaments.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      validationSchema: envValidationSchema,
    }),
    MongooseModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        uri: config.get<string>('MONGODB_URI'),
        serverSelectionTimeoutMS: 3000,
        retryAttempts: 3,
        retryDelay: 2000,
      }),
    }),
    // API-wide default; auth's most sensitive endpoints (login, register,
    // refresh, forgot-password) additionally apply a much stricter
    // @Throttle() override — see auth.controller.ts.
    ThrottlerModule.forRoot([{ name: 'default', ttl: 60_000, limit: 100 }]),
    // Daily jobs (subscription expiries).
    ScheduleModule.forRoot(),
    HealthModule,
    UsersModule,
    AuthModule,
    SportsModule,
    CountriesModule,
    PlayersModule,
    VideosModule,
    ClubsModule,
    SavedPlayersModule,
    ClubPlayersModule,
    PlayerSubscriptionsModule,
    ClubTreasuryModule,
    TournamentsModule,
    TrainingGroupsModule,
    InvitationsModule,
    NotificationsModule,
    AdminModule,
    ContactModule,
    PostsModule,
    StoreModule,
    CalendarEventsModule,
    CoachesModule,
    CoachInvitationsModule,
    SiteSettingsModule,
  ],
  providers: [{ provide: APP_GUARD, useClass: ThrottlerGuard }],
})
export class AppModule {}
