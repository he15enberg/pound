import '../repositories/routine_repository.dart';

/// A ready-made routine: name and exercises (library ids) with targets.
class ProgramRoutine {
  const ProgramRoutine({required this.weekday, required this.name, required this.items});

  /// 1 (Mon) … 7 (Sun).
  final int weekday;
  final String name;
  final List<RoutineItem> items;
}

/// A weekly program: routines placed on weekdays.
class Program {
  const Program({required this.id, required this.name, required this.summary, required this.routines});

  final String id;
  final String name;
  final String summary;
  final List<ProgramRoutine> routines;
}

/// Built-in programs. Exercise ids are from assets/data/exercises.json (checked by a test).
abstract final class Programs {
  static const _big = 120; // rest after compound lifts
  static const _small = 75; // rest after isolation work

  static RoutineItem _x(String id, int sets, int reps, {int rest = _small}) =>
      RoutineItem(exerciseId: id, targetSets: sets, targetReps: reps, restSeconds: rest);

  /// Push / Pull / Legs twice a week, with machine and dumbbell versions of the hard barbell lifts.
  /// 3 sets each, 2–3 reps left in the tank; bring barbell lifts back after 6–8 weeks.
  static final beginnerPpl = Program(
    id: 'beginner-ppl',
    name: 'Beginner Push / Pull / Legs',
    summary: '6 days, Mon–Sat · each muscle twice a week · dumbbells and machines',
    routines: [
      ProgramRoutine(
        weekday: DateTime.monday,
        name: 'Push A · Chest',
        items: [
          _x('SpYC0Kp', 3, 8, rest: _big), // dumbbell bench press
          _x('znQUdHY', 3, 10, rest: _big), // dumbbell seated shoulder press
          _x('ns0SIbU', 3, 10), // dumbbell incline bench press
          _x('DsgkuIt', 3, 15), // dumbbell lateral raise
          _x('3ZflifB', 3, 12), // cable pushdown
        ],
      ),
      ProgramRoutine(
        weekday: DateTime.tuesday,
        name: 'Pull A · Back',
        items: [
          _x('LEprlgG', 3, 10, rest: _big), // cable lat pulldown
          _x('fUBheHs', 3, 10, rest: _big), // cable seated row
          _x('rR0LJzx', 3, 10, rest: _big), // dumbbell romanian deadlift
          _x('wqNPGCg', 3, 15), // cable rear delt row (rope), face-pull style
          _x('NbVPDMW', 3, 10), // dumbbell biceps curl
        ],
      ),
      ProgramRoutine(
        weekday: DateTime.wednesday,
        name: 'Legs A · Quads',
        items: [
          _x('yn8yg1r', 3, 10, rest: _big), // dumbbell goblet squat
          _x('2Qh2J1e', 3, 12, rest: _big), // sled 45° leg press
          _x('17lJ1kr', 3, 12), // lever lying leg curl
          _x('my33uHU', 3, 12), // lever leg extension
          _x('ykUOVze', 3, 15), // lever standing calf raise
        ],
      ),
      ProgramRoutine(
        weekday: DateTime.thursday,
        name: 'Push B · Shoulders',
        items: [
          _x('znQUdHY', 3, 8, rest: _big), // dumbbell seated shoulder press
          _x('T0yTjgW', 3, 10, rest: _big), // lever chest press
          _x('Pr9Rhf4', 3, 12), // cable standing fly
          _x('DsgkuIt', 3, 15), // dumbbell lateral raise
          _x('2IxROQ1', 3, 12), // cable overhead triceps extension (rope)
        ],
      ),
      ProgramRoutine(
        weekday: DateTime.friday,
        name: 'Pull B · Back',
        items: [
          _x('qdRxqCj', 3, 10, rest: _big), // cable pulldown (pro lat bar)
          _x('C0MA9bC', 3, 10, rest: _big), // dumbbell one arm bent-over row
          _x('7I6LNUG', 3, 12), // lever seated row
          _x('8DiFDVA', 3, 15), // dumbbell rear fly
          _x('slDvUAU', 3, 12), // dumbbell hammer curl
        ],
      ),
      ProgramRoutine(
        weekday: DateTime.saturday,
        name: 'Legs B · Glutes',
        items: [
          _x('qKBpF7I', 3, 10, rest: _big), // barbell glute bridge
          _x('IZVHb27', 3, 10, rest: _big), // walking lunge
          _x('2Qh2J1e', 3, 12, rest: _big), // sled 45° leg press
          _x('17lJ1kr', 3, 12), // lever lying leg curl
          _x('WhuFnR7', 3, 12), // lying leg raise flat bench
        ],
      ),
    ],
  );

  static final all = [beginnerPpl];
}
