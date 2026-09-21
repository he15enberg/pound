import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:pound/features/visualizer/controllers/visualizer_controller.dart';
import 'package:pound/utils/constants/muscles.dart';

class VisualizerScreen extends StatelessWidget {
  final List<MuscleId> primaryMuscles;
  final List<MuscleId> secondaryMuscles;
  final String title;

  const VisualizerScreen({
    super.key,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      VisualizerController(primaryMuscles: primaryMuscles, secondaryMuscles: secondaryMuscles),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Obx(
              () => SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: '3d', label: Text('3D')),
                  ButtonSegment(value: '2d', label: Text('2D')),
                ],
                selected: {controller.viewMode.value},
                onSelectionChanged: (s) => controller.setViewMode(s.first),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: controller.bridge.controller),
          Obx(() {
            if (controller.isReady.value) return const SizedBox.shrink();
            return const Center(child: CircularProgressIndicator());
          }),
          Obx(() {
            final error = controller.errorMessage.value;
            if (error == null) return const SizedBox.shrink();
            return Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Material(
                color: Theme.of(context).colorScheme.error,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(error, style: const TextStyle(color: Colors.white)),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
