/// Paths of bundled assets.
class AppAssets {
  AppAssets._();

  /// Exercise library seed (see web/scripts/normalize-exercisedb.mjs).
  static const String exercisesJson = 'assets/data/exercises.json';

  /// Muscle id -> 3D mesh names.
  static const String muscleMeshMap = 'assets/data/muscle_mesh_map.json';

  /// Built web visualizer (from ../web).
  static const String visualizerHtml = 'assets/web/index.html';

  static const String muscleModel = 'assets/models/muscular.glb';
}
