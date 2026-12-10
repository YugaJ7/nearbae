import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/auth/presentation/cubit/resend_cooldown_cubit.dart';

void main() {
  group('ResendCooldownCubit', () {
    test('starts at 0 with canResend true', () {
      final cubit = ResendCooldownCubit();
      addTearDown(cubit.close);

      expect(cubit.state, 0);
      expect(cubit.canResend, isTrue);
    });

    test('counts down 1 s at a time to 0 and enables canResend', () {
      fakeAsync((async) {
        final cubit = ResendCooldownCubit(
          cooldown: const Duration(seconds: 3),
        );
        addTearDown(cubit.close);

        cubit.start();
        expect(cubit.state, 3);
        expect(cubit.canResend, isFalse);

        async.elapse(const Duration(seconds: 1));
        expect(cubit.state, 2);
        expect(cubit.canResend, isFalse);

        async.elapse(const Duration(seconds: 1));
        expect(cubit.state, 1);
        expect(cubit.canResend, isFalse);

        async.elapse(const Duration(seconds: 1));
        expect(cubit.state, 0);
        expect(cubit.canResend, isTrue);

        // Further elapsed time stays at 0.
        async.elapse(const Duration(seconds: 5));
        expect(cubit.state, 0);
      });
    });

    test('re-arms cooldown when start is called again', () {
      fakeAsync((async) {
        final cubit = ResendCooldownCubit(
          cooldown: const Duration(seconds: 3),
        );
        addTearDown(cubit.close);

        cubit.start();
        async.elapse(const Duration(seconds: 3));
        expect(cubit.canResend, isTrue);

        cubit.start();
        expect(cubit.state, 3);
        expect(cubit.canResend, isFalse);

        async.elapse(const Duration(seconds: 2));
        expect(cubit.state, 1);

        // Restart mid-cooldown resets to full duration.
        cubit.start();
        expect(cubit.state, 3);
      });
    });

    test('cancels active subscription in close()', () {
      fakeAsync((async) {
        final emissions = <int>[];
        final cubit = ResendCooldownCubit(
          cooldown: const Duration(seconds: 5),
        );
        final sub = cubit.stream.listen(emissions.add);
        addTearDown(sub.cancel);

        cubit.start();
        async.elapse(const Duration(seconds: 1));
        expect(emissions, [5, 4]);

        unawaited(cubit.close());
        async
          ..flushMicrotasks()
          ..elapse(const Duration(seconds: 10));
        expect(emissions, [5, 4]);
      });
    });
  });
}
