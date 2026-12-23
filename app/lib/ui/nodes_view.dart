import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/core_api.dart';
import '../data/state.dart';
import '../l10n.dart';
import '../theme.dart';
import 'add_subscription.dart';
import 'common.dart';
import 'edit_subscription.dart';
import 'format.dart';

/// Subscriptions and their nodes. Picking a node switches to it right away
/// when connected, or makes it the one the big button will use.
///
/// Built lazily with slivers: a single subscription can carry 150+ nodes.
/// A search field appears once there is enough to search through, and each
/// subscription folds away.
class NodesView extends ConsumerStatefulWidget {
  const NodesView({super.key});

  /// Below this many nodes in total a search field is clutter.
  static const searchThreshold = 12;

  @override
  ConsumerState<NodesView> createState() => _NodesViewState();
}

class _NodesViewState extends ConsumerState<NodesView> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subs = ref.watch(subscriptionsProvider);
    final status = ref.watch(statusProvider).value;
    final collapsed = ref.watch(collapsedProvider);
    final t = context.tokens;

    return switch (subs) {
      AsyncData(:final value) when value.isEmpty => _Empty(onAdd: () => showAddSubscription(context)),
      AsyncData(:final value) => () {
        final total = value.fold<int>(0, (n, s) => n + s.nodes.length);
        final query = _query.text;
        final hideDown = ref.watch(hideUnavailableProvider);
        bool isSelected(Subscription sub, Node n) => status?.subscriptionId == sub.id && status?.nodeId == n.id;
        final down = [
          for (final sub in value)
            for (final n in sub.nodes)
              if (nodeUnavailable(n) && !isSelected(sub, n)) n,
        ].length;
        var anyMatch = false;

        final slivers = <Widget>[
          if (total > NodesView.searchThreshold)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: TextField(
                  controller: _query,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: tr('Найти ноду или страну', 'Find a node or country'),
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: tr('Очистить', 'Clear'),
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(_query.clear),
                          ),
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _HideUnavailable(on: hideDown, hidden: down),
            ),
          ),
        ];

        // On a whitelist network the nodes that may get through come first.
        final whitelist = onWhitelistNetwork(status);
        for (final sub in value) {
          var nodes = [
            for (final n in sub.nodes)
              // The node in use stays, working or not: hiding it would lose
              // what the button connects to.
              if (nodeMatches(n, query) && !(hideDown && nodeUnavailable(n) && !isSelected(sub, n))) n,
          ];
          if (whitelist) nodes = whitelistFirst(nodes);
          if ((query.isNotEmpty || hideDown) && nodes.isEmpty) continue;
          anyMatch = true;
          // Searching unfolds everything: hidden matches help nobody.
          final folded = query.isEmpty && collapsed.contains(sub.id);

          slivers.add(
            SliverToBoxAdapter(
              child: _SubscriptionHeader(sub: sub, shown: nodes.length, folded: folded),
            ),
          );
          slivers.add(const SliverToBoxAdapter(child: SizedBox(height: 8)));
          if (!folded) {
            slivers.add(
              DecoratedSliver(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.outline),
                ),
                sliver: SliverList.separated(
                  itemCount: nodes.length,
                  separatorBuilder: (_, _) => const Divider(indent: 66),
                  itemBuilder: (_, i) => _NodeRow(
                    sub: sub,
                    node: nodes[i],
                    selected: status?.subscriptionId == sub.id && status?.nodeId == nodes[i].id,
                  ),
                ),
              ),
            );
          }
          slivers.add(const SliverToBoxAdapter(child: SizedBox(height: 24)));
        }

        if (!anyMatch) {
          slivers.add(
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Text(
                  tr('Ничего не нашлось по «$query»', 'Nothing found for "$query"'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: t.muted),
                ),
              ),
            ),
          );
        }

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              sliver: SliverMainAxisGroup(slivers: slivers),
            ),
          ],
        );
      }(),
      AsyncError(:final error) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('$error', textAlign: TextAlign.center),
        ),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

