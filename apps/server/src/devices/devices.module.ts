import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { UsersModule } from '../users/users.module';
import { DEVICE_MODEL, DeviceSchema } from './device.schema';
import { DevicesController } from './devices.controller';
import { DevicesRepository } from './devices.repository';
import { DevicesService } from './devices.service';

/** Device token storage and `/v1/me/devices` endpoints. */
@Module({
  imports: [MongooseModule.forFeature([{ name: DEVICE_MODEL, schema: DeviceSchema }]), UsersModule],
  controllers: [DevicesController],
  providers: [DevicesRepository, DevicesService],
  exports: [DevicesRepository],
})
export class DevicesModule {}
