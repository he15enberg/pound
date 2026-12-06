import 'package:flutter/material.dart';

import '../../core/theme/p_tokens.dart';
import 'text/p_label.dart';

/// Centered icon + title + message, with an optional action. For empty lists and placeholders.
class PEmptyState extends StatelessWidget {
  const PEmptyState({super.key, required this.icon, required this.title, this.message, this.overline, this.action});

  final IconData icon;
  final String title;
  final String? message;

  /// Small mono label above the title ("COMING SOON").
  final String? overline;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(PSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: p.surface1,
                shape: BoxShape.circle,
                border: Border.all(color: p.border),
              ),
              child: Icon(icon, color: p.text, size: 24),
            ),
            const SizedBox(height: PSpacing.xl),
            if (overline != null) ...[PLabel(overline!), const SizedBox(height: PSpacing.sm)],
            Text(title, style: text.headlineSmall, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: PSpacing.sm),
              Text(
                message!,
                style: text.bodyMedium!.copyWith(color: p.textMuted),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: PSpacing.xxl), action!],
          ],
        ),
      ),
    );
  }
}
