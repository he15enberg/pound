/// Form field validators. Return null when valid, or the error message.
class Validators {
  Validators._();

  static String? validateEmptyText(String? fieldName, String? value) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required.';
    return null;
  }

  /// Routine names: required, max 40 characters.
  static String? validateRoutineName(String? value) {
    final empty = validateEmptyText('Name', value);
    if (empty != null) return empty;
    if (value!.trim().length > 40) return 'Keep it under 40 characters.';
    return null;
  }

  /// Weight: a number from 0 to 1000.
  static String? validateWeight(String? value) {
    final v = double.tryParse((value ?? '').trim());
    if (v == null) return 'Enter a number.';
    if (v < 0 || v > 1000) return 'Enter 0 to 1000.';
    return null;
  }

  /// Reps / sets: a whole number from 1 to [max].
  static String? validateCount(String? value, {int max = 100}) {
    final v = int.tryParse((value ?? '').trim());
    if (v == null) return 'Enter a whole number.';
    if (v < 1 || v > max) return 'Enter 1 to $max.';
    return null;
  }
}
