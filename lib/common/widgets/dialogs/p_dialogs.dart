import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../button/p_button.dart';

/// Confirm and number-input dialogs, plus a helper for bottom sheets.
abstract final class PDialogs {
  /// Yes/no question. [destructive] makes the confirm button red. Returns true on confirm.
  static Future<bool> confirm({
    required String title,
    String? message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool destructive = false,
  }) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text(title),
        content: message == null ? null : Text(message),
        actionsPadding: const EdgeInsets.fromLTRB(PSpacing.xxl, 0, PSpacing.xxl, PSpacing.xl),
        actions: [
          Row(
            children: [
              Expanded(
                child: PButton(
                  label: cancelLabel,
                  kind: PButtonKind.secondary,
                  onPressed: () => Get.back(result: false),
                ),
              ),
              const SizedBox(width: PSpacing.sm),
              Expanded(
                child: PButton(
                  label: confirmLabel,
                  kind: destructive ? PButtonKind.danger : PButtonKind.primary,
                  onPressed: () => Get.back(result: true),
                ),
              ),
            ],
          ),
        ],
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
