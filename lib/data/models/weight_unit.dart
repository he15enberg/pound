/// How weights are shown and entered. Storage is always kg.
enum WeightUnit {
  kg,
  lb;

  static WeightUnit fromName(String? v) => v == 'lb' ? lb : kg;
}
