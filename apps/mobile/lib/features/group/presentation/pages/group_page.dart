import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/group/data/delivery_app_launcher.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/presentation/bloc/group_bloc.dart';
import 'package:nearbae/features/group/presentation/chat/chat_bloc.dart';
import 'package:nearbae/features/group/presentation/group_formatters.dart';
import 'package:nearbae/features/group/presentation/group_view_model.dart';
import 'package:nearbae/features/group/presentation/widgets/group_bottom_bar.dart';
import 'package:nearbae/features/group/presentation/widgets/group_chat_section.dart';
import 'package:nearbae/features/group/presentation/widgets/group_items_sheet.dart';
import 'package:nearbae/features/group/presentation/widgets/group_order_cards.dart';
import 'package:nearbae/features/group/presentation/widgets/group_sheets.dart';
import 'package:nearbae/features/group/presentation/widgets/group_split_card.dart';
import 'package:nearbae/features/group/presentation/widgets/group_summary_header.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae/features/safety/presentation/widgets/report_sheet.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Group order screen (A5a/A5b, ADR 0034): order split, items, payments,
/// placing the order, handover and chat in one scroll view.
///
/// Expects a [GroupBloc] and a [ChatBloc] above it (the router provides
/// both).
class GroupPage extends StatefulWidget {
  /// Creates a [GroupPage].
  const new({
    required this.groupId,
    required this.currentUserId,
    required this.deliveryAppLauncher,
    super.key,
    this.now,
  });

  /// Group shown.
  final String groupId;

  /// Signed-in user id.
  final String currentUserId;

  /// Opens the delivery app for the host.
  final DeliveryAppLauncher deliveryAppLauncher;

  /// Clock override for tests (host-dropout countdown).
  final DateTime Function()? now;

  @override
  State<GroupPage> createState() => _GroupPageState();
}

class _GroupPageState extends State<GroupPage> with WidgetsBindingObserver {
  final ScrollController _scroll = ScrollController();
  int _messageCount = 0;
  String? _newestMessageKey;

  /// Items whose save has not succeeded yet, so reopening the editor after a
  /// failure (e.g. offline) shows what was typed.
  GroupItemsSheetResult? _unsavedItems;

  /// Rebuilds the page while the group is hostless so the "closes in N min"
  /// line keeps up with the clock.
  Timer? _countdownTicker;

  /// Whether the chat was told the group ended (sent once).
  bool _chatEnded = false;

  /// How close to the end counts as "reading the latest messages".
  static const double _stickToBottomDistance = 160;

  /// How often the host-dropout countdown is recomputed.
  static const Duration _countdownRefresh = Duration(seconds: 30);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = context.read<GroupBloc>().state;
    _syncCountdown(state);
    // The listeners only see later changes: handle a group that had already
    // ended before the first frame here.
    if (state is GroupEnded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onEnded(state);
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTicker?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final group = context.read<GroupBloc>();
    if (group.isClosed || group.state is GroupEnded) return;
    group.add(const GroupEvent.appResumed());
    // Catch up on chat messages missed while in the background.
    final chat = context.read<ChatBloc>();
    if (!chat.isClosed) chat.add(const ChatEvent.reconnected());
  }

  GroupBloc get _bloc => context.read<GroupBloc>();

  static bool _isHostNeeded(GroupState state) =>
      state is GroupReady && state.group.status == GroupStatus.hostNeeded;

  /// Starts the countdown ticker while the group is hostless, stops it
  /// otherwise.
  void _syncCountdown(GroupState state) {
    if (!_isHostNeeded(state)) {
      _countdownTicker?.cancel();
      _countdownTicker = null;
      return;
    }
    _countdownTicker ??= Timer.periodic(_countdownRefresh, (_) {
      if (mounted) setState(() {});
    });
  }

  /// Body of the error screen, or `null` when it would only repeat the
  /// generic title.
  static String? _errorDetail(AppLocalizations l10n, AppFailure failure) {
    final message = failureMessage(
      l10n,
      failure,
      supportEmail: AppContact.supportEmail,
    );
    return message == l10n.error_unknown ? null : message;
  }

