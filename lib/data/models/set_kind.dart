/// What a logged set was. Warm-ups don't count towards volume or records.
enum SetKind {
  normal('', 'Normal set'),
  warmup('W', 'Warm-up'),
  drop('D', 'Drop set'),
  failure('F', 'To failure');

  const SetKind(this.letter, this.label);

  /// Shown in the SET column instead of a number ('' for normal sets).
  final String letter;
  final String label;

  bool get countsTowardsStats => this != warmup;
}
