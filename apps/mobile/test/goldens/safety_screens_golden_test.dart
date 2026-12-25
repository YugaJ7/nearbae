import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/platform/link_launcher.dart';
import 'package:nearbae/features/account/domain/account_repository.dart';
import 'package:nearbae/features/account/presentation/cubit/delete_account_cubit.dart';
import 'package:nearbae/features/account/presentation/pages/account_suspended_page.dart';
import 'package:nearbae/features/account/presentation/pages/delete_account_page.dart';
import 'package:nearbae/features/help/presentation/pages/help_safety_page.dart';
import 'package:nearbae/features/help/presentation/pages/open_source_page.dart';
import 'package:nearbae/features/help/presentation/pages/update_required_page.dart';
import 'package:nearbae/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:nearbae/features/safety/domain/blocked_user.dart';
import 'package:nearbae/features/safety/domain/report_reason.dart';
import 'package:nearbae/features/safety/presentation/cubit/blocked_users_cubit.dart';
import 'package:nearbae/features/safety/presentation/cubit/report_cubit.dart';
import 'package:nearbae/features/safety/presentation/pages/blocked_users_page.dart';
import 'package:nearbae/features/safety/presentation/widgets/report_sheet.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';

import '../features/safety/fake_safety_repository.dart';
import '../helpers/golden_app.dart';
import '../helpers/session_harness.dart';

class _NoLinks implements LinkLauncher {
  const new();

  @override
  Future<bool> openWeb(String url) async => true;

  @override
  Future<bool> emailSupport({required String subject}) async => true;

  @override
  Future<bool> openStoreListing() async => true;
}

const _links = _NoLinks();

class _NoAccounts implements AccountRepository {
  const new();

  @override
  Future<Result<void, AppFailure>> deleteAccount() async => const Ok(null);
}

Widget _signedIn(Widget page) => BlocProvider<SessionBloc>(
  create: (_) {
    final session = SessionHarness();
    unawaited(session.start());
    return session.bloc;
  },
  child: page,
);

Widget _blockedUsers({
  List<BlockedUser> users = const [],
  AppFailure? failure,
}) => BlocProvider<BlockedUsersCubit>(
  create: (_) {
    final cubit = BlockedUsersCubit(
      FakeSafetyRepository(blocked: users)..failure = failure,
    );
    unawaited(cubit.load());
    return cubit;
  },
  child: const BlockedUsersPage(),
);

Widget _reportSheet({bool isSent = false}) => Scaffold(
  body: Align(
    alignment: Alignment.bottomCenter,
    child: BlocProvider<ReportCubit>(
      create: (_) {
        final cubit = ReportCubit(
          repository: FakeSafetyRepository(),
          userId: 'u-neha',
          groupId: 'g1',
        )..selectReason(ReportReason.paymentIssue);
        if (isSent) unawaited(cubit.report());
        return cubit;
      },
      child: const ReportSheet(name: 'Neha', isInGroup: true),
    ),
  ),
);

void main() {
  mobileScreenGoldenTest(
    'Report or block sheet',
    fileName: 'report_sheet',
    scenarios: {'form': _reportSheet, 'sent': () => _reportSheet(isSent: true)},
  );

  mobileScreenGoldenTest(
    'Blocked users page',
    fileName: 'blocked_users_page',
    scenarios: {
      'list': () => _blockedUsers(
        users: const [
          BlockedUser(id: 'u1', name: 'Neha'),
          BlockedUser(id: 'u2', name: 'Kunal'),
        ],
      ),
      'empty': _blockedUsers,
      'offline': () => _blockedUsers(failure: const NetworkFailure()),
    },
  );

  mobileScreenGoldenTest(
    'Edit profile and delete account pages',
    fileName: 'account_pages',
    scenarios: {
      'edit profile': () => _signedIn(const EditProfilePage()),
      'delete account': () => _signedIn(
        BlocProvider<DeleteAccountCubit>(
          create: (_) => DeleteAccountCubit(const _NoAccounts()),
          child: const DeleteAccountPage(),
        ),
      ),
      'suspended': () =>
          _signedIn(const AccountSuspendedPage(launcher: _links)),
    },
  );

  mobileScreenGoldenTest(
    'Help pages',
    fileName: 'help_pages',
    scenarios: {
      'help': () => const HelpSafetyPage(launcher: _links),
      'open source': () => const OpenSourcePage(launcher: _links),
      'update required': () => const UpdateRequiredPage(launcher: _links),
    },
  );
}
