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

import 'package:protobuf/protobuf.dart' as $pb;

class ClipKind extends $pb.ProtobufEnum {
  static const ClipKind CLIP_KIND_UNSPECIFIED =
      ClipKind._(0, _omitEnumNames ? '' : 'CLIP_KIND_UNSPECIFIED');
  static const ClipKind CLIP_KIND_TEXT =
      ClipKind._(1, _omitEnumNames ? '' : 'CLIP_KIND_TEXT');
  static const ClipKind CLIP_KIND_HTML =
      ClipKind._(2, _omitEnumNames ? '' : 'CLIP_KIND_HTML');
  static const ClipKind CLIP_KIND_IMAGE =
      ClipKind._(3, _omitEnumNames ? '' : 'CLIP_KIND_IMAGE');
  static const ClipKind CLIP_KIND_FILE =
      ClipKind._(4, _omitEnumNames ? '' : 'CLIP_KIND_FILE');

  static const $core.List<ClipKind> values = <ClipKind>[
    CLIP_KIND_UNSPECIFIED,
    CLIP_KIND_TEXT,
    CLIP_KIND_HTML,
    CLIP_KIND_IMAGE,
    CLIP_KIND_FILE,
  ];

  static final $core.List<ClipKind?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static ClipKind? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ClipKind._(super.value, super.name);
}

class ClipStatus extends $pb.ProtobufEnum {
  static const ClipStatus CLIP_STATUS_UNSPECIFIED =
      ClipStatus._(0, _omitEnumNames ? '' : 'CLIP_STATUS_UNSPECIFIED');
  static const ClipStatus CLIP_STATUS_READY =
      ClipStatus._(1, _omitEnumNames ? '' : 'CLIP_STATUS_READY');
  static const ClipStatus CLIP_STATUS_REMOTE_ONLY =
      ClipStatus._(2, _omitEnumNames ? '' : 'CLIP_STATUS_REMOTE_ONLY');
  static const ClipStatus CLIP_STATUS_FETCHING =
      ClipStatus._(3, _omitEnumNames ? '' : 'CLIP_STATUS_FETCHING');
  static const ClipStatus CLIP_STATUS_FAILED =
      ClipStatus._(4, _omitEnumNames ? '' : 'CLIP_STATUS_FAILED');
  static const ClipStatus CLIP_STATUS_EXPIRED =
      ClipStatus._(5, _omitEnumNames ? '' : 'CLIP_STATUS_EXPIRED');

  static const $core.List<ClipStatus> values = <ClipStatus>[
    CLIP_STATUS_UNSPECIFIED,
    CLIP_STATUS_READY,
    CLIP_STATUS_REMOTE_ONLY,
    CLIP_STATUS_FETCHING,
    CLIP_STATUS_FAILED,
    CLIP_STATUS_EXPIRED,
  ];

  static final $core.List<ClipStatus?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 5);
  static ClipStatus? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ClipStatus._(super.value, super.name);
}

class ConnectionKind extends $pb.ProtobufEnum {
  static const ConnectionKind CONNECTION_KIND_UNSPECIFIED =
      ConnectionKind._(0, _omitEnumNames ? '' : 'CONNECTION_KIND_UNSPECIFIED');
  static const ConnectionKind CONNECTION_KIND_OFFLINE =
      ConnectionKind._(1, _omitEnumNames ? '' : 'CONNECTION_KIND_OFFLINE');
  static const ConnectionKind CONNECTION_KIND_DIRECT =
      ConnectionKind._(2, _omitEnumNames ? '' : 'CONNECTION_KIND_DIRECT');
  static const ConnectionKind CONNECTION_KIND_RELAY =
      ConnectionKind._(3, _omitEnumNames ? '' : 'CONNECTION_KIND_RELAY');

  static const $core.List<ConnectionKind> values = <ConnectionKind>[
    CONNECTION_KIND_UNSPECIFIED,
    CONNECTION_KIND_OFFLINE,
    CONNECTION_KIND_DIRECT,
    CONNECTION_KIND_RELAY,
  ];

  static final $core.List<ConnectionKind?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static ConnectionKind? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ConnectionKind._(super.value, super.name);
}

