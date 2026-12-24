import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/notifications/domain/inbox_item.dart';
import 'package:nearbae/features/notifications/presentation/cubit/inbox_cubit.dart';
import 'package:nearbae/features/notifications/presentation/pages/inbox_page.dart';

import '../../../helpers/golden_app.dart';
import '../fake_notifications_repository.dart';

final _now = DateTime(2026, 12, 20, 21, 30);

void main() {
  group('Inbox goldens', () {
    mobileScreenGoldenTest(
      'Notification inbox loaded',
      fileName: 'inbox_loaded',
      scenarios: {
        'loaded': () {
          final repo = FakeNotificationsRepository()
            ..onList = (_) => Ok(
              InboxPageData(
                unreadCount: 2,
                items: [
                  inboxItem(
                    '1',
                    body: 'Aman wants to join your order on Blinkit',
                    isRead: false,
                    createdAt: _now.subtract(const Duration(minutes: 2)),
                  ),
                  inboxItem(
                    '2',
                    kind: InboxItemKind.payment,
                    body: 'Aman paid ₹58',
                    isRead: false,
                    createdAt: DateTime(2026, 12, 20, 21, 6),
                  ),
                  inboxItem(
                    '3',
                    kind: InboxItemKind.message,
                    body: "Riya: I'm at the gate",
                    createdAt: DateTime(2026, 12, 20, 20, 10),
                  ),
                  inboxItem(
                    '4',
                    kind: InboxItemKind.order,
                    body: 'Kunal placed the order',
                    createdAt: DateTime(2026, 12, 19, 20, 50),
                  ),
                  inboxItem(
                    '5',
                    kind: InboxItemKind.nearby,
                    body:
                        'Riya is ordering on Blinkit, ~50 m away. '
                        'Need anything?',
                    createdAt: DateTime(2026, 12, 19, 20, 30),
                  ),
                ],
              ),
            );
          final cubit = InboxCubit(repo);
          unawaited(cubit.load());
          return BlocProvider<InboxCubit>.value(
            value: cubit,
            child: InboxPage(clock: () => _now),
          );
        },
      },
    );
  });
}
