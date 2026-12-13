import { HttpStatus } from '@nestjs/common';
import type { Response } from 'express';

import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { SessionController } from './session.controller';
import type { SessionResponseDto } from './session.dto';
import type { SessionService } from './session.service';

describe('SessionController', () => {
  it('returns 201 Created when session creates a new user', async () => {
    const identity = {
      uid: 'uid-new',
      email: 'a@example.com',
      emailVerified: true,
    } as VerifiedIdentity;
    const session = { isNewUser: true, user: { id: 'u1' } } as unknown as SessionResponseDto;
    const start = jest.fn().mockResolvedValue(session);
    const service = { start } as unknown as SessionService;
    const status = jest.fn();
    const response = { status } as unknown as Response;

    const controller = new SessionController(service);
    await expect(controller.createSession(identity, response)).resolves.toBe(session);
    expect(status).toHaveBeenCalledWith(HttpStatus.CREATED);
    expect(start).toHaveBeenCalledWith(identity);
  });

  it('returns 200 OK when session returns an existing user', async () => {
    const identity = {
      uid: 'uid-old',
      email: 'b@example.com',
      emailVerified: true,
    } as VerifiedIdentity;
    const session = { isNewUser: false, user: { id: 'u2' } } as unknown as SessionResponseDto;
    const start = jest.fn().mockResolvedValue(session);
    const service = { start } as unknown as SessionService;
    const status = jest.fn();
    const response = { status } as unknown as Response;

    const controller = new SessionController(service);
    await expect(controller.createSession(identity, response)).resolves.toBe(session);
    expect(status).toHaveBeenCalledWith(HttpStatus.OK);
    expect(start).toHaveBeenCalledWith(identity);
  });
});
