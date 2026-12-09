import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
