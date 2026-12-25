import {
  Body,
  Controller,
  Get,
  Param,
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
import { UserRole } from '../users/schemas/user.schema';
import { ClubTreasuryService } from './club-treasury.service';
import {
  CancelEntryDto,
  RecordEntryDto,
  TreasuryMonthDto,
  TreasuryYearDto,
} from './dto/treasury.dto';

// The club account only: no coach permission opens this.
@Controller('club-treasury')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.CLUB)
export class ClubTreasuryController {
  constructor(private readonly treasury: ClubTreasuryService) {}

  @Get()
  month(@CurrentUser() user: JwtPayload, @Query() dto: TreasuryMonthDto) {
    return this.treasury.month(user.sub, dto.month);
  }

  @Get('months')
  year(@CurrentUser() user: JwtPayload, @Query() dto: TreasuryYearDto) {
    return this.treasury.year(user.sub, dto.year);
  }

  @Post('entries')
  record(@CurrentUser() user: JwtPayload, @Body() dto: RecordEntryDto) {
    return this.treasury.record(user.sub, dto);
  }

  @Post('entries/:id/cancel')
  cancel(
    @CurrentUser() user: JwtPayload,
    @Param('id') id: string,
    @Body() dto: CancelEntryDto,
  ) {
    return this.treasury.cancel(user.sub, id, dto);
  }
}
