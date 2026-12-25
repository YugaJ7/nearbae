import { HttpStatus } from '@nestjs/common';
import { Types } from 'mongoose';

import { AppException } from '../errors/app-exception';

const OBJECT_ID_PATTERN = /^[a-f0-9]{24}$/;

/** A path or cursor id as an ObjectId; 400 `VALIDATION_FAILED` naming `field` when malformed. */
export function parseObjectId(raw: string, field: string): Types.ObjectId {
  if (!OBJECT_ID_PATTERN.test(raw)) {
    throw new AppException(
      'VALIDATION_FAILED',
      `${field} must be a 24-character hex ObjectId`,
      HttpStatus.BAD_REQUEST,
    );
  }
  return new Types.ObjectId(raw);
}
