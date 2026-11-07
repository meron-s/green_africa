import 'package:flutter_riverpod/flutter_riverpod.dart';

final filterVisibilityProvider =
    NotifierProvider<FilterVisibilityNotifier, bool>(FilterVisibilityNotifier.new);

class FilterVisibilityNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle() => state = !state;
}
