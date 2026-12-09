import { type CanActivate, type ExecutionContext, Inject, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';

import { AppException, UPGRADE_REQUIRED_STATUS } from '../common/errors/app-exception';
import { ALLOW_OUTDATED_APP, IS_PUBLIC } from './auth.decorators';
import { type AuthenticatedRequest, singleHeader } from './authenticated-request';

export const APP_VERSION_HEADER = 'x-app-version';
export const MIN_APP_VERSION = Symbol('MIN_APP_VERSION');

const SEMVER_CORE = /^(\d+)\.(\d+)\.(\d+)(?:[-+].*)?$/;

function parse(version: string): readonly [number, number, number] | undefined {
  const match = SEMVER_CORE.exec(version);
  return match === null ? undefined : [Number(match[1]), Number(match[2]), Number(match[3])];
}

/** True only when both are valid semver and `version` < `minimum` (pre-release/build ignored). */
export function isOlderVersion(version: string, minimum: string): boolean {
  const current = parse(version);
  const floor = parse(minimum);
  if (current === undefined || floor === undefined) {
    return false;
  }
  const [major, minor, patch] = current;
  const [floorMajor, floorMinor, floorPatch] = floor;
  if (major !== floorMajor) {
    return major < floorMajor;
  }
  if (minor !== floorMinor) {
    return minor < floorMinor;
  }
  return patch < floorPatch;
}

/** 426 `UPDATE_REQUIRED` when `X-App-Version` is below `minSupportedVersion` (SPEC §6.2). */
@Injectable()
export class AppVersionGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    @Inject(MIN_APP_VERSION) private readonly minVersion: string,
  ) {}

  canActivate(context: ExecutionContext): boolean {
    const targets = [context.getHandler(), context.getClass()];
    const exempt =
      this.reflector.getAllAndOverride<boolean | undefined>(ALLOW_OUTDATED_APP, targets) === true ||
      this.reflector.getAllAndOverride<boolean | undefined>(IS_PUBLIC, targets) === true;
    if (exempt) {
      return true;
    }
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const version = singleHeader(request.headers, APP_VERSION_HEADER);
    if (version !== undefined && isOlderVersion(version, this.minVersion)) {
      throw new AppException('UPDATE_REQUIRED', 'Update the app', UPGRADE_REQUIRED_STATUS, {
        minSupportedVersion: this.minVersion,
      });
    }
    return true;
  }
}
