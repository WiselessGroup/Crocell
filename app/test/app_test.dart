import 'dart:async';

import 'package:crocell/brand/appearance.dart';
import 'package:crocell/data/core_api.dart';
import 'package:crocell/data/state.dart';
import 'package:crocell/host.dart';
import 'package:crocell/main.dart';
import 'package:crocell/notify/alerts.dart';
import 'package:crocell/sysproxy/controller.dart';
import 'package:crocell/sysproxy/sysproxy.dart';
import 'package:crocell/ui/settings_screen.dart';
import 'package:crocell/widgets/connect_button.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:crocell/ui/format.dart';
import 'package:fixnum/fixnum.dart';

import 'support/fake_core.dart';

/// Notifications that land in a list instead of on the desktop.
class RecordingNotifications implements Notifications {
  final shown = <String>[];
  @override
  Future<void> show(String title, String body, {String? payload}) async => shown.add(title);
  final tapped = StreamController<String>.broadcast();
  @override
  Stream<String> get taps => tapped.stream;
}

/// A system proxy that records instead of touching the desktop.
class RecordingProxy extends SystemProxy {
  RecordingProxy() : super(stateFile: '/nonexistent/crocell-test-sysproxy.json');
  final log = <String>[];
  var active = false;
  @override
  bool get isSupported => true;
  @override
  bool get isActive => active;
  @override
  Future<void> enable(int port) async {
    active = true;
    log.add('enable $port');
  }
  @override
  Future<void> restore() async {
    active = false;
    log.add('restore');
  }
}

Future<FakeCore> pumpApp(
  WidgetTester tester,
  FakeCore core, {
  Size size = const Size(420, 860),
  RecordingProxy? proxy,
  RecordingNotifications? notifications,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.platform, (call) async => null);

  await tester.pumpWidget(ProviderScope(
    overrides: [
      coreApiProvider.overrideWithValue(core),
      systemProxyProvider.overrideWithValue(proxy ?? RecordingProxy()),
      notificationsProvider.overrideWithValue(notifications ?? RecordingNotifications()),
      ...overrides,
    ],
    child: const CrocellApp(),
  ));
  await tester.pumpAndSettle();
  return core;
}

/// The status stream retries on a timer; unmount and let it drain.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
}

Status connectedTo(String node) => Status(
      state: ConnectionState.CONNECTION_STATE_CONNECTED,
      subscriptionId: 'sub1',
      nodeId: node,
      tunnelMode: TunnelMode.TUNNEL_MODE_SYSTEM_PROXY,
      mixedPort: 7890,
    );

