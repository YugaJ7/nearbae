import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/realtime/realtime_events.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';

void main() {
  test('starts online', () {
    expect(ServerStatusCubit().state, ServerStatus.online);
  });

  blocTest<ServerStatusCubit, ServerStatus>(
    'waking → online → unreachable',
    build: ServerStatusCubit.new,
    act: (cubit) => cubit
      ..serverSlow()
      ..serverHealthy()
      ..serverUnreachable(),
    expect: () => const [
      ServerStatus.waking,
      ServerStatus.online,
      ServerStatus.unreachable,
    ],
  );

  test('ignores signals after close', () async {
    final cubit = ServerStatusCubit();
    await cubit.close();
    expect(cubit.serverSlow, returnsNormally);
  });

  test('shows waking after 5s disconnected and resets on connected', () {
    fakeAsync((async) {
      final cubit = ServerStatusCubit()
        ..onSocketStateChanged(RealtimeConnectionState.disconnected);
      async.elapse(const Duration(seconds: 4));
      expect(cubit.state, ServerStatus.online);

      async.elapse(const Duration(seconds: 1));
      expect(cubit.state, ServerStatus.waking);

      cubit.onSocketStateChanged(RealtimeConnectionState.connected);
      expect(cubit.state, ServerStatus.online);

      unawaited(cubit.close());
    });
  });

  test('cancels 5s timer if socket connects before 5s', () {
    fakeAsync((async) {
      final cubit = ServerStatusCubit()
        ..onSocketStateChanged(RealtimeConnectionState.connecting);
      async.elapse(const Duration(seconds: 3));
      cubit.onSocketStateChanged(RealtimeConnectionState.connected);
      async.elapse(const Duration(seconds: 5));
      expect(cubit.state, ServerStatus.online);

      unawaited(cubit.close());
    });
  });
}
