/// The canonical muscle vocabulary — port of `web/src/data/muscles.ts`.
/// Every exercise's `targetMuscles`/`secondaryMuscles` strings are one of
/// these values (see web/scripts/normalize-exercisedb.mjs), and the 3D mesh
/// map (assets/data/muscle_mesh_map.json) keys against the same list.
enum MuscleId {
  abdominals,
  abductors,
  adductors,
  biceps,
  calves,
  chest,
  forearms,
  glutes,
  hamstrings,
  lats,
  lowerBack,
  middleBack,
  neck,
  quadriceps,
  shoulders,
  traps,
  triceps;

  /// The raw string used in JSON data (matches the JS `MuscleId` union).
  String get id {
    switch (this) {
      case MuscleId.lowerBack:
        return 'lower back';
      case MuscleId.middleBack:
        return 'middle back';
      default:
        return name;
    }
  }

  String get label {
    switch (this) {
      case MuscleId.abdominals:
        return 'Abs';
      case MuscleId.abductors:
        return 'Abductors';
      case MuscleId.adductors:
        return 'Adductors';
      case MuscleId.biceps:
        return 'Biceps';
      case MuscleId.calves:
        return 'Calves';
      case MuscleId.chest:
        return 'Chest';
      case MuscleId.forearms:
        return 'Forearms';
      case MuscleId.glutes:
        return 'Glutes';
      case MuscleId.hamstrings:
        return 'Hamstrings';
      case MuscleId.lats:
        return 'Lats';
      case MuscleId.lowerBack:
        return 'Lower back';
      case MuscleId.middleBack:
        return 'Middle back';
      case MuscleId.neck:
        return 'Neck';
      case MuscleId.quadriceps:
        return 'Quads';
      case MuscleId.shoulders:
        return 'Shoulders';
      case MuscleId.traps:
        return 'Traps';
      case MuscleId.triceps:
        return 'Triceps';
    }
  }

  static MuscleId? fromId(String value) {
    for (final m in MuscleId.values) {
      if (m.id == value) return m;
    }
    return null;
  }
}

/// Coarse muscle groups for filters and summaries.
enum MuscleGroup {
  chest('Chest', {MuscleId.chest}),
  back('Back', {MuscleId.lats, MuscleId.middleBack, MuscleId.lowerBack, MuscleId.traps}),
  shoulders('Shoulders', {MuscleId.shoulders}),
  arms('Arms', {MuscleId.biceps, MuscleId.triceps, MuscleId.forearms}),
  legs('Legs', {
    MuscleId.quadriceps,
    MuscleId.hamstrings,
    MuscleId.glutes,
    MuscleId.calves,
    MuscleId.adductors,
    MuscleId.abductors,
  }),
  core('Core', {MuscleId.abdominals});

  const MuscleGroup(this.label, this.muscles);

  final String label;
  final Set<MuscleId> muscles;
}
