import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pound/features/history/controllers/history_controller.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HistoryController());
    final dateFormat = DateFormat('EEE, MMM d');

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Personal records', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            if (controller.personalRecords.isEmpty) const Text('No personal records yet.'),
            for (final pr in controller.personalRecords)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(controller.exerciseNames[pr.exerciseId] ?? pr.exerciseId),
                  subtitle: Text('${pr.bestWeightKg.toStringAsFixed(1)} kg × ${pr.repsAtBest}'),
                  trailing: Text(dateFormat.format(pr.achievedAt)),
                ),
              ),
            const SizedBox(height: 24),
            Text('Past sessions', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            if (controller.sessions.isEmpty) const Text('No completed workouts yet.'),
            for (final session in controller.sessions)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(session.name),
                  subtitle: Text(dateFormat.format(session.startedAt)),
                  trailing: session.duration == null
                      ? null
                      : Text('${session.duration!.inMinutes} min'),
                ),
              ),
          ],
        );
      }),
    );
  }
}
