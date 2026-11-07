import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bottomNavVisibleProvider =
    NotifierProvider<BottomNavVisibleNotifier, bool>(BottomNavVisibleNotifier.new);

class BottomNavVisibleNotifier extends Notifier<bool> {
  static const double topSnapThreshold = 24;
  /// React to small finger movements (px per update).
  static const double deltaThreshold = 2.5;

  double? _lastPixels;

  @override
  bool build() => true;

  void show() {
    if (!state) state = true;
  }

  void hide() {
    if (state) state = false;
  }

  void resetTracking() {
    _lastPixels = null;
    show();
  }

  void updateFromScrollPosition(ScrollPosition position) {
    _applyDelta(position.pixels, position.minScrollExtent);
  }

  void handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return;

    final metrics = notification.metrics;
    var delta = 0.0;

    if (notification is ScrollUpdateNotification) {
      if (notification.scrollDelta != null) {
        delta = notification.scrollDelta!;
      } else if (_lastPixels != null) {
        delta = metrics.pixels - _lastPixels!;
      }
    } else if (notification is ScrollEndNotification && _lastPixels != null) {
      delta = metrics.pixels - _lastPixels!;
    } else {
      return;
    }

    _applyDelta(metrics.pixels, metrics.minScrollExtent, delta: delta);
  }

  void _applyDelta(
    double pixels,
    double minExtent, {
    double? delta,
  }) {
    if (pixels <= minExtent + topSnapThreshold) {
      show();
      _lastPixels = pixels;
      return;
    }

    final effectiveDelta = delta ??
        (_lastPixels == null ? 0 : pixels - _lastPixels!);
    _lastPixels = pixels;

    if (effectiveDelta.abs() < deltaThreshold) return;

    if (effectiveDelta > 0) {
      hide();
    } else {
      show();
    }
  }
}