void main() {
  testWidgets('no daemon: explains how to install the service', (tester) async {
    await pumpApp(tester, FakeCore(unavailable: true));
    expect(find.text('Служба Crocell не запущена'), findsOneWidget);
    expect(find.text('sudo crocelld install'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('no subscription: the big button adds one, then the first node is picked', (tester) async {
    final core = await pumpApp(tester, FakeCore());
    expect(find.text('Нет подписки'), findsOneWidget);

    await tester.tap(find.byType(ConnectButton));
    await tester.pumpAndSettle();
    expect(find.text('Добавить подписку'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'not a link');
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
    await tester.pumpAndSettle();
    expect(find.textContaining('https://'), findsWidgets, reason: 'inline error explains the format');
    expect(core.calls, isEmpty);

    await tester.enterText(find.byType(TextField), 'https://ftn.example.net/sub/token');
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
    await tester.pumpAndSettle();

    expect(core.calls, ['add https://ftn.example.net/sub/token', 'select n1']);
    expect(find.text('autoWISELESS-1'), findsOneWidget);
    expect(find.text('Не подключено'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('connected: shows state and speed, the button disconnects', (tester) async {
    final status = connectedTo('n1')..traffic = Traffic();
    final core = await pumpApp(tester, FakeCore(subs: [sampleSubscription()], status: status));

    expect(find.text('Подключено'), findsOneWidget);
    expect(find.byIcon(Icons.south_rounded), findsOneWidget);

    await tester.tap(find.byType(ConnectButton));
    await tester.pumpAndSettle();
    expect(core.calls, ['disconnect']);
    expect(find.text('Не подключено'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('wide window: nodes beside the button, probe and switch', (tester) async {
    final core = await pumpApp(
      tester,
      FakeCore(subs: [sampleSubscription()], status: connectedTo('n1')),
      size: const Size(1200, 800),
    );

    expect(find.text('nlWISELESS'), findsOneWidget, reason: 'list visible without navigation');

    await tester.tap(find.byTooltip('Проверить ноды'));
    await tester.pumpAndSettle();
    expect(find.text('Выход: Германия, Франкфурт · 145 мс'), findsWidgets);
    expect(find.text('Не отвечает'), findsOneWidget);

    await tester.tap(find.text('nlWISELESS'));
    await tester.pumpAndSettle();
    expect(core.calls.last, 'select n2');
    await unmount(tester);
  });

  testWidgets('subscription edit: request headers go to the core, a line without a colon does not', (tester) async {
    final core = await pumpApp(tester, FakeCore(subs: [sampleSubscription()]), size: const Size(1200, 900));

    await tester.tap(find.byTooltip('Изменить подписку'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Дополнительно'));
    await tester.pumpAndSettle();
    final field = find.widgetWithText(TextField, 'Заголовки запроса');
    await tester.enterText(field, 'x-hwid');
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Имя: значение». Не разобрать'), findsOneWidget);
    expect(core.calls.where((c) => c.startsWith('edit')), isEmpty);

    await tester.enterText(field, 'x-hwid: 1a2b\n\nx-device-os: Android');
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();
    expect(core.calls.last, 'edit sub1 WISELESS|||{x-hwid: 1a2b, x-device-os: Android}');
    expect(find.byType(AlertDialog), findsNothing);

    await tester.tap(find.byTooltip('Изменить подписку'));
    await tester.pumpAndSettle();
    expect(find.text('x-hwid: 1a2b\nx-device-os: Android'), findsOneWidget, reason: 'saved headers open with the dialog');
    await unmount(tester);
  });

  testWidgets('subscription edit: name, link and User-Agent go to the core', (tester) async {
    final core = await pumpApp(tester, FakeCore(subs: [sampleSubscription()]), size: const Size(1200, 900));

    await tester.tap(find.byTooltip('Изменить подписку'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Название'), 'Дом');
    await tester.enterText(find.widgetWithText(TextField, 'Новая ссылка'), 'https://ftn.example.net/sub/new');
    await tester.tap(find.text('Дополнительно'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'User-Agent'), 'INCY/1.0/android');
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();

    expect(core.calls.last, 'edit sub1 Дом|https://ftn.example.net/sub/new|INCY/1.0/android');
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Дом'), findsWidgets);
    await unmount(tester);
  });

  testWidgets('subscription actions fit a phone next to a long name', (tester) async {
    final sub = sampleSubscription()..title = 'Очень длинное название подписки от провайдера, которое не влезет';
    await pumpApp(tester, FakeCore(subs: [sub], status: connectedTo('n1')), size: const Size(360, 1600));
    await tester.tap(find.text('autoWISELESS-1'));
    await tester.pumpAndSettle();
    for (final tip in ['Проверить ноды', 'Обновить подписку', 'Изменить подписку', 'Удалить подписку']) {
      expect(find.byTooltip(tip), findsOneWidget, reason: tip);
    }
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  testWidgets('phone: a broken connection says why, once, with one way out', (tester) async {
    final status = connectedTo('n1')
      ..liveCheck = ProbeResult(error: 'probe: timeout', verdict: Verdict.VERDICT_NODE_BLOCKED, otherTools: ['zapret']);
    await pumpApp(tester, FakeCore(subs: [sampleSubscription()], status: status), size: const Size(360, 1200));

    expect(find.text('Подключено, но не работает'), findsOneWidget);
    expect(find.text('Провайдер не пускает к этой ноде. Попробуйте другую.'), findsOneWidget);
    expect(find.textContaining('Ещё работает zapret'), findsOneWidget);

    await tester.tap(find.text('Выбрать другую ноду'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Изменить подписку'), findsOneWidget, reason: 'the node list opened');
    await unmount(tester);
  });

  testWidgets('whitelist network: whitelist nodes go first, one tap tries the best', (tester) async {
    final sub = sampleSubscription();
    sub.nodes[2].whitelist = WhitelistHint.WHITELIST_HINT_LIKELY;
    final status = connectedTo('n1')..liveCheck = ProbeResult(error: 'probe: timeout', verdict: Verdict.VERDICT_WHITELIST);
    final core = await pumpApp(tester, FakeCore(subs: [sub], status: status), size: const Size(1200, 900));

    final hy = tester.getTopLeft(find.text('autoWISELESS-2 (HYSTERIA)')).dy;
    final nl = tester.getTopLeft(find.text('nlWISELESS')).dy;
    expect(hy, lessThan(nl), reason: 'the likely node moved up');
    expect(find.text('БС?'), findsOneWidget);

    await tester.tap(find.textContaining('Попробовать ноду для белых списков'));
    await tester.pumpAndSettle();
    expect(core.calls.last, 'select n3');
    await unmount(tester);
  });

  testWidgets('out of traffic: says so and leads to the provider', (tester) async {
    final sub = sampleSubscription()
      ..totalBytes = Int64(100)
      ..downloadBytes = Int64(100)
      ..support = 'https://t.me/example';
    final status = connectedTo('n1')..liveCheck = ProbeResult(error: 'probe: EOF', verdict: Verdict.VERDICT_NO_TRAFFIC);
    await pumpApp(tester, FakeCore(subs: [sub], status: status), size: const Size(1200, 900));
    expect(find.text('Трафик подписки закончился.'), findsOneWidget);
    expect(find.text('Отключить VPN и написать в поддержку'), findsOneWidget);
    expect(find.text('Выбрать другую ноду'), findsNothing);
    expect(find.textContaining('трафик закончился'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the list follows a refresh the service made by itself', (tester) async {
    final gb = Int64(1 << 30);
    Subscription sub(int left) => sampleSubscription()
      ..totalBytes = gb * 100
      ..downloadBytes = gb * (100 - left);
    final core = await pumpApp(tester, FakeCore(subs: [sub(60)]), size: const Size(1200, 900));
    expect(find.textContaining('осталось 60 ГБ из 100 ГБ'), findsOneWidget);

    core.subs = [sub(5)];
    core.push(core.current.deepCopy()..subscriptionsRevision = Int64(1));
    await tester.pumpAndSettle();
    expect(find.textContaining('осталось 5.0 ГБ из 100 ГБ'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a node taken off the list keeps its name while it runs', (tester) async {
    final status = connectedTo('gone')..nodeName = 'oldNODE';
    await pumpApp(tester, FakeCore(subs: [sampleSubscription()], status: status), size: const Size(360, 1200));
    expect(find.text('oldNODE'), findsOneWidget);
    expect(find.text('Нода не выбрана'), findsNothing);
    await unmount(tester);
  });

  test('traffic left stays between empty and full', () {
    Subscription s(int used, int total) => Subscription(downloadBytes: Int64(used), totalBytes: Int64(total));
    expect(trafficLeft(s(5, 0)), isNull);
    expect(trafficLeft(s(25, 100)), 0.75);
    expect(trafficLeft(s(130, 100)), 0);
    expect(quota(s(5, 0)), isNull);
  });

  test('support opens only what a provider may point at', () {
    Uri? of(String link) => supportOf(Subscription(support: link));
    expect(of('https://t.me/x'), isNotNull);
    expect(of('tg://resolve?domain=x'), isNotNull);
    expect(of('file:///etc/passwd'), isNull);
    expect(of('intent://x#Intent;end'), isNull);
    expect(of(''), isNull);
    expect(supportOf(null), isNull);
  });

  testWidgets('no internet at all: no point in another node', (tester) async {
    final status = connectedTo('n1')..liveCheck = ProbeResult(error: 'probe: timeout', verdict: Verdict.VERDICT_NO_INTERNET);
    await pumpApp(tester, FakeCore(subs: [sampleSubscription()], status: status), size: const Size(360, 1200));
    expect(find.textContaining('Нет интернета'), findsOneWidget);
    expect(find.text('Выбрать другую ноду'), findsNothing);
    await unmount(tester);
  });

  testWidgets('mode picker switches to the whole system', (tester) async {
    final core = await pumpApp(tester, FakeCore(subs: [sampleSubscription()], status: connectedTo('n1')));
    await tester.tap(find.text('Туннель'));
    await tester.pumpAndSettle();
    expect(core.calls.last, startsWith('settings TUNNEL_MODE_TUN'));

    await tester.tap(find.byTooltip('Чем отличаются режимы'));
    await tester.pumpAndSettle();
    expect(find.textContaining('игры, Telegram'), findsOneWidget);
    await tester.tap(find.text('Понятно'));
    await tester.pumpAndSettle();
    await unmount(tester);
  });

  testWidgets('system proxy follows the connection', (tester) async {
    final proxy = RecordingProxy();
    final core = await pumpApp(tester, FakeCore(subs: [sampleSubscription()], status: connectedTo('n1')), proxy: proxy);
    expect(proxy.log.last, 'enable 7890');

    await tester.tap(find.byType(ConnectButton));
    await tester.pumpAndSettle();
    expect(core.calls, ['disconnect']);
    expect(proxy.log.last, 'restore');
    await unmount(tester);
  });

  testWidgets('system proxy is pointed again after the GNOME extension put it back', (tester) async {
    final proxy = RecordingProxy();
    final core = await pumpApp(
      tester,
      FakeCore(subs: [sampleSubscription()], status: Status(
        state: ConnectionState.CONNECTION_STATE_CONNECTED,
        tunnelMode: TunnelMode.TUNNEL_MODE_SYSTEM_PROXY,
        mixedPort: 7890,
      )),
      proxy: proxy,
    );
    expect(proxy.log.where((l) => l == 'enable 7890'), hasLength(1));

    proxy.active = false; // what restore-proxy leaves behind
    core.push(core.current.deepCopy()..checking = true);
    await tester.pumpAndSettle();
    expect(proxy.log.where((l) => l == 'enable 7890'), hasLength(2));

    core.push(core.current.deepCopy()..checking = false);
    await tester.pumpAndSettle();
    expect(proxy.log.where((l) => l == 'enable 7890'), hasLength(2), reason: 'once is enough');
    await unmount(tester);
  });

  testWidgets('settings: a running program goes direct, sites go through the VPN', (tester) async {
    final core = await pumpApp(tester, FakeCore(subs: [sampleSubscription()]), size: const Size(1200, 900));
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();
    expect(find.text('Пока пусто'), findsOneWidget);

    await tester.tap(find.text('Напрямую  0'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Добавить в «Напрямую»'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Программа'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('steam'));
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
    await tester.pumpAndSettle();
    expect(core.calls.last, 'settings TUNNEL_MODE_SYSTEM_PROXY steam=ROUTE_ACTION_DIRECT');

    await tester.tap(find.text('Через VPN  0'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Добавить в «Через VPN»'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Сайты, адреса или наборы'), '*.wiseless.net\ngeosite:ru-blocked');
    await tester.pumpAndSettle();
    expect(find.text('Поддомены'), findsOneWidget, reason: 'live preview names the kind');
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
    await tester.pumpAndSettle();
    expect(core.calls.last, endsWith('*.wiseless.net=ROUTE_ACTION_PROXY,ru-blocked=ROUTE_ACTION_PROXY'));
    expect(find.text('geosite:ru-blocked'), findsOneWidget);

    await tester.tap(find.text('Напрямую  1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Убрать steam'));
    await tester.pumpAndSettle();
    expect(core.calls.last, isNot(contains('steam')));
    await unmount(tester);
  });

  testWidgets('a long pasted list folds, searches, and moves a rule between lists', (tester) async {
    final core = FakeCore(subs: [sampleSubscription()]);
    core.settings.rules.addAll([
      for (var i = 0; i < 40; i++)
        RouteRule(kind: RuleKind.RULE_KIND_DOMAIN_SUFFIX, value: 'site$i.ru', action: RouteAction.ROUTE_ACTION_DIRECT),
      RouteRule(kind: RuleKind.RULE_KIND_GEOSITE, value: 'category-ru', action: RouteAction.ROUTE_ACTION_DIRECT),
    ]);
    await pumpApp(tester, core, size: const Size(1200, 1400));
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();

    expect(find.text('Напрямую  41'), findsOneWidget, reason: 'opens on the list that has rules');
    expect(find.text('Сайты · 40'), findsOneWidget);
    expect(find.text('Ещё 16'), findsOneWidget);
    await tester.tap(find.text('Ещё 16'));
    await tester.pumpAndSettle();
    expect(find.text('+.site39.ru'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Найти в «Напрямую»'), 'site3');
    await tester.pumpAndSettle();
    expect(find.text('Сайты · 11'), findsOneWidget);
    expect(find.text('Наборы · 1'), findsNothing);

    await tester.tap(find.text('+.site30.ru'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Перенести в «Через VPN»'));
    await tester.pumpAndSettle();
    expect(core.settings.rules.firstWhere((r) => r.value == 'site30.ru').action, RouteAction.ROUTE_ACTION_PROXY);
    expect(find.text('Через VPN  1'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('logs: the core log and the app version, ready to copy', (tester) async {
    String? copied;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform,
        (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    await pumpApp(tester, FakeCore(subs: [sampleSubscription()]), size: const Size(1000, 2000));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform,
        (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Логи'));
    await tester.tap(find.text('Логи'));
    await tester.pumpAndSettle();
    expect(find.textContaining('connected to "nlWISELESS"'), findsOneWidget);

    await tester.tap(find.text('Скопировать'));
    await tester.pumpAndSettle();
    expect(copied, contains('Crocell dev'));
    expect(copied, contains('--- core ---'));
    expect(find.text('Скопировано'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('hide unavailable: failed nodes go, the one in use stays', (tester) async {
    final sub = sampleSubscription();
    sub.nodes[1].lastProbe = ProbeResult(nodeId: 'n2', error: 'probe: timeout');
    sub.nodes[2].lastProbe = ProbeResult(nodeId: 'n3', error: 'probe: timeout');
    final core = FakeCore(subs: [sub], status: Status(
      state: ConnectionState.CONNECTION_STATE_FAILED, subscriptionId: 'sub1', nodeId: 'n3', error: 'boom'));
    await pumpApp(tester, core, size: const Size(1200, 900));

    expect(find.text('Скрыть недоступные · 1'), findsOneWidget, reason: 'the selected node is not counted');
    expect(find.text('nlWISELESS'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('nlWISELESS'), findsNothing);
    expect(find.text('autoWISELESS-2 (HYSTERIA)'), findsWidgets, reason: 'the node in use stays');
    expect(find.text('autoWISELESS-1'), findsOneWidget, reason: 'unchecked nodes stay');
    await unmount(tester);
  });

  testWidgets('phone: proxy or tunnel, and in proxy mode the address for the apps', (tester) async {
    final core = FakeCore(subs: [sampleSubscription()]);
    await pumpApp(tester, core, overrides: [hostProvider.overrideWithValue(const Host(HostKind.android))]);
    expect(find.text('Туннель'), findsOneWidget);
    expect(find.textContaining('127.0.0.1:7890'), findsOneWidget, reason: 'proxy mode says where to point apps');

    await tester.tap(find.byTooltip('Чем отличаются режимы'));
    await tester.pumpAndSettle();
    expect(find.textContaining('VPN не включается'), findsOneWidget);
    await tester.tap(find.text('Понятно'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Туннель'));
    await tester.pumpAndSettle();
    expect(core.calls.last, startsWith('settings TUNNEL_MODE_TUN'));
    expect(find.textContaining('127.0.0.1:7890'), findsNothing);
    await unmount(tester);
  });

  testWidgets('customize: a choice on Android, nothing to choose on Linux', (tester) async {
    await pumpApp(tester, FakeCore(subs: [sampleSubscription()]), size: const Size(1000, 2000), overrides: [
      hostProvider.overrideWithValue(const Host(HostKind.android)),
    ]);
    final button = tester.element(find.byType(ConnectButton));
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Оформление'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Белый'));
    await tester.pumpAndSettle();
    expect(ProviderScope.containerOf(button).read(appearanceProvider).art, AppArt.glyphWhite);
    expect(find.text('Фон иконки'), findsOneWidget);
    await unmount(tester);

    await pumpApp(tester, FakeCore(subs: [sampleSubscription()]), size: const Size(1000, 2000), overrides: [
      hostProvider.overrideWithValue(const Host(HostKind.appImage)),
    ]);
    expect(tester.widget<ConnectButton>(find.byType(ConnectButton)).art, AppArt.crocell);
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();
    expect(find.text('Оформление'), findsNothing);
    await unmount(tester);
  });

  testWidgets('narrow window: the add button sits in the top bar next to update and settings', (tester) async {
    await pumpApp(tester, FakeCore(), size: const Size(320, 640));
    await tester.tap(find.byIcon(Icons.add_link_rounded).first);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  testWidgets('mac: the app menu has Settings, and it opens them once', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.menu, (call) async => null);
    await pumpApp(tester, FakeCore());

    Iterable<PlatformMenuItem> flat(List<PlatformMenuItem> items) => items.expand((i) => switch (i) {
          PlatformMenu(:final menus) => flat(menus),
          PlatformMenuItemGroup(:final members) => flat(members),
          _ => [i],
        });
    final item = flat(tester.widget<PlatformMenuBar>(find.byType(PlatformMenuBar)).menus)
        .firstWhere((i) => i.label == 'Настройки…');
    item.onSelected!();
    await tester.pumpAndSettle();
    item.onSelected!();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
    await unmount(tester);
  });

  testWidgets('settings: picking the node by itself goes to the core and shows on the first screen', (tester) async {
    final core = await pumpApp(tester, FakeCore(subs: [sampleSubscription()]), size: const Size(420, 2400));
    expect(find.byIcon(Icons.autorenew_rounded), findsNothing);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выбирать ноду сам'));
    await tester.pumpAndSettle();
    expect(core.settings.autoNode, isTrue);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.autorenew_rounded), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Kill Switch blocking: the first screen says so and disconnects', (tester) async {
    final core = await pumpApp(
      tester,
      FakeCore(subs: [sampleSubscription()], status: Status(state: ConnectionState.CONNECTION_STATE_FAILED, killSwitchBlocking: true)),
      size: const Size(420, 1000),
    );
    expect(find.text('Интернет заблокирован, пока нет туннеля'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Отключить'));
    await tester.pumpAndSettle();
    expect(core.calls, contains('disconnect'));
    await unmount(tester);
  });

  testWidgets('settings: Kill Switch works only in tunnel mode', (tester) async {
    final core = FakeCore(subs: [sampleSubscription()]);
    await pumpApp(tester, core, size: const Size(420, 4000),
        overrides: [hostProvider.overrideWithValue(const Host(HostKind.linux))]);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Дополнительно'));
    await tester.pumpAndSettle();
    final tile = find.widgetWithText(SwitchListTile, 'Kill Switch');
    expect(tester.widget<SwitchListTile>(tile).onChanged, isNull, reason: 'proxy mode');
    await unmount(tester);
  });

  testWidgets('add: a sub:// link from Shadowrocket goes to the core', (tester) async {
    final core = await pumpApp(tester, FakeCore());
    await tester.tap(find.byType(ConnectButton));
    await tester.pumpAndSettle();
    const link = 'sub://aHR0cHM6Ly9zdWIuZXhhbXBsZS5uZXQvcw#tail';
    await tester.enterText(find.byType(TextField), link);
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
    await tester.pumpAndSettle();
    expect(core.calls.first, 'add $link');
    await unmount(tester);
  });

  for (final link in [
    'incy://crypt1/AAECAwQFBgcICQoLNyIQL3rDwRZqnyoD8pGKSLXP6o8NdSXQVSSALNbbUyIr',
    'naive+https://u0a1b2c3d:c2VjcmV0@naive.example.invalid:443#naive',
  ]) {
    testWidgets('add: ${link.split(':').first} goes to the core', (tester) async {
      final core = await pumpApp(tester, FakeCore());
      await tester.tap(find.byType(ConnectButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), link);
      await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
      await tester.pumpAndSettle();
      expect(core.calls.first, 'add $link');
      await unmount(tester);
    });
  }

  RoutingProfile ruProfile({RouteAction finalAction = RouteAction.ROUTE_ACTION_PROXY}) => RoutingProfile(
        name: 'Россия напрямую',
        finalAction: finalAction,
        rules: [
          RouteRule(kind: RuleKind.RULE_KIND_GEOSITE, value: 'category-gov-ru', action: RouteAction.ROUTE_ACTION_DIRECT, group: 'Россия напрямую'),
          RouteRule(kind: RuleKind.RULE_KIND_GEOSITE, value: 'category-bank-ru', action: RouteAction.ROUTE_ACTION_DIRECT, group: 'Россия напрямую'),
          RouteRule(kind: RuleKind.RULE_KIND_PROCESS_NAME, value: 'ru.example.bank', action: RouteAction.ROUTE_ACTION_DIRECT, group: 'Россия напрямую'),
        ],
        unsupported: ['regexp:.*'],
        dns: DnsSettings(),
        geo: GeoSettings(),
      );

  testWidgets('routing: a link pasted into "add" shows what it adds, then adds it as a group', (tester) async {
    final core = FakeCore()
      ..routing = ruProfile()
      ..geo = GeoInfo(); // not read yet: nothing held back
    await pumpApp(tester, core, overrides: [hostProvider.overrideWithValue(const Host(HostKind.linux))]);
    await tester.tap(find.byType(ConnectButton));
    await tester.pumpAndSettle();
    const link = 'happ://routing/onadd/eyJOYW1lIjoibiJ9';
    await tester.enterText(find.byType(TextField), link);
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
    await tester.pumpAndSettle();

    expect(core.calls, contains('routing $link'));
    expect(core.calls.where((c) => c.startsWith('add ')), isEmpty, reason: 'not a subscription');
    expect(find.text('Правила «Россия напрямую»'), findsOneWidget);
    expect(find.textContaining('Приложения Android (1) пропущены'), findsOneWidget, reason: 'a computer here');
    expect(find.textContaining('regexp:.*'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить 2'));
    await tester.pumpAndSettle();

    expect([for (final r in core.settings.rules) '${r.value}/${r.group}'],
        ['category-gov-ru/Россия напрямую', 'category-bank-ru/Россия напрямую']);
    await unmount(tester);
  });

  testWidgets('subscription rules: the provider\'s profile is not asked about, it is the subscription\'s rules', (tester) async {
    final profile = ruProfile();
    final core = FakeCore()
      ..toAdd = (sampleSubscription()
        ..routing = profile
        ..routingMode = RoutingMode.ROUTING_MODE_UNION
        ..rules.addAll([for (final r in profile.rules) r.deepCopy()..clearGroup()]));
    await pumpApp(tester, core, size: const Size(1200, 1400));
    await tester.tap(find.byType(ConnectButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'https://sub.example.net/s');
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing, reason: 'no question after adding');
    expect(find.textContaining('правил от провайдера: 3'), findsOneWidget, reason: 'said on the first screen');
    expect(core.settings.rules, isEmpty, reason: 'the global rules are left alone');

    await tester.tap(find.byTooltip('Изменить подписку'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Дополнительно'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Правила подписки…'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Эти правила прислал провайдер'), findsOneWidget);
    expect(find.text('Напрямую  3'), findsOneWidget);
    expect(find.text('Вернуть правила провайдера'), findsNothing, reason: 'nothing of the person\'s own yet');

    await tester.tap(find.textContaining('Объединение'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Разность, правая').last);
    await tester.pumpAndSettle();
    expect(core.calls.last, 'routing sub1 DIFFERENCE_RIGHT provider', reason: 'a new mode does not make the rules the person\'s');

    await tester.tap(find.text('Через VPN  0'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Добавить в «Через VPN»'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Сайты, адреса или наборы'), 'mine.example');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
    await tester.pumpAndSettle();
    expect(core.calls.last, 'routing sub1 DIFFERENCE_RIGHT category-gov-ru,category-bank-ru,ru.example.bank,mine.example');
    expect(core.settings.rules, isEmpty);
    expect(find.textContaining('Эти правила прислал провайдер'), findsNothing);

    await tester.tap(find.text('Вернуть правила провайдера'));
    await tester.pumpAndSettle();
    expect(core.calls.last, 'routing sub1 DIFFERENCE_RIGHT provider');
    expect(find.text('Через VPN  0'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('subscription rules: writing them for an old subscription turns them on', (tester) async {
    // From before 0.9.1: no mode, so the global rules only.
    final core = await pumpApp(tester, FakeCore(subs: [sampleSubscription()]), size: const Size(1200, 1400));
    await tester.tap(find.byTooltip('Изменить подписку'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Дополнительно'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Правила подписки…'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Разность, левая'), findsOneWidget);

    await tester.tap(find.text('Напрямую'));
    await tester.pumpAndSettle();
    expect(core.calls.last, 'routing sub1 UNION ');
    expect(find.textContaining('Объединение'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('routing: ticking "everything else" and adding apps on Android', (tester) async {
    final core = FakeCore()
      ..routing = ruProfile(finalAction: RouteAction.ROUTE_ACTION_DIRECT)
      ..geo = GeoInfo();
    await pumpApp(tester, core, overrides: [hostProvider.overrideWithValue(const Host(HostKind.android))]);
    await tester.tap(find.byType(ConnectButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'happ://routing/onadd/eyJOYW1lIjoibiJ9');
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
    await tester.pumpAndSettle();
    final box = tester.widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, 'Всё остальное мимо VPN'));
    expect(box.value, isFalse, reason: 'past the VPN only when ticked');
    await tester.tap(find.text('Всё остальное мимо VPN'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить 3'));
    await tester.pumpAndSettle();
    expect(core.settings.rules.length, 3);
    expect(core.settings.finalAction, RouteAction.ROUTE_ACTION_DIRECT);
    await unmount(tester);
  });

  testWidgets('routing: a set missing from the databases stays out unless they come along', (tester) async {
    final core = FakeCore()
      ..routing = (ruProfile()..geo = GeoSettings(geositeSource: 'https://geo.example.invalid/geosite.dat'))
      ..geo = GeoInfo(geositeCategories: ['category-gov-ru'], geoipCategories: ['private']);
    await pumpApp(tester, core, overrides: [hostProvider.overrideWithValue(const Host(HostKind.linux))]);
    await tester.tap(find.byType(ConnectButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'happ://routing/onadd/eyJOYW1lIjoibiJ9');
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
    await tester.pumpAndSettle();

    expect(find.textContaining('нет в ваших базах geosite/geoip, пропустим: geosite:category-bank-ru'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Добавить 1'), findsOneWidget);
    await tester.tap(find.text('Взять и DNS с базами geosite/geoip'));
    await tester.pump();
    expect(find.widgetWithText(FilledButton, 'Добавить 2'), findsOneWidget, reason: 'the profile brings its own databases');
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить 2'));
    await tester.pumpAndSettle();
    expect(core.settings.geo.geositeSource, 'https://geo.example.invalid/geosite.dat');
    await unmount(tester);
  });

  testWidgets('routing: a profile is removed whole, hand rules stay', (tester) async {
    final core = FakeCore(subs: [sampleSubscription()]);
    core.settings.rules.addAll([
      RouteRule(kind: RuleKind.RULE_KIND_GEOSITE, value: 'category-gov-ru', action: RouteAction.ROUTE_ACTION_DIRECT, group: 'Россия напрямую'),
      RouteRule(kind: RuleKind.RULE_KIND_GEOIP, value: 'private', action: RouteAction.ROUTE_ACTION_DIRECT, group: 'Россия напрямую'),
      RouteRule(kind: RuleKind.RULE_KIND_DOMAIN, value: 'mine.example', action: RouteAction.ROUTE_ACTION_DIRECT),
    ]);
    await pumpApp(tester, core, size: const Size(900, 3000));
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Из профиля «Россия напрямую»: 2'), findsOneWidget);
    await tester.tap(find.text('Убрать все'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Убрать'));
    await tester.pumpAndSettle();
    expect([for (final r in core.settings.rules) r.value], ['mine.example']);
    expect(find.textContaining('Из профиля'), findsNothing);
    await unmount(tester);
  });

  testWidgets('add: a WireGuard config can be pasted as text', (tester) async {
    final core = await pumpApp(tester, FakeCore());
    await tester.tap(find.byType(ConnectButton));
    await tester.pumpAndSettle();
    const conf = '[Interface]\nPrivateKey = a\nJc = 4\n[Peer]\nPublicKey = b\nEndpoint = awg.example.net:51820';
    await tester.enterText(find.byType(TextField), conf);
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
    await tester.pumpAndSettle();
    expect(core.calls.first, 'add $conf');
    await unmount(tester);
  });

  testWidgets('many subscriptions: search by claimed country, fold one away', (tester) async {
    await pumpApp(
      tester,
      FakeCore(subs: [sampleSubscription(), bigSubscription()], status: connectedTo('n1')),
      size: const Size(1200, 800),
    );

    expect(find.text('150 нод'), findsOneWidget);
    expect(find.text('Provider 0 | Швейцария'), findsOneWidget, reason: 'leading flag stripped from the name');
    expect(find.byTooltip('Швейцария, по названию ноды'), findsWidgets, reason: 'claimed country shown before any probe');

    await tester.enterText(find.widgetWithText(TextField, 'Найти ноду или страну'), 'финляндия');
    await tester.pumpAndSettle();
    expect(find.text('38 из 150'), findsOneWidget);
    expect(find.text('WISELESS'), findsNothing, reason: 'subscriptions without matches hide');

    await tester.enterText(find.widgetWithText(TextField, 'Найти ноду или страну'), 'zzz');
    await tester.pumpAndSettle();
    expect(find.textContaining('Ничего не нашлось'), findsOneWidget);

    await tester.tap(find.byTooltip('Очистить'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Свернуть').last);
    await tester.pumpAndSettle();
    expect(find.text('Provider 0 | Швейцария'), findsNothing);
    expect(find.byTooltip('Развернуть'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a connection that stops working warns on screen and by notification', (tester) async {
    final alerts = RecordingNotifications();
    final core = await pumpApp(
      tester,
      FakeCore(subs: [sampleSubscription()], status: connectedTo('n1')),
      notifications: alerts,
    );

    core.push(connectedTo('n1')..liveCheck = ProbeResult(nodeId: 'n1', exitCountry: 'DE', exitColo: 'FRA', exitIp: '1.2.3.4'));
    await tester.pumpAndSettle();
    expect(find.text('Выход: Германия, Франкфурт'), findsOneWidget);
    expect(alerts.shown, isEmpty);

    core.push(connectedTo('n1')..liveCheck = ProbeResult(nodeId: 'n1', error: 'probe: timeout'));
    await tester.pumpAndSettle();
    expect(find.text('Подключено, но не работает'), findsOneWidget);
    expect(alerts.shown, ['VPN подключён, но интернет не идёт']);

    core.push(connectedTo('n1')..liveCheck = ProbeResult(nodeId: 'n1', exitCountry: 'DE', exitColo: 'FRA', exitIp: '1.2.3.4'));
    await tester.pumpAndSettle();
    expect(alerts.shown.last, 'Интернет через VPN снова работает');
    await unmount(tester);
  });

  testWidgets('settings fit a phone-width window, advanced section open', (tester) async {
    final core = FakeCore(subs: [sampleSubscription()]);
    core.settings.rules.addAll([
      RouteRule(kind: RuleKind.RULE_KIND_GEOSITE, value: 'ru-available-only-inside', action: RouteAction.ROUTE_ACTION_DIRECT),
      RouteRule(kind: RuleKind.RULE_KIND_PROCESS_PATH, value: '/home/someone/.local/share/Steam/ubuntu12_32/steam', action: RouteAction.ROUTE_ACTION_DIRECT),
    ]);
    await pumpApp(tester, core, size: const Size(360, 1600));
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Дополнительно'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Дополнительно'));
    await tester.pumpAndSettle();
    expect(find.text('DNS-серверы'), findsOneWidget);

    // Phone width: the tab shows the name over the count.
    await tester.ensureVisible(find.text('Блокировать'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Блокировать'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Добавить в «Блокировать»'));
    await tester.pumpAndSettle();
    for (final tab in ['Программа', 'Набор', 'Сайт или IP']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
    }
    await unmount(tester);
  });

  testWidgets('a refused geo link is explained next to the save button', (tester) async {
    final core = FakeCore(subs: [sampleSubscription()])
      ..refuseSettings = 'geosite.dat: по ссылке не база, а что-то другое, скорее всего веб-страница.';
    await pumpApp(tester, core, size: const Size(1000, 2400));
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Дополнительно'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Источник geosite.dat'), 'https://example.com/page');
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.textContaining('скорее всего веб-страница'), findsOneWidget);
    expect(core.settings.geo.geositeSource, isEmpty, reason: 'nothing saved');

    // Typing again clears the old complaint.
    await tester.enterText(find.widgetWithText(TextField, 'Источник geosite.dat'), 'https://example.com/geosite.dat');
    await tester.pump();
    expect(find.textContaining('скорее всего веб-страница'), findsNothing);
    await unmount(tester);
  });
}
