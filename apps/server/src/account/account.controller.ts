import { Controller, Delete, HttpCode, HttpStatus } from '@nestjs/common';
import { ApiNoContentResponse, ApiOperation, ApiTags } from '@nestjs/swagger';

import { AllowOutdatedApp, CheckRevoked, CurrentIdentity } from '../auth/auth.decorators';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { UsersService } from '../users/users.service';
import { AccountDeletionService } from './account-deletion.service';

/** `DELETE /v1/me`. Open to suspended users and outdated apps: nobody loses the right to erasure. */
@ApiTags('me')
@Controller('me')
export class AccountController {
  constructor(
    private readonly users: UsersService,
    private readonly deletion: AccountDeletionService,
  ) {}

  @Delete()
  @CheckRevoked()
  @AllowOutdatedApp()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ operationId: 'deleteMe', summary: 'Delete my account' })
  @ApiNoContentResponse({ description: 'Account deleted.' })
  async deleteMe(@CurrentIdentity() identity: VerifiedIdentity): Promise<void> {
    const user = await this.users.requireUser(identity);
    await this.deletion.delete(user._id);
  }
}
