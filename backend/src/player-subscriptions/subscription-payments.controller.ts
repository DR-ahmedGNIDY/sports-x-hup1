import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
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
  CancelPaymentDto,
  PaymentsMonthDto,
  RecordPaymentDto,
} from './dto/subscription-payment.dto';
import { SubscriptionPaymentsService } from './subscription-payments.service';

// The club, and coaches it lets collect (X-Club-Id + RECORD_PAYMENTS). They
// see who owes and record what comes in. The month's takings, cancelling a
// payment and the subscriptions themselves stay the club account's alone.
@Controller('club-payments')
@UseGuards(JwtAuthGuard, RolesGuard, ClubActorGuard)
@Roles(UserRole.CLUB, UserRole.COACH)
@ClubPermission(CoachPermission.RECORD_PAYMENTS)
export class SubscriptionPaymentsController {
  constructor(private readonly payments: SubscriptionPaymentsService) {}

  @Get()
  overview(@ClubActorParam() actor: ClubActor, @Query() dto: PaymentsMonthDto) {
    return this.payments.overview(actor, dto.month);
  }

  @Get('players/:playerUserId')
  player(
    @ClubActorParam() actor: ClubActor,
    @Param('playerUserId') playerUserId: string,
  ) {
    return this.payments.player(actor, playerUserId);
  }

  @Post('subscriptions/:id')
  record(
    @ClubActorParam() actor: ClubActor,
    @Param('id') id: string,
    @Body() dto: RecordPaymentDto,
  ) {
    return this.payments.record(actor, id, dto);
  }

  @Post('subscriptions/:id/:paymentId/cancel')
  @Roles(UserRole.CLUB)
  cancel(
    @ClubActorParam() actor: ClubActor,
    @Param('id') id: string,
    @Param('paymentId') paymentId: string,
    @Body() dto: CancelPaymentDto,
  ) {
    return this.payments.cancel(actor, id, paymentId, dto);
  }
}
