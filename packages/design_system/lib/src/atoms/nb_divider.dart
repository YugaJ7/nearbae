import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/src/tokens/nb_context.dart';

/// 1 px `border/default` line.
class NbDivider extends StatelessWidget {
  const new({super.key, this.indent = 0, this.isStrong = false});

  final double indent;

  /// Uses `border/strong` and 2 px (section tops such as Order split).
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: indent),
      child: SizedBox(
        height: isStrong ? 2 : 1,
        width: double.infinity,
        child: ColoredBox(color: isStrong ? c.borderStrong : c.borderDefault),
      ),
    );
  }
}
