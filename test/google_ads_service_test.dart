import 'package:display_ads/src/services/google_ads_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fake [InterstitialAdHandle] that records calls and lets the test drive the
/// ad lifecycle callbacks.
class _FakeInterstitialAdHandle implements InterstitialAdHandle {
  _FakeInterstitialAdHandle({
    this.showError,
    this.showThrowsSynchronously = false,
  });

  final Object? showError;
  final bool showThrowsSynchronously;

  int showCalls = 0;
  int disposeCalls = 0;

  VoidCallback? _onDismissed;
  void Function(Object error)? _onFailedToShow;

  @override
  set onDismissed(VoidCallback? callback) => _onDismissed = callback;

  @override
  set onFailedToShow(void Function(Object error)? callback) =>
      _onFailedToShow = callback;

  @override
  Future<void> show() {
    showCalls++;
    if (showThrowsSynchronously) {
      throw showError ?? StateError('show failed');
    }
    if (showError != null) {
      return Future<void>.error(showError!);
    }
    return Future<void>.value();
  }

  @override
  void dispose() => disposeCalls++;

  void simulateDismissed() => _onDismissed?.call();

  void simulateFailedToShow(Object error) => _onFailedToShow?.call(error);
}

void main() {
  group('InterstitialAdRequestRunner', () {
    test('does not start when no ad is loaded', () {
      var starts = 0;
      var ends = 0;

      InterstitialAdRequestRunner.runRequest(
        handle: null,
        onStart: () => starts++,
        onEnd: () => ends++,
      );

      expect(starts, 0);
      expect(ends, 0);
    });

    test('starts once for a loaded ad and releases once on dismiss', () {
      final handle = _FakeInterstitialAdHandle();
      var starts = 0;
      var ends = 0;
      var reloads = 0;

      InterstitialAdRequestRunner.runRequest(
        handle: handle,
        onStart: () => starts++,
        onEnd: () => ends++,
        onReload: () => reloads++,
      );

      expect(starts, 1);
      expect(ends, 0);
      expect(handle.showCalls, 1);

      handle.simulateDismissed();

      expect(ends, 1);
      expect(handle.disposeCalls, 1);
      expect(reloads, 1);
    });

    test('releases once when the ad fails to show', () {
      final handle = _FakeInterstitialAdHandle();
      var starts = 0;
      var ends = 0;
      var reloads = 0;

      InterstitialAdRequestRunner.runRequest(
        handle: handle,
        onStart: () => starts++,
        onEnd: () => ends++,
        onReload: () => reloads++,
      );

      handle.simulateFailedToShow(Exception('no fill'));

      expect(starts, 1);
      expect(ends, 1);
      expect(handle.disposeCalls, 1);
      expect(reloads, 0);
    });

    test('releases once when show throws asynchronously', () async {
      final handle = _FakeInterstitialAdHandle(showError: Exception('boom'));
      var starts = 0;
      var ends = 0;

      InterstitialAdRequestRunner.runRequest(
        handle: handle,
        onStart: () => starts++,
        onEnd: () => ends++,
      );

      await pumpEventQueue();

      expect(starts, 1);
      expect(ends, 1);
      expect(handle.disposeCalls, 1);
    });

    test('releases once when show throws synchronously', () async {
      final handle = _FakeInterstitialAdHandle(
        showError: StateError('boom'),
        showThrowsSynchronously: true,
      );
      var starts = 0;
      var ends = 0;

      InterstitialAdRequestRunner.runRequest(
        handle: handle,
        onStart: () => starts++,
        onEnd: () => ends++,
      );

      await pumpEventQueue();

      expect(starts, 1);
      expect(ends, 1);
      expect(handle.disposeCalls, 1);
    });

    test('does not crash when the end callback is absent', () {
      final handle = _FakeInterstitialAdHandle();

      InterstitialAdRequestRunner.runRequest(
        handle: handle,
        onStart: () {},
      );

      expect(handle.simulateDismissed, returnsNormally);
    });

    test('fires the end callback only once when it is delivered twice', () {
      final handle = _FakeInterstitialAdHandle();
      var ends = 0;

      InterstitialAdRequestRunner.runRequest(
        handle: handle,
        onEnd: () => ends++,
      );

      handle.simulateDismissed();
      handle.simulateFailedToShow(Exception('late'));

      expect(ends, 1);
    });
  });
}
