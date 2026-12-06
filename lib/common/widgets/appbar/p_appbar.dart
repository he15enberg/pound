import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/p_tokens.dart';
import '../text/p_label.dart';

/// Screen header. Top-level tabs use a large title with an optional mono overline
/// ("SAT · 6 DEC"); pushed screens use [showBack] with a normal-size title.
class PAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PAppBar({super.key, this.title, this.overline, this.showBack = false, this.actions, this.onBack});

  final String? title;

  /// Small mono label above a large title.
  final String? overline;
  final bool showBack;
  final List<Widget>? actions;
  final VoidCallback? onBack;

  bool get _large => !showBack;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: preferredSize.height,
      titleSpacing: showBack ? 0 : PSpacing.page,
      leading: showBack ? IconButton(onPressed: onBack ?? Get.back, icon: const Icon(Iconsax.arrow_left)) : null,
      title: title == null
          ? null
          : _large
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (overline != null) ...[PLabel(overline!), const SizedBox(height: PSpacing.sm)],
                Text(title!, style: text.headlineLarge),
              ],
            )
          : Text(title!),
      actions: [
        ...?actions,
        const SizedBox(width: PSpacing.md),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(_large ? (overline == null ? 72 : 88) : kToolbarHeight);
}
