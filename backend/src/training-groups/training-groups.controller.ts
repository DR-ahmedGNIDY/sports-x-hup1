import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Param,
  Patch,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import {
  CurrentUser,
  JwtPayload,
} from '../auth/decorators/current-user.decorator';
import { Roles } from '../auth/decorators/roles.decorator';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { ClubActor } from '../club-access/club-access.service';
import {
  ClubActorGuard,
  ClubActorParam,
  ClubPermission,
} from '../club-access/club-actor.guard';
import { CoachPermission } from '../club-access/coach-permission.enum';
import { UserRole } from '../users/schemas/user.schema';
import {
  AttendanceMonthDto,
  RecordAttendanceDto,
  UpsertTrainingGroupDto,
} from './dto/training-group.dto';
import { TrainingGroupsService } from './training-groups.service';

// The club, and coaches on its staff (X-Club-Id). Changing a group needs
// MANAGE_GROUPS. Reading one and taking its attendance needs that or being
// one of its own coaches — the service checks which, per group.
@Controller('training-groups')
@UseGuards(JwtAuthGuard, RolesGuard, ClubActorGuard)
@Roles(UserRole.CLUB, UserRole.COACH)
export class TrainingGroupsController {
  constructor(private readonly groups: TrainingGroupsService) {}

  @Get()
  list(@ClubActorParam() actor: ClubActor) {
    return this.groups.list(actor);
  }

  /** The staff and squad a group can be built from. */
  @Get('options')
  @ClubPermission(CoachPermission.MANAGE_GROUPS)
  options(@ClubActorParam() actor: ClubActor) {
    return this.groups.options(actor.clubUserId);
  }

  @Post()
  @ClubPermission(CoachPermission.MANAGE_GROUPS)
  create(
    @ClubActorParam() actor: ClubActor,
    @Body() dto: UpsertTrainingGroupDto,
  ) {
    return this.groups.create(actor, dto);
  }

  @Get('sessions/:eventId/attendance')
  session(
    @ClubActorParam() actor: ClubActor,
    @Param('eventId') eventId: string,
  ) {
    return this.groups.sessionSheet(actor, eventId);
  }

  @Patch('sessions/:eventId/attendance')
  record(
    @ClubActorParam() actor: ClubActor,
    @Param('eventId') eventId: string,
    @Body() dto: RecordAttendanceDto,
  ) {
    return this.groups.recordAttendance(actor, eventId, dto);
  }

  @Get(':id')
  detail(@ClubActorParam() actor: ClubActor, @Param('id') id: string) {
    return this.groups.detail(actor, id);
  }

  @Get(':id/report')
  report(
    @ClubActorParam() actor: ClubActor,
    @Param('id') id: string,
    @Query() dto: AttendanceMonthDto,
  ) {
    return this.groups.report(actor, id, dto.month);
  }

  @Patch(':id')
  @ClubPermission(CoachPermission.MANAGE_GROUPS)
  update(
    @ClubActorParam() actor: ClubActor,
    @Param('id') id: string,
    @Body() dto: UpsertTrainingGroupDto,
  ) {
    return this.groups.update(actor, id, dto);
  }

  @Delete(':id')
  @ClubPermission(CoachPermission.MANAGE_GROUPS)
  @HttpCode(204)
  remove(@ClubActorParam() actor: ClubActor, @Param('id') id: string) {
    return this.groups.remove(actor, id);
  }
}

@Controller('my-attendance')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.PLAYER)
export class MyAttendanceController {
  constructor(private readonly groups: TrainingGroupsService) {}

  @Get()
  mine(@CurrentUser() user: JwtPayload, @Query() dto: AttendanceMonthDto) {
    return this.groups.mine(user.sub, dto.month);
  }
}
