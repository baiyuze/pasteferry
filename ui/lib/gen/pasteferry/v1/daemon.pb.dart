// This is a generated file - do not edit.
//
// Generated from pasteferry/v1/daemon.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'daemon.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'daemon.pbenum.dart';

class Empty extends $pb.GeneratedMessage {
  factory Empty() => Empty._();

  Empty._();

  factory Empty.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Empty()..mergeFromBuffer(data, registry);
  factory Empty.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Empty()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Empty',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: Empty.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Empty clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Empty copyWith(void Function(Empty) updates) =>
      super.copyWith((message) => updates(message as Empty)) as Empty;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Empty() / Empty.new instead')
  static Empty create() => Empty._();
  static $pb.GeneratedMessage $_createMessage() => Empty._();
  @$core.override
  Empty createEmptyInstance() => Empty._();
  @$core.pragma('dart2js:noInline')
  static Empty getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Empty>(Empty.$_createMessage);
  static Empty? _defaultInstance;
}

class ClipItem extends $pb.GeneratedMessage {
  factory ClipItem({
    $core.String? name,
    $fixnum.Int64? size,
    $core.bool? isDir,
    $core.String? contentType,
  }) {
    final result = ClipItem._();
    if (name != null) result.name = name;
    if (size != null) result.size = size;
    if (isDir != null) result.isDir = isDir;
    if (contentType != null) result.contentType = contentType;
    return result;
  }

  ClipItem._();

  factory ClipItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClipItem()..mergeFromBuffer(data, registry);
  factory ClipItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClipItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClipItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ClipItem.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aInt64(2, _omitFieldNames ? '' : 'size')
    ..aOB(3, _omitFieldNames ? '' : 'isDir')
    ..aOS(4, _omitFieldNames ? '' : 'contentType')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClipItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClipItem copyWith(void Function(ClipItem) updates) =>
      super.copyWith((message) => updates(message as ClipItem)) as ClipItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ClipItem() / ClipItem.new instead')
  static ClipItem create() => ClipItem._();
  static $pb.GeneratedMessage $_createMessage() => ClipItem._();
  @$core.override
  ClipItem createEmptyInstance() => ClipItem._();
  @$core.pragma('dart2js:noInline')
  static ClipItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClipItem>(ClipItem.$_createMessage);
  static ClipItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get size => $_getI64(1);
  @$pb.TagNumber(2)
  set size($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSize() => $_has(1);
  @$pb.TagNumber(2)
  void clearSize() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get isDir => $_getBF(2);
  @$pb.TagNumber(3)
  set isDir($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIsDir() => $_has(2);
  @$pb.TagNumber(3)
  void clearIsDir() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get contentType => $_getSZ(3);
  @$pb.TagNumber(4)
  set contentType($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasContentType() => $_has(3);
  @$pb.TagNumber(4)
  void clearContentType() => $_clearField(4);
}

class ClipRecord extends $pb.GeneratedMessage {
  factory ClipRecord({
    $core.String? id,
    ClipKind? kind,
    ClipStatus? status,
    $core.String? originDeviceId,
    $core.String? originDeviceName,
    $core.bool? outgoing,
    $core.Iterable<ClipItem>? items,
    $fixnum.Int64? totalSize,
    $core.String? textPreview,
    $fixnum.Int64? createdAtUnix,
    $fixnum.Int64? expiresAtUnix,
    $core.String? error,
    $core.int? imageCount,
    $core.bool? favorite,
    $core.bool? favorited,
    $fixnum.Int64? favoritedAtUnix,
    $core.bool? isLink,
    $core.String? alias,
    $core.String? viaName,
  }) {
    final result = ClipRecord._();
    if (id != null) result.id = id;
    if (kind != null) result.kind = kind;
    if (status != null) result.status = status;
    if (originDeviceId != null) result.originDeviceId = originDeviceId;
    if (originDeviceName != null) result.originDeviceName = originDeviceName;
    if (outgoing != null) result.outgoing = outgoing;
    if (items != null) result.items.addAll(items);
    if (totalSize != null) result.totalSize = totalSize;
    if (textPreview != null) result.textPreview = textPreview;
    if (createdAtUnix != null) result.createdAtUnix = createdAtUnix;
    if (expiresAtUnix != null) result.expiresAtUnix = expiresAtUnix;
    if (error != null) result.error = error;
    if (imageCount != null) result.imageCount = imageCount;
    if (favorite != null) result.favorite = favorite;
    if (favorited != null) result.favorited = favorited;
    if (favoritedAtUnix != null) result.favoritedAtUnix = favoritedAtUnix;
    if (isLink != null) result.isLink = isLink;
    if (alias != null) result.alias = alias;
    if (viaName != null) result.viaName = viaName;
    return result;
  }

  ClipRecord._();

  factory ClipRecord.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClipRecord()..mergeFromBuffer(data, registry);
  factory ClipRecord.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClipRecord()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClipRecord',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ClipRecord.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aE<ClipKind>(2, _omitFieldNames ? '' : 'kind',
        enumValues: ClipKind.values)
    ..aE<ClipStatus>(3, _omitFieldNames ? '' : 'status',
        enumValues: ClipStatus.values)
    ..aOS(4, _omitFieldNames ? '' : 'originDeviceId')
    ..aOS(5, _omitFieldNames ? '' : 'originDeviceName')
    ..aOB(6, _omitFieldNames ? '' : 'outgoing')
    ..pPM<ClipItem>(7, _omitFieldNames ? '' : 'items',
        subBuilder: ClipItem.$_createMessage)
    ..aInt64(8, _omitFieldNames ? '' : 'totalSize')
    ..aOS(9, _omitFieldNames ? '' : 'textPreview')
    ..aInt64(10, _omitFieldNames ? '' : 'createdAtUnix')
    ..aInt64(11, _omitFieldNames ? '' : 'expiresAtUnix')
    ..aOS(12, _omitFieldNames ? '' : 'error')
    ..aI(13, _omitFieldNames ? '' : 'imageCount')
    ..aOB(14, _omitFieldNames ? '' : 'favorite')
    ..aOB(15, _omitFieldNames ? '' : 'favorited')
    ..aInt64(16, _omitFieldNames ? '' : 'favoritedAtUnix')
    ..aOB(17, _omitFieldNames ? '' : 'isLink')
    ..aOS(18, _omitFieldNames ? '' : 'alias')
    ..aOS(19, _omitFieldNames ? '' : 'viaName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClipRecord clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClipRecord copyWith(void Function(ClipRecord) updates) =>
      super.copyWith((message) => updates(message as ClipRecord)) as ClipRecord;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ClipRecord() / ClipRecord.new instead')
  static ClipRecord create() => ClipRecord._();
  static $pb.GeneratedMessage $_createMessage() => ClipRecord._();
  @$core.override
  ClipRecord createEmptyInstance() => ClipRecord._();
  @$core.pragma('dart2js:noInline')
  static ClipRecord getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClipRecord>(ClipRecord.$_createMessage);
  static ClipRecord? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  ClipKind get kind => $_getN(1);
  @$pb.TagNumber(2)
  set kind(ClipKind value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  @$pb.TagNumber(3)
  ClipStatus get status => $_getN(2);
  @$pb.TagNumber(3)
  set status(ClipStatus value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasStatus() => $_has(2);
  @$pb.TagNumber(3)
  void clearStatus() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get originDeviceId => $_getSZ(3);
  @$pb.TagNumber(4)
  set originDeviceId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOriginDeviceId() => $_has(3);
  @$pb.TagNumber(4)
  void clearOriginDeviceId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get originDeviceName => $_getSZ(4);
  @$pb.TagNumber(5)
  set originDeviceName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasOriginDeviceName() => $_has(4);
  @$pb.TagNumber(5)
  void clearOriginDeviceName() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get outgoing => $_getBF(5);
  @$pb.TagNumber(6)
  set outgoing($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasOutgoing() => $_has(5);
  @$pb.TagNumber(6)
  void clearOutgoing() => $_clearField(6);

  @$pb.TagNumber(7)
  $pb.PbList<ClipItem> get items => $_getList(6);

  @$pb.TagNumber(8)
  $fixnum.Int64 get totalSize => $_getI64(7);
  @$pb.TagNumber(8)
  set totalSize($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasTotalSize() => $_has(7);
  @$pb.TagNumber(8)
  void clearTotalSize() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get textPreview => $_getSZ(8);
  @$pb.TagNumber(9)
  set textPreview($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasTextPreview() => $_has(8);
  @$pb.TagNumber(9)
  void clearTextPreview() => $_clearField(9);

  @$pb.TagNumber(10)
  $fixnum.Int64 get createdAtUnix => $_getI64(9);
  @$pb.TagNumber(10)
  set createdAtUnix($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasCreatedAtUnix() => $_has(9);
  @$pb.TagNumber(10)
  void clearCreatedAtUnix() => $_clearField(10);

  @$pb.TagNumber(11)
  $fixnum.Int64 get expiresAtUnix => $_getI64(10);
  @$pb.TagNumber(11)
  set expiresAtUnix($fixnum.Int64 value) => $_setInt64(10, value);
  @$pb.TagNumber(11)
  $core.bool hasExpiresAtUnix() => $_has(10);
  @$pb.TagNumber(11)
  void clearExpiresAtUnix() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get error => $_getSZ(11);
  @$pb.TagNumber(12)
  set error($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasError() => $_has(11);
  @$pb.TagNumber(12)
  void clearError() => $_clearField(12);

  /// 能在界面里预览的图片数：剪贴板图片为 1，文件记录是其中图片文件的个数。
  /// 由本机后台服务按文件名判断，HEIC、TIFF 这类格式只有能转换它的平台才算。
  @$pb.TagNumber(13)
  $core.int get imageCount => $_getIZ(12);
  @$pb.TagNumber(13)
  set imageCount($core.int value) => $_setSignedInt32(12, value);
  @$pb.TagNumber(13)
  $core.bool hasImageCount() => $_has(12);
  @$pb.TagNumber(13)
  void clearImageCount() => $_clearField(13);

  /// 这一条是收藏，不是复制记录。收藏的 expires_at_unix 为 0，表示不会过期
  @$pb.TagNumber(14)
  $core.bool get favorite => $_getBF(13);
  @$pb.TagNumber(14)
  set favorite($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasFavorite() => $_has(13);
  @$pb.TagNumber(14)
  void clearFavorite() => $_clearField(14);

  /// 复制记录里的这一条已经收藏过（星标亮着）
  @$pb.TagNumber(15)
  $core.bool get favorited => $_getBF(14);
  @$pb.TagNumber(15)
  set favorited($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(15)
  $core.bool hasFavorited() => $_has(14);
  @$pb.TagNumber(15)
  void clearFavorited() => $_clearField(15);

  @$pb.TagNumber(16)
  $fixnum.Int64 get favoritedAtUnix => $_getI64(15);
  @$pb.TagNumber(16)
  set favoritedAtUnix($fixnum.Int64 value) => $_setInt64(15, value);
  @$pb.TagNumber(16)
  $core.bool hasFavoritedAtUnix() => $_has(15);
  @$pb.TagNumber(16)
  void clearFavoritedAtUnix() => $_clearField(16);

  /// 整条文字就是一个 http(s) 网址
  @$pb.TagNumber(17)
  $core.bool get isLink => $_getBF(16);
  @$pb.TagNumber(17)
  set isLink($core.bool value) => $_setBool(16, value);
  @$pb.TagNumber(17)
  $core.bool hasIsLink() => $_has(16);
  @$pb.TagNumber(17)
  void clearIsLink() => $_clearField(17);

  /// 用户给收藏起的别名，空表示没有。只有收藏有
  @$pb.TagNumber(18)
  $core.String get alias => $_getSZ(17);
  @$pb.TagNumber(18)
  set alias($core.String value) => $_setString(17, value);
  @$pb.TagNumber(18)
  $core.bool hasAlias() => $_has(17);
  @$pb.TagNumber(18)
  void clearAlias() => $_clearField(18);

  /// 经由哪台没配对的设备送进本机：手机网页传输里登记的手机名。只有 outgoing 的记录会有，
  /// 界面上显示「来自 via_name」而不是「本机」
  @$pb.TagNumber(19)
  $core.String get viaName => $_getSZ(18);
  @$pb.TagNumber(19)
  set viaName($core.String value) => $_setString(18, value);
  @$pb.TagNumber(19)
  $core.bool hasViaName() => $_has(18);
  @$pb.TagNumber(19)
  void clearViaName() => $_clearField(19);
}

class SubscribeRequest extends $pb.GeneratedMessage {
  factory SubscribeRequest({
    $fixnum.Int64? sinceUnix,
  }) {
    final result = SubscribeRequest._();
    if (sinceUnix != null) result.sinceUnix = sinceUnix;
    return result;
  }

  SubscribeRequest._();

  factory SubscribeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubscribeRequest()..mergeFromBuffer(data, registry);
  factory SubscribeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubscribeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubscribeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SubscribeRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'sinceUnix')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubscribeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubscribeRequest copyWith(void Function(SubscribeRequest) updates) =>
      super.copyWith((message) => updates(message as SubscribeRequest))
          as SubscribeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SubscribeRequest() / SubscribeRequest.new instead')
  static SubscribeRequest create() => SubscribeRequest._();
  static $pb.GeneratedMessage $_createMessage() => SubscribeRequest._();
  @$core.override
  SubscribeRequest createEmptyInstance() => SubscribeRequest._();
  @$core.pragma('dart2js:noInline')
  static SubscribeRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SubscribeRequest>(
          SubscribeRequest.$_createMessage);
  static SubscribeRequest? _defaultInstance;

  /// 断线重连时带上最后收到的记录时间，daemon 补发这之后的记录
  @$pb.TagNumber(1)
  $fixnum.Int64 get sinceUnix => $_getI64(0);
  @$pb.TagNumber(1)
  set sinceUnix($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSinceUnix() => $_has(0);
  @$pb.TagNumber(1)
  void clearSinceUnix() => $_clearField(1);
}

class TransferProgress extends $pb.GeneratedMessage {
  factory TransferProgress({
    $core.String? clipId,
    $fixnum.Int64? transferred,
    $fixnum.Int64? total,
    $core.double? bytesPerSecond,
  }) {
    final result = TransferProgress._();
    if (clipId != null) result.clipId = clipId;
    if (transferred != null) result.transferred = transferred;
    if (total != null) result.total = total;
    if (bytesPerSecond != null) result.bytesPerSecond = bytesPerSecond;
    return result;
  }

  TransferProgress._();

  factory TransferProgress.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransferProgress()..mergeFromBuffer(data, registry);
  factory TransferProgress.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransferProgress()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TransferProgress',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: TransferProgress.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'clipId')
    ..aInt64(2, _omitFieldNames ? '' : 'transferred')
    ..aInt64(3, _omitFieldNames ? '' : 'total')
    ..aD(4, _omitFieldNames ? '' : 'bytesPerSecond')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransferProgress clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransferProgress copyWith(void Function(TransferProgress) updates) =>
      super.copyWith((message) => updates(message as TransferProgress))
          as TransferProgress;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TransferProgress() / TransferProgress.new instead')
  static TransferProgress create() => TransferProgress._();
  static $pb.GeneratedMessage $_createMessage() => TransferProgress._();
  @$core.override
  TransferProgress createEmptyInstance() => TransferProgress._();
  @$core.pragma('dart2js:noInline')
  static TransferProgress getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TransferProgress>(
          TransferProgress.$_createMessage);
  static TransferProgress? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get clipId => $_getSZ(0);
  @$pb.TagNumber(1)
  set clipId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClipId() => $_has(0);
  @$pb.TagNumber(1)
  void clearClipId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get transferred => $_getI64(1);
  @$pb.TagNumber(2)
  set transferred($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTransferred() => $_has(1);
  @$pb.TagNumber(2)
  void clearTransferred() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get total => $_getI64(2);
  @$pb.TagNumber(3)
  set total($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotal() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotal() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get bytesPerSecond => $_getN(3);
  @$pb.TagNumber(4)
  set bytesPerSecond($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasBytesPerSecond() => $_has(3);
  @$pb.TagNumber(4)
  void clearBytesPerSecond() => $_clearField(4);
}

class Device extends $pb.GeneratedMessage {
  factory Device({
    $core.String? id,
    $core.String? name,
    $core.String? platform,
    $core.bool? online,
    ConnectionKind? connection,
    $core.String? publicKeyFingerprint,
    $fixnum.Int64? pairedAtUnix,
    $core.String? pairingSession,
    $core.bool? receivesFiles,
    $core.bool? receiveDisabled,
    $core.bool? lanReachable,
    $core.bool? featuresKnown,
    $core.String? appVersion,
    $core.bool? sharedSpaceEnabled,
    $core.bool? sharedSpaceSupported,
  }) {
    final result = Device._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (platform != null) result.platform = platform;
    if (online != null) result.online = online;
    if (connection != null) result.connection = connection;
    if (publicKeyFingerprint != null)
      result.publicKeyFingerprint = publicKeyFingerprint;
    if (pairedAtUnix != null) result.pairedAtUnix = pairedAtUnix;
    if (pairingSession != null) result.pairingSession = pairingSession;
    if (receivesFiles != null) result.receivesFiles = receivesFiles;
    if (receiveDisabled != null) result.receiveDisabled = receiveDisabled;
    if (lanReachable != null) result.lanReachable = lanReachable;
    if (featuresKnown != null) result.featuresKnown = featuresKnown;
    if (appVersion != null) result.appVersion = appVersion;
    if (sharedSpaceEnabled != null)
      result.sharedSpaceEnabled = sharedSpaceEnabled;
    if (sharedSpaceSupported != null)
      result.sharedSpaceSupported = sharedSpaceSupported;
    return result;
  }

  Device._();

  factory Device.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Device()..mergeFromBuffer(data, registry);
  factory Device.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Device()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Device',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: Device.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'platform')
    ..aOB(4, _omitFieldNames ? '' : 'online')
    ..aE<ConnectionKind>(5, _omitFieldNames ? '' : 'connection',
        enumValues: ConnectionKind.values)
    ..aOS(6, _omitFieldNames ? '' : 'publicKeyFingerprint')
    ..aInt64(7, _omitFieldNames ? '' : 'pairedAtUnix')
    ..aOS(8, _omitFieldNames ? '' : 'pairingSession')
    ..aOB(9, _omitFieldNames ? '' : 'receivesFiles')
    ..aOB(10, _omitFieldNames ? '' : 'receiveDisabled')
    ..aOB(11, _omitFieldNames ? '' : 'lanReachable')
    ..aOB(12, _omitFieldNames ? '' : 'featuresKnown')
    ..aOS(13, _omitFieldNames ? '' : 'appVersion')
    ..aOB(14, _omitFieldNames ? '' : 'sharedSpaceEnabled')
    ..aOB(15, _omitFieldNames ? '' : 'sharedSpaceSupported')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Device clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Device copyWith(void Function(Device) updates) =>
      super.copyWith((message) => updates(message as Device)) as Device;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Device() / Device.new instead')
  static Device create() => Device._();
  static $pb.GeneratedMessage $_createMessage() => Device._();
  @$core.override
  Device createEmptyInstance() => Device._();
  @$core.pragma('dart2js:noInline')
  static Device getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Device>(Device.$_createMessage);
  static Device? _defaultInstance;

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
  $core.String get platform => $_getSZ(2);
  @$pb.TagNumber(3)
  set platform($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPlatform() => $_has(2);
  @$pb.TagNumber(3)
  void clearPlatform() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get online => $_getBF(3);
  @$pb.TagNumber(4)
  set online($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOnline() => $_has(3);
  @$pb.TagNumber(4)
  void clearOnline() => $_clearField(4);

  @$pb.TagNumber(5)
  ConnectionKind get connection => $_getN(4);
  @$pb.TagNumber(5)
  set connection(ConnectionKind value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasConnection() => $_has(4);
  @$pb.TagNumber(5)
  void clearConnection() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get publicKeyFingerprint => $_getSZ(5);
  @$pb.TagNumber(6)
  set publicKeyFingerprint($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPublicKeyFingerprint() => $_has(5);
  @$pb.TagNumber(6)
  void clearPublicKeyFingerprint() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get pairedAtUnix => $_getI64(6);
  @$pb.TagNumber(7)
  set pairedAtUnix($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasPairedAtUnix() => $_has(6);
  @$pb.TagNumber(7)
  void clearPairedAtUnix() => $_clearField(7);

  /// 非空表示这是一条**待用户核对指纹**的配对请求，而非已配对设备。
  /// 用此值调 ConfirmPairing 完成或拒绝配对。
  /// 配对码的发起方是被动收到兑换通知的，靠这个字段把确认入口推给界面。
  @$pb.TagNumber(8)
  $core.String get pairingSession => $_getSZ(7);
  @$pb.TagNumber(8)
  set pairingSession($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPairingSession() => $_has(7);
  @$pb.TagNumber(8)
  void clearPairingSession() => $_clearField(8);

  /// 对方声明能接收隔空传送（PeerFeatures 里有 send_files_v1）。旧版本为 false
  @$pb.TagNumber(9)
  $core.bool get receivesFiles => $_getBF(8);
  @$pb.TagNumber(9)
  set receivesFiles($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasReceivesFiles() => $_has(8);
  @$pb.TagNumber(9)
  void clearReceivesFiles() => $_clearField(9);

  /// 对方关闭了接收文件
  @$pb.TagNumber(10)
  $core.bool get receiveDisabled => $_getBF(9);
  @$pb.TagNumber(10)
  set receiveDisabled($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasReceiveDisabled() => $_has(9);
  @$pb.TagNumber(10)
  void clearReceiveDisabled() => $_clearField(10);

  /// 在同一个局域网里能直接找到对方，隔空传送的雷达据此把它放在内圈
  @$pb.TagNumber(11)
  $core.bool get lanReachable => $_getBF(10);
  @$pb.TagNumber(11)
  set lanReachable($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasLanReachable() => $_has(10);
  @$pb.TagNumber(11)
  void clearLanReachable() => $_clearField(11);

  /// 已经知道对方支持哪些功能（2.5.4 起）：收到过它的声明（含重启前存下的），
  /// 或者连上 5 秒仍没收到、判定为旧版本。为 false 时 receives_files 只是「还不知道」，界面不能据此说对方要更新
  @$pb.TagNumber(12)
  $core.bool get featuresKnown => $_getBF(11);
  @$pb.TagNumber(12)
  set featuresKnown($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(12)
  $core.bool hasFeaturesKnown() => $_has(11);
  @$pb.TagNumber(12)
  void clearFeaturesKnown() => $_clearField(12);

  /// 对方声明里带的版本号，旧版本为空
  @$pb.TagNumber(13)
  $core.String get appVersion => $_getSZ(12);
  @$pb.TagNumber(13)
  set appVersion($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasAppVersion() => $_has(12);
  @$pb.TagNumber(13)
  void clearAppVersion() => $_clearField(13);

  /// 共享空间能力声明：supported 表示对方版本支持，enabled 表示对方已开启且未排除本机
  @$pb.TagNumber(14)
  $core.bool get sharedSpaceEnabled => $_getBF(13);
  @$pb.TagNumber(14)
  set sharedSpaceEnabled($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasSharedSpaceEnabled() => $_has(13);
  @$pb.TagNumber(14)
  void clearSharedSpaceEnabled() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.bool get sharedSpaceSupported => $_getBF(14);
  @$pb.TagNumber(15)
  set sharedSpaceSupported($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(15)
  $core.bool hasSharedSpaceSupported() => $_has(14);
  @$pb.TagNumber(15)
  void clearSharedSpaceSupported() => $_clearField(15);
}

enum Event_Payload {
  clipAdded,
  clipUpdated,
  clipRemoved,
  progress,
  deviceChanged,
  permissionChanged,
  statusChanged,
  clipboardWritten,
  configChanged,
  quickPasteChanged,
  transferChanged,
  transferRemoved,
  navigate,
  friendChanged,
  friendRemoved,
  friendRequest,
  profileChanged,
  webShareChanged,
  notice,
  themesChanged,
  sharedSpaceChanged,
  notSet
}

class Event extends $pb.GeneratedMessage {
  factory Event({
    ClipRecord? clipAdded,
    ClipRecord? clipUpdated,
    $core.String? clipRemoved,
    TransferProgress? progress,
    Device? deviceChanged,
    ClipboardPermission? permissionChanged,
    Status? statusChanged,
    ClipboardWriteResult? clipboardWritten,
    Config? configChanged,
    QuickPasteStatus? quickPasteChanged,
    Transfer? transferChanged,
    $core.String? transferRemoved,
    $core.String? navigate,
    Friend? friendChanged,
    $core.String? friendRemoved,
    FriendRequest? friendRequest,
    Profile? profileChanged,
    WebShareStatus? webShareChanged,
    AppNotice? notice,
    ThemesChanged? themesChanged,
    SharedSpaceStatus? sharedSpaceChanged,
  }) {
    final result = Event._();
    if (clipAdded != null) result.clipAdded = clipAdded;
    if (clipUpdated != null) result.clipUpdated = clipUpdated;
    if (clipRemoved != null) result.clipRemoved = clipRemoved;
    if (progress != null) result.progress = progress;
    if (deviceChanged != null) result.deviceChanged = deviceChanged;
    if (permissionChanged != null) result.permissionChanged = permissionChanged;
    if (statusChanged != null) result.statusChanged = statusChanged;
    if (clipboardWritten != null) result.clipboardWritten = clipboardWritten;
    if (configChanged != null) result.configChanged = configChanged;
    if (quickPasteChanged != null) result.quickPasteChanged = quickPasteChanged;
    if (transferChanged != null) result.transferChanged = transferChanged;
    if (transferRemoved != null) result.transferRemoved = transferRemoved;
    if (navigate != null) result.navigate = navigate;
    if (friendChanged != null) result.friendChanged = friendChanged;
    if (friendRemoved != null) result.friendRemoved = friendRemoved;
    if (friendRequest != null) result.friendRequest = friendRequest;
    if (profileChanged != null) result.profileChanged = profileChanged;
    if (webShareChanged != null) result.webShareChanged = webShareChanged;
    if (notice != null) result.notice = notice;
    if (themesChanged != null) result.themesChanged = themesChanged;
    if (sharedSpaceChanged != null)
      result.sharedSpaceChanged = sharedSpaceChanged;
    return result;
  }

  Event._();

  factory Event.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Event()..mergeFromBuffer(data, registry);
  factory Event.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Event()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, Event_Payload> _Event_PayloadByTag = {
    1: Event_Payload.clipAdded,
    2: Event_Payload.clipUpdated,
    3: Event_Payload.clipRemoved,
    4: Event_Payload.progress,
    5: Event_Payload.deviceChanged,
    6: Event_Payload.permissionChanged,
    7: Event_Payload.statusChanged,
    8: Event_Payload.clipboardWritten,
    9: Event_Payload.configChanged,
    10: Event_Payload.quickPasteChanged,
    11: Event_Payload.transferChanged,
    12: Event_Payload.transferRemoved,
    13: Event_Payload.navigate,
    14: Event_Payload.friendChanged,
    15: Event_Payload.friendRemoved,
    16: Event_Payload.friendRequest,
    17: Event_Payload.profileChanged,
    18: Event_Payload.webShareChanged,
    19: Event_Payload.notice,
    20: Event_Payload.themesChanged,
    21: Event_Payload.sharedSpaceChanged,
    0: Event_Payload.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Event',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: Event.$_createMessage)
    ..oo(0, [
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9,
      10,
      11,
      12,
      13,
      14,
      15,
      16,
      17,
      18,
      19,
      20,
      21
    ])
    ..aOM<ClipRecord>(1, _omitFieldNames ? '' : 'clipAdded',
        subBuilder: ClipRecord.$_createMessage)
    ..aOM<ClipRecord>(2, _omitFieldNames ? '' : 'clipUpdated',
        subBuilder: ClipRecord.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'clipRemoved')
    ..aOM<TransferProgress>(4, _omitFieldNames ? '' : 'progress',
        subBuilder: TransferProgress.$_createMessage)
    ..aOM<Device>(5, _omitFieldNames ? '' : 'deviceChanged',
        subBuilder: Device.$_createMessage)
    ..aE<ClipboardPermission>(6, _omitFieldNames ? '' : 'permissionChanged',
        enumValues: ClipboardPermission.values)
    ..aOM<Status>(7, _omitFieldNames ? '' : 'statusChanged',
        subBuilder: Status.$_createMessage)
    ..aOM<ClipboardWriteResult>(8, _omitFieldNames ? '' : 'clipboardWritten',
        subBuilder: ClipboardWriteResult.$_createMessage)
    ..aOM<Config>(9, _omitFieldNames ? '' : 'configChanged',
        subBuilder: Config.$_createMessage)
    ..aOM<QuickPasteStatus>(10, _omitFieldNames ? '' : 'quickPasteChanged',
        subBuilder: QuickPasteStatus.$_createMessage)
    ..aOM<Transfer>(11, _omitFieldNames ? '' : 'transferChanged',
        subBuilder: Transfer.$_createMessage)
    ..aOS(12, _omitFieldNames ? '' : 'transferRemoved')
    ..aOS(13, _omitFieldNames ? '' : 'navigate')
    ..aOM<Friend>(14, _omitFieldNames ? '' : 'friendChanged',
        subBuilder: Friend.$_createMessage)
    ..aOS(15, _omitFieldNames ? '' : 'friendRemoved')
    ..aOM<FriendRequest>(16, _omitFieldNames ? '' : 'friendRequest',
        subBuilder: FriendRequest.$_createMessage)
    ..aOM<Profile>(17, _omitFieldNames ? '' : 'profileChanged',
        subBuilder: Profile.$_createMessage)
    ..aOM<WebShareStatus>(18, _omitFieldNames ? '' : 'webShareChanged',
        subBuilder: WebShareStatus.$_createMessage)
    ..aOM<AppNotice>(19, _omitFieldNames ? '' : 'notice',
        subBuilder: AppNotice.$_createMessage)
    ..aOM<ThemesChanged>(20, _omitFieldNames ? '' : 'themesChanged',
        subBuilder: ThemesChanged.$_createMessage)
    ..aOM<SharedSpaceStatus>(21, _omitFieldNames ? '' : 'sharedSpaceChanged',
        subBuilder: SharedSpaceStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Event clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Event copyWith(void Function(Event) updates) =>
      super.copyWith((message) => updates(message as Event)) as Event;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Event() / Event.new instead')
  static Event create() => Event._();
  static $pb.GeneratedMessage $_createMessage() => Event._();
  @$core.override
  Event createEmptyInstance() => Event._();
  @$core.pragma('dart2js:noInline')
  static Event getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Event>(Event.$_createMessage);
  static Event? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  @$pb.TagNumber(9)
  @$pb.TagNumber(10)
  @$pb.TagNumber(11)
  @$pb.TagNumber(12)
  @$pb.TagNumber(13)
  @$pb.TagNumber(14)
  @$pb.TagNumber(15)
  @$pb.TagNumber(16)
  @$pb.TagNumber(17)
  @$pb.TagNumber(18)
  @$pb.TagNumber(19)
  @$pb.TagNumber(20)
  @$pb.TagNumber(21)
  Event_Payload whichPayload() => _Event_PayloadByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  @$pb.TagNumber(9)
  @$pb.TagNumber(10)
  @$pb.TagNumber(11)
  @$pb.TagNumber(12)
  @$pb.TagNumber(13)
  @$pb.TagNumber(14)
  @$pb.TagNumber(15)
  @$pb.TagNumber(16)
  @$pb.TagNumber(17)
  @$pb.TagNumber(18)
  @$pb.TagNumber(19)
  @$pb.TagNumber(20)
  @$pb.TagNumber(21)
  void clearPayload() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  ClipRecord get clipAdded => $_getN(0);
  @$pb.TagNumber(1)
  set clipAdded(ClipRecord value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasClipAdded() => $_has(0);
  @$pb.TagNumber(1)
  void clearClipAdded() => $_clearField(1);
  @$pb.TagNumber(1)
  ClipRecord ensureClipAdded() => $_ensure(0);

  @$pb.TagNumber(2)
  ClipRecord get clipUpdated => $_getN(1);
  @$pb.TagNumber(2)
  set clipUpdated(ClipRecord value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasClipUpdated() => $_has(1);
  @$pb.TagNumber(2)
  void clearClipUpdated() => $_clearField(2);
  @$pb.TagNumber(2)
  ClipRecord ensureClipUpdated() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.String get clipRemoved => $_getSZ(2);
  @$pb.TagNumber(3)
  set clipRemoved($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasClipRemoved() => $_has(2);
  @$pb.TagNumber(3)
  void clearClipRemoved() => $_clearField(3);

  @$pb.TagNumber(4)
  TransferProgress get progress => $_getN(3);
  @$pb.TagNumber(4)
  set progress(TransferProgress value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasProgress() => $_has(3);
  @$pb.TagNumber(4)
  void clearProgress() => $_clearField(4);
  @$pb.TagNumber(4)
  TransferProgress ensureProgress() => $_ensure(3);

  @$pb.TagNumber(5)
  Device get deviceChanged => $_getN(4);
  @$pb.TagNumber(5)
  set deviceChanged(Device value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasDeviceChanged() => $_has(4);
  @$pb.TagNumber(5)
  void clearDeviceChanged() => $_clearField(5);
  @$pb.TagNumber(5)
  Device ensureDeviceChanged() => $_ensure(4);

  @$pb.TagNumber(6)
  ClipboardPermission get permissionChanged => $_getN(5);
  @$pb.TagNumber(6)
  set permissionChanged(ClipboardPermission value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasPermissionChanged() => $_has(5);
  @$pb.TagNumber(6)
  void clearPermissionChanged() => $_clearField(6);

  @$pb.TagNumber(7)
  Status get statusChanged => $_getN(6);
  @$pb.TagNumber(7)
  set statusChanged(Status value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasStatusChanged() => $_has(6);
  @$pb.TagNumber(7)
  void clearStatusChanged() => $_clearField(7);
  @$pb.TagNumber(7)
  Status ensureStatusChanged() => $_ensure(6);

  @$pb.TagNumber(8)
  ClipboardWriteResult get clipboardWritten => $_getN(7);
  @$pb.TagNumber(8)
  set clipboardWritten(ClipboardWriteResult value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasClipboardWritten() => $_has(7);
  @$pb.TagNumber(8)
  void clearClipboardWritten() => $_clearField(8);
  @$pb.TagNumber(8)
  ClipboardWriteResult ensureClipboardWritten() => $_ensure(7);

  /// 设置保存后推送，快捷窗口据此重新注册快捷键
  @$pb.TagNumber(9)
  Config get configChanged => $_getN(8);
  @$pb.TagNumber(9)
  set configChanged(Config value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasConfigChanged() => $_has(8);
  @$pb.TagNumber(9)
  void clearConfigChanged() => $_clearField(9);
  @$pb.TagNumber(9)
  Config ensureConfigChanged() => $_ensure(8);

  @$pb.TagNumber(10)
  QuickPasteStatus get quickPasteChanged => $_getN(9);
  @$pb.TagNumber(10)
  set quickPasteChanged(QuickPasteStatus value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasQuickPasteChanged() => $_has(9);
  @$pb.TagNumber(10)
  void clearQuickPasteChanged() => $_clearField(10);
  @$pb.TagNumber(10)
  QuickPasteStatus ensureQuickPasteChanged() => $_ensure(9);

  /// 隔空传送的一批新建、状态变化或进度更新（进度 0.2 秒节流）
  @$pb.TagNumber(11)
  Transfer get transferChanged => $_getN(10);
  @$pb.TagNumber(11)
  set transferChanged(Transfer value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasTransferChanged() => $_has(10);
  @$pb.TagNumber(11)
  void clearTransferChanged() => $_clearField(11);
  @$pb.TagNumber(11)
  Transfer ensureTransferChanged() => $_ensure(10);

  @$pb.TagNumber(12)
  $core.String get transferRemoved => $_getSZ(11);
  @$pb.TagNumber(12)
  set transferRemoved($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasTransferRemoved() => $_has(11);
  @$pb.TagNumber(12)
  void clearTransferRemoved() => $_clearField(12);

  /// 让界面切到某一页："send" 是隔空传送页（用户点了隔空传送的通知）。
  /// 界面是被这次点击拉起来的话还没订阅，后台服务在它订阅时补发最近 15 秒内的这一条
  @$pb.TagNumber(13)
  $core.String get navigate => $_getSZ(12);
  @$pb.TagNumber(13)
  set navigate($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasNavigate() => $_has(12);
  @$pb.TagNumber(13)
  void clearNavigate() => $_clearField(13);

  /// 好友（2.6.0）
  @$pb.TagNumber(14)
  Friend get friendChanged => $_getN(13);
  @$pb.TagNumber(14)
  set friendChanged(Friend value) => $_setField(14, value);
  @$pb.TagNumber(14)
  $core.bool hasFriendChanged() => $_has(13);
  @$pb.TagNumber(14)
  void clearFriendChanged() => $_clearField(14);
  @$pb.TagNumber(14)
  Friend ensureFriendChanged() => $_ensure(13);

  @$pb.TagNumber(15)
  $core.String get friendRemoved => $_getSZ(14);
  @$pb.TagNumber(15)
  set friendRemoved($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasFriendRemoved() => $_has(14);
  @$pb.TagNumber(15)
  void clearFriendRemoved() => $_clearField(15);

  /// 有人兑换了本机的好友码，界面弹出确认框
  @$pb.TagNumber(16)
  FriendRequest get friendRequest => $_getN(15);
  @$pb.TagNumber(16)
  set friendRequest(FriendRequest value) => $_setField(16, value);
  @$pb.TagNumber(16)
  $core.bool hasFriendRequest() => $_has(15);
  @$pb.TagNumber(16)
  void clearFriendRequest() => $_clearField(16);
  @$pb.TagNumber(16)
  FriendRequest ensureFriendRequest() => $_ensure(15);

  @$pb.TagNumber(17)
  Profile get profileChanged => $_getN(16);
  @$pb.TagNumber(17)
  set profileChanged(Profile value) => $_setField(17, value);
  @$pb.TagNumber(17)
  $core.bool hasProfileChanged() => $_has(16);
  @$pb.TagNumber(17)
  void clearProfileChanged() => $_clearField(17);
  @$pb.TagNumber(17)
  Profile ensureProfileChanged() => $_ensure(16);

  /// 手机网页传输的开关、监听状态或登记的手机变了；invite_used 是刚被扫码用掉的二维码
  @$pb.TagNumber(18)
  WebShareStatus get webShareChanged => $_getN(17);
  @$pb.TagNumber(18)
  set webShareChanged(WebShareStatus value) => $_setField(18, value);
  @$pb.TagNumber(18)
  $core.bool hasWebShareChanged() => $_has(17);
  @$pb.TagNumber(18)
  void clearWebShareChanged() => $_clearField(18);
  @$pb.TagNumber(18)
  WebShareStatus ensureWebShareChanged() => $_ensure(17);

  /// 需要让用户知道、但和某条记录无关的一件小事（比如刚才复制的文件读不到，没有同步）。
  /// kind 是固定代码，界面按它显示文案
  @$pb.TagNumber(19)
  AppNotice get notice => $_getN(18);
  @$pb.TagNumber(19)
  set notice(AppNotice value) => $_setField(19, value);
  @$pb.TagNumber(19)
  $core.bool hasNotice() => $_has(18);
  @$pb.TagNumber(19)
  void clearNotice() => $_clearField(19);
  @$pb.TagNumber(19)
  AppNotice ensureNotice() => $_ensure(18);

  /// 自定义主题保存或删除了（正在用哪一套的变化走 config_changed）
  @$pb.TagNumber(20)
  ThemesChanged get themesChanged => $_getN(19);
  @$pb.TagNumber(20)
  set themesChanged(ThemesChanged value) => $_setField(20, value);
  @$pb.TagNumber(20)
  $core.bool hasThemesChanged() => $_has(19);
  @$pb.TagNumber(20)
  void clearThemesChanged() => $_clearField(20);
  @$pb.TagNumber(20)
  ThemesChanged ensureThemesChanged() => $_ensure(19);

  /// 共享空间状态、条目、进度、冲突或回收站发生变化
  @$pb.TagNumber(21)
  SharedSpaceStatus get sharedSpaceChanged => $_getN(20);
  @$pb.TagNumber(21)
  set sharedSpaceChanged(SharedSpaceStatus value) => $_setField(21, value);
  @$pb.TagNumber(21)
  $core.bool hasSharedSpaceChanged() => $_has(20);
  @$pb.TagNumber(21)
  void clearSharedSpaceChanged() => $_clearField(21);
  @$pb.TagNumber(21)
  SharedSpaceStatus ensureSharedSpaceChanged() => $_ensure(20);
}

/// AppNotice 是一条给用户看的提示，只带一个固定代码，文案由界面翻译。
/// 不叫 Notice：界面里已经有一个叫 Notice 的组件
class AppNotice extends $pb.GeneratedMessage {
  factory AppNotice({
    $core.String? kind,
  }) {
    final result = AppNotice._();
    if (kind != null) result.kind = kind;
    return result;
  }

  AppNotice._();

  factory AppNotice.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppNotice()..mergeFromBuffer(data, registry);
  factory AppNotice.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppNotice()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppNotice',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: AppNotice.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'kind')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppNotice clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppNotice copyWith(void Function(AppNotice) updates) =>
      super.copyWith((message) => updates(message as AppNotice)) as AppNotice;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppNotice() / AppNotice.new instead')
  static AppNotice create() => AppNotice._();
  static $pb.GeneratedMessage $_createMessage() => AppNotice._();
  @$core.override
  AppNotice createEmptyInstance() => AppNotice._();
  @$core.pragma('dart2js:noInline')
  static AppNotice getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppNotice>(AppNotice.$_createMessage);
  static AppNotice? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get kind => $_getSZ(0);
  @$pb.TagNumber(1)
  set kind($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);
}

class Profile extends $pb.GeneratedMessage {
  factory Profile({
    $core.String? displayName,
    $core.String? deviceId,
    $core.bool? hasAvatar,
    $core.List<$core.int>? avatarHash,
  }) {
    final result = Profile._();
    if (displayName != null) result.displayName = displayName;
    if (deviceId != null) result.deviceId = deviceId;
    if (hasAvatar != null) result.hasAvatar = hasAvatar;
    if (avatarHash != null) result.avatarHash = avatarHash;
    return result;
  }

  Profile._();

  factory Profile.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Profile()..mergeFromBuffer(data, registry);
  factory Profile.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Profile()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Profile',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: Profile.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'displayName')
    ..aOS(2, _omitFieldNames ? '' : 'deviceId')
    ..aOB(3, _omitFieldNames ? '' : 'hasAvatar')
    ..a<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'avatarHash', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Profile clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Profile copyWith(void Function(Profile) updates) =>
      super.copyWith((message) => updates(message as Profile)) as Profile;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Profile() / Profile.new instead')
  static Profile create() => Profile._();
  static $pb.GeneratedMessage $_createMessage() => Profile._();
  @$core.override
  Profile createEmptyInstance() => Profile._();
  @$core.pragma('dart2js:noInline')
  static Profile getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Profile>(Profile.$_createMessage);
  static Profile? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get displayName => $_getSZ(0);
  @$pb.TagNumber(1)
  set displayName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDisplayName() => $_has(0);
  @$pb.TagNumber(1)
  void clearDisplayName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get deviceId => $_getSZ(1);
  @$pb.TagNumber(2)
  set deviceId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeviceId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeviceId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get hasAvatar => $_getBF(2);
  @$pb.TagNumber(3)
  set hasAvatar($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHasAvatar() => $_has(2);
  @$pb.TagNumber(3)
  void clearHasAvatar() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.List<$core.int> get avatarHash => $_getN(3);
  @$pb.TagNumber(4)
  set avatarHash($core.List<$core.int> value) => $_setBytes(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAvatarHash() => $_has(3);
  @$pb.TagNumber(4)
  void clearAvatarHash() => $_clearField(4);
}

class SetDisplayNameRequest extends $pb.GeneratedMessage {
  factory SetDisplayNameRequest({
    $core.String? name,
  }) {
    final result = SetDisplayNameRequest._();
    if (name != null) result.name = name;
    return result;
  }

  SetDisplayNameRequest._();

  factory SetDisplayNameRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDisplayNameRequest()..mergeFromBuffer(data, registry);
  factory SetDisplayNameRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDisplayNameRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetDisplayNameRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SetDisplayNameRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDisplayNameRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDisplayNameRequest copyWith(
          void Function(SetDisplayNameRequest) updates) =>
      super.copyWith((message) => updates(message as SetDisplayNameRequest))
          as SetDisplayNameRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetDisplayNameRequest() / SetDisplayNameRequest.new instead')
  static SetDisplayNameRequest create() => SetDisplayNameRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetDisplayNameRequest._();
  @$core.override
  SetDisplayNameRequest createEmptyInstance() => SetDisplayNameRequest._();
  @$core.pragma('dart2js:noInline')
  static SetDisplayNameRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetDisplayNameRequest>(
          SetDisplayNameRequest.$_createMessage);
  static SetDisplayNameRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);
}

class SetAvatarRequest extends $pb.GeneratedMessage {
  factory SetAvatarRequest({
    $core.String? path,
    $core.double? cropX,
    $core.double? cropY,
    $core.double? cropSize,
    $core.List<$core.int>? image,
  }) {
    final result = SetAvatarRequest._();
    if (path != null) result.path = path;
    if (cropX != null) result.cropX = cropX;
    if (cropY != null) result.cropY = cropY;
    if (cropSize != null) result.cropSize = cropSize;
    if (image != null) result.image = image;
    return result;
  }

  SetAvatarRequest._();

  factory SetAvatarRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAvatarRequest()..mergeFromBuffer(data, registry);
  factory SetAvatarRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAvatarRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetAvatarRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SetAvatarRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aD(2, _omitFieldNames ? '' : 'cropX')
    ..aD(3, _omitFieldNames ? '' : 'cropY')
    ..aD(4, _omitFieldNames ? '' : 'cropSize')
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'image', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAvatarRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAvatarRequest copyWith(void Function(SetAvatarRequest) updates) =>
      super.copyWith((message) => updates(message as SetAvatarRequest))
          as SetAvatarRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetAvatarRequest() / SetAvatarRequest.new instead')
  static SetAvatarRequest create() => SetAvatarRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetAvatarRequest._();
  @$core.override
  SetAvatarRequest createEmptyInstance() => SetAvatarRequest._();
  @$core.pragma('dart2js:noInline')
  static SetAvatarRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetAvatarRequest>(
          SetAvatarRequest.$_createMessage);
  static SetAvatarRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  /// 裁剪区域，按原图的比例（0 到 1）；都为 0 时取中间最大的正方形
  @$pb.TagNumber(2)
  $core.double get cropX => $_getN(1);
  @$pb.TagNumber(2)
  set cropX($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCropX() => $_has(1);
  @$pb.TagNumber(2)
  void clearCropX() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get cropY => $_getN(2);
  @$pb.TagNumber(3)
  set cropY($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCropY() => $_has(2);
  @$pb.TagNumber(3)
  void clearCropY() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get cropSize => $_getN(3);
  @$pb.TagNumber(4)
  set cropSize($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCropSize() => $_has(3);
  @$pb.TagNumber(4)
  void clearCropSize() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.int> get image => $_getN(4);
  @$pb.TagNumber(5)
  set image($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasImage() => $_has(4);
  @$pb.TagNumber(5)
  void clearImage() => $_clearField(5);
}

class GetAvatarRequest extends $pb.GeneratedMessage {
  factory GetAvatarRequest({
    $core.String? deviceId,
  }) {
    final result = GetAvatarRequest._();
    if (deviceId != null) result.deviceId = deviceId;
    return result;
  }

  GetAvatarRequest._();

  factory GetAvatarRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetAvatarRequest()..mergeFromBuffer(data, registry);
  factory GetAvatarRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetAvatarRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetAvatarRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: GetAvatarRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deviceId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetAvatarRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetAvatarRequest copyWith(void Function(GetAvatarRequest) updates) =>
      super.copyWith((message) => updates(message as GetAvatarRequest))
          as GetAvatarRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetAvatarRequest() / GetAvatarRequest.new instead')
  static GetAvatarRequest create() => GetAvatarRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetAvatarRequest._();
  @$core.override
  GetAvatarRequest createEmptyInstance() => GetAvatarRequest._();
  @$core.pragma('dart2js:noInline')
  static GetAvatarRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetAvatarRequest>(
          GetAvatarRequest.$_createMessage);
  static GetAvatarRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deviceId => $_getSZ(0);
  @$pb.TagNumber(1)
  set deviceId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceId() => $_clearField(1);
}

class Avatar extends $pb.GeneratedMessage {
  factory Avatar({
    $core.List<$core.int>? jpeg,
    $core.List<$core.int>? avatarHash,
  }) {
    final result = Avatar._();
    if (jpeg != null) result.jpeg = jpeg;
    if (avatarHash != null) result.avatarHash = avatarHash;
    return result;
  }

  Avatar._();

  factory Avatar.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Avatar()..mergeFromBuffer(data, registry);
  factory Avatar.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Avatar()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Avatar',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: Avatar.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'jpeg', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'avatarHash', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Avatar clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Avatar copyWith(void Function(Avatar) updates) =>
      super.copyWith((message) => updates(message as Avatar)) as Avatar;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Avatar() / Avatar.new instead')
  static Avatar create() => Avatar._();
  static $pb.GeneratedMessage $_createMessage() => Avatar._();
  @$core.override
  Avatar createEmptyInstance() => Avatar._();
  @$core.pragma('dart2js:noInline')
  static Avatar getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Avatar>(Avatar.$_createMessage);
  static Avatar? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get jpeg => $_getN(0);
  @$pb.TagNumber(1)
  set jpeg($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJpeg() => $_has(0);
  @$pb.TagNumber(1)
  void clearJpeg() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get avatarHash => $_getN(1);
  @$pb.TagNumber(2)
  set avatarHash($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAvatarHash() => $_has(1);
  @$pb.TagNumber(2)
  void clearAvatarHash() => $_clearField(2);
}

class FriendRef extends $pb.GeneratedMessage {
  factory FriendRef({
    $core.String? deviceId,
  }) {
    final result = FriendRef._();
    if (deviceId != null) result.deviceId = deviceId;
    return result;
  }

  FriendRef._();

  factory FriendRef.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FriendRef()..mergeFromBuffer(data, registry);
  factory FriendRef.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FriendRef()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FriendRef',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: FriendRef.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deviceId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FriendRef clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FriendRef copyWith(void Function(FriendRef) updates) =>
      super.copyWith((message) => updates(message as FriendRef)) as FriendRef;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FriendRef() / FriendRef.new instead')
  static FriendRef create() => FriendRef._();
  static $pb.GeneratedMessage $_createMessage() => FriendRef._();
  @$core.override
  FriendRef createEmptyInstance() => FriendRef._();
  @$core.pragma('dart2js:noInline')
  static FriendRef getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FriendRef>(FriendRef.$_createMessage);
  static FriendRef? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deviceId => $_getSZ(0);
  @$pb.TagNumber(1)
  set deviceId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceId() => $_clearField(1);
}

class SetFriendAutoAcceptRequest extends $pb.GeneratedMessage {
  factory SetFriendAutoAcceptRequest({
    $core.String? deviceId,
    $core.bool? autoAccept,
  }) {
    final result = SetFriendAutoAcceptRequest._();
    if (deviceId != null) result.deviceId = deviceId;
    if (autoAccept != null) result.autoAccept = autoAccept;
    return result;
  }

  SetFriendAutoAcceptRequest._();

  factory SetFriendAutoAcceptRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetFriendAutoAcceptRequest()..mergeFromBuffer(data, registry);
  factory SetFriendAutoAcceptRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetFriendAutoAcceptRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetFriendAutoAcceptRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SetFriendAutoAcceptRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deviceId')
    ..aOB(2, _omitFieldNames ? '' : 'autoAccept')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetFriendAutoAcceptRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetFriendAutoAcceptRequest copyWith(
          void Function(SetFriendAutoAcceptRequest) updates) =>
      super.copyWith(
              (message) => updates(message as SetFriendAutoAcceptRequest))
          as SetFriendAutoAcceptRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetFriendAutoAcceptRequest() / SetFriendAutoAcceptRequest.new instead')
  static SetFriendAutoAcceptRequest create() => SetFriendAutoAcceptRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SetFriendAutoAcceptRequest._();
  @$core.override
  SetFriendAutoAcceptRequest createEmptyInstance() =>
      SetFriendAutoAcceptRequest._();
  @$core.pragma('dart2js:noInline')
  static SetFriendAutoAcceptRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetFriendAutoAcceptRequest>(
          SetFriendAutoAcceptRequest.$_createMessage);
  static SetFriendAutoAcceptRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deviceId => $_getSZ(0);
  @$pb.TagNumber(1)
  set deviceId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get autoAccept => $_getBF(1);
  @$pb.TagNumber(2)
  set autoAccept($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAutoAccept() => $_has(1);
  @$pb.TagNumber(2)
  void clearAutoAccept() => $_clearField(2);
}

/// 好友就是对方的一台电脑
class Friend extends $pb.GeneratedMessage {
  factory Friend({
    $core.String? id,
    $core.String? displayName,
    $core.String? deviceName,
    $core.String? platform,
    $core.bool? online,
    ConnectionKind? connection,
    $core.bool? lanReachable,
    $core.bool? featuresKnown,
    $core.bool? receivesFiles,
    $core.bool? receiveDisabled,
    $core.String? appVersion,
    $core.bool? autoAccept,
    $fixnum.Int64? addedAtUnix,
    $fixnum.Int64? lastActivityUnix,
    $core.String? reachability,
    $core.bool? hasAvatar,
    $core.List<$core.int>? avatarHash,
    $core.String? fingerprint,
  }) {
    final result = Friend._();
    if (id != null) result.id = id;
    if (displayName != null) result.displayName = displayName;
    if (deviceName != null) result.deviceName = deviceName;
    if (platform != null) result.platform = platform;
    if (online != null) result.online = online;
    if (connection != null) result.connection = connection;
    if (lanReachable != null) result.lanReachable = lanReachable;
    if (featuresKnown != null) result.featuresKnown = featuresKnown;
    if (receivesFiles != null) result.receivesFiles = receivesFiles;
    if (receiveDisabled != null) result.receiveDisabled = receiveDisabled;
    if (appVersion != null) result.appVersion = appVersion;
    if (autoAccept != null) result.autoAccept = autoAccept;
    if (addedAtUnix != null) result.addedAtUnix = addedAtUnix;
    if (lastActivityUnix != null) result.lastActivityUnix = lastActivityUnix;
    if (reachability != null) result.reachability = reachability;
    if (hasAvatar != null) result.hasAvatar = hasAvatar;
    if (avatarHash != null) result.avatarHash = avatarHash;
    if (fingerprint != null) result.fingerprint = fingerprint;
    return result;
  }

  Friend._();

  factory Friend.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Friend()..mergeFromBuffer(data, registry);
  factory Friend.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Friend()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Friend',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: Friend.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'displayName')
    ..aOS(3, _omitFieldNames ? '' : 'deviceName')
    ..aOS(4, _omitFieldNames ? '' : 'platform')
    ..aOB(5, _omitFieldNames ? '' : 'online')
    ..aE<ConnectionKind>(6, _omitFieldNames ? '' : 'connection',
        enumValues: ConnectionKind.values)
    ..aOB(7, _omitFieldNames ? '' : 'lanReachable')
    ..aOB(8, _omitFieldNames ? '' : 'featuresKnown')
    ..aOB(9, _omitFieldNames ? '' : 'receivesFiles')
    ..aOB(10, _omitFieldNames ? '' : 'receiveDisabled')
    ..aOS(11, _omitFieldNames ? '' : 'appVersion')
    ..aOB(12, _omitFieldNames ? '' : 'autoAccept')
    ..aInt64(13, _omitFieldNames ? '' : 'addedAtUnix')
    ..aInt64(14, _omitFieldNames ? '' : 'lastActivityUnix')
    ..aOS(15, _omitFieldNames ? '' : 'reachability')
    ..aOB(16, _omitFieldNames ? '' : 'hasAvatar')
    ..a<$core.List<$core.int>>(
        17, _omitFieldNames ? '' : 'avatarHash', $pb.PbFieldType.OY)
    ..aOS(18, _omitFieldNames ? '' : 'fingerprint')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Friend clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Friend copyWith(void Function(Friend) updates) =>
      super.copyWith((message) => updates(message as Friend)) as Friend;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Friend() / Friend.new instead')
  static Friend create() => Friend._();
  static $pb.GeneratedMessage $_createMessage() => Friend._();
  @$core.override
  Friend createEmptyInstance() => Friend._();
  @$core.pragma('dart2js:noInline')
  static Friend getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Friend>(Friend.$_createMessage);
  static Friend? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get displayName => $_getSZ(1);
  @$pb.TagNumber(2)
  set displayName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDisplayName() => $_has(1);
  @$pb.TagNumber(2)
  void clearDisplayName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get deviceName => $_getSZ(2);
  @$pb.TagNumber(3)
  set deviceName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDeviceName() => $_has(2);
  @$pb.TagNumber(3)
  void clearDeviceName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get platform => $_getSZ(3);
  @$pb.TagNumber(4)
  set platform($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPlatform() => $_has(3);
  @$pb.TagNumber(4)
  void clearPlatform() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get online => $_getBF(4);
  @$pb.TagNumber(5)
  set online($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasOnline() => $_has(4);
  @$pb.TagNumber(5)
  void clearOnline() => $_clearField(5);

  @$pb.TagNumber(6)
  ConnectionKind get connection => $_getN(5);
  @$pb.TagNumber(6)
  set connection(ConnectionKind value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasConnection() => $_has(5);
  @$pb.TagNumber(6)
  void clearConnection() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get lanReachable => $_getBF(6);
  @$pb.TagNumber(7)
  set lanReachable($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasLanReachable() => $_has(6);
  @$pb.TagNumber(7)
  void clearLanReachable() => $_clearField(7);

  /// 与 Device 相同：已经知道对方支持哪些功能
  @$pb.TagNumber(8)
  $core.bool get featuresKnown => $_getBF(7);
  @$pb.TagNumber(8)
  set featuresKnown($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasFeaturesKnown() => $_has(7);
  @$pb.TagNumber(8)
  void clearFeaturesKnown() => $_clearField(8);

  /// 对方能接收好友发来的文件（声明了 send_files_ask_v1 且没有选「均不允许」）
  @$pb.TagNumber(9)
  $core.bool get receivesFiles => $_getBF(8);
  @$pb.TagNumber(9)
  set receivesFiles($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasReceivesFiles() => $_has(8);
  @$pb.TagNumber(9)
  void clearReceivesFiles() => $_clearField(9);

  /// 对方选了「均不允许」
  @$pb.TagNumber(10)
  $core.bool get receiveDisabled => $_getBF(9);
  @$pb.TagNumber(10)
  set receiveDisabled($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasReceiveDisabled() => $_has(9);
  @$pb.TagNumber(10)
  void clearReceiveDisabled() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get appVersion => $_getSZ(10);
  @$pb.TagNumber(11)
  set appVersion($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasAppVersion() => $_has(10);
  @$pb.TagNumber(11)
  void clearAppVersion() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.bool get autoAccept => $_getBF(11);
  @$pb.TagNumber(12)
  set autoAccept($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(12)
  $core.bool hasAutoAccept() => $_has(11);
  @$pb.TagNumber(12)
  void clearAutoAccept() => $_clearField(12);

  @$pb.TagNumber(13)
  $fixnum.Int64 get addedAtUnix => $_getI64(12);
  @$pb.TagNumber(13)
  set addedAtUnix($fixnum.Int64 value) => $_setInt64(12, value);
  @$pb.TagNumber(13)
  $core.bool hasAddedAtUnix() => $_has(12);
  @$pb.TagNumber(13)
  void clearAddedAtUnix() => $_clearField(13);

  @$pb.TagNumber(14)
  $fixnum.Int64 get lastActivityUnix => $_getI64(13);
  @$pb.TagNumber(14)
  set lastActivityUnix($fixnum.Int64 value) => $_setInt64(13, value);
  @$pb.TagNumber(14)
  $core.bool hasLastActivityUnix() => $_has(13);
  @$pb.TagNumber(14)
  void clearLastActivityUnix() => $_clearField(14);

  /// 连不上的原因，见 design/friends-send.md 第 9.2 节：
  /// ""（不用提示）、"self_no_service"（本机没开服务）、"peer_no_service"（对方没开服务）、
  /// "different_server"（两边用的不是同一台服务器）
  @$pb.TagNumber(15)
  $core.String get reachability => $_getSZ(14);
  @$pb.TagNumber(15)
  set reachability($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasReachability() => $_has(14);
  @$pb.TagNumber(15)
  void clearReachability() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.bool get hasAvatar => $_getBF(15);
  @$pb.TagNumber(16)
  set hasAvatar($core.bool value) => $_setBool(15, value);
  @$pb.TagNumber(16)
  $core.bool hasHasAvatar() => $_has(15);
  @$pb.TagNumber(16)
  void clearHasAvatar() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.List<$core.int> get avatarHash => $_getN(16);
  @$pb.TagNumber(17)
  set avatarHash($core.List<$core.int> value) => $_setBytes(16, value);
  @$pb.TagNumber(17)
  $core.bool hasAvatarHash() => $_has(16);
  @$pb.TagNumber(17)
  void clearAvatarHash() => $_clearField(17);

  @$pb.TagNumber(18)
  $core.String get fingerprint => $_getSZ(17);
  @$pb.TagNumber(18)
  set fingerprint($core.String value) => $_setString(17, value);
  @$pb.TagNumber(18)
  $core.bool hasFingerprint() => $_has(17);
  @$pb.TagNumber(18)
  void clearFingerprint() => $_clearField(18);
}

class ListFriendsResponse extends $pb.GeneratedMessage {
  factory ListFriendsResponse({
    $core.Iterable<Friend>? friends,
  }) {
    final result = ListFriendsResponse._();
    if (friends != null) result.friends.addAll(friends);
    return result;
  }

  ListFriendsResponse._();

  factory ListFriendsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendsResponse()..mergeFromBuffer(data, registry);
  factory ListFriendsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListFriendsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ListFriendsResponse.$_createMessage)
    ..pPM<Friend>(1, _omitFieldNames ? '' : 'friends',
        subBuilder: Friend.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendsResponse copyWith(void Function(ListFriendsResponse) updates) =>
      super.copyWith((message) => updates(message as ListFriendsResponse))
          as ListFriendsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListFriendsResponse() / ListFriendsResponse.new instead')
  static ListFriendsResponse create() => ListFriendsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListFriendsResponse._();
  @$core.override
  ListFriendsResponse createEmptyInstance() => ListFriendsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListFriendsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListFriendsResponse>(
          ListFriendsResponse.$_createMessage);
  static ListFriendsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Friend> get friends => $_getList(0);
}

/// 加好友时等待用户确认的对方信息
class FriendRequest extends $pb.GeneratedMessage {
  factory FriendRequest({
    $core.String? session,
    $core.String? deviceId,
    $core.String? displayName,
    $core.String? deviceName,
    $core.String? platform,
    $core.String? fingerprint,
    $core.String? selfFingerprint,
  }) {
    final result = FriendRequest._();
    if (session != null) result.session = session;
    if (deviceId != null) result.deviceId = deviceId;
    if (displayName != null) result.displayName = displayName;
    if (deviceName != null) result.deviceName = deviceName;
    if (platform != null) result.platform = platform;
    if (fingerprint != null) result.fingerprint = fingerprint;
    if (selfFingerprint != null) result.selfFingerprint = selfFingerprint;
    return result;
  }

  FriendRequest._();

  factory FriendRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FriendRequest()..mergeFromBuffer(data, registry);
  factory FriendRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FriendRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FriendRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: FriendRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'session')
    ..aOS(2, _omitFieldNames ? '' : 'deviceId')
    ..aOS(3, _omitFieldNames ? '' : 'displayName')
    ..aOS(4, _omitFieldNames ? '' : 'deviceName')
    ..aOS(5, _omitFieldNames ? '' : 'platform')
    ..aOS(6, _omitFieldNames ? '' : 'fingerprint')
    ..aOS(7, _omitFieldNames ? '' : 'selfFingerprint')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FriendRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FriendRequest copyWith(void Function(FriendRequest) updates) =>
      super.copyWith((message) => updates(message as FriendRequest))
          as FriendRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FriendRequest() / FriendRequest.new instead')
  static FriendRequest create() => FriendRequest._();
  static $pb.GeneratedMessage $_createMessage() => FriendRequest._();
  @$core.override
  FriendRequest createEmptyInstance() => FriendRequest._();
  @$core.pragma('dart2js:noInline')
  static FriendRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FriendRequest>(
          FriendRequest.$_createMessage);
  static FriendRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get session => $_getSZ(0);
  @$pb.TagNumber(1)
  set session($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSession() => $_has(0);
  @$pb.TagNumber(1)
  void clearSession() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get deviceId => $_getSZ(1);
  @$pb.TagNumber(2)
  set deviceId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeviceId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeviceId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get displayName => $_getSZ(2);
  @$pb.TagNumber(3)
  set displayName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDisplayName() => $_has(2);
  @$pb.TagNumber(3)
  void clearDisplayName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get deviceName => $_getSZ(3);
  @$pb.TagNumber(4)
  set deviceName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDeviceName() => $_has(3);
  @$pb.TagNumber(4)
  void clearDeviceName() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get platform => $_getSZ(4);
  @$pb.TagNumber(5)
  set platform($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPlatform() => $_has(4);
  @$pb.TagNumber(5)
  void clearPlatform() => $_clearField(5);

  /// 两边的安全指纹，面对面时可以核对
  @$pb.TagNumber(6)
  $core.String get fingerprint => $_getSZ(5);
  @$pb.TagNumber(6)
  set fingerprint($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasFingerprint() => $_has(5);
  @$pb.TagNumber(6)
  void clearFingerprint() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get selfFingerprint => $_getSZ(6);
  @$pb.TagNumber(7)
  set selfFingerprint($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSelfFingerprint() => $_has(6);
  @$pb.TagNumber(7)
  void clearSelfFingerprint() => $_clearField(7);
}

/// 附近开着「所有人」的陌生设备
class Stranger extends $pb.GeneratedMessage {
  factory Stranger({
    $core.String? id,
    $core.String? displayName,
    $core.String? deviceName,
    $core.String? platform,
    $core.bool? receivesFiles,
  }) {
    final result = Stranger._();
    if (id != null) result.id = id;
    if (displayName != null) result.displayName = displayName;
    if (deviceName != null) result.deviceName = deviceName;
    if (platform != null) result.platform = platform;
    if (receivesFiles != null) result.receivesFiles = receivesFiles;
    return result;
  }

  Stranger._();

  factory Stranger.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Stranger()..mergeFromBuffer(data, registry);
  factory Stranger.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Stranger()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Stranger',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: Stranger.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'displayName')
    ..aOS(3, _omitFieldNames ? '' : 'deviceName')
    ..aOS(4, _omitFieldNames ? '' : 'platform')
    ..aOB(5, _omitFieldNames ? '' : 'receivesFiles')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Stranger clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Stranger copyWith(void Function(Stranger) updates) =>
      super.copyWith((message) => updates(message as Stranger)) as Stranger;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Stranger() / Stranger.new instead')
  static Stranger create() => Stranger._();
  static $pb.GeneratedMessage $_createMessage() => Stranger._();
  @$core.override
  Stranger createEmptyInstance() => Stranger._();
  @$core.pragma('dart2js:noInline')
  static Stranger getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Stranger>(Stranger.$_createMessage);
  static Stranger? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get displayName => $_getSZ(1);
  @$pb.TagNumber(2)
  set displayName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDisplayName() => $_has(1);
  @$pb.TagNumber(2)
  void clearDisplayName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get deviceName => $_getSZ(2);
  @$pb.TagNumber(3)
  set deviceName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDeviceName() => $_has(2);
  @$pb.TagNumber(3)
  void clearDeviceName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get platform => $_getSZ(3);
  @$pb.TagNumber(4)
  set platform($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPlatform() => $_has(3);
  @$pb.TagNumber(4)
  void clearPlatform() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get receivesFiles => $_getBF(4);
  @$pb.TagNumber(5)
  set receivesFiles($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasReceivesFiles() => $_has(4);
  @$pb.TagNumber(5)
  void clearReceivesFiles() => $_clearField(5);
}

class Strangers extends $pb.GeneratedMessage {
  factory Strangers({
    $core.Iterable<Stranger>? strangers,
  }) {
    final result = Strangers._();
    if (strangers != null) result.strangers.addAll(strangers);
    return result;
  }

  Strangers._();

  factory Strangers.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Strangers()..mergeFromBuffer(data, registry);
  factory Strangers.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Strangers()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Strangers',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: Strangers.$_createMessage)
    ..pPM<Stranger>(1, _omitFieldNames ? '' : 'strangers',
        subBuilder: Stranger.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Strangers clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Strangers copyWith(void Function(Strangers) updates) =>
      super.copyWith((message) => updates(message as Strangers)) as Strangers;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Strangers() / Strangers.new instead')
  static Strangers create() => Strangers._();
  static $pb.GeneratedMessage $_createMessage() => Strangers._();
  @$core.override
  Strangers createEmptyInstance() => Strangers._();
  @$core.pragma('dart2js:noInline')
  static Strangers getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Strangers>(Strangers.$_createMessage);
  static Strangers? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Stranger> get strangers => $_getList(0);
}

class PasteFilesResponse extends $pb.GeneratedMessage {
  factory PasteFilesResponse({
    $core.Iterable<$core.String>? paths,
    $core.bool? image,
  }) {
    final result = PasteFilesResponse._();
    if (paths != null) result.paths.addAll(paths);
    if (image != null) result.image = image;
    return result;
  }

  PasteFilesResponse._();

  factory PasteFilesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PasteFilesResponse()..mergeFromBuffer(data, registry);
  factory PasteFilesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PasteFilesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PasteFilesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: PasteFilesResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'paths')
    ..aOB(2, _omitFieldNames ? '' : 'image')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PasteFilesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PasteFilesResponse copyWith(void Function(PasteFilesResponse) updates) =>
      super.copyWith((message) => updates(message as PasteFilesResponse))
          as PasteFilesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PasteFilesResponse() / PasteFilesResponse.new instead')
  static PasteFilesResponse create() => PasteFilesResponse._();
  static $pb.GeneratedMessage $_createMessage() => PasteFilesResponse._();
  @$core.override
  PasteFilesResponse createEmptyInstance() => PasteFilesResponse._();
  @$core.pragma('dart2js:noInline')
  static PasteFilesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PasteFilesResponse>(
          PasteFilesResponse.$_createMessage);
  static PasteFilesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get paths => $_getList(0);

  @$pb.TagNumber(2)
  $core.bool get image => $_getBF(1);
  @$pb.TagNumber(2)
  set image($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasImage() => $_has(1);
  @$pb.TagNumber(2)
  void clearImage() => $_clearField(2);
}

class NotificationStatus extends $pb.GeneratedMessage {
  factory NotificationStatus({
    $core.bool? supported,
    $core.bool? actionsSupported,
    $core.String? permission,
  }) {
    final result = NotificationStatus._();
    if (supported != null) result.supported = supported;
    if (actionsSupported != null) result.actionsSupported = actionsSupported;
    if (permission != null) result.permission = permission;
    return result;
  }

  NotificationStatus._();

  factory NotificationStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NotificationStatus()..mergeFromBuffer(data, registry);
  factory NotificationStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NotificationStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NotificationStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: NotificationStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'supported')
    ..aOB(2, _omitFieldNames ? '' : 'actionsSupported')
    ..aOS(3, _omitFieldNames ? '' : 'permission')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotificationStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotificationStatus copyWith(void Function(NotificationStatus) updates) =>
      super.copyWith((message) => updates(message as NotificationStatus))
          as NotificationStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NotificationStatus() / NotificationStatus.new instead')
  static NotificationStatus create() => NotificationStatus._();
  static $pb.GeneratedMessage $_createMessage() => NotificationStatus._();
  @$core.override
  NotificationStatus createEmptyInstance() => NotificationStatus._();
  @$core.pragma('dart2js:noInline')
  static NotificationStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NotificationStatus>(
          NotificationStatus.$_createMessage);
  static NotificationStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get supported => $_getBF(0);
  @$pb.TagNumber(1)
  set supported($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSupported() => $_has(0);
  @$pb.TagNumber(1)
  void clearSupported() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get actionsSupported => $_getBF(1);
  @$pb.TagNumber(2)
  set actionsSupported($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasActionsSupported() => $_has(1);
  @$pb.TagNumber(2)
  void clearActionsSupported() => $_clearField(2);

  /// unknown, not_requested, allowed, denied, unavailable
  @$pb.TagNumber(3)
  $core.String get permission => $_getSZ(2);
  @$pb.TagNumber(3)
  set permission($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPermission() => $_has(2);
  @$pb.TagNumber(3)
  void clearPermission() => $_clearField(3);
}

class NotificationAction extends $pb.GeneratedMessage {
  factory NotificationAction({
    $core.String? clipId,
    $core.String? action,
  }) {
    final result = NotificationAction._();
    if (clipId != null) result.clipId = clipId;
    if (action != null) result.action = action;
    return result;
  }

  NotificationAction._();

  factory NotificationAction.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NotificationAction()..mergeFromBuffer(data, registry);
  factory NotificationAction.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NotificationAction()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NotificationAction',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: NotificationAction.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'clipId')
    ..aOS(2, _omitFieldNames ? '' : 'action')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotificationAction clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotificationAction copyWith(void Function(NotificationAction) updates) =>
      super.copyWith((message) => updates(message as NotificationAction))
          as NotificationAction;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NotificationAction() / NotificationAction.new instead')
  static NotificationAction create() => NotificationAction._();
  static $pb.GeneratedMessage $_createMessage() => NotificationAction._();
  @$core.override
  NotificationAction createEmptyInstance() => NotificationAction._();
  @$core.pragma('dart2js:noInline')
  static NotificationAction getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NotificationAction>(
          NotificationAction.$_createMessage);
  static NotificationAction? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get clipId => $_getSZ(0);
  @$pb.TagNumber(1)
  set clipId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClipId() => $_has(0);
  @$pb.TagNumber(1)
  void clearClipId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get action => $_getSZ(1);
  @$pb.TagNumber(2)
  set action($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAction() => $_has(1);
  @$pb.TagNumber(2)
  void clearAction() => $_clearField(2);
}

/// READY still means downloaded, not necessarily the current system clipboard.
class ClipboardWriteResult extends $pb.GeneratedMessage {
  factory ClipboardWriteResult({
    $core.String? clipId,
    ClipboardWriteOutcome? outcome,
    $core.String? error,
  }) {
    final result = ClipboardWriteResult._();
    if (clipId != null) result.clipId = clipId;
    if (outcome != null) result.outcome = outcome;
    if (error != null) result.error = error;
    return result;
  }

  ClipboardWriteResult._();

  factory ClipboardWriteResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClipboardWriteResult()..mergeFromBuffer(data, registry);
  factory ClipboardWriteResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClipboardWriteResult()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClipboardWriteResult',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ClipboardWriteResult.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'clipId')
    ..aE<ClipboardWriteOutcome>(2, _omitFieldNames ? '' : 'outcome',
        enumValues: ClipboardWriteOutcome.values)
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClipboardWriteResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClipboardWriteResult copyWith(void Function(ClipboardWriteResult) updates) =>
      super.copyWith((message) => updates(message as ClipboardWriteResult))
          as ClipboardWriteResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ClipboardWriteResult() / ClipboardWriteResult.new instead')
  static ClipboardWriteResult create() => ClipboardWriteResult._();
  static $pb.GeneratedMessage $_createMessage() => ClipboardWriteResult._();
  @$core.override
  ClipboardWriteResult createEmptyInstance() => ClipboardWriteResult._();
  @$core.pragma('dart2js:noInline')
  static ClipboardWriteResult getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClipboardWriteResult>(
          ClipboardWriteResult.$_createMessage);
  static ClipboardWriteResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get clipId => $_getSZ(0);
  @$pb.TagNumber(1)
  set clipId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClipId() => $_has(0);
  @$pb.TagNumber(1)
  void clearClipId() => $_clearField(1);

  @$pb.TagNumber(2)
  ClipboardWriteOutcome get outcome => $_getN(1);
  @$pb.TagNumber(2)
  set outcome(ClipboardWriteOutcome value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasOutcome() => $_has(1);
  @$pb.TagNumber(2)
  void clearOutcome() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class ListHistoryRequest extends $pb.GeneratedMessage {
  factory ListHistoryRequest({
    $core.int? limit,
    $fixnum.Int64? beforeUnix,
    ClipKind? kindFilter,
    $core.String? query,
    $core.bool? favorites,
    $core.bool? linksOnly,
  }) {
    final result = ListHistoryRequest._();
    if (limit != null) result.limit = limit;
    if (beforeUnix != null) result.beforeUnix = beforeUnix;
    if (kindFilter != null) result.kindFilter = kindFilter;
    if (query != null) result.query = query;
    if (favorites != null) result.favorites = favorites;
    if (linksOnly != null) result.linksOnly = linksOnly;
    return result;
  }

  ListHistoryRequest._();

  factory ListHistoryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListHistoryRequest()..mergeFromBuffer(data, registry);
  factory ListHistoryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListHistoryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListHistoryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ListHistoryRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'limit')
    ..aInt64(2, _omitFieldNames ? '' : 'beforeUnix')
    ..aE<ClipKind>(3, _omitFieldNames ? '' : 'kindFilter',
        enumValues: ClipKind.values)
    ..aOS(4, _omitFieldNames ? '' : 'query')
    ..aOB(5, _omitFieldNames ? '' : 'favorites')
    ..aOB(6, _omitFieldNames ? '' : 'linksOnly')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListHistoryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListHistoryRequest copyWith(void Function(ListHistoryRequest) updates) =>
      super.copyWith((message) => updates(message as ListHistoryRequest))
          as ListHistoryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListHistoryRequest() / ListHistoryRequest.new instead')
  static ListHistoryRequest create() => ListHistoryRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListHistoryRequest._();
  @$core.override
  ListHistoryRequest createEmptyInstance() => ListHistoryRequest._();
  @$core.pragma('dart2js:noInline')
  static ListHistoryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListHistoryRequest>(
          ListHistoryRequest.$_createMessage);
  static ListHistoryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get limit => $_getIZ(0);
  @$pb.TagNumber(1)
  set limit($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLimit() => $_has(0);
  @$pb.TagNumber(1)
  void clearLimit() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get beforeUnix => $_getI64(1);
  @$pb.TagNumber(2)
  set beforeUnix($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBeforeUnix() => $_has(1);
  @$pb.TagNumber(2)
  void clearBeforeUnix() => $_clearField(2);

  /// UNSPECIFIED 表示不过滤。TEXT 是界面上的「文字」：纯文本与网页格式，不含链接
  @$pb.TagNumber(3)
  ClipKind get kindFilter => $_getN(2);
  @$pb.TagNumber(3)
  set kindFilter(ClipKind value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasKindFilter() => $_has(2);
  @$pb.TagNumber(3)
  void clearKindFilter() => $_clearField(3);

  /// 搜索词：非空时只返回文字内容或文件名包含它的记录（不分大小写），按时间倒序，
  /// 忽略 before_unix。匹配处不在预览片段里的文字记录，text_preview 换成匹配处前后的一段。
  @$pb.TagNumber(4)
  $core.String get query => $_getSZ(3);
  @$pb.TagNumber(4)
  set query($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasQuery() => $_has(3);
  @$pb.TagNumber(4)
  void clearQuery() => $_clearField(4);

  /// true 时只返回收藏，按收藏时间倒序，忽略 before_unix；false 时只返回复制记录
  @$pb.TagNumber(5)
  $core.bool get favorites => $_getBF(4);
  @$pb.TagNumber(5)
  set favorites($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFavorites() => $_has(4);
  @$pb.TagNumber(5)
  void clearFavorites() => $_clearField(5);

  /// 只返回链接（is_link）
  @$pb.TagNumber(6)
  $core.bool get linksOnly => $_getBF(5);
  @$pb.TagNumber(6)
  set linksOnly($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLinksOnly() => $_has(5);
  @$pb.TagNumber(6)
  void clearLinksOnly() => $_clearField(6);
}

class ListHistoryResponse extends $pb.GeneratedMessage {
  factory ListHistoryResponse({
    $core.Iterable<ClipRecord>? records,
    $core.bool? searched,
  }) {
    final result = ListHistoryResponse._();
    if (records != null) result.records.addAll(records);
    if (searched != null) result.searched = searched;
    return result;
  }

  ListHistoryResponse._();

  factory ListHistoryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListHistoryResponse()..mergeFromBuffer(data, registry);
  factory ListHistoryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListHistoryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListHistoryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ListHistoryResponse.$_createMessage)
    ..pPM<ClipRecord>(1, _omitFieldNames ? '' : 'records',
        subBuilder: ClipRecord.$_createMessage)
    ..aOB(2, _omitFieldNames ? '' : 'searched')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListHistoryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListHistoryResponse copyWith(void Function(ListHistoryResponse) updates) =>
      super.copyWith((message) => updates(message as ListHistoryResponse))
          as ListHistoryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListHistoryResponse() / ListHistoryResponse.new instead')
  static ListHistoryResponse create() => ListHistoryResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListHistoryResponse._();
  @$core.override
  ListHistoryResponse createEmptyInstance() => ListHistoryResponse._();
  @$core.pragma('dart2js:noInline')
  static ListHistoryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListHistoryResponse>(
          ListHistoryResponse.$_createMessage);
  static ListHistoryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ClipRecord> get records => $_getList(0);

  /// 按 query 搜索过。旧版后台服务不认识 query，会照常返回全部记录，界面据此识别
  @$pb.TagNumber(2)
  $core.bool get searched => $_getBF(1);
  @$pb.TagNumber(2)
  set searched($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSearched() => $_has(1);
  @$pb.TagNumber(2)
  void clearSearched() => $_clearField(2);
}

class DeleteHistoryRequest extends $pb.GeneratedMessage {
  factory DeleteHistoryRequest({
    $core.Iterable<$core.String>? ids,
    $core.bool? all,
  }) {
    final result = DeleteHistoryRequest._();
    if (ids != null) result.ids.addAll(ids);
    if (all != null) result.all = all;
    return result;
  }

  DeleteHistoryRequest._();

  factory DeleteHistoryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteHistoryRequest()..mergeFromBuffer(data, registry);
  factory DeleteHistoryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteHistoryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteHistoryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: DeleteHistoryRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'ids')
    ..aOB(2, _omitFieldNames ? '' : 'all')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteHistoryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteHistoryRequest copyWith(void Function(DeleteHistoryRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteHistoryRequest))
          as DeleteHistoryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteHistoryRequest() / DeleteHistoryRequest.new instead')
  static DeleteHistoryRequest create() => DeleteHistoryRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteHistoryRequest._();
  @$core.override
  DeleteHistoryRequest createEmptyInstance() => DeleteHistoryRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteHistoryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteHistoryRequest>(
          DeleteHistoryRequest.$_createMessage);
  static DeleteHistoryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get ids => $_getList(0);

  @$pb.TagNumber(2)
  $core.bool get all => $_getBF(1);
  @$pb.TagNumber(2)
  set all($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAll() => $_has(1);
  @$pb.TagNumber(2)
  void clearAll() => $_clearField(2);
}

class FetchRequest extends $pb.GeneratedMessage {
  factory FetchRequest({
    $core.String? clipId,
    $core.bool? preserveClipboard,
  }) {
    final result = FetchRequest._();
    if (clipId != null) result.clipId = clipId;
    if (preserveClipboard != null) result.preserveClipboard = preserveClipboard;
    return result;
  }

  FetchRequest._();

  factory FetchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchRequest()..mergeFromBuffer(data, registry);
  factory FetchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: FetchRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'clipId')
    ..aOB(2, _omitFieldNames ? '' : 'preserveClipboard')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchRequest copyWith(void Function(FetchRequest) updates) =>
      super.copyWith((message) => updates(message as FetchRequest))
          as FetchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FetchRequest() / FetchRequest.new instead')
  static FetchRequest create() => FetchRequest._();
  static $pb.GeneratedMessage $_createMessage() => FetchRequest._();
  @$core.override
  FetchRequest createEmptyInstance() => FetchRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FetchRequest>(
          FetchRequest.$_createMessage);
  static FetchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get clipId => $_getSZ(0);
  @$pb.TagNumber(1)
  set clipId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClipId() => $_has(0);
  @$pb.TagNumber(1)
  void clearClipId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get preserveClipboard => $_getBF(1);
  @$pb.TagNumber(2)
  set preserveClipboard($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPreserveClipboard() => $_has(1);
  @$pb.TagNumber(2)
  void clearPreserveClipboard() => $_clearField(2);
}

class ApplyToClipboardRequest extends $pb.GeneratedMessage {
  factory ApplyToClipboardRequest({
    $core.String? clipId,
    $core.bool? plainText,
  }) {
    final result = ApplyToClipboardRequest._();
    if (clipId != null) result.clipId = clipId;
    if (plainText != null) result.plainText = plainText;
    return result;
  }

  ApplyToClipboardRequest._();

  factory ApplyToClipboardRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyToClipboardRequest()..mergeFromBuffer(data, registry);
  factory ApplyToClipboardRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyToClipboardRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ApplyToClipboardRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ApplyToClipboardRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'clipId')
    ..aOB(2, _omitFieldNames ? '' : 'plainText')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyToClipboardRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyToClipboardRequest copyWith(
          void Function(ApplyToClipboardRequest) updates) =>
      super.copyWith((message) => updates(message as ApplyToClipboardRequest))
          as ApplyToClipboardRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ApplyToClipboardRequest() / ApplyToClipboardRequest.new instead')
  static ApplyToClipboardRequest create() => ApplyToClipboardRequest._();
  static $pb.GeneratedMessage $_createMessage() => ApplyToClipboardRequest._();
  @$core.override
  ApplyToClipboardRequest createEmptyInstance() => ApplyToClipboardRequest._();
  @$core.pragma('dart2js:noInline')
  static ApplyToClipboardRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ApplyToClipboardRequest>(
          ApplyToClipboardRequest.$_createMessage);
  static ApplyToClipboardRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get clipId => $_getSZ(0);
  @$pb.TagNumber(1)
  set clipId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClipId() => $_has(0);
  @$pb.TagNumber(1)
  void clearClipId() => $_clearField(1);

  /// 只写纯文本，去掉网页格式（快捷窗口里按 ⇧回车）
  @$pb.TagNumber(2)
  $core.bool get plainText => $_getBF(1);
  @$pb.TagNumber(2)
  set plainText($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPlainText() => $_has(1);
  @$pb.TagNumber(2)
  void clearPlainText() => $_clearField(2);
}

class SetFavoriteRequest extends $pb.GeneratedMessage {
  factory SetFavoriteRequest({
    $core.String? clipId,
    $core.bool? favorite,
  }) {
    final result = SetFavoriteRequest._();
    if (clipId != null) result.clipId = clipId;
    if (favorite != null) result.favorite = favorite;
    return result;
  }

  SetFavoriteRequest._();

  factory SetFavoriteRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetFavoriteRequest()..mergeFromBuffer(data, registry);
  factory SetFavoriteRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetFavoriteRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetFavoriteRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SetFavoriteRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'clipId')
    ..aOB(2, _omitFieldNames ? '' : 'favorite')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetFavoriteRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetFavoriteRequest copyWith(void Function(SetFavoriteRequest) updates) =>
      super.copyWith((message) => updates(message as SetFavoriteRequest))
          as SetFavoriteRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetFavoriteRequest() / SetFavoriteRequest.new instead')
  static SetFavoriteRequest create() => SetFavoriteRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetFavoriteRequest._();
  @$core.override
  SetFavoriteRequest createEmptyInstance() => SetFavoriteRequest._();
  @$core.pragma('dart2js:noInline')
  static SetFavoriteRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetFavoriteRequest>(
          SetFavoriteRequest.$_createMessage);
  static SetFavoriteRequest? _defaultInstance;

  /// 收藏时传复制记录的 ID；取消收藏时传收藏的 ID 或原记录的 ID 都可以
  @$pb.TagNumber(1)
  $core.String get clipId => $_getSZ(0);
  @$pb.TagNumber(1)
  set clipId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClipId() => $_has(0);
  @$pb.TagNumber(1)
  void clearClipId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get favorite => $_getBF(1);
  @$pb.TagNumber(2)
  set favorite($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFavorite() => $_has(1);
  @$pb.TagNumber(2)
  void clearFavorite() => $_clearField(2);
}

class SetAliasRequest extends $pb.GeneratedMessage {
  factory SetAliasRequest({
    $core.String? clipId,
    $core.String? alias,
  }) {
    final result = SetAliasRequest._();
    if (clipId != null) result.clipId = clipId;
    if (alias != null) result.alias = alias;
    return result;
  }

  SetAliasRequest._();

  factory SetAliasRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAliasRequest()..mergeFromBuffer(data, registry);
  factory SetAliasRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAliasRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetAliasRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SetAliasRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'clipId')
    ..aOS(2, _omitFieldNames ? '' : 'alias')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAliasRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAliasRequest copyWith(void Function(SetAliasRequest) updates) =>
      super.copyWith((message) => updates(message as SetAliasRequest))
          as SetAliasRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetAliasRequest() / SetAliasRequest.new instead')
  static SetAliasRequest create() => SetAliasRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetAliasRequest._();
  @$core.override
  SetAliasRequest createEmptyInstance() => SetAliasRequest._();
  @$core.pragma('dart2js:noInline')
  static SetAliasRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetAliasRequest>(
          SetAliasRequest.$_createMessage);
  static SetAliasRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get clipId => $_getSZ(0);
  @$pb.TagNumber(1)
  set clipId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClipId() => $_has(0);
  @$pb.TagNumber(1)
  void clearClipId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get alias => $_getSZ(1);
  @$pb.TagNumber(2)
  set alias($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAlias() => $_has(1);
  @$pb.TagNumber(2)
  void clearAlias() => $_clearField(2);
}

class GetClipDetailRequest extends $pb.GeneratedMessage {
  factory GetClipDetailRequest({
    $core.String? clipId,
    $core.int? textOffset,
    $core.int? textLimit,
    $core.bool? includeHtml,
  }) {
    final result = GetClipDetailRequest._();
    if (clipId != null) result.clipId = clipId;
    if (textOffset != null) result.textOffset = textOffset;
    if (textLimit != null) result.textLimit = textLimit;
    if (includeHtml != null) result.includeHtml = includeHtml;
    return result;
  }

  GetClipDetailRequest._();

  factory GetClipDetailRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetClipDetailRequest()..mergeFromBuffer(data, registry);
  factory GetClipDetailRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetClipDetailRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetClipDetailRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: GetClipDetailRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'clipId')
    ..aI(2, _omitFieldNames ? '' : 'textOffset')
    ..aI(3, _omitFieldNames ? '' : 'textLimit')
    ..aOB(4, _omitFieldNames ? '' : 'includeHtml')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetClipDetailRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetClipDetailRequest copyWith(void Function(GetClipDetailRequest) updates) =>
      super.copyWith((message) => updates(message as GetClipDetailRequest))
          as GetClipDetailRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetClipDetailRequest() / GetClipDetailRequest.new instead')
  static GetClipDetailRequest create() => GetClipDetailRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetClipDetailRequest._();
  @$core.override
  GetClipDetailRequest createEmptyInstance() => GetClipDetailRequest._();
  @$core.pragma('dart2js:noInline')
  static GetClipDetailRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetClipDetailRequest>(
          GetClipDetailRequest.$_createMessage);
  static GetClipDetailRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get clipId => $_getSZ(0);
  @$pb.TagNumber(1)
  set clipId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClipId() => $_has(0);
  @$pb.TagNumber(1)
  void clearClipId() => $_clearField(1);

  /// 文本分页读取（按 rune 计数）：0 表示沿用默认上限（兼容旧版 4000）。
  /// 内容查看器首次传较大值（如 65536），超长文本按 offset 续拉
  @$pb.TagNumber(2)
  $core.int get textOffset => $_getIZ(1);
  @$pb.TagNumber(2)
  set textOffset($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTextOffset() => $_has(1);
  @$pb.TagNumber(2)
  void clearTextOffset() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get textLimit => $_getIZ(2);
  @$pb.TagNumber(3)
  set textLimit($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTextLimit() => $_has(2);
  @$pb.TagNumber(3)
  void clearTextLimit() => $_clearField(3);

  /// 为 true 且记录为 CLIP_KIND_HTML 时，返回 html 原文片段
  @$pb.TagNumber(4)
  $core.bool get includeHtml => $_getBF(3);
  @$pb.TagNumber(4)
  set includeHtml($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIncludeHtml() => $_has(3);
  @$pb.TagNumber(4)
  void clearIncludeHtml() => $_clearField(4);
}

class ImageMeta extends $pb.GeneratedMessage {
  factory ImageMeta({
    $core.int? width,
    $core.int? height,
    $core.String? format,
  }) {
    final result = ImageMeta._();
    if (width != null) result.width = width;
    if (height != null) result.height = height;
    if (format != null) result.format = format;
    return result;
  }

  ImageMeta._();

  factory ImageMeta.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImageMeta()..mergeFromBuffer(data, registry);
  factory ImageMeta.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImageMeta()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImageMeta',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ImageMeta.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'width')
    ..aI(2, _omitFieldNames ? '' : 'height')
    ..aOS(3, _omitFieldNames ? '' : 'format')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImageMeta clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImageMeta copyWith(void Function(ImageMeta) updates) =>
      super.copyWith((message) => updates(message as ImageMeta)) as ImageMeta;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ImageMeta() / ImageMeta.new instead')
  static ImageMeta create() => ImageMeta._();
  static $pb.GeneratedMessage $_createMessage() => ImageMeta._();
  @$core.override
  ImageMeta createEmptyInstance() => ImageMeta._();
  @$core.pragma('dart2js:noInline')
  static ImageMeta getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImageMeta>(ImageMeta.$_createMessage);
  static ImageMeta? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get width => $_getIZ(0);
  @$pb.TagNumber(1)
  set width($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWidth() => $_has(0);
  @$pb.TagNumber(1)
  void clearWidth() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get height => $_getIZ(1);
  @$pb.TagNumber(2)
  set height($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHeight() => $_has(1);
  @$pb.TagNumber(2)
  void clearHeight() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get format => $_getSZ(2);
  @$pb.TagNumber(3)
  set format($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFormat() => $_has(2);
  @$pb.TagNumber(3)
  void clearFormat() => $_clearField(3);
}

class LocalFileEntry extends $pb.GeneratedMessage {
  factory LocalFileEntry({
    $core.String? name,
    $core.String? relativePath,
    $core.String? localPath,
    $fixnum.Int64? size,
    $core.bool? isDir,
    FilePreviewKind? previewKind,
    $core.int? imageIndex,
    $core.String? mimeType,
  }) {
    final result = LocalFileEntry._();
    if (name != null) result.name = name;
    if (relativePath != null) result.relativePath = relativePath;
    if (localPath != null) result.localPath = localPath;
    if (size != null) result.size = size;
    if (isDir != null) result.isDir = isDir;
    if (previewKind != null) result.previewKind = previewKind;
    if (imageIndex != null) result.imageIndex = imageIndex;
    if (mimeType != null) result.mimeType = mimeType;
    return result;
  }

  LocalFileEntry._();

  factory LocalFileEntry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LocalFileEntry()..mergeFromBuffer(data, registry);
  factory LocalFileEntry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LocalFileEntry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LocalFileEntry',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: LocalFileEntry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'relativePath')
    ..aOS(3, _omitFieldNames ? '' : 'localPath')
    ..aInt64(4, _omitFieldNames ? '' : 'size')
    ..aOB(5, _omitFieldNames ? '' : 'isDir')
    ..aE<FilePreviewKind>(6, _omitFieldNames ? '' : 'previewKind',
        enumValues: FilePreviewKind.values)
    ..aI(7, _omitFieldNames ? '' : 'imageIndex')
    ..aOS(8, _omitFieldNames ? '' : 'mimeType')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LocalFileEntry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LocalFileEntry copyWith(void Function(LocalFileEntry) updates) =>
      super.copyWith((message) => updates(message as LocalFileEntry))
          as LocalFileEntry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LocalFileEntry() / LocalFileEntry.new instead')
  static LocalFileEntry create() => LocalFileEntry._();
  static $pb.GeneratedMessage $_createMessage() => LocalFileEntry._();
  @$core.override
  LocalFileEntry createEmptyInstance() => LocalFileEntry._();
  @$core.pragma('dart2js:noInline')
  static LocalFileEntry getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LocalFileEntry>(
          LocalFileEntry.$_createMessage);
  static LocalFileEntry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get relativePath => $_getSZ(1);
  @$pb.TagNumber(2)
  set relativePath($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRelativePath() => $_has(1);
  @$pb.TagNumber(2)
  void clearRelativePath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get localPath => $_getSZ(2);
  @$pb.TagNumber(3)
  set localPath($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLocalPath() => $_has(2);
  @$pb.TagNumber(3)
  void clearLocalPath() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get size => $_getI64(3);
  @$pb.TagNumber(4)
  set size($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSize() => $_has(3);
  @$pb.TagNumber(4)
  void clearSize() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get isDir => $_getBF(4);
  @$pb.TagNumber(5)
  set isDir($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIsDir() => $_has(4);
  @$pb.TagNumber(5)
  void clearIsDir() => $_clearField(5);

  @$pb.TagNumber(6)
  FilePreviewKind get previewKind => $_getN(5);
  @$pb.TagNumber(6)
  set previewKind(FilePreviewKind value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasPreviewKind() => $_has(5);
  @$pb.TagNumber(6)
  void clearPreviewKind() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get imageIndex => $_getIZ(6);
  @$pb.TagNumber(7)
  set imageIndex($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasImageIndex() => $_has(6);
  @$pb.TagNumber(7)
  void clearImageIndex() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get mimeType => $_getSZ(7);
  @$pb.TagNumber(8)
  set mimeType($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasMimeType() => $_has(7);
  @$pb.TagNumber(8)
  void clearMimeType() => $_clearField(8);
}

class ClipDetail extends $pb.GeneratedMessage {
  factory ClipDetail({
    $core.String? text,
    $core.int? textLength,
    $core.Iterable<$core.String>? sourcePaths,
    $core.Iterable<$core.String>? localPaths,
    $core.String? html,
    $core.int? htmlLength,
    $core.bool? textTruncated,
    $core.int? lineCount,
    ImageMeta? imageMeta,
    $core.Iterable<LocalFileEntry>? files,
  }) {
    final result = ClipDetail._();
    if (text != null) result.text = text;
    if (textLength != null) result.textLength = textLength;
    if (sourcePaths != null) result.sourcePaths.addAll(sourcePaths);
    if (localPaths != null) result.localPaths.addAll(localPaths);
    if (html != null) result.html = html;
    if (htmlLength != null) result.htmlLength = htmlLength;
    if (textTruncated != null) result.textTruncated = textTruncated;
    if (lineCount != null) result.lineCount = lineCount;
    if (imageMeta != null) result.imageMeta = imageMeta;
    if (files != null) result.files.addAll(files);
    return result;
  }

  ClipDetail._();

  factory ClipDetail.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClipDetail()..mergeFromBuffer(data, registry);
  factory ClipDetail.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClipDetail()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClipDetail',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ClipDetail.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'text')
    ..aI(2, _omitFieldNames ? '' : 'textLength')
    ..pPS(3, _omitFieldNames ? '' : 'sourcePaths')
    ..pPS(4, _omitFieldNames ? '' : 'localPaths')
    ..aOS(5, _omitFieldNames ? '' : 'html')
    ..aI(6, _omitFieldNames ? '' : 'htmlLength')
    ..aOB(7, _omitFieldNames ? '' : 'textTruncated')
    ..aI(8, _omitFieldNames ? '' : 'lineCount')
    ..aOM<ImageMeta>(9, _omitFieldNames ? '' : 'imageMeta',
        subBuilder: ImageMeta.$_createMessage)
    ..pPM<LocalFileEntry>(10, _omitFieldNames ? '' : 'files',
        subBuilder: LocalFileEntry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClipDetail clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClipDetail copyWith(void Function(ClipDetail) updates) =>
      super.copyWith((message) => updates(message as ClipDetail)) as ClipDetail;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ClipDetail() / ClipDetail.new instead')
  static ClipDetail create() => ClipDetail._();
  static $pb.GeneratedMessage $_createMessage() => ClipDetail._();
  @$core.override
  ClipDetail createEmptyInstance() => ClipDetail._();
  @$core.pragma('dart2js:noInline')
  static ClipDetail getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClipDetail>(ClipDetail.$_createMessage);
  static ClipDetail? _defaultInstance;

  /// 文字的全文，网页格式给纯文本。未指定 text_limit 时最多前 4000 个字，保留换行
  @$pb.TagNumber(1)
  $core.String get text => $_getSZ(0);
  @$pb.TagNumber(1)
  set text($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasText() => $_has(0);
  @$pb.TagNumber(1)
  void clearText() => $_clearField(1);

  /// 全文的字数（runes）
  @$pb.TagNumber(2)
  $core.int get textLength => $_getIZ(1);
  @$pb.TagNumber(2)
  set textLength($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTextLength() => $_has(1);
  @$pb.TagNumber(2)
  void clearTextLength() => $_clearField(2);

  /// 本机复制的文件在本机的完整路径
  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get sourcePaths => $_getList(2);

  /// 图片和文件已在本机时，内容在本机的路径（缓存或收藏目录里，或者本机复制的原文件）。
  /// Android 的「保存」「分享」用它；还没下载或已过期时为空
  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get localPaths => $_getList(3);

  /// include_html=true 且记录为 HTML 时的源码片段与总字数
  @$pb.TagNumber(5)
  $core.String get html => $_getSZ(4);
  @$pb.TagNumber(5)
  set html($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasHtml() => $_has(4);
  @$pb.TagNumber(5)
  void clearHtml() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get htmlLength => $_getIZ(5);
  @$pb.TagNumber(6)
  set htmlLength($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasHtmlLength() => $_has(5);
  @$pb.TagNumber(6)
  void clearHtmlLength() => $_clearField(6);

  /// 本次返回后是否还有剩余纯文本未加载
  @$pb.TagNumber(7)
  $core.bool get textTruncated => $_getBF(6);
  @$pb.TagNumber(7)
  set textTruncated($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTextTruncated() => $_has(6);
  @$pb.TagNumber(7)
  void clearTextTruncated() => $_clearField(7);

  /// 纯文本总行数
  @$pb.TagNumber(8)
  $core.int get lineCount => $_getIZ(7);
  @$pb.TagNumber(8)
  set lineCount($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasLineCount() => $_has(7);
  @$pb.TagNumber(8)
  void clearLineCount() => $_clearField(8);

  /// 剪贴板图片或单图文件记录的分辨率与格式
  @$pb.TagNumber(9)
  ImageMeta get imageMeta => $_getN(8);
  @$pb.TagNumber(9)
  set imageMeta(ImageMeta value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasImageMeta() => $_has(8);
  @$pb.TagNumber(9)
  void clearImageMeta() => $_clearField(9);
  @$pb.TagNumber(9)
  ImageMeta ensureImageMeta() => $_ensure(8);

  /// 文件记录的完整本地条目映射
  @$pb.TagNumber(10)
  $pb.PbList<LocalFileEntry> get files => $_getList(9);
}

enum PreviewFileRequest_Owner { clipId, transferId, sharedSpace, notSet }

class PreviewFileRequest extends $pb.GeneratedMessage {
  factory PreviewFileRequest({
    $core.String? clipId,
    $core.String? transferId,
    $core.String? relativePath,
    $fixnum.Int64? offset,
    $core.int? limit,
    $core.bool? sharedSpace,
  }) {
    final result = PreviewFileRequest._();
    if (clipId != null) result.clipId = clipId;
    if (transferId != null) result.transferId = transferId;
    if (relativePath != null) result.relativePath = relativePath;
    if (offset != null) result.offset = offset;
    if (limit != null) result.limit = limit;
    if (sharedSpace != null) result.sharedSpace = sharedSpace;
    return result;
  }

  PreviewFileRequest._();

  factory PreviewFileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreviewFileRequest()..mergeFromBuffer(data, registry);
  factory PreviewFileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreviewFileRequest()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, PreviewFileRequest_Owner>
      _PreviewFileRequest_OwnerByTag = {
    1: PreviewFileRequest_Owner.clipId,
    2: PreviewFileRequest_Owner.transferId,
    6: PreviewFileRequest_Owner.sharedSpace,
    0: PreviewFileRequest_Owner.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PreviewFileRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: PreviewFileRequest.$_createMessage)
    ..oo(0, [1, 2, 6])
    ..aOS(1, _omitFieldNames ? '' : 'clipId')
    ..aOS(2, _omitFieldNames ? '' : 'transferId')
    ..aOS(3, _omitFieldNames ? '' : 'relativePath')
    ..aInt64(4, _omitFieldNames ? '' : 'offset')
    ..aI(5, _omitFieldNames ? '' : 'limit')
    ..aOB(6, _omitFieldNames ? '' : 'sharedSpace')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreviewFileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreviewFileRequest copyWith(void Function(PreviewFileRequest) updates) =>
      super.copyWith((message) => updates(message as PreviewFileRequest))
          as PreviewFileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PreviewFileRequest() / PreviewFileRequest.new instead')
  static PreviewFileRequest create() => PreviewFileRequest._();
  static $pb.GeneratedMessage $_createMessage() => PreviewFileRequest._();
  @$core.override
  PreviewFileRequest createEmptyInstance() => PreviewFileRequest._();
  @$core.pragma('dart2js:noInline')
  static PreviewFileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PreviewFileRequest>(
          PreviewFileRequest.$_createMessage);
  static PreviewFileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(6)
  PreviewFileRequest_Owner whichOwner() =>
      _PreviewFileRequest_OwnerByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(6)
  void clearOwner() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.String get clipId => $_getSZ(0);
  @$pb.TagNumber(1)
  set clipId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClipId() => $_has(0);
  @$pb.TagNumber(1)
  void clearClipId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get transferId => $_getSZ(1);
  @$pb.TagNumber(2)
  set transferId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTransferId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTransferId() => $_clearField(2);

  /// 来自 LocalFileEntry.relative_path；传 "" 表示列出记录顶层条目
  @$pb.TagNumber(3)
  $core.String get relativePath => $_getSZ(2);
  @$pb.TagNumber(3)
  set relativePath($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRelativePath() => $_has(2);
  @$pb.TagNumber(3)
  void clearRelativePath() => $_clearField(3);

  /// 文本读取的字节偏移与上限（默认 65536，硬上限 262144）
  @$pb.TagNumber(4)
  $fixnum.Int64 get offset => $_getI64(3);
  @$pb.TagNumber(4)
  set offset($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOffset() => $_has(3);
  @$pb.TagNumber(4)
  void clearOffset() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get limit => $_getIZ(4);
  @$pb.TagNumber(5)
  set limit($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLimit() => $_has(4);
  @$pb.TagNumber(5)
  void clearLimit() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get sharedSpace => $_getBF(5);
  @$pb.TagNumber(6)
  set sharedSpace($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSharedSpace() => $_has(5);
  @$pb.TagNumber(6)
  void clearSharedSpace() => $_clearField(6);
}

class TextPreview extends $pb.GeneratedMessage {
  factory TextPreview({
    $core.String? content,
    $fixnum.Int64? totalBytes,
    $fixnum.Int64? nextOffset,
    $core.bool? truncated,
    $core.bool? isBinary,
    $core.String? encoding,
  }) {
    final result = TextPreview._();
    if (content != null) result.content = content;
    if (totalBytes != null) result.totalBytes = totalBytes;
    if (nextOffset != null) result.nextOffset = nextOffset;
    if (truncated != null) result.truncated = truncated;
    if (isBinary != null) result.isBinary = isBinary;
    if (encoding != null) result.encoding = encoding;
    return result;
  }

  TextPreview._();

  factory TextPreview.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TextPreview()..mergeFromBuffer(data, registry);
  factory TextPreview.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TextPreview()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TextPreview',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: TextPreview.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'content')
    ..aInt64(2, _omitFieldNames ? '' : 'totalBytes')
    ..aInt64(3, _omitFieldNames ? '' : 'nextOffset')
    ..aOB(4, _omitFieldNames ? '' : 'truncated')
    ..aOB(5, _omitFieldNames ? '' : 'isBinary')
    ..aOS(6, _omitFieldNames ? '' : 'encoding')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TextPreview clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TextPreview copyWith(void Function(TextPreview) updates) =>
      super.copyWith((message) => updates(message as TextPreview))
          as TextPreview;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TextPreview() / TextPreview.new instead')
  static TextPreview create() => TextPreview._();
  static $pb.GeneratedMessage $_createMessage() => TextPreview._();
  @$core.override
  TextPreview createEmptyInstance() => TextPreview._();
  @$core.pragma('dart2js:noInline')
  static TextPreview getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TextPreview>(
          TextPreview.$_createMessage);
  static TextPreview? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get content => $_getSZ(0);
  @$pb.TagNumber(1)
  set content($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasContent() => $_has(0);
  @$pb.TagNumber(1)
  void clearContent() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get totalBytes => $_getI64(1);
  @$pb.TagNumber(2)
  set totalBytes($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalBytes() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalBytes() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get nextOffset => $_getI64(2);
  @$pb.TagNumber(3)
  set nextOffset($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNextOffset() => $_has(2);
  @$pb.TagNumber(3)
  void clearNextOffset() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get truncated => $_getBF(3);
  @$pb.TagNumber(4)
  set truncated($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTruncated() => $_has(3);
  @$pb.TagNumber(4)
  void clearTruncated() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get isBinary => $_getBF(4);
  @$pb.TagNumber(5)
  set isBinary($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIsBinary() => $_has(4);
  @$pb.TagNumber(5)
  void clearIsBinary() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get encoding => $_getSZ(5);
  @$pb.TagNumber(6)
  set encoding($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasEncoding() => $_has(5);
  @$pb.TagNumber(6)
  void clearEncoding() => $_clearField(6);
}

class ImageFilePreview extends $pb.GeneratedMessage {
  factory ImageFilePreview({
    $core.String? path,
    ImageMeta? meta,
  }) {
    final result = ImageFilePreview._();
    if (path != null) result.path = path;
    if (meta != null) result.meta = meta;
    return result;
  }

  ImageFilePreview._();

  factory ImageFilePreview.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImageFilePreview()..mergeFromBuffer(data, registry);
  factory ImageFilePreview.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImageFilePreview()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImageFilePreview',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ImageFilePreview.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aOM<ImageMeta>(2, _omitFieldNames ? '' : 'meta',
        subBuilder: ImageMeta.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImageFilePreview clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImageFilePreview copyWith(void Function(ImageFilePreview) updates) =>
      super.copyWith((message) => updates(message as ImageFilePreview))
          as ImageFilePreview;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ImageFilePreview() / ImageFilePreview.new instead')
  static ImageFilePreview create() => ImageFilePreview._();
  static $pb.GeneratedMessage $_createMessage() => ImageFilePreview._();
  @$core.override
  ImageFilePreview createEmptyInstance() => ImageFilePreview._();
  @$core.pragma('dart2js:noInline')
  static ImageFilePreview getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ImageFilePreview>(
          ImageFilePreview.$_createMessage);
  static ImageFilePreview? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  @$pb.TagNumber(2)
  ImageMeta get meta => $_getN(1);
  @$pb.TagNumber(2)
  set meta(ImageMeta value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasMeta() => $_has(1);
  @$pb.TagNumber(2)
  void clearMeta() => $_clearField(2);
  @$pb.TagNumber(2)
  ImageMeta ensureMeta() => $_ensure(1);
}

class DirPreview extends $pb.GeneratedMessage {
  factory DirPreview({
    $core.Iterable<LocalFileEntry>? entries,
    $core.int? totalCount,
    $core.bool? truncated,
  }) {
    final result = DirPreview._();
    if (entries != null) result.entries.addAll(entries);
    if (totalCount != null) result.totalCount = totalCount;
    if (truncated != null) result.truncated = truncated;
    return result;
  }

  DirPreview._();

  factory DirPreview.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DirPreview()..mergeFromBuffer(data, registry);
  factory DirPreview.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DirPreview()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DirPreview',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: DirPreview.$_createMessage)
    ..pPM<LocalFileEntry>(1, _omitFieldNames ? '' : 'entries',
        subBuilder: LocalFileEntry.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'totalCount')
    ..aOB(3, _omitFieldNames ? '' : 'truncated')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DirPreview clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DirPreview copyWith(void Function(DirPreview) updates) =>
      super.copyWith((message) => updates(message as DirPreview)) as DirPreview;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DirPreview() / DirPreview.new instead')
  static DirPreview create() => DirPreview._();
  static $pb.GeneratedMessage $_createMessage() => DirPreview._();
  @$core.override
  DirPreview createEmptyInstance() => DirPreview._();
  @$core.pragma('dart2js:noInline')
  static DirPreview getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DirPreview>(DirPreview.$_createMessage);
  static DirPreview? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<LocalFileEntry> get entries => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get totalCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set totalCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get truncated => $_getBF(2);
  @$pb.TagNumber(3)
  set truncated($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTruncated() => $_has(2);
  @$pb.TagNumber(3)
  void clearTruncated() => $_clearField(3);
}

class TableRow extends $pb.GeneratedMessage {
  factory TableRow({
    $core.Iterable<$core.String>? cells,
  }) {
    final result = TableRow._();
    if (cells != null) result.cells.addAll(cells);
    return result;
  }

  TableRow._();

  factory TableRow.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TableRow()..mergeFromBuffer(data, registry);
  factory TableRow.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TableRow()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TableRow',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: TableRow.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'cells')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TableRow clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TableRow copyWith(void Function(TableRow) updates) =>
      super.copyWith((message) => updates(message as TableRow)) as TableRow;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TableRow() / TableRow.new instead')
  static TableRow create() => TableRow._();
  static $pb.GeneratedMessage $_createMessage() => TableRow._();
  @$core.override
  TableRow createEmptyInstance() => TableRow._();
  @$core.pragma('dart2js:noInline')
  static TableRow getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TableRow>(TableRow.$_createMessage);
  static TableRow? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get cells => $_getList(0);
}

class TableSheet extends $pb.GeneratedMessage {
  factory TableSheet({
    $core.String? name,
    $core.Iterable<TableRow>? rows,
    $core.int? totalRows,
    $core.int? totalCols,
    $core.bool? truncated,
  }) {
    final result = TableSheet._();
    if (name != null) result.name = name;
    if (rows != null) result.rows.addAll(rows);
    if (totalRows != null) result.totalRows = totalRows;
    if (totalCols != null) result.totalCols = totalCols;
    if (truncated != null) result.truncated = truncated;
    return result;
  }

  TableSheet._();

  factory TableSheet.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TableSheet()..mergeFromBuffer(data, registry);
  factory TableSheet.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TableSheet()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TableSheet',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: TableSheet.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..pPM<TableRow>(2, _omitFieldNames ? '' : 'rows',
        subBuilder: TableRow.$_createMessage)
    ..aI(3, _omitFieldNames ? '' : 'totalRows')
    ..aI(4, _omitFieldNames ? '' : 'totalCols')
    ..aOB(5, _omitFieldNames ? '' : 'truncated')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TableSheet clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TableSheet copyWith(void Function(TableSheet) updates) =>
      super.copyWith((message) => updates(message as TableSheet)) as TableSheet;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TableSheet() / TableSheet.new instead')
  static TableSheet create() => TableSheet._();
  static $pb.GeneratedMessage $_createMessage() => TableSheet._();
  @$core.override
  TableSheet createEmptyInstance() => TableSheet._();
  @$core.pragma('dart2js:noInline')
  static TableSheet getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TableSheet>(TableSheet.$_createMessage);
  static TableSheet? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<TableRow> get rows => $_getList(1);

  @$pb.TagNumber(3)
  $core.int get totalRows => $_getIZ(2);
  @$pb.TagNumber(3)
  set totalRows($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotalRows() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotalRows() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get totalCols => $_getIZ(3);
  @$pb.TagNumber(4)
  set totalCols($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTotalCols() => $_has(3);
  @$pb.TagNumber(4)
  void clearTotalCols() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get truncated => $_getBF(4);
  @$pb.TagNumber(5)
  set truncated($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTruncated() => $_has(4);
  @$pb.TagNumber(5)
  void clearTruncated() => $_clearField(5);
}

class TablePreview extends $pb.GeneratedMessage {
  factory TablePreview({
    $core.Iterable<TableSheet>? sheets,
  }) {
    final result = TablePreview._();
    if (sheets != null) result.sheets.addAll(sheets);
    return result;
  }

  TablePreview._();

  factory TablePreview.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TablePreview()..mergeFromBuffer(data, registry);
  factory TablePreview.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TablePreview()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TablePreview',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: TablePreview.$_createMessage)
    ..pPM<TableSheet>(1, _omitFieldNames ? '' : 'sheets',
        subBuilder: TableSheet.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TablePreview clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TablePreview copyWith(void Function(TablePreview) updates) =>
      super.copyWith((message) => updates(message as TablePreview))
          as TablePreview;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TablePreview() / TablePreview.new instead')
  static TablePreview create() => TablePreview._();
  static $pb.GeneratedMessage $_createMessage() => TablePreview._();
  @$core.override
  TablePreview createEmptyInstance() => TablePreview._();
  @$core.pragma('dart2js:noInline')
  static TablePreview getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TablePreview>(
          TablePreview.$_createMessage);
  static TablePreview? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<TableSheet> get sheets => $_getList(0);
}

class DocumentSection extends $pb.GeneratedMessage {
  factory DocumentSection({
    $core.String? heading,
    $core.String? text,
    $core.Iterable<$core.String>? imagePaths,
    $core.String? subtitle,
  }) {
    final result = DocumentSection._();
    if (heading != null) result.heading = heading;
    if (text != null) result.text = text;
    if (imagePaths != null) result.imagePaths.addAll(imagePaths);
    if (subtitle != null) result.subtitle = subtitle;
    return result;
  }

  DocumentSection._();

  factory DocumentSection.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DocumentSection()..mergeFromBuffer(data, registry);
  factory DocumentSection.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DocumentSection()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DocumentSection',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: DocumentSection.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'heading')
    ..aOS(2, _omitFieldNames ? '' : 'text')
    ..pPS(3, _omitFieldNames ? '' : 'imagePaths')
    ..aOS(4, _omitFieldNames ? '' : 'subtitle')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DocumentSection clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DocumentSection copyWith(void Function(DocumentSection) updates) =>
      super.copyWith((message) => updates(message as DocumentSection))
          as DocumentSection;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DocumentSection() / DocumentSection.new instead')
  static DocumentSection create() => DocumentSection._();
  static $pb.GeneratedMessage $_createMessage() => DocumentSection._();
  @$core.override
  DocumentSection createEmptyInstance() => DocumentSection._();
  @$core.pragma('dart2js:noInline')
  static DocumentSection getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DocumentSection>(
          DocumentSection.$_createMessage);
  static DocumentSection? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get heading => $_getSZ(0);
  @$pb.TagNumber(1)
  set heading($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHeading() => $_has(0);
  @$pb.TagNumber(1)
  void clearHeading() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get text => $_getSZ(1);
  @$pb.TagNumber(2)
  set text($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasText() => $_has(1);
  @$pb.TagNumber(2)
  void clearText() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get imagePaths => $_getList(2);

  @$pb.TagNumber(4)
  $core.String get subtitle => $_getSZ(3);
  @$pb.TagNumber(4)
  set subtitle($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSubtitle() => $_has(3);
  @$pb.TagNumber(4)
  void clearSubtitle() => $_clearField(4);
}

class DocumentPreview extends $pb.GeneratedMessage {
  factory DocumentPreview({
    $core.String? format,
    $core.String? title,
    $core.String? coverImagePath,
    $core.Iterable<DocumentSection>? sections,
    $core.bool? truncated,
  }) {
    final result = DocumentPreview._();
    if (format != null) result.format = format;
    if (title != null) result.title = title;
    if (coverImagePath != null) result.coverImagePath = coverImagePath;
    if (sections != null) result.sections.addAll(sections);
    if (truncated != null) result.truncated = truncated;
    return result;
  }

  DocumentPreview._();

  factory DocumentPreview.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DocumentPreview()..mergeFromBuffer(data, registry);
  factory DocumentPreview.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DocumentPreview()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DocumentPreview',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: DocumentPreview.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'format')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'coverImagePath')
    ..pPM<DocumentSection>(4, _omitFieldNames ? '' : 'sections',
        subBuilder: DocumentSection.$_createMessage)
    ..aOB(5, _omitFieldNames ? '' : 'truncated')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DocumentPreview clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DocumentPreview copyWith(void Function(DocumentPreview) updates) =>
      super.copyWith((message) => updates(message as DocumentPreview))
          as DocumentPreview;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DocumentPreview() / DocumentPreview.new instead')
  static DocumentPreview create() => DocumentPreview._();
  static $pb.GeneratedMessage $_createMessage() => DocumentPreview._();
  @$core.override
  DocumentPreview createEmptyInstance() => DocumentPreview._();
  @$core.pragma('dart2js:noInline')
  static DocumentPreview getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DocumentPreview>(
          DocumentPreview.$_createMessage);
  static DocumentPreview? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get format => $_getSZ(0);
  @$pb.TagNumber(1)
  set format($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFormat() => $_has(0);
  @$pb.TagNumber(1)
  void clearFormat() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get coverImagePath => $_getSZ(2);
  @$pb.TagNumber(3)
  set coverImagePath($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCoverImagePath() => $_has(2);
  @$pb.TagNumber(3)
  void clearCoverImagePath() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<DocumentSection> get sections => $_getList(3);

  @$pb.TagNumber(5)
  $core.bool get truncated => $_getBF(4);
  @$pb.TagNumber(5)
  set truncated($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTruncated() => $_has(4);
  @$pb.TagNumber(5)
  void clearTruncated() => $_clearField(5);
}

enum PreviewFileResponse_Content { text, image, dir, table, document, notSet }

class PreviewFileResponse extends $pb.GeneratedMessage {
  factory PreviewFileResponse({
    $core.String? name,
    $core.String? localPath,
    $fixnum.Int64? size,
    $core.String? mimeType,
    TextPreview? text,
    ImageFilePreview? image,
    DirPreview? dir,
    TablePreview? table,
    DocumentPreview? document,
  }) {
    final result = PreviewFileResponse._();
    if (name != null) result.name = name;
    if (localPath != null) result.localPath = localPath;
    if (size != null) result.size = size;
    if (mimeType != null) result.mimeType = mimeType;
    if (text != null) result.text = text;
    if (image != null) result.image = image;
    if (dir != null) result.dir = dir;
    if (table != null) result.table = table;
    if (document != null) result.document = document;
    return result;
  }

  PreviewFileResponse._();

  factory PreviewFileResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreviewFileResponse()..mergeFromBuffer(data, registry);
  factory PreviewFileResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreviewFileResponse()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, PreviewFileResponse_Content>
      _PreviewFileResponse_ContentByTag = {
    10: PreviewFileResponse_Content.text,
    11: PreviewFileResponse_Content.image,
    12: PreviewFileResponse_Content.dir,
    13: PreviewFileResponse_Content.table,
    14: PreviewFileResponse_Content.document,
    0: PreviewFileResponse_Content.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PreviewFileResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: PreviewFileResponse.$_createMessage)
    ..oo(0, [10, 11, 12, 13, 14])
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'localPath')
    ..aInt64(3, _omitFieldNames ? '' : 'size')
    ..aOS(4, _omitFieldNames ? '' : 'mimeType')
    ..aOM<TextPreview>(10, _omitFieldNames ? '' : 'text',
        subBuilder: TextPreview.$_createMessage)
    ..aOM<ImageFilePreview>(11, _omitFieldNames ? '' : 'image',
        subBuilder: ImageFilePreview.$_createMessage)
    ..aOM<DirPreview>(12, _omitFieldNames ? '' : 'dir',
        subBuilder: DirPreview.$_createMessage)
    ..aOM<TablePreview>(13, _omitFieldNames ? '' : 'table',
        subBuilder: TablePreview.$_createMessage)
    ..aOM<DocumentPreview>(14, _omitFieldNames ? '' : 'document',
        subBuilder: DocumentPreview.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreviewFileResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreviewFileResponse copyWith(void Function(PreviewFileResponse) updates) =>
      super.copyWith((message) => updates(message as PreviewFileResponse))
          as PreviewFileResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use PreviewFileResponse() / PreviewFileResponse.new instead')
  static PreviewFileResponse create() => PreviewFileResponse._();
  static $pb.GeneratedMessage $_createMessage() => PreviewFileResponse._();
  @$core.override
  PreviewFileResponse createEmptyInstance() => PreviewFileResponse._();
  @$core.pragma('dart2js:noInline')
  static PreviewFileResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PreviewFileResponse>(
          PreviewFileResponse.$_createMessage);
  static PreviewFileResponse? _defaultInstance;

  @$pb.TagNumber(10)
  @$pb.TagNumber(11)
  @$pb.TagNumber(12)
  @$pb.TagNumber(13)
  @$pb.TagNumber(14)
  PreviewFileResponse_Content whichContent() =>
      _PreviewFileResponse_ContentByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(10)
  @$pb.TagNumber(11)
  @$pb.TagNumber(12)
  @$pb.TagNumber(13)
  @$pb.TagNumber(14)
  void clearContent() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get localPath => $_getSZ(1);
  @$pb.TagNumber(2)
  set localPath($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLocalPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearLocalPath() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get size => $_getI64(2);
  @$pb.TagNumber(3)
  set size($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSize() => $_has(2);
  @$pb.TagNumber(3)
  void clearSize() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get mimeType => $_getSZ(3);
  @$pb.TagNumber(4)
  set mimeType($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMimeType() => $_has(3);
  @$pb.TagNumber(4)
  void clearMimeType() => $_clearField(4);

  @$pb.TagNumber(10)
  TextPreview get text => $_getN(4);
  @$pb.TagNumber(10)
  set text(TextPreview value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasText() => $_has(4);
  @$pb.TagNumber(10)
  void clearText() => $_clearField(10);
  @$pb.TagNumber(10)
  TextPreview ensureText() => $_ensure(4);

  @$pb.TagNumber(11)
  ImageFilePreview get image => $_getN(5);
  @$pb.TagNumber(11)
  set image(ImageFilePreview value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasImage() => $_has(5);
  @$pb.TagNumber(11)
  void clearImage() => $_clearField(11);
  @$pb.TagNumber(11)
  ImageFilePreview ensureImage() => $_ensure(5);

  @$pb.TagNumber(12)
  DirPreview get dir => $_getN(6);
  @$pb.TagNumber(12)
  set dir(DirPreview value) => $_setField(12, value);
  @$pb.TagNumber(12)
  $core.bool hasDir() => $_has(6);
  @$pb.TagNumber(12)
  void clearDir() => $_clearField(12);
  @$pb.TagNumber(12)
  DirPreview ensureDir() => $_ensure(6);

  @$pb.TagNumber(13)
  TablePreview get table => $_getN(7);
  @$pb.TagNumber(13)
  set table(TablePreview value) => $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasTable() => $_has(7);
  @$pb.TagNumber(13)
  void clearTable() => $_clearField(13);
  @$pb.TagNumber(13)
  TablePreview ensureTable() => $_ensure(7);

  @$pb.TagNumber(14)
  DocumentPreview get document => $_getN(8);
  @$pb.TagNumber(14)
  set document(DocumentPreview value) => $_setField(14, value);
  @$pb.TagNumber(14)
  $core.bool hasDocument() => $_has(8);
  @$pb.TagNumber(14)
  void clearDocument() => $_clearField(14);
  @$pb.TagNumber(14)
  DocumentPreview ensureDocument() => $_ensure(8);
}

class QuickPasteStatus extends $pb.GeneratedMessage {
  factory QuickPasteStatus({
    $core.bool? running,
    $core.String? hotkeyError,
    $core.String? hotkey,
    $core.bool? pasteAvailable,
    $core.String? pasteUnavailableReason,
    $core.String? hotkeySource,
    $core.String? version,
  }) {
    final result = QuickPasteStatus._();
    if (running != null) result.running = running;
    if (hotkeyError != null) result.hotkeyError = hotkeyError;
    if (hotkey != null) result.hotkey = hotkey;
    if (pasteAvailable != null) result.pasteAvailable = pasteAvailable;
    if (pasteUnavailableReason != null)
      result.pasteUnavailableReason = pasteUnavailableReason;
    if (hotkeySource != null) result.hotkeySource = hotkeySource;
    if (version != null) result.version = version;
    return result;
  }

  QuickPasteStatus._();

  factory QuickPasteStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QuickPasteStatus()..mergeFromBuffer(data, registry);
  factory QuickPasteStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QuickPasteStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'QuickPasteStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: QuickPasteStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'running')
    ..aOS(2, _omitFieldNames ? '' : 'hotkeyError')
    ..aOS(3, _omitFieldNames ? '' : 'hotkey')
    ..aOB(4, _omitFieldNames ? '' : 'pasteAvailable')
    ..aOS(5, _omitFieldNames ? '' : 'pasteUnavailableReason')
    ..aOS(6, _omitFieldNames ? '' : 'hotkeySource')
    ..aOS(7, _omitFieldNames ? '' : 'version')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QuickPasteStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QuickPasteStatus copyWith(void Function(QuickPasteStatus) updates) =>
      super.copyWith((message) => updates(message as QuickPasteStatus))
          as QuickPasteStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use QuickPasteStatus() / QuickPasteStatus.new instead')
  static QuickPasteStatus create() => QuickPasteStatus._();
  static $pb.GeneratedMessage $_createMessage() => QuickPasteStatus._();
  @$core.override
  QuickPasteStatus createEmptyInstance() => QuickPasteStatus._();
  @$core.pragma('dart2js:noInline')
  static QuickPasteStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<QuickPasteStatus>(
          QuickPasteStatus.$_createMessage);
  static QuickPasteStatus? _defaultInstance;

  /// 快捷窗口进程在运行（QuickPasteSession 连着）
  @$pb.TagNumber(1)
  $core.bool get running => $_getBF(0);
  @$pb.TagNumber(1)
  set running($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRunning() => $_has(0);
  @$pb.TagNumber(1)
  void clearRunning() => $_clearField(1);

  /// 快捷键注册失败的原因：空表示成功；in_use（被其他程序占用）、invalid、unsupported，
  /// 或者平台给出的原文
  @$pb.TagNumber(2)
  $core.String get hotkeyError => $_getSZ(1);
  @$pb.TagNumber(2)
  set hotkeyError($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHotkeyError() => $_has(1);
  @$pb.TagNumber(2)
  void clearHotkeyError() => $_clearField(2);

  /// 实际生效的快捷键，与 Config.quick_paste_hotkey 同样的写法。Wayland 上是门户里用户设定的组合
  @$pb.TagNumber(3)
  $core.String get hotkey => $_getSZ(2);
  @$pb.TagNumber(3)
  set hotkey($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHotkey() => $_has(2);
  @$pb.TagNumber(3)
  void clearHotkey() => $_clearField(3);

  /// 选中后能自动粘贴
  @$pb.TagNumber(4)
  $core.bool get pasteAvailable => $_getBF(3);
  @$pb.TagNumber(4)
  set pasteAvailable($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPasteAvailable() => $_has(3);
  @$pb.TagNumber(4)
  void clearPasteAvailable() => $_clearField(4);

  /// 不能自动粘贴的原因：not_trusted（Mac 未授予辅助功能）、wayland、copy_only（设置里选了只复制）
  @$pb.TagNumber(5)
  $core.String get pasteUnavailableReason => $_getSZ(4);
  @$pb.TagNumber(5)
  set pasteUnavailableReason($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPasteUnavailableReason() => $_has(4);
  @$pb.TagNumber(5)
  void clearPasteUnavailableReason() => $_clearField(5);

  /// 快捷键由谁触发：native（程序自己注册）、portal（Wayland 全局快捷键门户）、
  /// system_shortcut（Wayland 上要用户在系统设置里添加快捷键）
  @$pb.TagNumber(6)
  $core.String get hotkeySource => $_getSZ(5);
  @$pb.TagNumber(6)
  set hotkeySource($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasHotkeySource() => $_has(5);
  @$pb.TagNumber(6)
  void clearHotkeySource() => $_clearField(6);

  /// 快捷窗口的版本。App 更新后还在跑旧版的，界面让它按新的程序重新启动
  @$pb.TagNumber(7)
  $core.String get version => $_getSZ(6);
  @$pb.TagNumber(7)
  set version($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasVersion() => $_has(6);
  @$pb.TagNumber(7)
  void clearVersion() => $_clearField(7);
}

class QuickPasteCommand extends $pb.GeneratedMessage {
  factory QuickPasteCommand({
    $core.String? command,
  }) {
    final result = QuickPasteCommand._();
    if (command != null) result.command = command;
    return result;
  }

  QuickPasteCommand._();

  factory QuickPasteCommand.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QuickPasteCommand()..mergeFromBuffer(data, registry);
  factory QuickPasteCommand.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QuickPasteCommand()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'QuickPasteCommand',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: QuickPasteCommand.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'command')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QuickPasteCommand clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QuickPasteCommand copyWith(void Function(QuickPasteCommand) updates) =>
      super.copyWith((message) => updates(message as QuickPasteCommand))
          as QuickPasteCommand;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use QuickPasteCommand() / QuickPasteCommand.new instead')
  static QuickPasteCommand create() => QuickPasteCommand._();
  static $pb.GeneratedMessage $_createMessage() => QuickPasteCommand._();
  @$core.override
  QuickPasteCommand createEmptyInstance() => QuickPasteCommand._();
  @$core.pragma('dart2js:noInline')
  static QuickPasteCommand getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<QuickPasteCommand>(
          QuickPasteCommand.$_createMessage);
  static QuickPasteCommand? _defaultInstance;

  /// request_permission：Mac 上请求辅助功能权限；
  /// suspend_hotkey / resume_hotkey：设置页录制快捷键期间暂停全局快捷键；
  /// show：呼出快捷窗口
  @$pb.TagNumber(1)
  $core.String get command => $_getSZ(0);
  @$pb.TagNumber(1)
  set command($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommand() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommand() => $_clearField(1);
}

class ListDevicesResponse extends $pb.GeneratedMessage {
  factory ListDevicesResponse({
    Device? self,
    $core.Iterable<Device>? peers,
  }) {
    final result = ListDevicesResponse._();
    if (self != null) result.self = self;
    if (peers != null) result.peers.addAll(peers);
    return result;
  }

  ListDevicesResponse._();

  factory ListDevicesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDevicesResponse()..mergeFromBuffer(data, registry);
  factory ListDevicesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDevicesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDevicesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ListDevicesResponse.$_createMessage)
    ..aOM<Device>(1, _omitFieldNames ? '' : 'self',
        subBuilder: Device.$_createMessage)
    ..pPM<Device>(2, _omitFieldNames ? '' : 'peers',
        subBuilder: Device.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDevicesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDevicesResponse copyWith(void Function(ListDevicesResponse) updates) =>
      super.copyWith((message) => updates(message as ListDevicesResponse))
          as ListDevicesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListDevicesResponse() / ListDevicesResponse.new instead')
  static ListDevicesResponse create() => ListDevicesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListDevicesResponse._();
  @$core.override
  ListDevicesResponse createEmptyInstance() => ListDevicesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListDevicesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDevicesResponse>(
          ListDevicesResponse.$_createMessage);
  static ListDevicesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Device get self => $_getN(0);
  @$pb.TagNumber(1)
  set self(Device value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSelf() => $_has(0);
  @$pb.TagNumber(1)
  void clearSelf() => $_clearField(1);
  @$pb.TagNumber(1)
  Device ensureSelf() => $_ensure(0);

  @$pb.TagNumber(2)
  $pb.PbList<Device> get peers => $_getList(1);
}

class CreatePairingCodeResponse extends $pb.GeneratedMessage {
  factory CreatePairingCodeResponse({
    $core.String? code,
    $fixnum.Int64? expiresAtUnix,
    $core.Iterable<$core.String>? lanAddresses,
  }) {
    final result = CreatePairingCodeResponse._();
    if (code != null) result.code = code;
    if (expiresAtUnix != null) result.expiresAtUnix = expiresAtUnix;
    if (lanAddresses != null) result.lanAddresses.addAll(lanAddresses);
    return result;
  }

  CreatePairingCodeResponse._();

  factory CreatePairingCodeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreatePairingCodeResponse()..mergeFromBuffer(data, registry);
  factory CreatePairingCodeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreatePairingCodeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreatePairingCodeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: CreatePairingCodeResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..aInt64(2, _omitFieldNames ? '' : 'expiresAtUnix')
    ..pPS(3, _omitFieldNames ? '' : 'lanAddresses')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePairingCodeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePairingCodeResponse copyWith(
          void Function(CreatePairingCodeResponse) updates) =>
      super.copyWith((message) => updates(message as CreatePairingCodeResponse))
          as CreatePairingCodeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreatePairingCodeResponse() / CreatePairingCodeResponse.new instead')
  static CreatePairingCodeResponse create() => CreatePairingCodeResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreatePairingCodeResponse._();
  @$core.override
  CreatePairingCodeResponse createEmptyInstance() =>
      CreatePairingCodeResponse._();
  @$core.pragma('dart2js:noInline')
  static CreatePairingCodeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreatePairingCodeResponse>(
          CreatePairingCodeResponse.$_createMessage);
  static CreatePairingCodeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get expiresAtUnix => $_getI64(1);
  @$pb.TagNumber(2)
  set expiresAtUnix($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasExpiresAtUnix() => $_has(1);
  @$pb.TagNumber(2)
  void clearExpiresAtUnix() => $_clearField(2);

  /// 本机的局域网地址，默认路由所在的网卡排第一。不在同一网段时，
  /// 另一台要在输入配对码的同时输入其中一个。端口是默认值时省略端口。
  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get lanAddresses => $_getList(2);
}

/// 在局域网和服务器上都找不到这个配对码时返回 NOT_FOUND；
/// 找到了但配对码不对返回 INVALID_ARGUMENT；配对码已失效返回 FAILED_PRECONDITION。
class RedeemPairingCodeRequest extends $pb.GeneratedMessage {
  factory RedeemPairingCodeRequest({
    $core.String? code,
    $core.String? address,
  }) {
    final result = RedeemPairingCodeRequest._();
    if (code != null) result.code = code;
    if (address != null) result.address = address;
    return result;
  }

  RedeemPairingCodeRequest._();

  factory RedeemPairingCodeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RedeemPairingCodeRequest()..mergeFromBuffer(data, registry);
  factory RedeemPairingCodeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RedeemPairingCodeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RedeemPairingCodeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: RedeemPairingCodeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'address')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RedeemPairingCodeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RedeemPairingCodeRequest copyWith(
          void Function(RedeemPairingCodeRequest) updates) =>
      super.copyWith((message) => updates(message as RedeemPairingCodeRequest))
          as RedeemPairingCodeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RedeemPairingCodeRequest() / RedeemPairingCodeRequest.new instead')
  static RedeemPairingCodeRequest create() => RedeemPairingCodeRequest._();
  static $pb.GeneratedMessage $_createMessage() => RedeemPairingCodeRequest._();
  @$core.override
  RedeemPairingCodeRequest createEmptyInstance() =>
      RedeemPairingCodeRequest._();
  @$core.pragma('dart2js:noInline')
  static RedeemPairingCodeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RedeemPairingCodeRequest>(
          RedeemPairingCodeRequest.$_createMessage);
  static RedeemPairingCodeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  /// 可选：对方配对码下面显示的地址（ip 或 ip:port），不在同一网段时填写
  @$pb.TagNumber(2)
  $core.String get address => $_getSZ(1);
  @$pb.TagNumber(2)
  set address($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAddress() => $_has(1);
  @$pb.TagNumber(2)
  void clearAddress() => $_clearField(2);
}

class RedeemPairingCodeResponse extends $pb.GeneratedMessage {
  factory RedeemPairingCodeResponse({
    Device? peer,
    $core.String? pairingSession,
  }) {
    final result = RedeemPairingCodeResponse._();
    if (peer != null) result.peer = peer;
    if (pairingSession != null) result.pairingSession = pairingSession;
    return result;
  }

  RedeemPairingCodeResponse._();

  factory RedeemPairingCodeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RedeemPairingCodeResponse()..mergeFromBuffer(data, registry);
  factory RedeemPairingCodeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RedeemPairingCodeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RedeemPairingCodeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: RedeemPairingCodeResponse.$_createMessage)
    ..aOM<Device>(1, _omitFieldNames ? '' : 'peer',
        subBuilder: Device.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'pairingSession')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RedeemPairingCodeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RedeemPairingCodeResponse copyWith(
          void Function(RedeemPairingCodeResponse) updates) =>
      super.copyWith((message) => updates(message as RedeemPairingCodeResponse))
          as RedeemPairingCodeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RedeemPairingCodeResponse() / RedeemPairingCodeResponse.new instead')
  static RedeemPairingCodeResponse create() => RedeemPairingCodeResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RedeemPairingCodeResponse._();
  @$core.override
  RedeemPairingCodeResponse createEmptyInstance() =>
      RedeemPairingCodeResponse._();
  @$core.pragma('dart2js:noInline')
  static RedeemPairingCodeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RedeemPairingCodeResponse>(
          RedeemPairingCodeResponse.$_createMessage);
  static RedeemPairingCodeResponse? _defaultInstance;

  /// 返回对端信息供用户肉眼核对指纹，确认后再调 ConfirmPairing
  @$pb.TagNumber(1)
  Device get peer => $_getN(0);
  @$pb.TagNumber(1)
  set peer(Device value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPeer() => $_has(0);
  @$pb.TagNumber(1)
  void clearPeer() => $_clearField(1);
  @$pb.TagNumber(1)
  Device ensurePeer() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get pairingSession => $_getSZ(1);
  @$pb.TagNumber(2)
  set pairingSession($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPairingSession() => $_has(1);
  @$pb.TagNumber(2)
  void clearPairingSession() => $_clearField(2);
}

class ConfirmPairingRequest extends $pb.GeneratedMessage {
  factory ConfirmPairingRequest({
    $core.String? pairingSession,
    $core.bool? accept,
  }) {
    final result = ConfirmPairingRequest._();
    if (pairingSession != null) result.pairingSession = pairingSession;
    if (accept != null) result.accept = accept;
    return result;
  }

  ConfirmPairingRequest._();

  factory ConfirmPairingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmPairingRequest()..mergeFromBuffer(data, registry);
  factory ConfirmPairingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmPairingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmPairingRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ConfirmPairingRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'pairingSession')
    ..aOB(2, _omitFieldNames ? '' : 'accept')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmPairingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmPairingRequest copyWith(
          void Function(ConfirmPairingRequest) updates) =>
      super.copyWith((message) => updates(message as ConfirmPairingRequest))
          as ConfirmPairingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmPairingRequest() / ConfirmPairingRequest.new instead')
  static ConfirmPairingRequest create() => ConfirmPairingRequest._();
  static $pb.GeneratedMessage $_createMessage() => ConfirmPairingRequest._();
  @$core.override
  ConfirmPairingRequest createEmptyInstance() => ConfirmPairingRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmPairingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmPairingRequest>(
          ConfirmPairingRequest.$_createMessage);
  static ConfirmPairingRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get pairingSession => $_getSZ(0);
  @$pb.TagNumber(1)
  set pairingSession($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPairingSession() => $_has(0);
  @$pb.TagNumber(1)
  void clearPairingSession() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get accept => $_getBF(1);
  @$pb.TagNumber(2)
  set accept($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAccept() => $_has(1);
  @$pb.TagNumber(2)
  void clearAccept() => $_clearField(2);
}

/// 附近一台打开了「搜索附近设备」窗口的设备。
class NearbyDevice extends $pb.GeneratedMessage {
  factory NearbyDevice({
    $core.String? id,
    $core.String? name,
    $core.String? platform,
    $core.bool? paired,
  }) {
    final result = NearbyDevice._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (platform != null) result.platform = platform;
    if (paired != null) result.paired = paired;
    return result;
  }

  NearbyDevice._();

  factory NearbyDevice.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NearbyDevice()..mergeFromBuffer(data, registry);
  factory NearbyDevice.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NearbyDevice()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NearbyDevice',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: NearbyDevice.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'platform')
    ..aOB(4, _omitFieldNames ? '' : 'paired')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NearbyDevice clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NearbyDevice copyWith(void Function(NearbyDevice) updates) =>
      super.copyWith((message) => updates(message as NearbyDevice))
          as NearbyDevice;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NearbyDevice() / NearbyDevice.new instead')
  static NearbyDevice create() => NearbyDevice._();
  static $pb.GeneratedMessage $_createMessage() => NearbyDevice._();
  @$core.override
  NearbyDevice createEmptyInstance() => NearbyDevice._();
  @$core.pragma('dart2js:noInline')
  static NearbyDevice getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<NearbyDevice>(
          NearbyDevice.$_createMessage);
  static NearbyDevice? _defaultInstance;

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
  $core.String get platform => $_getSZ(2);
  @$pb.TagNumber(3)
  set platform($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPlatform() => $_has(2);
  @$pb.TagNumber(3)
  void clearPlatform() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get paired => $_getBF(3);
  @$pb.TagNumber(4)
  set paired($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPaired() => $_has(3);
  @$pb.TagNumber(4)
  void clearPaired() => $_clearField(4);
}

class NearbyDevices extends $pb.GeneratedMessage {
  factory NearbyDevices({
    $core.Iterable<NearbyDevice>? devices,
  }) {
    final result = NearbyDevices._();
    if (devices != null) result.devices.addAll(devices);
    return result;
  }

  NearbyDevices._();

  factory NearbyDevices.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NearbyDevices()..mergeFromBuffer(data, registry);
  factory NearbyDevices.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NearbyDevices()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NearbyDevices',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: NearbyDevices.$_createMessage)
    ..pPM<NearbyDevice>(1, _omitFieldNames ? '' : 'devices',
        subBuilder: NearbyDevice.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NearbyDevices clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NearbyDevices copyWith(void Function(NearbyDevices) updates) =>
      super.copyWith((message) => updates(message as NearbyDevices))
          as NearbyDevices;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NearbyDevices() / NearbyDevices.new instead')
  static NearbyDevices create() => NearbyDevices._();
  static $pb.GeneratedMessage $_createMessage() => NearbyDevices._();
  @$core.override
  NearbyDevices createEmptyInstance() => NearbyDevices._();
  @$core.pragma('dart2js:noInline')
  static NearbyDevices getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<NearbyDevices>(
          NearbyDevices.$_createMessage);
  static NearbyDevices? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<NearbyDevice> get devices => $_getList(0);
}

class PairNearbyRequest extends $pb.GeneratedMessage {
  factory PairNearbyRequest({
    $core.String? id,
  }) {
    final result = PairNearbyRequest._();
    if (id != null) result.id = id;
    return result;
  }

  PairNearbyRequest._();

  factory PairNearbyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PairNearbyRequest()..mergeFromBuffer(data, registry);
  factory PairNearbyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PairNearbyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PairNearbyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: PairNearbyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PairNearbyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PairNearbyRequest copyWith(void Function(PairNearbyRequest) updates) =>
      super.copyWith((message) => updates(message as PairNearbyRequest))
          as PairNearbyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PairNearbyRequest() / PairNearbyRequest.new instead')
  static PairNearbyRequest create() => PairNearbyRequest._();
  static $pb.GeneratedMessage $_createMessage() => PairNearbyRequest._();
  @$core.override
  PairNearbyRequest createEmptyInstance() => PairNearbyRequest._();
  @$core.pragma('dart2js:noInline')
  static PairNearbyRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PairNearbyRequest>(
          PairNearbyRequest.$_createMessage);
  static PairNearbyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class UnpairRequest extends $pb.GeneratedMessage {
  factory UnpairRequest({
    $core.String? deviceId,
  }) {
    final result = UnpairRequest._();
    if (deviceId != null) result.deviceId = deviceId;
    return result;
  }

  UnpairRequest._();

  factory UnpairRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnpairRequest()..mergeFromBuffer(data, registry);
  factory UnpairRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnpairRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnpairRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: UnpairRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deviceId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnpairRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnpairRequest copyWith(void Function(UnpairRequest) updates) =>
      super.copyWith((message) => updates(message as UnpairRequest))
          as UnpairRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UnpairRequest() / UnpairRequest.new instead')
  static UnpairRequest create() => UnpairRequest._();
  static $pb.GeneratedMessage $_createMessage() => UnpairRequest._();
  @$core.override
  UnpairRequest createEmptyInstance() => UnpairRequest._();
  @$core.pragma('dart2js:noInline')
  static UnpairRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UnpairRequest>(
          UnpairRequest.$_createMessage);
  static UnpairRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deviceId => $_getSZ(0);
  @$pb.TagNumber(1)
  set deviceId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceId() => $_clearField(1);
}

class ReconnectRequest extends $pb.GeneratedMessage {
  factory ReconnectRequest({
    $core.String? deviceId,
  }) {
    final result = ReconnectRequest._();
    if (deviceId != null) result.deviceId = deviceId;
    return result;
  }

  ReconnectRequest._();

  factory ReconnectRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReconnectRequest()..mergeFromBuffer(data, registry);
  factory ReconnectRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReconnectRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReconnectRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ReconnectRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deviceId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReconnectRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReconnectRequest copyWith(void Function(ReconnectRequest) updates) =>
      super.copyWith((message) => updates(message as ReconnectRequest))
          as ReconnectRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReconnectRequest() / ReconnectRequest.new instead')
  static ReconnectRequest create() => ReconnectRequest._();
  static $pb.GeneratedMessage $_createMessage() => ReconnectRequest._();
  @$core.override
  ReconnectRequest createEmptyInstance() => ReconnectRequest._();
  @$core.pragma('dart2js:noInline')
  static ReconnectRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReconnectRequest>(
          ReconnectRequest.$_createMessage);
  static ReconnectRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deviceId => $_getSZ(0);
  @$pb.TagNumber(1)
  set deviceId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceId() => $_clearField(1);
}

class ReconnectResponse extends $pb.GeneratedMessage {
  factory ReconnectResponse({
    ConnectionKind? kind,
  }) {
    final result = ReconnectResponse._();
    if (kind != null) result.kind = kind;
    return result;
  }

  ReconnectResponse._();

  factory ReconnectResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReconnectResponse()..mergeFromBuffer(data, registry);
  factory ReconnectResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReconnectResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReconnectResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ReconnectResponse.$_createMessage)
    ..aE<ConnectionKind>(1, _omitFieldNames ? '' : 'kind',
        enumValues: ConnectionKind.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReconnectResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReconnectResponse copyWith(void Function(ReconnectResponse) updates) =>
      super.copyWith((message) => updates(message as ReconnectResponse))
          as ReconnectResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReconnectResponse() / ReconnectResponse.new instead')
  static ReconnectResponse create() => ReconnectResponse._();
  static $pb.GeneratedMessage $_createMessage() => ReconnectResponse._();
  @$core.override
  ReconnectResponse createEmptyInstance() => ReconnectResponse._();
  @$core.pragma('dart2js:noInline')
  static ReconnectResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReconnectResponse>(
          ReconnectResponse.$_createMessage);
  static ReconnectResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ConnectionKind get kind => $_getN(0);
  @$pb.TagNumber(1)
  set kind(ConnectionKind value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);
}

class SetDeviceAddressRequest extends $pb.GeneratedMessage {
  factory SetDeviceAddressRequest({
    $core.String? deviceId,
    $core.String? address,
  }) {
    final result = SetDeviceAddressRequest._();
    if (deviceId != null) result.deviceId = deviceId;
    if (address != null) result.address = address;
    return result;
  }

  SetDeviceAddressRequest._();

  factory SetDeviceAddressRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDeviceAddressRequest()..mergeFromBuffer(data, registry);
  factory SetDeviceAddressRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDeviceAddressRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetDeviceAddressRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SetDeviceAddressRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deviceId')
    ..aOS(2, _omitFieldNames ? '' : 'address')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDeviceAddressRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDeviceAddressRequest copyWith(
          void Function(SetDeviceAddressRequest) updates) =>
      super.copyWith((message) => updates(message as SetDeviceAddressRequest))
          as SetDeviceAddressRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetDeviceAddressRequest() / SetDeviceAddressRequest.new instead')
  static SetDeviceAddressRequest create() => SetDeviceAddressRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetDeviceAddressRequest._();
  @$core.override
  SetDeviceAddressRequest createEmptyInstance() => SetDeviceAddressRequest._();
  @$core.pragma('dart2js:noInline')
  static SetDeviceAddressRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetDeviceAddressRequest>(
          SetDeviceAddressRequest.$_createMessage);
  static SetDeviceAddressRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deviceId => $_getSZ(0);
  @$pb.TagNumber(1)
  set deviceId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get address => $_getSZ(1);
  @$pb.TagNumber(2)
  set address($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAddress() => $_has(1);
  @$pb.TagNumber(2)
  void clearAddress() => $_clearField(2);
}

class Config extends $pb.GeneratedMessage {
  factory Config({
    $fixnum.Int64? autoSyncThresholdBytes,
    $fixnum.Int64? historyTtlSeconds,
    $fixnum.Int64? cacheTtlSeconds,
    $core.bool? syncText,
    $core.bool? syncHtml,
    $core.bool? syncImage,
    $core.bool? syncFile,
    $core.bool? autoApplyToClipboard,
    $core.bool? launchAtLogin,
    $core.String? deviceName,
    $core.String? signalingUrl,
    $core.bool? onlyOwnStun,
    $core.String? language,
    $core.bool? lanDisabled,
    ServiceMode? serviceMode,
    $core.String? customSignalingUrl,
    $core.String? officialNoticeAck,
    $core.bool? updateCheckDisabled,
    $core.String? updateSkipVersion,
    $core.bool? quickPasteDisabled,
    $core.String? quickPasteHotkey,
    $core.bool? quickPasteCopyOnly,
    $core.String? receiveDir,
    $core.bool? receiveDisabled,
    $core.bool? receiveNotifyDisabled,
    $core.bool? sendLayoutStacked,
    $core.bool? realtimeSyncDisabled,
    $core.bool? syncBacklog,
    $core.Iterable<$core.String>? syncDisabledPeers,
    $core.String? receiveFrom,
    $fixnum.Int64? everyoneUntilUnix,
    $core.String? displayName,
    $core.String? quickPasteIndexModifier,
    $core.int? sentRetentionDays,
    $core.String? themeId,
    ThemeMode? themeMode,
    $core.bool? themeScanlines,
    $core.int? uiScalePercent,
    $core.bool? keepHistoryForever,
    $core.bool? sharedSpaceEnabled,
    $core.String? sharedSpaceDir,
    $core.String? sharedSpaceSyncMode,
    $core.int? sharedSpaceSyncIntervalMinutes,
    $core.Iterable<$core.String>? sharedSpaceExcludedPeers,
    $core.int? sharedSpaceTrashRetentionDays,
    $fixnum.Int64? sharedSpaceTrashMaxBytes,
    $fixnum.Int64? sharedSpaceMaxFileBytes,
    $core.int? sharedSpaceMaxFiles,
    $core.String? updateChannel,
  }) {
    final result = Config._();
    if (autoSyncThresholdBytes != null)
      result.autoSyncThresholdBytes = autoSyncThresholdBytes;
    if (historyTtlSeconds != null) result.historyTtlSeconds = historyTtlSeconds;
    if (cacheTtlSeconds != null) result.cacheTtlSeconds = cacheTtlSeconds;
    if (syncText != null) result.syncText = syncText;
    if (syncHtml != null) result.syncHtml = syncHtml;
    if (syncImage != null) result.syncImage = syncImage;
    if (syncFile != null) result.syncFile = syncFile;
    if (autoApplyToClipboard != null)
      result.autoApplyToClipboard = autoApplyToClipboard;
    if (launchAtLogin != null) result.launchAtLogin = launchAtLogin;
    if (deviceName != null) result.deviceName = deviceName;
    if (signalingUrl != null) result.signalingUrl = signalingUrl;
    if (onlyOwnStun != null) result.onlyOwnStun = onlyOwnStun;
    if (language != null) result.language = language;
    if (lanDisabled != null) result.lanDisabled = lanDisabled;
    if (serviceMode != null) result.serviceMode = serviceMode;
    if (customSignalingUrl != null)
      result.customSignalingUrl = customSignalingUrl;
    if (officialNoticeAck != null) result.officialNoticeAck = officialNoticeAck;
    if (updateCheckDisabled != null)
      result.updateCheckDisabled = updateCheckDisabled;
    if (updateSkipVersion != null) result.updateSkipVersion = updateSkipVersion;
    if (quickPasteDisabled != null)
      result.quickPasteDisabled = quickPasteDisabled;
    if (quickPasteHotkey != null) result.quickPasteHotkey = quickPasteHotkey;
    if (quickPasteCopyOnly != null)
      result.quickPasteCopyOnly = quickPasteCopyOnly;
    if (receiveDir != null) result.receiveDir = receiveDir;
    if (receiveDisabled != null) result.receiveDisabled = receiveDisabled;
    if (receiveNotifyDisabled != null)
      result.receiveNotifyDisabled = receiveNotifyDisabled;
    if (sendLayoutStacked != null) result.sendLayoutStacked = sendLayoutStacked;
    if (realtimeSyncDisabled != null)
      result.realtimeSyncDisabled = realtimeSyncDisabled;
    if (syncBacklog != null) result.syncBacklog = syncBacklog;
    if (syncDisabledPeers != null)
      result.syncDisabledPeers.addAll(syncDisabledPeers);
    if (receiveFrom != null) result.receiveFrom = receiveFrom;
    if (everyoneUntilUnix != null) result.everyoneUntilUnix = everyoneUntilUnix;
    if (displayName != null) result.displayName = displayName;
    if (quickPasteIndexModifier != null)
      result.quickPasteIndexModifier = quickPasteIndexModifier;
    if (sentRetentionDays != null) result.sentRetentionDays = sentRetentionDays;
    if (themeId != null) result.themeId = themeId;
    if (themeMode != null) result.themeMode = themeMode;
    if (themeScanlines != null) result.themeScanlines = themeScanlines;
    if (uiScalePercent != null) result.uiScalePercent = uiScalePercent;
    if (keepHistoryForever != null)
      result.keepHistoryForever = keepHistoryForever;
    if (sharedSpaceEnabled != null)
      result.sharedSpaceEnabled = sharedSpaceEnabled;
    if (sharedSpaceDir != null) result.sharedSpaceDir = sharedSpaceDir;
    if (sharedSpaceSyncMode != null)
      result.sharedSpaceSyncMode = sharedSpaceSyncMode;
    if (sharedSpaceSyncIntervalMinutes != null)
      result.sharedSpaceSyncIntervalMinutes = sharedSpaceSyncIntervalMinutes;
    if (sharedSpaceExcludedPeers != null)
      result.sharedSpaceExcludedPeers.addAll(sharedSpaceExcludedPeers);
    if (sharedSpaceTrashRetentionDays != null)
      result.sharedSpaceTrashRetentionDays = sharedSpaceTrashRetentionDays;
    if (sharedSpaceTrashMaxBytes != null)
      result.sharedSpaceTrashMaxBytes = sharedSpaceTrashMaxBytes;
    if (sharedSpaceMaxFileBytes != null)
      result.sharedSpaceMaxFileBytes = sharedSpaceMaxFileBytes;
    if (sharedSpaceMaxFiles != null)
      result.sharedSpaceMaxFiles = sharedSpaceMaxFiles;
    if (updateChannel != null) result.updateChannel = updateChannel;
    return result;
  }

  Config._();

  factory Config.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Config()..mergeFromBuffer(data, registry);
  factory Config.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Config()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Config',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: Config.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'autoSyncThresholdBytes')
    ..aInt64(2, _omitFieldNames ? '' : 'historyTtlSeconds')
    ..aInt64(3, _omitFieldNames ? '' : 'cacheTtlSeconds')
    ..aOB(4, _omitFieldNames ? '' : 'syncText')
    ..aOB(5, _omitFieldNames ? '' : 'syncHtml')
    ..aOB(6, _omitFieldNames ? '' : 'syncImage')
    ..aOB(7, _omitFieldNames ? '' : 'syncFile')
    ..aOB(8, _omitFieldNames ? '' : 'autoApplyToClipboard')
    ..aOB(9, _omitFieldNames ? '' : 'launchAtLogin')
    ..aOS(10, _omitFieldNames ? '' : 'deviceName')
    ..aOS(11, _omitFieldNames ? '' : 'signalingUrl')
    ..aOB(12, _omitFieldNames ? '' : 'onlyOwnStun')
    ..aOS(13, _omitFieldNames ? '' : 'language')
    ..aOB(14, _omitFieldNames ? '' : 'lanDisabled')
    ..aE<ServiceMode>(15, _omitFieldNames ? '' : 'serviceMode',
        enumValues: ServiceMode.values)
    ..aOS(16, _omitFieldNames ? '' : 'customSignalingUrl')
    ..aOS(17, _omitFieldNames ? '' : 'officialNoticeAck')
    ..aOB(18, _omitFieldNames ? '' : 'updateCheckDisabled')
    ..aOS(19, _omitFieldNames ? '' : 'updateSkipVersion')
    ..aOB(20, _omitFieldNames ? '' : 'quickPasteDisabled')
    ..aOS(21, _omitFieldNames ? '' : 'quickPasteHotkey')
    ..aOB(22, _omitFieldNames ? '' : 'quickPasteCopyOnly')
    ..aOS(23, _omitFieldNames ? '' : 'receiveDir')
    ..aOB(24, _omitFieldNames ? '' : 'receiveDisabled')
    ..aOB(25, _omitFieldNames ? '' : 'receiveNotifyDisabled')
    ..aOB(26, _omitFieldNames ? '' : 'sendLayoutStacked')
    ..aOB(27, _omitFieldNames ? '' : 'realtimeSyncDisabled')
    ..aOB(28, _omitFieldNames ? '' : 'syncBacklog')
    ..pPS(29, _omitFieldNames ? '' : 'syncDisabledPeers')
    ..aOS(30, _omitFieldNames ? '' : 'receiveFrom')
    ..aInt64(31, _omitFieldNames ? '' : 'everyoneUntilUnix')
    ..aOS(32, _omitFieldNames ? '' : 'displayName')
    ..aOS(33, _omitFieldNames ? '' : 'quickPasteIndexModifier')
    ..aI(34, _omitFieldNames ? '' : 'sentRetentionDays')
    ..aOS(35, _omitFieldNames ? '' : 'themeId')
    ..aE<ThemeMode>(36, _omitFieldNames ? '' : 'themeMode',
        enumValues: ThemeMode.values)
    ..aOB(37, _omitFieldNames ? '' : 'themeScanlines')
    ..aI(38, _omitFieldNames ? '' : 'uiScalePercent')
    ..aOB(39, _omitFieldNames ? '' : 'keepHistoryForever')
    ..aOB(40, _omitFieldNames ? '' : 'sharedSpaceEnabled')
    ..aOS(41, _omitFieldNames ? '' : 'sharedSpaceDir')
    ..aOS(42, _omitFieldNames ? '' : 'sharedSpaceSyncMode')
    ..aI(43, _omitFieldNames ? '' : 'sharedSpaceSyncIntervalMinutes')
    ..pPS(44, _omitFieldNames ? '' : 'sharedSpaceExcludedPeers')
    ..aI(45, _omitFieldNames ? '' : 'sharedSpaceTrashRetentionDays')
    ..aInt64(46, _omitFieldNames ? '' : 'sharedSpaceTrashMaxBytes')
    ..aInt64(47, _omitFieldNames ? '' : 'sharedSpaceMaxFileBytes')
    ..aI(48, _omitFieldNames ? '' : 'sharedSpaceMaxFiles')
    ..aOS(50, _omitFieldNames ? '' : 'updateChannel')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Config clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Config copyWith(void Function(Config) updates) =>
      super.copyWith((message) => updates(message as Config)) as Config;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Config() / Config.new instead')
  static Config create() => Config._();
  static $pb.GeneratedMessage $_createMessage() => Config._();
  @$core.override
  Config createEmptyInstance() => Config._();
  @$core.pragma('dart2js:noInline')
  static Config getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Config>(Config.$_createMessage);
  static Config? _defaultInstance;

  /// 小于此值自动预取，大于此值只同步元数据等用户手动拉取
  @$pb.TagNumber(1)
  $fixnum.Int64 get autoSyncThresholdBytes => $_getI64(0);
  @$pb.TagNumber(1)
  set autoSyncThresholdBytes($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAutoSyncThresholdBytes() => $_has(0);
  @$pb.TagNumber(1)
  void clearAutoSyncThresholdBytes() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get historyTtlSeconds => $_getI64(1);
  @$pb.TagNumber(2)
  set historyTtlSeconds($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHistoryTtlSeconds() => $_has(1);
  @$pb.TagNumber(2)
  void clearHistoryTtlSeconds() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get cacheTtlSeconds => $_getI64(2);
  @$pb.TagNumber(3)
  set cacheTtlSeconds($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCacheTtlSeconds() => $_has(2);
  @$pb.TagNumber(3)
  void clearCacheTtlSeconds() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get syncText => $_getBF(3);
  @$pb.TagNumber(4)
  set syncText($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSyncText() => $_has(3);
  @$pb.TagNumber(4)
  void clearSyncText() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get syncHtml => $_getBF(4);
  @$pb.TagNumber(5)
  set syncHtml($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSyncHtml() => $_has(4);
  @$pb.TagNumber(5)
  void clearSyncHtml() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get syncImage => $_getBF(5);
  @$pb.TagNumber(6)
  set syncImage($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSyncImage() => $_has(5);
  @$pb.TagNumber(6)
  void clearSyncImage() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get syncFile => $_getBF(6);
  @$pb.TagNumber(7)
  set syncFile($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSyncFile() => $_has(6);
  @$pb.TagNumber(7)
  void clearSyncFile() => $_clearField(7);

  /// 收到对端内容后是否自动覆盖本机剪贴板
  @$pb.TagNumber(8)
  $core.bool get autoApplyToClipboard => $_getBF(7);
  @$pb.TagNumber(8)
  set autoApplyToClipboard($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasAutoApplyToClipboard() => $_has(7);
  @$pb.TagNumber(8)
  void clearAutoApplyToClipboard() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get launchAtLogin => $_getBF(8);
  @$pb.TagNumber(9)
  set launchAtLogin($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasLaunchAtLogin() => $_has(8);
  @$pb.TagNumber(9)
  void clearLaunchAtLogin() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get deviceName => $_getSZ(9);
  @$pb.TagNumber(10)
  set deviceName($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasDeviceName() => $_has(9);
  @$pb.TagNumber(10)
  void clearDeviceName() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get signalingUrl => $_getSZ(10);
  @$pb.TagNumber(11)
  set signalingUrl($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasSignalingUrl() => $_has(10);
  @$pb.TagNumber(11)
  void clearSignalingUrl() => $_clearField(11);

  /// 只用自己的服务器探测网络出口，不用公共 STUN 服务器。
  /// 默认 false（即允许公共服务器）：旧版界面不发这个字段时，不会被误关掉。
  @$pb.TagNumber(12)
  $core.bool get onlyOwnStun => $_getBF(11);
  @$pb.TagNumber(12)
  set onlyOwnStun($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(12)
  $core.bool hasOnlyOwnStun() => $_has(11);
  @$pb.TagNumber(12)
  void clearOnlyOwnStun() => $_clearField(12);

  /// 界面语言：空字符串表示跟随系统；否则是 "zh-Hans"、"zh-Hant-TW"、"zh-Hant-HK"、"en"、"ja" 之一。
  /// 存在后台服务这里而不是界面里：Windows 的托盘菜单由后台服务画，也要跟着变。
  @$pb.TagNumber(13)
  $core.String get language => $_getSZ(12);
  @$pb.TagNumber(13)
  set language($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasLanguage() => $_has(12);
  @$pb.TagNumber(13)
  void clearLanguage() => $_clearField(13);

  /// 不在局域网里查找设备、也不接受局域网里的配对请求。
  /// 默认 false（即开启）：写成反向的，旧配置不用迁移。
  @$pb.TagNumber(14)
  $core.bool get lanDisabled => $_getBF(13);
  @$pb.TagNumber(14)
  set lanDisabled($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasLanDisabled() => $_has(13);
  @$pb.TagNumber(14)
  void clearLanDisabled() => $_clearField(14);

  /// Official service is opt-in; remembered custom URLs are inactive otherwise.
  @$pb.TagNumber(15)
  ServiceMode get serviceMode => $_getN(14);
  @$pb.TagNumber(15)
  set serviceMode(ServiceMode value) => $_setField(15, value);
  @$pb.TagNumber(15)
  $core.bool hasServiceMode() => $_has(14);
  @$pb.TagNumber(15)
  void clearServiceMode() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.String get customSignalingUrl => $_getSZ(15);
  @$pb.TagNumber(16)
  set customSignalingUrl($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasCustomSignalingUrl() => $_has(15);
  @$pb.TagNumber(16)
  void clearCustomSignalingUrl() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.String get officialNoticeAck => $_getSZ(16);
  @$pb.TagNumber(17)
  set officialNoticeAck($core.String value) => $_setString(16, value);
  @$pb.TagNumber(17)
  $core.bool hasOfficialNoticeAck() => $_has(16);
  @$pb.TagNumber(17)
  void clearOfficialNoticeAck() => $_clearField(17);

  /// 不自动检查更新。写成反向的：旧配置没有这一项时就是开启
  @$pb.TagNumber(18)
  $core.bool get updateCheckDisabled => $_getBF(17);
  @$pb.TagNumber(18)
  set updateCheckDisabled($core.bool value) => $_setBool(17, value);
  @$pb.TagNumber(18)
  $core.bool hasUpdateCheckDisabled() => $_has(17);
  @$pb.TagNumber(18)
  void clearUpdateCheckDisabled() => $_clearField(18);

  /// 用户选择跳过的版本，自动检查不再提示它；手动检查照常显示
  @$pb.TagNumber(19)
  $core.String get updateSkipVersion => $_getSZ(18);
  @$pb.TagNumber(19)
  set updateSkipVersion($core.String value) => $_setString(18, value);
  @$pb.TagNumber(19)
  $core.bool hasUpdateSkipVersion() => $_has(18);
  @$pb.TagNumber(19)
  void clearUpdateSkipVersion() => $_clearField(19);

  /// 关掉快捷粘贴窗口。写成反向的：旧配置没有这一项时就是开启
  @$pb.TagNumber(20)
  $core.bool get quickPasteDisabled => $_getBF(19);
  @$pb.TagNumber(20)
  set quickPasteDisabled($core.bool value) => $_setBool(19, value);
  @$pb.TagNumber(20)
  $core.bool hasQuickPasteDisabled() => $_has(19);
  @$pb.TagNumber(20)
  void clearQuickPasteDisabled() => $_clearField(20);

  /// 快捷键，如 "alt+v"、"ctrl+alt+v"，修饰键按 ctrl、alt、shift、meta 的顺序。
  /// 空字符串表示默认：Mac 上 ⌥V，其他平台 Alt+V
  @$pb.TagNumber(21)
  $core.String get quickPasteHotkey => $_getSZ(20);
  @$pb.TagNumber(21)
  set quickPasteHotkey($core.String value) => $_setString(20, value);
  @$pb.TagNumber(21)
  $core.bool hasQuickPasteHotkey() => $_has(20);
  @$pb.TagNumber(21)
  void clearQuickPasteHotkey() => $_clearField(21);

  /// 选中后只放进剪贴板，不模拟粘贴
  @$pb.TagNumber(22)
  $core.bool get quickPasteCopyOnly => $_getBF(21);
  @$pb.TagNumber(22)
  set quickPasteCopyOnly($core.bool value) => $_setBool(21, value);
  @$pb.TagNumber(22)
  $core.bool hasQuickPasteCopyOnly() => $_has(21);
  @$pb.TagNumber(22)
  void clearQuickPasteCopyOnly() => $_clearField(22);

  /// 隔空传送收到的文件存到哪里。空字符串表示系统的「下载」文件夹
  @$pb.TagNumber(23)
  $core.String get receiveDir => $_getSZ(22);
  @$pb.TagNumber(23)
  set receiveDir($core.String value) => $_setString(22, value);
  @$pb.TagNumber(23)
  $core.bool hasReceiveDir() => $_has(22);
  @$pb.TagNumber(23)
  void clearReceiveDir() => $_clearField(23);

  /// 不接收其他设备发来的文件。写成反向的：旧配置没有这一项时就是开启
  @$pb.TagNumber(24)
  $core.bool get receiveDisabled => $_getBF(23);
  @$pb.TagNumber(24)
  set receiveDisabled($core.bool value) => $_setBool(23, value);
  @$pb.TagNumber(24)
  $core.bool hasReceiveDisabled() => $_has(23);
  @$pb.TagNumber(24)
  void clearReceiveDisabled() => $_clearField(24);

  /// 收到文件时不发系统通知
  @$pb.TagNumber(25)
  $core.bool get receiveNotifyDisabled => $_getBF(24);
  @$pb.TagNumber(25)
  set receiveNotifyDisabled($core.bool value) => $_setBool(24, value);
  @$pb.TagNumber(25)
  $core.bool hasReceiveNotifyDisabled() => $_has(24);
  @$pb.TagNumber(25)
  void clearReceiveNotifyDisabled() => $_clearField(25);

  /// 隔空传送页里，传输列表放在雷达下面（上下排）。默认 false：放在雷达右边（左右排）
  @$pb.TagNumber(26)
  $core.bool get sendLayoutStacked => $_getBF(25);
  @$pb.TagNumber(26)
  set sendLayoutStacked($core.bool value) => $_setBool(25, value);
  @$pb.TagNumber(26)
  $core.bool hasSendLayoutStacked() => $_has(25);
  @$pb.TagNumber(26)
  void clearSendLayoutStacked() => $_clearField(26);

  @$pb.TagNumber(27)
  $core.bool get realtimeSyncDisabled => $_getBF(26);
  @$pb.TagNumber(27)
  set realtimeSyncDisabled($core.bool value) => $_setBool(26, value);
  @$pb.TagNumber(27)
  $core.bool hasRealtimeSyncDisabled() => $_has(26);
  @$pb.TagNumber(27)
  void clearRealtimeSyncDisabled() => $_clearField(27);

  @$pb.TagNumber(28)
  $core.bool get syncBacklog => $_getBF(27);
  @$pb.TagNumber(28)
  set syncBacklog($core.bool value) => $_setBool(27, value);
  @$pb.TagNumber(28)
  $core.bool hasSyncBacklog() => $_has(27);
  @$pb.TagNumber(28)
  void clearSyncBacklog() => $_clearField(28);

  @$pb.TagNumber(29)
  $pb.PbList<$core.String> get syncDisabledPeers => $_getList(28);

  /// 谁可以给我发文件（2.6.0）："off"（均不允许）、"friends"（仅限好友，默认）、"everyone"（所有人）。
  /// 只管别人；自己设备之间的发送看 receive_disabled
  @$pb.TagNumber(30)
  $core.String get receiveFrom => $_getSZ(29);
  @$pb.TagNumber(30)
  set receiveFrom($core.String value) => $_setString(29, value);
  @$pb.TagNumber(30)
  $core.bool hasReceiveFrom() => $_has(29);
  @$pb.TagNumber(30)
  void clearReceiveFrom() => $_clearField(30);

  /// 「所有人」在这个时间自动回到「仅限好友」，Unix 秒。打开「所有人」时由后台服务填上
  @$pb.TagNumber(31)
  $fixnum.Int64 get everyoneUntilUnix => $_getI64(30);
  @$pb.TagNumber(31)
  set everyoneUntilUnix($fixnum.Int64 value) => $_setInt64(30, value);
  @$pb.TagNumber(31)
  $core.bool hasEveryoneUntilUnix() => $_has(30);
  @$pb.TagNumber(31)
  void clearEveryoneUntilUnix() => $_clearField(31);

  /// 好友看到的名字，空表示系统的用户全名
  @$pb.TagNumber(32)
  $core.String get displayName => $_getSZ(31);
  @$pb.TagNumber(32)
  set displayName($core.String value) => $_setString(31, value);
  @$pb.TagNumber(32)
  $core.bool hasDisplayName() => $_has(31);
  @$pb.TagNumber(32)
  void clearDisplayName() => $_clearField(32);

  /// 快捷粘贴窗口里按住哪个修饰键再按 1–9 粘贴对应的那一条（2.6.3）："alt"、"meta"、"ctrl"。
  /// 空字符串表示默认：各平台都是 alt（Mac 上是 ⌥）
  @$pb.TagNumber(33)
  $core.String get quickPasteIndexModifier => $_getSZ(32);
  @$pb.TagNumber(33)
  set quickPasteIndexModifier($core.String value) => $_setString(32, value);
  @$pb.TagNumber(33)
  $core.bool hasQuickPasteIndexModifier() => $_has(32);
  @$pb.TagNumber(33)
  void clearQuickPasteIndexModifier() => $_clearField(33);

  /// 手机上「发送记录」显示最近几天的发出内容（2.7.2）：0 或空表示默认 3 天
  @$pb.TagNumber(34)
  $core.int get sentRetentionDays => $_getIZ(33);
  @$pb.TagNumber(34)
  set sentRetentionDays($core.int value) => $_setSignedInt32(33, value);
  @$pb.TagNumber(34)
  $core.bool hasSentRetentionDays() => $_has(33);
  @$pb.TagNumber(34)
  void clearSentRetentionDays() => $_clearField(34);

  /// 用哪套主题（design/themes.md）：空字符串表示默认主题，否则是 ListThemes 里的 id
  @$pb.TagNumber(35)
  $core.String get themeId => $_getSZ(34);
  @$pb.TagNumber(35)
  set themeId($core.String value) => $_setString(34, value);
  @$pb.TagNumber(35)
  $core.bool hasThemeId() => $_has(34);
  @$pb.TagNumber(35)
  void clearThemeId() => $_clearField(35);

  @$pb.TagNumber(36)
  ThemeMode get themeMode => $_getN(35);
  @$pb.TagNumber(36)
  set themeMode(ThemeMode value) => $_setField(36, value);
  @$pb.TagNumber(36)
  $core.bool hasThemeMode() => $_has(35);
  @$pb.TagNumber(36)
  void clearThemeMode() => $_clearField(36);

  /// 像素主题的 CRT 扫描线效果，默认关
  @$pb.TagNumber(37)
  $core.bool get themeScanlines => $_getBF(36);
  @$pb.TagNumber(37)
  set themeScanlines($core.bool value) => $_setBool(36, value);
  @$pb.TagNumber(37)
  $core.bool hasThemeScanlines() => $_has(36);
  @$pb.TagNumber(37)
  void clearThemeScanlines() => $_clearField(37);

  /// 电脑上整个界面（文字、图标、间距、窗口）放大或缩小的百分比（2.13.1）：
  /// 90、100、110、125、150 之一，其他值归到最近的一档。0 表示没设置：
  /// 旧界面不带这一项时不改；读出来时 0 就是 100%。手机跟随系统的字体大小，不用这一项
  @$pb.TagNumber(38)
  $core.int get uiScalePercent => $_getIZ(37);
  @$pb.TagNumber(38)
  set uiScalePercent($core.int value) => $_setSignedInt32(37, value);
  @$pb.TagNumber(38)
  $core.bool hasUiScalePercent() => $_has(37);
  @$pb.TagNumber(38)
  void clearUiScalePercent() => $_clearField(38);

  /// 保留复制记录及其缓存。旧界面不带这一项时保留原设置。
  @$pb.TagNumber(39)
  $core.bool get keepHistoryForever => $_getBF(38);
  @$pb.TagNumber(39)
  set keepHistoryForever($core.bool value) => $_setBool(38, value);
  @$pb.TagNumber(39)
  $core.bool hasKeepHistoryForever() => $_has(38);
  @$pb.TagNumber(39)
  void clearKeepHistoryForever() => $_clearField(39);

  /// 共享空间配置（design/shared-space.md）
  @$pb.TagNumber(40)
  $core.bool get sharedSpaceEnabled => $_getBF(39);
  @$pb.TagNumber(40)
  set sharedSpaceEnabled($core.bool value) => $_setBool(39, value);
  @$pb.TagNumber(40)
  $core.bool hasSharedSpaceEnabled() => $_has(39);
  @$pb.TagNumber(40)
  void clearSharedSpaceEnabled() => $_clearField(40);

  @$pb.TagNumber(41)
  $core.String get sharedSpaceDir => $_getSZ(40);
  @$pb.TagNumber(41)
  set sharedSpaceDir($core.String value) => $_setString(40, value);
  @$pb.TagNumber(41)
  $core.bool hasSharedSpaceDir() => $_has(40);
  @$pb.TagNumber(41)
  void clearSharedSpaceDir() => $_clearField(41);

  @$pb.TagNumber(42)
  $core.String get sharedSpaceSyncMode => $_getSZ(41);
  @$pb.TagNumber(42)
  set sharedSpaceSyncMode($core.String value) => $_setString(41, value);
  @$pb.TagNumber(42)
  $core.bool hasSharedSpaceSyncMode() => $_has(41);
  @$pb.TagNumber(42)
  void clearSharedSpaceSyncMode() => $_clearField(42);

  @$pb.TagNumber(43)
  $core.int get sharedSpaceSyncIntervalMinutes => $_getIZ(42);
  @$pb.TagNumber(43)
  set sharedSpaceSyncIntervalMinutes($core.int value) =>
      $_setSignedInt32(42, value);
  @$pb.TagNumber(43)
  $core.bool hasSharedSpaceSyncIntervalMinutes() => $_has(42);
  @$pb.TagNumber(43)
  void clearSharedSpaceSyncIntervalMinutes() => $_clearField(43);

  @$pb.TagNumber(44)
  $pb.PbList<$core.String> get sharedSpaceExcludedPeers => $_getList(43);

  @$pb.TagNumber(45)
  $core.int get sharedSpaceTrashRetentionDays => $_getIZ(44);
  @$pb.TagNumber(45)
  set sharedSpaceTrashRetentionDays($core.int value) =>
      $_setSignedInt32(44, value);
  @$pb.TagNumber(45)
  $core.bool hasSharedSpaceTrashRetentionDays() => $_has(44);
  @$pb.TagNumber(45)
  void clearSharedSpaceTrashRetentionDays() => $_clearField(45);

  @$pb.TagNumber(46)
  $fixnum.Int64 get sharedSpaceTrashMaxBytes => $_getI64(45);
  @$pb.TagNumber(46)
  set sharedSpaceTrashMaxBytes($fixnum.Int64 value) => $_setInt64(45, value);
  @$pb.TagNumber(46)
  $core.bool hasSharedSpaceTrashMaxBytes() => $_has(45);
  @$pb.TagNumber(46)
  void clearSharedSpaceTrashMaxBytes() => $_clearField(46);

  @$pb.TagNumber(47)
  $fixnum.Int64 get sharedSpaceMaxFileBytes => $_getI64(46);
  @$pb.TagNumber(47)
  set sharedSpaceMaxFileBytes($fixnum.Int64 value) => $_setInt64(46, value);
  @$pb.TagNumber(47)
  $core.bool hasSharedSpaceMaxFileBytes() => $_has(46);
  @$pb.TagNumber(47)
  void clearSharedSpaceMaxFileBytes() => $_clearField(47);

  @$pb.TagNumber(48)
  $core.int get sharedSpaceMaxFiles => $_getIZ(47);
  @$pb.TagNumber(48)
  set sharedSpaceMaxFiles($core.int value) => $_setSignedInt32(47, value);
  @$pb.TagNumber(48)
  $core.bool hasSharedSpaceMaxFiles() => $_has(47);
  @$pb.TagNumber(48)
  void clearSharedSpaceMaxFiles() => $_clearField(48);

  /// 更新通道：空或 "stable" 表示只接收正式版；"beta" 表示接收内测版（同时接收更新的正式版）。
  /// 字段号跳过 40–48，避免与共享空间分支的 Config 字段冲突。
  @$pb.TagNumber(50)
  $core.String get updateChannel => $_getSZ(48);
  @$pb.TagNumber(50)
  set updateChannel($core.String value) => $_setString(48, value);
  @$pb.TagNumber(50)
  $core.bool hasUpdateChannel() => $_has(48);
  @$pb.TagNumber(50)
  void clearUpdateChannel() => $_clearField(50);
}

class OfficialUsage extends $pb.GeneratedMessage {
  factory OfficialUsage({
    $core.bool? available,
    $core.String? day,
    $core.String? quotaGroup,
    $fixnum.Int64? uploadBytes,
    $fixnum.Int64? downloadBytes,
    $fixnum.Int64? limitBytes,
    $fixnum.Int64? remainingBytes,
    $fixnum.Int64? resetAtUnix,
    $fixnum.Int64? updatedAtUnix,
    $core.String? reason,
  }) {
    final result = OfficialUsage._();
    if (available != null) result.available = available;
    if (day != null) result.day = day;
    if (quotaGroup != null) result.quotaGroup = quotaGroup;
    if (uploadBytes != null) result.uploadBytes = uploadBytes;
    if (downloadBytes != null) result.downloadBytes = downloadBytes;
    if (limitBytes != null) result.limitBytes = limitBytes;
    if (remainingBytes != null) result.remainingBytes = remainingBytes;
    if (resetAtUnix != null) result.resetAtUnix = resetAtUnix;
    if (updatedAtUnix != null) result.updatedAtUnix = updatedAtUnix;
    if (reason != null) result.reason = reason;
    return result;
  }

  OfficialUsage._();

  factory OfficialUsage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OfficialUsage()..mergeFromBuffer(data, registry);
  factory OfficialUsage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OfficialUsage()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OfficialUsage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: OfficialUsage.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'available')
    ..aOS(2, _omitFieldNames ? '' : 'day')
    ..aOS(3, _omitFieldNames ? '' : 'quotaGroup')
    ..aInt64(4, _omitFieldNames ? '' : 'uploadBytes')
    ..aInt64(5, _omitFieldNames ? '' : 'downloadBytes')
    ..aInt64(6, _omitFieldNames ? '' : 'limitBytes')
    ..aInt64(7, _omitFieldNames ? '' : 'remainingBytes')
    ..aInt64(8, _omitFieldNames ? '' : 'resetAtUnix')
    ..aInt64(9, _omitFieldNames ? '' : 'updatedAtUnix')
    ..aOS(10, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OfficialUsage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OfficialUsage copyWith(void Function(OfficialUsage) updates) =>
      super.copyWith((message) => updates(message as OfficialUsage))
          as OfficialUsage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OfficialUsage() / OfficialUsage.new instead')
  static OfficialUsage create() => OfficialUsage._();
  static $pb.GeneratedMessage $_createMessage() => OfficialUsage._();
  @$core.override
  OfficialUsage createEmptyInstance() => OfficialUsage._();
  @$core.pragma('dart2js:noInline')
  static OfficialUsage getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OfficialUsage>(
          OfficialUsage.$_createMessage);
  static OfficialUsage? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get available => $_getBF(0);
  @$pb.TagNumber(1)
  set available($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAvailable() => $_has(0);
  @$pb.TagNumber(1)
  void clearAvailable() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get day => $_getSZ(1);
  @$pb.TagNumber(2)
  set day($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDay() => $_has(1);
  @$pb.TagNumber(2)
  void clearDay() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get quotaGroup => $_getSZ(2);
  @$pb.TagNumber(3)
  set quotaGroup($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasQuotaGroup() => $_has(2);
  @$pb.TagNumber(3)
  void clearQuotaGroup() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get uploadBytes => $_getI64(3);
  @$pb.TagNumber(4)
  set uploadBytes($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUploadBytes() => $_has(3);
  @$pb.TagNumber(4)
  void clearUploadBytes() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get downloadBytes => $_getI64(4);
  @$pb.TagNumber(5)
  set downloadBytes($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDownloadBytes() => $_has(4);
  @$pb.TagNumber(5)
  void clearDownloadBytes() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get limitBytes => $_getI64(5);
  @$pb.TagNumber(6)
  set limitBytes($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLimitBytes() => $_has(5);
  @$pb.TagNumber(6)
  void clearLimitBytes() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get remainingBytes => $_getI64(6);
  @$pb.TagNumber(7)
  set remainingBytes($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRemainingBytes() => $_has(6);
  @$pb.TagNumber(7)
  void clearRemainingBytes() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get resetAtUnix => $_getI64(7);
  @$pb.TagNumber(8)
  set resetAtUnix($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasResetAtUnix() => $_has(7);
  @$pb.TagNumber(8)
  void clearResetAtUnix() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get updatedAtUnix => $_getI64(8);
  @$pb.TagNumber(9)
  set updatedAtUnix($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasUpdatedAtUnix() => $_has(8);
  @$pb.TagNumber(9)
  void clearUpdatedAtUnix() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get reason => $_getSZ(9);
  @$pb.TagNumber(10)
  set reason($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasReason() => $_has(9);
  @$pb.TagNumber(10)
  void clearReason() => $_clearField(10);
}

/// 最近一轮网络出口探测的结果。
class NetworkInfo extends $pb.GeneratedMessage {
  factory NetworkInfo({
    $core.int? localPort,
    $core.Iterable<NetworkEgress>? egresses,
    $core.int? probed,
    $core.int? answered,
    $fixnum.Int64? probedAtUnix,
    LanInfo? lan,
  }) {
    final result = NetworkInfo._();
    if (localPort != null) result.localPort = localPort;
    if (egresses != null) result.egresses.addAll(egresses);
    if (probed != null) result.probed = probed;
    if (answered != null) result.answered = answered;
    if (probedAtUnix != null) result.probedAtUnix = probedAtUnix;
    if (lan != null) result.lan = lan;
    return result;
  }

  NetworkInfo._();

  factory NetworkInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NetworkInfo()..mergeFromBuffer(data, registry);
  factory NetworkInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NetworkInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NetworkInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: NetworkInfo.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'localPort')
    ..pPM<NetworkEgress>(2, _omitFieldNames ? '' : 'egresses',
        subBuilder: NetworkEgress.$_createMessage)
    ..aI(3, _omitFieldNames ? '' : 'probed')
    ..aI(4, _omitFieldNames ? '' : 'answered')
    ..aInt64(5, _omitFieldNames ? '' : 'probedAtUnix')
    ..aOM<LanInfo>(6, _omitFieldNames ? '' : 'lan',
        subBuilder: LanInfo.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NetworkInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NetworkInfo copyWith(void Function(NetworkInfo) updates) =>
      super.copyWith((message) => updates(message as NetworkInfo))
          as NetworkInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NetworkInfo() / NetworkInfo.new instead')
  static NetworkInfo create() => NetworkInfo._();
  static $pb.GeneratedMessage $_createMessage() => NetworkInfo._();
  @$core.override
  NetworkInfo createEmptyInstance() => NetworkInfo._();
  @$core.pragma('dart2js:noInline')
  static NetworkInfo getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<NetworkInfo>(
          NetworkInfo.$_createMessage);
  static NetworkInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get localPort => $_getIZ(0);
  @$pb.TagNumber(1)
  set localPort($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLocalPort() => $_has(0);
  @$pb.TagNumber(1)
  void clearLocalPort() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<NetworkEgress> get egresses => $_getList(1);

  @$pb.TagNumber(3)
  $core.int get probed => $_getIZ(2);
  @$pb.TagNumber(3)
  set probed($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasProbed() => $_has(2);
  @$pb.TagNumber(3)
  void clearProbed() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get answered => $_getIZ(3);
  @$pb.TagNumber(4)
  set answered($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAnswered() => $_has(3);
  @$pb.TagNumber(4)
  void clearAnswered() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get probedAtUnix => $_getI64(4);
  @$pb.TagNumber(5)
  set probedAtUnix($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasProbedAtUnix() => $_has(4);
  @$pb.TagNumber(5)
  void clearProbedAtUnix() => $_clearField(5);

  @$pb.TagNumber(6)
  LanInfo get lan => $_getN(5);
  @$pb.TagNumber(6)
  set lan(LanInfo value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasLan() => $_has(5);
  @$pb.TagNumber(6)
  void clearLan() => $_clearField(6);
  @$pb.TagNumber(6)
  LanInfo ensureLan() => $_ensure(5);
}

/// 局域网直连的诊断信息，见 pasteferry-cli nat。
class LanInfo extends $pb.GeneratedMessage {
  factory LanInfo({
    $core.bool? enabled,
    $core.int? port,
    $core.Iterable<$core.String>? localAddresses,
    $core.int? discovered,
    $core.Iterable<LanPeer>? peers,
    $core.bool? blocked,
  }) {
    final result = LanInfo._();
    if (enabled != null) result.enabled = enabled;
    if (port != null) result.port = port;
    if (localAddresses != null) result.localAddresses.addAll(localAddresses);
    if (discovered != null) result.discovered = discovered;
    if (peers != null) result.peers.addAll(peers);
    if (blocked != null) result.blocked = blocked;
    return result;
  }

  LanInfo._();

  factory LanInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LanInfo()..mergeFromBuffer(data, registry);
  factory LanInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LanInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LanInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: LanInfo.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'enabled')
    ..aI(2, _omitFieldNames ? '' : 'port')
    ..pPS(3, _omitFieldNames ? '' : 'localAddresses')
    ..aI(4, _omitFieldNames ? '' : 'discovered')
    ..pPM<LanPeer>(5, _omitFieldNames ? '' : 'peers',
        subBuilder: LanPeer.$_createMessage)
    ..aOB(6, _omitFieldNames ? '' : 'blocked')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LanInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LanInfo copyWith(void Function(LanInfo) updates) =>
      super.copyWith((message) => updates(message as LanInfo)) as LanInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LanInfo() / LanInfo.new instead')
  static LanInfo create() => LanInfo._();
  static $pb.GeneratedMessage $_createMessage() => LanInfo._();
  @$core.override
  LanInfo createEmptyInstance() => LanInfo._();
  @$core.pragma('dart2js:noInline')
  static LanInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LanInfo>(LanInfo.$_createMessage);
  static LanInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get enabled => $_getBF(0);
  @$pb.TagNumber(1)
  set enabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearEnabled() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get port => $_getIZ(1);
  @$pb.TagNumber(2)
  set port($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPort() => $_has(1);
  @$pb.TagNumber(2)
  void clearPort() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get localAddresses => $_getList(2);

  @$pb.TagNumber(4)
  $core.int get discovered => $_getIZ(3);
  @$pb.TagNumber(4)
  set discovered($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDiscovered() => $_has(3);
  @$pb.TagNumber(4)
  void clearDiscovered() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<LanPeer> get peers => $_getList(4);

  @$pb.TagNumber(6)
  $core.bool get blocked => $_getBF(5);
  @$pb.TagNumber(6)
  set blocked($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasBlocked() => $_has(5);
  @$pb.TagNumber(6)
  void clearBlocked() => $_clearField(6);
}

class LanPeer extends $pb.GeneratedMessage {
  factory LanPeer({
    $core.String? deviceId,
    $core.String? deviceName,
    $core.bool? reachable,
    $core.String? address,
    $core.Iterable<$core.String>? knownAddresses,
    $fixnum.Int64? lastSeenUnix,
  }) {
    final result = LanPeer._();
    if (deviceId != null) result.deviceId = deviceId;
    if (deviceName != null) result.deviceName = deviceName;
    if (reachable != null) result.reachable = reachable;
    if (address != null) result.address = address;
    if (knownAddresses != null) result.knownAddresses.addAll(knownAddresses);
    if (lastSeenUnix != null) result.lastSeenUnix = lastSeenUnix;
    return result;
  }

  LanPeer._();

  factory LanPeer.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LanPeer()..mergeFromBuffer(data, registry);
  factory LanPeer.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LanPeer()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LanPeer',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: LanPeer.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deviceId')
    ..aOS(2, _omitFieldNames ? '' : 'deviceName')
    ..aOB(3, _omitFieldNames ? '' : 'reachable')
    ..aOS(4, _omitFieldNames ? '' : 'address')
    ..pPS(5, _omitFieldNames ? '' : 'knownAddresses')
    ..aInt64(6, _omitFieldNames ? '' : 'lastSeenUnix')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LanPeer clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LanPeer copyWith(void Function(LanPeer) updates) =>
      super.copyWith((message) => updates(message as LanPeer)) as LanPeer;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LanPeer() / LanPeer.new instead')
  static LanPeer create() => LanPeer._();
  static $pb.GeneratedMessage $_createMessage() => LanPeer._();
  @$core.override
  LanPeer createEmptyInstance() => LanPeer._();
  @$core.pragma('dart2js:noInline')
  static LanPeer getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LanPeer>(LanPeer.$_createMessage);
  static LanPeer? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deviceId => $_getSZ(0);
  @$pb.TagNumber(1)
  set deviceId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get deviceName => $_getSZ(1);
  @$pb.TagNumber(2)
  set deviceName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeviceName() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeviceName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get reachable => $_getBF(2);
  @$pb.TagNumber(3)
  set reachable($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReachable() => $_has(2);
  @$pb.TagNumber(3)
  void clearReachable() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get address => $_getSZ(3);
  @$pb.TagNumber(4)
  set address($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAddress() => $_has(3);
  @$pb.TagNumber(4)
  void clearAddress() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get knownAddresses => $_getList(4);

  @$pb.TagNumber(6)
  $fixnum.Int64 get lastSeenUnix => $_getI64(5);
  @$pb.TagNumber(6)
  set lastSeenUnix($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLastSeenUnix() => $_has(5);
  @$pb.TagNumber(6)
  void clearLastSeenUnix() => $_clearField(6);
}

class NetworkEgress extends $pb.GeneratedMessage {
  factory NetworkEgress({
    $core.String? address,
    $core.bool? portPreserved,
    $core.bool? guessed,
    $core.Iterable<$core.String>? via,
  }) {
    final result = NetworkEgress._();
    if (address != null) result.address = address;
    if (portPreserved != null) result.portPreserved = portPreserved;
    if (guessed != null) result.guessed = guessed;
    if (via != null) result.via.addAll(via);
    return result;
  }

  NetworkEgress._();

  factory NetworkEgress.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NetworkEgress()..mergeFromBuffer(data, registry);
  factory NetworkEgress.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NetworkEgress()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NetworkEgress',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: NetworkEgress.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'address')
    ..aOB(2, _omitFieldNames ? '' : 'portPreserved')
    ..aOB(3, _omitFieldNames ? '' : 'guessed')
    ..pPS(4, _omitFieldNames ? '' : 'via')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NetworkEgress clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NetworkEgress copyWith(void Function(NetworkEgress) updates) =>
      super.copyWith((message) => updates(message as NetworkEgress))
          as NetworkEgress;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NetworkEgress() / NetworkEgress.new instead')
  static NetworkEgress create() => NetworkEgress._();
  static $pb.GeneratedMessage $_createMessage() => NetworkEgress._();
  @$core.override
  NetworkEgress createEmptyInstance() => NetworkEgress._();
  @$core.pragma('dart2js:noInline')
  static NetworkEgress getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<NetworkEgress>(
          NetworkEgress.$_createMessage);
  static NetworkEgress? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get address => $_getSZ(0);
  @$pb.TagNumber(1)
  set address($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAddress() => $_has(0);
  @$pb.TagNumber(1)
  void clearAddress() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get portPreserved => $_getBF(1);
  @$pb.TagNumber(2)
  set portPreserved($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPortPreserved() => $_has(1);
  @$pb.TagNumber(2)
  void clearPortPreserved() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get guessed => $_getBF(2);
  @$pb.TagNumber(3)
  set guessed($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasGuessed() => $_has(2);
  @$pb.TagNumber(3)
  void clearGuessed() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get via => $_getList(3);
}

class Status extends $pb.GeneratedMessage {
  factory Status({
    $core.String? deviceId,
    $core.String? deviceName,
    $core.bool? signalingConnected,
    ClipboardPermission? clipboardPermission,
    $fixnum.Int64? cacheBytesUsed,
    $core.int? peersOnline,
    $core.String? version,
    $core.bool? serverConfigured,
    $core.bool? lanEnabled,
    $core.bool? lanBlocked,
    $fixnum.Int64? verboseLogUntilUnix,
    OfficialUsage? officialUsage,
    $core.String? updateAvailable,
    UpdateResult? lastUpdate,
  }) {
    final result = Status._();
    if (deviceId != null) result.deviceId = deviceId;
    if (deviceName != null) result.deviceName = deviceName;
    if (signalingConnected != null)
      result.signalingConnected = signalingConnected;
    if (clipboardPermission != null)
      result.clipboardPermission = clipboardPermission;
    if (cacheBytesUsed != null) result.cacheBytesUsed = cacheBytesUsed;
    if (peersOnline != null) result.peersOnline = peersOnline;
    if (version != null) result.version = version;
    if (serverConfigured != null) result.serverConfigured = serverConfigured;
    if (lanEnabled != null) result.lanEnabled = lanEnabled;
    if (lanBlocked != null) result.lanBlocked = lanBlocked;
    if (verboseLogUntilUnix != null)
      result.verboseLogUntilUnix = verboseLogUntilUnix;
    if (officialUsage != null) result.officialUsage = officialUsage;
    if (updateAvailable != null) result.updateAvailable = updateAvailable;
    if (lastUpdate != null) result.lastUpdate = lastUpdate;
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: Status.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deviceId')
    ..aOS(2, _omitFieldNames ? '' : 'deviceName')
    ..aOB(3, _omitFieldNames ? '' : 'signalingConnected')
    ..aE<ClipboardPermission>(4, _omitFieldNames ? '' : 'clipboardPermission',
        enumValues: ClipboardPermission.values)
    ..aInt64(5, _omitFieldNames ? '' : 'cacheBytesUsed')
    ..aI(6, _omitFieldNames ? '' : 'peersOnline')
    ..aOS(7, _omitFieldNames ? '' : 'version')
    ..aOB(8, _omitFieldNames ? '' : 'serverConfigured')
    ..aOB(9, _omitFieldNames ? '' : 'lanEnabled')
    ..aOB(10, _omitFieldNames ? '' : 'lanBlocked')
    ..aInt64(11, _omitFieldNames ? '' : 'verboseLogUntilUnix')
    ..aOM<OfficialUsage>(12, _omitFieldNames ? '' : 'officialUsage',
        subBuilder: OfficialUsage.$_createMessage)
    ..aOS(13, _omitFieldNames ? '' : 'updateAvailable')
    ..aOM<UpdateResult>(14, _omitFieldNames ? '' : 'lastUpdate',
        subBuilder: UpdateResult.$_createMessage)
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
  $core.String get deviceId => $_getSZ(0);
  @$pb.TagNumber(1)
  set deviceId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get deviceName => $_getSZ(1);
  @$pb.TagNumber(2)
  set deviceName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeviceName() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeviceName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get signalingConnected => $_getBF(2);
  @$pb.TagNumber(3)
  set signalingConnected($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSignalingConnected() => $_has(2);
  @$pb.TagNumber(3)
  void clearSignalingConnected() => $_clearField(3);

  @$pb.TagNumber(4)
  ClipboardPermission get clipboardPermission => $_getN(3);
  @$pb.TagNumber(4)
  set clipboardPermission(ClipboardPermission value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasClipboardPermission() => $_has(3);
  @$pb.TagNumber(4)
  void clearClipboardPermission() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get cacheBytesUsed => $_getI64(4);
  @$pb.TagNumber(5)
  set cacheBytesUsed($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCacheBytesUsed() => $_has(4);
  @$pb.TagNumber(5)
  void clearCacheBytesUsed() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get peersOnline => $_getIZ(5);
  @$pb.TagNumber(6)
  set peersOnline($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPeersOnline() => $_has(5);
  @$pb.TagNumber(6)
  void clearPeersOnline() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get version => $_getSZ(6);
  @$pb.TagNumber(7)
  set version($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasVersion() => $_has(6);
  @$pb.TagNumber(7)
  void clearVersion() => $_clearField(7);

  /// 设置里填了服务器地址。没填时只在局域网里同步，不算异常。
  @$pb.TagNumber(8)
  $core.bool get serverConfigured => $_getBF(7);
  @$pb.TagNumber(8)
  set serverConfigured($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasServerConfigured() => $_has(7);
  @$pb.TagNumber(8)
  void clearServerConfigured() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get lanEnabled => $_getBF(8);
  @$pb.TagNumber(9)
  set lanEnabled($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasLanEnabled() => $_has(8);
  @$pb.TagNumber(9)
  void clearLanEnabled() => $_clearField(9);

  /// 系统拦下了本机发往局域网的包：macOS 上是没允许「本地网络」权限
  @$pb.TagNumber(10)
  $core.bool get lanBlocked => $_getBF(9);
  @$pb.TagNumber(10)
  set lanBlocked($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasLanBlocked() => $_has(9);
  @$pb.TagNumber(10)
  void clearLanBlocked() => $_clearField(10);

  /// 详细日志打开到什么时候；0 表示没打开
  @$pb.TagNumber(11)
  $fixnum.Int64 get verboseLogUntilUnix => $_getI64(10);
  @$pb.TagNumber(11)
  set verboseLogUntilUnix($fixnum.Int64 value) => $_setInt64(10, value);
  @$pb.TagNumber(11)
  $core.bool hasVerboseLogUntilUnix() => $_has(10);
  @$pb.TagNumber(11)
  void clearVerboseLogUntilUnix() => $_clearField(11);

  @$pb.TagNumber(12)
  OfficialUsage get officialUsage => $_getN(11);
  @$pb.TagNumber(12)
  set officialUsage(OfficialUsage value) => $_setField(12, value);
  @$pb.TagNumber(12)
  $core.bool hasOfficialUsage() => $_has(11);
  @$pb.TagNumber(12)
  void clearOfficialUsage() => $_clearField(12);
  @$pb.TagNumber(12)
  OfficialUsage ensureOfficialUsage() => $_ensure(11);

  /// 自动检查发现的新版本（没被跳过）；空表示没有要提示的
  @$pb.TagNumber(13)
  $core.String get updateAvailable => $_getSZ(12);
  @$pb.TagNumber(13)
  set updateAvailable($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasUpdateAvailable() => $_has(12);
  @$pb.TagNumber(13)
  void clearUpdateAvailable() => $_clearField(13);

  /// 刚完成的一次自动更新，界面据此提示「已更新到 X」；过一会儿就不再带
  @$pb.TagNumber(14)
  UpdateResult get lastUpdate => $_getN(13);
  @$pb.TagNumber(14)
  set lastUpdate(UpdateResult value) => $_setField(14, value);
  @$pb.TagNumber(14)
  $core.bool hasLastUpdate() => $_has(13);
  @$pb.TagNumber(14)
  void clearLastUpdate() => $_clearField(14);
  @$pb.TagNumber(14)
  UpdateResult ensureLastUpdate() => $_ensure(13);
}

class CheckForUpdateRequest extends $pb.GeneratedMessage {
  factory CheckForUpdateRequest({
    $core.String? language,
    $core.String? channel,
  }) {
    final result = CheckForUpdateRequest._();
    if (language != null) result.language = language;
    if (channel != null) result.channel = channel;
    return result;
  }

  CheckForUpdateRequest._();

  factory CheckForUpdateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckForUpdateRequest()..mergeFromBuffer(data, registry);
  factory CheckForUpdateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckForUpdateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckForUpdateRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: CheckForUpdateRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'language')
    ..aOS(2, _omitFieldNames ? '' : 'channel')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckForUpdateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckForUpdateRequest copyWith(
          void Function(CheckForUpdateRequest) updates) =>
      super.copyWith((message) => updates(message as CheckForUpdateRequest))
          as CheckForUpdateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckForUpdateRequest() / CheckForUpdateRequest.new instead')
  static CheckForUpdateRequest create() => CheckForUpdateRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckForUpdateRequest._();
  @$core.override
  CheckForUpdateRequest createEmptyInstance() => CheckForUpdateRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckForUpdateRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckForUpdateRequest>(
          CheckForUpdateRequest.$_createMessage);
  static CheckForUpdateRequest? _defaultInstance;

  /// 界面语言，用来挑更新日志："en"、"zh-Hans"、"zh-Hant-TW"、"zh-Hant-HK"、"ja"
  @$pb.TagNumber(1)
  $core.String get language => $_getSZ(0);
  @$pb.TagNumber(1)
  set language($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLanguage() => $_has(0);
  @$pb.TagNumber(1)
  void clearLanguage() => $_clearField(1);

  /// 要检查的更新通道：空表示按配置（Config.update_channel）；"stable" 只查正式版；"beta" 查测试版（与正式版取新）。
  /// 更新窗口里切换「正式版 / 测试版」直接传此字段
  @$pb.TagNumber(2)
  $core.String get channel => $_getSZ(1);
  @$pb.TagNumber(2)
  set channel($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasChannel() => $_has(1);
  @$pb.TagNumber(2)
  void clearChannel() => $_clearField(2);
}

class UpdateRelease extends $pb.GeneratedMessage {
  factory UpdateRelease({
    $core.String? version,
    $core.String? date,
    $core.Iterable<$core.String>? changes,
    $core.Iterable<$core.String>? fixes,
  }) {
    final result = UpdateRelease._();
    if (version != null) result.version = version;
    if (date != null) result.date = date;
    if (changes != null) result.changes.addAll(changes);
    if (fixes != null) result.fixes.addAll(fixes);
    return result;
  }

  UpdateRelease._();

  factory UpdateRelease.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateRelease()..mergeFromBuffer(data, registry);
  factory UpdateRelease.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateRelease()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateRelease',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: UpdateRelease.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'version')
    ..aOS(2, _omitFieldNames ? '' : 'date')
    ..pPS(3, _omitFieldNames ? '' : 'changes')
    ..pPS(4, _omitFieldNames ? '' : 'fixes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateRelease clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateRelease copyWith(void Function(UpdateRelease) updates) =>
      super.copyWith((message) => updates(message as UpdateRelease))
          as UpdateRelease;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateRelease() / UpdateRelease.new instead')
  static UpdateRelease create() => UpdateRelease._();
  static $pb.GeneratedMessage $_createMessage() => UpdateRelease._();
  @$core.override
  UpdateRelease createEmptyInstance() => UpdateRelease._();
  @$core.pragma('dart2js:noInline')
  static UpdateRelease getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UpdateRelease>(
          UpdateRelease.$_createMessage);
  static UpdateRelease? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get version => $_getSZ(0);
  @$pb.TagNumber(1)
  set version($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get date => $_getSZ(1);
  @$pb.TagNumber(2)
  set date($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDate() => $_has(1);
  @$pb.TagNumber(2)
  void clearDate() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get changes => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get fixes => $_getList(3);
}

class UpdateInfo extends $pb.GeneratedMessage {
  factory UpdateInfo({
    $core.String? currentVersion,
    $core.String? latestVersion,
    $core.bool? available,
    $core.Iterable<UpdateRelease>? releases,
    $fixnum.Int64? downloadBytes,
    $core.String? installBlocker,
    $core.String? source,
    $fixnum.Int64? checkedAtUnix,
    $core.String? installKind,
    $core.String? channel,
    $core.bool? isDowngrade,
    $core.String? alternateVersion,
  }) {
    final result = UpdateInfo._();
    if (currentVersion != null) result.currentVersion = currentVersion;
    if (latestVersion != null) result.latestVersion = latestVersion;
    if (available != null) result.available = available;
    if (releases != null) result.releases.addAll(releases);
    if (downloadBytes != null) result.downloadBytes = downloadBytes;
    if (installBlocker != null) result.installBlocker = installBlocker;
    if (source != null) result.source = source;
    if (checkedAtUnix != null) result.checkedAtUnix = checkedAtUnix;
    if (installKind != null) result.installKind = installKind;
    if (channel != null) result.channel = channel;
    if (isDowngrade != null) result.isDowngrade = isDowngrade;
    if (alternateVersion != null) result.alternateVersion = alternateVersion;
    return result;
  }

  UpdateInfo._();

  factory UpdateInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateInfo()..mergeFromBuffer(data, registry);
  factory UpdateInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: UpdateInfo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'currentVersion')
    ..aOS(2, _omitFieldNames ? '' : 'latestVersion')
    ..aOB(3, _omitFieldNames ? '' : 'available')
    ..pPM<UpdateRelease>(4, _omitFieldNames ? '' : 'releases',
        subBuilder: UpdateRelease.$_createMessage)
    ..aInt64(5, _omitFieldNames ? '' : 'downloadBytes')
    ..aOS(6, _omitFieldNames ? '' : 'installBlocker')
    ..aOS(7, _omitFieldNames ? '' : 'source')
    ..aInt64(8, _omitFieldNames ? '' : 'checkedAtUnix')
    ..aOS(9, _omitFieldNames ? '' : 'installKind')
    ..aOS(10, _omitFieldNames ? '' : 'channel')
    ..aOB(11, _omitFieldNames ? '' : 'isDowngrade')
    ..aOS(12, _omitFieldNames ? '' : 'alternateVersion')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateInfo copyWith(void Function(UpdateInfo) updates) =>
      super.copyWith((message) => updates(message as UpdateInfo)) as UpdateInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateInfo() / UpdateInfo.new instead')
  static UpdateInfo create() => UpdateInfo._();
  static $pb.GeneratedMessage $_createMessage() => UpdateInfo._();
  @$core.override
  UpdateInfo createEmptyInstance() => UpdateInfo._();
  @$core.pragma('dart2js:noInline')
  static UpdateInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateInfo>(UpdateInfo.$_createMessage);
  static UpdateInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get currentVersion => $_getSZ(0);
  @$pb.TagNumber(1)
  set currentVersion($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCurrentVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearCurrentVersion() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get latestVersion => $_getSZ(1);
  @$pb.TagNumber(2)
  set latestVersion($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLatestVersion() => $_has(1);
  @$pb.TagNumber(2)
  void clearLatestVersion() => $_clearField(2);

  /// latest_version 比当前新
  @$pb.TagNumber(3)
  $core.bool get available => $_getBF(2);
  @$pb.TagNumber(3)
  set available($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAvailable() => $_has(2);
  @$pb.TagNumber(3)
  void clearAvailable() => $_clearField(3);

  /// 比当前新的各版更新日志，从新到旧，已按语言挑好
  @$pb.TagNumber(4)
  $pb.PbList<UpdateRelease> get releases => $_getList(3);

  /// 这台电脑要下载的安装包大小
  @$pb.TagNumber(5)
  $fixnum.Int64 get downloadBytes => $_getI64(4);
  @$pb.TagNumber(5)
  set downloadBytes($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDownloadBytes() => $_has(4);
  @$pb.TagNumber(5)
  void clearDownloadBytes() => $_clearField(5);

  /// 为空表示可以自动安装；否则是不能的原因：dev、must_move、read_only、unsupported
  @$pb.TagNumber(6)
  $core.String get installBlocker => $_getSZ(5);
  @$pb.TagNumber(6)
  set installBlocker($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasInstallBlocker() => $_has(5);
  @$pb.TagNumber(6)
  void clearInstallBlocker() => $_clearField(6);

  /// 清单来自哪里：github 或 gitee
  @$pb.TagNumber(7)
  $core.String get source => $_getSZ(6);
  @$pb.TagNumber(7)
  set source($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSource() => $_has(6);
  @$pb.TagNumber(7)
  void clearSource() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get checkedAtUnix => $_getI64(7);
  @$pb.TagNumber(8)
  set checkedAtUnix($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCheckedAtUnix() => $_has(7);
  @$pb.TagNumber(8)
  void clearCheckedAtUnix() => $_clearField(8);

  /// 本机的安装方式：mac-app、windows-setup、windows-portable、linux-deb、linux-tar。
  /// linux-deb 安装时系统会要求输入密码，界面提前说明
  @$pb.TagNumber(9)
  $core.String get installKind => $_getSZ(8);
  @$pb.TagNumber(9)
  set installKind($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasInstallKind() => $_has(8);
  @$pb.TagNumber(9)
  void clearInstallKind() => $_clearField(9);

  /// 本次检查实际采用的更新通道："stable" 或 "beta"
  @$pb.TagNumber(10)
  $core.String get channel => $_getSZ(9);
  @$pb.TagNumber(10)
  set channel($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasChannel() => $_has(9);
  @$pb.TagNumber(10)
  void clearChannel() => $_clearField(10);

  /// 目标版本比当前版本旧（例如从测试版一键退回正式版）
  @$pb.TagNumber(11)
  $core.bool get isDowngrade => $_getBF(10);
  @$pb.TagNumber(11)
  set isDowngrade($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasIsDowngrade() => $_has(10);
  @$pb.TagNumber(11)
  void clearIsDowngrade() => $_clearField(11);

  /// 另一通道可切换到的最新版本（空表示不可用或无更高版本）：
  /// 查正式版时为比当前及正式版都新的测试版号；查测试版时为当前正式版号（方便切回或退回）
  @$pb.TagNumber(12)
  $core.String get alternateVersion => $_getSZ(11);
  @$pb.TagNumber(12)
  set alternateVersion($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasAlternateVersion() => $_has(11);
  @$pb.TagNumber(12)
  void clearAlternateVersion() => $_clearField(12);
}

class DownloadUpdateRequest extends $pb.GeneratedMessage {
  factory DownloadUpdateRequest({
    $core.String? version,
  }) {
    final result = DownloadUpdateRequest._();
    if (version != null) result.version = version;
    return result;
  }

  DownloadUpdateRequest._();

  factory DownloadUpdateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DownloadUpdateRequest()..mergeFromBuffer(data, registry);
  factory DownloadUpdateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DownloadUpdateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DownloadUpdateRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: DownloadUpdateRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'version')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DownloadUpdateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DownloadUpdateRequest copyWith(
          void Function(DownloadUpdateRequest) updates) =>
      super.copyWith((message) => updates(message as DownloadUpdateRequest))
          as DownloadUpdateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DownloadUpdateRequest() / DownloadUpdateRequest.new instead')
  static DownloadUpdateRequest create() => DownloadUpdateRequest._();
  static $pb.GeneratedMessage $_createMessage() => DownloadUpdateRequest._();
  @$core.override
  DownloadUpdateRequest createEmptyInstance() => DownloadUpdateRequest._();
  @$core.pragma('dart2js:noInline')
  static DownloadUpdateRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DownloadUpdateRequest>(
          DownloadUpdateRequest.$_createMessage);
  static DownloadUpdateRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get version => $_getSZ(0);
  @$pb.TagNumber(1)
  set version($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);
}

class UpdateProgress extends $pb.GeneratedMessage {
  factory UpdateProgress({
    $fixnum.Int64? downloaded,
    $fixnum.Int64? total,
    $core.bool? done,
  }) {
    final result = UpdateProgress._();
    if (downloaded != null) result.downloaded = downloaded;
    if (total != null) result.total = total;
    if (done != null) result.done = done;
    return result;
  }

  UpdateProgress._();

  factory UpdateProgress.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProgress()..mergeFromBuffer(data, registry);
  factory UpdateProgress.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProgress()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateProgress',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: UpdateProgress.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'downloaded')
    ..aInt64(2, _omitFieldNames ? '' : 'total')
    ..aOB(3, _omitFieldNames ? '' : 'done')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProgress clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProgress copyWith(void Function(UpdateProgress) updates) =>
      super.copyWith((message) => updates(message as UpdateProgress))
          as UpdateProgress;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateProgress() / UpdateProgress.new instead')
  static UpdateProgress create() => UpdateProgress._();
  static $pb.GeneratedMessage $_createMessage() => UpdateProgress._();
  @$core.override
  UpdateProgress createEmptyInstance() => UpdateProgress._();
  @$core.pragma('dart2js:noInline')
  static UpdateProgress getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UpdateProgress>(
          UpdateProgress.$_createMessage);
  static UpdateProgress? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get downloaded => $_getI64(0);
  @$pb.TagNumber(1)
  set downloaded($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDownloaded() => $_has(0);
  @$pb.TagNumber(1)
  void clearDownloaded() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get total => $_getI64(1);
  @$pb.TagNumber(2)
  set total($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotal() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotal() => $_clearField(2);

  /// 下载完并通过校验
  @$pb.TagNumber(3)
  $core.bool get done => $_getBF(2);
  @$pb.TagNumber(3)
  set done($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDone() => $_has(2);
  @$pb.TagNumber(3)
  void clearDone() => $_clearField(3);
}

class InstallUpdateRequest extends $pb.GeneratedMessage {
  factory InstallUpdateRequest({
    $core.String? version,
    $core.int? uiPid,
  }) {
    final result = InstallUpdateRequest._();
    if (version != null) result.version = version;
    if (uiPid != null) result.uiPid = uiPid;
    return result;
  }

  InstallUpdateRequest._();

  factory InstallUpdateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InstallUpdateRequest()..mergeFromBuffer(data, registry);
  factory InstallUpdateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InstallUpdateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InstallUpdateRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: InstallUpdateRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'version')
    ..aI(2, _omitFieldNames ? '' : 'uiPid')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InstallUpdateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InstallUpdateRequest copyWith(void Function(InstallUpdateRequest) updates) =>
      super.copyWith((message) => updates(message as InstallUpdateRequest))
          as InstallUpdateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use InstallUpdateRequest() / InstallUpdateRequest.new instead')
  static InstallUpdateRequest create() => InstallUpdateRequest._();
  static $pb.GeneratedMessage $_createMessage() => InstallUpdateRequest._();
  @$core.override
  InstallUpdateRequest createEmptyInstance() => InstallUpdateRequest._();
  @$core.pragma('dart2js:noInline')
  static InstallUpdateRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InstallUpdateRequest>(
          InstallUpdateRequest.$_createMessage);
  static InstallUpdateRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get version => $_getSZ(0);
  @$pb.TagNumber(1)
  set version($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  /// 界面的进程号：更新助手等它退出后再替换文件
  @$pb.TagNumber(2)
  $core.int get uiPid => $_getIZ(1);
  @$pb.TagNumber(2)
  set uiPid($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUiPid() => $_has(1);
  @$pb.TagNumber(2)
  void clearUiPid() => $_clearField(2);
}

class UpdateResult extends $pb.GeneratedMessage {
  factory UpdateResult({
    $core.String? fromVersion,
    $core.String? toVersion,
    $core.bool? ok,
    $core.String? error,
    $fixnum.Int64? atUnix,
  }) {
    final result = UpdateResult._();
    if (fromVersion != null) result.fromVersion = fromVersion;
    if (toVersion != null) result.toVersion = toVersion;
    if (ok != null) result.ok = ok;
    if (error != null) result.error = error;
    if (atUnix != null) result.atUnix = atUnix;
    return result;
  }

  UpdateResult._();

  factory UpdateResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateResult()..mergeFromBuffer(data, registry);
  factory UpdateResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateResult()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateResult',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: UpdateResult.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'fromVersion')
    ..aOS(2, _omitFieldNames ? '' : 'toVersion')
    ..aOB(3, _omitFieldNames ? '' : 'ok')
    ..aOS(4, _omitFieldNames ? '' : 'error')
    ..aInt64(5, _omitFieldNames ? '' : 'atUnix')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateResult copyWith(void Function(UpdateResult) updates) =>
      super.copyWith((message) => updates(message as UpdateResult))
          as UpdateResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateResult() / UpdateResult.new instead')
  static UpdateResult create() => UpdateResult._();
  static $pb.GeneratedMessage $_createMessage() => UpdateResult._();
  @$core.override
  UpdateResult createEmptyInstance() => UpdateResult._();
  @$core.pragma('dart2js:noInline')
  static UpdateResult getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UpdateResult>(
          UpdateResult.$_createMessage);
  static UpdateResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get fromVersion => $_getSZ(0);
  @$pb.TagNumber(1)
  set fromVersion($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFromVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearFromVersion() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get toVersion => $_getSZ(1);
  @$pb.TagNumber(2)
  set toVersion($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasToVersion() => $_has(1);
  @$pb.TagNumber(2)
  void clearToVersion() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get ok => $_getBF(2);
  @$pb.TagNumber(3)
  set ok($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOk() => $_has(2);
  @$pb.TagNumber(3)
  void clearOk() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get error => $_getSZ(3);
  @$pb.TagNumber(4)
  set error($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasError() => $_has(3);
  @$pb.TagNumber(4)
  void clearError() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get atUnix => $_getI64(4);
  @$pb.TagNumber(5)
  set atUnix($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAtUnix() => $_has(4);
  @$pb.TagNumber(5)
  void clearAtUnix() => $_clearField(5);
}

class ExportDiagnosticsRequest extends $pb.GeneratedMessage {
  factory ExportDiagnosticsRequest({
    $core.int? logLines,
    $core.String? uiVersion,
  }) {
    final result = ExportDiagnosticsRequest._();
    if (logLines != null) result.logLines = logLines;
    if (uiVersion != null) result.uiVersion = uiVersion;
    return result;
  }

  ExportDiagnosticsRequest._();

  factory ExportDiagnosticsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportDiagnosticsRequest()..mergeFromBuffer(data, registry);
  factory ExportDiagnosticsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportDiagnosticsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExportDiagnosticsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ExportDiagnosticsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'logLines')
    ..aOS(2, _omitFieldNames ? '' : 'uiVersion')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportDiagnosticsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportDiagnosticsRequest copyWith(
          void Function(ExportDiagnosticsRequest) updates) =>
      super.copyWith((message) => updates(message as ExportDiagnosticsRequest))
          as ExportDiagnosticsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ExportDiagnosticsRequest() / ExportDiagnosticsRequest.new instead')
  static ExportDiagnosticsRequest create() => ExportDiagnosticsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ExportDiagnosticsRequest._();
  @$core.override
  ExportDiagnosticsRequest createEmptyInstance() =>
      ExportDiagnosticsRequest._();
  @$core.pragma('dart2js:noInline')
  static ExportDiagnosticsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ExportDiagnosticsRequest>(
          ExportDiagnosticsRequest.$_createMessage);
  static ExportDiagnosticsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get logLines => $_getIZ(0);
  @$pb.TagNumber(1)
  set logLines($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLogLines() => $_has(0);
  @$pb.TagNumber(1)
  void clearLogLines() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get uiVersion => $_getSZ(1);
  @$pb.TagNumber(2)
  set uiVersion($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUiVersion() => $_has(1);
  @$pb.TagNumber(2)
  void clearUiVersion() => $_clearField(2);
}

class Diagnostics extends $pb.GeneratedMessage {
  factory Diagnostics({
    $core.String? report,
  }) {
    final result = Diagnostics._();
    if (report != null) result.report = report;
    return result;
  }

  Diagnostics._();

  factory Diagnostics.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Diagnostics()..mergeFromBuffer(data, registry);
  factory Diagnostics.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Diagnostics()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Diagnostics',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: Diagnostics.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'report')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Diagnostics clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Diagnostics copyWith(void Function(Diagnostics) updates) =>
      super.copyWith((message) => updates(message as Diagnostics))
          as Diagnostics;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Diagnostics() / Diagnostics.new instead')
  static Diagnostics create() => Diagnostics._();
  static $pb.GeneratedMessage $_createMessage() => Diagnostics._();
  @$core.override
  Diagnostics createEmptyInstance() => Diagnostics._();
  @$core.pragma('dart2js:noInline')
  static Diagnostics getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Diagnostics>(
          Diagnostics.$_createMessage);
  static Diagnostics? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get report => $_getSZ(0);
  @$pb.TagNumber(1)
  set report($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasReport() => $_has(0);
  @$pb.TagNumber(1)
  void clearReport() => $_clearField(1);
}

class SetVerboseLogRequest extends $pb.GeneratedMessage {
  factory SetVerboseLogRequest({
    $core.int? minutes,
  }) {
    final result = SetVerboseLogRequest._();
    if (minutes != null) result.minutes = minutes;
    return result;
  }

  SetVerboseLogRequest._();

  factory SetVerboseLogRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetVerboseLogRequest()..mergeFromBuffer(data, registry);
  factory SetVerboseLogRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetVerboseLogRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetVerboseLogRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SetVerboseLogRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'minutes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetVerboseLogRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetVerboseLogRequest copyWith(void Function(SetVerboseLogRequest) updates) =>
      super.copyWith((message) => updates(message as SetVerboseLogRequest))
          as SetVerboseLogRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetVerboseLogRequest() / SetVerboseLogRequest.new instead')
  static SetVerboseLogRequest create() => SetVerboseLogRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetVerboseLogRequest._();
  @$core.override
  SetVerboseLogRequest createEmptyInstance() => SetVerboseLogRequest._();
  @$core.pragma('dart2js:noInline')
  static SetVerboseLogRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetVerboseLogRequest>(
          SetVerboseLogRequest.$_createMessage);
  static SetVerboseLogRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get minutes => $_getIZ(0);
  @$pb.TagNumber(1)
  set minutes($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMinutes() => $_has(0);
  @$pb.TagNumber(1)
  void clearMinutes() => $_clearField(1);
}

class GetImagePreviewRequest extends $pb.GeneratedMessage {
  factory GetImagePreviewRequest({
    $core.String? clipId,
    $core.int? index,
  }) {
    final result = GetImagePreviewRequest._();
    if (clipId != null) result.clipId = clipId;
    if (index != null) result.index = index;
    return result;
  }

  GetImagePreviewRequest._();

  factory GetImagePreviewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetImagePreviewRequest()..mergeFromBuffer(data, registry);
  factory GetImagePreviewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetImagePreviewRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetImagePreviewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: GetImagePreviewRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'clipId')
    ..aI(2, _omitFieldNames ? '' : 'index')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetImagePreviewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetImagePreviewRequest copyWith(
          void Function(GetImagePreviewRequest) updates) =>
      super.copyWith((message) => updates(message as GetImagePreviewRequest))
          as GetImagePreviewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetImagePreviewRequest() / GetImagePreviewRequest.new instead')
  static GetImagePreviewRequest create() => GetImagePreviewRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetImagePreviewRequest._();
  @$core.override
  GetImagePreviewRequest createEmptyInstance() => GetImagePreviewRequest._();
  @$core.pragma('dart2js:noInline')
  static GetImagePreviewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetImagePreviewRequest>(
          GetImagePreviewRequest.$_createMessage);
  static GetImagePreviewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get clipId => $_getSZ(0);
  @$pb.TagNumber(1)
  set clipId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClipId() => $_has(0);
  @$pb.TagNumber(1)
  void clearClipId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get index => $_getIZ(1);
  @$pb.TagNumber(2)
  set index($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIndex() => $_has(1);
  @$pb.TagNumber(2)
  void clearIndex() => $_clearField(2);
}

class GetImagePreviewResponse extends $pb.GeneratedMessage {
  factory GetImagePreviewResponse({
    $core.String? path,
    $core.int? count,
    $core.String? name,
  }) {
    final result = GetImagePreviewResponse._();
    if (path != null) result.path = path;
    if (count != null) result.count = count;
    if (name != null) result.name = name;
    return result;
  }

  GetImagePreviewResponse._();

  factory GetImagePreviewResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetImagePreviewResponse()..mergeFromBuffer(data, registry);
  factory GetImagePreviewResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetImagePreviewResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetImagePreviewResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: GetImagePreviewResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aI(2, _omitFieldNames ? '' : 'count')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetImagePreviewResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetImagePreviewResponse copyWith(
          void Function(GetImagePreviewResponse) updates) =>
      super.copyWith((message) => updates(message as GetImagePreviewResponse))
          as GetImagePreviewResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetImagePreviewResponse() / GetImagePreviewResponse.new instead')
  static GetImagePreviewResponse create() => GetImagePreviewResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetImagePreviewResponse._();
  @$core.override
  GetImagePreviewResponse createEmptyInstance() => GetImagePreviewResponse._();
  @$core.pragma('dart2js:noInline')
  static GetImagePreviewResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetImagePreviewResponse>(
          GetImagePreviewResponse.$_createMessage);
  static GetImagePreviewResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get count => $_getIZ(1);
  @$pb.TagNumber(2)
  set count($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);
}

class SendFilesRequest extends $pb.GeneratedMessage {
  factory SendFilesRequest({
    $core.String? deviceId,
    $core.Iterable<$core.String>? paths,
    $core.bool? allowRelay,
    $core.String? note,
  }) {
    final result = SendFilesRequest._();
    if (deviceId != null) result.deviceId = deviceId;
    if (paths != null) result.paths.addAll(paths);
    if (allowRelay != null) result.allowRelay = allowRelay;
    if (note != null) result.note = note;
    return result;
  }

  SendFilesRequest._();

  factory SendFilesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendFilesRequest()..mergeFromBuffer(data, registry);
  factory SendFilesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendFilesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendFilesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SendFilesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deviceId')
    ..pPS(2, _omitFieldNames ? '' : 'paths')
    ..aOB(3, _omitFieldNames ? '' : 'allowRelay')
    ..aOS(4, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendFilesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendFilesRequest copyWith(void Function(SendFilesRequest) updates) =>
      super.copyWith((message) => updates(message as SendFilesRequest))
          as SendFilesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SendFilesRequest() / SendFilesRequest.new instead')
  static SendFilesRequest create() => SendFilesRequest._();
  static $pb.GeneratedMessage $_createMessage() => SendFilesRequest._();
  @$core.override
  SendFilesRequest createEmptyInstance() => SendFilesRequest._();
  @$core.pragma('dart2js:noInline')
  static SendFilesRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SendFilesRequest>(
          SendFilesRequest.$_createMessage);
  static SendFilesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deviceId => $_getSZ(0);
  @$pb.TagNumber(1)
  set deviceId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceId() => $_clearField(1);

  /// 拖进来或选中的文件与文件夹在本机的完整路径
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get paths => $_getList(1);

  /// 用户已确认可以经官方服务中转
  @$pb.TagNumber(3)
  $core.bool get allowRelay => $_getBF(2);
  @$pb.TagNumber(3)
  set allowRelay($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAllowRelay() => $_has(2);
  @$pb.TagNumber(3)
  void clearAllowRelay() => $_clearField(3);

  /// 备注，见 Transfer.note
  @$pb.TagNumber(4)
  $core.String get note => $_getSZ(3);
  @$pb.TagNumber(4)
  set note($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasNote() => $_has(3);
  @$pb.TagNumber(4)
  void clearNote() => $_clearField(4);
}

class TransferRef extends $pb.GeneratedMessage {
  factory TransferRef({
    $core.String? id,
  }) {
    final result = TransferRef._();
    if (id != null) result.id = id;
    return result;
  }

  TransferRef._();

  factory TransferRef.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransferRef()..mergeFromBuffer(data, registry);
  factory TransferRef.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransferRef()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TransferRef',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: TransferRef.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransferRef clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransferRef copyWith(void Function(TransferRef) updates) =>
      super.copyWith((message) => updates(message as TransferRef))
          as TransferRef;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TransferRef() / TransferRef.new instead')
  static TransferRef create() => TransferRef._();
  static $pb.GeneratedMessage $_createMessage() => TransferRef._();
  @$core.override
  TransferRef createEmptyInstance() => TransferRef._();
  @$core.pragma('dart2js:noInline')
  static TransferRef getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TransferRef>(
          TransferRef.$_createMessage);
  static TransferRef? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class Transfer extends $pb.GeneratedMessage {
  factory Transfer({
    $core.String? id,
    TransferDirection? direction,
    $core.String? deviceId,
    $core.String? deviceName,
    $core.String? status,
    $core.Iterable<ClipItem>? items,
    $core.Iterable<$core.String>? paths,
    $fixnum.Int64? totalBytes,
    $fixnum.Int64? doneBytes,
    $fixnum.Int64? fileCount,
    $core.double? bytesPerSecond,
    $core.String? error,
    $fixnum.Int64? shortfallBytes,
    $core.bool? relayed,
    $core.bool? seen,
    $fixnum.Int64? createdAtUnix,
    $fixnum.Int64? finishedAtUnix,
    $fixnum.Int64? scannedFiles,
    $core.String? currentFile,
    $fixnum.Int64? currentIndex,
    $core.Iterable<$core.bool>? present,
    $fixnum.Int64? renamedFiles,
    $core.String? peerRole,
    $core.String? note,
    $core.Iterable<$core.String>? thumbs,
  }) {
    final result = Transfer._();
    if (id != null) result.id = id;
    if (direction != null) result.direction = direction;
    if (deviceId != null) result.deviceId = deviceId;
    if (deviceName != null) result.deviceName = deviceName;
    if (status != null) result.status = status;
    if (items != null) result.items.addAll(items);
    if (paths != null) result.paths.addAll(paths);
    if (totalBytes != null) result.totalBytes = totalBytes;
    if (doneBytes != null) result.doneBytes = doneBytes;
    if (fileCount != null) result.fileCount = fileCount;
    if (bytesPerSecond != null) result.bytesPerSecond = bytesPerSecond;
    if (error != null) result.error = error;
    if (shortfallBytes != null) result.shortfallBytes = shortfallBytes;
    if (relayed != null) result.relayed = relayed;
    if (seen != null) result.seen = seen;
    if (createdAtUnix != null) result.createdAtUnix = createdAtUnix;
    if (finishedAtUnix != null) result.finishedAtUnix = finishedAtUnix;
    if (scannedFiles != null) result.scannedFiles = scannedFiles;
    if (currentFile != null) result.currentFile = currentFile;
    if (currentIndex != null) result.currentIndex = currentIndex;
    if (present != null) result.present.addAll(present);
    if (renamedFiles != null) result.renamedFiles = renamedFiles;
    if (peerRole != null) result.peerRole = peerRole;
    if (note != null) result.note = note;
    if (thumbs != null) result.thumbs.addAll(thumbs);
    return result;
  }

  Transfer._();

  factory Transfer.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Transfer()..mergeFromBuffer(data, registry);
  factory Transfer.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Transfer()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Transfer',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: Transfer.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aE<TransferDirection>(2, _omitFieldNames ? '' : 'direction',
        enumValues: TransferDirection.values)
    ..aOS(3, _omitFieldNames ? '' : 'deviceId')
    ..aOS(4, _omitFieldNames ? '' : 'deviceName')
    ..aOS(5, _omitFieldNames ? '' : 'status')
    ..pPM<ClipItem>(6, _omitFieldNames ? '' : 'items',
        subBuilder: ClipItem.$_createMessage)
    ..pPS(7, _omitFieldNames ? '' : 'paths')
    ..aInt64(8, _omitFieldNames ? '' : 'totalBytes')
    ..aInt64(9, _omitFieldNames ? '' : 'doneBytes')
    ..aInt64(10, _omitFieldNames ? '' : 'fileCount')
    ..aD(11, _omitFieldNames ? '' : 'bytesPerSecond')
    ..aOS(12, _omitFieldNames ? '' : 'error')
    ..aInt64(13, _omitFieldNames ? '' : 'shortfallBytes')
    ..aOB(14, _omitFieldNames ? '' : 'relayed')
    ..aOB(15, _omitFieldNames ? '' : 'seen')
    ..aInt64(16, _omitFieldNames ? '' : 'createdAtUnix')
    ..aInt64(17, _omitFieldNames ? '' : 'finishedAtUnix')
    ..aInt64(18, _omitFieldNames ? '' : 'scannedFiles')
    ..aOS(19, _omitFieldNames ? '' : 'currentFile')
    ..aInt64(20, _omitFieldNames ? '' : 'currentIndex')
    ..p<$core.bool>(21, _omitFieldNames ? '' : 'present', $pb.PbFieldType.KB)
    ..aInt64(22, _omitFieldNames ? '' : 'renamedFiles')
    ..aOS(23, _omitFieldNames ? '' : 'peerRole')
    ..aOS(24, _omitFieldNames ? '' : 'note')
    ..pPS(25, _omitFieldNames ? '' : 'thumbs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Transfer clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Transfer copyWith(void Function(Transfer) updates) =>
      super.copyWith((message) => updates(message as Transfer)) as Transfer;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Transfer() / Transfer.new instead')
  static Transfer create() => Transfer._();
  static $pb.GeneratedMessage $_createMessage() => Transfer._();
  @$core.override
  Transfer createEmptyInstance() => Transfer._();
  @$core.pragma('dart2js:noInline')
  static Transfer getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Transfer>(Transfer.$_createMessage);
  static Transfer? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  TransferDirection get direction => $_getN(1);
  @$pb.TagNumber(2)
  set direction(TransferDirection value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasDirection() => $_has(1);
  @$pb.TagNumber(2)
  void clearDirection() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get deviceId => $_getSZ(2);
  @$pb.TagNumber(3)
  set deviceId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDeviceId() => $_has(2);
  @$pb.TagNumber(3)
  void clearDeviceId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get deviceName => $_getSZ(3);
  @$pb.TagNumber(4)
  set deviceName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDeviceName() => $_has(3);
  @$pb.TagNumber(4)
  void clearDeviceName() => $_clearField(4);

  /// queued（排队）/ scanning（统计中）/ waiting（等对方应答或重新连接）/ active /
  /// paused（官方中转额度用完）/ interrupted / done / failed / cancelled / declined / expired
  @$pb.TagNumber(5)
  $core.String get status => $_getSZ(4);
  @$pb.TagNumber(5)
  set status($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasStatus() => $_has(4);
  @$pb.TagNumber(5)
  void clearStatus() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<ClipItem> get items => $_getList(5);

  /// 收到的：顶层项目的最终路径（与 items 一一对应）；发出的：源路径
  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get paths => $_getList(6);

  @$pb.TagNumber(8)
  $fixnum.Int64 get totalBytes => $_getI64(7);
  @$pb.TagNumber(8)
  set totalBytes($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasTotalBytes() => $_has(7);
  @$pb.TagNumber(8)
  void clearTotalBytes() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get doneBytes => $_getI64(8);
  @$pb.TagNumber(9)
  set doneBytes($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasDoneBytes() => $_has(8);
  @$pb.TagNumber(9)
  void clearDoneBytes() => $_clearField(9);

  @$pb.TagNumber(10)
  $fixnum.Int64 get fileCount => $_getI64(9);
  @$pb.TagNumber(10)
  set fileCount($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasFileCount() => $_has(9);
  @$pb.TagNumber(10)
  void clearFileCount() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.double get bytesPerSecond => $_getN(10);
  @$pb.TagNumber(11)
  set bytesPerSecond($core.double value) => $_setDouble(10, value);
  @$pb.TagNumber(11)
  $core.bool hasBytesPerSecond() => $_has(10);
  @$pb.TagNumber(11)
  void clearBytesPerSecond() => $_clearField(11);

  /// 失败、回绝、取消的原因，固定代码，界面翻译：no_space、dest_unavailable、
  /// declined（对方拒绝）、timeout（对方没有回应）、not_allowed（对方不接收）、
  /// file_too_large、disabled、unsupported、offline、source_changed、source_missing、
  /// read_error、write_failed、hash_mismatch、cancelled、peer_cancelled、relay_quota 等
  @$pb.TagNumber(12)
  $core.String get error => $_getSZ(11);
  @$pb.TagNumber(12)
  set error($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasError() => $_has(11);
  @$pb.TagNumber(12)
  void clearError() => $_clearField(12);

  @$pb.TagNumber(13)
  $fixnum.Int64 get shortfallBytes => $_getI64(12);
  @$pb.TagNumber(13)
  set shortfallBytes($fixnum.Int64 value) => $_setInt64(12, value);
  @$pb.TagNumber(13)
  $core.bool hasShortfallBytes() => $_has(12);
  @$pb.TagNumber(13)
  void clearShortfallBytes() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.bool get relayed => $_getBF(13);
  @$pb.TagNumber(14)
  set relayed($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasRelayed() => $_has(13);
  @$pb.TagNumber(14)
  void clearRelayed() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.bool get seen => $_getBF(14);
  @$pb.TagNumber(15)
  set seen($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(15)
  $core.bool hasSeen() => $_has(14);
  @$pb.TagNumber(15)
  void clearSeen() => $_clearField(15);

  @$pb.TagNumber(16)
  $fixnum.Int64 get createdAtUnix => $_getI64(15);
  @$pb.TagNumber(16)
  set createdAtUnix($fixnum.Int64 value) => $_setInt64(15, value);
  @$pb.TagNumber(16)
  $core.bool hasCreatedAtUnix() => $_has(15);
  @$pb.TagNumber(16)
  void clearCreatedAtUnix() => $_clearField(16);

  @$pb.TagNumber(17)
  $fixnum.Int64 get finishedAtUnix => $_getI64(16);
  @$pb.TagNumber(17)
  set finishedAtUnix($fixnum.Int64 value) => $_setInt64(16, value);
  @$pb.TagNumber(17)
  $core.bool hasFinishedAtUnix() => $_has(16);
  @$pb.TagNumber(17)
  void clearFinishedAtUnix() => $_clearField(17);

  @$pb.TagNumber(18)
  $fixnum.Int64 get scannedFiles => $_getI64(17);
  @$pb.TagNumber(18)
  set scannedFiles($fixnum.Int64 value) => $_setInt64(17, value);
  @$pb.TagNumber(18)
  $core.bool hasScannedFiles() => $_has(17);
  @$pb.TagNumber(18)
  void clearScannedFiles() => $_clearField(18);

  @$pb.TagNumber(19)
  $core.String get currentFile => $_getSZ(18);
  @$pb.TagNumber(19)
  set currentFile($core.String value) => $_setString(18, value);
  @$pb.TagNumber(19)
  $core.bool hasCurrentFile() => $_has(18);
  @$pb.TagNumber(19)
  void clearCurrentFile() => $_clearField(19);

  @$pb.TagNumber(20)
  $fixnum.Int64 get currentIndex => $_getI64(19);
  @$pb.TagNumber(20)
  set currentIndex($fixnum.Int64 value) => $_setInt64(19, value);
  @$pb.TagNumber(20)
  $core.bool hasCurrentIndex() => $_has(19);
  @$pb.TagNumber(20)
  void clearCurrentIndex() => $_clearField(20);

  /// 收到的：顶层项目是否还在原处（用户移走或删除后为 false），与 paths 一一对应
  @$pb.TagNumber(21)
  $pb.PbList<$core.bool> get present => $_getList(20);

  /// 收到的：文件名里有本机文件系统不允许的字符、改过名的文件数。只有 Windows 上会有：
  /// : * ? " < > | \ 换成相近的全角字符，见 pack/names.go。文件内容不受影响
  @$pb.TagNumber(22)
  $fixnum.Int64 get renamedFiles => $_getI64(21);
  @$pb.TagNumber(22)
  set renamedFiles($fixnum.Int64 value) => $_setInt64(21, value);
  @$pb.TagNumber(22)
  $core.bool hasRenamedFiles() => $_has(21);
  @$pb.TagNumber(22)
  void clearRenamedFiles() => $_clearField(22);

  /// 对方是谁（2.6.0）："self"（自己的设备）、"friend"、"stranger"（「所有人」模式下的陌生设备）
  @$pb.TagNumber(23)
  $core.String get peerRole => $_getSZ(22);
  @$pb.TagNumber(23)
  set peerRole($core.String value) => $_setString(22, value);
  @$pb.TagNumber(23)
  $core.bool hasPeerRole() => $_has(22);
  @$pb.TagNumber(23)
  void clearPeerRole() => $_clearField(23);

  /// 备注
  @$pb.TagNumber(24)
  $core.String get note => $_getSZ(23);
  @$pb.TagNumber(24)
  set note($core.String value) => $_setString(23, value);
  @$pb.TagNumber(24)
  $core.bool hasNote() => $_has(23);
  @$pb.TagNumber(24)
  void clearNote() => $_clearField(24);

  /// 收到的图片的缩略图（本机重新编码过的 PNG），与 items 一一对应，不是图片的为空
  @$pb.TagNumber(25)
  $pb.PbList<$core.String> get thumbs => $_getList(24);
}

class AnswerIncomingRequest extends $pb.GeneratedMessage {
  factory AnswerIncomingRequest({
    $core.String? transferId,
    $core.bool? accept,
    $core.bool? always,
  }) {
    final result = AnswerIncomingRequest._();
    if (transferId != null) result.transferId = transferId;
    if (accept != null) result.accept = accept;
    if (always != null) result.always = always;
    return result;
  }

  AnswerIncomingRequest._();

  factory AnswerIncomingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerIncomingRequest()..mergeFromBuffer(data, registry);
  factory AnswerIncomingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerIncomingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AnswerIncomingRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: AnswerIncomingRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'transferId')
    ..aOB(2, _omitFieldNames ? '' : 'accept')
    ..aOB(3, _omitFieldNames ? '' : 'always')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerIncomingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerIncomingRequest copyWith(
          void Function(AnswerIncomingRequest) updates) =>
      super.copyWith((message) => updates(message as AnswerIncomingRequest))
          as AnswerIncomingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AnswerIncomingRequest() / AnswerIncomingRequest.new instead')
  static AnswerIncomingRequest create() => AnswerIncomingRequest._();
  static $pb.GeneratedMessage $_createMessage() => AnswerIncomingRequest._();
  @$core.override
  AnswerIncomingRequest createEmptyInstance() => AnswerIncomingRequest._();
  @$core.pragma('dart2js:noInline')
  static AnswerIncomingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AnswerIncomingRequest>(
          AnswerIncomingRequest.$_createMessage);
  static AnswerIncomingRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get transferId => $_getSZ(0);
  @$pb.TagNumber(1)
  set transferId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTransferId() => $_has(0);
  @$pb.TagNumber(1)
  void clearTransferId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get accept => $_getBF(1);
  @$pb.TagNumber(2)
  set accept($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAccept() => $_has(1);
  @$pb.TagNumber(2)
  void clearAccept() => $_clearField(2);

  /// 以后自动接收这个好友的文件（陌生设备忽略）
  @$pb.TagNumber(3)
  $core.bool get always => $_getBF(2);
  @$pb.TagNumber(3)
  set always($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAlways() => $_has(2);
  @$pb.TagNumber(3)
  void clearAlways() => $_clearField(3);
}

class ListTransfersRequest extends $pb.GeneratedMessage {
  factory ListTransfersRequest({
    TransferDirection? direction,
    $core.int? limit,
    $fixnum.Int64? beforeUnix,
  }) {
    final result = ListTransfersRequest._();
    if (direction != null) result.direction = direction;
    if (limit != null) result.limit = limit;
    if (beforeUnix != null) result.beforeUnix = beforeUnix;
    return result;
  }

  ListTransfersRequest._();

  factory ListTransfersRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTransfersRequest()..mergeFromBuffer(data, registry);
  factory ListTransfersRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTransfersRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListTransfersRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ListTransfersRequest.$_createMessage)
    ..aE<TransferDirection>(1, _omitFieldNames ? '' : 'direction',
        enumValues: TransferDirection.values)
    ..aI(2, _omitFieldNames ? '' : 'limit')
    ..aInt64(3, _omitFieldNames ? '' : 'beforeUnix')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTransfersRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTransfersRequest copyWith(void Function(ListTransfersRequest) updates) =>
      super.copyWith((message) => updates(message as ListTransfersRequest))
          as ListTransfersRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListTransfersRequest() / ListTransfersRequest.new instead')
  static ListTransfersRequest create() => ListTransfersRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListTransfersRequest._();
  @$core.override
  ListTransfersRequest createEmptyInstance() => ListTransfersRequest._();
  @$core.pragma('dart2js:noInline')
  static ListTransfersRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListTransfersRequest>(
          ListTransfersRequest.$_createMessage);
  static ListTransfersRequest? _defaultInstance;

  @$pb.TagNumber(1)
  TransferDirection get direction => $_getN(0);
  @$pb.TagNumber(1)
  set direction(TransferDirection value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasDirection() => $_has(0);
  @$pb.TagNumber(1)
  void clearDirection() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get limit => $_getIZ(1);
  @$pb.TagNumber(2)
  set limit($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLimit() => $_has(1);
  @$pb.TagNumber(2)
  void clearLimit() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get beforeUnix => $_getI64(2);
  @$pb.TagNumber(3)
  set beforeUnix($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBeforeUnix() => $_has(2);
  @$pb.TagNumber(3)
  void clearBeforeUnix() => $_clearField(3);
}

class ListTransfersResponse extends $pb.GeneratedMessage {
  factory ListTransfersResponse({
    $core.Iterable<Transfer>? transfers,
  }) {
    final result = ListTransfersResponse._();
    if (transfers != null) result.transfers.addAll(transfers);
    return result;
  }

  ListTransfersResponse._();

  factory ListTransfersResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTransfersResponse()..mergeFromBuffer(data, registry);
  factory ListTransfersResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTransfersResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListTransfersResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ListTransfersResponse.$_createMessage)
    ..pPM<Transfer>(1, _omitFieldNames ? '' : 'transfers',
        subBuilder: Transfer.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTransfersResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTransfersResponse copyWith(
          void Function(ListTransfersResponse) updates) =>
      super.copyWith((message) => updates(message as ListTransfersResponse))
          as ListTransfersResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListTransfersResponse() / ListTransfersResponse.new instead')
  static ListTransfersResponse create() => ListTransfersResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListTransfersResponse._();
  @$core.override
  ListTransfersResponse createEmptyInstance() => ListTransfersResponse._();
  @$core.pragma('dart2js:noInline')
  static ListTransfersResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListTransfersResponse>(
          ListTransfersResponse.$_createMessage);
  static ListTransfersResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Transfer> get transfers => $_getList(0);
}

class DeleteTransfersRequest extends $pb.GeneratedMessage {
  factory DeleteTransfersRequest({
    $core.Iterable<$core.String>? ids,
    $core.bool? all,
    TransferDirection? direction,
  }) {
    final result = DeleteTransfersRequest._();
    if (ids != null) result.ids.addAll(ids);
    if (all != null) result.all = all;
    if (direction != null) result.direction = direction;
    return result;
  }

  DeleteTransfersRequest._();

  factory DeleteTransfersRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteTransfersRequest()..mergeFromBuffer(data, registry);
  factory DeleteTransfersRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteTransfersRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteTransfersRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: DeleteTransfersRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'ids')
    ..aOB(2, _omitFieldNames ? '' : 'all')
    ..aE<TransferDirection>(3, _omitFieldNames ? '' : 'direction',
        enumValues: TransferDirection.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTransfersRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTransfersRequest copyWith(
          void Function(DeleteTransfersRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteTransfersRequest))
          as DeleteTransfersRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteTransfersRequest() / DeleteTransfersRequest.new instead')
  static DeleteTransfersRequest create() => DeleteTransfersRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteTransfersRequest._();
  @$core.override
  DeleteTransfersRequest createEmptyInstance() => DeleteTransfersRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteTransfersRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteTransfersRequest>(
          DeleteTransfersRequest.$_createMessage);
  static DeleteTransfersRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get ids => $_getList(0);

  @$pb.TagNumber(2)
  $core.bool get all => $_getBF(1);
  @$pb.TagNumber(2)
  set all($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAll() => $_has(1);
  @$pb.TagNumber(2)
  void clearAll() => $_clearField(2);

  @$pb.TagNumber(3)
  TransferDirection get direction => $_getN(2);
  @$pb.TagNumber(3)
  set direction(TransferDirection value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasDirection() => $_has(2);
  @$pb.TagNumber(3)
  void clearDirection() => $_clearField(3);
}

class CheckReceiveDirRequest extends $pb.GeneratedMessage {
  factory CheckReceiveDirRequest({
    $core.String? path,
  }) {
    final result = CheckReceiveDirRequest._();
    if (path != null) result.path = path;
    return result;
  }

  CheckReceiveDirRequest._();

  factory CheckReceiveDirRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckReceiveDirRequest()..mergeFromBuffer(data, registry);
  factory CheckReceiveDirRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckReceiveDirRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckReceiveDirRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: CheckReceiveDirRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckReceiveDirRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckReceiveDirRequest copyWith(
          void Function(CheckReceiveDirRequest) updates) =>
      super.copyWith((message) => updates(message as CheckReceiveDirRequest))
          as CheckReceiveDirRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckReceiveDirRequest() / CheckReceiveDirRequest.new instead')
  static CheckReceiveDirRequest create() => CheckReceiveDirRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckReceiveDirRequest._();
  @$core.override
  CheckReceiveDirRequest createEmptyInstance() => CheckReceiveDirRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckReceiveDirRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckReceiveDirRequest>(
          CheckReceiveDirRequest.$_createMessage);
  static CheckReceiveDirRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);
}

class CheckReceiveDirResponse extends $pb.GeneratedMessage {
  factory CheckReceiveDirResponse({
    $core.bool? ok,
    $core.String? error,
    $fixnum.Int64? freeBytes,
    $core.String? path,
  }) {
    final result = CheckReceiveDirResponse._();
    if (ok != null) result.ok = ok;
    if (error != null) result.error = error;
    if (freeBytes != null) result.freeBytes = freeBytes;
    if (path != null) result.path = path;
    return result;
  }

  CheckReceiveDirResponse._();

  factory CheckReceiveDirResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckReceiveDirResponse()..mergeFromBuffer(data, registry);
  factory CheckReceiveDirResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckReceiveDirResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckReceiveDirResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: CheckReceiveDirResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'ok')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..aInt64(3, _omitFieldNames ? '' : 'freeBytes')
    ..aOS(4, _omitFieldNames ? '' : 'path')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckReceiveDirResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckReceiveDirResponse copyWith(
          void Function(CheckReceiveDirResponse) updates) =>
      super.copyWith((message) => updates(message as CheckReceiveDirResponse))
          as CheckReceiveDirResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckReceiveDirResponse() / CheckReceiveDirResponse.new instead')
  static CheckReceiveDirResponse create() => CheckReceiveDirResponse._();
  static $pb.GeneratedMessage $_createMessage() => CheckReceiveDirResponse._();
  @$core.override
  CheckReceiveDirResponse createEmptyInstance() => CheckReceiveDirResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckReceiveDirResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckReceiveDirResponse>(
          CheckReceiveDirResponse.$_createMessage);
  static CheckReceiveDirResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get ok => $_getBF(0);
  @$pb.TagNumber(1)
  set ok($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOk() => $_has(0);
  @$pb.TagNumber(1)
  void clearOk() => $_clearField(1);

  /// not_found / not_directory / not_writable / permission_denied
  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get freeBytes => $_getI64(2);
  @$pb.TagNumber(3)
  set freeBytes($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFreeBytes() => $_has(2);
  @$pb.TagNumber(3)
  void clearFreeBytes() => $_clearField(3);

  /// 实际检查的位置：path 为空时是当前设置的位置，没设置时是系统的「下载」文件夹
  @$pb.TagNumber(4)
  $core.String get path => $_getSZ(3);
  @$pb.TagNumber(4)
  set path($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearPath() => $_clearField(4);
}

class SubmitTextRequest extends $pb.GeneratedMessage {
  factory SubmitTextRequest({
    $core.String? text,
  }) {
    final result = SubmitTextRequest._();
    if (text != null) result.text = text;
    return result;
  }

  SubmitTextRequest._();

  factory SubmitTextRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitTextRequest()..mergeFromBuffer(data, registry);
  factory SubmitTextRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitTextRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitTextRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SubmitTextRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitTextRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitTextRequest copyWith(void Function(SubmitTextRequest) updates) =>
      super.copyWith((message) => updates(message as SubmitTextRequest))
          as SubmitTextRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SubmitTextRequest() / SubmitTextRequest.new instead')
  static SubmitTextRequest create() => SubmitTextRequest._();
  static $pb.GeneratedMessage $_createMessage() => SubmitTextRequest._();
  @$core.override
  SubmitTextRequest createEmptyInstance() => SubmitTextRequest._();
  @$core.pragma('dart2js:noInline')
  static SubmitTextRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SubmitTextRequest>(
          SubmitTextRequest.$_createMessage);
  static SubmitTextRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get text => $_getSZ(0);
  @$pb.TagNumber(1)
  set text($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasText() => $_has(0);
  @$pb.TagNumber(1)
  void clearText() => $_clearField(1);
}

class SubmitFilesRequest extends $pb.GeneratedMessage {
  factory SubmitFilesRequest({
    $core.Iterable<$core.String>? paths,
  }) {
    final result = SubmitFilesRequest._();
    if (paths != null) result.paths.addAll(paths);
    return result;
  }

  SubmitFilesRequest._();

  factory SubmitFilesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitFilesRequest()..mergeFromBuffer(data, registry);
  factory SubmitFilesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitFilesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitFilesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SubmitFilesRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'paths')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitFilesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitFilesRequest copyWith(void Function(SubmitFilesRequest) updates) =>
      super.copyWith((message) => updates(message as SubmitFilesRequest))
          as SubmitFilesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SubmitFilesRequest() / SubmitFilesRequest.new instead')
  static SubmitFilesRequest create() => SubmitFilesRequest._();
  static $pb.GeneratedMessage $_createMessage() => SubmitFilesRequest._();
  @$core.override
  SubmitFilesRequest createEmptyInstance() => SubmitFilesRequest._();
  @$core.pragma('dart2js:noInline')
  static SubmitFilesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitFilesRequest>(
          SubmitFilesRequest.$_createMessage);
  static SubmitFilesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get paths => $_getList(0);
}

class WebShareStatus extends $pb.GeneratedMessage {
  factory WebShareStatus({
    $core.bool? enabled,
    $core.bool? listening,
    $core.int? port,
    $core.bool? portFallback,
    $core.String? error,
    $core.Iterable<$core.String>? addresses,
    $core.Iterable<WebSession>? sessions,
    $core.String? inviteUsed,
  }) {
    final result = WebShareStatus._();
    if (enabled != null) result.enabled = enabled;
    if (listening != null) result.listening = listening;
    if (port != null) result.port = port;
    if (portFallback != null) result.portFallback = portFallback;
    if (error != null) result.error = error;
    if (addresses != null) result.addresses.addAll(addresses);
    if (sessions != null) result.sessions.addAll(sessions);
    if (inviteUsed != null) result.inviteUsed = inviteUsed;
    return result;
  }

  WebShareStatus._();

  factory WebShareStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WebShareStatus()..mergeFromBuffer(data, registry);
  factory WebShareStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WebShareStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WebShareStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: WebShareStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'enabled')
    ..aOB(2, _omitFieldNames ? '' : 'listening')
    ..aI(3, _omitFieldNames ? '' : 'port')
    ..aOB(4, _omitFieldNames ? '' : 'portFallback')
    ..aOS(5, _omitFieldNames ? '' : 'error')
    ..pPS(6, _omitFieldNames ? '' : 'addresses')
    ..pPM<WebSession>(7, _omitFieldNames ? '' : 'sessions',
        subBuilder: WebSession.$_createMessage)
    ..aOS(8, _omitFieldNames ? '' : 'inviteUsed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WebShareStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WebShareStatus copyWith(void Function(WebShareStatus) updates) =>
      super.copyWith((message) => updates(message as WebShareStatus))
          as WebShareStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WebShareStatus() / WebShareStatus.new instead')
  static WebShareStatus create() => WebShareStatus._();
  static $pb.GeneratedMessage $_createMessage() => WebShareStatus._();
  @$core.override
  WebShareStatus createEmptyInstance() => WebShareStatus._();
  @$core.pragma('dart2js:noInline')
  static WebShareStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WebShareStatus>(
          WebShareStatus.$_createMessage);
  static WebShareStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get enabled => $_getBF(0);
  @$pb.TagNumber(1)
  set enabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearEnabled() => $_clearField(1);

  /// 开关打开且端口已在监听
  @$pb.TagNumber(2)
  $core.bool get listening => $_getBF(1);
  @$pb.TagNumber(2)
  set listening($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasListening() => $_has(1);
  @$pb.TagNumber(2)
  void clearListening() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get port => $_getIZ(2);
  @$pb.TagNumber(3)
  set port($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPort() => $_has(2);
  @$pb.TagNumber(3)
  void clearPort() => $_clearField(3);

  /// 固定端口被占用，改用了随机端口：以前收藏的网址打不开，要重新扫码
  @$pb.TagNumber(4)
  $core.bool get portFallback => $_getBF(3);
  @$pb.TagNumber(4)
  set portFallback($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPortFallback() => $_has(3);
  @$pb.TagNumber(4)
  void clearPortFallback() => $_clearField(4);

  /// 监听失败的原因（开关开着但没在监听时）
  @$pb.TagNumber(5)
  $core.String get error => $_getSZ(4);
  @$pb.TagNumber(5)
  set error($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasError() => $_has(4);
  @$pb.TagNumber(5)
  void clearError() => $_clearField(5);

  /// 本机的局域网地址（不带端口），默认路由所在的网卡排第一
  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get addresses => $_getList(5);

  @$pb.TagNumber(7)
  $pb.PbList<WebSession> get sessions => $_getList(6);

  /// 刚被扫码用掉的二维码（只在 web_share_changed 事件里有），二维码窗口据此换一张新的
  @$pb.TagNumber(8)
  $core.String get inviteUsed => $_getSZ(7);
  @$pb.TagNumber(8)
  set inviteUsed($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasInviteUsed() => $_has(7);
  @$pb.TagNumber(8)
  void clearInviteUsed() => $_clearField(8);
}

class WebSession extends $pb.GeneratedMessage {
  factory WebSession({
    $core.String? id,
    $core.String? name,
    $fixnum.Int64? createdAtUnix,
    $fixnum.Int64? lastSeenUnix,
  }) {
    final result = WebSession._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (createdAtUnix != null) result.createdAtUnix = createdAtUnix;
    if (lastSeenUnix != null) result.lastSeenUnix = lastSeenUnix;
    return result;
  }

  WebSession._();

  factory WebSession.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WebSession()..mergeFromBuffer(data, registry);
  factory WebSession.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WebSession()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WebSession',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: WebSession.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aInt64(3, _omitFieldNames ? '' : 'createdAtUnix')
    ..aInt64(4, _omitFieldNames ? '' : 'lastSeenUnix')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WebSession clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WebSession copyWith(void Function(WebSession) updates) =>
      super.copyWith((message) => updates(message as WebSession)) as WebSession;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WebSession() / WebSession.new instead')
  static WebSession create() => WebSession._();
  static $pb.GeneratedMessage $_createMessage() => WebSession._();
  @$core.override
  WebSession createEmptyInstance() => WebSession._();
  @$core.pragma('dart2js:noInline')
  static WebSession getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WebSession>(WebSession.$_createMessage);
  static WebSession? _defaultInstance;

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
  $fixnum.Int64 get createdAtUnix => $_getI64(2);
  @$pb.TagNumber(3)
  set createdAtUnix($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCreatedAtUnix() => $_has(2);
  @$pb.TagNumber(3)
  void clearCreatedAtUnix() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get lastSeenUnix => $_getI64(3);
  @$pb.TagNumber(4)
  set lastSeenUnix($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLastSeenUnix() => $_has(3);
  @$pb.TagNumber(4)
  void clearLastSeenUnix() => $_clearField(4);
}

class SetWebShareRequest extends $pb.GeneratedMessage {
  factory SetWebShareRequest({
    $core.bool? enabled,
  }) {
    final result = SetWebShareRequest._();
    if (enabled != null) result.enabled = enabled;
    return result;
  }

  SetWebShareRequest._();

  factory SetWebShareRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetWebShareRequest()..mergeFromBuffer(data, registry);
  factory SetWebShareRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetWebShareRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetWebShareRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SetWebShareRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'enabled')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetWebShareRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetWebShareRequest copyWith(void Function(SetWebShareRequest) updates) =>
      super.copyWith((message) => updates(message as SetWebShareRequest))
          as SetWebShareRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetWebShareRequest() / SetWebShareRequest.new instead')
  static SetWebShareRequest create() => SetWebShareRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetWebShareRequest._();
  @$core.override
  SetWebShareRequest createEmptyInstance() => SetWebShareRequest._();
  @$core.pragma('dart2js:noInline')
  static SetWebShareRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetWebShareRequest>(
          SetWebShareRequest.$_createMessage);
  static SetWebShareRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get enabled => $_getBF(0);
  @$pb.TagNumber(1)
  set enabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearEnabled() => $_clearField(1);
}

class NewWebShareInviteRequest extends $pb.GeneratedMessage {
  factory NewWebShareInviteRequest({
    $core.String? address,
  }) {
    final result = NewWebShareInviteRequest._();
    if (address != null) result.address = address;
    return result;
  }

  NewWebShareInviteRequest._();

  factory NewWebShareInviteRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NewWebShareInviteRequest()..mergeFromBuffer(data, registry);
  factory NewWebShareInviteRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NewWebShareInviteRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NewWebShareInviteRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: NewWebShareInviteRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'address')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NewWebShareInviteRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NewWebShareInviteRequest copyWith(
          void Function(NewWebShareInviteRequest) updates) =>
      super.copyWith((message) => updates(message as NewWebShareInviteRequest))
          as NewWebShareInviteRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NewWebShareInviteRequest() / NewWebShareInviteRequest.new instead')
  static NewWebShareInviteRequest create() => NewWebShareInviteRequest._();
  static $pb.GeneratedMessage $_createMessage() => NewWebShareInviteRequest._();
  @$core.override
  NewWebShareInviteRequest createEmptyInstance() =>
      NewWebShareInviteRequest._();
  @$core.pragma('dart2js:noInline')
  static NewWebShareInviteRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NewWebShareInviteRequest>(
          NewWebShareInviteRequest.$_createMessage);
  static NewWebShareInviteRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get address => $_getSZ(0);
  @$pb.TagNumber(1)
  set address($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAddress() => $_has(0);
  @$pb.TagNumber(1)
  void clearAddress() => $_clearField(1);
}

class WebShareInvite extends $pb.GeneratedMessage {
  factory WebShareInvite({
    $core.String? id,
    $core.String? url,
    $fixnum.Int64? expiresAtUnix,
    $core.int? qrSize,
    $core.List<$core.int>? qrModules,
  }) {
    final result = WebShareInvite._();
    if (id != null) result.id = id;
    if (url != null) result.url = url;
    if (expiresAtUnix != null) result.expiresAtUnix = expiresAtUnix;
    if (qrSize != null) result.qrSize = qrSize;
    if (qrModules != null) result.qrModules = qrModules;
    return result;
  }

  WebShareInvite._();

  factory WebShareInvite.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WebShareInvite()..mergeFromBuffer(data, registry);
  factory WebShareInvite.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WebShareInvite()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WebShareInvite',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: WebShareInvite.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'url')
    ..aInt64(3, _omitFieldNames ? '' : 'expiresAtUnix')
    ..aI(4, _omitFieldNames ? '' : 'qrSize')
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'qrModules', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WebShareInvite clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WebShareInvite copyWith(void Function(WebShareInvite) updates) =>
      super.copyWith((message) => updates(message as WebShareInvite))
          as WebShareInvite;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WebShareInvite() / WebShareInvite.new instead')
  static WebShareInvite create() => WebShareInvite._();
  static $pb.GeneratedMessage $_createMessage() => WebShareInvite._();
  @$core.override
  WebShareInvite createEmptyInstance() => WebShareInvite._();
  @$core.pragma('dart2js:noInline')
  static WebShareInvite getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WebShareInvite>(
          WebShareInvite.$_createMessage);
  static WebShareInvite? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get url => $_getSZ(1);
  @$pb.TagNumber(2)
  set url($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearUrl() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get expiresAtUnix => $_getI64(2);
  @$pb.TagNumber(3)
  set expiresAtUnix($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasExpiresAtUnix() => $_has(2);
  @$pb.TagNumber(3)
  void clearExpiresAtUnix() => $_clearField(3);

  /// 二维码点阵，界面按它画方块：边长（模块数）与按行排列的模块，每个字节一个，1 为深色
  @$pb.TagNumber(4)
  $core.int get qrSize => $_getIZ(3);
  @$pb.TagNumber(4)
  set qrSize($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasQrSize() => $_has(3);
  @$pb.TagNumber(4)
  void clearQrSize() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.int> get qrModules => $_getN(4);
  @$pb.TagNumber(5)
  set qrModules($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasQrModules() => $_has(4);
  @$pb.TagNumber(5)
  void clearQrModules() => $_clearField(5);
}

class WebShareInviteRef extends $pb.GeneratedMessage {
  factory WebShareInviteRef({
    $core.String? id,
  }) {
    final result = WebShareInviteRef._();
    if (id != null) result.id = id;
    return result;
  }

  WebShareInviteRef._();

  factory WebShareInviteRef.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WebShareInviteRef()..mergeFromBuffer(data, registry);
  factory WebShareInviteRef.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WebShareInviteRef()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WebShareInviteRef',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: WebShareInviteRef.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WebShareInviteRef clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WebShareInviteRef copyWith(void Function(WebShareInviteRef) updates) =>
      super.copyWith((message) => updates(message as WebShareInviteRef))
          as WebShareInviteRef;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WebShareInviteRef() / WebShareInviteRef.new instead')
  static WebShareInviteRef create() => WebShareInviteRef._();
  static $pb.GeneratedMessage $_createMessage() => WebShareInviteRef._();
  @$core.override
  WebShareInviteRef createEmptyInstance() => WebShareInviteRef._();
  @$core.pragma('dart2js:noInline')
  static WebShareInviteRef getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WebShareInviteRef>(
          WebShareInviteRef.$_createMessage);
  static WebShareInviteRef? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class WebSessionRef extends $pb.GeneratedMessage {
  factory WebSessionRef({
    $core.String? id,
  }) {
    final result = WebSessionRef._();
    if (id != null) result.id = id;
    return result;
  }

  WebSessionRef._();

  factory WebSessionRef.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WebSessionRef()..mergeFromBuffer(data, registry);
  factory WebSessionRef.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WebSessionRef()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WebSessionRef',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: WebSessionRef.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WebSessionRef clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WebSessionRef copyWith(void Function(WebSessionRef) updates) =>
      super.copyWith((message) => updates(message as WebSessionRef))
          as WebSessionRef;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WebSessionRef() / WebSessionRef.new instead')
  static WebSessionRef create() => WebSessionRef._();
  static $pb.GeneratedMessage $_createMessage() => WebSessionRef._();
  @$core.override
  WebSessionRef createEmptyInstance() => WebSessionRef._();
  @$core.pragma('dart2js:noInline')
  static WebSessionRef getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WebSessionRef>(
          WebSessionRef.$_createMessage);
  static WebSessionRef? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class ThemeInfo extends $pb.GeneratedMessage {
  factory ThemeInfo({
    $core.String? id,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? name,
    $core.bool? builtin,
    $core.String? base,
  }) {
    final result = ThemeInfo._();
    if (id != null) result.id = id;
    if (name != null) result.name.addEntries(name);
    if (builtin != null) result.builtin = builtin;
    if (base != null) result.base = base;
    return result;
  }

  ThemeInfo._();

  factory ThemeInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThemeInfo()..mergeFromBuffer(data, registry);
  factory ThemeInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThemeInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThemeInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ThemeInfo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..m<$core.String, $core.String>(2, _omitFieldNames ? '' : 'name',
        entryClassName: 'ThemeInfo.NameEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('pasteferry.v1'))
    ..aOB(3, _omitFieldNames ? '' : 'builtin')
    ..aOS(4, _omitFieldNames ? '' : 'base')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThemeInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThemeInfo copyWith(void Function(ThemeInfo) updates) =>
      super.copyWith((message) => updates(message as ThemeInfo)) as ThemeInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ThemeInfo() / ThemeInfo.new instead')
  static ThemeInfo create() => ThemeInfo._();
  static $pb.GeneratedMessage $_createMessage() => ThemeInfo._();
  @$core.override
  ThemeInfo createEmptyInstance() => ThemeInfo._();
  @$core.pragma('dart2js:noInline')
  static ThemeInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ThemeInfo>(ThemeInfo.$_createMessage);
  static ThemeInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// 界面语言（"zh-Hans"、"en" 等）到名字；没有当前语言时界面取 "en"，再没有就显示 id
  @$pb.TagNumber(2)
  $pb.PbMap<$core.String, $core.String> get name => $_getMap(1);

  @$pb.TagNumber(3)
  $core.bool get builtin => $_getBF(2);
  @$pb.TagNumber(3)
  set builtin($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBuiltin() => $_has(2);
  @$pb.TagNumber(3)
  void clearBuiltin() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get base => $_getSZ(3);
  @$pb.TagNumber(4)
  set base($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasBase() => $_has(3);
  @$pb.TagNumber(4)
  void clearBase() => $_clearField(4);
}

class ListThemesResponse extends $pb.GeneratedMessage {
  factory ListThemesResponse({
    $core.Iterable<ThemeInfo>? themes,
  }) {
    final result = ListThemesResponse._();
    if (themes != null) result.themes.addAll(themes);
    return result;
  }

  ListThemesResponse._();

  factory ListThemesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListThemesResponse()..mergeFromBuffer(data, registry);
  factory ListThemesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListThemesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListThemesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ListThemesResponse.$_createMessage)
    ..pPM<ThemeInfo>(1, _omitFieldNames ? '' : 'themes',
        subBuilder: ThemeInfo.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListThemesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListThemesResponse copyWith(void Function(ListThemesResponse) updates) =>
      super.copyWith((message) => updates(message as ListThemesResponse))
          as ListThemesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListThemesResponse() / ListThemesResponse.new instead')
  static ListThemesResponse create() => ListThemesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListThemesResponse._();
  @$core.override
  ListThemesResponse createEmptyInstance() => ListThemesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListThemesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListThemesResponse>(
          ListThemesResponse.$_createMessage);
  static ListThemesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ThemeInfo> get themes => $_getList(0);
}

class GetThemeRequest extends $pb.GeneratedMessage {
  factory GetThemeRequest({
    $core.String? id,
    $core.bool? resolved,
  }) {
    final result = GetThemeRequest._();
    if (id != null) result.id = id;
    if (resolved != null) result.resolved = resolved;
    return result;
  }

  GetThemeRequest._();

  factory GetThemeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetThemeRequest()..mergeFromBuffer(data, registry);
  factory GetThemeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetThemeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetThemeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: GetThemeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOB(2, _omitFieldNames ? '' : 'resolved')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetThemeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetThemeRequest copyWith(void Function(GetThemeRequest) updates) =>
      super.copyWith((message) => updates(message as GetThemeRequest))
          as GetThemeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetThemeRequest() / GetThemeRequest.new instead')
  static GetThemeRequest create() => GetThemeRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetThemeRequest._();
  @$core.override
  GetThemeRequest createEmptyInstance() => GetThemeRequest._();
  @$core.pragma('dart2js:noInline')
  static GetThemeRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetThemeRequest>(
          GetThemeRequest.$_createMessage);
  static GetThemeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get resolved => $_getBF(1);
  @$pb.TagNumber(2)
  set resolved($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasResolved() => $_has(1);
  @$pb.TagNumber(2)
  void clearResolved() => $_clearField(2);
}

class ThemeJson extends $pb.GeneratedMessage {
  factory ThemeJson({
    $core.String? json,
  }) {
    final result = ThemeJson._();
    if (json != null) result.json = json;
    return result;
  }

  ThemeJson._();

  factory ThemeJson.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThemeJson()..mergeFromBuffer(data, registry);
  factory ThemeJson.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThemeJson()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThemeJson',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ThemeJson.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThemeJson clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThemeJson copyWith(void Function(ThemeJson) updates) =>
      super.copyWith((message) => updates(message as ThemeJson)) as ThemeJson;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ThemeJson() / ThemeJson.new instead')
  static ThemeJson create() => ThemeJson._();
  static $pb.GeneratedMessage $_createMessage() => ThemeJson._();
  @$core.override
  ThemeJson createEmptyInstance() => ThemeJson._();
  @$core.pragma('dart2js:noInline')
  static ThemeJson getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ThemeJson>(ThemeJson.$_createMessage);
  static ThemeJson? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class PutThemeRequest extends $pb.GeneratedMessage {
  factory PutThemeRequest({
    $core.String? json,
    $core.bool? dryRun,
  }) {
    final result = PutThemeRequest._();
    if (json != null) result.json = json;
    if (dryRun != null) result.dryRun = dryRun;
    return result;
  }

  PutThemeRequest._();

  factory PutThemeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PutThemeRequest()..mergeFromBuffer(data, registry);
  factory PutThemeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PutThemeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PutThemeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: PutThemeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..aOB(2, _omitFieldNames ? '' : 'dryRun')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PutThemeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PutThemeRequest copyWith(void Function(PutThemeRequest) updates) =>
      super.copyWith((message) => updates(message as PutThemeRequest))
          as PutThemeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PutThemeRequest() / PutThemeRequest.new instead')
  static PutThemeRequest create() => PutThemeRequest._();
  static $pb.GeneratedMessage $_createMessage() => PutThemeRequest._();
  @$core.override
  PutThemeRequest createEmptyInstance() => PutThemeRequest._();
  @$core.pragma('dart2js:noInline')
  static PutThemeRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PutThemeRequest>(
          PutThemeRequest.$_createMessage);
  static PutThemeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get dryRun => $_getBF(1);
  @$pb.TagNumber(2)
  set dryRun($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDryRun() => $_has(1);
  @$pb.TagNumber(2)
  void clearDryRun() => $_clearField(2);
}

/// 一对颜色的对比度不够（design/themes.md 第 8 节）
class ThemeWarning extends $pb.GeneratedMessage {
  factory ThemeWarning({
    $core.String? mode,
    $core.String? foreground,
    $core.String? background,
    $core.double? ratio,
    $core.double? minimum,
  }) {
    final result = ThemeWarning._();
    if (mode != null) result.mode = mode;
    if (foreground != null) result.foreground = foreground;
    if (background != null) result.background = background;
    if (ratio != null) result.ratio = ratio;
    if (minimum != null) result.minimum = minimum;
    return result;
  }

  ThemeWarning._();

  factory ThemeWarning.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThemeWarning()..mergeFromBuffer(data, registry);
  factory ThemeWarning.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThemeWarning()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThemeWarning',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ThemeWarning.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'mode')
    ..aOS(2, _omitFieldNames ? '' : 'foreground')
    ..aOS(3, _omitFieldNames ? '' : 'background')
    ..aD(4, _omitFieldNames ? '' : 'ratio')
    ..aD(5, _omitFieldNames ? '' : 'minimum')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThemeWarning clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThemeWarning copyWith(void Function(ThemeWarning) updates) =>
      super.copyWith((message) => updates(message as ThemeWarning))
          as ThemeWarning;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ThemeWarning() / ThemeWarning.new instead')
  static ThemeWarning create() => ThemeWarning._();
  static $pb.GeneratedMessage $_createMessage() => ThemeWarning._();
  @$core.override
  ThemeWarning createEmptyInstance() => ThemeWarning._();
  @$core.pragma('dart2js:noInline')
  static ThemeWarning getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ThemeWarning>(
          ThemeWarning.$_createMessage);
  static ThemeWarning? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get mode => $_getSZ(0);
  @$pb.TagNumber(1)
  set mode($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMode() => $_has(0);
  @$pb.TagNumber(1)
  void clearMode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get foreground => $_getSZ(1);
  @$pb.TagNumber(2)
  set foreground($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasForeground() => $_has(1);
  @$pb.TagNumber(2)
  void clearForeground() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get background => $_getSZ(2);
  @$pb.TagNumber(3)
  set background($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBackground() => $_has(2);
  @$pb.TagNumber(3)
  void clearBackground() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get ratio => $_getN(3);
  @$pb.TagNumber(4)
  set ratio($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRatio() => $_has(3);
  @$pb.TagNumber(4)
  void clearRatio() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get minimum => $_getN(4);
  @$pb.TagNumber(5)
  set minimum($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasMinimum() => $_has(4);
  @$pb.TagNumber(5)
  void clearMinimum() => $_clearField(5);
}

class PutThemeResponse extends $pb.GeneratedMessage {
  factory PutThemeResponse({
    $core.String? id,
    $core.Iterable<ThemeWarning>? warnings,
  }) {
    final result = PutThemeResponse._();
    if (id != null) result.id = id;
    if (warnings != null) result.warnings.addAll(warnings);
    return result;
  }

  PutThemeResponse._();

  factory PutThemeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PutThemeResponse()..mergeFromBuffer(data, registry);
  factory PutThemeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PutThemeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PutThemeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: PutThemeResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..pPM<ThemeWarning>(2, _omitFieldNames ? '' : 'warnings',
        subBuilder: ThemeWarning.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PutThemeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PutThemeResponse copyWith(void Function(PutThemeResponse) updates) =>
      super.copyWith((message) => updates(message as PutThemeResponse))
          as PutThemeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PutThemeResponse() / PutThemeResponse.new instead')
  static PutThemeResponse create() => PutThemeResponse._();
  static $pb.GeneratedMessage $_createMessage() => PutThemeResponse._();
  @$core.override
  PutThemeResponse createEmptyInstance() => PutThemeResponse._();
  @$core.pragma('dart2js:noInline')
  static PutThemeResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PutThemeResponse>(
          PutThemeResponse.$_createMessage);
  static PutThemeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<ThemeWarning> get warnings => $_getList(1);
}

class ThemeRef extends $pb.GeneratedMessage {
  factory ThemeRef({
    $core.String? id,
  }) {
    final result = ThemeRef._();
    if (id != null) result.id = id;
    return result;
  }

  ThemeRef._();

  factory ThemeRef.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThemeRef()..mergeFromBuffer(data, registry);
  factory ThemeRef.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThemeRef()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThemeRef',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ThemeRef.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThemeRef clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThemeRef copyWith(void Function(ThemeRef) updates) =>
      super.copyWith((message) => updates(message as ThemeRef)) as ThemeRef;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ThemeRef() / ThemeRef.new instead')
  static ThemeRef create() => ThemeRef._();
  static $pb.GeneratedMessage $_createMessage() => ThemeRef._();
  @$core.override
  ThemeRef createEmptyInstance() => ThemeRef._();
  @$core.pragma('dart2js:noInline')
  static ThemeRef getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ThemeRef>(ThemeRef.$_createMessage);
  static ThemeRef? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class ImportBackgroundRequest extends $pb.GeneratedMessage {
  factory ImportBackgroundRequest({
    $core.String? path,
    $core.List<$core.int>? image,
  }) {
    final result = ImportBackgroundRequest._();
    if (path != null) result.path = path;
    if (image != null) result.image = image;
    return result;
  }

  ImportBackgroundRequest._();

  factory ImportBackgroundRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportBackgroundRequest()..mergeFromBuffer(data, registry);
  factory ImportBackgroundRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportBackgroundRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImportBackgroundRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ImportBackgroundRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'image', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportBackgroundRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportBackgroundRequest copyWith(
          void Function(ImportBackgroundRequest) updates) =>
      super.copyWith((message) => updates(message as ImportBackgroundRequest))
          as ImportBackgroundRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ImportBackgroundRequest() / ImportBackgroundRequest.new instead')
  static ImportBackgroundRequest create() => ImportBackgroundRequest._();
  static $pb.GeneratedMessage $_createMessage() => ImportBackgroundRequest._();
  @$core.override
  ImportBackgroundRequest createEmptyInstance() => ImportBackgroundRequest._();
  @$core.pragma('dart2js:noInline')
  static ImportBackgroundRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImportBackgroundRequest>(
          ImportBackgroundRequest.$_createMessage);
  static ImportBackgroundRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get image => $_getN(1);
  @$pb.TagNumber(2)
  set image($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasImage() => $_has(1);
  @$pb.TagNumber(2)
  void clearImage() => $_clearField(2);
}

/// 导入后的背景图。主题里写成 "user:" 加上 sha256 引用它
class BackgroundInfo extends $pb.GeneratedMessage {
  factory BackgroundInfo({
    $core.String? sha256,
    $core.int? width,
    $core.int? height,
    $core.String? format,
    $core.double? luminance,
    $core.double? luminanceSpread,
    $core.Iterable<$core.String>? colors,
    $core.double? minScrimDark,
    $core.double? minScrimLight,
  }) {
    final result = BackgroundInfo._();
    if (sha256 != null) result.sha256 = sha256;
    if (width != null) result.width = width;
    if (height != null) result.height = height;
    if (format != null) result.format = format;
    if (luminance != null) result.luminance = luminance;
    if (luminanceSpread != null) result.luminanceSpread = luminanceSpread;
    if (colors != null) result.colors.addAll(colors);
    if (minScrimDark != null) result.minScrimDark = minScrimDark;
    if (minScrimLight != null) result.minScrimLight = minScrimLight;
    return result;
  }

  BackgroundInfo._();

  factory BackgroundInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackgroundInfo()..mergeFromBuffer(data, registry);
  factory BackgroundInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackgroundInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackgroundInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: BackgroundInfo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sha256')
    ..aI(2, _omitFieldNames ? '' : 'width')
    ..aI(3, _omitFieldNames ? '' : 'height')
    ..aOS(4, _omitFieldNames ? '' : 'format')
    ..aD(5, _omitFieldNames ? '' : 'luminance')
    ..aD(6, _omitFieldNames ? '' : 'luminanceSpread')
    ..pPS(7, _omitFieldNames ? '' : 'colors')
    ..aD(8, _omitFieldNames ? '' : 'minScrimDark')
    ..aD(9, _omitFieldNames ? '' : 'minScrimLight')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackgroundInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackgroundInfo copyWith(void Function(BackgroundInfo) updates) =>
      super.copyWith((message) => updates(message as BackgroundInfo))
          as BackgroundInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BackgroundInfo() / BackgroundInfo.new instead')
  static BackgroundInfo create() => BackgroundInfo._();
  static $pb.GeneratedMessage $_createMessage() => BackgroundInfo._();
  @$core.override
  BackgroundInfo createEmptyInstance() => BackgroundInfo._();
  @$core.pragma('dart2js:noInline')
  static BackgroundInfo getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BackgroundInfo>(
          BackgroundInfo.$_createMessage);
  static BackgroundInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sha256 => $_getSZ(0);
  @$pb.TagNumber(1)
  set sha256($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSha256() => $_has(0);
  @$pb.TagNumber(1)
  void clearSha256() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get width => $_getIZ(1);
  @$pb.TagNumber(2)
  set width($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasWidth() => $_has(1);
  @$pb.TagNumber(2)
  void clearWidth() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get height => $_getIZ(2);
  @$pb.TagNumber(3)
  set height($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHeight() => $_has(2);
  @$pb.TagNumber(3)
  void clearHeight() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get format => $_getSZ(3);
  @$pb.TagNumber(4)
  set format($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFormat() => $_has(3);
  @$pb.TagNumber(4)
  void clearFormat() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get luminance => $_getN(4);
  @$pb.TagNumber(5)
  set luminance($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLuminance() => $_has(4);
  @$pb.TagNumber(5)
  void clearLuminance() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.double get luminanceSpread => $_getN(5);
  @$pb.TagNumber(6)
  set luminanceSpread($core.double value) => $_setDouble(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLuminanceSpread() => $_has(5);
  @$pb.TagNumber(6)
  void clearLuminanceSpread() => $_clearField(6);

  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get colors => $_getList(6);

  /// 让白字在最亮的区域也达到 4.5:1，黑色遮罩至少要多浓（0 到 1）
  @$pb.TagNumber(8)
  $core.double get minScrimDark => $_getN(7);
  @$pb.TagNumber(8)
  set minScrimDark($core.double value) => $_setDouble(7, value);
  @$pb.TagNumber(8)
  $core.bool hasMinScrimDark() => $_has(7);
  @$pb.TagNumber(8)
  void clearMinScrimDark() => $_clearField(8);

  /// 让黑字在最暗的区域也达到 4.5:1，白色遮罩至少要多浓（0 到 1）
  @$pb.TagNumber(9)
  $core.double get minScrimLight => $_getN(8);
  @$pb.TagNumber(9)
  set minScrimLight($core.double value) => $_setDouble(8, value);
  @$pb.TagNumber(9)
  $core.bool hasMinScrimLight() => $_has(8);
  @$pb.TagNumber(9)
  void clearMinScrimLight() => $_clearField(9);
}

class GetBackgroundRequest extends $pb.GeneratedMessage {
  factory GetBackgroundRequest({
    $core.String? sha256,
    $core.bool? blurred,
  }) {
    final result = GetBackgroundRequest._();
    if (sha256 != null) result.sha256 = sha256;
    if (blurred != null) result.blurred = blurred;
    return result;
  }

  GetBackgroundRequest._();

  factory GetBackgroundRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBackgroundRequest()..mergeFromBuffer(data, registry);
  factory GetBackgroundRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBackgroundRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBackgroundRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: GetBackgroundRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sha256')
    ..aOB(2, _omitFieldNames ? '' : 'blurred')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBackgroundRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBackgroundRequest copyWith(void Function(GetBackgroundRequest) updates) =>
      super.copyWith((message) => updates(message as GetBackgroundRequest))
          as GetBackgroundRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetBackgroundRequest() / GetBackgroundRequest.new instead')
  static GetBackgroundRequest create() => GetBackgroundRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetBackgroundRequest._();
  @$core.override
  GetBackgroundRequest createEmptyInstance() => GetBackgroundRequest._();
  @$core.pragma('dart2js:noInline')
  static GetBackgroundRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetBackgroundRequest>(
          GetBackgroundRequest.$_createMessage);
  static GetBackgroundRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sha256 => $_getSZ(0);
  @$pb.TagNumber(1)
  set sha256($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSha256() => $_has(0);
  @$pb.TagNumber(1)
  void clearSha256() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get blurred => $_getBF(1);
  @$pb.TagNumber(2)
  set blurred($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBlurred() => $_has(1);
  @$pb.TagNumber(2)
  void clearBlurred() => $_clearField(2);
}

class BackgroundImage extends $pb.GeneratedMessage {
  factory BackgroundImage({
    $core.List<$core.int>? data,
    $core.String? format,
  }) {
    final result = BackgroundImage._();
    if (data != null) result.data = data;
    if (format != null) result.format = format;
    return result;
  }

  BackgroundImage._();

  factory BackgroundImage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackgroundImage()..mergeFromBuffer(data, registry);
  factory BackgroundImage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackgroundImage()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackgroundImage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: BackgroundImage.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..aOS(2, _omitFieldNames ? '' : 'format')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackgroundImage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackgroundImage copyWith(void Function(BackgroundImage) updates) =>
      super.copyWith((message) => updates(message as BackgroundImage))
          as BackgroundImage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BackgroundImage() / BackgroundImage.new instead')
  static BackgroundImage create() => BackgroundImage._();
  static $pb.GeneratedMessage $_createMessage() => BackgroundImage._();
  @$core.override
  BackgroundImage createEmptyInstance() => BackgroundImage._();
  @$core.pragma('dart2js:noInline')
  static BackgroundImage getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BackgroundImage>(
          BackgroundImage.$_createMessage);
  static BackgroundImage? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get data => $_getN(0);
  @$pb.TagNumber(1)
  set data($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get format => $_getSZ(1);
  @$pb.TagNumber(2)
  set format($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFormat() => $_has(1);
  @$pb.TagNumber(2)
  void clearFormat() => $_clearField(2);
}

class BackgroundRef extends $pb.GeneratedMessage {
  factory BackgroundRef({
    $core.String? sha256,
  }) {
    final result = BackgroundRef._();
    if (sha256 != null) result.sha256 = sha256;
    return result;
  }

  BackgroundRef._();

  factory BackgroundRef.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackgroundRef()..mergeFromBuffer(data, registry);
  factory BackgroundRef.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackgroundRef()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackgroundRef',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: BackgroundRef.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sha256')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackgroundRef clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackgroundRef copyWith(void Function(BackgroundRef) updates) =>
      super.copyWith((message) => updates(message as BackgroundRef))
          as BackgroundRef;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BackgroundRef() / BackgroundRef.new instead')
  static BackgroundRef create() => BackgroundRef._();
  static $pb.GeneratedMessage $_createMessage() => BackgroundRef._();
  @$core.override
  BackgroundRef createEmptyInstance() => BackgroundRef._();
  @$core.pragma('dart2js:noInline')
  static BackgroundRef getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BackgroundRef>(
          BackgroundRef.$_createMessage);
  static BackgroundRef? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sha256 => $_getSZ(0);
  @$pb.TagNumber(1)
  set sha256($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSha256() => $_has(0);
  @$pb.TagNumber(1)
  void clearSha256() => $_clearField(1);
}

class ThemesChanged extends $pb.GeneratedMessage {
  factory ThemesChanged({
    $core.Iterable<$core.String>? ids,
  }) {
    final result = ThemesChanged._();
    if (ids != null) result.ids.addAll(ids);
    return result;
  }

  ThemesChanged._();

  factory ThemesChanged.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThemesChanged()..mergeFromBuffer(data, registry);
  factory ThemesChanged.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThemesChanged()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThemesChanged',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ThemesChanged.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'ids')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThemesChanged clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThemesChanged copyWith(void Function(ThemesChanged) updates) =>
      super.copyWith((message) => updates(message as ThemesChanged))
          as ThemesChanged;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ThemesChanged() / ThemesChanged.new instead')
  static ThemesChanged create() => ThemesChanged._();
  static $pb.GeneratedMessage $_createMessage() => ThemesChanged._();
  @$core.override
  ThemesChanged createEmptyInstance() => ThemesChanged._();
  @$core.pragma('dart2js:noInline')
  static ThemesChanged getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ThemesChanged>(
          ThemesChanged.$_createMessage);
  static ThemesChanged? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get ids => $_getList(0);
}

class SharedSpacePeerState extends $pb.GeneratedMessage {
  factory SharedSpacePeerState({
    $core.String? deviceId,
    $core.String? deviceName,
    $core.String? platform,
    $core.bool? online,
    ConnectionKind? connection,
    $core.bool? supported,
    $core.bool? peerEnabled,
    $core.bool? excluded,
    $core.bool? active,
    $core.int? pendingCount,
    $core.String? appVersion,
  }) {
    final result = SharedSpacePeerState._();
    if (deviceId != null) result.deviceId = deviceId;
    if (deviceName != null) result.deviceName = deviceName;
    if (platform != null) result.platform = platform;
    if (online != null) result.online = online;
    if (connection != null) result.connection = connection;
    if (supported != null) result.supported = supported;
    if (peerEnabled != null) result.peerEnabled = peerEnabled;
    if (excluded != null) result.excluded = excluded;
    if (active != null) result.active = active;
    if (pendingCount != null) result.pendingCount = pendingCount;
    if (appVersion != null) result.appVersion = appVersion;
    return result;
  }

  SharedSpacePeerState._();

  factory SharedSpacePeerState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpacePeerState()..mergeFromBuffer(data, registry);
  factory SharedSpacePeerState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpacePeerState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SharedSpacePeerState',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SharedSpacePeerState.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deviceId')
    ..aOS(2, _omitFieldNames ? '' : 'deviceName')
    ..aOS(3, _omitFieldNames ? '' : 'platform')
    ..aOB(4, _omitFieldNames ? '' : 'online')
    ..aE<ConnectionKind>(5, _omitFieldNames ? '' : 'connection',
        enumValues: ConnectionKind.values)
    ..aOB(6, _omitFieldNames ? '' : 'supported')
    ..aOB(7, _omitFieldNames ? '' : 'peerEnabled')
    ..aOB(8, _omitFieldNames ? '' : 'excluded')
    ..aOB(9, _omitFieldNames ? '' : 'active')
    ..aI(10, _omitFieldNames ? '' : 'pendingCount')
    ..aOS(11, _omitFieldNames ? '' : 'appVersion')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpacePeerState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpacePeerState copyWith(void Function(SharedSpacePeerState) updates) =>
      super.copyWith((message) => updates(message as SharedSpacePeerState))
          as SharedSpacePeerState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SharedSpacePeerState() / SharedSpacePeerState.new instead')
  static SharedSpacePeerState create() => SharedSpacePeerState._();
  static $pb.GeneratedMessage $_createMessage() => SharedSpacePeerState._();
  @$core.override
  SharedSpacePeerState createEmptyInstance() => SharedSpacePeerState._();
  @$core.pragma('dart2js:noInline')
  static SharedSpacePeerState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SharedSpacePeerState>(
          SharedSpacePeerState.$_createMessage);
  static SharedSpacePeerState? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deviceId => $_getSZ(0);
  @$pb.TagNumber(1)
  set deviceId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get deviceName => $_getSZ(1);
  @$pb.TagNumber(2)
  set deviceName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeviceName() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeviceName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get platform => $_getSZ(2);
  @$pb.TagNumber(3)
  set platform($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPlatform() => $_has(2);
  @$pb.TagNumber(3)
  void clearPlatform() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get online => $_getBF(3);
  @$pb.TagNumber(4)
  set online($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOnline() => $_has(3);
  @$pb.TagNumber(4)
  void clearOnline() => $_clearField(4);

  @$pb.TagNumber(5)
  ConnectionKind get connection => $_getN(4);
  @$pb.TagNumber(5)
  set connection(ConnectionKind value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasConnection() => $_has(4);
  @$pb.TagNumber(5)
  void clearConnection() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get supported => $_getBF(5);
  @$pb.TagNumber(6)
  set supported($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSupported() => $_has(5);
  @$pb.TagNumber(6)
  void clearSupported() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get peerEnabled => $_getBF(6);
  @$pb.TagNumber(7)
  set peerEnabled($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasPeerEnabled() => $_has(6);
  @$pb.TagNumber(7)
  void clearPeerEnabled() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get excluded => $_getBF(7);
  @$pb.TagNumber(8)
  set excluded($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasExcluded() => $_has(7);
  @$pb.TagNumber(8)
  void clearExcluded() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get active => $_getBF(8);
  @$pb.TagNumber(9)
  set active($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasActive() => $_has(8);
  @$pb.TagNumber(9)
  void clearActive() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get pendingCount => $_getIZ(9);
  @$pb.TagNumber(10)
  set pendingCount($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasPendingCount() => $_has(9);
  @$pb.TagNumber(10)
  void clearPendingCount() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get appVersion => $_getSZ(10);
  @$pb.TagNumber(11)
  set appVersion($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasAppVersion() => $_has(10);
  @$pb.TagNumber(11)
  void clearAppVersion() => $_clearField(11);
}

class SharedSpaceConflict extends $pb.GeneratedMessage {
  factory SharedSpaceConflict({
    $core.String? id,
    $core.String? relPath,
    $core.String? conflictPath,
    $core.String? kind,
    $core.String? peerDeviceId,
    $core.String? peerDeviceName,
    $fixnum.Int64? createdAtUnix,
  }) {
    final result = SharedSpaceConflict._();
    if (id != null) result.id = id;
    if (relPath != null) result.relPath = relPath;
    if (conflictPath != null) result.conflictPath = conflictPath;
    if (kind != null) result.kind = kind;
    if (peerDeviceId != null) result.peerDeviceId = peerDeviceId;
    if (peerDeviceName != null) result.peerDeviceName = peerDeviceName;
    if (createdAtUnix != null) result.createdAtUnix = createdAtUnix;
    return result;
  }

  SharedSpaceConflict._();

  factory SharedSpaceConflict.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceConflict()..mergeFromBuffer(data, registry);
  factory SharedSpaceConflict.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceConflict()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SharedSpaceConflict',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SharedSpaceConflict.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'relPath')
    ..aOS(3, _omitFieldNames ? '' : 'conflictPath')
    ..aOS(4, _omitFieldNames ? '' : 'kind')
    ..aOS(5, _omitFieldNames ? '' : 'peerDeviceId')
    ..aOS(6, _omitFieldNames ? '' : 'peerDeviceName')
    ..aInt64(7, _omitFieldNames ? '' : 'createdAtUnix')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceConflict clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceConflict copyWith(void Function(SharedSpaceConflict) updates) =>
      super.copyWith((message) => updates(message as SharedSpaceConflict))
          as SharedSpaceConflict;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SharedSpaceConflict() / SharedSpaceConflict.new instead')
  static SharedSpaceConflict create() => SharedSpaceConflict._();
  static $pb.GeneratedMessage $_createMessage() => SharedSpaceConflict._();
  @$core.override
  SharedSpaceConflict createEmptyInstance() => SharedSpaceConflict._();
  @$core.pragma('dart2js:noInline')
  static SharedSpaceConflict getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SharedSpaceConflict>(
          SharedSpaceConflict.$_createMessage);
  static SharedSpaceConflict? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get relPath => $_getSZ(1);
  @$pb.TagNumber(2)
  set relPath($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRelPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearRelPath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get conflictPath => $_getSZ(2);
  @$pb.TagNumber(3)
  set conflictPath($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasConflictPath() => $_has(2);
  @$pb.TagNumber(3)
  void clearConflictPath() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get kind => $_getSZ(3);
  @$pb.TagNumber(4)
  set kind($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasKind() => $_has(3);
  @$pb.TagNumber(4)
  void clearKind() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get peerDeviceId => $_getSZ(4);
  @$pb.TagNumber(5)
  set peerDeviceId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPeerDeviceId() => $_has(4);
  @$pb.TagNumber(5)
  void clearPeerDeviceId() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get peerDeviceName => $_getSZ(5);
  @$pb.TagNumber(6)
  set peerDeviceName($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPeerDeviceName() => $_has(5);
  @$pb.TagNumber(6)
  void clearPeerDeviceName() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get createdAtUnix => $_getI64(6);
  @$pb.TagNumber(7)
  set createdAtUnix($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCreatedAtUnix() => $_has(6);
  @$pb.TagNumber(7)
  void clearCreatedAtUnix() => $_clearField(7);
}

class SharedSpaceCircuitBreaker extends $pb.GeneratedMessage {
  factory SharedSpaceCircuitBreaker({
    $core.bool? triggered,
    $core.String? reason,
    $core.int? deletedCount,
    $fixnum.Int64? deletedBytes,
    $core.int? totalBefore,
  }) {
    final result = SharedSpaceCircuitBreaker._();
    if (triggered != null) result.triggered = triggered;
    if (reason != null) result.reason = reason;
    if (deletedCount != null) result.deletedCount = deletedCount;
    if (deletedBytes != null) result.deletedBytes = deletedBytes;
    if (totalBefore != null) result.totalBefore = totalBefore;
    return result;
  }

  SharedSpaceCircuitBreaker._();

  factory SharedSpaceCircuitBreaker.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceCircuitBreaker()..mergeFromBuffer(data, registry);
  factory SharedSpaceCircuitBreaker.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceCircuitBreaker()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SharedSpaceCircuitBreaker',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SharedSpaceCircuitBreaker.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'triggered')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..aI(3, _omitFieldNames ? '' : 'deletedCount')
    ..aInt64(4, _omitFieldNames ? '' : 'deletedBytes')
    ..aI(5, _omitFieldNames ? '' : 'totalBefore')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceCircuitBreaker clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceCircuitBreaker copyWith(
          void Function(SharedSpaceCircuitBreaker) updates) =>
      super.copyWith((message) => updates(message as SharedSpaceCircuitBreaker))
          as SharedSpaceCircuitBreaker;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SharedSpaceCircuitBreaker() / SharedSpaceCircuitBreaker.new instead')
  static SharedSpaceCircuitBreaker create() => SharedSpaceCircuitBreaker._();
  static $pb.GeneratedMessage $_createMessage() =>
      SharedSpaceCircuitBreaker._();
  @$core.override
  SharedSpaceCircuitBreaker createEmptyInstance() =>
      SharedSpaceCircuitBreaker._();
  @$core.pragma('dart2js:noInline')
  static SharedSpaceCircuitBreaker getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SharedSpaceCircuitBreaker>(
          SharedSpaceCircuitBreaker.$_createMessage);
  static SharedSpaceCircuitBreaker? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get triggered => $_getBF(0);
  @$pb.TagNumber(1)
  set triggered($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTriggered() => $_has(0);
  @$pb.TagNumber(1)
  void clearTriggered() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get deletedCount => $_getIZ(2);
  @$pb.TagNumber(3)
  set deletedCount($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDeletedCount() => $_has(2);
  @$pb.TagNumber(3)
  void clearDeletedCount() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get deletedBytes => $_getI64(3);
  @$pb.TagNumber(4)
  set deletedBytes($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDeletedBytes() => $_has(3);
  @$pb.TagNumber(4)
  void clearDeletedBytes() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get totalBefore => $_getIZ(4);
  @$pb.TagNumber(5)
  set totalBefore($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTotalBefore() => $_has(4);
  @$pb.TagNumber(5)
  void clearTotalBefore() => $_clearField(5);
}

class SharedSpaceStatus extends $pb.GeneratedMessage {
  factory SharedSpaceStatus({
    $core.bool? enabled,
    $core.String? dir,
    $core.String? defaultDir,
    $core.String? syncMode,
    $core.int? syncIntervalMinutes,
    $core.String? state,
    $core.String? errorCode,
    $core.String? errorDetail,
    $core.int? totalFiles,
    $core.int? totalDirs,
    $fixnum.Int64? totalBytes,
    $core.int? activeTransfers,
    $core.double? transferProgress,
    $core.String? activeFile,
    $core.int? pendingRemoteCount,
    $core.int? trashCount,
    $fixnum.Int64? trashBytes,
    $core.int? conflictCount,
    $core.Iterable<SharedSpaceConflict>? conflicts,
    SharedSpaceCircuitBreaker? circuitBreaker,
    $core.Iterable<SharedSpacePeerState>? peers,
    $fixnum.Int64? lastSyncUnix,
    $fixnum.Int64? nextSyncUnix,
    $core.bool? watcherPollingFallback,
    $core.int? trashRetentionDays,
    $fixnum.Int64? trashMaxBytes,
    $fixnum.Int64? maxFileBytes,
    $core.int? maxFiles,
    $core.Iterable<$core.String>? excludedPeers,
    $fixnum.Int64? revision,
  }) {
    final result = SharedSpaceStatus._();
    if (enabled != null) result.enabled = enabled;
    if (dir != null) result.dir = dir;
    if (defaultDir != null) result.defaultDir = defaultDir;
    if (syncMode != null) result.syncMode = syncMode;
    if (syncIntervalMinutes != null)
      result.syncIntervalMinutes = syncIntervalMinutes;
    if (state != null) result.state = state;
    if (errorCode != null) result.errorCode = errorCode;
    if (errorDetail != null) result.errorDetail = errorDetail;
    if (totalFiles != null) result.totalFiles = totalFiles;
    if (totalDirs != null) result.totalDirs = totalDirs;
    if (totalBytes != null) result.totalBytes = totalBytes;
    if (activeTransfers != null) result.activeTransfers = activeTransfers;
    if (transferProgress != null) result.transferProgress = transferProgress;
    if (activeFile != null) result.activeFile = activeFile;
    if (pendingRemoteCount != null)
      result.pendingRemoteCount = pendingRemoteCount;
    if (trashCount != null) result.trashCount = trashCount;
    if (trashBytes != null) result.trashBytes = trashBytes;
    if (conflictCount != null) result.conflictCount = conflictCount;
    if (conflicts != null) result.conflicts.addAll(conflicts);
    if (circuitBreaker != null) result.circuitBreaker = circuitBreaker;
    if (peers != null) result.peers.addAll(peers);
    if (lastSyncUnix != null) result.lastSyncUnix = lastSyncUnix;
    if (nextSyncUnix != null) result.nextSyncUnix = nextSyncUnix;
    if (watcherPollingFallback != null)
      result.watcherPollingFallback = watcherPollingFallback;
    if (trashRetentionDays != null)
      result.trashRetentionDays = trashRetentionDays;
    if (trashMaxBytes != null) result.trashMaxBytes = trashMaxBytes;
    if (maxFileBytes != null) result.maxFileBytes = maxFileBytes;
    if (maxFiles != null) result.maxFiles = maxFiles;
    if (excludedPeers != null) result.excludedPeers.addAll(excludedPeers);
    if (revision != null) result.revision = revision;
    return result;
  }

  SharedSpaceStatus._();

  factory SharedSpaceStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceStatus()..mergeFromBuffer(data, registry);
  factory SharedSpaceStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SharedSpaceStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SharedSpaceStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'enabled')
    ..aOS(2, _omitFieldNames ? '' : 'dir')
    ..aOS(3, _omitFieldNames ? '' : 'defaultDir')
    ..aOS(4, _omitFieldNames ? '' : 'syncMode')
    ..aI(5, _omitFieldNames ? '' : 'syncIntervalMinutes')
    ..aOS(6, _omitFieldNames ? '' : 'state')
    ..aOS(7, _omitFieldNames ? '' : 'errorCode')
    ..aOS(8, _omitFieldNames ? '' : 'errorDetail')
    ..aI(9, _omitFieldNames ? '' : 'totalFiles')
    ..aI(10, _omitFieldNames ? '' : 'totalDirs')
    ..aInt64(11, _omitFieldNames ? '' : 'totalBytes')
    ..aI(12, _omitFieldNames ? '' : 'activeTransfers')
    ..aD(13, _omitFieldNames ? '' : 'transferProgress')
    ..aOS(14, _omitFieldNames ? '' : 'activeFile')
    ..aI(15, _omitFieldNames ? '' : 'pendingRemoteCount')
    ..aI(16, _omitFieldNames ? '' : 'trashCount')
    ..aInt64(17, _omitFieldNames ? '' : 'trashBytes')
    ..aI(18, _omitFieldNames ? '' : 'conflictCount')
    ..pPM<SharedSpaceConflict>(19, _omitFieldNames ? '' : 'conflicts',
        subBuilder: SharedSpaceConflict.$_createMessage)
    ..aOM<SharedSpaceCircuitBreaker>(
        20, _omitFieldNames ? '' : 'circuitBreaker',
        subBuilder: SharedSpaceCircuitBreaker.$_createMessage)
    ..pPM<SharedSpacePeerState>(21, _omitFieldNames ? '' : 'peers',
        subBuilder: SharedSpacePeerState.$_createMessage)
    ..aInt64(22, _omitFieldNames ? '' : 'lastSyncUnix')
    ..aInt64(23, _omitFieldNames ? '' : 'nextSyncUnix')
    ..aOB(24, _omitFieldNames ? '' : 'watcherPollingFallback')
    ..aI(25, _omitFieldNames ? '' : 'trashRetentionDays')
    ..aInt64(26, _omitFieldNames ? '' : 'trashMaxBytes')
    ..aInt64(27, _omitFieldNames ? '' : 'maxFileBytes')
    ..aI(28, _omitFieldNames ? '' : 'maxFiles')
    ..pPS(29, _omitFieldNames ? '' : 'excludedPeers')
    ..aInt64(30, _omitFieldNames ? '' : 'revision')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceStatus copyWith(void Function(SharedSpaceStatus) updates) =>
      super.copyWith((message) => updates(message as SharedSpaceStatus))
          as SharedSpaceStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SharedSpaceStatus() / SharedSpaceStatus.new instead')
  static SharedSpaceStatus create() => SharedSpaceStatus._();
  static $pb.GeneratedMessage $_createMessage() => SharedSpaceStatus._();
  @$core.override
  SharedSpaceStatus createEmptyInstance() => SharedSpaceStatus._();
  @$core.pragma('dart2js:noInline')
  static SharedSpaceStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SharedSpaceStatus>(
          SharedSpaceStatus.$_createMessage);
  static SharedSpaceStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get enabled => $_getBF(0);
  @$pb.TagNumber(1)
  set enabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearEnabled() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get dir => $_getSZ(1);
  @$pb.TagNumber(2)
  set dir($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDir() => $_has(1);
  @$pb.TagNumber(2)
  void clearDir() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get defaultDir => $_getSZ(2);
  @$pb.TagNumber(3)
  set defaultDir($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDefaultDir() => $_has(2);
  @$pb.TagNumber(3)
  void clearDefaultDir() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get syncMode => $_getSZ(3);
  @$pb.TagNumber(4)
  set syncMode($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSyncMode() => $_has(3);
  @$pb.TagNumber(4)
  void clearSyncMode() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get syncIntervalMinutes => $_getIZ(4);
  @$pb.TagNumber(5)
  set syncIntervalMinutes($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSyncIntervalMinutes() => $_has(4);
  @$pb.TagNumber(5)
  void clearSyncIntervalMinutes() => $_clearField(5);

  /// "off" / "idle" / "scanning" / "syncing" / "paused_root" / "paused_circuit_breaker" / "paused_permission" / "paused_relay"
  @$pb.TagNumber(6)
  $core.String get state => $_getSZ(5);
  @$pb.TagNumber(6)
  set state($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasState() => $_has(5);
  @$pb.TagNumber(6)
  void clearState() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get errorCode => $_getSZ(6);
  @$pb.TagNumber(7)
  set errorCode($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasErrorCode() => $_has(6);
  @$pb.TagNumber(7)
  void clearErrorCode() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get errorDetail => $_getSZ(7);
  @$pb.TagNumber(8)
  set errorDetail($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasErrorDetail() => $_has(7);
  @$pb.TagNumber(8)
  void clearErrorDetail() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get totalFiles => $_getIZ(8);
  @$pb.TagNumber(9)
  set totalFiles($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasTotalFiles() => $_has(8);
  @$pb.TagNumber(9)
  void clearTotalFiles() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get totalDirs => $_getIZ(9);
  @$pb.TagNumber(10)
  set totalDirs($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasTotalDirs() => $_has(9);
  @$pb.TagNumber(10)
  void clearTotalDirs() => $_clearField(10);

  @$pb.TagNumber(11)
  $fixnum.Int64 get totalBytes => $_getI64(10);
  @$pb.TagNumber(11)
  set totalBytes($fixnum.Int64 value) => $_setInt64(10, value);
  @$pb.TagNumber(11)
  $core.bool hasTotalBytes() => $_has(10);
  @$pb.TagNumber(11)
  void clearTotalBytes() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get activeTransfers => $_getIZ(11);
  @$pb.TagNumber(12)
  set activeTransfers($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasActiveTransfers() => $_has(11);
  @$pb.TagNumber(12)
  void clearActiveTransfers() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.double get transferProgress => $_getN(12);
  @$pb.TagNumber(13)
  set transferProgress($core.double value) => $_setDouble(12, value);
  @$pb.TagNumber(13)
  $core.bool hasTransferProgress() => $_has(12);
  @$pb.TagNumber(13)
  void clearTransferProgress() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get activeFile => $_getSZ(13);
  @$pb.TagNumber(14)
  set activeFile($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasActiveFile() => $_has(13);
  @$pb.TagNumber(14)
  void clearActiveFile() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.int get pendingRemoteCount => $_getIZ(14);
  @$pb.TagNumber(15)
  set pendingRemoteCount($core.int value) => $_setSignedInt32(14, value);
  @$pb.TagNumber(15)
  $core.bool hasPendingRemoteCount() => $_has(14);
  @$pb.TagNumber(15)
  void clearPendingRemoteCount() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.int get trashCount => $_getIZ(15);
  @$pb.TagNumber(16)
  set trashCount($core.int value) => $_setSignedInt32(15, value);
  @$pb.TagNumber(16)
  $core.bool hasTrashCount() => $_has(15);
  @$pb.TagNumber(16)
  void clearTrashCount() => $_clearField(16);

  @$pb.TagNumber(17)
  $fixnum.Int64 get trashBytes => $_getI64(16);
  @$pb.TagNumber(17)
  set trashBytes($fixnum.Int64 value) => $_setInt64(16, value);
  @$pb.TagNumber(17)
  $core.bool hasTrashBytes() => $_has(16);
  @$pb.TagNumber(17)
  void clearTrashBytes() => $_clearField(17);

  @$pb.TagNumber(18)
  $core.int get conflictCount => $_getIZ(17);
  @$pb.TagNumber(18)
  set conflictCount($core.int value) => $_setSignedInt32(17, value);
  @$pb.TagNumber(18)
  $core.bool hasConflictCount() => $_has(17);
  @$pb.TagNumber(18)
  void clearConflictCount() => $_clearField(18);

  @$pb.TagNumber(19)
  $pb.PbList<SharedSpaceConflict> get conflicts => $_getList(18);

  @$pb.TagNumber(20)
  SharedSpaceCircuitBreaker get circuitBreaker => $_getN(19);
  @$pb.TagNumber(20)
  set circuitBreaker(SharedSpaceCircuitBreaker value) => $_setField(20, value);
  @$pb.TagNumber(20)
  $core.bool hasCircuitBreaker() => $_has(19);
  @$pb.TagNumber(20)
  void clearCircuitBreaker() => $_clearField(20);
  @$pb.TagNumber(20)
  SharedSpaceCircuitBreaker ensureCircuitBreaker() => $_ensure(19);

  @$pb.TagNumber(21)
  $pb.PbList<SharedSpacePeerState> get peers => $_getList(20);

  @$pb.TagNumber(22)
  $fixnum.Int64 get lastSyncUnix => $_getI64(21);
  @$pb.TagNumber(22)
  set lastSyncUnix($fixnum.Int64 value) => $_setInt64(21, value);
  @$pb.TagNumber(22)
  $core.bool hasLastSyncUnix() => $_has(21);
  @$pb.TagNumber(22)
  void clearLastSyncUnix() => $_clearField(22);

  @$pb.TagNumber(23)
  $fixnum.Int64 get nextSyncUnix => $_getI64(22);
  @$pb.TagNumber(23)
  set nextSyncUnix($fixnum.Int64 value) => $_setInt64(22, value);
  @$pb.TagNumber(23)
  $core.bool hasNextSyncUnix() => $_has(22);
  @$pb.TagNumber(23)
  void clearNextSyncUnix() => $_clearField(23);

  @$pb.TagNumber(24)
  $core.bool get watcherPollingFallback => $_getBF(23);
  @$pb.TagNumber(24)
  set watcherPollingFallback($core.bool value) => $_setBool(23, value);
  @$pb.TagNumber(24)
  $core.bool hasWatcherPollingFallback() => $_has(23);
  @$pb.TagNumber(24)
  void clearWatcherPollingFallback() => $_clearField(24);

  @$pb.TagNumber(25)
  $core.int get trashRetentionDays => $_getIZ(24);
  @$pb.TagNumber(25)
  set trashRetentionDays($core.int value) => $_setSignedInt32(24, value);
  @$pb.TagNumber(25)
  $core.bool hasTrashRetentionDays() => $_has(24);
  @$pb.TagNumber(25)
  void clearTrashRetentionDays() => $_clearField(25);

  @$pb.TagNumber(26)
  $fixnum.Int64 get trashMaxBytes => $_getI64(25);
  @$pb.TagNumber(26)
  set trashMaxBytes($fixnum.Int64 value) => $_setInt64(25, value);
  @$pb.TagNumber(26)
  $core.bool hasTrashMaxBytes() => $_has(25);
  @$pb.TagNumber(26)
  void clearTrashMaxBytes() => $_clearField(26);

  @$pb.TagNumber(27)
  $fixnum.Int64 get maxFileBytes => $_getI64(26);
  @$pb.TagNumber(27)
  set maxFileBytes($fixnum.Int64 value) => $_setInt64(26, value);
  @$pb.TagNumber(27)
  $core.bool hasMaxFileBytes() => $_has(26);
  @$pb.TagNumber(27)
  void clearMaxFileBytes() => $_clearField(27);

  @$pb.TagNumber(28)
  $core.int get maxFiles => $_getIZ(27);
  @$pb.TagNumber(28)
  set maxFiles($core.int value) => $_setSignedInt32(27, value);
  @$pb.TagNumber(28)
  $core.bool hasMaxFiles() => $_has(27);
  @$pb.TagNumber(28)
  void clearMaxFiles() => $_clearField(28);

  @$pb.TagNumber(29)
  $pb.PbList<$core.String> get excludedPeers => $_getList(28);

  @$pb.TagNumber(30)
  $fixnum.Int64 get revision => $_getI64(29);
  @$pb.TagNumber(30)
  set revision($fixnum.Int64 value) => $_setInt64(29, value);
  @$pb.TagNumber(30)
  $core.bool hasRevision() => $_has(29);
  @$pb.TagNumber(30)
  void clearRevision() => $_clearField(30);
}

class ValidateSharedSpaceDirRequest extends $pb.GeneratedMessage {
  factory ValidateSharedSpaceDirRequest({
    $core.String? path,
  }) {
    final result = ValidateSharedSpaceDirRequest._();
    if (path != null) result.path = path;
    return result;
  }

  ValidateSharedSpaceDirRequest._();

  factory ValidateSharedSpaceDirRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ValidateSharedSpaceDirRequest()..mergeFromBuffer(data, registry);
  factory ValidateSharedSpaceDirRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ValidateSharedSpaceDirRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ValidateSharedSpaceDirRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ValidateSharedSpaceDirRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ValidateSharedSpaceDirRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ValidateSharedSpaceDirRequest copyWith(
          void Function(ValidateSharedSpaceDirRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ValidateSharedSpaceDirRequest))
          as ValidateSharedSpaceDirRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ValidateSharedSpaceDirRequest() / ValidateSharedSpaceDirRequest.new instead')
  static ValidateSharedSpaceDirRequest create() =>
      ValidateSharedSpaceDirRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ValidateSharedSpaceDirRequest._();
  @$core.override
  ValidateSharedSpaceDirRequest createEmptyInstance() =>
      ValidateSharedSpaceDirRequest._();
  @$core.pragma('dart2js:noInline')
  static ValidateSharedSpaceDirRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ValidateSharedSpaceDirRequest>(
          ValidateSharedSpaceDirRequest.$_createMessage);
  static ValidateSharedSpaceDirRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);
}

class ValidateSharedSpaceDirResponse extends $pb.GeneratedMessage {
  factory ValidateSharedSpaceDirResponse({
    $core.bool? ok,
    $core.String? resolvedPath,
    $core.String? errorCode,
    $core.String? errorMessage,
    $core.bool? exists,
    $core.bool? nonEmpty,
    $core.int? existingFiles,
    $fixnum.Int64? existingBytes,
    $core.bool? cloudDriveWarning,
    $core.String? cloudDriveName,
    $core.bool? removableWarning,
    $core.bool? standardFolderWarning,
    $fixnum.Int64? freeBytes,
  }) {
    final result = ValidateSharedSpaceDirResponse._();
    if (ok != null) result.ok = ok;
    if (resolvedPath != null) result.resolvedPath = resolvedPath;
    if (errorCode != null) result.errorCode = errorCode;
    if (errorMessage != null) result.errorMessage = errorMessage;
    if (exists != null) result.exists = exists;
    if (nonEmpty != null) result.nonEmpty = nonEmpty;
    if (existingFiles != null) result.existingFiles = existingFiles;
    if (existingBytes != null) result.existingBytes = existingBytes;
    if (cloudDriveWarning != null) result.cloudDriveWarning = cloudDriveWarning;
    if (cloudDriveName != null) result.cloudDriveName = cloudDriveName;
    if (removableWarning != null) result.removableWarning = removableWarning;
    if (standardFolderWarning != null)
      result.standardFolderWarning = standardFolderWarning;
    if (freeBytes != null) result.freeBytes = freeBytes;
    return result;
  }

  ValidateSharedSpaceDirResponse._();

  factory ValidateSharedSpaceDirResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ValidateSharedSpaceDirResponse()..mergeFromBuffer(data, registry);
  factory ValidateSharedSpaceDirResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ValidateSharedSpaceDirResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ValidateSharedSpaceDirResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ValidateSharedSpaceDirResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'ok')
    ..aOS(2, _omitFieldNames ? '' : 'resolvedPath')
    ..aOS(3, _omitFieldNames ? '' : 'errorCode')
    ..aOS(4, _omitFieldNames ? '' : 'errorMessage')
    ..aOB(5, _omitFieldNames ? '' : 'exists')
    ..aOB(6, _omitFieldNames ? '' : 'nonEmpty')
    ..aI(7, _omitFieldNames ? '' : 'existingFiles')
    ..aInt64(8, _omitFieldNames ? '' : 'existingBytes')
    ..aOB(9, _omitFieldNames ? '' : 'cloudDriveWarning')
    ..aOS(10, _omitFieldNames ? '' : 'cloudDriveName')
    ..aOB(11, _omitFieldNames ? '' : 'removableWarning')
    ..aOB(12, _omitFieldNames ? '' : 'standardFolderWarning')
    ..aInt64(13, _omitFieldNames ? '' : 'freeBytes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ValidateSharedSpaceDirResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ValidateSharedSpaceDirResponse copyWith(
          void Function(ValidateSharedSpaceDirResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ValidateSharedSpaceDirResponse))
          as ValidateSharedSpaceDirResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ValidateSharedSpaceDirResponse() / ValidateSharedSpaceDirResponse.new instead')
  static ValidateSharedSpaceDirResponse create() =>
      ValidateSharedSpaceDirResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ValidateSharedSpaceDirResponse._();
  @$core.override
  ValidateSharedSpaceDirResponse createEmptyInstance() =>
      ValidateSharedSpaceDirResponse._();
  @$core.pragma('dart2js:noInline')
  static ValidateSharedSpaceDirResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ValidateSharedSpaceDirResponse>(
          ValidateSharedSpaceDirResponse.$_createMessage);
  static ValidateSharedSpaceDirResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get ok => $_getBF(0);
  @$pb.TagNumber(1)
  set ok($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOk() => $_has(0);
  @$pb.TagNumber(1)
  void clearOk() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get resolvedPath => $_getSZ(1);
  @$pb.TagNumber(2)
  set resolvedPath($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasResolvedPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearResolvedPath() => $_clearField(2);

  /// 不可用时的固定错误码：forbidden_path / permission_denied / not_a_dir / same_as_receive_dir / io_error
  @$pb.TagNumber(3)
  $core.String get errorCode => $_getSZ(2);
  @$pb.TagNumber(3)
  set errorCode($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasErrorCode() => $_has(2);
  @$pb.TagNumber(3)
  void clearErrorCode() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get errorMessage => $_getSZ(3);
  @$pb.TagNumber(4)
  set errorMessage($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasErrorMessage() => $_has(3);
  @$pb.TagNumber(4)
  void clearErrorMessage() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get exists => $_getBF(4);
  @$pb.TagNumber(5)
  set exists($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasExists() => $_has(4);
  @$pb.TagNumber(5)
  void clearExists() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get nonEmpty => $_getBF(5);
  @$pb.TagNumber(6)
  set nonEmpty($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasNonEmpty() => $_has(5);
  @$pb.TagNumber(6)
  void clearNonEmpty() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get existingFiles => $_getIZ(6);
  @$pb.TagNumber(7)
  set existingFiles($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasExistingFiles() => $_has(6);
  @$pb.TagNumber(7)
  void clearExistingFiles() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get existingBytes => $_getI64(7);
  @$pb.TagNumber(8)
  set existingBytes($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasExistingBytes() => $_has(7);
  @$pb.TagNumber(8)
  void clearExistingBytes() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get cloudDriveWarning => $_getBF(8);
  @$pb.TagNumber(9)
  set cloudDriveWarning($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasCloudDriveWarning() => $_has(8);
  @$pb.TagNumber(9)
  void clearCloudDriveWarning() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get cloudDriveName => $_getSZ(9);
  @$pb.TagNumber(10)
  set cloudDriveName($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasCloudDriveName() => $_has(9);
  @$pb.TagNumber(10)
  void clearCloudDriveName() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get removableWarning => $_getBF(10);
  @$pb.TagNumber(11)
  set removableWarning($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasRemovableWarning() => $_has(10);
  @$pb.TagNumber(11)
  void clearRemovableWarning() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.bool get standardFolderWarning => $_getBF(11);
  @$pb.TagNumber(12)
  set standardFolderWarning($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(12)
  $core.bool hasStandardFolderWarning() => $_has(11);
  @$pb.TagNumber(12)
  void clearStandardFolderWarning() => $_clearField(12);

  @$pb.TagNumber(13)
  $fixnum.Int64 get freeBytes => $_getI64(12);
  @$pb.TagNumber(13)
  set freeBytes($fixnum.Int64 value) => $_setInt64(12, value);
  @$pb.TagNumber(13)
  $core.bool hasFreeBytes() => $_has(12);
  @$pb.TagNumber(13)
  void clearFreeBytes() => $_clearField(13);
}

class UpdateSharedSpaceConfigRequest extends $pb.GeneratedMessage {
  factory UpdateSharedSpaceConfigRequest({
    $core.bool? enabled,
    $core.String? dir,
    $core.String? syncMode,
    $core.int? syncIntervalMinutes,
    $core.bool? setExcludedPeers,
    $core.Iterable<$core.String>? excludedPeers,
    $core.int? trashRetentionDays,
    $fixnum.Int64? trashMaxBytes,
    $fixnum.Int64? maxFileBytes,
    $core.int? maxFiles,
  }) {
    final result = UpdateSharedSpaceConfigRequest._();
    if (enabled != null) result.enabled = enabled;
    if (dir != null) result.dir = dir;
    if (syncMode != null) result.syncMode = syncMode;
    if (syncIntervalMinutes != null)
      result.syncIntervalMinutes = syncIntervalMinutes;
    if (setExcludedPeers != null) result.setExcludedPeers = setExcludedPeers;
    if (excludedPeers != null) result.excludedPeers.addAll(excludedPeers);
    if (trashRetentionDays != null)
      result.trashRetentionDays = trashRetentionDays;
    if (trashMaxBytes != null) result.trashMaxBytes = trashMaxBytes;
    if (maxFileBytes != null) result.maxFileBytes = maxFileBytes;
    if (maxFiles != null) result.maxFiles = maxFiles;
    return result;
  }

  UpdateSharedSpaceConfigRequest._();

  factory UpdateSharedSpaceConfigRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateSharedSpaceConfigRequest()..mergeFromBuffer(data, registry);
  factory UpdateSharedSpaceConfigRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateSharedSpaceConfigRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateSharedSpaceConfigRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: UpdateSharedSpaceConfigRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'enabled')
    ..aOS(2, _omitFieldNames ? '' : 'dir')
    ..aOS(3, _omitFieldNames ? '' : 'syncMode')
    ..aI(4, _omitFieldNames ? '' : 'syncIntervalMinutes')
    ..aOB(5, _omitFieldNames ? '' : 'setExcludedPeers')
    ..pPS(6, _omitFieldNames ? '' : 'excludedPeers')
    ..aI(7, _omitFieldNames ? '' : 'trashRetentionDays')
    ..aInt64(8, _omitFieldNames ? '' : 'trashMaxBytes')
    ..aInt64(9, _omitFieldNames ? '' : 'maxFileBytes')
    ..aI(10, _omitFieldNames ? '' : 'maxFiles')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateSharedSpaceConfigRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateSharedSpaceConfigRequest copyWith(
          void Function(UpdateSharedSpaceConfigRequest) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateSharedSpaceConfigRequest))
          as UpdateSharedSpaceConfigRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateSharedSpaceConfigRequest() / UpdateSharedSpaceConfigRequest.new instead')
  static UpdateSharedSpaceConfigRequest create() =>
      UpdateSharedSpaceConfigRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateSharedSpaceConfigRequest._();
  @$core.override
  UpdateSharedSpaceConfigRequest createEmptyInstance() =>
      UpdateSharedSpaceConfigRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateSharedSpaceConfigRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateSharedSpaceConfigRequest>(
          UpdateSharedSpaceConfigRequest.$_createMessage);
  static UpdateSharedSpaceConfigRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get enabled => $_getBF(0);
  @$pb.TagNumber(1)
  set enabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearEnabled() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get dir => $_getSZ(1);
  @$pb.TagNumber(2)
  set dir($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDir() => $_has(1);
  @$pb.TagNumber(2)
  void clearDir() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get syncMode => $_getSZ(2);
  @$pb.TagNumber(3)
  set syncMode($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSyncMode() => $_has(2);
  @$pb.TagNumber(3)
  void clearSyncMode() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get syncIntervalMinutes => $_getIZ(3);
  @$pb.TagNumber(4)
  set syncIntervalMinutes($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSyncIntervalMinutes() => $_has(3);
  @$pb.TagNumber(4)
  void clearSyncIntervalMinutes() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get setExcludedPeers => $_getBF(4);
  @$pb.TagNumber(5)
  set setExcludedPeers($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSetExcludedPeers() => $_has(4);
  @$pb.TagNumber(5)
  void clearSetExcludedPeers() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get excludedPeers => $_getList(5);

  @$pb.TagNumber(7)
  $core.int get trashRetentionDays => $_getIZ(6);
  @$pb.TagNumber(7)
  set trashRetentionDays($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTrashRetentionDays() => $_has(6);
  @$pb.TagNumber(7)
  void clearTrashRetentionDays() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get trashMaxBytes => $_getI64(7);
  @$pb.TagNumber(8)
  set trashMaxBytes($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasTrashMaxBytes() => $_has(7);
  @$pb.TagNumber(8)
  void clearTrashMaxBytes() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get maxFileBytes => $_getI64(8);
  @$pb.TagNumber(9)
  set maxFileBytes($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasMaxFileBytes() => $_has(8);
  @$pb.TagNumber(9)
  void clearMaxFileBytes() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get maxFiles => $_getIZ(9);
  @$pb.TagNumber(10)
  set maxFiles($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasMaxFiles() => $_has(9);
  @$pb.TagNumber(10)
  void clearMaxFiles() => $_clearField(10);
}

class SharedSpaceEntryItem extends $pb.GeneratedMessage {
  factory SharedSpaceEntryItem({
    $core.String? relPath,
    $core.String? name,
    $core.String? parentDir,
    $core.String? localPath,
    $core.bool? isDir,
    $fixnum.Int64? size,
    $fixnum.Int64? mtimeUnix,
    $core.int? childCount,
    $core.String? syncStatus,
    $core.double? progress,
    $core.String? statusDetail,
    $core.String? lastDeviceId,
    $core.String? lastDeviceName,
    FilePreviewKind? previewKind,
    $core.String? mimeType,
    $core.bool? hasConflict,
    $core.bool? localExists,
  }) {
    final result = SharedSpaceEntryItem._();
    if (relPath != null) result.relPath = relPath;
    if (name != null) result.name = name;
    if (parentDir != null) result.parentDir = parentDir;
    if (localPath != null) result.localPath = localPath;
    if (isDir != null) result.isDir = isDir;
    if (size != null) result.size = size;
    if (mtimeUnix != null) result.mtimeUnix = mtimeUnix;
    if (childCount != null) result.childCount = childCount;
    if (syncStatus != null) result.syncStatus = syncStatus;
    if (progress != null) result.progress = progress;
    if (statusDetail != null) result.statusDetail = statusDetail;
    if (lastDeviceId != null) result.lastDeviceId = lastDeviceId;
    if (lastDeviceName != null) result.lastDeviceName = lastDeviceName;
    if (previewKind != null) result.previewKind = previewKind;
    if (mimeType != null) result.mimeType = mimeType;
    if (hasConflict != null) result.hasConflict = hasConflict;
    if (localExists != null) result.localExists = localExists;
    return result;
  }

  SharedSpaceEntryItem._();

  factory SharedSpaceEntryItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceEntryItem()..mergeFromBuffer(data, registry);
  factory SharedSpaceEntryItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceEntryItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SharedSpaceEntryItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SharedSpaceEntryItem.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'relPath')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'parentDir')
    ..aOS(4, _omitFieldNames ? '' : 'localPath')
    ..aOB(5, _omitFieldNames ? '' : 'isDir')
    ..aInt64(6, _omitFieldNames ? '' : 'size')
    ..aInt64(7, _omitFieldNames ? '' : 'mtimeUnix')
    ..aI(8, _omitFieldNames ? '' : 'childCount')
    ..aOS(9, _omitFieldNames ? '' : 'syncStatus')
    ..aD(10, _omitFieldNames ? '' : 'progress')
    ..aOS(11, _omitFieldNames ? '' : 'statusDetail')
    ..aOS(12, _omitFieldNames ? '' : 'lastDeviceId')
    ..aOS(13, _omitFieldNames ? '' : 'lastDeviceName')
    ..aE<FilePreviewKind>(14, _omitFieldNames ? '' : 'previewKind',
        enumValues: FilePreviewKind.values)
    ..aOS(15, _omitFieldNames ? '' : 'mimeType')
    ..aOB(16, _omitFieldNames ? '' : 'hasConflict')
    ..aOB(17, _omitFieldNames ? '' : 'localExists')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceEntryItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceEntryItem copyWith(void Function(SharedSpaceEntryItem) updates) =>
      super.copyWith((message) => updates(message as SharedSpaceEntryItem))
          as SharedSpaceEntryItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SharedSpaceEntryItem() / SharedSpaceEntryItem.new instead')
  static SharedSpaceEntryItem create() => SharedSpaceEntryItem._();
  static $pb.GeneratedMessage $_createMessage() => SharedSpaceEntryItem._();
  @$core.override
  SharedSpaceEntryItem createEmptyInstance() => SharedSpaceEntryItem._();
  @$core.pragma('dart2js:noInline')
  static SharedSpaceEntryItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SharedSpaceEntryItem>(
          SharedSpaceEntryItem.$_createMessage);
  static SharedSpaceEntryItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get relPath => $_getSZ(0);
  @$pb.TagNumber(1)
  set relPath($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRelPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearRelPath() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get parentDir => $_getSZ(2);
  @$pb.TagNumber(3)
  set parentDir($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasParentDir() => $_has(2);
  @$pb.TagNumber(3)
  void clearParentDir() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get localPath => $_getSZ(3);
  @$pb.TagNumber(4)
  set localPath($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLocalPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearLocalPath() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get isDir => $_getBF(4);
  @$pb.TagNumber(5)
  set isDir($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIsDir() => $_has(4);
  @$pb.TagNumber(5)
  void clearIsDir() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get size => $_getI64(5);
  @$pb.TagNumber(6)
  set size($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSize() => $_has(5);
  @$pb.TagNumber(6)
  void clearSize() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get mtimeUnix => $_getI64(6);
  @$pb.TagNumber(7)
  set mtimeUnix($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMtimeUnix() => $_has(6);
  @$pb.TagNumber(7)
  void clearMtimeUnix() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get childCount => $_getIZ(7);
  @$pb.TagNumber(8)
  set childCount($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasChildCount() => $_has(7);
  @$pb.TagNumber(8)
  void clearChildCount() => $_clearField(8);

  /// "synced" / "uploading" / "downloading" / "pending_sync" / "paused_relay" /
  /// "hot_writing" / "locked_retry" / "missing_after_sync" / "permission_denied" /
  /// "skipped_invalid_name" / "skipped_too_large" / "skipped_cloud_placeholder" / "conflict"
  @$pb.TagNumber(9)
  $core.String get syncStatus => $_getSZ(8);
  @$pb.TagNumber(9)
  set syncStatus($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasSyncStatus() => $_has(8);
  @$pb.TagNumber(9)
  void clearSyncStatus() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.double get progress => $_getN(9);
  @$pb.TagNumber(10)
  set progress($core.double value) => $_setDouble(9, value);
  @$pb.TagNumber(10)
  $core.bool hasProgress() => $_has(9);
  @$pb.TagNumber(10)
  void clearProgress() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get statusDetail => $_getSZ(10);
  @$pb.TagNumber(11)
  set statusDetail($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasStatusDetail() => $_has(10);
  @$pb.TagNumber(11)
  void clearStatusDetail() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get lastDeviceId => $_getSZ(11);
  @$pb.TagNumber(12)
  set lastDeviceId($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasLastDeviceId() => $_has(11);
  @$pb.TagNumber(12)
  void clearLastDeviceId() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get lastDeviceName => $_getSZ(12);
  @$pb.TagNumber(13)
  set lastDeviceName($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasLastDeviceName() => $_has(12);
  @$pb.TagNumber(13)
  void clearLastDeviceName() => $_clearField(13);

  @$pb.TagNumber(14)
  FilePreviewKind get previewKind => $_getN(13);
  @$pb.TagNumber(14)
  set previewKind(FilePreviewKind value) => $_setField(14, value);
  @$pb.TagNumber(14)
  $core.bool hasPreviewKind() => $_has(13);
  @$pb.TagNumber(14)
  void clearPreviewKind() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get mimeType => $_getSZ(14);
  @$pb.TagNumber(15)
  set mimeType($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasMimeType() => $_has(14);
  @$pb.TagNumber(15)
  void clearMimeType() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.bool get hasConflict => $_getBF(15);
  @$pb.TagNumber(16)
  set hasConflict($core.bool value) => $_setBool(15, value);
  @$pb.TagNumber(16)
  $core.bool hasHasConflict() => $_has(15);
  @$pb.TagNumber(16)
  void clearHasConflict() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.bool get localExists => $_getBF(16);
  @$pb.TagNumber(17)
  set localExists($core.bool value) => $_setBool(16, value);
  @$pb.TagNumber(17)
  $core.bool hasLocalExists() => $_has(16);
  @$pb.TagNumber(17)
  void clearLocalExists() => $_clearField(17);
}

class ListSharedSpaceEntriesRequest extends $pb.GeneratedMessage {
  factory ListSharedSpaceEntriesRequest({
    $core.String? parentDir,
    $core.String? query,
  }) {
    final result = ListSharedSpaceEntriesRequest._();
    if (parentDir != null) result.parentDir = parentDir;
    if (query != null) result.query = query;
    return result;
  }

  ListSharedSpaceEntriesRequest._();

  factory ListSharedSpaceEntriesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSharedSpaceEntriesRequest()..mergeFromBuffer(data, registry);
  factory ListSharedSpaceEntriesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSharedSpaceEntriesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSharedSpaceEntriesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ListSharedSpaceEntriesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'parentDir')
    ..aOS(2, _omitFieldNames ? '' : 'query')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSharedSpaceEntriesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSharedSpaceEntriesRequest copyWith(
          void Function(ListSharedSpaceEntriesRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ListSharedSpaceEntriesRequest))
          as ListSharedSpaceEntriesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSharedSpaceEntriesRequest() / ListSharedSpaceEntriesRequest.new instead')
  static ListSharedSpaceEntriesRequest create() =>
      ListSharedSpaceEntriesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListSharedSpaceEntriesRequest._();
  @$core.override
  ListSharedSpaceEntriesRequest createEmptyInstance() =>
      ListSharedSpaceEntriesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListSharedSpaceEntriesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSharedSpaceEntriesRequest>(
          ListSharedSpaceEntriesRequest.$_createMessage);
  static ListSharedSpaceEntriesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get parentDir => $_getSZ(0);
  @$pb.TagNumber(1)
  set parentDir($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasParentDir() => $_has(0);
  @$pb.TagNumber(1)
  void clearParentDir() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get query => $_getSZ(1);
  @$pb.TagNumber(2)
  set query($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuery() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuery() => $_clearField(2);
}

class ListSharedSpaceEntriesResponse extends $pb.GeneratedMessage {
  factory ListSharedSpaceEntriesResponse({
    $core.String? parentDir,
    $core.Iterable<SharedSpaceEntryItem>? entries,
  }) {
    final result = ListSharedSpaceEntriesResponse._();
    if (parentDir != null) result.parentDir = parentDir;
    if (entries != null) result.entries.addAll(entries);
    return result;
  }

  ListSharedSpaceEntriesResponse._();

  factory ListSharedSpaceEntriesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSharedSpaceEntriesResponse()..mergeFromBuffer(data, registry);
  factory ListSharedSpaceEntriesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSharedSpaceEntriesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSharedSpaceEntriesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ListSharedSpaceEntriesResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'parentDir')
    ..pPM<SharedSpaceEntryItem>(2, _omitFieldNames ? '' : 'entries',
        subBuilder: SharedSpaceEntryItem.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSharedSpaceEntriesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSharedSpaceEntriesResponse copyWith(
          void Function(ListSharedSpaceEntriesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListSharedSpaceEntriesResponse))
          as ListSharedSpaceEntriesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSharedSpaceEntriesResponse() / ListSharedSpaceEntriesResponse.new instead')
  static ListSharedSpaceEntriesResponse create() =>
      ListSharedSpaceEntriesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListSharedSpaceEntriesResponse._();
  @$core.override
  ListSharedSpaceEntriesResponse createEmptyInstance() =>
      ListSharedSpaceEntriesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListSharedSpaceEntriesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSharedSpaceEntriesResponse>(
          ListSharedSpaceEntriesResponse.$_createMessage);
  static ListSharedSpaceEntriesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get parentDir => $_getSZ(0);
  @$pb.TagNumber(1)
  set parentDir($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasParentDir() => $_has(0);
  @$pb.TagNumber(1)
  void clearParentDir() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<SharedSpaceEntryItem> get entries => $_getList(1);
}

class ImportToSharedSpaceRequest extends $pb.GeneratedMessage {
  factory ImportToSharedSpaceRequest({
    $core.Iterable<$core.String>? sourcePaths,
    $core.String? targetDir,
    $core.String? conflictPolicy,
  }) {
    final result = ImportToSharedSpaceRequest._();
    if (sourcePaths != null) result.sourcePaths.addAll(sourcePaths);
    if (targetDir != null) result.targetDir = targetDir;
    if (conflictPolicy != null) result.conflictPolicy = conflictPolicy;
    return result;
  }

  ImportToSharedSpaceRequest._();

  factory ImportToSharedSpaceRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportToSharedSpaceRequest()..mergeFromBuffer(data, registry);
  factory ImportToSharedSpaceRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportToSharedSpaceRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImportToSharedSpaceRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ImportToSharedSpaceRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'sourcePaths')
    ..aOS(2, _omitFieldNames ? '' : 'targetDir')
    ..aOS(3, _omitFieldNames ? '' : 'conflictPolicy')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportToSharedSpaceRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportToSharedSpaceRequest copyWith(
          void Function(ImportToSharedSpaceRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ImportToSharedSpaceRequest))
          as ImportToSharedSpaceRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ImportToSharedSpaceRequest() / ImportToSharedSpaceRequest.new instead')
  static ImportToSharedSpaceRequest create() => ImportToSharedSpaceRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ImportToSharedSpaceRequest._();
  @$core.override
  ImportToSharedSpaceRequest createEmptyInstance() =>
      ImportToSharedSpaceRequest._();
  @$core.pragma('dart2js:noInline')
  static ImportToSharedSpaceRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImportToSharedSpaceRequest>(
          ImportToSharedSpaceRequest.$_createMessage);
  static ImportToSharedSpaceRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get sourcePaths => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get targetDir => $_getSZ(1);
  @$pb.TagNumber(2)
  set targetDir($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTargetDir() => $_has(1);
  @$pb.TagNumber(2)
  void clearTargetDir() => $_clearField(2);

  /// "ask" / "overwrite" / "keep_both"
  @$pb.TagNumber(3)
  $core.String get conflictPolicy => $_getSZ(2);
  @$pb.TagNumber(3)
  set conflictPolicy($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasConflictPolicy() => $_has(2);
  @$pb.TagNumber(3)
  void clearConflictPolicy() => $_clearField(3);
}

class ImportToSharedSpaceResponse extends $pb.GeneratedMessage {
  factory ImportToSharedSpaceResponse({
    $core.int? importedCount,
    $core.Iterable<$core.String>? conflictNames,
    $core.Iterable<$core.String>? skippedNames,
  }) {
    final result = ImportToSharedSpaceResponse._();
    if (importedCount != null) result.importedCount = importedCount;
    if (conflictNames != null) result.conflictNames.addAll(conflictNames);
    if (skippedNames != null) result.skippedNames.addAll(skippedNames);
    return result;
  }

  ImportToSharedSpaceResponse._();

  factory ImportToSharedSpaceResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportToSharedSpaceResponse()..mergeFromBuffer(data, registry);
  factory ImportToSharedSpaceResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportToSharedSpaceResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImportToSharedSpaceResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ImportToSharedSpaceResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'importedCount')
    ..pPS(2, _omitFieldNames ? '' : 'conflictNames')
    ..pPS(3, _omitFieldNames ? '' : 'skippedNames')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportToSharedSpaceResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportToSharedSpaceResponse copyWith(
          void Function(ImportToSharedSpaceResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ImportToSharedSpaceResponse))
          as ImportToSharedSpaceResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ImportToSharedSpaceResponse() / ImportToSharedSpaceResponse.new instead')
  static ImportToSharedSpaceResponse create() =>
      ImportToSharedSpaceResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ImportToSharedSpaceResponse._();
  @$core.override
  ImportToSharedSpaceResponse createEmptyInstance() =>
      ImportToSharedSpaceResponse._();
  @$core.pragma('dart2js:noInline')
  static ImportToSharedSpaceResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImportToSharedSpaceResponse>(
          ImportToSharedSpaceResponse.$_createMessage);
  static ImportToSharedSpaceResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get importedCount => $_getIZ(0);
  @$pb.TagNumber(1)
  set importedCount($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasImportedCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearImportedCount() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get conflictNames => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get skippedNames => $_getList(2);
}

class CreateSharedSpaceFolderRequest extends $pb.GeneratedMessage {
  factory CreateSharedSpaceFolderRequest({
    $core.String? parentDir,
    $core.String? name,
  }) {
    final result = CreateSharedSpaceFolderRequest._();
    if (parentDir != null) result.parentDir = parentDir;
    if (name != null) result.name = name;
    return result;
  }

  CreateSharedSpaceFolderRequest._();

  factory CreateSharedSpaceFolderRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateSharedSpaceFolderRequest()..mergeFromBuffer(data, registry);
  factory CreateSharedSpaceFolderRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateSharedSpaceFolderRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateSharedSpaceFolderRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: CreateSharedSpaceFolderRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'parentDir')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateSharedSpaceFolderRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateSharedSpaceFolderRequest copyWith(
          void Function(CreateSharedSpaceFolderRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CreateSharedSpaceFolderRequest))
          as CreateSharedSpaceFolderRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateSharedSpaceFolderRequest() / CreateSharedSpaceFolderRequest.new instead')
  static CreateSharedSpaceFolderRequest create() =>
      CreateSharedSpaceFolderRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateSharedSpaceFolderRequest._();
  @$core.override
  CreateSharedSpaceFolderRequest createEmptyInstance() =>
      CreateSharedSpaceFolderRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateSharedSpaceFolderRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateSharedSpaceFolderRequest>(
          CreateSharedSpaceFolderRequest.$_createMessage);
  static CreateSharedSpaceFolderRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get parentDir => $_getSZ(0);
  @$pb.TagNumber(1)
  set parentDir($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasParentDir() => $_has(0);
  @$pb.TagNumber(1)
  void clearParentDir() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);
}

class DeleteSharedSpaceEntryRequest extends $pb.GeneratedMessage {
  factory DeleteSharedSpaceEntryRequest({
    $core.String? relPath,
  }) {
    final result = DeleteSharedSpaceEntryRequest._();
    if (relPath != null) result.relPath = relPath;
    return result;
  }

  DeleteSharedSpaceEntryRequest._();

  factory DeleteSharedSpaceEntryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteSharedSpaceEntryRequest()..mergeFromBuffer(data, registry);
  factory DeleteSharedSpaceEntryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteSharedSpaceEntryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteSharedSpaceEntryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: DeleteSharedSpaceEntryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'relPath')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteSharedSpaceEntryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteSharedSpaceEntryRequest copyWith(
          void Function(DeleteSharedSpaceEntryRequest) updates) =>
      super.copyWith(
              (message) => updates(message as DeleteSharedSpaceEntryRequest))
          as DeleteSharedSpaceEntryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteSharedSpaceEntryRequest() / DeleteSharedSpaceEntryRequest.new instead')
  static DeleteSharedSpaceEntryRequest create() =>
      DeleteSharedSpaceEntryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeleteSharedSpaceEntryRequest._();
  @$core.override
  DeleteSharedSpaceEntryRequest createEmptyInstance() =>
      DeleteSharedSpaceEntryRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteSharedSpaceEntryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteSharedSpaceEntryRequest>(
          DeleteSharedSpaceEntryRequest.$_createMessage);
  static DeleteSharedSpaceEntryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get relPath => $_getSZ(0);
  @$pb.TagNumber(1)
  set relPath($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRelPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearRelPath() => $_clearField(1);
}

class ForceDownloadSharedSpaceEntryRequest extends $pb.GeneratedMessage {
  factory ForceDownloadSharedSpaceEntryRequest({
    $core.String? relPath,
    $core.bool? allowRelay,
  }) {
    final result = ForceDownloadSharedSpaceEntryRequest._();
    if (relPath != null) result.relPath = relPath;
    if (allowRelay != null) result.allowRelay = allowRelay;
    return result;
  }

  ForceDownloadSharedSpaceEntryRequest._();

  factory ForceDownloadSharedSpaceEntryRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ForceDownloadSharedSpaceEntryRequest()..mergeFromBuffer(data, registry);
  factory ForceDownloadSharedSpaceEntryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ForceDownloadSharedSpaceEntryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ForceDownloadSharedSpaceEntryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ForceDownloadSharedSpaceEntryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'relPath')
    ..aOB(2, _omitFieldNames ? '' : 'allowRelay')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ForceDownloadSharedSpaceEntryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ForceDownloadSharedSpaceEntryRequest copyWith(
          void Function(ForceDownloadSharedSpaceEntryRequest) updates) =>
      super.copyWith((message) =>
              updates(message as ForceDownloadSharedSpaceEntryRequest))
          as ForceDownloadSharedSpaceEntryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ForceDownloadSharedSpaceEntryRequest() / ForceDownloadSharedSpaceEntryRequest.new instead')
  static ForceDownloadSharedSpaceEntryRequest create() =>
      ForceDownloadSharedSpaceEntryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ForceDownloadSharedSpaceEntryRequest._();
  @$core.override
  ForceDownloadSharedSpaceEntryRequest createEmptyInstance() =>
      ForceDownloadSharedSpaceEntryRequest._();
  @$core.pragma('dart2js:noInline')
  static ForceDownloadSharedSpaceEntryRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              ForceDownloadSharedSpaceEntryRequest>(
          ForceDownloadSharedSpaceEntryRequest.$_createMessage);
  static ForceDownloadSharedSpaceEntryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get relPath => $_getSZ(0);
  @$pb.TagNumber(1)
  set relPath($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRelPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearRelPath() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get allowRelay => $_getBF(1);
  @$pb.TagNumber(2)
  set allowRelay($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAllowRelay() => $_has(1);
  @$pb.TagNumber(2)
  void clearAllowRelay() => $_clearField(2);
}

class SharedSpaceTrashItem extends $pb.GeneratedMessage {
  factory SharedSpaceTrashItem({
    $core.String? id,
    $core.String? relPath,
    $core.String? name,
    $core.bool? isDir,
    $fixnum.Int64? size,
    $core.String? deletedById,
    $core.String? deletedByName,
    $fixnum.Int64? deletedAtUnix,
    $fixnum.Int64? expiresAtUnix,
    $core.String? trashPath,
  }) {
    final result = SharedSpaceTrashItem._();
    if (id != null) result.id = id;
    if (relPath != null) result.relPath = relPath;
    if (name != null) result.name = name;
    if (isDir != null) result.isDir = isDir;
    if (size != null) result.size = size;
    if (deletedById != null) result.deletedById = deletedById;
    if (deletedByName != null) result.deletedByName = deletedByName;
    if (deletedAtUnix != null) result.deletedAtUnix = deletedAtUnix;
    if (expiresAtUnix != null) result.expiresAtUnix = expiresAtUnix;
    if (trashPath != null) result.trashPath = trashPath;
    return result;
  }

  SharedSpaceTrashItem._();

  factory SharedSpaceTrashItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceTrashItem()..mergeFromBuffer(data, registry);
  factory SharedSpaceTrashItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceTrashItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SharedSpaceTrashItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SharedSpaceTrashItem.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'relPath')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aOB(4, _omitFieldNames ? '' : 'isDir')
    ..aInt64(5, _omitFieldNames ? '' : 'size')
    ..aOS(6, _omitFieldNames ? '' : 'deletedById')
    ..aOS(7, _omitFieldNames ? '' : 'deletedByName')
    ..aInt64(8, _omitFieldNames ? '' : 'deletedAtUnix')
    ..aInt64(9, _omitFieldNames ? '' : 'expiresAtUnix')
    ..aOS(10, _omitFieldNames ? '' : 'trashPath')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceTrashItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceTrashItem copyWith(void Function(SharedSpaceTrashItem) updates) =>
      super.copyWith((message) => updates(message as SharedSpaceTrashItem))
          as SharedSpaceTrashItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SharedSpaceTrashItem() / SharedSpaceTrashItem.new instead')
  static SharedSpaceTrashItem create() => SharedSpaceTrashItem._();
  static $pb.GeneratedMessage $_createMessage() => SharedSpaceTrashItem._();
  @$core.override
  SharedSpaceTrashItem createEmptyInstance() => SharedSpaceTrashItem._();
  @$core.pragma('dart2js:noInline')
  static SharedSpaceTrashItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SharedSpaceTrashItem>(
          SharedSpaceTrashItem.$_createMessage);
  static SharedSpaceTrashItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get relPath => $_getSZ(1);
  @$pb.TagNumber(2)
  set relPath($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRelPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearRelPath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get isDir => $_getBF(3);
  @$pb.TagNumber(4)
  set isDir($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsDir() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsDir() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get size => $_getI64(4);
  @$pb.TagNumber(5)
  set size($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSize() => $_has(4);
  @$pb.TagNumber(5)
  void clearSize() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get deletedById => $_getSZ(5);
  @$pb.TagNumber(6)
  set deletedById($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDeletedById() => $_has(5);
  @$pb.TagNumber(6)
  void clearDeletedById() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get deletedByName => $_getSZ(6);
  @$pb.TagNumber(7)
  set deletedByName($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasDeletedByName() => $_has(6);
  @$pb.TagNumber(7)
  void clearDeletedByName() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get deletedAtUnix => $_getI64(7);
  @$pb.TagNumber(8)
  set deletedAtUnix($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDeletedAtUnix() => $_has(7);
  @$pb.TagNumber(8)
  void clearDeletedAtUnix() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get expiresAtUnix => $_getI64(8);
  @$pb.TagNumber(9)
  set expiresAtUnix($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasExpiresAtUnix() => $_has(8);
  @$pb.TagNumber(9)
  void clearExpiresAtUnix() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get trashPath => $_getSZ(9);
  @$pb.TagNumber(10)
  set trashPath($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasTrashPath() => $_has(9);
  @$pb.TagNumber(10)
  void clearTrashPath() => $_clearField(10);
}

class ListSharedSpaceTrashResponse extends $pb.GeneratedMessage {
  factory ListSharedSpaceTrashResponse({
    $core.Iterable<SharedSpaceTrashItem>? items,
    $fixnum.Int64? totalBytes,
  }) {
    final result = ListSharedSpaceTrashResponse._();
    if (items != null) result.items.addAll(items);
    if (totalBytes != null) result.totalBytes = totalBytes;
    return result;
  }

  ListSharedSpaceTrashResponse._();

  factory ListSharedSpaceTrashResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSharedSpaceTrashResponse()..mergeFromBuffer(data, registry);
  factory ListSharedSpaceTrashResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSharedSpaceTrashResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSharedSpaceTrashResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ListSharedSpaceTrashResponse.$_createMessage)
    ..pPM<SharedSpaceTrashItem>(1, _omitFieldNames ? '' : 'items',
        subBuilder: SharedSpaceTrashItem.$_createMessage)
    ..aInt64(2, _omitFieldNames ? '' : 'totalBytes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSharedSpaceTrashResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSharedSpaceTrashResponse copyWith(
          void Function(ListSharedSpaceTrashResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListSharedSpaceTrashResponse))
          as ListSharedSpaceTrashResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSharedSpaceTrashResponse() / ListSharedSpaceTrashResponse.new instead')
  static ListSharedSpaceTrashResponse create() =>
      ListSharedSpaceTrashResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListSharedSpaceTrashResponse._();
  @$core.override
  ListSharedSpaceTrashResponse createEmptyInstance() =>
      ListSharedSpaceTrashResponse._();
  @$core.pragma('dart2js:noInline')
  static ListSharedSpaceTrashResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSharedSpaceTrashResponse>(
          ListSharedSpaceTrashResponse.$_createMessage);
  static ListSharedSpaceTrashResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SharedSpaceTrashItem> get items => $_getList(0);

  @$pb.TagNumber(2)
  $fixnum.Int64 get totalBytes => $_getI64(1);
  @$pb.TagNumber(2)
  set totalBytes($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalBytes() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalBytes() => $_clearField(2);
}

class SharedSpaceTrashRef extends $pb.GeneratedMessage {
  factory SharedSpaceTrashRef({
    $core.String? id,
  }) {
    final result = SharedSpaceTrashRef._();
    if (id != null) result.id = id;
    return result;
  }

  SharedSpaceTrashRef._();

  factory SharedSpaceTrashRef.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceTrashRef()..mergeFromBuffer(data, registry);
  factory SharedSpaceTrashRef.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceTrashRef()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SharedSpaceTrashRef',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SharedSpaceTrashRef.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceTrashRef clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceTrashRef copyWith(void Function(SharedSpaceTrashRef) updates) =>
      super.copyWith((message) => updates(message as SharedSpaceTrashRef))
          as SharedSpaceTrashRef;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SharedSpaceTrashRef() / SharedSpaceTrashRef.new instead')
  static SharedSpaceTrashRef create() => SharedSpaceTrashRef._();
  static $pb.GeneratedMessage $_createMessage() => SharedSpaceTrashRef._();
  @$core.override
  SharedSpaceTrashRef createEmptyInstance() => SharedSpaceTrashRef._();
  @$core.pragma('dart2js:noInline')
  static SharedSpaceTrashRef getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SharedSpaceTrashRef>(
          SharedSpaceTrashRef.$_createMessage);
  static SharedSpaceTrashRef? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class SharedSpaceEventItem extends $pb.GeneratedMessage {
  factory SharedSpaceEventItem({
    $fixnum.Int64? id,
    $fixnum.Int64? atUnix,
    $core.String? kind,
    $core.String? relPath,
    $core.String? peerName,
    $core.String? message,
  }) {
    final result = SharedSpaceEventItem._();
    if (id != null) result.id = id;
    if (atUnix != null) result.atUnix = atUnix;
    if (kind != null) result.kind = kind;
    if (relPath != null) result.relPath = relPath;
    if (peerName != null) result.peerName = peerName;
    if (message != null) result.message = message;
    return result;
  }

  SharedSpaceEventItem._();

  factory SharedSpaceEventItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceEventItem()..mergeFromBuffer(data, registry);
  factory SharedSpaceEventItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharedSpaceEventItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SharedSpaceEventItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: SharedSpaceEventItem.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aInt64(2, _omitFieldNames ? '' : 'atUnix')
    ..aOS(3, _omitFieldNames ? '' : 'kind')
    ..aOS(4, _omitFieldNames ? '' : 'relPath')
    ..aOS(5, _omitFieldNames ? '' : 'peerName')
    ..aOS(6, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceEventItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharedSpaceEventItem copyWith(void Function(SharedSpaceEventItem) updates) =>
      super.copyWith((message) => updates(message as SharedSpaceEventItem))
          as SharedSpaceEventItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SharedSpaceEventItem() / SharedSpaceEventItem.new instead')
  static SharedSpaceEventItem create() => SharedSpaceEventItem._();
  static $pb.GeneratedMessage $_createMessage() => SharedSpaceEventItem._();
  @$core.override
  SharedSpaceEventItem createEmptyInstance() => SharedSpaceEventItem._();
  @$core.pragma('dart2js:noInline')
  static SharedSpaceEventItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SharedSpaceEventItem>(
          SharedSpaceEventItem.$_createMessage);
  static SharedSpaceEventItem? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get atUnix => $_getI64(1);
  @$pb.TagNumber(2)
  set atUnix($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAtUnix() => $_has(1);
  @$pb.TagNumber(2)
  void clearAtUnix() => $_clearField(2);

  /// "sync_in" / "sync_out" / "delete_in" / "delete_out" / "conflict" / "skipped" / "error" / "system" / "restore"
  @$pb.TagNumber(3)
  $core.String get kind => $_getSZ(2);
  @$pb.TagNumber(3)
  set kind($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasKind() => $_has(2);
  @$pb.TagNumber(3)
  void clearKind() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get relPath => $_getSZ(3);
  @$pb.TagNumber(4)
  set relPath($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRelPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearRelPath() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get peerName => $_getSZ(4);
  @$pb.TagNumber(5)
  set peerName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPeerName() => $_has(4);
  @$pb.TagNumber(5)
  void clearPeerName() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get message => $_getSZ(5);
  @$pb.TagNumber(6)
  set message($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasMessage() => $_has(5);
  @$pb.TagNumber(6)
  void clearMessage() => $_clearField(6);
}

class ListSharedSpaceEventsRequest extends $pb.GeneratedMessage {
  factory ListSharedSpaceEventsRequest({
    $core.int? limit,
  }) {
    final result = ListSharedSpaceEventsRequest._();
    if (limit != null) result.limit = limit;
    return result;
  }

  ListSharedSpaceEventsRequest._();

  factory ListSharedSpaceEventsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSharedSpaceEventsRequest()..mergeFromBuffer(data, registry);
  factory ListSharedSpaceEventsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSharedSpaceEventsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSharedSpaceEventsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ListSharedSpaceEventsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'limit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSharedSpaceEventsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSharedSpaceEventsRequest copyWith(
          void Function(ListSharedSpaceEventsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ListSharedSpaceEventsRequest))
          as ListSharedSpaceEventsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSharedSpaceEventsRequest() / ListSharedSpaceEventsRequest.new instead')
  static ListSharedSpaceEventsRequest create() =>
      ListSharedSpaceEventsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListSharedSpaceEventsRequest._();
  @$core.override
  ListSharedSpaceEventsRequest createEmptyInstance() =>
      ListSharedSpaceEventsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListSharedSpaceEventsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSharedSpaceEventsRequest>(
          ListSharedSpaceEventsRequest.$_createMessage);
  static ListSharedSpaceEventsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get limit => $_getIZ(0);
  @$pb.TagNumber(1)
  set limit($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLimit() => $_has(0);
  @$pb.TagNumber(1)
  void clearLimit() => $_clearField(1);
}

class ListSharedSpaceEventsResponse extends $pb.GeneratedMessage {
  factory ListSharedSpaceEventsResponse({
    $core.Iterable<SharedSpaceEventItem>? events,
  }) {
    final result = ListSharedSpaceEventsResponse._();
    if (events != null) result.events.addAll(events);
    return result;
  }

  ListSharedSpaceEventsResponse._();

  factory ListSharedSpaceEventsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSharedSpaceEventsResponse()..mergeFromBuffer(data, registry);
  factory ListSharedSpaceEventsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSharedSpaceEventsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSharedSpaceEventsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ListSharedSpaceEventsResponse.$_createMessage)
    ..pPM<SharedSpaceEventItem>(1, _omitFieldNames ? '' : 'events',
        subBuilder: SharedSpaceEventItem.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSharedSpaceEventsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSharedSpaceEventsResponse copyWith(
          void Function(ListSharedSpaceEventsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListSharedSpaceEventsResponse))
          as ListSharedSpaceEventsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSharedSpaceEventsResponse() / ListSharedSpaceEventsResponse.new instead')
  static ListSharedSpaceEventsResponse create() =>
      ListSharedSpaceEventsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListSharedSpaceEventsResponse._();
  @$core.override
  ListSharedSpaceEventsResponse createEmptyInstance() =>
      ListSharedSpaceEventsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListSharedSpaceEventsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSharedSpaceEventsResponse>(
          ListSharedSpaceEventsResponse.$_createMessage);
  static ListSharedSpaceEventsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SharedSpaceEventItem> get events => $_getList(0);
}

class ResolveSharedSpaceConflictRequest extends $pb.GeneratedMessage {
  factory ResolveSharedSpaceConflictRequest({
    $core.String? id,
    $core.String? action,
  }) {
    final result = ResolveSharedSpaceConflictRequest._();
    if (id != null) result.id = id;
    if (action != null) result.action = action;
    return result;
  }

  ResolveSharedSpaceConflictRequest._();

  factory ResolveSharedSpaceConflictRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveSharedSpaceConflictRequest()..mergeFromBuffer(data, registry);
  factory ResolveSharedSpaceConflictRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveSharedSpaceConflictRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveSharedSpaceConflictRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance: ResolveSharedSpaceConflictRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'action')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveSharedSpaceConflictRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveSharedSpaceConflictRequest copyWith(
          void Function(ResolveSharedSpaceConflictRequest) updates) =>
      super.copyWith((message) =>
              updates(message as ResolveSharedSpaceConflictRequest))
          as ResolveSharedSpaceConflictRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResolveSharedSpaceConflictRequest() / ResolveSharedSpaceConflictRequest.new instead')
  static ResolveSharedSpaceConflictRequest create() =>
      ResolveSharedSpaceConflictRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ResolveSharedSpaceConflictRequest._();
  @$core.override
  ResolveSharedSpaceConflictRequest createEmptyInstance() =>
      ResolveSharedSpaceConflictRequest._();
  @$core.pragma('dart2js:noInline')
  static ResolveSharedSpaceConflictRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveSharedSpaceConflictRequest>(
          ResolveSharedSpaceConflictRequest.$_createMessage);
  static ResolveSharedSpaceConflictRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// "keep_both"（仅消除提示）/ "keep_original"（将冲突副本移入回收站）/ "keep_conflict"（用冲突副本替换原文件）
  @$pb.TagNumber(2)
  $core.String get action => $_getSZ(1);
  @$pb.TagNumber(2)
  set action($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAction() => $_has(1);
  @$pb.TagNumber(2)
  void clearAction() => $_clearField(2);
}

class ConfirmSharedSpaceCircuitBreakerRequest extends $pb.GeneratedMessage {
  factory ConfirmSharedSpaceCircuitBreakerRequest({
    $core.bool? confirmDelete,
  }) {
    final result = ConfirmSharedSpaceCircuitBreakerRequest._();
    if (confirmDelete != null) result.confirmDelete = confirmDelete;
    return result;
  }

  ConfirmSharedSpaceCircuitBreakerRequest._();

  factory ConfirmSharedSpaceCircuitBreakerRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmSharedSpaceCircuitBreakerRequest()
        ..mergeFromBuffer(data, registry);
  factory ConfirmSharedSpaceCircuitBreakerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmSharedSpaceCircuitBreakerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmSharedSpaceCircuitBreakerRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pasteferry.v1'),
      createEmptyInstance:
          ConfirmSharedSpaceCircuitBreakerRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'confirmDelete')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmSharedSpaceCircuitBreakerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmSharedSpaceCircuitBreakerRequest copyWith(
          void Function(ConfirmSharedSpaceCircuitBreakerRequest) updates) =>
      super.copyWith((message) =>
              updates(message as ConfirmSharedSpaceCircuitBreakerRequest))
          as ConfirmSharedSpaceCircuitBreakerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmSharedSpaceCircuitBreakerRequest() / ConfirmSharedSpaceCircuitBreakerRequest.new instead')
  static ConfirmSharedSpaceCircuitBreakerRequest create() =>
      ConfirmSharedSpaceCircuitBreakerRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmSharedSpaceCircuitBreakerRequest._();
  @$core.override
  ConfirmSharedSpaceCircuitBreakerRequest createEmptyInstance() =>
      ConfirmSharedSpaceCircuitBreakerRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmSharedSpaceCircuitBreakerRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              ConfirmSharedSpaceCircuitBreakerRequest>(
          ConfirmSharedSpaceCircuitBreakerRequest.$_createMessage);
  static ConfirmSharedSpaceCircuitBreakerRequest? _defaultInstance;

  /// true=确认同步这些删除；false=保持暂停让用户先检查目录
  @$pb.TagNumber(1)
  $core.bool get confirmDelete => $_getBF(0);
  @$pb.TagNumber(1)
  set confirmDelete($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasConfirmDelete() => $_has(0);
  @$pb.TagNumber(1)
  void clearConfirmDelete() => $_clearField(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