/// Folded subscriptions. In memory: a fresh start shows everything.
/// A node whose last check failed. Unchecked nodes are not unavailable:
/// nothing is known about them yet.
bool nodeUnavailable(Node n) => n.hasLastProbe() && n.lastProbe.error.isNotEmpty;

/// "Hide unavailable" in the node list. Off until the person turns it on,
/// then remembered across starts.
final hideUnavailableProvider = NotifierProvider<_HideUnavailableNotifier, bool>(_HideUnavailableNotifier.new);

class _HideUnavailableNotifier extends Notifier<bool> {
  static const _key = 'hide_unavailable_nodes';

  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getBool(_key) ?? false;
      if (saved != state) state = saved;
    } catch (_) {
      // No preferences store (tests): the default stays.
    }
  }

  Future<void> set(bool on) async {
    state = on;
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, on);
    } catch (_) {}
  }
}

class _HideUnavailable extends ConsumerWidget {
  const _HideUnavailable({required this.on, required this.hidden});

  final bool on;

  /// Unavailable nodes the switch hides, or would hide.
  final int hidden;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final label = tr('Скрыть недоступные', 'Hide unavailable');
    // One control for screen readers: the text is the switch's label.
    return MergeSemantics(
      child: Row(
        children: [
          Expanded(
            child: Text(
              hidden == 0 ? label : '$label · $hidden',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: t.muted),
            ),
          ),
          Switch(value: on, onChanged: (v) => ref.read(hideUnavailableProvider.notifier).set(v)),
        ],
      ),
    );
  }
}

final collapsedProvider = NotifierProvider<_CollapsedNotifier, Set<String>>(_CollapsedNotifier.new);

class _CollapsedNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};
  void toggle(String id) => state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};
}

/// Says so when a subscription routes by rules of its own, so a provider's
/// profile never works unseen. Null when only the global rules apply.
String? _ownRules(Subscription sub) {
  final global = sub.routingMode == RoutingMode.ROUTING_MODE_UNSPECIFIED || sub.routingMode == RoutingMode.ROUTING_MODE_DIFFERENCE_LEFT;
  if (global || sub.rules.isEmpty) return null;
  return sub.rulesEdited
      ? tr('своих правил: ${sub.rules.length}', 'own rules: ${sub.rules.length}')
      : tr('правил от провайдера: ${sub.rules.length}', "provider's rules: ${sub.rules.length}");
}

/// What is left of the traffic limit. The line above says it in words.
class _TrafficBar extends StatelessWidget {
  const _TrafficBar({required this.left});

  final double left;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: LinearProgressIndicator(
            value: left,
            minHeight: 3,
            borderRadius: BorderRadius.circular(2),
            color: left < 0.1 ? scheme.error : scheme.primary,
            backgroundColor: scheme.onSurface.withValues(alpha: 0.12),
          ),
        ),
      ),
    );
  }
}

class _SubscriptionHeader extends ConsumerWidget {
  const _SubscriptionHeader({required this.sub, required this.shown, required this.folded});

  final Subscription sub;

  /// Nodes left after the search filter.
  final int shown;
  final bool folded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final t = context.tokens;
    final probing = ref.watch(probingProvider).contains(sub.id);
    final q = quota(sub);
    final left = trafficLeft(sub);
    final notifier = ref.read(subscriptionsProvider.notifier);

    Future<void> run(Future<void> Function() action) async {
      try {
        await action();
      } catch (e) {
        if (context.mounted) showError(context, e);
      }
    }

    final count = shown == sub.nodes.length
        ? tr(
            '${sub.nodes.length} ${_plural(sub.nodes.length, 'нода', 'ноды', 'нод')}',
            '${sub.nodes.length} ${sub.nodes.length == 1 ? 'node' : 'nodes'}',
          )
        : tr('$shown из ${sub.nodes.length}', '$shown of ${sub.nodes.length}');

