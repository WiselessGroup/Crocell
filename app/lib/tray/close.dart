import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../host.dart';
import '../l10n.dart';
import '../notify/alerts.dart';
import '../quit.dart';
import '../update/how_to_update.dart';
import 'tray.dart';

/// What the window's close button does. [ask] is also "never chosen".
enum CloseAction { ask, stay, quit }

/// On a computer the service outlives the window, so closing can mean two
/// things. On a phone the system decides.
bool asksOnClose(Host host) => host.kind != HostKind.android && host.kind != HostKind.other;

const _key = 'close_action';

Future<CloseAction> loadCloseAction() async {
  try {
    final saved = (await SharedPreferences.getInstance()).getString(_key);
    return CloseAction.values.asNameMap()[saved] ?? CloseAction.ask;
  } catch (_) {
    return CloseAction.ask; // no preferences store
  }
}

Future<void> saveCloseAction(CloseAction action) async =>
    (await SharedPreferences.getInstance()).setString(_key, action.name);

/// Staying, in this system's words. Linux has no tray: the window goes and
/// the service carries on alone.
String _stayLabel(Host host) => switch (host.kind) {
      HostKind.windows => tr('Спрятать в трей', 'Close to tray'),
      HostKind.macos => tr('Спрятать в строку меню', 'Close to menu bar'),
      _ => tr('Закрыть окно', 'Close window'),
    };

const _window = MethodChannel('crocell/window');

/// Takes the close button over from the system: it asks, or does what the
/// person chose before. Until this runs the window closes as it always did.
/// Watch it once from the root widget.
final closeButtonProvider = Provider<void>((ref) {
  final host = ref.watch(hostProvider);
  if (!asksOnClose(host)) return;

  var asking = false;
  _window.setMethodCallHandler((call) async {
    if (call.method != 'closeRequested' || asking) return;
    var action = await loadCloseAction();
    if (action == CloseAction.ask) {
      asking = true;
      try {
        await presentWindow(); // closed from the taskbar while minimised
        final context = rootNavigatorKey.currentContext;
        if (context == null || !context.mounted) return;
        final picked = await showDialog<(CloseAction, bool)>(context: context, builder: (_) => _ClosePrompt(host: host));
        if (picked == null) return; // Esc or a click outside: stay open
        action = picked.$1;
        if (picked.$2) await saveCloseAction(action);
      } finally {
        asking = false;
      }
    }
    if (action == CloseAction.quit) {
      await quitCompletely(ref);
    } else if (trayShownOn(host)) {
      await _window.invokeMethod<void>('hide');
    } else {
      ref.read(appExitProvider)();
    }
  });
  ref.onDispose(() => _window.setMethodCallHandler(null));
  unawaited(_window.invokeMethod<void>('setAskOnClose', true).catchError((Object e) => debugPrint('close: $e')));
});

class _ClosePrompt extends StatefulWidget {
  const _ClosePrompt({required this.host});
  final Host host;

  @override
  State<_ClosePrompt> createState() => _ClosePromptState();
}

class _ClosePromptState extends State<_ClosePrompt> {
  var _remember = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(tr('Закрыть Crocell?', 'Close Crocell?')),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(switch (widget.host.kind) {
              HostKind.windows => tr(
                  'В трее Crocell продолжит работать, VPN не отключится. Если выйти совсем, VPN отключится.',
                  'In the tray Crocell keeps running and the VPN stays on. Quitting completely turns the VPN off.',
                ),
              HostKind.macos => tr(
                  'В строке меню Crocell продолжит работать, VPN не отключится. Если выйти совсем, VPN отключится.',
                  'In the menu bar Crocell keeps running and the VPN stays on. Quitting completely turns the VPN off.',
                ),
              _ => tr(
                  'Если закрыть только окно, VPN не отключится: его держит служба. Если выйти совсем, VPN отключится.',
                  'Closing just the window leaves the VPN on: the service keeps it. Quitting completely turns the VPN off.',
                ),
            }),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(tr('Больше не спрашивать', "Don't ask again")),
              subtitle: Text(tr('Изменить можно в настройках.', 'You can change this in Settings.')),
              value: _remember,
              onChanged: (v) => setState(() => _remember = v ?? false),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, (CloseAction.quit, _remember)),
          child: Text(tr('Выйти совсем', 'Quit completely')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, (CloseAction.stay, _remember)),
          child: Text(_stayLabel(widget.host)),
        ),
      ],
    );
  }
}

/// The same choice in Settings, so "don't ask again" can be taken back.
class CloseActionTile extends StatefulWidget {
  const CloseActionTile({super.key, required this.host});
  final Host host;

  @override
  State<CloseActionTile> createState() => _CloseActionTileState();
}

class _CloseActionTileState extends State<CloseActionTile> {
  CloseAction? _action;

  @override
  void initState() {
    super.initState();
    loadCloseAction().then((a) {
      if (mounted) setState(() => _action = a);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<CloseAction>(
      key: ValueKey(_action), // the saved choice arrives after the first build
      initialValue: _action,
      isExpanded: true,
      decoration: InputDecoration(labelText: tr('При закрытии окна', 'When the window closes')),
      items: [
        DropdownMenuItem(value: CloseAction.ask, child: Text(tr('Спрашивать', 'Ask'))),
        DropdownMenuItem(value: CloseAction.stay, child: Text(_stayLabel(widget.host), overflow: TextOverflow.ellipsis)),
        DropdownMenuItem(value: CloseAction.quit, child: Text(tr('Выйти совсем', 'Quit completely'))),
      ],
      onChanged: (a) {
        if (a == null) return;
        _action = a;
        unawaited(saveCloseAction(a));
      },
    );
  }
}
