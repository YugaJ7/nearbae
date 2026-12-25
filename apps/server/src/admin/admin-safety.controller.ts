import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Patch,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiNoContentResponse, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { Types } from 'mongoose';

import { AccountDeletionService } from '../account/account-deletion.service';
import { AccountSuspensionService } from '../account/account-suspension.service';
import { CheckRevoked, CurrentIdentity } from '../auth/auth.decorators';
import { parseObjectId } from '../common/http/object-id';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { ReportsService } from '../safety/reports.service';
import { UsersService } from '../users/users.service';
import {
  AdminDeleteUserRequestDto,
  AdminReportDto,
  AdminReportPageDto,
  AdminReportUpdateDto,
  AdminSuspendRequestDto,
  ListReportsQueryDto,
  REPORT_PAGE_LIMIT_DEFAULT,
  toAdminReportDto,
} from './admin-safety.dto';
import { AdminGuard } from './admin.guard';

/** Report queue and account actions for platform admins (ADR 0025 #3, ADR 0036). */
@ApiTags('admin')
@Controller('admin')
@UseGuards(AdminGuard)
@CheckRevoked()
export class AdminSafetyController {
  constructor(
    private readonly reports: ReportsService,
    private readonly suspension: AccountSuspensionService,
    private readonly deletion: AccountDeletionService,
    private readonly users: UsersService,
  ) {}

  @Get('reports')
  @ApiOperation({ operationId: 'adminListReports', summary: 'Report queue' })
  @ApiOkResponse({ type: AdminReportPageDto })
  async listReports(@Query() query: ListReportsQueryDto): Promise<AdminReportPageDto> {
    const page = await this.reports.list(
      query.status,
      query.before === undefined ? undefined : new Types.ObjectId(query.before),
      query.limit ?? REPORT_PAGE_LIMIT_DEFAULT,
    );
    const counts = await this.reports.openCounts(page.items.map((report) => report.targetUserId));
    return {
      items: page.items.map((report) => toAdminReportDto(report, counts)),
      nextBefore: page.nextBefore?.toHexString() ?? null,
    };
  }

  @Patch('reports/:reportId')
  @ApiOperation({ operationId: 'adminResolveReport', summary: 'Resolve a report' })
  @ApiOkResponse({ type: AdminReportDto })
  async resolveReport(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('reportId') reportId: string,
    @Body() body: AdminReportUpdateDto,
  ): Promise<AdminReportDto> {
    const id = parseObjectId(reportId, 'reportId');
    const admin = await this.users.requireActiveUser(identity);
    const report = await this.reports.resolve(id, body, admin._id);
    return toAdminReportDto(report, await this.reports.openCounts([report.targetUserId]));
  }

  @Post('users/:userId/suspend')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ operationId: 'adminSuspendUser', summary: 'Suspend a user' })
  @ApiNoContentResponse({ description: 'Suspended.' })
  async suspendUser(
    @Param('userId') userId: string,
    @Body() body: AdminSuspendRequestDto,
  ): Promise<void> {
    await this.suspension.suspend(parseObjectId(userId, 'userId'), body.reason);
  }

  @Post('users/:userId/reinstate')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ operationId: 'adminReinstateUser', summary: 'Reinstate a suspended user' })
  @ApiNoContentResponse({ description: 'Reinstated.' })
  async reinstateUser(@Param('userId') userId: string): Promise<void> {
    await this.suspension.reinstate(parseObjectId(userId, 'userId'));
  }

  @Post('users/delete')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ operationId: 'adminDeleteUser', summary: 'Delete an account by email' })
  @ApiNoContentResponse({ description: 'Deleted.' })
  async deleteUser(@Body() body: AdminDeleteUserRequestDto): Promise<void> {
    await this.deletion.deleteByEmail(body.email);
  }
}
