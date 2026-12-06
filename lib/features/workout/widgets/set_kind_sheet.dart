import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../common/widgets/text/p_label.dart';
import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../data/models/set_kind.dart';

/// Result of [SetKindSheet]: a kind, or `delete: true`.
typedef SetKindChoice = ({SetKind? kind, bool delete});

/// Change a set's type (normal / warm-up / drop / failure) or delete it.
class SetKindSheet extends StatelessWidget {
  const SetKindSheet({super.key, required this.current});

  final SetKind current;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final text = Theme.of(context).textTheme;

    Color kindColor(SetKind k) => switch (k) {
      SetKind.warmup => p.rest,
      SetKind.failure => p.danger,
      _ => p.text,
    };

    String? hint(SetKind k) => switch (k) {
      SetKind.warmup => "Doesn't count towards volume or records",
      SetKind.drop => 'Lighter weight straight after a set',
      SetKind.failure => 'Taken to failure',
      SetKind.normal => null,
    };

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(PSpacing.page, 0, PSpacing.page, PSpacing.sm),
            child: PLabel('Set type'),
          ),
          for (final k in SetKind.values)
            ListTile(
              onTap: () => Get.back(result: (kind: k, delete: false)),
              leading: SizedBox(
                width: 28,
                child: Center(
                  child: Text(
                    k == SetKind.normal ? '1' : k.letter,
                    style: PType.numM.copyWith(fontWeight: FontWeight.w600, color: kindColor(k)),
                  ),
                ),
              ),
              title: Text(k.label, style: text.titleSmall),
              subtitle: hint(k) == null ? null : Text(hint(k)!),
              trailing: k == current ? Icon(Icons.check_rounded, color: p.text, size: 20) : null,
            ),
          Divider(height: PSpacing.lg, color: p.border),
          ListTile(
            onTap: () => Get.back(result: (kind: null, delete: true)),
            leading: SizedBox(width: 28, child: Icon(Iconsax.trash, color: p.danger, size: 20)),
            title: Text('Delete set', style: text.titleSmall!.copyWith(color: p.danger)),
          ),
          const SizedBox(height: PSpacing.sm),
        ],
      ),
    );
  }
}
