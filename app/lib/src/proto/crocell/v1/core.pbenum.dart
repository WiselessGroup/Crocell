// This is a generated file - do not edit.
//
// Generated from crocell/v1/core.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class ConnectionState extends $pb.ProtobufEnum {
  static const ConnectionState CONNECTION_STATE_UNSPECIFIED = ConnectionState._(
      0, _omitEnumNames ? '' : 'CONNECTION_STATE_UNSPECIFIED');
  static const ConnectionState CONNECTION_STATE_DISCONNECTED =
      ConnectionState._(
          1, _omitEnumNames ? '' : 'CONNECTION_STATE_DISCONNECTED');
  static const ConnectionState CONNECTION_STATE_CONNECTING =
      ConnectionState._(2, _omitEnumNames ? '' : 'CONNECTION_STATE_CONNECTING');
  static const ConnectionState CONNECTION_STATE_CONNECTED =
      ConnectionState._(3, _omitEnumNames ? '' : 'CONNECTION_STATE_CONNECTED');
  static const ConnectionState CONNECTION_STATE_DISCONNECTING =
      ConnectionState._(
          4, _omitEnumNames ? '' : 'CONNECTION_STATE_DISCONNECTING');
  static const ConnectionState CONNECTION_STATE_FAILED =
      ConnectionState._(5, _omitEnumNames ? '' : 'CONNECTION_STATE_FAILED');

  static const $core.List<ConnectionState> values = <ConnectionState>[
    CONNECTION_STATE_UNSPECIFIED,
    CONNECTION_STATE_DISCONNECTED,
    CONNECTION_STATE_CONNECTING,
    CONNECTION_STATE_CONNECTED,
    CONNECTION_STATE_DISCONNECTING,
    CONNECTION_STATE_FAILED,
  ];

  static final $core.List<ConnectionState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 5);
  static ConnectionState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ConnectionState._(super.value, super.name);
}

/// How a subscription's rules meet the global ones while it is connected.
/// The names are set operations, the global rules on the left and the
/// subscription's on the right. A subscription with no rules of its own
/// runs on the global ones whatever the mode.
class RoutingMode extends $pb.ProtobufEnum {
  /// Added before subscriptions had rules: DIFFERENCE_LEFT until the person
  /// chooses, so an update changes nobody's routing.
  static const RoutingMode ROUTING_MODE_UNSPECIFIED =
      RoutingMode._(0, _omitEnumNames ? '' : 'ROUTING_MODE_UNSPECIFIED');
  static const RoutingMode ROUTING_MODE_UNION =
      RoutingMode._(1, _omitEnumNames ? '' : 'ROUTING_MODE_UNION');
  static const RoutingMode ROUTING_MODE_DIFFERENCE_RIGHT =
      RoutingMode._(2, _omitEnumNames ? '' : 'ROUTING_MODE_DIFFERENCE_RIGHT');
  static const RoutingMode ROUTING_MODE_DIFFERENCE_LEFT =
      RoutingMode._(3, _omitEnumNames ? '' : 'ROUTING_MODE_DIFFERENCE_LEFT');
  static const RoutingMode ROUTING_MODE_INTERSECTION =
      RoutingMode._(4, _omitEnumNames ? '' : 'ROUTING_MODE_INTERSECTION');

  static const $core.List<RoutingMode> values = <RoutingMode>[
    ROUTING_MODE_UNSPECIFIED,
    ROUTING_MODE_UNION,
    ROUTING_MODE_DIFFERENCE_RIGHT,
    ROUTING_MODE_DIFFERENCE_LEFT,
    ROUTING_MODE_INTERSECTION,
  ];

  static final $core.List<RoutingMode?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static RoutingMode? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const RoutingMode._(super.value, super.name);
}

class WhitelistHint extends $pb.ProtobufEnum {
  static const WhitelistHint WHITELIST_HINT_UNSPECIFIED =
      WhitelistHint._(0, _omitEnumNames ? '' : 'WHITELIST_HINT_UNSPECIFIED');
  static const WhitelistHint WHITELIST_HINT_WEAK =
      WhitelistHint._(1, _omitEnumNames ? '' : 'WHITELIST_HINT_WEAK');
  static const WhitelistHint WHITELIST_HINT_LIKELY =
      WhitelistHint._(2, _omitEnumNames ? '' : 'WHITELIST_HINT_LIKELY');
  static const WhitelistHint WHITELIST_HINT_MARKED =
      WhitelistHint._(3, _omitEnumNames ? '' : 'WHITELIST_HINT_MARKED');

  static const $core.List<WhitelistHint> values = <WhitelistHint>[
    WHITELIST_HINT_UNSPECIFIED,
    WHITELIST_HINT_WEAK,
    WHITELIST_HINT_LIKELY,
    WHITELIST_HINT_MARKED,
  ];

  static final $core.List<WhitelistHint?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static WhitelistHint? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const WhitelistHint._(super.value, super.name);
}

class Verdict extends $pb.ProtobufEnum {
  static const Verdict VERDICT_UNSPECIFIED =
      Verdict._(0, _omitEnumNames ? '' : 'VERDICT_UNSPECIFIED');
  static const Verdict VERDICT_NO_INTERNET =
      Verdict._(1, _omitEnumNames ? '' : 'VERDICT_NO_INTERNET');
  static const Verdict VERDICT_WHITELIST =
      Verdict._(2, _omitEnumNames ? '' : 'VERDICT_WHITELIST');
  static const Verdict VERDICT_CUT =
      Verdict._(3, _omitEnumNames ? '' : 'VERDICT_CUT');
  static const Verdict VERDICT_NODE_BLOCKED =
      Verdict._(4, _omitEnumNames ? '' : 'VERDICT_NODE_BLOCKED');
  static const Verdict VERDICT_NODE_DOWN =
      Verdict._(5, _omitEnumNames ? '' : 'VERDICT_NODE_DOWN');
  static const Verdict VERDICT_INTERCEPTED =
      Verdict._(6, _omitEnumNames ? '' : 'VERDICT_INTERCEPTED');
  static const Verdict VERDICT_NO_TRAFFIC =
      Verdict._(7, _omitEnumNames ? '' : 'VERDICT_NO_TRAFFIC');

