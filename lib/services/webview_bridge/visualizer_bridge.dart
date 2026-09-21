import 'dart:async';
import 'dart:convert';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:pound/utils/constants/muscles.dart';

sealed class BridgeEvent {}

class BridgeReady extends BridgeEvent {}

class BridgeError extends BridgeEvent {
  final String message;
  BridgeError(this.message);
}

/// Owns the WebViewController and the JS<->Dart contract for the embedded
/// visualizer (built from ../web). This is the only place in the app that
/// talks to the WebView directly — features call the methods here, never
/// `controller.runJavaScript` themselves.
///
/// Contract (must match web/src/lib/native-bridge.ts):
///   Dart -> JS:  window.poundBridge.highlight(primaryIds, secondaryIds)
///                window.poundBridge.setViewMode('2d' | '3d')
///   JS -> Dart:  window.PoundBridge.postMessage('{"type":"ready"}')
///                window.PoundBridge.postMessage('{"type":"error","message":"..."}')
class VisualizerBridge {
  late final WebViewController controller;
  final _events = StreamController<BridgeEvent>.broadcast();

  Stream<BridgeEvent> get events => _events.stream;

  VisualizerBridge() {
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('PoundBridge', onMessageReceived: _onMessage)
      ..setNavigationDelegate(
        NavigationDelegate(
          // The app uses HashRouter (see web/src/main.tsx) precisely so this
          // works with no server: index.html always loads at "/" first,
          // then we jump straight to the chrome-free embed route.
          onPageFinished: (_) => controller.runJavaScript("window.location.hash = '#/embed';"),
        ),
      )
      ..loadFlutterAsset('assets/web/index.html');
  }

  void _onMessage(JavaScriptMessage message) {
    try {
      final data = jsonDecode(message.message) as Map<String, dynamic>;
      switch (data['type']) {
        case 'ready':
          _events.add(BridgeReady());
        case 'error':
          _events.add(BridgeError(data['message'] as String? ?? 'unknown error'));
      }
    } catch (_) {
      _events.add(BridgeError('Malformed message from visualizer: ${message.message}'));
    }
  }

  Future<void> highlight({
    required List<MuscleId> primary,
    required List<MuscleId> secondary,
  }) async {
    final primaryIds = jsonEncode(primary.map((m) => m.id).toList());
    final secondaryIds = jsonEncode(secondary.map((m) => m.id).toList());
    await controller.runJavaScript(
      'window.poundBridge && window.poundBridge.highlight($primaryIds, $secondaryIds);',
    );
  }

  Future<void> setViewMode(String mode) async {
    assert(mode == '2d' || mode == '3d');
    await controller.runJavaScript('window.poundBridge && window.poundBridge.setViewMode("$mode");');
  }

  void dispose() {
    _events.close();
  }
}
