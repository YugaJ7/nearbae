import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';
import 'package:nearbae_design_system/src/tokens/nb_radius.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Who sent a chat message.
enum ChatBubbleKind { incoming, outgoing, system }

/// Delivery state of an outgoing message (chat outbox, SPEC §8.5).
enum ChatBubbleDelivery { sent, pending, failed }

/// Chat bubble: incoming / outgoing / system (SPEC §9.5).
class ChatBubble extends StatelessWidget {
  const new({
    required this.kind,
    required this.text,
    super.key,
    this.header,
    this.delivery = ChatBubbleDelivery.sent,
    this.deliveryLabel,
  });

  final ChatBubbleKind kind;
  final String text;

  /// For example "Riya · 9:06 PM". Not shown on system messages.
  final String? header;
  final ChatBubbleDelivery delivery;

  /// Semantic label for a pending/failed tick, for example "Sending".
  final String? deliveryLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    if (kind == ChatBubbleKind.system) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: NbSpacing.sm),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: t.captionDefault.copyWith(color: c.textMuted),
          ),
        ),
      );
    }
    final isOutgoing = kind == ChatBubbleKind.outgoing;
    final head = header;
    final statusIcon = switch (delivery) {
      ChatBubbleDelivery.sent => null,
      ChatBubbleDelivery.pending => NbIcons.clock,
      ChatBubbleDelivery.failed => NbIcons.triangleAlert,
    };
    return Align(
      alignment: isOutgoing
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: 0.84,
        alignment: isOutgoing
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Align(
          alignment: isOutgoing
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isOutgoing ? c.bgSelected : c.bgRaised,
              borderRadius: NbRadius.all(NbRadius.lg),
            ),
            child: Padding(
              padding: const EdgeInsets.all(NbSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (head != null) ...[
                    Text(
                      head,
                      style: t.captionDefault.copyWith(color: c.textSecondary),
                    ),
                    const SizedBox(height: NbSpacing.xs),
                  ],
                  Text(
                    text,
                    style: t.bodyDefault.copyWith(color: c.textPrimary),
                  ),
                  if (statusIcon != null) ...[
                    const SizedBox(height: NbSpacing.xs),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: NbIcon(
                        statusIcon,
                        size: NbSpacing.lg,
                        color: delivery == ChatBubbleDelivery.failed
                            ? c.textDanger
                            : c.iconMuted,
                        semanticLabel: deliveryLabel,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
