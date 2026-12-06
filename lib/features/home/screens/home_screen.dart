import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pound/common/widgets/kit/kicker.dart';
import 'package:pound/common/widgets/kit/pill_button.dart';
import 'package:pound/common/widgets/motion/pressable.dart';
import 'package:pound/common/widgets/motion/rise_in.dart';
import 'package:pound/common/widgets/motion/rolling_number.dart';
import 'package:pound/features/home/controllers/home_controller.dart';
import 'package:pound/features/home/screens/widgets/volume_bar.dart';
import 'package:pound/features/history/screens/history_screen.dart';
import 'package:pound/features/profile/screens/profile_screen.dart';
import 'package:pound/features/routines/screens/routines_screen.dart';
import 'package:pound/features/workout_session/screens/workout_session_screen.dart';
import 'package:pound/navigation_menu.dart';
import 'package:pound/utils/constants/muscles.dart';
import 'package:pound/utils/theme/app_colors.dart';
import 'package:pound/utils/theme/app_text_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());

    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          final muscleColors = MuscleColors.of(context);
          final routine = controller.upNextRoutine.value;

          final sections = <Widget>[
            _TopBar(streakDays: controller.streakDays.value),
            _HeroCard(
              routineName: routine?.name,
              exerciseCount: routine?.exerciseIds.length,
              onStart: () => Get.to(() => WorkoutSessionScreen(
                    routineName: routine?.name ?? 'Freestyle',
                    exerciseIds: routine?.exerciseIds ?? const [],
                  )),
              onBuildRoutine: () => Get.to(() => const RoutinesScreen()),
            ),
            _WeekStrip(recentDays: controller.recentSessionDays),
            _StatRow(
              sessionsThisWeek: controller.sessionsThisWeek.value,
              volumeKg: controller.volumeThisWeekKg.value,
              musclesWorked: controller.muscleVolumePercent.length,
            ),
            _Heatmap(counts: controller.heatmapCounts),
            if (controller.muscleVolumePercent.isNotEmpty)
              _MuscleVolumeSection(
                entries: controller.muscleVolumePercent.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value)),
                muscleColors: muscleColors,
              ),
            _FoldersRow(
              routinesCount: controller.routinesCount.value,
              historyCount: controller.historyCount.value,
            ),
          ];

          return RefreshIndicator(
            onRefresh: () async {
              await controller.load();
              if (Get.isRegistered<NavigationController>()) {
                Get.find<NavigationController>().refreshActiveSession();
              }
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                for (final w in riseList(sections)) ...[w, const SizedBox(height: 18)],
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final int streakDays;

  const _TopBar({required this.streakDays});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateFormat('EEE, MMM d').format(DateTime.now()).toUpperCase();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Kicker(today),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_fire_department, size: 14, color: Colors.orange),
              const SizedBox(width: 4),
              RollingNumber(
                text: '$streakDays',
                style: AppTextStyles.label(theme.colorScheme.onSurface).copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String? routineName;
  final int? exerciseCount;
  final VoidCallback onStart;
  final VoidCallback onBuildRoutine;

  const _HeroCard({
    required this.routineName,
    required this.exerciseCount,
    required this.onStart,
    required this.onBuildRoutine,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = theme.colorScheme.primary;
    final primaryMuscle = MuscleColors.of(context).primary;
    final hasRoutine = routineName != null;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [theme.cardTheme.color ?? AppColors.darkCard, theme.scaffoldBackgroundColor],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -50,
            right: -40,
            child: _blob(140, brand.withValues(alpha: 0.35)),
          ),
          Positioned(
            bottom: -40,
            left: -30,
            child: _blob(100, primaryMuscle.withValues(alpha: 0.3)),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Kicker(hasRoutine ? "today's routine" : 'no routine yet'),
                const SizedBox(height: 4),
                Text(
                  hasRoutine ? routineName! : 'Build a routine',
                  style: AppTextStyles.h1(theme.colorScheme.onSurface),
                ),
                const SizedBox(height: 2),
                Text(
                  hasRoutine ? '$exerciseCount exercises' : 'Pick exercises to get started',
                  style: AppTextStyles.caption(theme.hintColor),
                ),
                const SizedBox(height: 16),
                PillButton(
                  label: hasRoutine ? 'Start Workout' : 'Build a routine',
                  icon: Icon(hasRoutine ? Icons.play_arrow_rounded : Icons.add_rounded, size: 16, color: Colors.white),
                  onTap: hasRoutine ? onStart : onBuildRoutine,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );
}

class _WeekStrip extends StatelessWidget {
  final Set<DateTime> recentDays;

  const _WeekStrip({required this.recentDays});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        final day = monday.add(Duration(days: i));
        final isToday = day == today;
        final isDone = recentDays.contains(day);
        final isFuture = day.isAfter(today);

        Color bg;
        Color fg;
        Border? border;
        if (isDone) {
          bg = theme.colorScheme.primary;
          fg = Colors.white;
        } else if (isToday) {
          bg = Colors.transparent;
          fg = theme.colorScheme.onSurface;
          border = Border.all(color: theme.colorScheme.primary, width: 2);
        } else {
          bg = Colors.transparent;
          fg = theme.hintColor;
          border = Border.all(color: theme.dividerColor);
        }

        return Column(
          children: [
            Text(DateFormat('E').format(day).substring(0, 1), style: AppTextStyles.caption(theme.hintColor).copyWith(fontSize: 9.5)),
            const SizedBox(height: 6),
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: bg, border: border),
              child: isDone
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : Text(
                      '${day.day}',
                      style: AppTextStyles.label(isFuture ? theme.hintColor.withValues(alpha: 0.6) : fg).copyWith(fontSize: 10.5),
                    ),
            ),
          ],
        );
      }),
    );
  }
}