/// macOS 剪贴板授权状态，对应 NSPasteboardAccessBehavior。
/// 非 ALWAYS_ALLOW 时 daemon 不会去读剪贴板内容，避免卡在授权弹窗上。
class ClipboardPermission extends $pb.ProtobufEnum {
  static const ClipboardPermission CLIPBOARD_PERMISSION_UNSPECIFIED =
      ClipboardPermission._(
          0, _omitEnumNames ? '' : 'CLIPBOARD_PERMISSION_UNSPECIFIED');
  static const ClipboardPermission CLIPBOARD_PERMISSION_NOT_APPLICABLE =
      ClipboardPermission._(
          1, _omitEnumNames ? '' : 'CLIPBOARD_PERMISSION_NOT_APPLICABLE');
  static const ClipboardPermission CLIPBOARD_PERMISSION_DEFAULT =
      ClipboardPermission._(
          2, _omitEnumNames ? '' : 'CLIPBOARD_PERMISSION_DEFAULT');
  static const ClipboardPermission CLIPBOARD_PERMISSION_ASK =
      ClipboardPermission._(
          3, _omitEnumNames ? '' : 'CLIPBOARD_PERMISSION_ASK');
  static const ClipboardPermission CLIPBOARD_PERMISSION_ALWAYS_ALLOW =
      ClipboardPermission._(
          4, _omitEnumNames ? '' : 'CLIPBOARD_PERMISSION_ALWAYS_ALLOW');
  static const ClipboardPermission CLIPBOARD_PERMISSION_ALWAYS_DENY =
      ClipboardPermission._(
          5, _omitEnumNames ? '' : 'CLIPBOARD_PERMISSION_ALWAYS_DENY');

  static const $core.List<ClipboardPermission> values = <ClipboardPermission>[
    CLIPBOARD_PERMISSION_UNSPECIFIED,
    CLIPBOARD_PERMISSION_NOT_APPLICABLE,
    CLIPBOARD_PERMISSION_DEFAULT,
    CLIPBOARD_PERMISSION_ASK,
    CLIPBOARD_PERMISSION_ALWAYS_ALLOW,
    CLIPBOARD_PERMISSION_ALWAYS_DENY,
  ];

  static final $core.List<ClipboardPermission?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 5);
  static ClipboardPermission? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ClipboardPermission._(super.value, super.name);
}

class ClipboardWriteOutcome extends $pb.ProtobufEnum {
  static const ClipboardWriteOutcome CLIPBOARD_WRITE_OUTCOME_UNSPECIFIED =
      ClipboardWriteOutcome._(
          0, _omitEnumNames ? '' : 'CLIPBOARD_WRITE_OUTCOME_UNSPECIFIED');
  static const ClipboardWriteOutcome CLIPBOARD_WRITE_OUTCOME_APPLIED =
      ClipboardWriteOutcome._(
          1, _omitEnumNames ? '' : 'CLIPBOARD_WRITE_OUTCOME_APPLIED');
  static const ClipboardWriteOutcome CLIPBOARD_WRITE_OUTCOME_PRESERVED =
      ClipboardWriteOutcome._(
          2, _omitEnumNames ? '' : 'CLIPBOARD_WRITE_OUTCOME_PRESERVED');
  static const ClipboardWriteOutcome CLIPBOARD_WRITE_OUTCOME_FAILED =
      ClipboardWriteOutcome._(
          3, _omitEnumNames ? '' : 'CLIPBOARD_WRITE_OUTCOME_FAILED');

  static const $core.List<ClipboardWriteOutcome> values =
      <ClipboardWriteOutcome>[
    CLIPBOARD_WRITE_OUTCOME_UNSPECIFIED,
    CLIPBOARD_WRITE_OUTCOME_APPLIED,
    CLIPBOARD_WRITE_OUTCOME_PRESERVED,
    CLIPBOARD_WRITE_OUTCOME_FAILED,
  ];

  static final $core.List<ClipboardWriteOutcome?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static ClipboardWriteOutcome? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ClipboardWriteOutcome._(super.value, super.name);
}

class FilePreviewKind extends $pb.ProtobufEnum {
  static const FilePreviewKind FILE_PREVIEW_KIND_UNSPECIFIED =
      FilePreviewKind._(
          0, _omitEnumNames ? '' : 'FILE_PREVIEW_KIND_UNSPECIFIED');
  static const FilePreviewKind FILE_PREVIEW_KIND_NONE =
      FilePreviewKind._(1, _omitEnumNames ? '' : 'FILE_PREVIEW_KIND_NONE');
  static const FilePreviewKind FILE_PREVIEW_KIND_IMAGE =
      FilePreviewKind._(2, _omitEnumNames ? '' : 'FILE_PREVIEW_KIND_IMAGE');
  static const FilePreviewKind FILE_PREVIEW_KIND_TEXT =
      FilePreviewKind._(3, _omitEnumNames ? '' : 'FILE_PREVIEW_KIND_TEXT');
  static const FilePreviewKind FILE_PREVIEW_KIND_DIR =
      FilePreviewKind._(4, _omitEnumNames ? '' : 'FILE_PREVIEW_KIND_DIR');
  static const FilePreviewKind FILE_PREVIEW_KIND_ARCHIVE =
      FilePreviewKind._(5, _omitEnumNames ? '' : 'FILE_PREVIEW_KIND_ARCHIVE');
  static const FilePreviewKind FILE_PREVIEW_KIND_DOCUMENT =
      FilePreviewKind._(6, _omitEnumNames ? '' : 'FILE_PREVIEW_KIND_DOCUMENT');
  static const FilePreviewKind FILE_PREVIEW_KIND_TABLE =
      FilePreviewKind._(7, _omitEnumNames ? '' : 'FILE_PREVIEW_KIND_TABLE');
  static const FilePreviewKind FILE_PREVIEW_KIND_PDF =
      FilePreviewKind._(8, _omitEnumNames ? '' : 'FILE_PREVIEW_KIND_PDF');
  static const FilePreviewKind FILE_PREVIEW_KIND_MEDIA =
      FilePreviewKind._(9, _omitEnumNames ? '' : 'FILE_PREVIEW_KIND_MEDIA');

