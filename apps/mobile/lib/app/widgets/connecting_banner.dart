import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/status/server_status_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Non-blocking top banner shown while [ServerStatusCubit] is waking.
class ConnectingBanner extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select<ServerStatusCubit, ServerStatus>(
      (cubit) => cubit.state,
    );
    final isWaking = status == ServerStatus.waking;

    // Mounted above the Navigator (MaterialApp.builder), so it needs its own
    // transparent Material for text defaults; NbToast is already a live region.
    // Informational only: never block taps on the header underneath.
    return IgnorePointer(
      child: Material(
        type: MaterialType.transparency,
        child: AnimatedSwitcher(
          duration: NbMotion.durationOf(context, NbMotion.medium),
          switchInCurve: NbMotion.mediumCurve,
          switchOutCurve: NbMotion.mediumCurve,
          child: isWaking
              ? SafeArea(
                  bottom: false,
                  child: ResponsiveBody(
                    child: Padding(
                      padding: const EdgeInsets.only(top: NbSpacing.sm),
                      child: NbToast(
                        message: context.l10n.app_connecting_banner,
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}
