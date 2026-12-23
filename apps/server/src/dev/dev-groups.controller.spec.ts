import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { GroupsService } from '../groups/groups.service';
import type { IntentEventsHub } from '../requests/intent-events.hub';
import { DevGroupsController } from './dev-groups.controller';

describe('DevGroupsController', () => {
  it('delegates close to GroupsService for valid ObjectId', async () => {
    const closeForDev = jest.fn().mockResolvedValue(null);
    const service = { closeForDev } as unknown as GroupsService;
    const hub = { onIntentStopped: jest.fn() } as unknown as IntentEventsHub;
    const controller = new DevGroupsController(service, hub);
    const groupId = new Types.ObjectId();

    await expect(controller.close(groupId.toHexString())).resolves.toBeUndefined();
    expect(closeForDev).toHaveBeenCalledWith(groupId);
  });

  it('throws VALIDATION_FAILED for invalid ObjectId', async () => {
    const closeForDev = jest.fn();
    const service = { closeForDev } as unknown as GroupsService;
    const hub = { onIntentStopped: jest.fn() } as unknown as IntentEventsHub;
    const controller = new DevGroupsController(service, hub);

    await expect(controller.close('bad-id')).rejects.toBeInstanceOf(AppException);
    expect(closeForDev).not.toHaveBeenCalled();
  });

  it('runs stopped-intent side effects for every intent the close ended', async () => {
    const ended = [{ _id: new Types.ObjectId() }, { _id: new Types.ObjectId() }];
    const closeForDev = jest.fn().mockResolvedValue({ group: {}, endedIntents: ended });
    const onIntentStopped = jest.fn().mockResolvedValue(undefined);
    const controller = new DevGroupsController(
      { closeForDev } as unknown as GroupsService,
      { onIntentStopped } as unknown as IntentEventsHub,
    );

    await controller.close(new Types.ObjectId().toHexString());

    expect(onIntentStopped).toHaveBeenCalledTimes(2);
    expect(onIntentStopped).toHaveBeenCalledWith(ended[0]);
  });
});
