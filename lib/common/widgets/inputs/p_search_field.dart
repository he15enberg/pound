import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/p_tokens.dart';

/// Rounded search input with a clear button.
class PSearchField extends StatefulWidget {
  const PSearchField({super.key, required this.onChanged, this.hint = 'Search', this.autofocus = false});

  final ValueChanged<String> onChanged;
  final String hint;
  final bool autofocus;

  @override
  State<PSearchField> createState() => _PSearchFieldState();
}

class _PSearchFieldState extends State<PSearchField> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return TextField(
      controller: _c,
      autofocus: widget.autofocus,
      onChanged: (v) {
        setState(() {});
        widget.onChanged(v);
      },
      textInputAction: TextInputAction.search,
      style: TextStyle(color: p.text, fontSize: 15),
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(Iconsax.search_normal_1, size: 18),
        suffixIcon: _c.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Iconsax.close_circle, size: 18),
                onPressed: () {
                  _c.clear();
                  setState(() {});
                  widget.onChanged('');
                },
              ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PRadius.pill),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PRadius.pill),
          borderSide: BorderSide(color: p.borderStrong),
        ),
      ),
    );
  }
}
