import { Injectable } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { ACADEMY_TIME_ZONE } from '../player-subscriptions/subscription-dates';
import { TrainingGroupsService } from './training-groups.service';

/** Nightly: keeps every group's calendar filled the same distance ahead. */
@Injectable()
export class TrainingGroupsScheduler {
  constructor(private readonly groups: TrainingGroupsService) {}

  @Cron('0 3 * * *', {
    name: 'training-group-sessions',
    timeZone: ACADEMY_TIME_ZONE,
  })
  async extendSessions(): Promise<void> {
    await this.groups.extendAllSessions();
  }
}
