import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/p_tokens.dart';

/// Screen app bar: title (and optional subtitle), optional back arrow and actions.
class PAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PAppBar({super.key, this.title, this.subtitle, this.showBack = false, this.actions, this.onBack});

  final String? title;
  final String? subtitle;
  final bool showBack;
  final List<Widget>? actions;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: showBack ? 0 : PSpacing.page,
      leading: showBack ? IconButton(onPressed: onBack ?? Get.back, icon: const Icon(Iconsax.arrow_left)) : null,
      title: title == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title!),
                if (subtitle != null) Text(subtitle!, style: text.bodySmall),
              ],
            ),
      actions: [
        ...?actions,
        const SizedBox(width: PSpacing.sm),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(subtitle == null ? kToolbarHeight : kToolbarHeight + 8);
}
