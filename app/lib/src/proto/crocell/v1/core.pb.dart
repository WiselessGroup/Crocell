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

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart'
    as $1;

import 'core.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'core.pbenum.dart';

class Status extends $pb.GeneratedMessage {
  factory Status({
    ConnectionState? state,
    $core.String? subscriptionId,
    $core.String? nodeId,
    $1.Timestamp? connectedSince,
    Traffic? traffic,
    $core.String? error,
    TunnelMode? tunnelMode,
    $core.int? mixedPort,
    ProbeResult? liveCheck,
    $core.bool? checking,
    $core.String? coreVersion,
    $core.Iterable<FavoriteNode>? favorites,
    $core.String? nodeName,
    $core.bool? quitting,
    $core.bool? killSwitchBlocking,
    $fixnum.Int64? subscriptionsRevision,
  }) {
    final result = Status._();
    if (state != null) result.state = state;
    if (subscriptionId != null) result.subscriptionId = subscriptionId;
    if (nodeId != null) result.nodeId = nodeId;
    if (connectedSince != null) result.connectedSince = connectedSince;
    if (traffic != null) result.traffic = traffic;
    if (error != null) result.error = error;
    if (tunnelMode != null) result.tunnelMode = tunnelMode;
    if (mixedPort != null) result.mixedPort = mixedPort;
    if (liveCheck != null) result.liveCheck = liveCheck;
    if (checking != null) result.checking = checking;
    if (coreVersion != null) result.coreVersion = coreVersion;
    if (favorites != null) result.favorites.addAll(favorites);
    if (nodeName != null) result.nodeName = nodeName;
    if (quitting != null) result.quitting = quitting;
    if (killSwitchBlocking != null)
      result.killSwitchBlocking = killSwitchBlocking;
    if (subscriptionsRevision != null)
      result.subscriptionsRevision = subscriptionsRevision;
    return result;
  }

  Status._();

