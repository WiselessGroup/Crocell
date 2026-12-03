import 'dart:async';

import 'package:crocell/host.dart';
import 'package:crocell/quit.dart';
import 'package:crocell/tray/tray.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_test.dart' show pumpApp, unmount;
import 'support/fake_core.dart';
import 'tray_test.dart' show RecordingTray;

void main() {
  const channel = MethodChannel('crocell/window');
  late List<String> sent;
  late int exited;

  Future<FakeCore> pump(WidgetTester tester, [Map<String, Object> prefs = const {}, HostKind kind = HostKind.windows]) async {
    SharedPreferences.setMockInitialValues(prefs);
    sent = [];
    exited = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      sent.add(call.method);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    return pumpApp(tester, FakeCore(), overrides: [
      hostProvider.overrideWithValue(Host(kind)),
      trayPlatformProvider.overrideWithValue(RecordingTray()),
      appExitProvider.overrideWithValue(() => exited++),
    ]);
  }

  /// Windows reports a click on the window's close button.
  Future<void> closeButton(WidgetTester tester) async {
    // Not awaited: the reply comes only once the person has chosen.
    unawaited(tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'crocell/window', const StandardMethodCodec().encodeMethodCall(const MethodCall('closeRequested')), (_) {}));
    await tester.pumpAndSettle();
  }

  testWidgets('the close button asks, and staying keeps the app in the tray', (tester) async {
    final core = await pump(tester);
    expect(sent, contains('setAskOnClose'));
    await closeButton(tester);
    expect(find.text('Закрыть Crocell?'), findsOneWidget);
    await tester.tap(find.text('Спрятать в трей'));
    await tester.pumpAndSettle();
    expect(sent, contains('hide'));
    expect(core.calls, isNot(contains('shutdown')));
    expect((await SharedPreferences.getInstance()).getString('close_action'), isNull, reason: 'asks again next time');
    await unmount(tester);
  });

  testWidgets('quitting stops the service and closes the app, and can be remembered', (tester) async {
    final core = await pump(tester);
    await closeButton(tester);
    await tester.tap(find.text('Больше не спрашивать'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выйти совсем'));
    await tester.pumpAndSettle();
    expect(core.calls, contains('shutdown'));
    expect(exited, 1);
    expect(sent, isNot(contains('hide')));
    expect((await SharedPreferences.getInstance()).getString('close_action'), 'quit');
    await tester.pump(const Duration(seconds: 3)); // the fallback timer
    await unmount(tester);
  });

  testWidgets('a remembered choice is done without asking', (tester) async {
    await pump(tester, {'close_action': 'stay'});
    await closeButton(tester);
    expect(find.text('Закрыть Crocell?'), findsNothing);
    expect(sent, contains('hide'));
    await unmount(tester);
  });

  testWidgets('Linux has no tray: staying closes the window and leaves the service alone', (tester) async {
    final core = await pump(tester, {}, HostKind.linux);
    await closeButton(tester);
    await tester.tap(find.text('Закрыть окно'));
    await tester.pumpAndSettle();
    expect(exited, 1);
    expect(sent, isNot(contains('hide')));
    expect(core.calls, isNot(contains('shutdown')));
    await unmount(tester);
  });

  testWidgets('Esc leaves the window open', (tester) async {
    final core = await pump(tester);
    await closeButton(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Закрыть Crocell?'), findsNothing);
    expect(sent, isNot(contains('hide')));
    expect(core.calls, isNot(contains('shutdown')));
    await unmount(tester);
  });
}
