import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/core_api.dart';
import '../data/state.dart';
import '../l10n.dart';
import '../theme.dart';
import 'common.dart';
import 'routing_panel.dart';

/// A subscription from before it had a mode runs on the global rules.
RoutingMode _modeOf(Subscription sub) =>
    sub.routingMode == RoutingMode.ROUTING_MODE_UNSPECIFIED ? RoutingMode.ROUTING_MODE_DIFFERENCE_LEFT : sub.routingMode;

/// The set operation first, for those who think in them, then what it does.
Map<RoutingMode, String> get _modes => {
  RoutingMode.ROUTING_MODE_UNION: tr(
    'Объединение: оба набора, в споре главнее подписка',
    'Union: both sets, the subscription wins a dispute',
  ),
  RoutingMode.ROUTING_MODE_DIFFERENCE_RIGHT: tr(
    'Разность, правая: только правила подписки',
    "Right difference: the subscription's rules only",
  ),
  RoutingMode.ROUTING_MODE_DIFFERENCE_LEFT: tr('Разность, левая: только общие правила', 'Left difference: the global rules only'),
  RoutingMode.ROUTING_MODE_INTERSECTION: tr('Пересечение: только правила, которые есть в обоих', 'Intersection: only the rules both have'),
};

/// One subscription's own rules and how they meet the global ones. Every
/// change is saved at once, as in the global routing settings.
class SubscriptionRoutingDialog extends ConsumerWidget {
  const SubscriptionRoutingDialog({super.key, required this.subscriptionId});

  final String subscriptionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final t = context.tokens;
    final sub = ref.watch(subscriptionsProvider).value?.where((s) => s.id == subscriptionId).firstOrNull;
    if (sub == null) return const SizedBox.shrink(); // removed meanwhile
    final mode = _modeOf(sub);
    final notifier = ref.read(subscriptionsProvider.notifier);

    Future<void> save(Future<void> Function() change) async {
      try {
        await change();
      } catch (e) {
        if (context.mounted) showError(context, e);
      }
    }

    // Writing rules for a subscription that ran on the global ones only
    // because it is old means wanting them to work.
    final editMode = sub.routingMode == RoutingMode.ROUTING_MODE_UNSPECIFIED ? RoutingMode.ROUTING_MODE_UNION : sub.routingMode;
    Future<void> setRules(List<RouteRule> rules, [RouteAction? finalAction]) =>
        notifier.setRouting(sub.id, editMode, edited: true, rules: rules, finalAction: finalAction ?? sub.finalAction);
    bool same(RouteRule a, RouteRule b) => a.kind == b.kind && a.value == b.value;
    final sink = RuleSink(
      add: (added) => setRules([
        for (final r in sub.rules)
          if (!added.any((a) => same(a, r))) r,
        ...added,
      ]),
      remove: (removed) => setRules([
        for (final r in sub.rules)
          if (!removed.any((x) => same(x, r))) r,
      ]),
    );

    final fromProvider = !sub.rulesEdited && sub.rules.isNotEmpty;
    // Dialog, not AlertDialog: that one measures its content's intrinsic
    // width, which the panel's LayoutBuilders cannot give.
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('Правила подписки', 'Subscription rules'), style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(
                fromProvider
                    ? tr(
                        'Эти правила прислал провайдер. Они действуют, пока вы подключены к «${sub.title}». '
                            'Измените что-нибудь, и дальше будут действовать ваши.',
                        'The provider sent these rules. They apply while you are connected to "${sub.title}". '
                            'Change anything and yours apply from then on.',
                      )
                    : tr(
                        'Действуют, пока вы подключены к «${sub.title}». Общие правила остаются в настройках.',
                        'They apply while you are connected to "${sub.title}". The global rules stay in Settings.',
                      ),
                style: theme.textTheme.bodyMedium?.copyWith(color: t.muted),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<RoutingMode>(
                key: ValueKey(mode),
                initialValue: mode,
                isExpanded: true,
                decoration: InputDecoration(labelText: tr('Как сочетать с общими правилами', 'How they meet the global rules')),
                items: [
                  for (final m in _modes.entries)
                    DropdownMenuItem(
                      value: m.key,
                      child: Text(m.value, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (m) => m == null
                    ? null
                    : save(() => notifier.setRouting(sub.id, m, edited: sub.rulesEdited, rules: sub.rules, finalAction: sub.finalAction)),
              ),
              const SizedBox(height: 16),
              RoutingPanel(rules: sub.rules, sink: sink),
              const SizedBox(height: 16),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  Text(tr('Всё остальное', 'Everything else'), style: theme.textTheme.titleSmall),
                  SegmentedButton<RouteAction>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: RouteAction.ROUTE_ACTION_UNSPECIFIED, label: Text(tr('Как в общих', 'As global'))),
                      ButtonSegment(value: RouteAction.ROUTE_ACTION_PROXY, label: Text(tr('Через VPN', 'Through VPN'))),
                      ButtonSegment(value: RouteAction.ROUTE_ACTION_DIRECT, label: Text(tr('Напрямую', 'Direct'))),
                    ],
                    selected: {sub.finalAction},
                    onSelectionChanged: (v) => save(() => setRules(sub.rules, v.first)),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: 8,
                overflowSpacing: 8,
                children: [
                  if (sub.rulesEdited)
                    TextButton(
                      onPressed: () => save(() => notifier.setRouting(sub.id, mode)),
                      child: Text(
                        sub.hasRouting()
                            ? tr('Вернуть правила провайдера', "Back to the provider's rules")
                            : tr('Убрать правила подписки', "Remove the subscription's rules"),
                      ),
                    ),
                  FilledButton(onPressed: () => Navigator.pop(context), child: Text(tr('Готово', 'Done'))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
