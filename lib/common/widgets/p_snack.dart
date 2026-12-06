import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../core/theme/p_tokens.dart';

enum PSnackKind { success, info, warning, error }

/// Pound's snackbar: a floating rounded card with a tinted icon, the message, and an optional action.
abstract final class PSnack {
  static void show(
    BuildContext context,
    String message, {
    PSnackKind kind = PSnackKind.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        build(context, message, kind: kind, actionLabel: actionLabel, onAction: onAction, duration: duration),
      );
  }

  static SnackBar build(
    BuildContext context,
    String message, {
    PSnackKind kind = PSnackKind.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final (icon, tint) = switch (kind) {
      PSnackKind.success => (Iconsax.tick_circle, p.success),
      PSnackKind.info => (Iconsax.info_circle, p.primary),
      PSnackKind.warning => (Iconsax.warning_2, p.warning),
      PSnackKind.error => (Iconsax.close_circle, p.error),
    };
    final hasAction = actionLabel != null && onAction != null;
    return SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.surfaceRaised,
      elevation: 6,
      margin: const EdgeInsets.fromLTRB(PSpacing.lg, 0, PSpacing.lg, PSpacing.lg),
      padding: EdgeInsets.fromLTRB(PSpacing.md, PSpacing.sm, hasAction ? PSpacing.xs : PSpacing.lg, PSpacing.sm),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PRadius.lg),
        side: BorderSide(color: p.border),
      ),
      duration: duration ?? (hasAction ? const Duration(seconds: 5) : const Duration(milliseconds: 2500)),
      content: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: tint.withValues(alpha: 0.16), shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: tint),
          ),
          const SizedBox(width: PSpacing.md),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium!.copyWith(color: p.textPrimary, fontWeight: FontWeight.w500),
            ),
          ),
          if (hasAction)
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                onAction();
              },
              child: Text(actionLabel),
            ),
        ],
      ),
    );
  }
}