    return Row(
      children: [
        IconButton(
          tooltip: folded ? tr('Развернуть', 'Expand') : tr('Свернуть', 'Collapse'),
          icon: AnimatedRotation(
            turns: folded ? -0.25 : 0,
            duration: const Duration(milliseconds: 150),
            child: const Icon(Icons.expand_more_rounded),
          ),
          onPressed: () => ref.read(collapsedProvider.notifier).toggle(sub.id),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sub.title.isNotEmpty ? sub.title : sub.urlMasked,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
              Text([count, ?q, ?_ownRules(sub)].join(' · '), style: theme.textTheme.bodySmall?.copyWith(color: t.muted)),
              if (left != null) _TrafficBar(left: left),
            ],
          ),
        ),
        // Icons in a row rather than a menu: people did not find refresh
        // and remove behind "More".
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: probing ? tr('Проверяю ноды…', 'Checking nodes…') : tr('Проверить ноды', 'Check nodes'),
          onPressed: probing ? null : () => run(() => notifier.probe(sub.id)),
          icon: probing
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.check_circle_outline_rounded),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: tr('Обновить подписку', 'Refresh subscription'),
          icon: const Icon(Icons.refresh_rounded),
          onPressed: () => run(() => notifier.refresh(sub.id)),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: tr('Изменить подписку', 'Edit subscription'),
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => showDialog<void>(context: context, builder: (_) => EditSubscriptionDialog(sub: sub)),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: tr('Удалить подписку', 'Remove subscription'),
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: () async {
            if (await _confirmRemove(context, sub)) await run(() => notifier.remove(sub.id));
          },
        ),
      ],
    );
  }

  Future<bool> _confirmRemove(BuildContext context, Subscription sub) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          tr(
            'Удалить «${sub.title.isNotEmpty ? sub.title : sub.urlMasked}»?',
            'Remove "${sub.title.isNotEmpty ? sub.title : sub.urlMasked}"?',
          ),
        ),
        content: Text(
          tr(
            'Ноды из неё пропадут. Если VPN подключён через неё, он отключится. '
                'Вернуть можно, снова добавив ссылку.',
            'Its nodes will be gone. If the VPN is connected through it, it will disconnect. '
                'You can bring it back by adding the link again.',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tr('Отмена', 'Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(tr('Удалить', 'Remove'))),
        ],
      ),
    );
    return ok ?? false;
  }
}

class _NodeRow extends ConsumerWidget {
  const _NodeRow({required this.sub, required this.node, required this.selected});

  final Subscription sub;
  final Node node;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final t = context.tokens;
    final probe = node.hasLastProbe() ? node.lastProbe : null;

    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: selected
            ? null
            : () async {
                try {
                  await ref.read(connectionProvider).select(sub.id, node.id);
                } catch (e) {
                  if (context.mounted) showError(context, e);
                }
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              CountryBadge.forNode(node),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName(node.name),
                      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: selected ? FontWeight.w600 : null),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    QualityLine(probe: probe),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // A marked node says so in its name; a likely one gets a hint.
              if (node.whitelist == WhitelistHint.WHITELIST_HINT_LIKELY)
                Tooltip(
                  message: tr(
                    'Похоже, работает при белых списках: адрес для маскировки из разрешённых и вход в России',
                    'Likely works on whitelist networks: an allowed cover name and an entry in Russia',
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(tr('БС?', 'WL?'), style: theme.textTheme.labelSmall?.copyWith(color: t.brandText)),
                  ),
                ),
              Text(nodeKind(node), style: theme.textTheme.labelSmall?.copyWith(color: t.muted)),
              SizedBox(
                width: 36,
                child: selected
                    ? Icon(Icons.check_rounded, color: t.brandText, semanticLabel: tr('Выбрана', 'Selected'))
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.dns_outlined, size: 40, color: context.tokens.muted),
            const SizedBox(height: 12),
            Text(tr('Здесь будут ноды', 'Nodes will show up here'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              tr(
                'Добавьте подписку, и Crocell покажет все ноды из неё.',
                'Add a subscription, and Crocell will show all its nodes.',
              ),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: context.tokens.muted),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_link_rounded),
              label: Text(tr('Добавить подписку', 'Add subscription')),
            ),
          ],
        ),
      ),
    );
  }
}

String _plural(int n, String one, String few, String many) {
  final mod10 = n % 10, mod100 = n % 100;
  if (mod10 == 1 && mod100 != 11) return one;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
  return many;
}