  /// Tells the chat once that the group is over, then opens the rating
  /// prompt when the order completed.
  void _onEnded(GroupEnded state) {
    if (!_chatEnded) {
      _chatEnded = true;
      final chat = context.read<ChatBloc>();
      if (!chat.isClosed) chat.add(const ChatEvent.groupEnded());
    }
    final promptId = state.ratingPromptId;
    if (promptId != null) {
      context.go(AppRoutes.rating.replaceFirst(':promptId', promptId));
    }
  }

  void _goHome() {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.home);
    }
  }

  void _onChatChanged(ChatState state) {
    final count = state.messages.length;
    final grew = count > _messageCount;
    final isFirstLoad = _messageCount == 0;
    _messageCount = count;
    final newest = state.messages.firstOrNull;
    final newestKey = newest?.clientMessageId ?? newest?.id;
    // Older pages also grow the list, but never move the reader.
    final hasNewer = newestKey != _newestMessageKey;
    _newestMessageKey = newestKey;
    if (!grew || !hasNewer || isFirstLoad || !_scroll.hasClients) return;
    final position = _scroll.position;
    final nearEnd =
        position.maxScrollExtent - position.pixels < _stickToBottomDistance;
    final newestIsMine = newest?.senderId == widget.currentUserId;
    if (!nearEnd && !newestIsMine) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final duration = NbMotion.durationOf(context, NbMotion.medium);
      final target = _scroll.position.maxScrollExtent;
      if (duration == Duration.zero) {
        _scroll.jumpTo(target);
      } else {
        _scroll.animateTo(
          target,
          duration: duration,
          curve: NbMotion.mediumCurve,
        );
      }
    });
  }

  /// Asks about a payment to [group]'s host. "Not yet" offers the UPI ID and
  /// amount to pay manually (SPEC §13 UPI).
  Future<void> _onPaymentPrompt(
    GroupPaymentPrompt prompt,
    Group group,
    GroupMember? me,
  ) async {
    final bloc = _bloc;
    final upiId = group.hostUpiId;
    final amountInr = me?.shareInr ?? 0;
    final sheet = switch (prompt) {
      GroupAwaitingPaymentConfirmation() => showDidYouPaySheet(context),
      GroupUpiFallback(:final upiId, :final amountInr) => showUpiFallbackSheet(
        context,
        upiId: upiId,
        amountInr: amountInr,
      ),
    };
    var paid = await sheet;
    final notYet = prompt is GroupAwaitingPaymentConfirmation && paid == false;
    if (!mounted) return;
    if (notYet && upiId != null && upiId.isNotEmpty) {
      paid = await showUpiFallbackSheet(
        context,
        upiId: upiId,
        amountInr: amountInr,
      );
    }
    if (bloc.isClosed) return;
    bloc.add(
      paid ?? false
          ? GroupEvent.confirmPaid(hostId: group.hostId, amountInr: amountInr)
          : const GroupEvent.clearTransient(),
    );
  }

  void _askIfPaid(GroupReady ready) => unawaited(
    _onPaymentPrompt(
      const GroupPaymentPrompt.awaitingPaymentConfirmation(),
      ready.group,
      ready.me,
    ),
  );

  Future<void> _editItems(GroupMember me) async {
    final bloc = _bloc;
    final unsaved = _unsavedItems;
    final result = await showGroupItemsSheet(
      context,
      me: unsaved == null
          ? me
          : me.copyWith(items: unsaved.items, shareInr: unsaved.shareInr ?? 0),
    );
    if (result == null || bloc.isClosed) return;
    _unsavedItems = result;
    bloc.add(
      GroupEvent.saveItems(items: result.items, shareInr: result.shareInr),
    );
  }

  Future<void> _editMeetingPoint(Group group) async {
    final bloc = _bloc;
    final result = await showMeetingPointSheet(
      context,
      current: group.meetingPoint,
    );
    if (result == null || bloc.isClosed) return;
    bloc.add(
      GroupEvent.setMeetingPoint(label: result.label, note: result.note),
    );
  }

  Future<void> _memberActions(Group group, GroupMember member) async {
    final bloc = _bloc;
    final action = await showMemberActionsSheet(
      context,
      member: member,
      actions: hostActionsFor(group, member, widget.currentUserId),
    );
    if (action == null || bloc.isClosed) return;
    bloc.add(switch (action) {
      HostMemberAction.confirmPayment ||
      HostMemberAction.agreeCash => GroupEvent.confirmPayment(member.userId),
      HostMemberAction.rejectPayment ||
      HostMemberAction.rejectCash => GroupEvent.rejectPayment(member.userId),
      HostMemberAction.remind => GroupEvent.remindPayment(member.userId),
      HostMemberAction.markOutOfStock => GroupEvent.markItemUnavailable(
        member.userId,
      ),
    });
  }

  Future<void> _openMenu(Group group, GroupMember? me) async {
    final bloc = _bloc;
    final l10n = context.l10n;
    final action = await showGroupMenuSheet(
      context,
      actions: menuActionsFor(group, me),
    );
    if (action == null || bloc.isClosed || !mounted) return;
    switch (action) {
      case GroupMenuAction.findMore:
        bloc.add(const GroupEvent.findMore());
      case GroupMenuAction.report:
        await _reportMember(group);
      case GroupMenuAction.leave:
        final ok = await NbConfirmDialog.show(
          context,
          title: l10n.group_leave_confirm_title,
          message: me != null && group.isHost(me.userId)
              ? l10n.group_leave_confirm_host_body
              : l10n.group_leave_confirm_body,
          confirmLabel: l10n.group_leave,
          cancelLabel: l10n.common_cancel,
          destructive: true,
        );
        if ((ok ?? false) && !bloc.isClosed) {
          bloc.add(const GroupEvent.leave());
        }
      case GroupMenuAction.close:
        final ok = await NbConfirmDialog.show(
          context,
          title: l10n.group_close_confirm_title,
          message: l10n.group_close_confirm_body,
          confirmLabel: l10n.group_close,
          cancelLabel: l10n.common_cancel,
          destructive: true,
        );
        if ((ok ?? false) && !bloc.isClosed) {
          bloc.add(const GroupEvent.close());
        }
    }
  }

  Future<void> _reportMember(Group group) async {
    final targets = <ReportTarget>[
      for (final member in reportableMembers(group, widget.currentUserId))
        (userId: member.userId, name: member.firstName),
    ];
    if (targets.isEmpty) return;
    final target = targets.length == 1
        ? targets.single
        : await showReportTargetSheet(context, targets: targets);
    if (target == null || !mounted) return;
    await showReportSheet(context, target: target, groupId: group.id);
  }

  Future<void> _openPlatform(Group group) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final opened = await widget.deliveryAppLauncher.open(group.platform);
    if (opened || !mounted) return;
    NbSnackBar.show(
      context,
      l10n.group_place_open_failed(formatPlatformName(l10n, group.platform)),
      messenger: messenger,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<GroupBloc, GroupState>(
          listenWhen: (previous, current) =>
              current is GroupReady &&
              current.transientMessage != null &&
              (previous is! GroupReady ||
                  previous.transientMessage != current.transientMessage),
          listener: (context, state) {
            final message = (state as GroupReady).transientMessage!;
            NbSnackBar.show(context, transientMessageText(l10n, message));
            if (state.paymentPrompt == null) {
              _bloc.add(const GroupEvent.clearTransient());
            }
          },
        ),
        BlocListener<GroupBloc, GroupState>(
          listenWhen: (previous, current) =>
              current is GroupReady &&
              current.paymentPrompt != null &&
              (previous is! GroupReady ||
                  previous.paymentPrompt != current.paymentPrompt),
          listener: (context, state) {
            final ready = state as GroupReady;
            unawaited(
              _onPaymentPrompt(ready.paymentPrompt!, ready.group, ready.me),
            );
          },
        ),
        BlocListener<GroupBloc, GroupState>(
          listenWhen: (previous, current) =>
              previous is GroupReady &&
              previous.busyAction == GroupBusyAction.saveItems &&
              current is GroupReady &&
              current.busyAction == null &&
              current.transientMessage == null,
          listener: (context, state) => _unsavedItems = null,
        ),
        BlocListener<GroupBloc, GroupState>(
          listenWhen: (previous, current) =>
              _isHostNeeded(previous) != _isHostNeeded(current),
          listener: (context, state) => _syncCountdown(state),
        ),
        BlocListener<GroupBloc, GroupState>(
          listenWhen: (previous, current) =>
              previous is! GroupEnded && current is GroupEnded,
          listener: (context, state) => _onEnded(state as GroupEnded),
        ),
        BlocListener<ChatBloc, ChatState>(
          listenWhen: (previous, current) =>
              current.errorKey != null && previous.errorKey != current.errorKey,
          listener: (context, state) => NbSnackBar.show(
            context,
            state.errorKey == 'group_chat_too_fast'
                ? l10n.group_chat_too_fast
                : l10n.group_chat_failed,
          ),
        ),
        BlocListener<ChatBloc, ChatState>(
          listenWhen: (previous, current) =>
              previous.messages.length != current.messages.length,
          listener: (context, state) => _onChatChanged(state),
        ),
      ],
      child: BlocBuilder<GroupBloc, GroupState>(
        builder: (context, state) {
          final ready = state is GroupReady ? state : null;
          final menu = ready == null
              ? const <GroupMenuAction>[]
              : menuActionsFor(ready.group, ready.me);
          return PopScope(
            canPop: GoRouter.of(context).canPop(),
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) context.go(AppRoutes.home);
            },
            child: ScreenScaffold(
              isScrollable: false,
              header: _TopBar(
                onBack: _goHome,
                onMenu: menu.isEmpty
                    ? null
                    : () => unawaited(_openMenu(ready!.group, ready.me)),
              ),
              body: switch (state) {
                GroupLoading() => const _LoadingBody(),
                GroupReady() => _ReadyBody(
                  state: state,
                  meId: widget.currentUserId,
                  now: (widget.now ?? DateTime.now)(),
                  scroll: _scroll,
                  onEditItems: _editItems,
                  onEditMeetingPoint: _editMeetingPoint,
                  onMemberTap: _memberActions,
                  onOpenPlatform: _openPlatform,
                ),
                GroupOffline() => StateScreen(
                  icon: NbIcons.wifiOff,
                  title: l10n.nearby_offline_title,
                  body: l10n.nearby_offline_body,
                  primaryLabel: l10n.common_retry,
                  onPrimary: () => _bloc.add(const GroupEvent.refreshed()),
                ),
                GroupServerWaking() => StateScreen(
                  icon: NbIcons.cloudOff,
                  title: l10n.common_server_waking_title,
                  body: l10n.error_server_waking,
                  primaryLabel: l10n.common_retry,
                  onPrimary: () => _bloc.add(const GroupEvent.refreshed()),
                ),
                GroupError(:final failure) => StateScreen(
                  icon: NbIcons.triangleAlert,
                  title: l10n.error_unknown,
                  body: _errorDetail(l10n, failure),
                  primaryLabel: l10n.common_retry,
                  onPrimary: () => _bloc.add(const GroupEvent.refreshed()),
                ),
                GroupEnded(left: true) => StateScreen(
                  icon: NbIcons.logOut,
                  title: l10n.group_ended_left,
                  primaryLabel: l10n.group_ended_home,
                  onPrimary: () => context.go(AppRoutes.home),
                ),
                GroupEnded(:final closeReason) => StateScreen(
                  icon: closeReason == GroupCloseReason.completed
                      ? NbIcons.circleCheck
                      : NbIcons.info,
                  title: l10n.group_deleted,
                  body: endedMessage(l10n, closeReason),
                  primaryLabel: l10n.group_ended_home,
                  onPrimary: () => context.go(AppRoutes.home),
                ),
              },
              bottomActions: ready == null
                  ? null
                  : GroupBottomBar(
                      group: ready.group,
                      me: ready.me,
                      busyAction: ready.busyAction,
                      onEditItems: () {
                        final me = ready.me;
                        if (me != null) unawaited(_editItems(me));
                      },
                      onAlreadyPaid: () => _askIfPaid(ready),
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const new({required this.onBack, required this.onMenu});

  final VoidCallback onBack;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;
    final menu = onMenu;
    return Row(
      children: [
        NbIconButton(
          icon: NbIcons.arrowLeft,
          semanticLabel: l10n.common_back,
          onPressed: onBack,
        ),
        const SizedBox(width: NbSpacing.md),
        Expanded(
          child: Text(
            l10n.group_page_title,
            style: t.headingList.copyWith(color: c.textPrimary),
          ),
        ),
        if (menu != null)
          NbIconButton(
            icon: NbIcons.more,
            semanticLabel: l10n.group_menu_semantic,
            onPressed: menu,
          ),
      ],
    );
  }
}

class _LoadingBody extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.common_loading_label,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FractionallySizedBox(
          widthFactor: NbSizes.skeletonTitleWidthFactor,
          child: NbSkeleton(height: NbSizes.skeletonTitleHeight),
        ),
        SizedBox(height: NbSpacing.lg),
        FractionallySizedBox(
          widthFactor: NbSizes.skeletonSubtitleWidthFactor,
          child: NbSkeleton(),
        ),
        SizedBox(height: NbSpacing.xl),
        NbSkeleton(height: NbSizes.mapCardCompactHeight),
      ],
    ),
  );
}

