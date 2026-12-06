import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/p_tokens.dart';
import '../../../core/theme/p_type.dart';
import '../../../data/models/set_kind.dart';
import '../../../data/models/weight_unit.dart';
import '../../../data/models/workout.dart';
import '../../../utils/formatters/formatters.dart';

/// Column widths shared by the header and the rows.
abstract final class SetColumns {
  static const set = 36.0;
  static const check = 44.0;
  static const prevFlex = 5;
  static const kgFlex = 4;
  static const repsFlex = 3;
  static const gap = 6.0;
}

/// One set: SET · PREV · KG · REPS · ✓. Swipe left to delete. Inputs edit in place.
class SetRow extends StatefulWidget {
  const SetRow({
    super.key,
    required this.set,
    required this.label,
    required this.previous,
    required this.unit,
    required this.onToggle,
    required this.onWeight,
    required this.onReps,
    required this.onKindTap,
    required this.onDelete,
    required this.onCopyPrevious,
  });

  final WorkoutSet set;

  /// "1", "2" … for normal sets, or the kind letter.
  final String label;
  final PrevSet? previous;
  final WeightUnit unit;
  final VoidCallback onToggle;
  final ValueChanged<double> onWeight;
  final ValueChanged<int> onReps;
  final VoidCallback onKindTap;
  final VoidCallback onDelete;
  final VoidCallback onCopyPrevious;

  @override
  State<SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<SetRow> {
  late final _kg = TextEditingController(text: _kgText);
  late final _reps = TextEditingController(text: _repsText);
  final _kgFocus = FocusNode();
  final _repsFocus = FocusNode();

  String get _kgText =>
      widget.set.weightKg <= 0 ? '' : Formatters.weight(widget.set.weightKg, widget.unit, withUnit: false);

  String get _repsText => widget.set.reps <= 0 ? '' : '${widget.set.reps}';

  @override
  void initState() {
    super.initState();
    for (final (f, c) in [(_kgFocus, _kg), (_repsFocus, _reps)]) {
      f.addListener(() {
        if (f.hasFocus) c.selection = TextSelection(baseOffset: 0, extentOffset: c.text.length);
      });
    }
  }

  @override
  void didUpdateWidget(SetRow old) {
    super.didUpdateWidget(old);
    // follow outside changes (copy previous, unit switch) unless the user is typing
    if (!_kgFocus.hasFocus && _kg.text != _kgText) _kg.text = _kgText;
    if (!_repsFocus.hasFocus && _reps.text != _repsText) _reps.text = _repsText;
  }

  @override
  void dispose() {
    _kg.dispose();
    _reps.dispose();
    _kgFocus.dispose();
    _repsFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final s = widget.set;
    final done = s.completed;
    final prev = widget.previous;
    final labelColor = done
        ? p.done
        : switch (s.kind) {
            SetKind.warmup => p.rest,
            SetKind.failure => p.danger,
            _ => p.textMuted,
          };

    return Dismissible(
      key: ValueKey('dismiss-${s.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => widget.onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: PSpacing.xl),
        color: p.danger,
        child: const Icon(Iconsax.trash, color: Colors.white, size: 20),
      ),
      child: AnimatedContainer(
        duration: PMotion.fast,
        color: done ? p.doneSoft : p.surface1,
        padding: const EdgeInsets.symmetric(horizontal: PSpacing.md, vertical: 5),
        child: Row(
          children: [
            SizedBox(
              width: SetColumns.set,
              child: InkWell(
                onTap: widget.onKindTap,
                borderRadius: BorderRadius.circular(PRadius.sm),
                child: SizedBox(
                  height: 36,
                  child: Center(
                    child: Text(
                      widget.label,
                      style: PType.numM.copyWith(color: labelColor, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: SetColumns.gap),
            Expanded(
              flex: SetColumns.prevFlex,
              child: GestureDetector(
                onTap: prev == null ? null : widget.onCopyPrevious,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  height: 36,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      prev == null
                          ? '—'
                          : '${Formatters.weight(prev.weightKg, widget.unit, withUnit: false)}×${prev.reps}',
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                      style: PType.numS.copyWith(color: p.textFaint),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: SetColumns.gap),
            Expanded(
              flex: SetColumns.kgFlex,
              child: _Input(
                controller: _kg,
                focus: _kgFocus,
                done: done,
                decimal: true,
                onChanged: (v) => widget.onWeight(double.tryParse(v.replaceAll(',', '.')) ?? 0),
              ),
            ),
            const SizedBox(width: SetColumns.gap),
            Expanded(
              flex: SetColumns.repsFlex,
              child: _Input(
                controller: _reps,
                focus: _repsFocus,
                done: done,
                decimal: false,
                onChanged: (v) => widget.onReps(int.tryParse(v) ?? 0),
              ),
            ),
            SizedBox(
              width: SetColumns.check,
              child: Center(
                child: GestureDetector(
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    widget.onToggle();
                  },
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(
                      child: AnimatedContainer(
                        duration: PMotion.fast,
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: done ? p.done : Colors.transparent,
                          borderRadius: BorderRadius.circular(PRadius.sm),
                          border: Border.all(color: done ? p.done : p.borderStrong, width: 1.5),
                        ),
                        child: done ? Icon(Icons.check_rounded, size: 18, color: p.onDone) : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Input extends StatelessWidget {
  const _Input({
    required this.controller,
    required this.focus,
    required this.done,
    required this.decimal,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final bool done;
  final bool decimal;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return AnimatedContainer(
      duration: PMotion.fast,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: done ? Colors.transparent : p.surface2,
        borderRadius: BorderRadius.circular(PRadius.sm),
      ),
      child: TextField(
        controller: controller,
        focusNode: focus,
        onChanged: onChanged,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(decimal ? r'^\d{0,4}([.,]\d{0,2})?' : r'^\d{0,3}'))],
        style: PType.numM.copyWith(color: p.text, fontWeight: FontWeight.w600, height: 1.2),
        cursorColor: p.text,
        decoration: InputDecoration.collapsed(
          hintText: '0',
          hintStyle: PType.numM.copyWith(color: p.textFaint, height: 1.2),
        ),
      ),
    );
  }
}
