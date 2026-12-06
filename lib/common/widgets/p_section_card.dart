import 'package:flutter/material.dart';

import '../../core/theme/p_tokens.dart';

/// Rounded surface card with a hairline border. The base container of most content.
class PSectionCard extends StatelessWidget {
  const PSectionCard({super.key, required this.child, this.padding = const EdgeInsets.all(PSpacing.lg), this.onTap});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Material(
      color: p.surface1,
      shape: RoundedRectangleBorder(
        borderRadius: PRadius.card,
        side: BorderSide(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