  static const $core.List<Verdict> values = <Verdict>[
    VERDICT_UNSPECIFIED,
    VERDICT_NO_INTERNET,
    VERDICT_WHITELIST,
    VERDICT_CUT,
    VERDICT_NODE_BLOCKED,
    VERDICT_NODE_DOWN,
    VERDICT_INTERCEPTED,
    VERDICT_NO_TRAFFIC,
  ];

  static final $core.List<Verdict?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 7);
  static Verdict? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const Verdict._(super.value, super.name);
}

class TunnelMode extends $pb.ProtobufEnum {
  static const TunnelMode TUNNEL_MODE_UNSPECIFIED =
      TunnelMode._(0, _omitEnumNames ? '' : 'TUNNEL_MODE_UNSPECIFIED');
  static const TunnelMode TUNNEL_MODE_SYSTEM_PROXY =
      TunnelMode._(1, _omitEnumNames ? '' : 'TUNNEL_MODE_SYSTEM_PROXY');
  static const TunnelMode TUNNEL_MODE_TUN =
      TunnelMode._(2, _omitEnumNames ? '' : 'TUNNEL_MODE_TUN');

  static const $core.List<TunnelMode> values = <TunnelMode>[
    TUNNEL_MODE_UNSPECIFIED,
    TUNNEL_MODE_SYSTEM_PROXY,
    TUNNEL_MODE_TUN,
  ];

  static final $core.List<TunnelMode?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static TunnelMode? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const TunnelMode._(super.value, super.name);
}

/// Where matching traffic goes.
class RouteAction extends $pb.ProtobufEnum {
  static const RouteAction ROUTE_ACTION_UNSPECIFIED =
      RouteAction._(0, _omitEnumNames ? '' : 'ROUTE_ACTION_UNSPECIFIED');
  static const RouteAction ROUTE_ACTION_PROXY =
      RouteAction._(1, _omitEnumNames ? '' : 'ROUTE_ACTION_PROXY');
  static const RouteAction ROUTE_ACTION_DIRECT =
      RouteAction._(2, _omitEnumNames ? '' : 'ROUTE_ACTION_DIRECT');
  static const RouteAction ROUTE_ACTION_BLOCK =
      RouteAction._(3, _omitEnumNames ? '' : 'ROUTE_ACTION_BLOCK');

  static const $core.List<RouteAction> values = <RouteAction>[
    ROUTE_ACTION_UNSPECIFIED,
    ROUTE_ACTION_PROXY,
    ROUTE_ACTION_DIRECT,
    ROUTE_ACTION_BLOCK,
  ];

  static final $core.List<RouteAction?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static RouteAction? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const RouteAction._(super.value, super.name);
}

/// What a rule matches. Specific beats general: rules apply in this order,
/// so a single site in Proxy wins over a geosite set in Direct.
class RuleKind extends $pb.ProtobufEnum {
  static const RuleKind RULE_KIND_UNSPECIFIED =
      RuleKind._(0, _omitEnumNames ? '' : 'RULE_KIND_UNSPECIFIED');
  static const RuleKind RULE_KIND_PROCESS_PATH =
      RuleKind._(1, _omitEnumNames ? '' : 'RULE_KIND_PROCESS_PATH');
  static const RuleKind RULE_KIND_PROCESS_NAME =
      RuleKind._(2, _omitEnumNames ? '' : 'RULE_KIND_PROCESS_NAME');
  static const RuleKind RULE_KIND_DOMAIN =
      RuleKind._(3, _omitEnumNames ? '' : 'RULE_KIND_DOMAIN');
  static const RuleKind RULE_KIND_DOMAIN_WILDCARD =
      RuleKind._(4, _omitEnumNames ? '' : 'RULE_KIND_DOMAIN_WILDCARD');
  static const RuleKind RULE_KIND_DOMAIN_SUFFIX =
      RuleKind._(5, _omitEnumNames ? '' : 'RULE_KIND_DOMAIN_SUFFIX');
  static const RuleKind RULE_KIND_IP_CIDR =
      RuleKind._(6, _omitEnumNames ? '' : 'RULE_KIND_IP_CIDR');
  static const RuleKind RULE_KIND_GEOSITE =
      RuleKind._(7, _omitEnumNames ? '' : 'RULE_KIND_GEOSITE');
  static const RuleKind RULE_KIND_GEOIP =
      RuleKind._(8, _omitEnumNames ? '' : 'RULE_KIND_GEOIP');

  static const $core.List<RuleKind> values = <RuleKind>[
    RULE_KIND_UNSPECIFIED,
    RULE_KIND_PROCESS_PATH,
    RULE_KIND_PROCESS_NAME,
    RULE_KIND_DOMAIN,
    RULE_KIND_DOMAIN_WILDCARD,
    RULE_KIND_DOMAIN_SUFFIX,
    RULE_KIND_IP_CIDR,
    RULE_KIND_GEOSITE,
    RULE_KIND_GEOIP,
  ];

  static final $core.List<RuleKind?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 8);
  static RuleKind? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const RuleKind._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