class _ReadyBody extends StatelessWidget {
  const new({
    required this.state,
    required this.meId,
    required this.now,
    required this.scroll,
    required this.onEditItems,
    required this.onEditMeetingPoint,
    required this.onMemberTap,
    required this.onOpenPlatform,
  });

  final GroupReady state;
  final String meId;
  final DateTime now;
  final ScrollController scroll;
  final Future<void> Function(GroupMember me) onEditItems;
  final Future<void> Function(Group group) onEditMeetingPoint;
  final Future<void> Function(Group group, GroupMember member) onMemberTap;
  final Future<void> Function(Group group) onOpenPlatform;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final group = state.group;
    final me = state.me;
    final isHost = group.isHost(meId);
    final awaiting = paymentsAwaitingHost(group, meId);
    final isOrdered = group.status == GroupStatus.ordered;
    final minutesLeft = hostDropoutMinutesLeft(group, now);

    final sections = <Widget>[
      GroupSummaryHeader(group: group, me: me),
      if (group.status == GroupStatus.hostNeeded)
        NbSystemMessage(
          text:
              '${l10n.group_host_needed_title}. '
              '${l10n.group_host_needed_body(minutesLeft)}',
          icon: NbIcons.clock,
          tone: NbSystemMessageTone.warning,
        ),
      if (me != null && me.itemUnavailable && !isOrdered)
        GroupItemUnavailableBanner(
          me: me,
          onReplace: () => unawaited(onEditItems(me)),
        ),
      if (awaiting.isNotEmpty)
        GroupHostConfirmations(
          members: awaiting,
          busyAction: state.busyAction,
          onConfirm: (member) => context.read<GroupBloc>().add(
            GroupEvent.confirmPayment(member.userId),
          ),
          onReject: (member) => context.read<GroupBloc>().add(
            GroupEvent.rejectPayment(member.userId),
          ),
        ),
      if (!isOrdered)
        GroupSplitCard(
          group: group,
          meId: meId,
          onMemberTap: (member) => unawaited(onMemberTap(group, member)),
        ),
      if (isHost && group.status == GroupStatus.open)
        GroupCartCard(
          group: group,
          meId: meId,
          onOpenPlatform: () => unawaited(onOpenPlatform(group)),
        ),
      if (me != null && canEditItems(group, me))
        GroupMyItemsCard(
          group: group,
          me: me,
          onEdit: () => unawaited(onEditItems(me)),
        ),
      if (me != null && isOrdered) GroupHandoverCard(group: group, me: me),
      GroupMeetingPointSection(
        group: group,
        onEdit: () => unawaited(onEditMeetingPoint(group)),
      ),
      GroupChatSection(group: group, meId: meId),
    ];

    return ListView.separated(
      controller: scroll,
      padding: const EdgeInsets.only(bottom: NbSpacing.lg),
      itemCount: sections.length,
      separatorBuilder: (_, _) => const SizedBox(height: NbSpacing.lg),
      itemBuilder: (_, index) => sections[index],
    );
  }
}
