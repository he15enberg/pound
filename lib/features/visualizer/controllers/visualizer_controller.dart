import 'package:get/get.dart';
import 'package:pound/services/webview_bridge/visualizer_bridge.dart';
import 'package:pound/utils/constants/muscles.dart';

class VisualizerController extends GetxController {
  final List<MuscleId> primaryMuscles;
  final List<MuscleId> secondaryMuscles;

  VisualizerController({required this.primaryMuscles, required this.secondaryMuscles});

  final bridge = VisualizerBridge();
  final isReady = false.obs;
  final viewMode = '3d'.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    bridge.events.listen((event) {
      switch (event) {
        case BridgeReady():
          isReady.value = true;
          bridge.highlight(primary: primaryMuscles, secondary: secondaryMuscles);
          bridge.setViewMode(viewMode.value);
        case BridgeError(:final message):
          errorMessage.value = message;
      }
    });
  }

  void setViewMode(String mode) {
    viewMode.value = mode;
    if (isReady.value) bridge.setViewMode(mode);
  }

  @override
  void onClose() {
    bridge.dispose();
    super.onClose();
  }
}
