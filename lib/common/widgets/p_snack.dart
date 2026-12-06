import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../core/theme/p_tokens.dart';

enum PSnackKind { success, info, warning, error }

/// Floating snackbar: a small status icon, the message, and an optional action.
/// Greyscale card; only the icon carries colour.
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
    final (icon, tint) = switch (kind) {
      PSnackKind.success => (Iconsax.tick_circle, p.done),
      PSnackKind.info => (Iconsax.info_circle, p.text),
      PSnackKind.warning => (Iconsax.warning_2, p.rest),
      PSnackKind.error => (Iconsax.close_circle, p.danger),
    };
    final hasAction = actionLabel != null && onAction != null;
    return SnackBar(
      margin: const EdgeInsets.fromLTRB(PSpacing.lg, 0, PSpacing.lg, PSpacing.lg),
      padding: EdgeInsets.fromLTRB(PSpacing.lg, PSpacing.md, hasAction ? PSpacing.xs : PSpacing.lg, PSpacing.md),
      duration: duration ?? (hasAction ? const Duration(seconds: 5) : const Duration(milliseconds: 2500)),
      content: Row(
        children: [
          Icon(icon, size: 18, color: tint),
          const SizedBox(width: PSpacing.md),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.text, fontWeight: FontWeight.w500),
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
