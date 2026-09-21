import 'package:flutter/material.dart';
import 'package:pound/utils/theme/app_text_theme.dart';

/// Circular rest-timer readout — same shape as the "REST 00:42" ring in
/// web/ui-concepts.html concept 03.
class RestTimerRing extends StatelessWidget {
  final int secondsRemaining;
  final int totalSeconds;

  const RestTimerRing({
    super.key,
    required this.secondsRemaining,
    required this.totalSeconds,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = totalSeconds == 0 ? 0.0 : secondsRemaining / totalSeconds;
    final minutes = (secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (secondsRemaining % 60).toString().padLeft(2, '0');

    return SizedBox(
      width: 132,
      height: 132,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: progress.clamp(0, 1),
              strokeWidth: 6,
              backgroundColor: theme.dividerColor,
              valueColor: AlwaysStoppedAnimation(theme.primaryColor),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$minutes:$seconds',
                style: AppTextStyles.numeric(AppTextStyles.h1(theme.colorScheme.onSurface)),
              ),
              const SizedBox(height: 24),
              Text('REST', style: AppTextStyles.label(theme.hintColor)),
            ],
          ),
        ],
      ),
    );
  }
}
