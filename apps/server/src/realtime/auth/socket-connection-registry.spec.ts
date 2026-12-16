import { MAX_SOCKETS_PER_USER, SocketConnectionRegistry } from './socket-connection-registry';

describe('SocketConnectionRegistry', () => {
  it('keeps up to 3 sockets and evicts the oldest beyond that', () => {
    const registry = new SocketConnectionRegistry();
    expect(registry.add('u1', 's1')).toEqual([]);
    expect(registry.add('u1', 's2')).toEqual([]);
    expect(registry.add('u1', 's3')).toEqual([]);
    expect(registry.add('u1', 's4')).toEqual(['s1']);
    expect(registry.socketsOf('u1')).toEqual(['s2', 's3', 's4']);
    expect(registry.socketsOf('u1')).toHaveLength(MAX_SOCKETS_PER_USER);
  });

  it('does not count a re-added socket twice', () => {
    const registry = new SocketConnectionRegistry();
    registry.add('u1', 's1');
    expect(registry.add('u1', 's1')).toEqual([]);
    expect(registry.socketsOf('u1')).toEqual(['s1']);
  });

  it('tracks users separately and reports live sockets', () => {
    const registry = new SocketConnectionRegistry();
    registry.add('u1', 's1');
    registry.add('u2', 's2');
    expect(registry.isConnected('u1')).toBe(true);
    registry.remove('u1', 's1');
    expect(registry.isConnected('u1')).toBe(false);
    expect(registry.socketsOf('u1')).toEqual([]);
    expect(registry.isConnected('u2')).toBe(true);
  });

  it('removes one socket and keeps the rest', () => {
    const registry = new SocketConnectionRegistry();
    registry.add('u1', 's1');
    registry.add('u1', 's2');
    registry.remove('u1', 's1');
    registry.remove('u1', 'missing');
    expect(registry.socketsOf('u1')).toEqual(['s2']);
  });
});
