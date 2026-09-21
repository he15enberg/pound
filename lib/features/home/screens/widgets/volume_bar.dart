import 'package:flutter/material.dart';
import 'package:pound/utils/constants/muscles.dart';
import 'package:pound/utils/theme/app_text_theme.dart';

class VolumeBar extends StatelessWidget {
  final MuscleId muscle;
  final double percent;
  final Color color;

  const VolumeBar({super.key, required this.muscle, required this.percent, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 76, child: Text(muscle.label, style: AppTextStyles.caption(theme.hintColor))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (percent / 100).clamp(0, 1),
                minHeight: 6,
                backgroundColor: theme.dividerColor,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
          SizedBox(
            width: 34,
            child: Text(
              '${percent.round()}%',
              textAlign: TextAlign.right,
              style: AppTextStyles.numeric(AppTextStyles.caption(theme.hintColor)),
            ),
          ),
        ],
      ),
    );
  }
}
