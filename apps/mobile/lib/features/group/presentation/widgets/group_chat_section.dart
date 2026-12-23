import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/presentation/chat/chat_bloc.dart';
import 'package:nearbae/features/group/presentation/group_formatters.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Chat thread (oldest at the top) with "Show earlier messages", rendered
/// inside the group page's scroll view.
class GroupChatSection extends StatelessWidget {
  /// Creates a [GroupChatSection].
  const new({required this.group, required this.meId, super.key});

  /// Current group snapshot (for sender names).
  final Group group;

  /// Signed-in user id.
  final String meId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final t = context.nbText;

    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        if (state.isLoading && state.messages.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: NbSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: NbSizes.skeletonTitleWidthFactor,
                  child: NbSkeleton(height: NbSizes.skeletonTitleHeight),
                ),
                SizedBox(height: NbSpacing.sm),
                FractionallySizedBox(
                  widthFactor: NbSizes.skeletonSubtitleWidthFactor,
                  child: NbSkeleton(),
                ),
              ],
            ),
          );
        }
        final loadFailure = state.failure;
        if (state.messages.isEmpty && loadFailure != null) {
          return _LoadError(failure: loadFailure);
        }
        if (state.messages.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: NbSpacing.lg),
            child: Text(
              l10n.group_chat_empty,
              textAlign: TextAlign.center,
              style: t.bodyDefault.copyWith(color: c.textMuted),
            ),
          );
        }
        final chronological = state.messages.reversed.toList(growable: false);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.hasMore && state.nextBefore != null)
              NbButton(
                label: l10n.group_chat_load_older,
                variant: NbButtonVariant.text,
                isLoading: state.isLoadingOlder,
                onPressed: () =>
                    context.read<ChatBloc>().add(const ChatEvent.loadOlder()),
              ),
            for (final message in chronological)
              Padding(
                padding: const EdgeInsets.only(top: NbSpacing.sm),
                child: _MessageTile(group: group, meId: meId, message: message),
              ),
          ],
        );
      },
    );
  }
}

/// The thread could not be loaded: offline, server waking or another
/// failure, with a retry.
class _LoadError extends StatelessWidget {
  const new({required this.failure});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, title, body) = switch (failure) {
      NetworkFailure() => (NbIcons.wifiOff, l10n.error_network, null),
      ServerUnavailableFailure() => (
        NbIcons.clock,
        l10n.common_server_waking_title,
        l10n.error_server_waking,
      ),
      _ => (
        NbIcons.triangleAlert,
        failureMessage(l10n, failure, supportEmail: AppContact.supportEmail),
        null,
      ),
    };
    return Semantics(
      liveRegion: true,
      child: EmptyHint(
        icon: icon,
        title: title,
        body: body,
        actionLabel: l10n.common_retry,
        onAction: () => context.read<ChatBloc>().add(const ChatEvent.load()),
      ),
    );
  }
}

class _MessageTile extends StatelessWidget {
  const new({required this.group, required this.meId, required this.message});

  final Group group;
  final String meId;
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (message.type == ChatMessageType.system) {
      return NbSystemMessage(text: systemMessageText(l10n, message));
    }
    final isMine = message.senderId == null || message.senderId == meId;
    if (!isMine) {
      final name = memberName(group, message.senderId) ?? '?';
      final time = MaterialLocalizations.of(context)
          .formatTimeOfDay(TimeOfDay.fromDateTime(message.createdAt.toLocal()));
      return ChatBubble(
        kind: ChatBubbleKind.incoming,
        text: message.body,
        header: l10n.group_chat_sender_time(name, time),
      );
    }

    final bubble = ChatBubble(
      kind: ChatBubbleKind.outgoing,
      text: message.body,
      delivery: switch (message.delivery) {
        ChatMessageDelivery.sent => ChatBubbleDelivery.sent,
        ChatMessageDelivery.pending => ChatBubbleDelivery.pending,
        ChatMessageDelivery.failed => ChatBubbleDelivery.failed,
      },
      deliveryLabel: switch (message.delivery) {
        ChatMessageDelivery.sent => null,
        ChatMessageDelivery.pending => l10n.group_chat_pending,
        ChatMessageDelivery.failed => l10n.group_chat_failed,
      },
    );
    final clientId = message.clientMessageId;
    if (message.delivery != ChatMessageDelivery.failed || clientId == null) {
      return bubble;
    }
    return Semantics(
      button: true,
      label: l10n.group_chat_failed,
      child: NbPressable(
        onTap: () => context.read<ChatBloc>().add(
          ChatEvent.retryFailed(clientMessageId: clientId),
        ),
        child: bubble,
      ),
    );
  }
}
