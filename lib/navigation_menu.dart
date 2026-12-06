import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pound/data/local/models/workout_session.dart';
import 'package:pound/data/local/repositories/routine_repository.dart';
import 'package:pound/data/local/repositories/session_repository.dart';
import 'package:pound/features/exercise_library/screens/exercise_library_screen.dart';
import 'package:pound/features/history/screens/history_screen.dart';
import 'package:pound/features/home/screens/home_screen.dart';
import 'package:pound/features/profile/screens/profile_screen.dart';
import 'package:pound/features/routines/screens/routines_screen.dart';
import 'package:pound/features/workout_session/screens/workout_session_screen.dart';
import 'package:pound/utils/theme/app_text_theme.dart';

/// Drives both the 4 real tab destinations and the raised center
/// Start/Resume button's state — see plans/06-screen-structure.md
/// "Navigation shell".
class NavigationController extends GetxController {
  final SessionRepository _sessionRepo = Get.find();
  final RoutineRepository _routineRepo = Get.find();

  final selectedIndex = 0.obs;
  final hasActiveSession = false.obs;
  final activeSession = Rxn<WorkoutSession>();

  void changeIndex(int index) => selectedIndex.value = index;

  @override
  void onInit() {
    super.onInit();
    refreshActiveSession();
  }

  Future<void> refreshActiveSession() async {
    final session = await _sessionRepo.activeSession();
    activeSession.value = session;
    hasActiveSession.value = session != null;
  }

  /// Tapping the raised center button: resumes the in-progress session if
  /// one exists, otherwise opens the routine picker to start a new one.
  Future<void> resumeOrStart() async {
    await refreshActiveSession();
    final session = activeSession.value;
    if (session == null) {
      Get.to(() => const RoutinesScreen());
      return;
    }

    var name = session.name;
    List<String> ids;
    if (session.routineId != null) {
      final routine = await _routineRepo.byId(session.routineId!);
      if (routine != null) {
        name = routine.name;
        ids = routine.exerciseIds;
      } else {
        ids = await _sessionRepo.exerciseIdsForSession(session.id);
      }
    } else {
      ids = await _sessionRepo.exerciseIdsForSession(session.id);
    }
    if (ids.isEmpty) return;

    Get.to(() => WorkoutSessionScreen(routineName: name, exerciseIds: ids, resumeSessionId: session.id));
  }
}

/// Bottom-nav shell: Home / Body / [raised Start-Resume] / History / Profile
/// (plans/06-screen-structure.md). Routines and active workout sessions are
/// reached by tapping the raised button, not their own tab.
class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavigationController());

    final screens = const [
      HomeScreen(),
      ExerciseLibraryScreen(),
      HistoryScreen(),
      ProfileScreen(),
    ];

    return Obx(
      () => Scaffold(
        body: IndexedStack(index: controller.selectedIndex.value, children: screens),
        bottomNavigationBar: _TabBar(controller: controller),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  final NavigationController controller;

  const _TabBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resuming = controller.hasActiveSession.value;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          padding: EdgeInsets.fromLTRB(6, 10, 6, MediaQuery.of(context).padding.bottom + 10),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            border: Border(top: BorderSide(color: theme.dividerColor)),
          ),
          child: Row(
            children: [
              _tab(context, Icons.home_outlined, 'Home', 0),
              _tab(context, Icons.accessibility_new_outlined, 'Body', 1),
              const Expanded(child: SizedBox()), // gap under the raised button
              _tab(context, Icons.history, 'History', 2),
              _tab(context, Icons.person_outline, 'Profile', 3),
            ],
          ),
        ),
        Positioned(
          top: -24,
          child: Column(
            children: [
              _StartButton(
                resuming: resuming,
                onTap: controller.resumeOrStart,
              ),
              const SizedBox(height: 4),
              Text(
                resuming ? 'Resume' : 'Start',
                style: AppTextStyles.label(theme.hintColor).copyWith(fontSize: 9),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tab(BuildContext context, IconData icon, String label, int index) {
    final theme = Theme.of(context);
    final active = controller.selectedIndex.value == index;
    final color = active ? theme.colorScheme.onSurface : theme.hintColor;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => controller.changeIndex(index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(label, style: AppTextStyles.label(color).copyWith(fontSize: 9.5)),
          ],
        ),
      ),
    );
  }
}

class _StartButton extends StatefulWidget {
  final bool resuming;
  final VoidCallback onTap;

  const _StartButton({required this.resuming, required this.onTap});

  @override
  State<_StartButton> createState() => _StartButtonState();
}

class _StartButtonState extends State<_StartButton> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    if (widget.resuming) _pulse.repeat();
  }

  @override
  void didUpdateWidget(covariant _StartButton old) {
    super.didUpdateWidget(old);
    if (widget.resuming && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!widget.resuming) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = theme.colorScheme.primary;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          final t = widget.resuming ? _pulse.value : 0.0;
          final ringOpacity = (1 - t).clamp(0.0, 1.0) * 0.45;
          final ringSpread = t * 14;
          return Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: brand,
              border: Border.all(color: theme.scaffoldBackgroundColor, width: 4),
              boxShadow: [
                BoxShadow(color: brand.withValues(alpha: 0.5), blurRadius: 20, offset: const Offset(0, 8)),
                if (widget.resuming)
                  BoxShadow(
                    color: brand.withValues(alpha: ringOpacity),
                    blurRadius: 0,
                    spreadRadius: ringSpread,
                  ),
              ],
            ),
            child: child,
          );
        },
        child: Icon(
          widget.resuming ? Icons.play_arrow_rounded : Icons.add_rounded,
          color: Colors.white,
          size: 26,
        ),
      ),
    );
  }
}
