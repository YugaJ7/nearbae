import type { ExecutionContext } from '@nestjs/common';

/** Minimal HTTP `ExecutionContext` for guard unit tests. Only what the guards read is real. */
export interface FakeHttpRequest {
  headers: Record<string, string | undefined>;
  ip?: string;
  auth?: unknown;
}

// eslint-disable-next-line @typescript-eslint/no-extraneous-class -- stands in for a controller class
class FakeController {}

function fakeHandler(): void {
  // Reflection target only.
}

export function httpContext(
  request: FakeHttpRequest,
  handler: () => void = fakeHandler,
): ExecutionContext {
  const http = {
    getRequest: () => request,
    getResponse: () => ({ header: () => undefined }),
    getNext: () => undefined,
  };
  return {
    getType: () => 'http',
    getClass: () => FakeController,
    getHandler: () => handler,
    getArgs: () => [request],
    getArgByIndex: (index: number) => (index === 0 ? request : undefined),
    switchToHttp: () => http,
    switchToRpc: () => {
      throw new Error('not rpc');
    },
    switchToWs: () => {
      throw new Error('not ws');
    },
  } as unknown as ExecutionContext;
}
