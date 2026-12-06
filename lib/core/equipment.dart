/// Coarse equipment groups for the exercise filter. Values are the raw strings in exercises.json.
enum EquipmentGroup {
  barbell('Barbell', {'barbell', 'ez barbell', 'olympic barbell', 'trap bar'}),
  dumbbell('Dumbbell', {'dumbbell'}),
  cable('Cable', {'cable', 'rope'}),
  machine('Machine', {'leverage machine', 'smith machine', 'sled machine', 'assisted'}),
  bodyweight('Bodyweight', {'body weight', 'weighted'}),
  kettlebell('Kettlebell', {'kettlebell'}),
  band('Band', {'band', 'resistance band'});

  const EquipmentGroup(this.label, this.raw);

  final String label;
  final Set<String> raw;

  bool matches(Iterable<String> equipments) => equipments.any(raw.contains);
}
