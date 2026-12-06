import 'package:flutter/material.dart';

import '../../../core/theme/p_tokens.dart';
import 'p_label.dart';

/// Section header: a mono label on the left and an optional action on the right ("See all").
class PSectionHeading extends StatelessWidget {
  const PSectionHeading({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: PSpacing.xl, bottom: PSpacing.sm),
      child: Row(
        children: [
          Expanded(child: PLabel(title)),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: PLabel(actionLabel!, color: onAction == null ? null : context.p.text),
            ),
        ],
      ),
    );
  }
}
