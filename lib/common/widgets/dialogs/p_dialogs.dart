import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import 'package:iconsax/iconsax.dart';

import '../button/p_button.dart';

/// Confirm and number-input dialogs, plus a helper for bottom sheets.
abstract final class PDialogs {
  /// Yes/no question as a bottom sheet: optional icon, title, message, then full-width stacked buttons
  /// (the action on top, solid red when [destructive]; cancel below). Returns true on confirm.
  static Future<bool> confirm({
    required String title,
    String? message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool destructive = false,
    IconData? icon,
  }) async {
    final ok = await sheet<bool>(
      _ConfirmSheet(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
        icon: icon ?? (destructive ? Iconsax.trash : null),
      ),
    );
    return ok ?? false;
  }

  /// Asks for a number. Returns null when cancelled or empty.
  static Future<double?> number({required String title, double? initial, String? suffix, bool decimal = true}) {
    String fmt(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    final c = TextEditingController(text: initial == null || initial <= 0 ? '' : fmt(initial));
    void submit() => Get.back(result: double.tryParse(c.text.replaceAll(',', '.')));
    return Get.dialog<double>(
      AlertDialog(
        title: Text(title),
        content: TextField(
          controller: c,
          autofocus: true,
          textAlign: TextAlign.center,
          style: PType.numL,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(decimal ? r'[0-9.,]' : r'[0-9]'))],
          onSubmitted: (_) => submit(),
          decoration: InputDecoration(suffixText: suffix),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(PSpacing.xxl, 0, PSpacing.xxl, PSpacing.xl),
        actions: [
          Row(
            children: [
              Expanded(
                child: PButton(label: 'Cancel', kind: PButtonKind.secondary, onPressed: () => Get.back()),
              ),
              const SizedBox(width: PSpacing.sm),
              Expanded(
                child: PButton(label: 'Done', onPressed: submit),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Asks for a line of text. Returns null when cancelled; '' when cleared.
  static Future<String?> text({required String title, String? initial, String hint = '', int maxLength = 200}) {
    final c = TextEditingController(text: initial ?? '');
    void submit() => Get.back(result: c.text.trim());
    return Get.dialog<String>(
      AlertDialog(
        title: Text(title),
        content: TextField(
          controller: c,
          autofocus: true,
          maxLength: maxLength,
          minLines: 1,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: hint, counterText: ''),
          onSubmitted: (_) => submit(),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(PSpacing.xxl, 0, PSpacing.xxl, PSpacing.xl),
        actions: [
          Row(
            children: [
              Expanded(
                child: PButton(label: 'Cancel', kind: PButtonKind.secondary, onPressed: () => Get.back()),
              ),
              const SizedBox(width: PSpacing.sm),
              Expanded(
                child: PButton(label: 'Save', onPressed: submit),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Several choices as stacked buttons; returns the chosen value, or null when dismissed.
  static Future<T?> choose<T>({
    required String title,
    String? message,
    required List<({String label, T value, PButtonKind kind})> options,
  }) => sheet<T>(
    SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(PSpacing.page, 0, PSpacing.page, PSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(Get.context!).textTheme.headlineSmall),
            if (message != null) ...[
              const SizedBox(height: PSpacing.sm),
              Text(
                message,
                style: Theme.of(Get.context!).textTheme.bodyMedium!.copyWith(color: Get.context!.p.textMuted),
              ),
            ],
            const SizedBox(height: PSpacing.xl),
            for (final o in options) ...[
              PButton(
                label: o.label,
                kind: o.kind,
                expand: true,
                onPressed: () => Get.back(result: o.value),
              ),
              const SizedBox(height: PSpacing.sm),
            ],
          ],
        ),
      ),
    ),
  );

  /// Modal bottom sheet sized to its content (scrollable when tall).
  static Future<T?> sheet<T>(Widget child) => showModalBottomSheet<T>(
    context: Get.context!,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => child,
  );
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
    required this.icon,
  });

  final String title;
  final String? message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;
    final tint = destructive ? p.danger : p.text;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(PSpacing.xxl, 0, PSpacing.xxl, PSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (icon != null) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: destructive ? p.dangerSoft : p.surface2,
                    shape: BoxShape.circle,
                    border: Border.all(color: destructive ? p.danger.withValues(alpha: 0.25) : p.border),
                  ),
                  child: Icon(icon, size: 20, color: tint),
                ),
              ),
              const SizedBox(height: PSpacing.lg),
            ],
            Text(title, style: text.headlineSmall),
            if (message != null) ...[
              const SizedBox(height: PSpacing.sm),
              Text(message!, style: text.bodyMedium!.copyWith(color: p.textMuted)),
            ],
            const SizedBox(height: PSpacing.xxl),
            PButton(
              label: confirmLabel,
              kind: destructive ? PButtonKind.dangerSolid : PButtonKind.primary,
              expand: true,
              onPressed: () => Get.back(result: true),
            ),
            const SizedBox(height: PSpacing.sm),
            PButton(
              label: cancelLabel,
              kind: PButtonKind.secondary,
              expand: true,
              onPressed: () => Get.back(result: false),
            ),
          ],
        ),
      ),
    );
  }
}
