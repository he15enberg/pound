import 'package:flutter/material.dart';

import '../../core/theme/p_tokens.dart';

/// Centered icon + title + message, with an optional action. For empty lists and placeholders.
class PEmptyState extends StatelessWidget {
  const PEmptyState({super.key, required this.icon, required this.title, this.message, this.action});

  final IconData icon;
  final String title;
  final String? message;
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
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: p.primarySoft, shape: BoxShape.circle),
              child: Icon(icon, color: p.primary, size: 28),
            ),
            const SizedBox(height: PSpacing.lg),
            Text(title, style: text.headlineSmall, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: PSpacing.sm),
              Text(
                message!,
                style: text.bodyMedium!.copyWith(color: p.textMuted),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: PSpacing.xl), action!],
          ],
        ),
      ),
    );
  }
}
