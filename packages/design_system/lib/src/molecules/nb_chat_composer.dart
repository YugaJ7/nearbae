import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/atoms/nb_icon_button.dart';
import 'package:nearbae_design_system/src/atoms/nb_icons.dart';
import 'package:nearbae_design_system/src/atoms/nb_input.dart';
import 'package:nearbae_design_system/src/tokens/nb_spacing.dart';

/// Chat composer: text field + 48 px send button (disabled when empty).
class NbChatComposer extends StatefulWidget {
  const new({
    required this.hint,
    required this.sendSemanticLabel,
    required this.onSend,
    super.key,
    this.controller,
    this.focusNode,
    this.maxLength,
    this.isEnabled = true,
  });

  final String hint;
  final String sendSemanticLabel;

  /// Called with the trimmed message when the send button or keyboard action
  /// is triggered. `null` disables sending.
  final ValueChanged<String>? onSend;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final int? maxLength;
  final bool isEnabled;

  @override
  State<NbChatComposer> createState() => _NbChatComposerState();
}

class _NbChatComposerState extends State<NbChatComposer> {
  TextEditingController? _ownedController;

  TextEditingController get _controller =>
      widget.controller ?? (_ownedController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant NbChatComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownedController)?.removeListener(
        _onTextChanged,
      );
      _controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _ownedController?.dispose();
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  bool get _canSend =>
      widget.isEnabled &&
      widget.onSend != null &&
      _controller.text.trim().isNotEmpty;

  void _handleSend() {
    if (!_canSend) return;
    final text = _controller.text.trim();
    widget.onSend?.call(text);
    if (widget.controller == null) {
      _ownedController?.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: NbInput(
            hint: widget.hint,
            controller: _controller,
            focusNode: widget.focusNode,
            maxLength: widget.maxLength,
            isEnabled: widget.isEnabled,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _handleSend(),
          ),
        ),
        const SizedBox(width: NbSpacing.sm),
        NbIconButton(
          icon: NbIcons.send,
          semanticLabel: widget.sendSemanticLabel,
          onPressed: _canSend ? _handleSend : null,
        ),
      ],
    );
  }
}