  factory Status.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Status()..mergeFromBuffer(data, registry);
  factory Status.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Status()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Status',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: Status.$_createMessage)
    ..aE<ConnectionState>(1, _omitFieldNames ? '' : 'state',
        enumValues: ConnectionState.values)
    ..aOS(2, _omitFieldNames ? '' : 'subscriptionId')
    ..aOS(3, _omitFieldNames ? '' : 'nodeId')
    ..aOM<$1.Timestamp>(4, _omitFieldNames ? '' : 'connectedSince',
        subBuilder: $1.Timestamp.$_createMessage)
    ..aOM<Traffic>(5, _omitFieldNames ? '' : 'traffic',
        subBuilder: Traffic.$_createMessage)
    ..aOS(6, _omitFieldNames ? '' : 'error')
    ..aE<TunnelMode>(7, _omitFieldNames ? '' : 'tunnelMode',
        enumValues: TunnelMode.values)
    ..aI(8, _omitFieldNames ? '' : 'mixedPort', fieldType: $pb.PbFieldType.OU3)
    ..aOM<ProbeResult>(9, _omitFieldNames ? '' : 'liveCheck',
        subBuilder: ProbeResult.$_createMessage)
    ..aOB(10, _omitFieldNames ? '' : 'checking')
    ..aOS(11, _omitFieldNames ? '' : 'coreVersion')
    ..pPM<FavoriteNode>(12, _omitFieldNames ? '' : 'favorites',
        subBuilder: FavoriteNode.$_createMessage)
    ..aOS(13, _omitFieldNames ? '' : 'nodeName')
    ..aOB(14, _omitFieldNames ? '' : 'quitting')
    ..aOB(15, _omitFieldNames ? '' : 'killSwitchBlocking')
    ..a<$fixnum.Int64>(
        16, _omitFieldNames ? '' : 'subscriptionsRevision', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Status clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Status copyWith(void Function(Status) updates) =>
      super.copyWith((message) => updates(message as Status)) as Status;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Status() / Status.new instead')
  static Status create() => Status._();
  static $pb.GeneratedMessage $_createMessage() => Status._();
  @$core.override
  Status createEmptyInstance() => Status._();
  @$core.pragma('dart2js:noInline')
  static Status getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Status>(Status.$_createMessage);
  static Status? _defaultInstance;

  @$pb.TagNumber(1)
  ConnectionState get state => $_getN(0);
  @$pb.TagNumber(1)
  set state(ConnectionState value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);

  /// While disconnected: the node Connect would resume.
  @$pb.TagNumber(2)
  $core.String get subscriptionId => $_getSZ(1);
  @$pb.TagNumber(2)
  set subscriptionId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSubscriptionId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSubscriptionId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get nodeId => $_getSZ(2);
  @$pb.TagNumber(3)
  set nodeId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNodeId() => $_has(2);
  @$pb.TagNumber(3)
  void clearNodeId() => $_clearField(3);

  @$pb.TagNumber(4)
  $1.Timestamp get connectedSince => $_getN(3);
  @$pb.TagNumber(4)
  set connectedSince($1.Timestamp value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasConnectedSince() => $_has(3);
  @$pb.TagNumber(4)
  void clearConnectedSince() => $_clearField(4);
  @$pb.TagNumber(4)
  $1.Timestamp ensureConnectedSince() => $_ensure(3);

  @$pb.TagNumber(5)
  Traffic get traffic => $_getN(4);
  @$pb.TagNumber(5)
  set traffic(Traffic value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasTraffic() => $_has(4);
  @$pb.TagNumber(5)
  void clearTraffic() => $_clearField(5);
  @$pb.TagNumber(5)
  Traffic ensureTraffic() => $_ensure(4);

  /// Human-readable reason when state is FAILED. Never contains secrets.
  @$pb.TagNumber(6)
  $core.String get error => $_getSZ(5);
  @$pb.TagNumber(6)
  set error($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasError() => $_has(5);
  @$pb.TagNumber(6)
  void clearError() => $_clearField(6);

  @$pb.TagNumber(7)
  TunnelMode get tunnelMode => $_getN(6);
  @$pb.TagNumber(7)
  set tunnelMode(TunnelMode value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasTunnelMode() => $_has(6);
  @$pb.TagNumber(7)
  void clearTunnelMode() => $_clearField(7);

  /// HTTP+SOCKS on 127.0.0.1 while connected, for the client to put into
  /// the system proxy settings (that has to happen as the user, not root).
  @$pb.TagNumber(8)
  $core.int get mixedPort => $_getIZ(7);
  @$pb.TagNumber(8)
  set mixedPort($core.int value) => $_setUnsignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasMixedPort() => $_has(7);
  @$pb.TagNumber(8)
  void clearMixedPort() => $_clearField(8);

  /// Does the internet actually work through the VPN? Checked right after
  /// connecting and every couple of minutes while connected, along the path
  /// the system uses (TUN or the mixed port). Unset until the first check.
  /// Not "check": that name collides with GeneratedMessage.check() in Dart.
  @$pb.TagNumber(9)
  ProbeResult get liveCheck => $_getN(8);
  @$pb.TagNumber(9)
  set liveCheck(ProbeResult value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasLiveCheck() => $_has(8);
  @$pb.TagNumber(9)
  void clearLiveCheck() => $_clearField(9);
  @$pb.TagNumber(9)
  ProbeResult ensureLiveCheck() => $_ensure(8);

  @$pb.TagNumber(10)
  $core.bool get checking => $_getBF(9);
  @$pb.TagNumber(10)
  set checking($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasChecking() => $_has(9);
  @$pb.TagNumber(10)
  void clearChecking() => $_clearField(10);

  /// The service's own version. After an app update the service may still be
  /// the old one (Linux and macOS keep a copy of it outside the app), and the
  /// client offers to reinstall it when this differs from its own.
  @$pb.TagNumber(11)
  $core.String get coreVersion => $_getSZ(10);
  @$pb.TagNumber(11)
  set coreVersion($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasCoreVersion() => $_has(10);
  @$pb.TagNumber(11)
  void clearCoreVersion() => $_clearField(11);

  /// The most used nodes, most used first: time spent connected with the
  /// internet working, not clicks. Up to four, the current one may be among
  /// them, and the menus show three others.
  @$pb.TagNumber(12)
  $pb.PbList<FavoriteNode> get favorites => $_getList(11);

  /// The name of node_id, for those without the subscription list.
  @$pb.TagNumber(13)
  $core.String get nodeName => $_getSZ(12);
  @$pb.TagNumber(13)
  set nodeName($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasNodeName() => $_has(12);
  @$pb.TagNumber(13)
  void clearNodeName() => $_clearField(13);

  /// The service is about to exit because someone asked it to.
  @$pb.TagNumber(14)
  $core.bool get quitting => $_getBF(13);
  @$pb.TagNumber(14)
  set quitting($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasQuitting() => $_has(13);
  @$pb.TagNumber(14)
  void clearQuitting() => $_clearField(14);

  /// Kill Switch rules are up and there is no tunnel: the internet is cut off
  /// on purpose until the tunnel is back or the person disconnects.
  @$pb.TagNumber(15)
  $core.bool get killSwitchBlocking => $_getBF(14);
  @$pb.TagNumber(15)
  set killSwitchBlocking($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(15)
  $core.bool hasKillSwitchBlocking() => $_has(14);
  @$pb.TagNumber(15)
  void clearKillSwitchBlocking() => $_clearField(15);

  /// Grows each time a subscription is fetched. The service refreshes them by
  /// itself, and this is how a client knows to list them again.
  @$pb.TagNumber(16)
  $fixnum.Int64 get subscriptionsRevision => $_getI64(15);
  @$pb.TagNumber(16)
  set subscriptionsRevision($fixnum.Int64 value) => $_setInt64(15, value);
  @$pb.TagNumber(16)
  $core.bool hasSubscriptionsRevision() => $_has(15);
  @$pb.TagNumber(16)
  void clearSubscriptionsRevision() => $_clearField(16);
}

class FavoriteNode extends $pb.GeneratedMessage {
  factory FavoriteNode({
    $core.String? subscriptionId,
    $core.String? nodeId,
    $core.String? name,
  }) {
    final result = FavoriteNode._();
    if (subscriptionId != null) result.subscriptionId = subscriptionId;
    if (nodeId != null) result.nodeId = nodeId;
    if (name != null) result.name = name;
    return result;
  }

  FavoriteNode._();

  factory FavoriteNode.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FavoriteNode()..mergeFromBuffer(data, registry);
  factory FavoriteNode.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FavoriteNode()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FavoriteNode',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: FavoriteNode.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'subscriptionId')
    ..aOS(2, _omitFieldNames ? '' : 'nodeId')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FavoriteNode clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FavoriteNode copyWith(void Function(FavoriteNode) updates) =>
      super.copyWith((message) => updates(message as FavoriteNode))
          as FavoriteNode;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FavoriteNode() / FavoriteNode.new instead')
  static FavoriteNode create() => FavoriteNode._();
  static $pb.GeneratedMessage $_createMessage() => FavoriteNode._();
  @$core.override
  FavoriteNode createEmptyInstance() => FavoriteNode._();
  @$core.pragma('dart2js:noInline')
  static FavoriteNode getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FavoriteNode>(
          FavoriteNode.$_createMessage);
  static FavoriteNode? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get subscriptionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set subscriptionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSubscriptionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSubscriptionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get nodeId => $_getSZ(1);
  @$pb.TagNumber(2)
  set nodeId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNodeId() => $_has(1);
  @$pb.TagNumber(2)
  void clearNodeId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);
}

class Traffic extends $pb.GeneratedMessage {
  factory Traffic({
    $fixnum.Int64? upBytes,
    $fixnum.Int64? downBytes,
    $fixnum.Int64? upRate,
    $fixnum.Int64? downRate,
  }) {
    final result = Traffic._();
    if (upBytes != null) result.upBytes = upBytes;
    if (downBytes != null) result.downBytes = downBytes;
    if (upRate != null) result.upRate = upRate;
    if (downRate != null) result.downRate = downRate;
    return result;
  }

  Traffic._();

  factory Traffic.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Traffic()..mergeFromBuffer(data, registry);
  factory Traffic.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Traffic()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Traffic',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: Traffic.$_createMessage)
    ..a<$fixnum.Int64>(1, _omitFieldNames ? '' : 'upBytes', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..a<$fixnum.Int64>(
        2, _omitFieldNames ? '' : 'downBytes', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..a<$fixnum.Int64>(3, _omitFieldNames ? '' : 'upRate', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..a<$fixnum.Int64>(
        4, _omitFieldNames ? '' : 'downRate', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Traffic clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Traffic copyWith(void Function(Traffic) updates) =>
      super.copyWith((message) => updates(message as Traffic)) as Traffic;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Traffic() / Traffic.new instead')
  static Traffic create() => Traffic._();
  static $pb.GeneratedMessage $_createMessage() => Traffic._();
  @$core.override
  Traffic createEmptyInstance() => Traffic._();
  @$core.pragma('dart2js:noInline')
  static Traffic getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Traffic>(Traffic.$_createMessage);
  static Traffic? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get upBytes => $_getI64(0);
  @$pb.TagNumber(1)
  set upBytes($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUpBytes() => $_has(0);
  @$pb.TagNumber(1)
  void clearUpBytes() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get downBytes => $_getI64(1);
  @$pb.TagNumber(2)
  set downBytes($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDownBytes() => $_has(1);
  @$pb.TagNumber(2)
  void clearDownBytes() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get upRate => $_getI64(2);
  @$pb.TagNumber(3)
  set upRate($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUpRate() => $_has(2);
  @$pb.TagNumber(3)
  void clearUpRate() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get downRate => $_getI64(3);
  @$pb.TagNumber(4)
  set downRate($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDownRate() => $_has(3);
  @$pb.TagNumber(4)
  void clearDownRate() => $_clearField(4);
}

class GetStatusRequest extends $pb.GeneratedMessage {
  factory GetStatusRequest() => GetStatusRequest._();

  GetStatusRequest._();

  factory GetStatusRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStatusRequest()..mergeFromBuffer(data, registry);
  factory GetStatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStatusRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetStatusRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: GetStatusRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStatusRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStatusRequest copyWith(void Function(GetStatusRequest) updates) =>
      super.copyWith((message) => updates(message as GetStatusRequest))
          as GetStatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetStatusRequest() / GetStatusRequest.new instead')
  static GetStatusRequest create() => GetStatusRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetStatusRequest._();
  @$core.override
  GetStatusRequest createEmptyInstance() => GetStatusRequest._();
  @$core.pragma('dart2js:noInline')
  static GetStatusRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetStatusRequest>(
          GetStatusRequest.$_createMessage);
  static GetStatusRequest? _defaultInstance;
}

class WatchStatusRequest extends $pb.GeneratedMessage {
  factory WatchStatusRequest() => WatchStatusRequest._();

  WatchStatusRequest._();

  factory WatchStatusRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WatchStatusRequest()..mergeFromBuffer(data, registry);
  factory WatchStatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WatchStatusRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WatchStatusRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: WatchStatusRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchStatusRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchStatusRequest copyWith(void Function(WatchStatusRequest) updates) =>
      super.copyWith((message) => updates(message as WatchStatusRequest))
          as WatchStatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WatchStatusRequest() / WatchStatusRequest.new instead')
  static WatchStatusRequest create() => WatchStatusRequest._();
  static $pb.GeneratedMessage $_createMessage() => WatchStatusRequest._();
  @$core.override
  WatchStatusRequest createEmptyInstance() => WatchStatusRequest._();
  @$core.pragma('dart2js:noInline')
  static WatchStatusRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WatchStatusRequest>(
          WatchStatusRequest.$_createMessage);
  static WatchStatusRequest? _defaultInstance;
}

class ConnectRequest extends $pb.GeneratedMessage {
  factory ConnectRequest({
    $core.String? subscriptionId,
    $core.String? nodeId,
  }) {
    final result = ConnectRequest._();
    if (subscriptionId != null) result.subscriptionId = subscriptionId;
    if (nodeId != null) result.nodeId = nodeId;
    return result;
  }

  ConnectRequest._();

  factory ConnectRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectRequest()..mergeFromBuffer(data, registry);
  factory ConnectRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConnectRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: ConnectRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'subscriptionId')
    ..aOS(2, _omitFieldNames ? '' : 'nodeId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectRequest copyWith(void Function(ConnectRequest) updates) =>
      super.copyWith((message) => updates(message as ConnectRequest))
          as ConnectRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ConnectRequest() / ConnectRequest.new instead')
  static ConnectRequest create() => ConnectRequest._();
  static $pb.GeneratedMessage $_createMessage() => ConnectRequest._();
  @$core.override
  ConnectRequest createEmptyInstance() => ConnectRequest._();
  @$core.pragma('dart2js:noInline')
  static ConnectRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ConnectRequest>(
          ConnectRequest.$_createMessage);
  static ConnectRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get subscriptionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set subscriptionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSubscriptionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSubscriptionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get nodeId => $_getSZ(1);
  @$pb.TagNumber(2)
  set nodeId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNodeId() => $_has(1);
  @$pb.TagNumber(2)
  void clearNodeId() => $_clearField(2);
}

class DisconnectRequest extends $pb.GeneratedMessage {
  factory DisconnectRequest() => DisconnectRequest._();

  DisconnectRequest._();

  factory DisconnectRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisconnectRequest()..mergeFromBuffer(data, registry);
  factory DisconnectRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisconnectRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DisconnectRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: DisconnectRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisconnectRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisconnectRequest copyWith(void Function(DisconnectRequest) updates) =>
      super.copyWith((message) => updates(message as DisconnectRequest))
          as DisconnectRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DisconnectRequest() / DisconnectRequest.new instead')
  static DisconnectRequest create() => DisconnectRequest._();
  static $pb.GeneratedMessage $_createMessage() => DisconnectRequest._();
  @$core.override
  DisconnectRequest createEmptyInstance() => DisconnectRequest._();
  @$core.pragma('dart2js:noInline')
  static DisconnectRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DisconnectRequest>(
          DisconnectRequest.$_createMessage);
  static DisconnectRequest? _defaultInstance;
}

class SelectNodeRequest extends $pb.GeneratedMessage {
  factory SelectNodeRequest({
    $core.String? subscriptionId,
    $core.String? nodeId,
  }) {
    final result = SelectNodeRequest._();
    if (subscriptionId != null) result.subscriptionId = subscriptionId;
    if (nodeId != null) result.nodeId = nodeId;
    return result;
  }

  SelectNodeRequest._();

  factory SelectNodeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SelectNodeRequest()..mergeFromBuffer(data, registry);
  factory SelectNodeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SelectNodeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SelectNodeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: SelectNodeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'subscriptionId')
    ..aOS(2, _omitFieldNames ? '' : 'nodeId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SelectNodeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SelectNodeRequest copyWith(void Function(SelectNodeRequest) updates) =>
      super.copyWith((message) => updates(message as SelectNodeRequest))
          as SelectNodeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SelectNodeRequest() / SelectNodeRequest.new instead')
  static SelectNodeRequest create() => SelectNodeRequest._();
  static $pb.GeneratedMessage $_createMessage() => SelectNodeRequest._();
  @$core.override
  SelectNodeRequest createEmptyInstance() => SelectNodeRequest._();
  @$core.pragma('dart2js:noInline')
  static SelectNodeRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SelectNodeRequest>(
          SelectNodeRequest.$_createMessage);
  static SelectNodeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get subscriptionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set subscriptionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSubscriptionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSubscriptionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get nodeId => $_getSZ(1);
  @$pb.TagNumber(2)
  set nodeId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNodeId() => $_has(1);
  @$pb.TagNumber(2)
  void clearNodeId() => $_clearField(2);
}

class Subscription extends $pb.GeneratedMessage {
  factory Subscription({
    $core.String? id,
    $core.String? title,
    $core.String? urlMasked,
    $core.String? format,
    $fixnum.Int64? uploadBytes,
    $fixnum.Int64? downloadBytes,
    $fixnum.Int64? totalBytes,
    $1.Timestamp? expire,
    $core.int? updateIntervalHours,
    $core.String? webPage,
    $core.String? support,
    $core.String? announce,
    $1.Timestamp? fetchedAt,
    $core.Iterable<Node>? nodes,
    RoutingProfile? routing,
    $core.String? userAgent,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? headers,
    RoutingMode? routingMode,
    $core.Iterable<RouteRule>? rules,
    RouteAction? finalAction,
    $core.bool? rulesEdited,
  }) {
    final result = Subscription._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (urlMasked != null) result.urlMasked = urlMasked;
    if (format != null) result.format = format;
    if (uploadBytes != null) result.uploadBytes = uploadBytes;
    if (downloadBytes != null) result.downloadBytes = downloadBytes;
    if (totalBytes != null) result.totalBytes = totalBytes;
    if (expire != null) result.expire = expire;
    if (updateIntervalHours != null)
      result.updateIntervalHours = updateIntervalHours;
    if (webPage != null) result.webPage = webPage;
    if (support != null) result.support = support;
    if (announce != null) result.announce = announce;
    if (fetchedAt != null) result.fetchedAt = fetchedAt;
    if (nodes != null) result.nodes.addAll(nodes);
    if (routing != null) result.routing = routing;
    if (userAgent != null) result.userAgent = userAgent;
    if (headers != null) result.headers.addEntries(headers);
    if (routingMode != null) result.routingMode = routingMode;
    if (rules != null) result.rules.addAll(rules);
    if (finalAction != null) result.finalAction = finalAction;
    if (rulesEdited != null) result.rulesEdited = rulesEdited;
    return result;
  }

  Subscription._();

  factory Subscription.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Subscription()..mergeFromBuffer(data, registry);
  factory Subscription.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Subscription()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Subscription',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: Subscription.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'urlMasked')
    ..aOS(4, _omitFieldNames ? '' : 'format')
    ..a<$fixnum.Int64>(
        5, _omitFieldNames ? '' : 'uploadBytes', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..a<$fixnum.Int64>(
        6, _omitFieldNames ? '' : 'downloadBytes', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..a<$fixnum.Int64>(
        7, _omitFieldNames ? '' : 'totalBytes', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aOM<$1.Timestamp>(8, _omitFieldNames ? '' : 'expire',
        subBuilder: $1.Timestamp.$_createMessage)
    ..aI(9, _omitFieldNames ? '' : 'updateIntervalHours',
        fieldType: $pb.PbFieldType.OU3)
    ..aOS(10, _omitFieldNames ? '' : 'webPage')
    ..aOS(11, _omitFieldNames ? '' : 'support')
    ..aOS(12, _omitFieldNames ? '' : 'announce')
    ..aOM<$1.Timestamp>(13, _omitFieldNames ? '' : 'fetchedAt',
        subBuilder: $1.Timestamp.$_createMessage)
    ..pPM<Node>(14, _omitFieldNames ? '' : 'nodes',
        subBuilder: Node.$_createMessage)
    ..aOM<RoutingProfile>(15, _omitFieldNames ? '' : 'routing',
        subBuilder: RoutingProfile.$_createMessage)
    ..aOS(16, _omitFieldNames ? '' : 'userAgent')
    ..m<$core.String, $core.String>(17, _omitFieldNames ? '' : 'headers',
        entryClassName: 'Subscription.HeadersEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('crocell.v1'))
    ..aE<RoutingMode>(18, _omitFieldNames ? '' : 'routingMode',
        enumValues: RoutingMode.values)
    ..pPM<RouteRule>(19, _omitFieldNames ? '' : 'rules',
        subBuilder: RouteRule.$_createMessage)
    ..aE<RouteAction>(20, _omitFieldNames ? '' : 'finalAction',
        enumValues: RouteAction.values)
    ..aOB(21, _omitFieldNames ? '' : 'rulesEdited')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Subscription clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Subscription copyWith(void Function(Subscription) updates) =>
      super.copyWith((message) => updates(message as Subscription))
          as Subscription;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Subscription() / Subscription.new instead')
  static Subscription create() => Subscription._();
  static $pb.GeneratedMessage $_createMessage() => Subscription._();
  @$core.override
  Subscription createEmptyInstance() => Subscription._();
  @$core.pragma('dart2js:noInline')
  static Subscription getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Subscription>(
          Subscription.$_createMessage);
  static Subscription? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  /// The link itself is a secret: the core keeps it, the client gets a
  /// masked version for display.
  @$pb.TagNumber(3)
  $core.String get urlMasked => $_getSZ(2);
  @$pb.TagNumber(3)
  set urlMasked($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUrlMasked() => $_has(2);
  @$pb.TagNumber(3)
  void clearUrlMasked() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get format => $_getSZ(3);
  @$pb.TagNumber(4)
  set format($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFormat() => $_has(3);
  @$pb.TagNumber(4)
  void clearFormat() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get uploadBytes => $_getI64(4);
  @$pb.TagNumber(5)
  set uploadBytes($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUploadBytes() => $_has(4);
  @$pb.TagNumber(5)
  void clearUploadBytes() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get downloadBytes => $_getI64(5);
  @$pb.TagNumber(6)
  set downloadBytes($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDownloadBytes() => $_has(5);
  @$pb.TagNumber(6)
  void clearDownloadBytes() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get totalBytes => $_getI64(6);
  @$pb.TagNumber(7)
  set totalBytes($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTotalBytes() => $_has(6);
  @$pb.TagNumber(7)
  void clearTotalBytes() => $_clearField(7);

  @$pb.TagNumber(8)
  $1.Timestamp get expire => $_getN(7);
  @$pb.TagNumber(8)
  set expire($1.Timestamp value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasExpire() => $_has(7);
  @$pb.TagNumber(8)
  void clearExpire() => $_clearField(8);
  @$pb.TagNumber(8)
  $1.Timestamp ensureExpire() => $_ensure(7);

  @$pb.TagNumber(9)
  $core.int get updateIntervalHours => $_getIZ(8);
  @$pb.TagNumber(9)
  set updateIntervalHours($core.int value) => $_setUnsignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasUpdateIntervalHours() => $_has(8);
  @$pb.TagNumber(9)
  void clearUpdateIntervalHours() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get webPage => $_getSZ(9);
  @$pb.TagNumber(10)
  set webPage($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasWebPage() => $_has(9);
  @$pb.TagNumber(10)
  void clearWebPage() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get support => $_getSZ(10);
  @$pb.TagNumber(11)
  set support($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasSupport() => $_has(10);
  @$pb.TagNumber(11)
  void clearSupport() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get announce => $_getSZ(11);
  @$pb.TagNumber(12)
  set announce($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasAnnounce() => $_has(11);
  @$pb.TagNumber(12)
  void clearAnnounce() => $_clearField(12);

  @$pb.TagNumber(13)
  $1.Timestamp get fetchedAt => $_getN(12);
  @$pb.TagNumber(13)
  set fetchedAt($1.Timestamp value) => $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasFetchedAt() => $_has(12);
  @$pb.TagNumber(13)
  void clearFetchedAt() => $_clearField(13);
  @$pb.TagNumber(13)
  $1.Timestamp ensureFetchedAt() => $_ensure(12);

  @$pb.TagNumber(14)
  $pb.PbList<Node> get nodes => $_getList(13);

  /// The provider's routing profile, if it sends one. Its rules are the
  /// subscription's until the person writes their own. See rules below.
  @$pb.TagNumber(15)
  RoutingProfile get routing => $_getN(14);
  @$pb.TagNumber(15)
  set routing(RoutingProfile value) => $_setField(15, value);
  @$pb.TagNumber(15)
  $core.bool hasRouting() => $_has(14);
  @$pb.TagNumber(15)
  void clearRouting() => $_clearField(15);
  @$pb.TagNumber(15)
  RoutingProfile ensureRouting() => $_ensure(14);

  /// Sent instead of the default when fetching this one. Empty: the default.
  @$pb.TagNumber(16)
  $core.String get userAgent => $_getSZ(15);
  @$pb.TagNumber(16)
  set userAgent($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasUserAgent() => $_has(15);
  @$pb.TagNumber(16)
  void clearUserAgent() => $_clearField(16);

  /// Request headers added to every fetch of this one, for panels that answer
  /// only their own client.
  @$pb.TagNumber(17)
  $pb.PbMap<$core.String, $core.String> get headers => $_getMap(16);

  @$pb.TagNumber(18)
  RoutingMode get routingMode => $_getN(17);
  @$pb.TagNumber(18)
  set routingMode(RoutingMode value) => $_setField(18, value);
  @$pb.TagNumber(18)
  $core.bool hasRoutingMode() => $_has(17);
  @$pb.TagNumber(18)
  void clearRoutingMode() => $_clearField(18);

  /// The subscription's own rules, in force while connected to it: what the
  /// person wrote (rules_edited), or else the provider's profile, less what
  /// this device cannot carry out.
  @$pb.TagNumber(19)
  $pb.PbList<RouteRule> get rules => $_getList(18);

  /// Everything else. UNSPECIFIED: as the global setting says. Only the
  /// person sets it: a provider's profile never changes where the rest goes.
  @$pb.TagNumber(20)
  RouteAction get finalAction => $_getN(19);
  @$pb.TagNumber(20)
  set finalAction(RouteAction value) => $_setField(20, value);
  @$pb.TagNumber(20)
  $core.bool hasFinalAction() => $_has(19);
  @$pb.TagNumber(20)
  void clearFinalAction() => $_clearField(20);

  @$pb.TagNumber(21)
  $core.bool get rulesEdited => $_getBF(20);
  @$pb.TagNumber(21)
  set rulesEdited($core.bool value) => $_setBool(20, value);
  @$pb.TagNumber(21)
  $core.bool hasRulesEdited() => $_has(20);
  @$pb.TagNumber(21)
  void clearRulesEdited() => $_clearField(21);
}

class Node extends $pb.GeneratedMessage {
  factory Node({
    $core.String? id,
    $core.String? name,
    $core.String? type,
    $core.String? network,
    $core.String? server,
    $core.int? port,
    ProbeResult? lastProbe,
    WhitelistHint? whitelist,
  }) {
    final result = Node._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (type != null) result.type = type;
    if (network != null) result.network = network;
    if (server != null) result.server = server;
    if (port != null) result.port = port;
    if (lastProbe != null) result.lastProbe = lastProbe;
    if (whitelist != null) result.whitelist = whitelist;
    return result;
  }

  Node._();

  factory Node.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Node()..mergeFromBuffer(data, registry);
  factory Node.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Node()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Node',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: Node.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'type')
    ..aOS(4, _omitFieldNames ? '' : 'network')
    ..aOS(5, _omitFieldNames ? '' : 'server')
    ..aI(6, _omitFieldNames ? '' : 'port', fieldType: $pb.PbFieldType.OU3)
    ..aOM<ProbeResult>(7, _omitFieldNames ? '' : 'lastProbe',
        subBuilder: ProbeResult.$_createMessage)
    ..aE<WhitelistHint>(8, _omitFieldNames ? '' : 'whitelist',
        enumValues: WhitelistHint.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Node clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Node copyWith(void Function(Node) updates) =>
      super.copyWith((message) => updates(message as Node)) as Node;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Node() / Node.new instead')
  static Node create() => Node._();
  static $pb.GeneratedMessage $_createMessage() => Node._();
  @$core.override
  Node createEmptyInstance() => Node._();
  @$core.pragma('dart2js:noInline')
  static Node getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Node>(Node.$_createMessage);
  static Node? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get type => $_getSZ(2);
  @$pb.TagNumber(3)
  set type($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasType() => $_has(2);
  @$pb.TagNumber(3)
  void clearType() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get network => $_getSZ(3);
  @$pb.TagNumber(4)
  set network($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasNetwork() => $_has(3);
  @$pb.TagNumber(4)
  void clearNetwork() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get server => $_getSZ(4);
  @$pb.TagNumber(5)
  set server($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasServer() => $_has(4);
  @$pb.TagNumber(5)
  void clearServer() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get port => $_getIZ(5);
  @$pb.TagNumber(6)
  set port($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPort() => $_has(5);
  @$pb.TagNumber(6)
  void clearPort() => $_clearField(6);

  @$pb.TagNumber(7)
  ProbeResult get lastProbe => $_getN(6);
  @$pb.TagNumber(7)
  set lastProbe(ProbeResult value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasLastProbe() => $_has(6);
  @$pb.TagNumber(7)
  void clearLastProbe() => $_clearField(7);
  @$pb.TagNumber(7)
  ProbeResult ensureLastProbe() => $_ensure(6);

  /// How likely the node works on a mobile network in whitelist mode. The
  /// client puts the likeliest first once the live check finds such a network.
  @$pb.TagNumber(8)
  WhitelistHint get whitelist => $_getN(7);
  @$pb.TagNumber(8)
  set whitelist(WhitelistHint value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasWhitelist() => $_has(7);
  @$pb.TagNumber(8)
  void clearWhitelist() => $_clearField(8);
}

class ListSubscriptionsRequest extends $pb.GeneratedMessage {
  factory ListSubscriptionsRequest() => ListSubscriptionsRequest._();

  ListSubscriptionsRequest._();

  factory ListSubscriptionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSubscriptionsRequest()..mergeFromBuffer(data, registry);
  factory ListSubscriptionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSubscriptionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSubscriptionsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: ListSubscriptionsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSubscriptionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSubscriptionsRequest copyWith(
          void Function(ListSubscriptionsRequest) updates) =>
      super.copyWith((message) => updates(message as ListSubscriptionsRequest))
          as ListSubscriptionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSubscriptionsRequest() / ListSubscriptionsRequest.new instead')
  static ListSubscriptionsRequest create() => ListSubscriptionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListSubscriptionsRequest._();
  @$core.override
  ListSubscriptionsRequest createEmptyInstance() =>
      ListSubscriptionsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListSubscriptionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSubscriptionsRequest>(
          ListSubscriptionsRequest.$_createMessage);
  static ListSubscriptionsRequest? _defaultInstance;
}

class ListSubscriptionsResponse extends $pb.GeneratedMessage {
  factory ListSubscriptionsResponse({
    $core.Iterable<Subscription>? subscriptions,
  }) {
    final result = ListSubscriptionsResponse._();
    if (subscriptions != null) result.subscriptions.addAll(subscriptions);
    return result;
  }

  ListSubscriptionsResponse._();

  factory ListSubscriptionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSubscriptionsResponse()..mergeFromBuffer(data, registry);
  factory ListSubscriptionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSubscriptionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSubscriptionsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: ListSubscriptionsResponse.$_createMessage)
    ..pPM<Subscription>(1, _omitFieldNames ? '' : 'subscriptions',
        subBuilder: Subscription.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSubscriptionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSubscriptionsResponse copyWith(
          void Function(ListSubscriptionsResponse) updates) =>
      super.copyWith((message) => updates(message as ListSubscriptionsResponse))
          as ListSubscriptionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSubscriptionsResponse() / ListSubscriptionsResponse.new instead')
  static ListSubscriptionsResponse create() => ListSubscriptionsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListSubscriptionsResponse._();
  @$core.override
  ListSubscriptionsResponse createEmptyInstance() =>
      ListSubscriptionsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListSubscriptionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSubscriptionsResponse>(
          ListSubscriptionsResponse.$_createMessage);
  static ListSubscriptionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Subscription> get subscriptions => $_getList(0);
}

class AddSubscriptionRequest extends $pb.GeneratedMessage {
  factory AddSubscriptionRequest({
    $core.String? url,
  }) {
    final result = AddSubscriptionRequest._();
    if (url != null) result.url = url;
    return result;
  }

  AddSubscriptionRequest._();

  factory AddSubscriptionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddSubscriptionRequest()..mergeFromBuffer(data, registry);
  factory AddSubscriptionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddSubscriptionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddSubscriptionRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: AddSubscriptionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'url')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddSubscriptionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddSubscriptionRequest copyWith(
          void Function(AddSubscriptionRequest) updates) =>
      super.copyWith((message) => updates(message as AddSubscriptionRequest))
          as AddSubscriptionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AddSubscriptionRequest() / AddSubscriptionRequest.new instead')
  static AddSubscriptionRequest create() => AddSubscriptionRequest._();
  static $pb.GeneratedMessage $_createMessage() => AddSubscriptionRequest._();
  @$core.override
  AddSubscriptionRequest createEmptyInstance() => AddSubscriptionRequest._();
  @$core.pragma('dart2js:noInline')
  static AddSubscriptionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddSubscriptionRequest>(
          AddSubscriptionRequest.$_createMessage);
  static AddSubscriptionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get url => $_getSZ(0);
  @$pb.TagNumber(1)
  set url($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearUrl() => $_clearField(1);
}

class RefreshSubscriptionRequest extends $pb.GeneratedMessage {
  factory RefreshSubscriptionRequest({
    $core.String? id,
  }) {
    final result = RefreshSubscriptionRequest._();
    if (id != null) result.id = id;
    return result;
  }

  RefreshSubscriptionRequest._();

  factory RefreshSubscriptionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshSubscriptionRequest()..mergeFromBuffer(data, registry);
  factory RefreshSubscriptionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshSubscriptionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RefreshSubscriptionRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: RefreshSubscriptionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshSubscriptionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshSubscriptionRequest copyWith(
          void Function(RefreshSubscriptionRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RefreshSubscriptionRequest))
          as RefreshSubscriptionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RefreshSubscriptionRequest() / RefreshSubscriptionRequest.new instead')
  static RefreshSubscriptionRequest create() => RefreshSubscriptionRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RefreshSubscriptionRequest._();
  @$core.override
  RefreshSubscriptionRequest createEmptyInstance() =>
      RefreshSubscriptionRequest._();
  @$core.pragma('dart2js:noInline')
  static RefreshSubscriptionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RefreshSubscriptionRequest>(
          RefreshSubscriptionRequest.$_createMessage);
  static RefreshSubscriptionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class UpdateSubscriptionRequest extends $pb.GeneratedMessage {
  factory UpdateSubscriptionRequest({
    $core.String? id,
    $core.String? title,
    $core.String? url,
    $core.String? userAgent,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? headers,
  }) {
    final result = UpdateSubscriptionRequest._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (url != null) result.url = url;
    if (userAgent != null) result.userAgent = userAgent;
    if (headers != null) result.headers.addEntries(headers);
    return result;
  }

  UpdateSubscriptionRequest._();

  factory UpdateSubscriptionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateSubscriptionRequest()..mergeFromBuffer(data, registry);
  factory UpdateSubscriptionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateSubscriptionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateSubscriptionRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: UpdateSubscriptionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'url')
    ..aOS(4, _omitFieldNames ? '' : 'userAgent')
    ..m<$core.String, $core.String>(5, _omitFieldNames ? '' : 'headers',
        entryClassName: 'UpdateSubscriptionRequest.HeadersEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('crocell.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateSubscriptionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateSubscriptionRequest copyWith(
          void Function(UpdateSubscriptionRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateSubscriptionRequest))
          as UpdateSubscriptionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateSubscriptionRequest() / UpdateSubscriptionRequest.new instead')
  static UpdateSubscriptionRequest create() => UpdateSubscriptionRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateSubscriptionRequest._();
  @$core.override
  UpdateSubscriptionRequest createEmptyInstance() =>
      UpdateSubscriptionRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateSubscriptionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateSubscriptionRequest>(
          UpdateSubscriptionRequest.$_createMessage);
  static UpdateSubscriptionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// Empty: the provider's title.
  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  /// Empty keeps the link. The client never has it in full (url_masked),
  /// so a link is only ever replaced whole.
  @$pb.TagNumber(3)
  $core.String get url => $_getSZ(2);
  @$pb.TagNumber(3)
  set url($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearUrl() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get userAgent => $_getSZ(3);
  @$pb.TagNumber(4)
  set userAgent($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUserAgent() => $_has(3);
  @$pb.TagNumber(4)
  void clearUserAgent() => $_clearField(4);

  /// The whole set: what is not here is no longer sent.
  @$pb.TagNumber(5)
  $pb.PbMap<$core.String, $core.String> get headers => $_getMap(4);
}

class SetSubscriptionRoutingRequest extends $pb.GeneratedMessage {
  factory SetSubscriptionRoutingRequest({
    $core.String? id,
    RoutingMode? mode,
    $core.bool? edited,
    $core.Iterable<RouteRule>? rules,
    RouteAction? finalAction,
  }) {
    final result = SetSubscriptionRoutingRequest._();
    if (id != null) result.id = id;
    if (mode != null) result.mode = mode;
    if (edited != null) result.edited = edited;
    if (rules != null) result.rules.addAll(rules);
    if (finalAction != null) result.finalAction = finalAction;
    return result;
  }

  SetSubscriptionRoutingRequest._();

  factory SetSubscriptionRoutingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetSubscriptionRoutingRequest()..mergeFromBuffer(data, registry);
  factory SetSubscriptionRoutingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetSubscriptionRoutingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetSubscriptionRoutingRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: SetSubscriptionRoutingRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aE<RoutingMode>(2, _omitFieldNames ? '' : 'mode',
        enumValues: RoutingMode.values)
    ..aOB(3, _omitFieldNames ? '' : 'edited')
    ..pPM<RouteRule>(4, _omitFieldNames ? '' : 'rules',
        subBuilder: RouteRule.$_createMessage)
    ..aE<RouteAction>(5, _omitFieldNames ? '' : 'finalAction',
        enumValues: RouteAction.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetSubscriptionRoutingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetSubscriptionRoutingRequest copyWith(
          void Function(SetSubscriptionRoutingRequest) updates) =>
      super.copyWith(
              (message) => updates(message as SetSubscriptionRoutingRequest))
          as SetSubscriptionRoutingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetSubscriptionRoutingRequest() / SetSubscriptionRoutingRequest.new instead')
  static SetSubscriptionRoutingRequest create() =>
      SetSubscriptionRoutingRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SetSubscriptionRoutingRequest._();
  @$core.override
  SetSubscriptionRoutingRequest createEmptyInstance() =>
      SetSubscriptionRoutingRequest._();
  @$core.pragma('dart2js:noInline')
  static SetSubscriptionRoutingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetSubscriptionRoutingRequest>(
          SetSubscriptionRoutingRequest.$_createMessage);
  static SetSubscriptionRoutingRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  RoutingMode get mode => $_getN(1);
  @$pb.TagNumber(2)
  set mode(RoutingMode value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasMode() => $_has(1);
  @$pb.TagNumber(2)
  void clearMode() => $_clearField(2);

  /// Set: rules and final_action replace the provider's profile from now on.
  /// Unset: the profile applies again, rules and final_action are ignored.
  @$pb.TagNumber(3)
  $core.bool get edited => $_getBF(2);
  @$pb.TagNumber(3)
  set edited($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEdited() => $_has(2);
  @$pb.TagNumber(3)
  void clearEdited() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<RouteRule> get rules => $_getList(3);

  @$pb.TagNumber(5)
  RouteAction get finalAction => $_getN(4);
  @$pb.TagNumber(5)
  set finalAction(RouteAction value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasFinalAction() => $_has(4);
  @$pb.TagNumber(5)
  void clearFinalAction() => $_clearField(5);
}

class RemoveSubscriptionRequest extends $pb.GeneratedMessage {
  factory RemoveSubscriptionRequest({
    $core.String? id,
  }) {
    final result = RemoveSubscriptionRequest._();
    if (id != null) result.id = id;
    return result;
  }

  RemoveSubscriptionRequest._();

  factory RemoveSubscriptionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveSubscriptionRequest()..mergeFromBuffer(data, registry);
  factory RemoveSubscriptionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveSubscriptionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveSubscriptionRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: RemoveSubscriptionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveSubscriptionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveSubscriptionRequest copyWith(
          void Function(RemoveSubscriptionRequest) updates) =>
      super.copyWith((message) => updates(message as RemoveSubscriptionRequest))
          as RemoveSubscriptionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveSubscriptionRequest() / RemoveSubscriptionRequest.new instead')
  static RemoveSubscriptionRequest create() => RemoveSubscriptionRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RemoveSubscriptionRequest._();
  @$core.override
  RemoveSubscriptionRequest createEmptyInstance() =>
      RemoveSubscriptionRequest._();
  @$core.pragma('dart2js:noInline')
  static RemoveSubscriptionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveSubscriptionRequest>(
          RemoveSubscriptionRequest.$_createMessage);
  static RemoveSubscriptionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class RemoveSubscriptionResponse extends $pb.GeneratedMessage {
  factory RemoveSubscriptionResponse() => RemoveSubscriptionResponse._();

  RemoveSubscriptionResponse._();

  factory RemoveSubscriptionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveSubscriptionResponse()..mergeFromBuffer(data, registry);
  factory RemoveSubscriptionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveSubscriptionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveSubscriptionResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: RemoveSubscriptionResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveSubscriptionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveSubscriptionResponse copyWith(
          void Function(RemoveSubscriptionResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RemoveSubscriptionResponse))
          as RemoveSubscriptionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveSubscriptionResponse() / RemoveSubscriptionResponse.new instead')
  static RemoveSubscriptionResponse create() => RemoveSubscriptionResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RemoveSubscriptionResponse._();
  @$core.override
  RemoveSubscriptionResponse createEmptyInstance() =>
      RemoveSubscriptionResponse._();
  @$core.pragma('dart2js:noInline')
  static RemoveSubscriptionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveSubscriptionResponse>(
          RemoveSubscriptionResponse.$_createMessage);
  static RemoveSubscriptionResponse? _defaultInstance;
}

class RefreshAllSubscriptionsRequest extends $pb.GeneratedMessage {
  factory RefreshAllSubscriptionsRequest() =>
      RefreshAllSubscriptionsRequest._();

  RefreshAllSubscriptionsRequest._();

  factory RefreshAllSubscriptionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshAllSubscriptionsRequest()..mergeFromBuffer(data, registry);
  factory RefreshAllSubscriptionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshAllSubscriptionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RefreshAllSubscriptionsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: RefreshAllSubscriptionsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshAllSubscriptionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshAllSubscriptionsRequest copyWith(
          void Function(RefreshAllSubscriptionsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RefreshAllSubscriptionsRequest))
          as RefreshAllSubscriptionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RefreshAllSubscriptionsRequest() / RefreshAllSubscriptionsRequest.new instead')
  static RefreshAllSubscriptionsRequest create() =>
      RefreshAllSubscriptionsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RefreshAllSubscriptionsRequest._();
  @$core.override
  RefreshAllSubscriptionsRequest createEmptyInstance() =>
      RefreshAllSubscriptionsRequest._();
  @$core.pragma('dart2js:noInline')
  static RefreshAllSubscriptionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RefreshAllSubscriptionsRequest>(
          RefreshAllSubscriptionsRequest.$_createMessage);
  static RefreshAllSubscriptionsRequest? _defaultInstance;
}

class RefreshAllSubscriptionsResponse extends $pb.GeneratedMessage {
  factory RefreshAllSubscriptionsResponse({
    $core.int? refreshed,
    $core.Iterable<RefreshFailure>? failed,
  }) {
    final result = RefreshAllSubscriptionsResponse._();
    if (refreshed != null) result.refreshed = refreshed;
    if (failed != null) result.failed.addAll(failed);
    return result;
  }

  RefreshAllSubscriptionsResponse._();

  factory RefreshAllSubscriptionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshAllSubscriptionsResponse()..mergeFromBuffer(data, registry);
  factory RefreshAllSubscriptionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshAllSubscriptionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RefreshAllSubscriptionsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: RefreshAllSubscriptionsResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'refreshed', fieldType: $pb.PbFieldType.OU3)
    ..pPM<RefreshFailure>(2, _omitFieldNames ? '' : 'failed',
        subBuilder: RefreshFailure.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshAllSubscriptionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshAllSubscriptionsResponse copyWith(
          void Function(RefreshAllSubscriptionsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RefreshAllSubscriptionsResponse))
          as RefreshAllSubscriptionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RefreshAllSubscriptionsResponse() / RefreshAllSubscriptionsResponse.new instead')
  static RefreshAllSubscriptionsResponse create() =>
      RefreshAllSubscriptionsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RefreshAllSubscriptionsResponse._();
  @$core.override
  RefreshAllSubscriptionsResponse createEmptyInstance() =>
      RefreshAllSubscriptionsResponse._();
  @$core.pragma('dart2js:noInline')
  static RefreshAllSubscriptionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RefreshAllSubscriptionsResponse>(
          RefreshAllSubscriptionsResponse.$_createMessage);
  static RefreshAllSubscriptionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get refreshed => $_getIZ(0);
  @$pb.TagNumber(1)
  set refreshed($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRefreshed() => $_has(0);
  @$pb.TagNumber(1)
  void clearRefreshed() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<RefreshFailure> get failed => $_getList(1);
}

class RefreshFailure extends $pb.GeneratedMessage {
  factory RefreshFailure({
    $core.String? subscriptionId,
    $core.String? title,
    $core.String? error,
  }) {
    final result = RefreshFailure._();
    if (subscriptionId != null) result.subscriptionId = subscriptionId;
    if (title != null) result.title = title;
    if (error != null) result.error = error;
    return result;
  }

  RefreshFailure._();

  factory RefreshFailure.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshFailure()..mergeFromBuffer(data, registry);
  factory RefreshFailure.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshFailure()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RefreshFailure',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: RefreshFailure.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'subscriptionId')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshFailure clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshFailure copyWith(void Function(RefreshFailure) updates) =>
      super.copyWith((message) => updates(message as RefreshFailure))
          as RefreshFailure;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RefreshFailure() / RefreshFailure.new instead')
  static RefreshFailure create() => RefreshFailure._();
  static $pb.GeneratedMessage $_createMessage() => RefreshFailure._();
  @$core.override
  RefreshFailure createEmptyInstance() => RefreshFailure._();
  @$core.pragma('dart2js:noInline')
  static RefreshFailure getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RefreshFailure>(
          RefreshFailure.$_createMessage);
  static RefreshFailure? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get subscriptionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set subscriptionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSubscriptionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSubscriptionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class ProbeNodesRequest extends $pb.GeneratedMessage {
  factory ProbeNodesRequest({
    $core.String? subscriptionId,
    $core.Iterable<$core.String>? nodeIds,
  }) {
    final result = ProbeNodesRequest._();
    if (subscriptionId != null) result.subscriptionId = subscriptionId;
    if (nodeIds != null) result.nodeIds.addAll(nodeIds);
    return result;
  }

  ProbeNodesRequest._();

  factory ProbeNodesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProbeNodesRequest()..mergeFromBuffer(data, registry);
  factory ProbeNodesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProbeNodesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProbeNodesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: ProbeNodesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'subscriptionId')
    ..pPS(2, _omitFieldNames ? '' : 'nodeIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProbeNodesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProbeNodesRequest copyWith(void Function(ProbeNodesRequest) updates) =>
      super.copyWith((message) => updates(message as ProbeNodesRequest))
          as ProbeNodesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ProbeNodesRequest() / ProbeNodesRequest.new instead')
  static ProbeNodesRequest create() => ProbeNodesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ProbeNodesRequest._();
  @$core.override
  ProbeNodesRequest createEmptyInstance() => ProbeNodesRequest._();
  @$core.pragma('dart2js:noInline')
  static ProbeNodesRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ProbeNodesRequest>(
          ProbeNodesRequest.$_createMessage);
  static ProbeNodesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get subscriptionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set subscriptionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSubscriptionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSubscriptionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get nodeIds => $_getList(1);
}

class ProbeResult extends $pb.GeneratedMessage {
  factory ProbeResult({
    $core.String? nodeId,
    $core.Iterable<$core.String>? entryIps,
    $core.String? entryCountry,
    $core.String? exitIp,
    $core.String? exitCountry,
    $core.String? exitColo,
    $core.int? latencyMs,
    $core.String? error,
    $1.Timestamp? probedAt,
    $core.bool? cut,
    Verdict? verdict,
    $core.Iterable<$core.String>? otherTools,
  }) {
    final result = ProbeResult._();
    if (nodeId != null) result.nodeId = nodeId;
    if (entryIps != null) result.entryIps.addAll(entryIps);
    if (entryCountry != null) result.entryCountry = entryCountry;
    if (exitIp != null) result.exitIp = exitIp;
    if (exitCountry != null) result.exitCountry = exitCountry;
    if (exitColo != null) result.exitColo = exitColo;
    if (latencyMs != null) result.latencyMs = latencyMs;
    if (error != null) result.error = error;
    if (probedAt != null) result.probedAt = probedAt;
    if (cut != null) result.cut = cut;
    if (verdict != null) result.verdict = verdict;
    if (otherTools != null) result.otherTools.addAll(otherTools);
    return result;
  }

  ProbeResult._();

  factory ProbeResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProbeResult()..mergeFromBuffer(data, registry);
  factory ProbeResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProbeResult()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProbeResult',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: ProbeResult.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'nodeId')
    ..pPS(2, _omitFieldNames ? '' : 'entryIps')
    ..aOS(3, _omitFieldNames ? '' : 'entryCountry')
    ..aOS(4, _omitFieldNames ? '' : 'exitIp')
    ..aOS(5, _omitFieldNames ? '' : 'exitCountry')
    ..aOS(6, _omitFieldNames ? '' : 'exitColo')
    ..aI(7, _omitFieldNames ? '' : 'latencyMs', fieldType: $pb.PbFieldType.OU3)
    ..aOS(8, _omitFieldNames ? '' : 'error')
    ..aOM<$1.Timestamp>(9, _omitFieldNames ? '' : 'probedAt',
        subBuilder: $1.Timestamp.$_createMessage)
    ..aOB(10, _omitFieldNames ? '' : 'cut')
    ..aE<Verdict>(11, _omitFieldNames ? '' : 'verdict',
        enumValues: Verdict.values)
    ..pPS(12, _omitFieldNames ? '' : 'otherTools')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProbeResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProbeResult copyWith(void Function(ProbeResult) updates) =>
      super.copyWith((message) => updates(message as ProbeResult))
          as ProbeResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ProbeResult() / ProbeResult.new instead')
  static ProbeResult create() => ProbeResult._();
  static $pb.GeneratedMessage $_createMessage() => ProbeResult._();
  @$core.override
  ProbeResult createEmptyInstance() => ProbeResult._();
  @$core.pragma('dart2js:noInline')
  static ProbeResult getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ProbeResult>(
          ProbeResult.$_createMessage);
  static ProbeResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get nodeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set nodeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNodeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNodeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get entryIps => $_getList(1);

  @$pb.TagNumber(3)
  $core.String get entryCountry => $_getSZ(2);
  @$pb.TagNumber(3)
  set entryCountry($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEntryCountry() => $_has(2);
  @$pb.TagNumber(3)
  void clearEntryCountry() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get exitIp => $_getSZ(3);
  @$pb.TagNumber(4)
  set exitIp($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasExitIp() => $_has(3);
  @$pb.TagNumber(4)
  void clearExitIp() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get exitCountry => $_getSZ(4);
  @$pb.TagNumber(5)
  set exitCountry($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasExitCountry() => $_has(4);
  @$pb.TagNumber(5)
  void clearExitCountry() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get exitColo => $_getSZ(5);
  @$pb.TagNumber(6)
  set exitColo($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasExitColo() => $_has(5);
  @$pb.TagNumber(6)
  void clearExitColo() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get latencyMs => $_getIZ(6);
  @$pb.TagNumber(7)
  set latencyMs($core.int value) => $_setUnsignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasLatencyMs() => $_has(6);
  @$pb.TagNumber(7)
  void clearLatencyMs() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get error => $_getSZ(7);
  @$pb.TagNumber(8)
  set error($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasError() => $_has(7);
  @$pb.TagNumber(8)
  void clearError() => $_clearField(8);

  @$pb.TagNumber(9)
  $1.Timestamp get probedAt => $_getN(8);
  @$pb.TagNumber(9)
  set probedAt($1.Timestamp value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasProbedAt() => $_has(8);
  @$pb.TagNumber(9)
  void clearProbedAt() => $_clearField(9);
  @$pb.TagNumber(9)
  $1.Timestamp ensureProbedAt() => $_ensure(8);

  /// With error set: the node answers, but the provider breaks off anything
  /// bigger than a few kilobytes on the way to it.
  @$pb.TagNumber(10)
  $core.bool get cut => $_getBF(9);
  @$pb.TagNumber(10)
  set cut($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasCut() => $_has(9);
  @$pb.TagNumber(10)
  void clearCut() => $_clearField(10);

  /// Why, in one word, for the live check. Set after it failed twice in a
  /// row, when the core looked past the tunnel. The client only translates it.
  @$pb.TagNumber(11)
  Verdict get verdict => $_getN(10);
  @$pb.TagNumber(11)
  set verdict(Verdict value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasVerdict() => $_has(10);
  @$pb.TagNumber(11)
  void clearVerdict() => $_clearField(11);

  /// VPNs and DPI bypassers running alongside, by process name. Only after a
  /// failure, only on desktop.
  @$pb.TagNumber(12)
  $pb.PbList<$core.String> get otherTools => $_getList(11);
}

class RouteRule extends $pb.GeneratedMessage {
  factory RouteRule({
    RuleKind? kind,
    $core.String? value,
    RouteAction? action,
    $core.String? group,
  }) {
    final result = RouteRule._();
    if (kind != null) result.kind = kind;
    if (value != null) result.value = value;
    if (action != null) result.action = action;
    if (group != null) result.group = group;
    return result;
  }

  RouteRule._();

  factory RouteRule.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RouteRule()..mergeFromBuffer(data, registry);
  factory RouteRule.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RouteRule()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RouteRule',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: RouteRule.$_createMessage)
    ..aE<RuleKind>(1, _omitFieldNames ? '' : 'kind',
        enumValues: RuleKind.values)
    ..aOS(2, _omitFieldNames ? '' : 'value')
    ..aE<RouteAction>(3, _omitFieldNames ? '' : 'action',
        enumValues: RouteAction.values)
    ..aOS(4, _omitFieldNames ? '' : 'group')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RouteRule clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RouteRule copyWith(void Function(RouteRule) updates) =>
      super.copyWith((message) => updates(message as RouteRule)) as RouteRule;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RouteRule() / RouteRule.new instead')
  static RouteRule create() => RouteRule._();
  static $pb.GeneratedMessage $_createMessage() => RouteRule._();
  @$core.override
  RouteRule createEmptyInstance() => RouteRule._();
  @$core.pragma('dart2js:noInline')
  static RouteRule getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RouteRule>(RouteRule.$_createMessage);
  static RouteRule? _defaultInstance;

  @$pb.TagNumber(1)
  RuleKind get kind => $_getN(0);
  @$pb.TagNumber(1)
  set kind(RuleKind value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get value => $_getSZ(1);
  @$pb.TagNumber(2)
  set value($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasValue() => $_has(1);
  @$pb.TagNumber(2)
  void clearValue() => $_clearField(2);

  @$pb.TagNumber(3)
  RouteAction get action => $_getN(2);
  @$pb.TagNumber(3)
  set action(RouteAction value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasAction() => $_has(2);
  @$pb.TagNumber(3)
  void clearAction() => $_clearField(3);

  /// The routing profile the rule came with, so the whole profile can be
  /// removed at once. Empty for rules added by hand.
  @$pb.TagNumber(4)
  $core.String get group => $_getSZ(3);
  @$pb.TagNumber(4)
  set group($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasGroup() => $_has(3);
  @$pb.TagNumber(4)
  void clearGroup() => $_clearField(4);
}

/// A routing profile from a link or a subscription, not applied yet.
class RoutingProfile extends $pb.GeneratedMessage {
  factory RoutingProfile({
    $core.String? name,
    $core.String? updated,
    $core.Iterable<RouteRule>? rules,
    RouteAction? finalAction,
    DnsSettings? dns,
    GeoSettings? geo,
    $core.Iterable<$core.String>? unsupported,
  }) {
    final result = RoutingProfile._();
    if (name != null) result.name = name;
    if (updated != null) result.updated = updated;
    if (rules != null) result.rules.addAll(rules);
    if (finalAction != null) result.finalAction = finalAction;
    if (dns != null) result.dns = dns;
    if (geo != null) result.geo = geo;
    if (unsupported != null) result.unsupported.addAll(unsupported);
    return result;
  }

  RoutingProfile._();

  factory RoutingProfile.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RoutingProfile()..mergeFromBuffer(data, registry);
  factory RoutingProfile.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RoutingProfile()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RoutingProfile',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: RoutingProfile.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'updated')
    ..pPM<RouteRule>(3, _omitFieldNames ? '' : 'rules',
        subBuilder: RouteRule.$_createMessage)
    ..aE<RouteAction>(4, _omitFieldNames ? '' : 'finalAction',
        enumValues: RouteAction.values)
    ..aOM<DnsSettings>(5, _omitFieldNames ? '' : 'dns',
        subBuilder: DnsSettings.$_createMessage)
    ..aOM<GeoSettings>(6, _omitFieldNames ? '' : 'geo',
        subBuilder: GeoSettings.$_createMessage)
    ..pPS(7, _omitFieldNames ? '' : 'unsupported')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RoutingProfile clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RoutingProfile copyWith(void Function(RoutingProfile) updates) =>
      super.copyWith((message) => updates(message as RoutingProfile))
          as RoutingProfile;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RoutingProfile() / RoutingProfile.new instead')
  static RoutingProfile create() => RoutingProfile._();
  static $pb.GeneratedMessage $_createMessage() => RoutingProfile._();
  @$core.override
  RoutingProfile createEmptyInstance() => RoutingProfile._();
  @$core.pragma('dart2js:noInline')
  static RoutingProfile getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RoutingProfile>(
          RoutingProfile.$_createMessage);
  static RoutingProfile? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get updated => $_getSZ(1);
  @$pb.TagNumber(2)
  set updated($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUpdated() => $_has(1);
  @$pb.TagNumber(2)
  void clearUpdated() => $_clearField(2);

  /// group is set to name. PROCESS_NAME rules are Android packages.
  @$pb.TagNumber(3)
  $pb.PbList<RouteRule> get rules => $_getList(2);

  /// Everything else: PROXY, DIRECT, or UNSPECIFIED when the profile says
  /// nothing.
  @$pb.TagNumber(4)
  RouteAction get finalAction => $_getN(3);
  @$pb.TagNumber(4)
  set finalAction(RouteAction value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasFinalAction() => $_has(3);
  @$pb.TagNumber(4)
  void clearFinalAction() => $_clearField(4);

  @$pb.TagNumber(5)
  DnsSettings get dns => $_getN(4);
  @$pb.TagNumber(5)
  set dns(DnsSettings value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasDns() => $_has(4);
  @$pb.TagNumber(5)
  void clearDns() => $_clearField(5);
  @$pb.TagNumber(5)
  DnsSettings ensureDns() => $_ensure(4);

  @$pb.TagNumber(6)
  GeoSettings get geo => $_getN(5);
  @$pb.TagNumber(6)
  set geo(GeoSettings value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasGeo() => $_has(5);
  @$pb.TagNumber(6)
  void clearGeo() => $_clearField(6);
  @$pb.TagNumber(6)
  GeoSettings ensureGeo() => $_ensure(5);

  /// What it asks for that Crocell can't do, as written in the profile.
  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get unsupported => $_getList(6);
}

class ReadRoutingRequest extends $pb.GeneratedMessage {
  factory ReadRoutingRequest({
    $core.String? text,
  }) {
    final result = ReadRoutingRequest._();
    if (text != null) result.text = text;
    return result;
  }

  ReadRoutingRequest._();

  factory ReadRoutingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReadRoutingRequest()..mergeFromBuffer(data, registry);
  factory ReadRoutingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReadRoutingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReadRoutingRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: ReadRoutingRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReadRoutingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReadRoutingRequest copyWith(void Function(ReadRoutingRequest) updates) =>
      super.copyWith((message) => updates(message as ReadRoutingRequest))
          as ReadRoutingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReadRoutingRequest() / ReadRoutingRequest.new instead')
  static ReadRoutingRequest create() => ReadRoutingRequest._();
  static $pb.GeneratedMessage $_createMessage() => ReadRoutingRequest._();
  @$core.override
  ReadRoutingRequest createEmptyInstance() => ReadRoutingRequest._();
  @$core.pragma('dart2js:noInline')
  static ReadRoutingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReadRoutingRequest>(
          ReadRoutingRequest.$_createMessage);
  static ReadRoutingRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get text => $_getSZ(0);
  @$pb.TagNumber(1)
  set text($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasText() => $_has(0);
  @$pb.TagNumber(1)
  void clearText() => $_clearField(1);
}

class DnsSettings extends $pb.GeneratedMessage {
  factory DnsSettings({
    $core.Iterable<$core.String>? servers,
    $core.Iterable<$core.String>? directServers,
    $core.bool? realIp,
  }) {
    final result = DnsSettings._();
    if (servers != null) result.servers.addAll(servers);
    if (directServers != null) result.directServers.addAll(directServers);
    if (realIp != null) result.realIp = realIp;
    return result;
  }

  DnsSettings._();

  factory DnsSettings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DnsSettings()..mergeFromBuffer(data, registry);
  factory DnsSettings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DnsSettings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DnsSettings',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: DnsSettings.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'servers')
    ..pPS(2, _omitFieldNames ? '' : 'directServers')
    ..aOB(3, _omitFieldNames ? '' : 'realIp')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DnsSettings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DnsSettings copyWith(void Function(DnsSettings) updates) =>
      super.copyWith((message) => updates(message as DnsSettings))
          as DnsSettings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DnsSettings() / DnsSettings.new instead')
  static DnsSettings create() => DnsSettings._();
  static $pb.GeneratedMessage $_createMessage() => DnsSettings._();
  @$core.override
  DnsSettings createEmptyInstance() => DnsSettings._();
  @$core.pragma('dart2js:noInline')
  static DnsSettings getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DnsSettings>(
          DnsSettings.$_createMessage);
  static DnsSettings? _defaultInstance;

  /// Resolvers for everything, queried through the VPN. Empty: defaults
  /// (Cloudflare and Google DoH). https://…, tls://…, plain IPs.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get servers => $_getList(0);

  /// For direct traffic and node addresses. Empty: the system resolver.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get directServers => $_getList(1);

  /// Real addresses instead of fake-ip. Some games and P2P need it.
  @$pb.TagNumber(3)
  $core.bool get realIp => $_getBF(2);
  @$pb.TagNumber(3)
  set realIp($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRealIp() => $_has(2);
  @$pb.TagNumber(3)
  void clearRealIp() => $_clearField(3);
}

class GeoSettings extends $pb.GeneratedMessage {
  factory GeoSettings({
    $core.String? geoipSource,
    $core.String? geositeSource,
    $core.int? updateHours,
  }) {
    final result = GeoSettings._();
    if (geoipSource != null) result.geoipSource = geoipSource;
    if (geositeSource != null) result.geositeSource = geositeSource;
    if (updateHours != null) result.updateHours = updateHours;
    return result;
  }

  GeoSettings._();

  factory GeoSettings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GeoSettings()..mergeFromBuffer(data, registry);
  factory GeoSettings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GeoSettings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GeoSettings',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: GeoSettings.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'geoipSource')
    ..aOS(2, _omitFieldNames ? '' : 'geositeSource')
    ..aI(3, _omitFieldNames ? '' : 'updateHours',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GeoSettings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GeoSettings copyWith(void Function(GeoSettings) updates) =>
      super.copyWith((message) => updates(message as GeoSettings))
          as GeoSettings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GeoSettings() / GeoSettings.new instead')
  static GeoSettings create() => GeoSettings._();
  static $pb.GeneratedMessage $_createMessage() => GeoSettings._();
  @$core.override
  GeoSettings createEmptyInstance() => GeoSettings._();
  @$core.pragma('dart2js:noInline')
  static GeoSettings getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GeoSettings>(
          GeoSettings.$_createMessage);
  static GeoSettings? _defaultInstance;

  /// An https:// URL or a local file path. Empty: runetfreedom.
  @$pb.TagNumber(1)
  $core.String get geoipSource => $_getSZ(0);
  @$pb.TagNumber(1)
  set geoipSource($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasGeoipSource() => $_has(0);
  @$pb.TagNumber(1)
  void clearGeoipSource() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get geositeSource => $_getSZ(1);
  @$pb.TagNumber(2)
  set geositeSource($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasGeositeSource() => $_has(1);
  @$pb.TagNumber(2)
  void clearGeositeSource() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get updateHours => $_getIZ(2);
  @$pb.TagNumber(3)
  set updateHours($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUpdateHours() => $_has(2);
  @$pb.TagNumber(3)
  void clearUpdateHours() => $_clearField(3);
}

class Settings extends $pb.GeneratedMessage {
  factory Settings({
    TunnelMode? tunnelMode,
    $core.int? mixedPort,
    $core.String? tunStack,
    $core.Iterable<RouteRule>? rules,
    RouteAction? finalAction,
    DnsSettings? dns,
    GeoSettings? geo,
    $core.bool? disableIpv6,
    $core.bool? allowLan,
    $core.bool? connectOnStart,
    $core.bool? autoNode,
    $core.bool? killSwitch,
  }) {
    final result = Settings._();
    if (tunnelMode != null) result.tunnelMode = tunnelMode;
    if (mixedPort != null) result.mixedPort = mixedPort;
    if (tunStack != null) result.tunStack = tunStack;
    if (rules != null) result.rules.addAll(rules);
    if (finalAction != null) result.finalAction = finalAction;
    if (dns != null) result.dns = dns;
    if (geo != null) result.geo = geo;
    if (disableIpv6 != null) result.disableIpv6 = disableIpv6;
    if (allowLan != null) result.allowLan = allowLan;
    if (connectOnStart != null) result.connectOnStart = connectOnStart;
    if (autoNode != null) result.autoNode = autoNode;
    if (killSwitch != null) result.killSwitch = killSwitch;
    return result;
  }

  Settings._();

  factory Settings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Settings()..mergeFromBuffer(data, registry);
  factory Settings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Settings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Settings',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: Settings.$_createMessage)
    ..aE<TunnelMode>(1, _omitFieldNames ? '' : 'tunnelMode',
        enumValues: TunnelMode.values)
    ..aI(3, _omitFieldNames ? '' : 'mixedPort', fieldType: $pb.PbFieldType.OU3)
    ..aOS(4, _omitFieldNames ? '' : 'tunStack')
    ..pPM<RouteRule>(5, _omitFieldNames ? '' : 'rules',
        subBuilder: RouteRule.$_createMessage)
    ..aE<RouteAction>(6, _omitFieldNames ? '' : 'finalAction',
        enumValues: RouteAction.values)
    ..aOM<DnsSettings>(7, _omitFieldNames ? '' : 'dns',
        subBuilder: DnsSettings.$_createMessage)
    ..aOM<GeoSettings>(8, _omitFieldNames ? '' : 'geo',
        subBuilder: GeoSettings.$_createMessage)
    ..aOB(9, _omitFieldNames ? '' : 'disableIpv6')
    ..aOB(10, _omitFieldNames ? '' : 'allowLan')
    ..aOB(11, _omitFieldNames ? '' : 'connectOnStart')
    ..aOB(12, _omitFieldNames ? '' : 'autoNode')
    ..aOB(13, _omitFieldNames ? '' : 'killSwitch')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Settings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Settings copyWith(void Function(Settings) updates) =>
      super.copyWith((message) => updates(message as Settings)) as Settings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Settings() / Settings.new instead')
  static Settings create() => Settings._();
  static $pb.GeneratedMessage $_createMessage() => Settings._();
  @$core.override
  Settings createEmptyInstance() => Settings._();
  @$core.pragma('dart2js:noInline')
  static Settings getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Settings>(Settings.$_createMessage);
  static Settings? _defaultInstance;

  @$pb.TagNumber(1)
  TunnelMode get tunnelMode => $_getN(0);
  @$pb.TagNumber(1)
  set tunnelMode(TunnelMode value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasTunnelMode() => $_has(0);
  @$pb.TagNumber(1)
  void clearTunnelMode() => $_clearField(1);

  @$pb.TagNumber(3)
  $core.int get mixedPort => $_getIZ(1);
  @$pb.TagNumber(3)
  set mixedPort($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(3)
  $core.bool hasMixedPort() => $_has(1);
  @$pb.TagNumber(3)
  void clearMixedPort() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get tunStack => $_getSZ(2);
  @$pb.TagNumber(4)
  set tunStack($core.String value) => $_setString(2, value);
  @$pb.TagNumber(4)
  $core.bool hasTunStack() => $_has(2);
  @$pb.TagNumber(4)
  void clearTunStack() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<RouteRule> get rules => $_getList(3);

  @$pb.TagNumber(6)
  RouteAction get finalAction => $_getN(4);
  @$pb.TagNumber(6)
  set finalAction(RouteAction value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasFinalAction() => $_has(4);
  @$pb.TagNumber(6)
  void clearFinalAction() => $_clearField(6);

  @$pb.TagNumber(7)
  DnsSettings get dns => $_getN(5);
  @$pb.TagNumber(7)
  set dns(DnsSettings value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasDns() => $_has(5);
  @$pb.TagNumber(7)
  void clearDns() => $_clearField(7);
  @$pb.TagNumber(7)
  DnsSettings ensureDns() => $_ensure(5);

  @$pb.TagNumber(8)
  GeoSettings get geo => $_getN(6);
  @$pb.TagNumber(8)
  set geo(GeoSettings value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasGeo() => $_has(6);
  @$pb.TagNumber(8)
  void clearGeo() => $_clearField(8);
  @$pb.TagNumber(8)
  GeoSettings ensureGeo() => $_ensure(6);

  @$pb.TagNumber(9)
  $core.bool get disableIpv6 => $_getBF(7);
  @$pb.TagNumber(9)
  set disableIpv6($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(9)
  $core.bool hasDisableIpv6() => $_has(7);
  @$pb.TagNumber(9)
  void clearDisableIpv6() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get allowLan => $_getBF(8);
  @$pb.TagNumber(10)
  set allowLan($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(10)
  $core.bool hasAllowLan() => $_has(8);
  @$pb.TagNumber(10)
  void clearAllowLan() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get connectOnStart => $_getBF(9);
  @$pb.TagNumber(11)
  set connectOnStart($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(11)
  $core.bool hasConnectOnStart() => $_has(9);
  @$pb.TagNumber(11)
  void clearConnectOnStart() => $_clearField(11);

  /// Move to another node of the subscription by itself when this one stops
  /// working. A node picked by hand stays while it works.
  @$pb.TagNumber(12)
  $core.bool get autoNode => $_getBF(10);
  @$pb.TagNumber(12)
  set autoNode($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(12)
  $core.bool hasAutoNode() => $_has(10);
  @$pb.TagNumber(12)
  void clearAutoNode() => $_clearField(12);

  /// In tunnel mode: firewall rules stop traffic from leaving past the tunnel,
  /// whatever happens to the tunnel or the service, until Disconnect. Android
  /// has its own system setting for this and ignores the field.
  @$pb.TagNumber(13)
  $core.bool get killSwitch => $_getBF(11);
  @$pb.TagNumber(13)
  set killSwitch($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(13)
  $core.bool hasKillSwitch() => $_has(11);
  @$pb.TagNumber(13)
  void clearKillSwitch() => $_clearField(13);
}

class GetSettingsRequest extends $pb.GeneratedMessage {
  factory GetSettingsRequest() => GetSettingsRequest._();

  GetSettingsRequest._();

  factory GetSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSettingsRequest()..mergeFromBuffer(data, registry);
  factory GetSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: GetSettingsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSettingsRequest copyWith(void Function(GetSettingsRequest) updates) =>
      super.copyWith((message) => updates(message as GetSettingsRequest))
          as GetSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetSettingsRequest() / GetSettingsRequest.new instead')
  static GetSettingsRequest create() => GetSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetSettingsRequest._();
  @$core.override
  GetSettingsRequest createEmptyInstance() => GetSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSettingsRequest>(
          GetSettingsRequest.$_createMessage);
  static GetSettingsRequest? _defaultInstance;
}

class ListProcessesRequest extends $pb.GeneratedMessage {
  factory ListProcessesRequest() => ListProcessesRequest._();

  ListProcessesRequest._();

  factory ListProcessesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListProcessesRequest()..mergeFromBuffer(data, registry);
  factory ListProcessesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListProcessesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListProcessesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: ListProcessesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListProcessesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListProcessesRequest copyWith(void Function(ListProcessesRequest) updates) =>
      super.copyWith((message) => updates(message as ListProcessesRequest))
          as ListProcessesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListProcessesRequest() / ListProcessesRequest.new instead')
  static ListProcessesRequest create() => ListProcessesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListProcessesRequest._();
  @$core.override
  ListProcessesRequest createEmptyInstance() => ListProcessesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListProcessesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListProcessesRequest>(
          ListProcessesRequest.$_createMessage);
  static ListProcessesRequest? _defaultInstance;
}

class Process extends $pb.GeneratedMessage {
  factory Process({
    $core.String? name,
    $core.String? path,
    $core.String? label,
  }) {
    final result = Process._();
    if (name != null) result.name = name;
    if (path != null) result.path = path;
    if (label != null) result.label = label;
    return result;
  }

  Process._();

  factory Process.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Process()..mergeFromBuffer(data, registry);
  factory Process.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Process()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Process',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: Process.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'label')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Process clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Process copyWith(void Function(Process) updates) =>
      super.copyWith((message) => updates(message as Process)) as Process;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Process() / Process.new instead')
  static Process create() => Process._();
  static $pb.GeneratedMessage $_createMessage() => Process._();
  @$core.override
  Process createEmptyInstance() => Process._();
  @$core.pragma('dart2js:noInline')
  static Process getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Process>(Process.$_createMessage);
  static Process? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get label => $_getSZ(2);
  @$pb.TagNumber(3)
  set label($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLabel() => $_has(2);
  @$pb.TagNumber(3)
  void clearLabel() => $_clearField(3);
}

class ListProcessesResponse extends $pb.GeneratedMessage {
  factory ListProcessesResponse({
    $core.Iterable<Process>? processes,
  }) {
    final result = ListProcessesResponse._();
    if (processes != null) result.processes.addAll(processes);
    return result;
  }

  ListProcessesResponse._();

  factory ListProcessesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListProcessesResponse()..mergeFromBuffer(data, registry);
  factory ListProcessesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListProcessesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListProcessesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: ListProcessesResponse.$_createMessage)
    ..pPM<Process>(1, _omitFieldNames ? '' : 'processes',
        subBuilder: Process.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListProcessesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListProcessesResponse copyWith(
          void Function(ListProcessesResponse) updates) =>
      super.copyWith((message) => updates(message as ListProcessesResponse))
          as ListProcessesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListProcessesResponse() / ListProcessesResponse.new instead')
  static ListProcessesResponse create() => ListProcessesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListProcessesResponse._();
  @$core.override
  ListProcessesResponse createEmptyInstance() => ListProcessesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListProcessesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListProcessesResponse>(
          ListProcessesResponse.$_createMessage);
  static ListProcessesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Process> get processes => $_getList(0);
}

class GetLogsRequest extends $pb.GeneratedMessage {
  factory GetLogsRequest() => GetLogsRequest._();

  GetLogsRequest._();

  factory GetLogsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetLogsRequest()..mergeFromBuffer(data, registry);
  factory GetLogsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetLogsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetLogsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: GetLogsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetLogsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetLogsRequest copyWith(void Function(GetLogsRequest) updates) =>
      super.copyWith((message) => updates(message as GetLogsRequest))
          as GetLogsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetLogsRequest() / GetLogsRequest.new instead')
  static GetLogsRequest create() => GetLogsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetLogsRequest._();
  @$core.override
  GetLogsRequest createEmptyInstance() => GetLogsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetLogsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetLogsRequest>(
          GetLogsRequest.$_createMessage);
  static GetLogsRequest? _defaultInstance;
}

class Logs extends $pb.GeneratedMessage {
  factory Logs({
    $core.String? text,
  }) {
    final result = Logs._();
    if (text != null) result.text = text;
    return result;
  }

  Logs._();

  factory Logs.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Logs()..mergeFromBuffer(data, registry);
  factory Logs.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Logs()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Logs',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: Logs.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Logs clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Logs copyWith(void Function(Logs) updates) =>
      super.copyWith((message) => updates(message as Logs)) as Logs;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Logs() / Logs.new instead')
  static Logs create() => Logs._();
  static $pb.GeneratedMessage $_createMessage() => Logs._();
  @$core.override
  Logs createEmptyInstance() => Logs._();
  @$core.pragma('dart2js:noInline')
  static Logs getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Logs>(Logs.$_createMessage);
  static Logs? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get text => $_getSZ(0);
  @$pb.TagNumber(1)
  set text($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasText() => $_has(0);
  @$pb.TagNumber(1)
  void clearText() => $_clearField(1);
}

class ShutdownRequest extends $pb.GeneratedMessage {
  factory ShutdownRequest() => ShutdownRequest._();

  ShutdownRequest._();

  factory ShutdownRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShutdownRequest()..mergeFromBuffer(data, registry);
  factory ShutdownRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShutdownRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShutdownRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: ShutdownRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShutdownRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShutdownRequest copyWith(void Function(ShutdownRequest) updates) =>
      super.copyWith((message) => updates(message as ShutdownRequest))
          as ShutdownRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ShutdownRequest() / ShutdownRequest.new instead')
  static ShutdownRequest create() => ShutdownRequest._();
  static $pb.GeneratedMessage $_createMessage() => ShutdownRequest._();
  @$core.override
  ShutdownRequest createEmptyInstance() => ShutdownRequest._();
  @$core.pragma('dart2js:noInline')
  static ShutdownRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ShutdownRequest>(
          ShutdownRequest.$_createMessage);
  static ShutdownRequest? _defaultInstance;
}

class ShutdownResponse extends $pb.GeneratedMessage {
  factory ShutdownResponse() => ShutdownResponse._();

  ShutdownResponse._();

  factory ShutdownResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShutdownResponse()..mergeFromBuffer(data, registry);
  factory ShutdownResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShutdownResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShutdownResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: ShutdownResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShutdownResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShutdownResponse copyWith(void Function(ShutdownResponse) updates) =>
      super.copyWith((message) => updates(message as ShutdownResponse))
          as ShutdownResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ShutdownResponse() / ShutdownResponse.new instead')
  static ShutdownResponse create() => ShutdownResponse._();
  static $pb.GeneratedMessage $_createMessage() => ShutdownResponse._();
  @$core.override
  ShutdownResponse createEmptyInstance() => ShutdownResponse._();
  @$core.pragma('dart2js:noInline')
  static ShutdownResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ShutdownResponse>(
          ShutdownResponse.$_createMessage);
  static ShutdownResponse? _defaultInstance;
}

class GetGeoInfoRequest extends $pb.GeneratedMessage {
  factory GetGeoInfoRequest() => GetGeoInfoRequest._();

  GetGeoInfoRequest._();

  factory GetGeoInfoRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetGeoInfoRequest()..mergeFromBuffer(data, registry);
  factory GetGeoInfoRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetGeoInfoRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetGeoInfoRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: GetGeoInfoRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetGeoInfoRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetGeoInfoRequest copyWith(void Function(GetGeoInfoRequest) updates) =>
      super.copyWith((message) => updates(message as GetGeoInfoRequest))
          as GetGeoInfoRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetGeoInfoRequest() / GetGeoInfoRequest.new instead')
  static GetGeoInfoRequest create() => GetGeoInfoRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetGeoInfoRequest._();
  @$core.override
  GetGeoInfoRequest createEmptyInstance() => GetGeoInfoRequest._();
  @$core.pragma('dart2js:noInline')
  static GetGeoInfoRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetGeoInfoRequest>(
          GetGeoInfoRequest.$_createMessage);
  static GetGeoInfoRequest? _defaultInstance;
}

class UpdateGeoRequest extends $pb.GeneratedMessage {
  factory UpdateGeoRequest() => UpdateGeoRequest._();

  UpdateGeoRequest._();

  factory UpdateGeoRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateGeoRequest()..mergeFromBuffer(data, registry);
  factory UpdateGeoRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateGeoRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateGeoRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: UpdateGeoRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateGeoRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateGeoRequest copyWith(void Function(UpdateGeoRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateGeoRequest))
          as UpdateGeoRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateGeoRequest() / UpdateGeoRequest.new instead')
  static UpdateGeoRequest create() => UpdateGeoRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateGeoRequest._();
  @$core.override
  UpdateGeoRequest createEmptyInstance() => UpdateGeoRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateGeoRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UpdateGeoRequest>(
          UpdateGeoRequest.$_createMessage);
  static UpdateGeoRequest? _defaultInstance;
}

class GeoInfo extends $pb.GeneratedMessage {
  factory GeoInfo({
    $1.Timestamp? geoipUpdated,
    $1.Timestamp? geositeUpdated,
    $core.Iterable<$core.String>? geoipCategories,
    $core.Iterable<$core.String>? geositeCategories,
    $core.bool? updating,
    $core.String? error,
  }) {
    final result = GeoInfo._();
    if (geoipUpdated != null) result.geoipUpdated = geoipUpdated;
    if (geositeUpdated != null) result.geositeUpdated = geositeUpdated;
    if (geoipCategories != null) result.geoipCategories.addAll(geoipCategories);
    if (geositeCategories != null)
      result.geositeCategories.addAll(geositeCategories);
    if (updating != null) result.updating = updating;
    if (error != null) result.error = error;
    return result;
  }

  GeoInfo._();

  factory GeoInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GeoInfo()..mergeFromBuffer(data, registry);
  factory GeoInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GeoInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GeoInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'crocell.v1'),
      createEmptyInstance: GeoInfo.$_createMessage)
    ..aOM<$1.Timestamp>(1, _omitFieldNames ? '' : 'geoipUpdated',
        subBuilder: $1.Timestamp.$_createMessage)
    ..aOM<$1.Timestamp>(2, _omitFieldNames ? '' : 'geositeUpdated',
        subBuilder: $1.Timestamp.$_createMessage)
    ..pPS(3, _omitFieldNames ? '' : 'geoipCategories')
    ..pPS(4, _omitFieldNames ? '' : 'geositeCategories')
    ..aOB(5, _omitFieldNames ? '' : 'updating')
    ..aOS(6, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GeoInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GeoInfo copyWith(void Function(GeoInfo) updates) =>
      super.copyWith((message) => updates(message as GeoInfo)) as GeoInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GeoInfo() / GeoInfo.new instead')
  static GeoInfo create() => GeoInfo._();
  static $pb.GeneratedMessage $_createMessage() => GeoInfo._();
  @$core.override
  GeoInfo createEmptyInstance() => GeoInfo._();
  @$core.pragma('dart2js:noInline')
  static GeoInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GeoInfo>(GeoInfo.$_createMessage);
  static GeoInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $1.Timestamp get geoipUpdated => $_getN(0);
  @$pb.TagNumber(1)
  set geoipUpdated($1.Timestamp value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasGeoipUpdated() => $_has(0);
  @$pb.TagNumber(1)
  void clearGeoipUpdated() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.Timestamp ensureGeoipUpdated() => $_ensure(0);

  @$pb.TagNumber(2)
  $1.Timestamp get geositeUpdated => $_getN(1);
  @$pb.TagNumber(2)
  set geositeUpdated($1.Timestamp value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasGeositeUpdated() => $_has(1);
  @$pb.TagNumber(2)
  void clearGeositeUpdated() => $_clearField(2);
  @$pb.TagNumber(2)
  $1.Timestamp ensureGeositeUpdated() => $_ensure(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get geoipCategories => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get geositeCategories => $_getList(3);

  @$pb.TagNumber(5)
  $core.bool get updating => $_getBF(4);
  @$pb.TagNumber(5)
  set updating($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUpdating() => $_has(4);
  @$pb.TagNumber(5)
  void clearUpdating() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get error => $_getSZ(5);
  @$pb.TagNumber(6)
  set error($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasError() => $_has(5);
  @$pb.TagNumber(6)
  void clearError() => $_clearField(6);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
