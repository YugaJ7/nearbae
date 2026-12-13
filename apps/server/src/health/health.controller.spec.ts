import { HttpStatus } from '@nestjs/common';
import { ConnectionStates, type Connection } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { HealthController } from './health.controller';
import { ShutdownState } from './shutdown-state';

describe('ShutdownState', () => {
  it('starts false and flips true on shutdown hooks', () => {
    const s1 = new ShutdownState();
    expect(s1.isShuttingDown).toBe(false);
    s1.onModuleDestroy();
    expect(s1.isShuttingDown).toBe(true);

    const s2 = new ShutdownState();
    expect(s2.isShuttingDown).toBe(false);
    s2.beforeApplicationShutdown();
    expect(s2.isShuttingDown).toBe(true);
  });
});

describe('HealthController', () => {
  it('returns ok with db up when connected', () => {
    const conn = { readyState: ConnectionStates.connected } as Connection;
    const shutdown = new ShutdownState();
    const controller = new HealthController(conn, shutdown);

    const result = controller.getHealth();
    expect(result.status).toBe('ok');
    expect(result.db).toBe('up');
    expect(typeof result.version).toBe('string');
    expect(typeof result.uptimeS).toBe('number');
  });

  it('returns db down when disconnected', () => {
    const conn = { readyState: ConnectionStates.disconnected } as Connection;
    const shutdown = new ShutdownState();
    const controller = new HealthController(conn, shutdown);

    expect(controller.getHealth().db).toBe('down');
  });

  it('throws 503 SERVICE_UNAVAILABLE while shutting down', () => {
    const conn = { readyState: ConnectionStates.connected } as Connection;
    const shutdown = new ShutdownState();
    shutdown.markShuttingDown();
    const controller = new HealthController(conn, shutdown);

    try {
      controller.getHealth();
      fail('expected AppException');
    } catch (error: unknown) {
      expect(error).toBeInstanceOf(AppException);
      expect((error as AppException).code).toBe('SERVICE_UNAVAILABLE');
      expect((error as AppException).getStatus()).toBe(HttpStatus.SERVICE_UNAVAILABLE);
    }
  });
});
