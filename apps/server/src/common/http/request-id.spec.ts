import { REQUEST_ID_HEADER, resolveRequestId } from './request-id';

const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/;

describe('resolveRequestId', () => {
  it('uses the header name X-Request-Id', () => {
    expect(REQUEST_ID_HEADER).toBe('X-Request-Id');
  });

  it.each(['3f2b6c1e-8a4d-4c2e-9b1f-0a1b2c3d4e5f', 'abcdEFGH', 'a'.repeat(64)])(
    'accepts a well-formed incoming id %s',
    (id) => {
      expect(resolveRequestId(id)).toBe(id);
    },
  );

  it.each([undefined, '', 'short', 'a'.repeat(65), 'has space1', 'inject\nline', '<script>xx'])(
    'generates a UUID for %p',
    (id) => {
      expect(resolveRequestId(id)).toMatch(UUID_PATTERN);
    },
  );

  it('uses the first value when the header is repeated', () => {
    expect(resolveRequestId(['firstId-123', 'secondId-456'])).toBe('firstId-123');
  });
});
