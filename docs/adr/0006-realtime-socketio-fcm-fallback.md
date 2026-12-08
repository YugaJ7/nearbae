# 0006. Realtime: Socket.IO server→client only, with FCM fallback

- **Status:** Accepted
- **Date:** 2026-12-08

## Context
- SPEC §2 and §7: sockets only push events, and every mutation goes through REST.
- Render free instances sleep after 15 minutes without traffic, and sockets close on spin-down or deploy.
- **socket_io_client 3.x supports Socket.IO servers v4.7.x to v4.x**. The server's socket.io is at **4.8.4**.
- In 3.1.5 the client moved to `package:web_socket`, and `setHttpClientAdapter` is deprecated in favour of `setWebSocketConnector`.

## Decision
- Server: `@nestjs/websockets` + `@nestjs/platform-socket.io` 12 with **socket.io 4.8.x**, namespace `/v1`, authenticated with the Firebase ID token in the handshake `auth`. Rooms: `user:{id}` and `group:{id}`.
- Client: **socket_io_client 3.1.x**, websocket transport.
- **Server → client only.** After a reconnect, the client refetches snapshots. Group events carry a monotonic `version`, and older versions are dropped.
- Every important event is also sent through FCM (the matrix is in `docs/realtime-events.md`).
- WebSocket messages count as Render traffic, so an open socket keeps the instance awake. No extra heartbeats beyond Socket.IO's ping.

## Consequences
- No socket-level acknowledgements or mutations, which keeps the protocol simple and idempotent.
- The client and server majors must stay in the compatibility band (client 3.x ↔ server 4.7+).

## Alternatives considered
- Firestore listeners: they add a second data store and cost.
- SSE: weaker Flutter support and no rooms.
- Bidirectional sockets: duplicate validation paths.

## Sources
- https://pub.dev/packages/socket_io_client
- https://registry.npmjs.org/socket.io
- https://render.com/docs/websocket
- https://render.com/docs/free