class _StatRow extends StatelessWidget {
  final int sessionsThisWeek;
  final double volumeKg;
  final int musclesWorked;

  const _StatRow({required this.sessionsThisWeek, required this.volumeKg, required this.musclesWorked});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _StatTile(text: '$sessionsThisWeek', label: 'This week')),
        const SizedBox(width: 10),
        Expanded(child: _StatTile(text: '${(volumeKg / 1000).toStringAsFixed(1)}t', label: 'Volume')),
        const SizedBox(width: 10),
        Expanded(child: _StatTile(text: '$musclesWorked', label: 'Muscles worked')),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String text;
  final String label;

  const _StatTile({required this.text, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(14),
        color: theme.cardTheme.color,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RollingNumber(text: text, style: AppTextStyles.h3(theme.colorScheme.onSurface)),
          const SizedBox(height: 2),
          Text(label.toUpperCase(), style: AppTextStyles.label(theme.hintColor).copyWith(fontSize: 9.5)),
        ],
      ),
    );
  }
}

class _Heatmap extends StatelessWidget {
  final List<int> counts;

  const _Heatmap({required this.counts});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = theme.colorScheme.primary;
    final cells = counts.isEmpty ? List.filled(14, 0) : counts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Kicker('Last 14 days'),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final count in cells)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: count == 0
                            ? theme.cardTheme.color
                            : Color.lerp(theme.cardTheme.color, brand, (count / 3).clamp(0.3, 1.0)),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _MuscleVolumeSection extends StatelessWidget {
  final List<MapEntry<MuscleId, double>> entries;
  final MuscleColors muscleColors;

  const _MuscleVolumeSection({required this.entries, required this.muscleColors});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Kicker('Weekly muscle volume'),
        const SizedBox(height: 8),
        for (final entry in entries)
          VolumeBar(
            muscle: entry.key,
            percent: entry.value,
            color: entry.value > 60 ? muscleColors.primary : muscleColors.secondary,
          ),
      ],
    );
  }
}

class _FoldersRow extends StatelessWidget {
  final int routinesCount;
  final int historyCount;

  const _FoldersRow({required this.routinesCount, required this.historyCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _FolderTile(
            title: 'Routines',
            count: '$routinesCount saved',
            onTap: () => Get.to(() => const RoutinesScreen()),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _FolderTile(
            title: 'History',
            count: '$historyCount sessions',
            onTap: () => Get.to(() => const HistoryScreen()),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _FolderTile(
            title: 'Profile',
            count: 'Settings',
            onTap: () => Get.to(() => const ProfileScreen()),
          ),
        ),
      ],
    );
  }
}

class _FolderTile extends StatelessWidget {
  final String title;
  final String count;
  final VoidCallback onTap;

  const _FolderTile({required this.title, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: theme.dividerColor),
          borderRadius: BorderRadius.circular(12),
          color: theme.cardTheme.color,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: AppTextStyles.body(theme.colorScheme.onSurface).copyWith(fontSize: 11.5, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(count, style: AppTextStyles.caption(theme.hintColor).copyWith(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