  static const $core.List<FilePreviewKind> values = <FilePreviewKind>[
    FILE_PREVIEW_KIND_UNSPECIFIED,
    FILE_PREVIEW_KIND_NONE,
    FILE_PREVIEW_KIND_IMAGE,
    FILE_PREVIEW_KIND_TEXT,
    FILE_PREVIEW_KIND_DIR,
    FILE_PREVIEW_KIND_ARCHIVE,
    FILE_PREVIEW_KIND_DOCUMENT,
    FILE_PREVIEW_KIND_TABLE,
    FILE_PREVIEW_KIND_PDF,
    FILE_PREVIEW_KIND_MEDIA,
  ];

  static final $core.List<FilePreviewKind?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 9);
  static FilePreviewKind? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const FilePreviewKind._(super.value, super.name);
}

/// 浅色还是深色
class ThemeMode extends $pb.ProtobufEnum {
  static const ThemeMode THEME_MODE_UNSPECIFIED =
      ThemeMode._(0, _omitEnumNames ? '' : 'THEME_MODE_UNSPECIFIED');
  static const ThemeMode THEME_MODE_LIGHT =
      ThemeMode._(1, _omitEnumNames ? '' : 'THEME_MODE_LIGHT');
  static const ThemeMode THEME_MODE_DARK =
      ThemeMode._(2, _omitEnumNames ? '' : 'THEME_MODE_DARK');

  static const $core.List<ThemeMode> values = <ThemeMode>[
    THEME_MODE_UNSPECIFIED,
    THEME_MODE_LIGHT,
    THEME_MODE_DARK,
  ];

  static final $core.List<ThemeMode?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static ThemeMode? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ThemeMode._(super.value, super.name);
}

class ServiceMode extends $pb.ProtobufEnum {
  static const ServiceMode SERVICE_MODE_UNSPECIFIED =
      ServiceMode._(0, _omitEnumNames ? '' : 'SERVICE_MODE_UNSPECIFIED');
  static const ServiceMode SERVICE_MODE_LAN =
      ServiceMode._(1, _omitEnumNames ? '' : 'SERVICE_MODE_LAN');
  static const ServiceMode SERVICE_MODE_OFFICIAL =
      ServiceMode._(2, _omitEnumNames ? '' : 'SERVICE_MODE_OFFICIAL');
  static const ServiceMode SERVICE_MODE_CUSTOM =
      ServiceMode._(3, _omitEnumNames ? '' : 'SERVICE_MODE_CUSTOM');

  static const $core.List<ServiceMode> values = <ServiceMode>[
    SERVICE_MODE_UNSPECIFIED,
    SERVICE_MODE_LAN,
    SERVICE_MODE_OFFICIAL,
    SERVICE_MODE_CUSTOM,
  ];

  static final $core.List<ServiceMode?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static ServiceMode? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ServiceMode._(super.value, super.name);
}

class TransferDirection extends $pb.ProtobufEnum {
  static const TransferDirection TRANSFER_DIRECTION_UNSPECIFIED =
      TransferDirection._(
          0, _omitEnumNames ? '' : 'TRANSFER_DIRECTION_UNSPECIFIED');
  static const TransferDirection TRANSFER_DIRECTION_OUTGOING =
      TransferDirection._(
          1, _omitEnumNames ? '' : 'TRANSFER_DIRECTION_OUTGOING');
  static const TransferDirection TRANSFER_DIRECTION_INCOMING =
      TransferDirection._(
          2, _omitEnumNames ? '' : 'TRANSFER_DIRECTION_INCOMING');

  static const $core.List<TransferDirection> values = <TransferDirection>[
    TRANSFER_DIRECTION_UNSPECIFIED,
    TRANSFER_DIRECTION_OUTGOING,
    TRANSFER_DIRECTION_INCOMING,
  ];

  static final $core.List<TransferDirection?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static TransferDirection? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const TransferDirection._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
