import { HttpStatus } from '@nestjs/common';
import type { Response } from 'express';
import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import type { OnboardingGate } from '../users/onboarding-gate';
import type { User } from '../users/user.schema';
import { MessagesController } from './messages.controller';
import type { MessageDto, MessagePageDto } from './messages.dto';
import type { MessagesService } from './messages.service';

describe('MessagesController', () => {
  const identity: VerifiedIdentity = {
    uid: 'u1',
    email: 'u1@example.com',
    emailVerified: true,
    signInProvider: 'password',
    adminClaim: false,
  };
  const user = { _id: new Types.ObjectId() } as unknown as User;
  const groupId = new Types.ObjectId();

  it('rejects invalid groupId with VALIDATION_FAILED', async () => {
    const gate = {
      requireActiveUser: jest.fn().mockResolvedValue(user),
    } as unknown as OnboardingGate;
    const service = { list: jest.fn(), send: jest.fn() } as unknown as MessagesService;
    const controller = new MessagesController(service, gate);

    await expect(controller.listMessages(identity, 'bad-id', {})).rejects.toBeInstanceOf(
      AppException,
    );
  });

  it('forwards listMessages with parsed ObjectIds and limit', async () => {
    const beforeId = new Types.ObjectId();
    const page: MessagePageDto = { items: [], nextBefore: null };
    const gate = {
      requireActiveUser: jest.fn().mockResolvedValue(user),
    } as unknown as OnboardingGate;
    const list = jest.fn().mockResolvedValue(page);
    const controller = new MessagesController({ list } as unknown as MessagesService, gate);

    const res = await controller.listMessages(identity, groupId.toHexString(), {
      before: beforeId.toHexString(),
      limit: 10,
    });

    expect(res).toEqual(page);
    expect(list).toHaveBeenCalledWith(user, groupId, beforeId, 10);
  });

  it('sets 201 on new message and 200 on duplicate clientMessageId', async () => {
    const gate = {
      requireActiveUser: jest.fn().mockResolvedValue(user),
    } as unknown as OnboardingGate;
    const msg: MessageDto = {
      id: new Types.ObjectId().toHexString(),
      groupId: groupId.toHexString(),
      senderId: user._id.toHexString(),
      clientMessageId: 'cid-12345678',
      type: 'text',
      body: 'Hi',
      systemCode: null,
      params: null,
      createdAt: '2026-12-08T21:40:00.000Z',
    };
    const send = jest
      .fn()
      .mockResolvedValueOnce({ message: msg, created: true })
      .mockResolvedValueOnce({ message: msg, created: false });
    const controller = new MessagesController({ send } as unknown as MessagesService, gate);

    const status = jest.fn();
    const res = { status } as unknown as Response;

    await controller.sendMessage(
      identity,
      groupId.toHexString(),
      { clientMessageId: 'cid-12345678', body: 'Hi' },
      res,
    );
    expect(status).toHaveBeenLastCalledWith(HttpStatus.CREATED);

    await controller.sendMessage(
      identity,
      groupId.toHexString(),
      { clientMessageId: 'cid-12345678', body: 'Hi' },
      res,
    );
    expect(status).toHaveBeenLastCalledWith(HttpStatus.OK);
  });
});
