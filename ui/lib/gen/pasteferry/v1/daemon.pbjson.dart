// This is a generated file - do not edit.
//
// Generated from pasteferry/v1/daemon.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use clipKindDescriptor instead')
const ClipKind$json = {
  '1': 'ClipKind',
  '2': [
    {'1': 'CLIP_KIND_UNSPECIFIED', '2': 0},
    {'1': 'CLIP_KIND_TEXT', '2': 1},
    {'1': 'CLIP_KIND_HTML', '2': 2},
    {'1': 'CLIP_KIND_IMAGE', '2': 3},
    {'1': 'CLIP_KIND_FILE', '2': 4},
  ],
};

/// Descriptor for `ClipKind`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List clipKindDescriptor = $convert.base64Decode(
    'CghDbGlwS2luZBIZChVDTElQX0tJTkRfVU5TUEVDSUZJRUQQABISCg5DTElQX0tJTkRfVEVYVB'
    'ABEhIKDkNMSVBfS0lORF9IVE1MEAISEwoPQ0xJUF9LSU5EX0lNQUdFEAMSEgoOQ0xJUF9LSU5E'
    'X0ZJTEUQBA==');

@$core.Deprecated('Use clipStatusDescriptor instead')
const ClipStatus$json = {
  '1': 'ClipStatus',
  '2': [
    {'1': 'CLIP_STATUS_UNSPECIFIED', '2': 0},
    {'1': 'CLIP_STATUS_READY', '2': 1},
    {'1': 'CLIP_STATUS_REMOTE_ONLY', '2': 2},
    {'1': 'CLIP_STATUS_FETCHING', '2': 3},
    {'1': 'CLIP_STATUS_FAILED', '2': 4},
    {'1': 'CLIP_STATUS_EXPIRED', '2': 5},
  ],
};

/// Descriptor for `ClipStatus`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List clipStatusDescriptor = $convert.base64Decode(
    'CgpDbGlwU3RhdHVzEhsKF0NMSVBfU1RBVFVTX1VOU1BFQ0lGSUVEEAASFQoRQ0xJUF9TVEFUVV'
    'NfUkVBRFkQARIbChdDTElQX1NUQVRVU19SRU1PVEVfT05MWRACEhgKFENMSVBfU1RBVFVTX0ZF'
    'VENISU5HEAMSFgoSQ0xJUF9TVEFUVVNfRkFJTEVEEAQSFwoTQ0xJUF9TVEFUVVNfRVhQSVJFRB'
    'AF');

@$core.Deprecated('Use connectionKindDescriptor instead')
const ConnectionKind$json = {
  '1': 'ConnectionKind',
  '2': [
    {'1': 'CONNECTION_KIND_UNSPECIFIED', '2': 0},
    {'1': 'CONNECTION_KIND_OFFLINE', '2': 1},
    {'1': 'CONNECTION_KIND_DIRECT', '2': 2},
    {'1': 'CONNECTION_KIND_RELAY', '2': 3},
  ],
};

/// Descriptor for `ConnectionKind`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List connectionKindDescriptor = $convert.base64Decode(
    'Cg5Db25uZWN0aW9uS2luZBIfChtDT05ORUNUSU9OX0tJTkRfVU5TUEVDSUZJRUQQABIbChdDT0'
    '5ORUNUSU9OX0tJTkRfT0ZGTElORRABEhoKFkNPTk5FQ1RJT05fS0lORF9ESVJFQ1QQAhIZChVD'
    'T05ORUNUSU9OX0tJTkRfUkVMQVkQAw==');

@$core.Deprecated('Use clipboardPermissionDescriptor instead')
const ClipboardPermission$json = {
  '1': 'ClipboardPermission',
  '2': [
    {'1': 'CLIPBOARD_PERMISSION_UNSPECIFIED', '2': 0},
    {'1': 'CLIPBOARD_PERMISSION_NOT_APPLICABLE', '2': 1},
    {'1': 'CLIPBOARD_PERMISSION_DEFAULT', '2': 2},
    {'1': 'CLIPBOARD_PERMISSION_ASK', '2': 3},
    {'1': 'CLIPBOARD_PERMISSION_ALWAYS_ALLOW', '2': 4},
    {'1': 'CLIPBOARD_PERMISSION_ALWAYS_DENY', '2': 5},
  ],
};

/// Descriptor for `ClipboardPermission`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List clipboardPermissionDescriptor = $convert.base64Decode(
    'ChNDbGlwYm9hcmRQZXJtaXNzaW9uEiQKIENMSVBCT0FSRF9QRVJNSVNTSU9OX1VOU1BFQ0lGSU'
    'VEEAASJwojQ0xJUEJPQVJEX1BFUk1JU1NJT05fTk9UX0FQUExJQ0FCTEUQARIgChxDTElQQk9B'
    'UkRfUEVSTUlTU0lPTl9ERUZBVUxUEAISHAoYQ0xJUEJPQVJEX1BFUk1JU1NJT05fQVNLEAMSJQ'
    'ohQ0xJUEJPQVJEX1BFUk1JU1NJT05fQUxXQVlTX0FMTE9XEAQSJAogQ0xJUEJPQVJEX1BFUk1J'
    'U1NJT05fQUxXQVlTX0RFTlkQBQ==');

@$core.Deprecated('Use clipboardWriteOutcomeDescriptor instead')
const ClipboardWriteOutcome$json = {
  '1': 'ClipboardWriteOutcome',
  '2': [
    {'1': 'CLIPBOARD_WRITE_OUTCOME_UNSPECIFIED', '2': 0},
    {'1': 'CLIPBOARD_WRITE_OUTCOME_APPLIED', '2': 1},
    {'1': 'CLIPBOARD_WRITE_OUTCOME_PRESERVED', '2': 2},
    {'1': 'CLIPBOARD_WRITE_OUTCOME_FAILED', '2': 3},
  ],
};

/// Descriptor for `ClipboardWriteOutcome`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List clipboardWriteOutcomeDescriptor = $convert.base64Decode(
    'ChVDbGlwYm9hcmRXcml0ZU91dGNvbWUSJwojQ0xJUEJPQVJEX1dSSVRFX09VVENPTUVfVU5TUE'
    'VDSUZJRUQQABIjCh9DTElQQk9BUkRfV1JJVEVfT1VUQ09NRV9BUFBMSUVEEAESJQohQ0xJUEJP'
    'QVJEX1dSSVRFX09VVENPTUVfUFJFU0VSVkVEEAISIgoeQ0xJUEJPQVJEX1dSSVRFX09VVENPTU'
    'VfRkFJTEVEEAM=');

@$core.Deprecated('Use filePreviewKindDescriptor instead')
const FilePreviewKind$json = {
  '1': 'FilePreviewKind',
  '2': [
    {'1': 'FILE_PREVIEW_KIND_UNSPECIFIED', '2': 0},
    {'1': 'FILE_PREVIEW_KIND_NONE', '2': 1},
    {'1': 'FILE_PREVIEW_KIND_IMAGE', '2': 2},
    {'1': 'FILE_PREVIEW_KIND_TEXT', '2': 3},
    {'1': 'FILE_PREVIEW_KIND_DIR', '2': 4},
    {'1': 'FILE_PREVIEW_KIND_ARCHIVE', '2': 5},
    {'1': 'FILE_PREVIEW_KIND_DOCUMENT', '2': 6},
    {'1': 'FILE_PREVIEW_KIND_TABLE', '2': 7},
    {'1': 'FILE_PREVIEW_KIND_PDF', '2': 8},
    {'1': 'FILE_PREVIEW_KIND_MEDIA', '2': 9},
  ],
};

/// Descriptor for `FilePreviewKind`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List filePreviewKindDescriptor = $convert.base64Decode(
    'Cg9GaWxlUHJldmlld0tpbmQSIQodRklMRV9QUkVWSUVXX0tJTkRfVU5TUEVDSUZJRUQQABIaCh'
    'ZGSUxFX1BSRVZJRVdfS0lORF9OT05FEAESGwoXRklMRV9QUkVWSUVXX0tJTkRfSU1BR0UQAhIa'
    'ChZGSUxFX1BSRVZJRVdfS0lORF9URVhUEAMSGQoVRklMRV9QUkVWSUVXX0tJTkRfRElSEAQSHQ'
    'oZRklMRV9QUkVWSUVXX0tJTkRfQVJDSElWRRAFEh4KGkZJTEVfUFJFVklFV19LSU5EX0RPQ1VN'
    'RU5UEAYSGwoXRklMRV9QUkVWSUVXX0tJTkRfVEFCTEUQBxIZChVGSUxFX1BSRVZJRVdfS0lORF'
    '9QREYQCBIbChdGSUxFX1BSRVZJRVdfS0lORF9NRURJQRAJ');

@$core.Deprecated('Use themeModeDescriptor instead')
const ThemeMode$json = {
  '1': 'ThemeMode',
  '2': [
    {'1': 'THEME_MODE_UNSPECIFIED', '2': 0},
    {'1': 'THEME_MODE_LIGHT', '2': 1},
    {'1': 'THEME_MODE_DARK', '2': 2},
  ],
};

/// Descriptor for `ThemeMode`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List themeModeDescriptor = $convert.base64Decode(
    'CglUaGVtZU1vZGUSGgoWVEhFTUVfTU9ERV9VTlNQRUNJRklFRBAAEhQKEFRIRU1FX01PREVfTE'
    'lHSFQQARITCg9USEVNRV9NT0RFX0RBUksQAg==');

@$core.Deprecated('Use serviceModeDescriptor instead')
const ServiceMode$json = {
  '1': 'ServiceMode',
  '2': [
    {'1': 'SERVICE_MODE_UNSPECIFIED', '2': 0},
    {'1': 'SERVICE_MODE_LAN', '2': 1},
    {'1': 'SERVICE_MODE_OFFICIAL', '2': 2},
    {'1': 'SERVICE_MODE_CUSTOM', '2': 3},
  ],
};

/// Descriptor for `ServiceMode`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List serviceModeDescriptor = $convert.base64Decode(
    'CgtTZXJ2aWNlTW9kZRIcChhTRVJWSUNFX01PREVfVU5TUEVDSUZJRUQQABIUChBTRVJWSUNFX0'
    '1PREVfTEFOEAESGQoVU0VSVklDRV9NT0RFX09GRklDSUFMEAISFwoTU0VSVklDRV9NT0RFX0NV'
    'U1RPTRAD');

@$core.Deprecated('Use transferDirectionDescriptor instead')
const TransferDirection$json = {
  '1': 'TransferDirection',
  '2': [
    {'1': 'TRANSFER_DIRECTION_UNSPECIFIED', '2': 0},
    {'1': 'TRANSFER_DIRECTION_OUTGOING', '2': 1},
    {'1': 'TRANSFER_DIRECTION_INCOMING', '2': 2},
  ],
};

/// Descriptor for `TransferDirection`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List transferDirectionDescriptor = $convert.base64Decode(
    'ChFUcmFuc2ZlckRpcmVjdGlvbhIiCh5UUkFOU0ZFUl9ESVJFQ1RJT05fVU5TUEVDSUZJRUQQAB'
    'IfChtUUkFOU0ZFUl9ESVJFQ1RJT05fT1VUR09JTkcQARIfChtUUkFOU0ZFUl9ESVJFQ1RJT05f'
    'SU5DT01JTkcQAg==');

@$core.Deprecated('Use emptyDescriptor instead')
const Empty$json = {
  '1': 'Empty',
};

/// Descriptor for `Empty`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List emptyDescriptor =
    $convert.base64Decode('CgVFbXB0eQ==');

@$core.Deprecated('Use clipItemDescriptor instead')
const ClipItem$json = {
  '1': 'ClipItem',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'size', '3': 2, '4': 1, '5': 3, '10': 'size'},
    {'1': 'is_dir', '3': 3, '4': 1, '5': 8, '10': 'isDir'},
    {'1': 'content_type', '3': 4, '4': 1, '5': 9, '10': 'contentType'},
  ],
};

/// Descriptor for `ClipItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clipItemDescriptor = $convert.base64Decode(
    'CghDbGlwSXRlbRISCgRuYW1lGAEgASgJUgRuYW1lEhIKBHNpemUYAiABKANSBHNpemUSFQoGaX'
    'NfZGlyGAMgASgIUgVpc0RpchIhCgxjb250ZW50X3R5cGUYBCABKAlSC2NvbnRlbnRUeXBl');

@$core.Deprecated('Use clipRecordDescriptor instead')
const ClipRecord$json = {
  '1': 'ClipRecord',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'kind',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.ClipKind',
      '10': 'kind'
    },
    {
      '1': 'status',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.ClipStatus',
      '10': 'status'
    },
    {'1': 'origin_device_id', '3': 4, '4': 1, '5': 9, '10': 'originDeviceId'},
    {
      '1': 'origin_device_name',
      '3': 5,
      '4': 1,
      '5': 9,
      '10': 'originDeviceName'
    },
    {'1': 'outgoing', '3': 6, '4': 1, '5': 8, '10': 'outgoing'},
    {
      '1': 'items',
      '3': 7,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.ClipItem',
      '10': 'items'
    },
    {'1': 'total_size', '3': 8, '4': 1, '5': 3, '10': 'totalSize'},
    {'1': 'text_preview', '3': 9, '4': 1, '5': 9, '10': 'textPreview'},
    {'1': 'created_at_unix', '3': 10, '4': 1, '5': 3, '10': 'createdAtUnix'},
    {'1': 'expires_at_unix', '3': 11, '4': 1, '5': 3, '10': 'expiresAtUnix'},
    {'1': 'error', '3': 12, '4': 1, '5': 9, '10': 'error'},
    {'1': 'image_count', '3': 13, '4': 1, '5': 5, '10': 'imageCount'},
    {'1': 'favorite', '3': 14, '4': 1, '5': 8, '10': 'favorite'},
    {'1': 'favorited', '3': 15, '4': 1, '5': 8, '10': 'favorited'},
    {
      '1': 'favorited_at_unix',
      '3': 16,
      '4': 1,
      '5': 3,
      '10': 'favoritedAtUnix'
    },
    {'1': 'is_link', '3': 17, '4': 1, '5': 8, '10': 'isLink'},
    {'1': 'alias', '3': 18, '4': 1, '5': 9, '10': 'alias'},
    {'1': 'via_name', '3': 19, '4': 1, '5': 9, '10': 'viaName'},
  ],
};

/// Descriptor for `ClipRecord`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clipRecordDescriptor = $convert.base64Decode(
    'CgpDbGlwUmVjb3JkEg4KAmlkGAEgASgJUgJpZBIrCgRraW5kGAIgASgOMhcucGFzdGVmZXJyeS'
    '52MS5DbGlwS2luZFIEa2luZBIxCgZzdGF0dXMYAyABKA4yGS5wYXN0ZWZlcnJ5LnYxLkNsaXBT'
    'dGF0dXNSBnN0YXR1cxIoChBvcmlnaW5fZGV2aWNlX2lkGAQgASgJUg5vcmlnaW5EZXZpY2VJZB'
    'IsChJvcmlnaW5fZGV2aWNlX25hbWUYBSABKAlSEG9yaWdpbkRldmljZU5hbWUSGgoIb3V0Z29p'
    'bmcYBiABKAhSCG91dGdvaW5nEi0KBWl0ZW1zGAcgAygLMhcucGFzdGVmZXJyeS52MS5DbGlwSX'
    'RlbVIFaXRlbXMSHQoKdG90YWxfc2l6ZRgIIAEoA1IJdG90YWxTaXplEiEKDHRleHRfcHJldmll'
    'dxgJIAEoCVILdGV4dFByZXZpZXcSJgoPY3JlYXRlZF9hdF91bml4GAogASgDUg1jcmVhdGVkQX'
    'RVbml4EiYKD2V4cGlyZXNfYXRfdW5peBgLIAEoA1INZXhwaXJlc0F0VW5peBIUCgVlcnJvchgM'
    'IAEoCVIFZXJyb3ISHwoLaW1hZ2VfY291bnQYDSABKAVSCmltYWdlQ291bnQSGgoIZmF2b3JpdG'
    'UYDiABKAhSCGZhdm9yaXRlEhwKCWZhdm9yaXRlZBgPIAEoCFIJZmF2b3JpdGVkEioKEWZhdm9y'
    'aXRlZF9hdF91bml4GBAgASgDUg9mYXZvcml0ZWRBdFVuaXgSFwoHaXNfbGluaxgRIAEoCFIGaX'
    'NMaW5rEhQKBWFsaWFzGBIgASgJUgVhbGlhcxIZCgh2aWFfbmFtZRgTIAEoCVIHdmlhTmFtZQ==');

@$core.Deprecated('Use subscribeRequestDescriptor instead')
const SubscribeRequest$json = {
  '1': 'SubscribeRequest',
  '2': [
    {'1': 'since_unix', '3': 1, '4': 1, '5': 3, '10': 'sinceUnix'},
  ],
};

/// Descriptor for `SubscribeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List subscribeRequestDescriptor = $convert.base64Decode(
    'ChBTdWJzY3JpYmVSZXF1ZXN0Eh0KCnNpbmNlX3VuaXgYASABKANSCXNpbmNlVW5peA==');

@$core.Deprecated('Use transferProgressDescriptor instead')
const TransferProgress$json = {
  '1': 'TransferProgress',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
    {'1': 'transferred', '3': 2, '4': 1, '5': 3, '10': 'transferred'},
    {'1': 'total', '3': 3, '4': 1, '5': 3, '10': 'total'},
    {'1': 'bytes_per_second', '3': 4, '4': 1, '5': 1, '10': 'bytesPerSecond'},
  ],
};

/// Descriptor for `TransferProgress`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transferProgressDescriptor = $convert.base64Decode(
    'ChBUcmFuc2ZlclByb2dyZXNzEhcKB2NsaXBfaWQYASABKAlSBmNsaXBJZBIgCgt0cmFuc2Zlcn'
    'JlZBgCIAEoA1ILdHJhbnNmZXJyZWQSFAoFdG90YWwYAyABKANSBXRvdGFsEigKEGJ5dGVzX3Bl'
    'cl9zZWNvbmQYBCABKAFSDmJ5dGVzUGVyU2Vjb25k');

@$core.Deprecated('Use deviceDescriptor instead')
const Device$json = {
  '1': 'Device',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'platform', '3': 3, '4': 1, '5': 9, '10': 'platform'},
    {'1': 'online', '3': 4, '4': 1, '5': 8, '10': 'online'},
    {
      '1': 'connection',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.ConnectionKind',
      '10': 'connection'
    },
    {
      '1': 'public_key_fingerprint',
      '3': 6,
      '4': 1,
      '5': 9,
      '10': 'publicKeyFingerprint'
    },
    {'1': 'paired_at_unix', '3': 7, '4': 1, '5': 3, '10': 'pairedAtUnix'},
    {'1': 'pairing_session', '3': 8, '4': 1, '5': 9, '10': 'pairingSession'},
    {'1': 'receives_files', '3': 9, '4': 1, '5': 8, '10': 'receivesFiles'},
    {'1': 'receive_disabled', '3': 10, '4': 1, '5': 8, '10': 'receiveDisabled'},
    {'1': 'lan_reachable', '3': 11, '4': 1, '5': 8, '10': 'lanReachable'},
    {'1': 'features_known', '3': 12, '4': 1, '5': 8, '10': 'featuresKnown'},
    {'1': 'app_version', '3': 13, '4': 1, '5': 9, '10': 'appVersion'},
    {
      '1': 'shared_space_enabled',
      '3': 14,
      '4': 1,
      '5': 8,
      '10': 'sharedSpaceEnabled'
    },
    {
      '1': 'shared_space_supported',
      '3': 15,
      '4': 1,
      '5': 8,
      '10': 'sharedSpaceSupported'
    },
  ],
};

/// Descriptor for `Device`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deviceDescriptor = $convert.base64Decode(
    'CgZEZXZpY2USDgoCaWQYASABKAlSAmlkEhIKBG5hbWUYAiABKAlSBG5hbWUSGgoIcGxhdGZvcm'
    '0YAyABKAlSCHBsYXRmb3JtEhYKBm9ubGluZRgEIAEoCFIGb25saW5lEj0KCmNvbm5lY3Rpb24Y'
    'BSABKA4yHS5wYXN0ZWZlcnJ5LnYxLkNvbm5lY3Rpb25LaW5kUgpjb25uZWN0aW9uEjQKFnB1Ym'
    'xpY19rZXlfZmluZ2VycHJpbnQYBiABKAlSFHB1YmxpY0tleUZpbmdlcnByaW50EiQKDnBhaXJl'
    'ZF9hdF91bml4GAcgASgDUgxwYWlyZWRBdFVuaXgSJwoPcGFpcmluZ19zZXNzaW9uGAggASgJUg'
    '5wYWlyaW5nU2Vzc2lvbhIlCg5yZWNlaXZlc19maWxlcxgJIAEoCFINcmVjZWl2ZXNGaWxlcxIp'
    'ChByZWNlaXZlX2Rpc2FibGVkGAogASgIUg9yZWNlaXZlRGlzYWJsZWQSIwoNbGFuX3JlYWNoYW'
    'JsZRgLIAEoCFIMbGFuUmVhY2hhYmxlEiUKDmZlYXR1cmVzX2tub3duGAwgASgIUg1mZWF0dXJl'
    'c0tub3duEh8KC2FwcF92ZXJzaW9uGA0gASgJUgphcHBWZXJzaW9uEjAKFHNoYXJlZF9zcGFjZV'
    '9lbmFibGVkGA4gASgIUhJzaGFyZWRTcGFjZUVuYWJsZWQSNAoWc2hhcmVkX3NwYWNlX3N1cHBv'
    'cnRlZBgPIAEoCFIUc2hhcmVkU3BhY2VTdXBwb3J0ZWQ=');

@$core.Deprecated('Use eventDescriptor instead')
const Event$json = {
  '1': 'Event',
  '2': [
    {
      '1': 'clip_added',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.ClipRecord',
      '9': 0,
      '10': 'clipAdded'
    },
    {
      '1': 'clip_updated',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.ClipRecord',
      '9': 0,
      '10': 'clipUpdated'
    },
    {'1': 'clip_removed', '3': 3, '4': 1, '5': 9, '9': 0, '10': 'clipRemoved'},
    {
      '1': 'progress',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.TransferProgress',
      '9': 0,
      '10': 'progress'
    },
    {
      '1': 'device_changed',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.Device',
      '9': 0,
      '10': 'deviceChanged'
    },
    {
      '1': 'permission_changed',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.ClipboardPermission',
      '9': 0,
      '10': 'permissionChanged'
    },
    {
      '1': 'status_changed',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.Status',
      '9': 0,
      '10': 'statusChanged'
    },
    {
      '1': 'clipboard_written',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.ClipboardWriteResult',
      '9': 0,
      '10': 'clipboardWritten'
    },
    {
      '1': 'config_changed',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.Config',
      '9': 0,
      '10': 'configChanged'
    },
    {
      '1': 'quick_paste_changed',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.QuickPasteStatus',
      '9': 0,
      '10': 'quickPasteChanged'
    },
    {
      '1': 'transfer_changed',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.Transfer',
      '9': 0,
      '10': 'transferChanged'
    },
    {
      '1': 'transfer_removed',
      '3': 12,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'transferRemoved'
    },
    {'1': 'navigate', '3': 13, '4': 1, '5': 9, '9': 0, '10': 'navigate'},
    {
      '1': 'friend_changed',
      '3': 14,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.Friend',
      '9': 0,
      '10': 'friendChanged'
    },
    {
      '1': 'friend_removed',
      '3': 15,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'friendRemoved'
    },
    {
      '1': 'friend_request',
      '3': 16,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.FriendRequest',
      '9': 0,
      '10': 'friendRequest'
    },
    {
      '1': 'profile_changed',
      '3': 17,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.Profile',
      '9': 0,
      '10': 'profileChanged'
    },
    {
      '1': 'web_share_changed',
      '3': 18,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.WebShareStatus',
      '9': 0,
      '10': 'webShareChanged'
    },
    {
      '1': 'notice',
      '3': 19,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.AppNotice',
      '9': 0,
      '10': 'notice'
    },
    {
      '1': 'themes_changed',
      '3': 20,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.ThemesChanged',
      '9': 0,
      '10': 'themesChanged'
    },
    {
      '1': 'shared_space_changed',
      '3': 21,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpaceStatus',
      '9': 0,
      '10': 'sharedSpaceChanged'
    },
  ],
  '8': [
    {'1': 'payload'},
  ],
};

/// Descriptor for `Event`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventDescriptor = $convert.base64Decode(
    'CgVFdmVudBI6CgpjbGlwX2FkZGVkGAEgASgLMhkucGFzdGVmZXJyeS52MS5DbGlwUmVjb3JkSA'
    'BSCWNsaXBBZGRlZBI+CgxjbGlwX3VwZGF0ZWQYAiABKAsyGS5wYXN0ZWZlcnJ5LnYxLkNsaXBS'
    'ZWNvcmRIAFILY2xpcFVwZGF0ZWQSIwoMY2xpcF9yZW1vdmVkGAMgASgJSABSC2NsaXBSZW1vdm'
    'VkEj0KCHByb2dyZXNzGAQgASgLMh8ucGFzdGVmZXJyeS52MS5UcmFuc2ZlclByb2dyZXNzSABS'
    'CHByb2dyZXNzEj4KDmRldmljZV9jaGFuZ2VkGAUgASgLMhUucGFzdGVmZXJyeS52MS5EZXZpY2'
    'VIAFINZGV2aWNlQ2hhbmdlZBJTChJwZXJtaXNzaW9uX2NoYW5nZWQYBiABKA4yIi5wYXN0ZWZl'
    'cnJ5LnYxLkNsaXBib2FyZFBlcm1pc3Npb25IAFIRcGVybWlzc2lvbkNoYW5nZWQSPgoOc3RhdH'
    'VzX2NoYW5nZWQYByABKAsyFS5wYXN0ZWZlcnJ5LnYxLlN0YXR1c0gAUg1zdGF0dXNDaGFuZ2Vk'
    'ElIKEWNsaXBib2FyZF93cml0dGVuGAggASgLMiMucGFzdGVmZXJyeS52MS5DbGlwYm9hcmRXcm'
    'l0ZVJlc3VsdEgAUhBjbGlwYm9hcmRXcml0dGVuEj4KDmNvbmZpZ19jaGFuZ2VkGAkgASgLMhUu'
    'cGFzdGVmZXJyeS52MS5Db25maWdIAFINY29uZmlnQ2hhbmdlZBJRChNxdWlja19wYXN0ZV9jaG'
    'FuZ2VkGAogASgLMh8ucGFzdGVmZXJyeS52MS5RdWlja1Bhc3RlU3RhdHVzSABSEXF1aWNrUGFz'
    'dGVDaGFuZ2VkEkQKEHRyYW5zZmVyX2NoYW5nZWQYCyABKAsyFy5wYXN0ZWZlcnJ5LnYxLlRyYW'
    '5zZmVySABSD3RyYW5zZmVyQ2hhbmdlZBIrChB0cmFuc2Zlcl9yZW1vdmVkGAwgASgJSABSD3Ry'
    'YW5zZmVyUmVtb3ZlZBIcCghuYXZpZ2F0ZRgNIAEoCUgAUghuYXZpZ2F0ZRI+Cg5mcmllbmRfY2'
    'hhbmdlZBgOIAEoCzIVLnBhc3RlZmVycnkudjEuRnJpZW5kSABSDWZyaWVuZENoYW5nZWQSJwoO'
    'ZnJpZW5kX3JlbW92ZWQYDyABKAlIAFINZnJpZW5kUmVtb3ZlZBJFCg5mcmllbmRfcmVxdWVzdB'
    'gQIAEoCzIcLnBhc3RlZmVycnkudjEuRnJpZW5kUmVxdWVzdEgAUg1mcmllbmRSZXF1ZXN0EkEK'
    'D3Byb2ZpbGVfY2hhbmdlZBgRIAEoCzIWLnBhc3RlZmVycnkudjEuUHJvZmlsZUgAUg5wcm9maW'
    'xlQ2hhbmdlZBJLChF3ZWJfc2hhcmVfY2hhbmdlZBgSIAEoCzIdLnBhc3RlZmVycnkudjEuV2Vi'
    'U2hhcmVTdGF0dXNIAFIPd2ViU2hhcmVDaGFuZ2VkEjIKBm5vdGljZRgTIAEoCzIYLnBhc3RlZm'
    'VycnkudjEuQXBwTm90aWNlSABSBm5vdGljZRJFCg50aGVtZXNfY2hhbmdlZBgUIAEoCzIcLnBh'
    'c3RlZmVycnkudjEuVGhlbWVzQ2hhbmdlZEgAUg10aGVtZXNDaGFuZ2VkElQKFHNoYXJlZF9zcG'
    'FjZV9jaGFuZ2VkGBUgASgLMiAucGFzdGVmZXJyeS52MS5TaGFyZWRTcGFjZVN0YXR1c0gAUhJz'
    'aGFyZWRTcGFjZUNoYW5nZWRCCQoHcGF5bG9hZA==');

@$core.Deprecated('Use appNoticeDescriptor instead')
const AppNotice$json = {
  '1': 'AppNotice',
  '2': [
    {'1': 'kind', '3': 1, '4': 1, '5': 9, '10': 'kind'},
  ],
};

/// Descriptor for `AppNotice`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appNoticeDescriptor =
    $convert.base64Decode('CglBcHBOb3RpY2USEgoEa2luZBgBIAEoCVIEa2luZA==');

@$core.Deprecated('Use profileDescriptor instead')
const Profile$json = {
  '1': 'Profile',
  '2': [
    {'1': 'display_name', '3': 1, '4': 1, '5': 9, '10': 'displayName'},
    {'1': 'device_id', '3': 2, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'has_avatar', '3': 3, '4': 1, '5': 8, '10': 'hasAvatar'},
    {'1': 'avatar_hash', '3': 4, '4': 1, '5': 12, '10': 'avatarHash'},
  ],
};

/// Descriptor for `Profile`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List profileDescriptor = $convert.base64Decode(
    'CgdQcm9maWxlEiEKDGRpc3BsYXlfbmFtZRgBIAEoCVILZGlzcGxheU5hbWUSGwoJZGV2aWNlX2'
    'lkGAIgASgJUghkZXZpY2VJZBIdCgpoYXNfYXZhdGFyGAMgASgIUgloYXNBdmF0YXISHwoLYXZh'
    'dGFyX2hhc2gYBCABKAxSCmF2YXRhckhhc2g=');

@$core.Deprecated('Use setDisplayNameRequestDescriptor instead')
const SetDisplayNameRequest$json = {
  '1': 'SetDisplayNameRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `SetDisplayNameRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setDisplayNameRequestDescriptor =
    $convert.base64Decode(
        'ChVTZXREaXNwbGF5TmFtZVJlcXVlc3QSEgoEbmFtZRgBIAEoCVIEbmFtZQ==');

@$core.Deprecated('Use setAvatarRequestDescriptor instead')
const SetAvatarRequest$json = {
  '1': 'SetAvatarRequest',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'image', '3': 5, '4': 1, '5': 12, '10': 'image'},
    {'1': 'crop_x', '3': 2, '4': 1, '5': 1, '10': 'cropX'},
    {'1': 'crop_y', '3': 3, '4': 1, '5': 1, '10': 'cropY'},
    {'1': 'crop_size', '3': 4, '4': 1, '5': 1, '10': 'cropSize'},
  ],
};

/// Descriptor for `SetAvatarRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setAvatarRequestDescriptor = $convert.base64Decode(
    'ChBTZXRBdmF0YXJSZXF1ZXN0EhIKBHBhdGgYASABKAlSBHBhdGgSFAoFaW1hZ2UYBSABKAxSBW'
    'ltYWdlEhUKBmNyb3BfeBgCIAEoAVIFY3JvcFgSFQoGY3JvcF95GAMgASgBUgVjcm9wWRIbCglj'
    'cm9wX3NpemUYBCABKAFSCGNyb3BTaXpl');

@$core.Deprecated('Use getAvatarRequestDescriptor instead')
const GetAvatarRequest$json = {
  '1': 'GetAvatarRequest',
  '2': [
    {'1': 'device_id', '3': 1, '4': 1, '5': 9, '10': 'deviceId'},
  ],
};

/// Descriptor for `GetAvatarRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getAvatarRequestDescriptor = $convert.base64Decode(
    'ChBHZXRBdmF0YXJSZXF1ZXN0EhsKCWRldmljZV9pZBgBIAEoCVIIZGV2aWNlSWQ=');

@$core.Deprecated('Use avatarDescriptor instead')
const Avatar$json = {
  '1': 'Avatar',
  '2': [
    {'1': 'jpeg', '3': 1, '4': 1, '5': 12, '10': 'jpeg'},
    {'1': 'avatar_hash', '3': 2, '4': 1, '5': 12, '10': 'avatarHash'},
  ],
};

/// Descriptor for `Avatar`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List avatarDescriptor = $convert.base64Decode(
    'CgZBdmF0YXISEgoEanBlZxgBIAEoDFIEanBlZxIfCgthdmF0YXJfaGFzaBgCIAEoDFIKYXZhdG'
    'FySGFzaA==');

@$core.Deprecated('Use friendRefDescriptor instead')
const FriendRef$json = {
  '1': 'FriendRef',
  '2': [
    {'1': 'device_id', '3': 1, '4': 1, '5': 9, '10': 'deviceId'},
  ],
};

/// Descriptor for `FriendRef`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List friendRefDescriptor = $convert
    .base64Decode('CglGcmllbmRSZWYSGwoJZGV2aWNlX2lkGAEgASgJUghkZXZpY2VJZA==');

@$core.Deprecated('Use setFriendAutoAcceptRequestDescriptor instead')
const SetFriendAutoAcceptRequest$json = {
  '1': 'SetFriendAutoAcceptRequest',
  '2': [
    {'1': 'device_id', '3': 1, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'auto_accept', '3': 2, '4': 1, '5': 8, '10': 'autoAccept'},
  ],
};

/// Descriptor for `SetFriendAutoAcceptRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setFriendAutoAcceptRequestDescriptor =
    $convert.base64Decode(
        'ChpTZXRGcmllbmRBdXRvQWNjZXB0UmVxdWVzdBIbCglkZXZpY2VfaWQYASABKAlSCGRldmljZU'
        'lkEh8KC2F1dG9fYWNjZXB0GAIgASgIUgphdXRvQWNjZXB0');

@$core.Deprecated('Use friendDescriptor instead')
const Friend$json = {
  '1': 'Friend',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'display_name', '3': 2, '4': 1, '5': 9, '10': 'displayName'},
    {'1': 'device_name', '3': 3, '4': 1, '5': 9, '10': 'deviceName'},
    {'1': 'platform', '3': 4, '4': 1, '5': 9, '10': 'platform'},
    {'1': 'online', '3': 5, '4': 1, '5': 8, '10': 'online'},
    {
      '1': 'connection',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.ConnectionKind',
      '10': 'connection'
    },
    {'1': 'lan_reachable', '3': 7, '4': 1, '5': 8, '10': 'lanReachable'},
    {'1': 'features_known', '3': 8, '4': 1, '5': 8, '10': 'featuresKnown'},
    {'1': 'receives_files', '3': 9, '4': 1, '5': 8, '10': 'receivesFiles'},
    {'1': 'receive_disabled', '3': 10, '4': 1, '5': 8, '10': 'receiveDisabled'},
    {'1': 'app_version', '3': 11, '4': 1, '5': 9, '10': 'appVersion'},
    {'1': 'auto_accept', '3': 12, '4': 1, '5': 8, '10': 'autoAccept'},
    {'1': 'added_at_unix', '3': 13, '4': 1, '5': 3, '10': 'addedAtUnix'},
    {
      '1': 'last_activity_unix',
      '3': 14,
      '4': 1,
      '5': 3,
      '10': 'lastActivityUnix'
    },
    {'1': 'reachability', '3': 15, '4': 1, '5': 9, '10': 'reachability'},
    {'1': 'has_avatar', '3': 16, '4': 1, '5': 8, '10': 'hasAvatar'},
    {'1': 'avatar_hash', '3': 17, '4': 1, '5': 12, '10': 'avatarHash'},
    {'1': 'fingerprint', '3': 18, '4': 1, '5': 9, '10': 'fingerprint'},
  ],
};

/// Descriptor for `Friend`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List friendDescriptor = $convert.base64Decode(
    'CgZGcmllbmQSDgoCaWQYASABKAlSAmlkEiEKDGRpc3BsYXlfbmFtZRgCIAEoCVILZGlzcGxheU'
    '5hbWUSHwoLZGV2aWNlX25hbWUYAyABKAlSCmRldmljZU5hbWUSGgoIcGxhdGZvcm0YBCABKAlS'
    'CHBsYXRmb3JtEhYKBm9ubGluZRgFIAEoCFIGb25saW5lEj0KCmNvbm5lY3Rpb24YBiABKA4yHS'
    '5wYXN0ZWZlcnJ5LnYxLkNvbm5lY3Rpb25LaW5kUgpjb25uZWN0aW9uEiMKDWxhbl9yZWFjaGFi'
    'bGUYByABKAhSDGxhblJlYWNoYWJsZRIlCg5mZWF0dXJlc19rbm93bhgIIAEoCFINZmVhdHVyZX'
    'NLbm93bhIlCg5yZWNlaXZlc19maWxlcxgJIAEoCFINcmVjZWl2ZXNGaWxlcxIpChByZWNlaXZl'
    'X2Rpc2FibGVkGAogASgIUg9yZWNlaXZlRGlzYWJsZWQSHwoLYXBwX3ZlcnNpb24YCyABKAlSCm'
    'FwcFZlcnNpb24SHwoLYXV0b19hY2NlcHQYDCABKAhSCmF1dG9BY2NlcHQSIgoNYWRkZWRfYXRf'
    'dW5peBgNIAEoA1ILYWRkZWRBdFVuaXgSLAoSbGFzdF9hY3Rpdml0eV91bml4GA4gASgDUhBsYX'
    'N0QWN0aXZpdHlVbml4EiIKDHJlYWNoYWJpbGl0eRgPIAEoCVIMcmVhY2hhYmlsaXR5Eh0KCmhh'
    'c19hdmF0YXIYECABKAhSCWhhc0F2YXRhchIfCgthdmF0YXJfaGFzaBgRIAEoDFIKYXZhdGFySG'
    'FzaBIgCgtmaW5nZXJwcmludBgSIAEoCVILZmluZ2VycHJpbnQ=');

@$core.Deprecated('Use listFriendsResponseDescriptor instead')
const ListFriendsResponse$json = {
  '1': 'ListFriendsResponse',
  '2': [
    {
      '1': 'friends',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.Friend',
      '10': 'friends'
    },
  ],
};

/// Descriptor for `ListFriendsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listFriendsResponseDescriptor = $convert.base64Decode(
    'ChNMaXN0RnJpZW5kc1Jlc3BvbnNlEi8KB2ZyaWVuZHMYASADKAsyFS5wYXN0ZWZlcnJ5LnYxLk'
    'ZyaWVuZFIHZnJpZW5kcw==');

@$core.Deprecated('Use friendRequestDescriptor instead')
const FriendRequest$json = {
  '1': 'FriendRequest',
  '2': [
    {'1': 'session', '3': 1, '4': 1, '5': 9, '10': 'session'},
    {'1': 'device_id', '3': 2, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'display_name', '3': 3, '4': 1, '5': 9, '10': 'displayName'},
    {'1': 'device_name', '3': 4, '4': 1, '5': 9, '10': 'deviceName'},
    {'1': 'platform', '3': 5, '4': 1, '5': 9, '10': 'platform'},
    {'1': 'fingerprint', '3': 6, '4': 1, '5': 9, '10': 'fingerprint'},
    {'1': 'self_fingerprint', '3': 7, '4': 1, '5': 9, '10': 'selfFingerprint'},
  ],
};

/// Descriptor for `FriendRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List friendRequestDescriptor = $convert.base64Decode(
    'Cg1GcmllbmRSZXF1ZXN0EhgKB3Nlc3Npb24YASABKAlSB3Nlc3Npb24SGwoJZGV2aWNlX2lkGA'
    'IgASgJUghkZXZpY2VJZBIhCgxkaXNwbGF5X25hbWUYAyABKAlSC2Rpc3BsYXlOYW1lEh8KC2Rl'
    'dmljZV9uYW1lGAQgASgJUgpkZXZpY2VOYW1lEhoKCHBsYXRmb3JtGAUgASgJUghwbGF0Zm9ybR'
    'IgCgtmaW5nZXJwcmludBgGIAEoCVILZmluZ2VycHJpbnQSKQoQc2VsZl9maW5nZXJwcmludBgH'
    'IAEoCVIPc2VsZkZpbmdlcnByaW50');

@$core.Deprecated('Use strangerDescriptor instead')
const Stranger$json = {
  '1': 'Stranger',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'display_name', '3': 2, '4': 1, '5': 9, '10': 'displayName'},
    {'1': 'device_name', '3': 3, '4': 1, '5': 9, '10': 'deviceName'},
    {'1': 'platform', '3': 4, '4': 1, '5': 9, '10': 'platform'},
    {'1': 'receives_files', '3': 5, '4': 1, '5': 8, '10': 'receivesFiles'},
  ],
};

/// Descriptor for `Stranger`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List strangerDescriptor = $convert.base64Decode(
    'CghTdHJhbmdlchIOCgJpZBgBIAEoCVICaWQSIQoMZGlzcGxheV9uYW1lGAIgASgJUgtkaXNwbG'
    'F5TmFtZRIfCgtkZXZpY2VfbmFtZRgDIAEoCVIKZGV2aWNlTmFtZRIaCghwbGF0Zm9ybRgEIAEo'
    'CVIIcGxhdGZvcm0SJQoOcmVjZWl2ZXNfZmlsZXMYBSABKAhSDXJlY2VpdmVzRmlsZXM=');

@$core.Deprecated('Use strangersDescriptor instead')
const Strangers$json = {
  '1': 'Strangers',
  '2': [
    {
      '1': 'strangers',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.Stranger',
      '10': 'strangers'
    },
  ],
};

/// Descriptor for `Strangers`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List strangersDescriptor = $convert.base64Decode(
    'CglTdHJhbmdlcnMSNQoJc3RyYW5nZXJzGAEgAygLMhcucGFzdGVmZXJyeS52MS5TdHJhbmdlcl'
    'IJc3RyYW5nZXJz');

@$core.Deprecated('Use pasteFilesResponseDescriptor instead')
const PasteFilesResponse$json = {
  '1': 'PasteFilesResponse',
  '2': [
    {'1': 'paths', '3': 1, '4': 3, '5': 9, '10': 'paths'},
    {'1': 'image', '3': 2, '4': 1, '5': 8, '10': 'image'},
  ],
};

/// Descriptor for `PasteFilesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pasteFilesResponseDescriptor = $convert.base64Decode(
    'ChJQYXN0ZUZpbGVzUmVzcG9uc2USFAoFcGF0aHMYASADKAlSBXBhdGhzEhQKBWltYWdlGAIgAS'
    'gIUgVpbWFnZQ==');

@$core.Deprecated('Use notificationStatusDescriptor instead')
const NotificationStatus$json = {
  '1': 'NotificationStatus',
  '2': [
    {'1': 'supported', '3': 1, '4': 1, '5': 8, '10': 'supported'},
    {
      '1': 'actions_supported',
      '3': 2,
      '4': 1,
      '5': 8,
      '10': 'actionsSupported'
    },
    {'1': 'permission', '3': 3, '4': 1, '5': 9, '10': 'permission'},
  ],
};

/// Descriptor for `NotificationStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List notificationStatusDescriptor = $convert.base64Decode(
    'ChJOb3RpZmljYXRpb25TdGF0dXMSHAoJc3VwcG9ydGVkGAEgASgIUglzdXBwb3J0ZWQSKwoRYW'
    'N0aW9uc19zdXBwb3J0ZWQYAiABKAhSEGFjdGlvbnNTdXBwb3J0ZWQSHgoKcGVybWlzc2lvbhgD'
    'IAEoCVIKcGVybWlzc2lvbg==');

@$core.Deprecated('Use notificationActionDescriptor instead')
const NotificationAction$json = {
  '1': 'NotificationAction',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
    {'1': 'action', '3': 2, '4': 1, '5': 9, '10': 'action'},
  ],
};

/// Descriptor for `NotificationAction`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List notificationActionDescriptor = $convert.base64Decode(
    'ChJOb3RpZmljYXRpb25BY3Rpb24SFwoHY2xpcF9pZBgBIAEoCVIGY2xpcElkEhYKBmFjdGlvbh'
    'gCIAEoCVIGYWN0aW9u');

@$core.Deprecated('Use clipboardWriteResultDescriptor instead')
const ClipboardWriteResult$json = {
  '1': 'ClipboardWriteResult',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
    {
      '1': 'outcome',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.ClipboardWriteOutcome',
      '10': 'outcome'
    },
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `ClipboardWriteResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clipboardWriteResultDescriptor = $convert.base64Decode(
    'ChRDbGlwYm9hcmRXcml0ZVJlc3VsdBIXCgdjbGlwX2lkGAEgASgJUgZjbGlwSWQSPgoHb3V0Y2'
    '9tZRgCIAEoDjIkLnBhc3RlZmVycnkudjEuQ2xpcGJvYXJkV3JpdGVPdXRjb21lUgdvdXRjb21l'
    'EhQKBWVycm9yGAMgASgJUgVlcnJvcg==');

@$core.Deprecated('Use listHistoryRequestDescriptor instead')
const ListHistoryRequest$json = {
  '1': 'ListHistoryRequest',
  '2': [
    {'1': 'limit', '3': 1, '4': 1, '5': 5, '10': 'limit'},
    {'1': 'before_unix', '3': 2, '4': 1, '5': 3, '10': 'beforeUnix'},
    {
      '1': 'kind_filter',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.ClipKind',
      '10': 'kindFilter'
    },
    {'1': 'query', '3': 4, '4': 1, '5': 9, '10': 'query'},
    {'1': 'favorites', '3': 5, '4': 1, '5': 8, '10': 'favorites'},
    {'1': 'links_only', '3': 6, '4': 1, '5': 8, '10': 'linksOnly'},
  ],
};

/// Descriptor for `ListHistoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listHistoryRequestDescriptor = $convert.base64Decode(
    'ChJMaXN0SGlzdG9yeVJlcXVlc3QSFAoFbGltaXQYASABKAVSBWxpbWl0Eh8KC2JlZm9yZV91bm'
    'l4GAIgASgDUgpiZWZvcmVVbml4EjgKC2tpbmRfZmlsdGVyGAMgASgOMhcucGFzdGVmZXJyeS52'
    'MS5DbGlwS2luZFIKa2luZEZpbHRlchIUCgVxdWVyeRgEIAEoCVIFcXVlcnkSHAoJZmF2b3JpdG'
    'VzGAUgASgIUglmYXZvcml0ZXMSHQoKbGlua3Nfb25seRgGIAEoCFIJbGlua3NPbmx5');

@$core.Deprecated('Use listHistoryResponseDescriptor instead')
const ListHistoryResponse$json = {
  '1': 'ListHistoryResponse',
  '2': [
    {
      '1': 'records',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.ClipRecord',
      '10': 'records'
    },
    {'1': 'searched', '3': 2, '4': 1, '5': 8, '10': 'searched'},
  ],
};

/// Descriptor for `ListHistoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listHistoryResponseDescriptor = $convert.base64Decode(
    'ChNMaXN0SGlzdG9yeVJlc3BvbnNlEjMKB3JlY29yZHMYASADKAsyGS5wYXN0ZWZlcnJ5LnYxLk'
    'NsaXBSZWNvcmRSB3JlY29yZHMSGgoIc2VhcmNoZWQYAiABKAhSCHNlYXJjaGVk');

@$core.Deprecated('Use deleteHistoryRequestDescriptor instead')
const DeleteHistoryRequest$json = {
  '1': 'DeleteHistoryRequest',
  '2': [
    {'1': 'ids', '3': 1, '4': 3, '5': 9, '10': 'ids'},
    {'1': 'all', '3': 2, '4': 1, '5': 8, '10': 'all'},
  ],
};

/// Descriptor for `DeleteHistoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteHistoryRequestDescriptor = $convert.base64Decode(
    'ChREZWxldGVIaXN0b3J5UmVxdWVzdBIQCgNpZHMYASADKAlSA2lkcxIQCgNhbGwYAiABKAhSA2'
    'FsbA==');

@$core.Deprecated('Use fetchRequestDescriptor instead')
const FetchRequest$json = {
  '1': 'FetchRequest',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
    {
      '1': 'preserve_clipboard',
      '3': 2,
      '4': 1,
      '5': 8,
      '10': 'preserveClipboard'
    },
  ],
};

/// Descriptor for `FetchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchRequestDescriptor = $convert.base64Decode(
    'CgxGZXRjaFJlcXVlc3QSFwoHY2xpcF9pZBgBIAEoCVIGY2xpcElkEi0KEnByZXNlcnZlX2NsaX'
    'Bib2FyZBgCIAEoCFIRcHJlc2VydmVDbGlwYm9hcmQ=');

@$core.Deprecated('Use applyToClipboardRequestDescriptor instead')
const ApplyToClipboardRequest$json = {
  '1': 'ApplyToClipboardRequest',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
    {'1': 'plain_text', '3': 2, '4': 1, '5': 8, '10': 'plainText'},
  ],
};

/// Descriptor for `ApplyToClipboardRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List applyToClipboardRequestDescriptor =
    $convert.base64Decode(
        'ChdBcHBseVRvQ2xpcGJvYXJkUmVxdWVzdBIXCgdjbGlwX2lkGAEgASgJUgZjbGlwSWQSHQoKcG'
        'xhaW5fdGV4dBgCIAEoCFIJcGxhaW5UZXh0');

@$core.Deprecated('Use setFavoriteRequestDescriptor instead')
const SetFavoriteRequest$json = {
  '1': 'SetFavoriteRequest',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
    {'1': 'favorite', '3': 2, '4': 1, '5': 8, '10': 'favorite'},
  ],
};

/// Descriptor for `SetFavoriteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setFavoriteRequestDescriptor = $convert.base64Decode(
    'ChJTZXRGYXZvcml0ZVJlcXVlc3QSFwoHY2xpcF9pZBgBIAEoCVIGY2xpcElkEhoKCGZhdm9yaX'
    'RlGAIgASgIUghmYXZvcml0ZQ==');

@$core.Deprecated('Use setAliasRequestDescriptor instead')
const SetAliasRequest$json = {
  '1': 'SetAliasRequest',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
    {'1': 'alias', '3': 2, '4': 1, '5': 9, '10': 'alias'},
  ],
};

/// Descriptor for `SetAliasRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setAliasRequestDescriptor = $convert.base64Decode(
    'Cg9TZXRBbGlhc1JlcXVlc3QSFwoHY2xpcF9pZBgBIAEoCVIGY2xpcElkEhQKBWFsaWFzGAIgAS'
    'gJUgVhbGlhcw==');

@$core.Deprecated('Use getClipDetailRequestDescriptor instead')
const GetClipDetailRequest$json = {
  '1': 'GetClipDetailRequest',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
    {'1': 'text_offset', '3': 2, '4': 1, '5': 5, '10': 'textOffset'},
    {'1': 'text_limit', '3': 3, '4': 1, '5': 5, '10': 'textLimit'},
    {'1': 'include_html', '3': 4, '4': 1, '5': 8, '10': 'includeHtml'},
  ],
};

/// Descriptor for `GetClipDetailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getClipDetailRequestDescriptor = $convert.base64Decode(
    'ChRHZXRDbGlwRGV0YWlsUmVxdWVzdBIXCgdjbGlwX2lkGAEgASgJUgZjbGlwSWQSHwoLdGV4dF'
    '9vZmZzZXQYAiABKAVSCnRleHRPZmZzZXQSHQoKdGV4dF9saW1pdBgDIAEoBVIJdGV4dExpbWl0'
    'EiEKDGluY2x1ZGVfaHRtbBgEIAEoCFILaW5jbHVkZUh0bWw=');

@$core.Deprecated('Use imageMetaDescriptor instead')
const ImageMeta$json = {
  '1': 'ImageMeta',
  '2': [
    {'1': 'width', '3': 1, '4': 1, '5': 5, '10': 'width'},
    {'1': 'height', '3': 2, '4': 1, '5': 5, '10': 'height'},
    {'1': 'format', '3': 3, '4': 1, '5': 9, '10': 'format'},
  ],
};

/// Descriptor for `ImageMeta`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List imageMetaDescriptor = $convert.base64Decode(
    'CglJbWFnZU1ldGESFAoFd2lkdGgYASABKAVSBXdpZHRoEhYKBmhlaWdodBgCIAEoBVIGaGVpZ2'
    'h0EhYKBmZvcm1hdBgDIAEoCVIGZm9ybWF0');

@$core.Deprecated('Use localFileEntryDescriptor instead')
const LocalFileEntry$json = {
  '1': 'LocalFileEntry',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'relative_path', '3': 2, '4': 1, '5': 9, '10': 'relativePath'},
    {'1': 'local_path', '3': 3, '4': 1, '5': 9, '10': 'localPath'},
    {'1': 'size', '3': 4, '4': 1, '5': 3, '10': 'size'},
    {'1': 'is_dir', '3': 5, '4': 1, '5': 8, '10': 'isDir'},
    {
      '1': 'preview_kind',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.FilePreviewKind',
      '10': 'previewKind'
    },
    {'1': 'image_index', '3': 7, '4': 1, '5': 5, '10': 'imageIndex'},
    {'1': 'mime_type', '3': 8, '4': 1, '5': 9, '10': 'mimeType'},
  ],
};

/// Descriptor for `LocalFileEntry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List localFileEntryDescriptor = $convert.base64Decode(
    'Cg5Mb2NhbEZpbGVFbnRyeRISCgRuYW1lGAEgASgJUgRuYW1lEiMKDXJlbGF0aXZlX3BhdGgYAi'
    'ABKAlSDHJlbGF0aXZlUGF0aBIdCgpsb2NhbF9wYXRoGAMgASgJUglsb2NhbFBhdGgSEgoEc2l6'
    'ZRgEIAEoA1IEc2l6ZRIVCgZpc19kaXIYBSABKAhSBWlzRGlyEkEKDHByZXZpZXdfa2luZBgGIA'
    'EoDjIeLnBhc3RlZmVycnkudjEuRmlsZVByZXZpZXdLaW5kUgtwcmV2aWV3S2luZBIfCgtpbWFn'
    'ZV9pbmRleBgHIAEoBVIKaW1hZ2VJbmRleBIbCgltaW1lX3R5cGUYCCABKAlSCG1pbWVUeXBl');

@$core.Deprecated('Use clipDetailDescriptor instead')
const ClipDetail$json = {
  '1': 'ClipDetail',
  '2': [
    {'1': 'text', '3': 1, '4': 1, '5': 9, '10': 'text'},
    {'1': 'text_length', '3': 2, '4': 1, '5': 5, '10': 'textLength'},
    {'1': 'source_paths', '3': 3, '4': 3, '5': 9, '10': 'sourcePaths'},
    {'1': 'local_paths', '3': 4, '4': 3, '5': 9, '10': 'localPaths'},
    {'1': 'html', '3': 5, '4': 1, '5': 9, '10': 'html'},
    {'1': 'html_length', '3': 6, '4': 1, '5': 5, '10': 'htmlLength'},
    {'1': 'text_truncated', '3': 7, '4': 1, '5': 8, '10': 'textTruncated'},
    {'1': 'line_count', '3': 8, '4': 1, '5': 5, '10': 'lineCount'},
    {
      '1': 'image_meta',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.ImageMeta',
      '10': 'imageMeta'
    },
    {
      '1': 'files',
      '3': 10,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.LocalFileEntry',
      '10': 'files'
    },
  ],
};

/// Descriptor for `ClipDetail`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clipDetailDescriptor = $convert.base64Decode(
    'CgpDbGlwRGV0YWlsEhIKBHRleHQYASABKAlSBHRleHQSHwoLdGV4dF9sZW5ndGgYAiABKAVSCn'
    'RleHRMZW5ndGgSIQoMc291cmNlX3BhdGhzGAMgAygJUgtzb3VyY2VQYXRocxIfCgtsb2NhbF9w'
    'YXRocxgEIAMoCVIKbG9jYWxQYXRocxISCgRodG1sGAUgASgJUgRodG1sEh8KC2h0bWxfbGVuZ3'
    'RoGAYgASgFUgpodG1sTGVuZ3RoEiUKDnRleHRfdHJ1bmNhdGVkGAcgASgIUg10ZXh0VHJ1bmNh'
    'dGVkEh0KCmxpbmVfY291bnQYCCABKAVSCWxpbmVDb3VudBI3CgppbWFnZV9tZXRhGAkgASgLMh'
    'gucGFzdGVmZXJyeS52MS5JbWFnZU1ldGFSCWltYWdlTWV0YRIzCgVmaWxlcxgKIAMoCzIdLnBh'
    'c3RlZmVycnkudjEuTG9jYWxGaWxlRW50cnlSBWZpbGVz');

@$core.Deprecated('Use previewFileRequestDescriptor instead')
const PreviewFileRequest$json = {
  '1': 'PreviewFileRequest',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '9': 0, '10': 'clipId'},
    {'1': 'transfer_id', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'transferId'},
    {'1': 'shared_space', '3': 6, '4': 1, '5': 8, '9': 0, '10': 'sharedSpace'},
    {'1': 'relative_path', '3': 3, '4': 1, '5': 9, '10': 'relativePath'},
    {'1': 'offset', '3': 4, '4': 1, '5': 3, '10': 'offset'},
    {'1': 'limit', '3': 5, '4': 1, '5': 5, '10': 'limit'},
  ],
  '8': [
    {'1': 'owner'},
  ],
};

/// Descriptor for `PreviewFileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List previewFileRequestDescriptor = $convert.base64Decode(
    'ChJQcmV2aWV3RmlsZVJlcXVlc3QSGQoHY2xpcF9pZBgBIAEoCUgAUgZjbGlwSWQSIQoLdHJhbn'
    'NmZXJfaWQYAiABKAlIAFIKdHJhbnNmZXJJZBIjCgxzaGFyZWRfc3BhY2UYBiABKAhIAFILc2hh'
    'cmVkU3BhY2USIwoNcmVsYXRpdmVfcGF0aBgDIAEoCVIMcmVsYXRpdmVQYXRoEhYKBm9mZnNldB'
    'gEIAEoA1IGb2Zmc2V0EhQKBWxpbWl0GAUgASgFUgVsaW1pdEIHCgVvd25lcg==');

@$core.Deprecated('Use textPreviewDescriptor instead')
const TextPreview$json = {
  '1': 'TextPreview',
  '2': [
    {'1': 'content', '3': 1, '4': 1, '5': 9, '10': 'content'},
    {'1': 'total_bytes', '3': 2, '4': 1, '5': 3, '10': 'totalBytes'},
    {'1': 'next_offset', '3': 3, '4': 1, '5': 3, '10': 'nextOffset'},
    {'1': 'truncated', '3': 4, '4': 1, '5': 8, '10': 'truncated'},
    {'1': 'is_binary', '3': 5, '4': 1, '5': 8, '10': 'isBinary'},
    {'1': 'encoding', '3': 6, '4': 1, '5': 9, '10': 'encoding'},
  ],
};

/// Descriptor for `TextPreview`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List textPreviewDescriptor = $convert.base64Decode(
    'CgtUZXh0UHJldmlldxIYCgdjb250ZW50GAEgASgJUgdjb250ZW50Eh8KC3RvdGFsX2J5dGVzGA'
    'IgASgDUgp0b3RhbEJ5dGVzEh8KC25leHRfb2Zmc2V0GAMgASgDUgpuZXh0T2Zmc2V0EhwKCXRy'
    'dW5jYXRlZBgEIAEoCFIJdHJ1bmNhdGVkEhsKCWlzX2JpbmFyeRgFIAEoCFIIaXNCaW5hcnkSGg'
    'oIZW5jb2RpbmcYBiABKAlSCGVuY29kaW5n');

@$core.Deprecated('Use imageFilePreviewDescriptor instead')
const ImageFilePreview$json = {
  '1': 'ImageFilePreview',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {
      '1': 'meta',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.ImageMeta',
      '10': 'meta'
    },
  ],
};

/// Descriptor for `ImageFilePreview`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List imageFilePreviewDescriptor = $convert.base64Decode(
    'ChBJbWFnZUZpbGVQcmV2aWV3EhIKBHBhdGgYASABKAlSBHBhdGgSLAoEbWV0YRgCIAEoCzIYLn'
    'Bhc3RlZmVycnkudjEuSW1hZ2VNZXRhUgRtZXRh');

@$core.Deprecated('Use dirPreviewDescriptor instead')
const DirPreview$json = {
  '1': 'DirPreview',
  '2': [
    {
      '1': 'entries',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.LocalFileEntry',
      '10': 'entries'
    },
    {'1': 'total_count', '3': 2, '4': 1, '5': 5, '10': 'totalCount'},
    {'1': 'truncated', '3': 3, '4': 1, '5': 8, '10': 'truncated'},
  ],
};

/// Descriptor for `DirPreview`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dirPreviewDescriptor = $convert.base64Decode(
    'CgpEaXJQcmV2aWV3EjcKB2VudHJpZXMYASADKAsyHS5wYXN0ZWZlcnJ5LnYxLkxvY2FsRmlsZU'
    'VudHJ5UgdlbnRyaWVzEh8KC3RvdGFsX2NvdW50GAIgASgFUgp0b3RhbENvdW50EhwKCXRydW5j'
    'YXRlZBgDIAEoCFIJdHJ1bmNhdGVk');

@$core.Deprecated('Use tableRowDescriptor instead')
const TableRow$json = {
  '1': 'TableRow',
  '2': [
    {'1': 'cells', '3': 1, '4': 3, '5': 9, '10': 'cells'},
  ],
};

/// Descriptor for `TableRow`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tableRowDescriptor =
    $convert.base64Decode('CghUYWJsZVJvdxIUCgVjZWxscxgBIAMoCVIFY2VsbHM=');

@$core.Deprecated('Use tableSheetDescriptor instead')
const TableSheet$json = {
  '1': 'TableSheet',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'rows',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.TableRow',
      '10': 'rows'
    },
    {'1': 'total_rows', '3': 3, '4': 1, '5': 5, '10': 'totalRows'},
    {'1': 'total_cols', '3': 4, '4': 1, '5': 5, '10': 'totalCols'},
    {'1': 'truncated', '3': 5, '4': 1, '5': 8, '10': 'truncated'},
  ],
};

/// Descriptor for `TableSheet`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tableSheetDescriptor = $convert.base64Decode(
    'CgpUYWJsZVNoZWV0EhIKBG5hbWUYASABKAlSBG5hbWUSKwoEcm93cxgCIAMoCzIXLnBhc3RlZm'
    'VycnkudjEuVGFibGVSb3dSBHJvd3MSHQoKdG90YWxfcm93cxgDIAEoBVIJdG90YWxSb3dzEh0K'
    'CnRvdGFsX2NvbHMYBCABKAVSCXRvdGFsQ29scxIcCgl0cnVuY2F0ZWQYBSABKAhSCXRydW5jYX'
    'RlZA==');

@$core.Deprecated('Use tablePreviewDescriptor instead')
const TablePreview$json = {
  '1': 'TablePreview',
  '2': [
    {
      '1': 'sheets',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.TableSheet',
      '10': 'sheets'
    },
  ],
};

/// Descriptor for `TablePreview`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tablePreviewDescriptor = $convert.base64Decode(
    'CgxUYWJsZVByZXZpZXcSMQoGc2hlZXRzGAEgAygLMhkucGFzdGVmZXJyeS52MS5UYWJsZVNoZW'
    'V0UgZzaGVldHM=');

@$core.Deprecated('Use documentSectionDescriptor instead')
const DocumentSection$json = {
  '1': 'DocumentSection',
  '2': [
    {'1': 'heading', '3': 1, '4': 1, '5': 9, '10': 'heading'},
    {'1': 'text', '3': 2, '4': 1, '5': 9, '10': 'text'},
    {'1': 'image_paths', '3': 3, '4': 3, '5': 9, '10': 'imagePaths'},
    {'1': 'subtitle', '3': 4, '4': 1, '5': 9, '10': 'subtitle'},
  ],
};

/// Descriptor for `DocumentSection`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List documentSectionDescriptor = $convert.base64Decode(
    'Cg9Eb2N1bWVudFNlY3Rpb24SGAoHaGVhZGluZxgBIAEoCVIHaGVhZGluZxISCgR0ZXh0GAIgAS'
    'gJUgR0ZXh0Eh8KC2ltYWdlX3BhdGhzGAMgAygJUgppbWFnZVBhdGhzEhoKCHN1YnRpdGxlGAQg'
    'ASgJUghzdWJ0aXRsZQ==');

@$core.Deprecated('Use documentPreviewDescriptor instead')
const DocumentPreview$json = {
  '1': 'DocumentPreview',
  '2': [
    {'1': 'format', '3': 1, '4': 1, '5': 9, '10': 'format'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'cover_image_path', '3': 3, '4': 1, '5': 9, '10': 'coverImagePath'},
    {
      '1': 'sections',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.DocumentSection',
      '10': 'sections'
    },
    {'1': 'truncated', '3': 5, '4': 1, '5': 8, '10': 'truncated'},
  ],
};

/// Descriptor for `DocumentPreview`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List documentPreviewDescriptor = $convert.base64Decode(
    'Cg9Eb2N1bWVudFByZXZpZXcSFgoGZm9ybWF0GAEgASgJUgZmb3JtYXQSFAoFdGl0bGUYAiABKA'
    'lSBXRpdGxlEigKEGNvdmVyX2ltYWdlX3BhdGgYAyABKAlSDmNvdmVySW1hZ2VQYXRoEjoKCHNl'
    'Y3Rpb25zGAQgAygLMh4ucGFzdGVmZXJyeS52MS5Eb2N1bWVudFNlY3Rpb25SCHNlY3Rpb25zEh'
    'wKCXRydW5jYXRlZBgFIAEoCFIJdHJ1bmNhdGVk');

@$core.Deprecated('Use previewFileResponseDescriptor instead')
const PreviewFileResponse$json = {
  '1': 'PreviewFileResponse',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'local_path', '3': 2, '4': 1, '5': 9, '10': 'localPath'},
    {'1': 'size', '3': 3, '4': 1, '5': 3, '10': 'size'},
    {'1': 'mime_type', '3': 4, '4': 1, '5': 9, '10': 'mimeType'},
    {
      '1': 'text',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.TextPreview',
      '9': 0,
      '10': 'text'
    },
    {
      '1': 'image',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.ImageFilePreview',
      '9': 0,
      '10': 'image'
    },
    {
      '1': 'dir',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.DirPreview',
      '9': 0,
      '10': 'dir'
    },
    {
      '1': 'table',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.TablePreview',
      '9': 0,
      '10': 'table'
    },
    {
      '1': 'document',
      '3': 14,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.DocumentPreview',
      '9': 0,
      '10': 'document'
    },
  ],
  '8': [
    {'1': 'content'},
  ],
};

/// Descriptor for `PreviewFileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List previewFileResponseDescriptor = $convert.base64Decode(
    'ChNQcmV2aWV3RmlsZVJlc3BvbnNlEhIKBG5hbWUYASABKAlSBG5hbWUSHQoKbG9jYWxfcGF0aB'
    'gCIAEoCVIJbG9jYWxQYXRoEhIKBHNpemUYAyABKANSBHNpemUSGwoJbWltZV90eXBlGAQgASgJ'
    'UghtaW1lVHlwZRIwCgR0ZXh0GAogASgLMhoucGFzdGVmZXJyeS52MS5UZXh0UHJldmlld0gAUg'
    'R0ZXh0EjcKBWltYWdlGAsgASgLMh8ucGFzdGVmZXJyeS52MS5JbWFnZUZpbGVQcmV2aWV3SABS'
    'BWltYWdlEi0KA2RpchgMIAEoCzIZLnBhc3RlZmVycnkudjEuRGlyUHJldmlld0gAUgNkaXISMw'
    'oFdGFibGUYDSABKAsyGy5wYXN0ZWZlcnJ5LnYxLlRhYmxlUHJldmlld0gAUgV0YWJsZRI8Cghk'
    'b2N1bWVudBgOIAEoCzIeLnBhc3RlZmVycnkudjEuRG9jdW1lbnRQcmV2aWV3SABSCGRvY3VtZW'
    '50QgkKB2NvbnRlbnQ=');

@$core.Deprecated('Use quickPasteStatusDescriptor instead')
const QuickPasteStatus$json = {
  '1': 'QuickPasteStatus',
  '2': [
    {'1': 'running', '3': 1, '4': 1, '5': 8, '10': 'running'},
    {'1': 'hotkey_error', '3': 2, '4': 1, '5': 9, '10': 'hotkeyError'},
    {'1': 'hotkey', '3': 3, '4': 1, '5': 9, '10': 'hotkey'},
    {'1': 'paste_available', '3': 4, '4': 1, '5': 8, '10': 'pasteAvailable'},
    {
      '1': 'paste_unavailable_reason',
      '3': 5,
      '4': 1,
      '5': 9,
      '10': 'pasteUnavailableReason'
    },
    {'1': 'hotkey_source', '3': 6, '4': 1, '5': 9, '10': 'hotkeySource'},
    {'1': 'version', '3': 7, '4': 1, '5': 9, '10': 'version'},
  ],
};

/// Descriptor for `QuickPasteStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List quickPasteStatusDescriptor = $convert.base64Decode(
    'ChBRdWlja1Bhc3RlU3RhdHVzEhgKB3J1bm5pbmcYASABKAhSB3J1bm5pbmcSIQoMaG90a2V5X2'
    'Vycm9yGAIgASgJUgtob3RrZXlFcnJvchIWCgZob3RrZXkYAyABKAlSBmhvdGtleRInCg9wYXN0'
    'ZV9hdmFpbGFibGUYBCABKAhSDnBhc3RlQXZhaWxhYmxlEjgKGHBhc3RlX3VuYXZhaWxhYmxlX3'
    'JlYXNvbhgFIAEoCVIWcGFzdGVVbmF2YWlsYWJsZVJlYXNvbhIjCg1ob3RrZXlfc291cmNlGAYg'
    'ASgJUgxob3RrZXlTb3VyY2USGAoHdmVyc2lvbhgHIAEoCVIHdmVyc2lvbg==');

@$core.Deprecated('Use quickPasteCommandDescriptor instead')
const QuickPasteCommand$json = {
  '1': 'QuickPasteCommand',
  '2': [
    {'1': 'command', '3': 1, '4': 1, '5': 9, '10': 'command'},
  ],
};

/// Descriptor for `QuickPasteCommand`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List quickPasteCommandDescriptor = $convert.base64Decode(
    'ChFRdWlja1Bhc3RlQ29tbWFuZBIYCgdjb21tYW5kGAEgASgJUgdjb21tYW5k');

@$core.Deprecated('Use listDevicesResponseDescriptor instead')
const ListDevicesResponse$json = {
  '1': 'ListDevicesResponse',
  '2': [
    {
      '1': 'self',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.Device',
      '10': 'self'
    },
    {
      '1': 'peers',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.Device',
      '10': 'peers'
    },
  ],
};

/// Descriptor for `ListDevicesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDevicesResponseDescriptor = $convert.base64Decode(
    'ChNMaXN0RGV2aWNlc1Jlc3BvbnNlEikKBHNlbGYYASABKAsyFS5wYXN0ZWZlcnJ5LnYxLkRldm'
    'ljZVIEc2VsZhIrCgVwZWVycxgCIAMoCzIVLnBhc3RlZmVycnkudjEuRGV2aWNlUgVwZWVycw==');

@$core.Deprecated('Use createPairingCodeResponseDescriptor instead')
const CreatePairingCodeResponse$json = {
  '1': 'CreatePairingCodeResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
    {'1': 'expires_at_unix', '3': 2, '4': 1, '5': 3, '10': 'expiresAtUnix'},
    {'1': 'lan_addresses', '3': 3, '4': 3, '5': 9, '10': 'lanAddresses'},
  ],
};

/// Descriptor for `CreatePairingCodeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createPairingCodeResponseDescriptor = $convert.base64Decode(
    'ChlDcmVhdGVQYWlyaW5nQ29kZVJlc3BvbnNlEhIKBGNvZGUYASABKAlSBGNvZGUSJgoPZXhwaX'
    'Jlc19hdF91bml4GAIgASgDUg1leHBpcmVzQXRVbml4EiMKDWxhbl9hZGRyZXNzZXMYAyADKAlS'
    'DGxhbkFkZHJlc3Nlcw==');

@$core.Deprecated('Use redeemPairingCodeRequestDescriptor instead')
const RedeemPairingCodeRequest$json = {
  '1': 'RedeemPairingCodeRequest',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
    {'1': 'address', '3': 2, '4': 1, '5': 9, '10': 'address'},
  ],
};

/// Descriptor for `RedeemPairingCodeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List redeemPairingCodeRequestDescriptor =
    $convert.base64Decode(
        'ChhSZWRlZW1QYWlyaW5nQ29kZVJlcXVlc3QSEgoEY29kZRgBIAEoCVIEY29kZRIYCgdhZGRyZX'
        'NzGAIgASgJUgdhZGRyZXNz');

@$core.Deprecated('Use redeemPairingCodeResponseDescriptor instead')
const RedeemPairingCodeResponse$json = {
  '1': 'RedeemPairingCodeResponse',
  '2': [
    {
      '1': 'peer',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.Device',
      '10': 'peer'
    },
    {'1': 'pairing_session', '3': 2, '4': 1, '5': 9, '10': 'pairingSession'},
  ],
};

/// Descriptor for `RedeemPairingCodeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List redeemPairingCodeResponseDescriptor = $convert.base64Decode(
    'ChlSZWRlZW1QYWlyaW5nQ29kZVJlc3BvbnNlEikKBHBlZXIYASABKAsyFS5wYXN0ZWZlcnJ5Ln'
    'YxLkRldmljZVIEcGVlchInCg9wYWlyaW5nX3Nlc3Npb24YAiABKAlSDnBhaXJpbmdTZXNzaW9u');

@$core.Deprecated('Use confirmPairingRequestDescriptor instead')
const ConfirmPairingRequest$json = {
  '1': 'ConfirmPairingRequest',
  '2': [
    {'1': 'pairing_session', '3': 1, '4': 1, '5': 9, '10': 'pairingSession'},
    {'1': 'accept', '3': 2, '4': 1, '5': 8, '10': 'accept'},
  ],
};

/// Descriptor for `ConfirmPairingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmPairingRequestDescriptor = $convert.base64Decode(
    'ChVDb25maXJtUGFpcmluZ1JlcXVlc3QSJwoPcGFpcmluZ19zZXNzaW9uGAEgASgJUg5wYWlyaW'
    '5nU2Vzc2lvbhIWCgZhY2NlcHQYAiABKAhSBmFjY2VwdA==');

@$core.Deprecated('Use nearbyDeviceDescriptor instead')
const NearbyDevice$json = {
  '1': 'NearbyDevice',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'platform', '3': 3, '4': 1, '5': 9, '10': 'platform'},
    {'1': 'paired', '3': 4, '4': 1, '5': 8, '10': 'paired'},
  ],
};

/// Descriptor for `NearbyDevice`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List nearbyDeviceDescriptor = $convert.base64Decode(
    'CgxOZWFyYnlEZXZpY2USDgoCaWQYASABKAlSAmlkEhIKBG5hbWUYAiABKAlSBG5hbWUSGgoIcG'
    'xhdGZvcm0YAyABKAlSCHBsYXRmb3JtEhYKBnBhaXJlZBgEIAEoCFIGcGFpcmVk');

@$core.Deprecated('Use nearbyDevicesDescriptor instead')
const NearbyDevices$json = {
  '1': 'NearbyDevices',
  '2': [
    {
      '1': 'devices',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.NearbyDevice',
      '10': 'devices'
    },
  ],
};

/// Descriptor for `NearbyDevices`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List nearbyDevicesDescriptor = $convert.base64Decode(
    'Cg1OZWFyYnlEZXZpY2VzEjUKB2RldmljZXMYASADKAsyGy5wYXN0ZWZlcnJ5LnYxLk5lYXJieU'
    'RldmljZVIHZGV2aWNlcw==');

@$core.Deprecated('Use pairNearbyRequestDescriptor instead')
const PairNearbyRequest$json = {
  '1': 'PairNearbyRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `PairNearbyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pairNearbyRequestDescriptor =
    $convert.base64Decode('ChFQYWlyTmVhcmJ5UmVxdWVzdBIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use unpairRequestDescriptor instead')
const UnpairRequest$json = {
  '1': 'UnpairRequest',
  '2': [
    {'1': 'device_id', '3': 1, '4': 1, '5': 9, '10': 'deviceId'},
  ],
};

/// Descriptor for `UnpairRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unpairRequestDescriptor = $convert.base64Decode(
    'Cg1VbnBhaXJSZXF1ZXN0EhsKCWRldmljZV9pZBgBIAEoCVIIZGV2aWNlSWQ=');

@$core.Deprecated('Use reconnectRequestDescriptor instead')
const ReconnectRequest$json = {
  '1': 'ReconnectRequest',
  '2': [
    {'1': 'device_id', '3': 1, '4': 1, '5': 9, '10': 'deviceId'},
  ],
};

/// Descriptor for `ReconnectRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reconnectRequestDescriptor = $convert.base64Decode(
    'ChBSZWNvbm5lY3RSZXF1ZXN0EhsKCWRldmljZV9pZBgBIAEoCVIIZGV2aWNlSWQ=');

@$core.Deprecated('Use reconnectResponseDescriptor instead')
const ReconnectResponse$json = {
  '1': 'ReconnectResponse',
  '2': [
    {
      '1': 'kind',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.ConnectionKind',
      '10': 'kind'
    },
  ],
};

/// Descriptor for `ReconnectResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reconnectResponseDescriptor = $convert.base64Decode(
    'ChFSZWNvbm5lY3RSZXNwb25zZRIxCgRraW5kGAEgASgOMh0ucGFzdGVmZXJyeS52MS5Db25uZW'
    'N0aW9uS2luZFIEa2luZA==');

@$core.Deprecated('Use setDeviceAddressRequestDescriptor instead')
const SetDeviceAddressRequest$json = {
  '1': 'SetDeviceAddressRequest',
  '2': [
    {'1': 'device_id', '3': 1, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'address', '3': 2, '4': 1, '5': 9, '10': 'address'},
  ],
};

/// Descriptor for `SetDeviceAddressRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setDeviceAddressRequestDescriptor =
    $convert.base64Decode(
        'ChdTZXREZXZpY2VBZGRyZXNzUmVxdWVzdBIbCglkZXZpY2VfaWQYASABKAlSCGRldmljZUlkEh'
        'gKB2FkZHJlc3MYAiABKAlSB2FkZHJlc3M=');

@$core.Deprecated('Use configDescriptor instead')
const Config$json = {
  '1': 'Config',
  '2': [
    {
      '1': 'auto_sync_threshold_bytes',
      '3': 1,
      '4': 1,
      '5': 3,
      '10': 'autoSyncThresholdBytes'
    },
    {
      '1': 'history_ttl_seconds',
      '3': 2,
      '4': 1,
      '5': 3,
      '10': 'historyTtlSeconds'
    },
    {'1': 'cache_ttl_seconds', '3': 3, '4': 1, '5': 3, '10': 'cacheTtlSeconds'},
    {'1': 'sync_text', '3': 4, '4': 1, '5': 8, '10': 'syncText'},
    {'1': 'sync_html', '3': 5, '4': 1, '5': 8, '10': 'syncHtml'},
    {'1': 'sync_image', '3': 6, '4': 1, '5': 8, '10': 'syncImage'},
    {'1': 'sync_file', '3': 7, '4': 1, '5': 8, '10': 'syncFile'},
    {
      '1': 'auto_apply_to_clipboard',
      '3': 8,
      '4': 1,
      '5': 8,
      '10': 'autoApplyToClipboard'
    },
    {'1': 'launch_at_login', '3': 9, '4': 1, '5': 8, '10': 'launchAtLogin'},
    {'1': 'device_name', '3': 10, '4': 1, '5': 9, '10': 'deviceName'},
    {'1': 'signaling_url', '3': 11, '4': 1, '5': 9, '10': 'signalingUrl'},
    {'1': 'only_own_stun', '3': 12, '4': 1, '5': 8, '10': 'onlyOwnStun'},
    {'1': 'language', '3': 13, '4': 1, '5': 9, '10': 'language'},
    {'1': 'lan_disabled', '3': 14, '4': 1, '5': 8, '10': 'lanDisabled'},
    {
      '1': 'service_mode',
      '3': 15,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.ServiceMode',
      '10': 'serviceMode'
    },
    {
      '1': 'custom_signaling_url',
      '3': 16,
      '4': 1,
      '5': 9,
      '10': 'customSignalingUrl'
    },
    {
      '1': 'official_notice_ack',
      '3': 17,
      '4': 1,
      '5': 9,
      '10': 'officialNoticeAck'
    },
    {
      '1': 'update_check_disabled',
      '3': 18,
      '4': 1,
      '5': 8,
      '10': 'updateCheckDisabled'
    },
    {
      '1': 'update_skip_version',
      '3': 19,
      '4': 1,
      '5': 9,
      '10': 'updateSkipVersion'
    },
    {
      '1': 'quick_paste_disabled',
      '3': 20,
      '4': 1,
      '5': 8,
      '10': 'quickPasteDisabled'
    },
    {
      '1': 'quick_paste_hotkey',
      '3': 21,
      '4': 1,
      '5': 9,
      '10': 'quickPasteHotkey'
    },
    {
      '1': 'quick_paste_copy_only',
      '3': 22,
      '4': 1,
      '5': 8,
      '10': 'quickPasteCopyOnly'
    },
    {'1': 'receive_dir', '3': 23, '4': 1, '5': 9, '10': 'receiveDir'},
    {'1': 'receive_disabled', '3': 24, '4': 1, '5': 8, '10': 'receiveDisabled'},
    {
      '1': 'receive_notify_disabled',
      '3': 25,
      '4': 1,
      '5': 8,
      '10': 'receiveNotifyDisabled'
    },
    {
      '1': 'send_layout_stacked',
      '3': 26,
      '4': 1,
      '5': 8,
      '10': 'sendLayoutStacked'
    },
    {
      '1': 'realtime_sync_disabled',
      '3': 27,
      '4': 1,
      '5': 8,
      '10': 'realtimeSyncDisabled'
    },
    {'1': 'sync_backlog', '3': 28, '4': 1, '5': 8, '10': 'syncBacklog'},
    {
      '1': 'sync_disabled_peers',
      '3': 29,
      '4': 3,
      '5': 9,
      '10': 'syncDisabledPeers'
    },
    {'1': 'receive_from', '3': 30, '4': 1, '5': 9, '10': 'receiveFrom'},
    {
      '1': 'everyone_until_unix',
      '3': 31,
      '4': 1,
      '5': 3,
      '10': 'everyoneUntilUnix'
    },
    {'1': 'display_name', '3': 32, '4': 1, '5': 9, '10': 'displayName'},
    {
      '1': 'quick_paste_index_modifier',
      '3': 33,
      '4': 1,
      '5': 9,
      '10': 'quickPasteIndexModifier'
    },
    {
      '1': 'sent_retention_days',
      '3': 34,
      '4': 1,
      '5': 5,
      '10': 'sentRetentionDays'
    },
    {'1': 'theme_id', '3': 35, '4': 1, '5': 9, '10': 'themeId'},
    {
      '1': 'theme_mode',
      '3': 36,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.ThemeMode',
      '10': 'themeMode'
    },
    {'1': 'theme_scanlines', '3': 37, '4': 1, '5': 8, '10': 'themeScanlines'},
    {'1': 'ui_scale_percent', '3': 38, '4': 1, '5': 5, '10': 'uiScalePercent'},
    {
      '1': 'keep_history_forever',
      '3': 39,
      '4': 1,
      '5': 8,
      '9': 0,
      '10': 'keepHistoryForever',
      '17': true
    },
    {
      '1': 'shared_space_enabled',
      '3': 40,
      '4': 1,
      '5': 8,
      '9': 1,
      '10': 'sharedSpaceEnabled',
      '17': true
    },
    {'1': 'shared_space_dir', '3': 41, '4': 1, '5': 9, '10': 'sharedSpaceDir'},
    {
      '1': 'shared_space_sync_mode',
      '3': 42,
      '4': 1,
      '5': 9,
      '10': 'sharedSpaceSyncMode'
    },
    {
      '1': 'shared_space_sync_interval_minutes',
      '3': 43,
      '4': 1,
      '5': 5,
      '10': 'sharedSpaceSyncIntervalMinutes'
    },
    {
      '1': 'shared_space_excluded_peers',
      '3': 44,
      '4': 3,
      '5': 9,
      '10': 'sharedSpaceExcludedPeers'
    },
    {
      '1': 'shared_space_trash_retention_days',
      '3': 45,
      '4': 1,
      '5': 5,
      '10': 'sharedSpaceTrashRetentionDays'
    },
    {
      '1': 'shared_space_trash_max_bytes',
      '3': 46,
      '4': 1,
      '5': 3,
      '10': 'sharedSpaceTrashMaxBytes'
    },
    {
      '1': 'shared_space_max_file_bytes',
      '3': 47,
      '4': 1,
      '5': 3,
      '10': 'sharedSpaceMaxFileBytes'
    },
    {
      '1': 'shared_space_max_files',
      '3': 48,
      '4': 1,
      '5': 5,
      '10': 'sharedSpaceMaxFiles'
    },
    {'1': 'update_channel', '3': 50, '4': 1, '5': 9, '10': 'updateChannel'},
  ],
  '8': [
    {'1': '_keep_history_forever'},
    {'1': '_shared_space_enabled'},
  ],
};

/// Descriptor for `Config`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List configDescriptor = $convert.base64Decode(
    'CgZDb25maWcSOQoZYXV0b19zeW5jX3RocmVzaG9sZF9ieXRlcxgBIAEoA1IWYXV0b1N5bmNUaH'
    'Jlc2hvbGRCeXRlcxIuChNoaXN0b3J5X3R0bF9zZWNvbmRzGAIgASgDUhFoaXN0b3J5VHRsU2Vj'
    'b25kcxIqChFjYWNoZV90dGxfc2Vjb25kcxgDIAEoA1IPY2FjaGVUdGxTZWNvbmRzEhsKCXN5bm'
    'NfdGV4dBgEIAEoCFIIc3luY1RleHQSGwoJc3luY19odG1sGAUgASgIUghzeW5jSHRtbBIdCgpz'
    'eW5jX2ltYWdlGAYgASgIUglzeW5jSW1hZ2USGwoJc3luY19maWxlGAcgASgIUghzeW5jRmlsZR'
    'I1ChdhdXRvX2FwcGx5X3RvX2NsaXBib2FyZBgIIAEoCFIUYXV0b0FwcGx5VG9DbGlwYm9hcmQS'
    'JgoPbGF1bmNoX2F0X2xvZ2luGAkgASgIUg1sYXVuY2hBdExvZ2luEh8KC2RldmljZV9uYW1lGA'
    'ogASgJUgpkZXZpY2VOYW1lEiMKDXNpZ25hbGluZ191cmwYCyABKAlSDHNpZ25hbGluZ1VybBIi'
    'Cg1vbmx5X293bl9zdHVuGAwgASgIUgtvbmx5T3duU3R1bhIaCghsYW5ndWFnZRgNIAEoCVIIbG'
    'FuZ3VhZ2USIQoMbGFuX2Rpc2FibGVkGA4gASgIUgtsYW5EaXNhYmxlZBI9CgxzZXJ2aWNlX21v'
    'ZGUYDyABKA4yGi5wYXN0ZWZlcnJ5LnYxLlNlcnZpY2VNb2RlUgtzZXJ2aWNlTW9kZRIwChRjdX'
    'N0b21fc2lnbmFsaW5nX3VybBgQIAEoCVISY3VzdG9tU2lnbmFsaW5nVXJsEi4KE29mZmljaWFs'
    'X25vdGljZV9hY2sYESABKAlSEW9mZmljaWFsTm90aWNlQWNrEjIKFXVwZGF0ZV9jaGVja19kaX'
    'NhYmxlZBgSIAEoCFITdXBkYXRlQ2hlY2tEaXNhYmxlZBIuChN1cGRhdGVfc2tpcF92ZXJzaW9u'
    'GBMgASgJUhF1cGRhdGVTa2lwVmVyc2lvbhIwChRxdWlja19wYXN0ZV9kaXNhYmxlZBgUIAEoCF'
    'IScXVpY2tQYXN0ZURpc2FibGVkEiwKEnF1aWNrX3Bhc3RlX2hvdGtleRgVIAEoCVIQcXVpY2tQ'
    'YXN0ZUhvdGtleRIxChVxdWlja19wYXN0ZV9jb3B5X29ubHkYFiABKAhSEnF1aWNrUGFzdGVDb3'
    'B5T25seRIfCgtyZWNlaXZlX2RpchgXIAEoCVIKcmVjZWl2ZURpchIpChByZWNlaXZlX2Rpc2Fi'
    'bGVkGBggASgIUg9yZWNlaXZlRGlzYWJsZWQSNgoXcmVjZWl2ZV9ub3RpZnlfZGlzYWJsZWQYGS'
    'ABKAhSFXJlY2VpdmVOb3RpZnlEaXNhYmxlZBIuChNzZW5kX2xheW91dF9zdGFja2VkGBogASgI'
    'UhFzZW5kTGF5b3V0U3RhY2tlZBI0ChZyZWFsdGltZV9zeW5jX2Rpc2FibGVkGBsgASgIUhRyZW'
    'FsdGltZVN5bmNEaXNhYmxlZBIhCgxzeW5jX2JhY2tsb2cYHCABKAhSC3N5bmNCYWNrbG9nEi4K'
    'E3N5bmNfZGlzYWJsZWRfcGVlcnMYHSADKAlSEXN5bmNEaXNhYmxlZFBlZXJzEiEKDHJlY2Vpdm'
    'VfZnJvbRgeIAEoCVILcmVjZWl2ZUZyb20SLgoTZXZlcnlvbmVfdW50aWxfdW5peBgfIAEoA1IR'
    'ZXZlcnlvbmVVbnRpbFVuaXgSIQoMZGlzcGxheV9uYW1lGCAgASgJUgtkaXNwbGF5TmFtZRI7Ch'
    'pxdWlja19wYXN0ZV9pbmRleF9tb2RpZmllchghIAEoCVIXcXVpY2tQYXN0ZUluZGV4TW9kaWZp'
    'ZXISLgoTc2VudF9yZXRlbnRpb25fZGF5cxgiIAEoBVIRc2VudFJldGVudGlvbkRheXMSGQoIdG'
    'hlbWVfaWQYIyABKAlSB3RoZW1lSWQSNwoKdGhlbWVfbW9kZRgkIAEoDjIYLnBhc3RlZmVycnku'
    'djEuVGhlbWVNb2RlUgl0aGVtZU1vZGUSJwoPdGhlbWVfc2NhbmxpbmVzGCUgASgIUg50aGVtZV'
    'NjYW5saW5lcxIoChB1aV9zY2FsZV9wZXJjZW50GCYgASgFUg51aVNjYWxlUGVyY2VudBI1ChRr'
    'ZWVwX2hpc3RvcnlfZm9yZXZlchgnIAEoCEgAUhJrZWVwSGlzdG9yeUZvcmV2ZXKIAQESNQoUc2'
    'hhcmVkX3NwYWNlX2VuYWJsZWQYKCABKAhIAVISc2hhcmVkU3BhY2VFbmFibGVkiAEBEigKEHNo'
    'YXJlZF9zcGFjZV9kaXIYKSABKAlSDnNoYXJlZFNwYWNlRGlyEjMKFnNoYXJlZF9zcGFjZV9zeW'
    '5jX21vZGUYKiABKAlSE3NoYXJlZFNwYWNlU3luY01vZGUSSgoic2hhcmVkX3NwYWNlX3N5bmNf'
    'aW50ZXJ2YWxfbWludXRlcxgrIAEoBVIec2hhcmVkU3BhY2VTeW5jSW50ZXJ2YWxNaW51dGVzEj'
    '0KG3NoYXJlZF9zcGFjZV9leGNsdWRlZF9wZWVycxgsIAMoCVIYc2hhcmVkU3BhY2VFeGNsdWRl'
    'ZFBlZXJzEkgKIXNoYXJlZF9zcGFjZV90cmFzaF9yZXRlbnRpb25fZGF5cxgtIAEoBVIdc2hhcm'
    'VkU3BhY2VUcmFzaFJldGVudGlvbkRheXMSPgocc2hhcmVkX3NwYWNlX3RyYXNoX21heF9ieXRl'
    'cxguIAEoA1IYc2hhcmVkU3BhY2VUcmFzaE1heEJ5dGVzEjwKG3NoYXJlZF9zcGFjZV9tYXhfZm'
    'lsZV9ieXRlcxgvIAEoA1IXc2hhcmVkU3BhY2VNYXhGaWxlQnl0ZXMSMwoWc2hhcmVkX3NwYWNl'
    'X21heF9maWxlcxgwIAEoBVITc2hhcmVkU3BhY2VNYXhGaWxlcxIlCg51cGRhdGVfY2hhbm5lbB'
    'gyIAEoCVINdXBkYXRlQ2hhbm5lbEIXChVfa2VlcF9oaXN0b3J5X2ZvcmV2ZXJCFwoVX3NoYXJl'
    'ZF9zcGFjZV9lbmFibGVk');

@$core.Deprecated('Use officialUsageDescriptor instead')
const OfficialUsage$json = {
  '1': 'OfficialUsage',
  '2': [
    {'1': 'available', '3': 1, '4': 1, '5': 8, '10': 'available'},
    {'1': 'day', '3': 2, '4': 1, '5': 9, '10': 'day'},
    {'1': 'quota_group', '3': 3, '4': 1, '5': 9, '10': 'quotaGroup'},
    {'1': 'upload_bytes', '3': 4, '4': 1, '5': 3, '10': 'uploadBytes'},
    {'1': 'download_bytes', '3': 5, '4': 1, '5': 3, '10': 'downloadBytes'},
    {'1': 'limit_bytes', '3': 6, '4': 1, '5': 3, '10': 'limitBytes'},
    {'1': 'remaining_bytes', '3': 7, '4': 1, '5': 3, '10': 'remainingBytes'},
    {'1': 'reset_at_unix', '3': 8, '4': 1, '5': 3, '10': 'resetAtUnix'},
    {'1': 'updated_at_unix', '3': 9, '4': 1, '5': 3, '10': 'updatedAtUnix'},
    {'1': 'reason', '3': 10, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `OfficialUsage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List officialUsageDescriptor = $convert.base64Decode(
    'Cg1PZmZpY2lhbFVzYWdlEhwKCWF2YWlsYWJsZRgBIAEoCFIJYXZhaWxhYmxlEhAKA2RheRgCIA'
    'EoCVIDZGF5Eh8KC3F1b3RhX2dyb3VwGAMgASgJUgpxdW90YUdyb3VwEiEKDHVwbG9hZF9ieXRl'
    'cxgEIAEoA1ILdXBsb2FkQnl0ZXMSJQoOZG93bmxvYWRfYnl0ZXMYBSABKANSDWRvd25sb2FkQn'
    'l0ZXMSHwoLbGltaXRfYnl0ZXMYBiABKANSCmxpbWl0Qnl0ZXMSJwoPcmVtYWluaW5nX2J5dGVz'
    'GAcgASgDUg5yZW1haW5pbmdCeXRlcxIiCg1yZXNldF9hdF91bml4GAggASgDUgtyZXNldEF0VW'
    '5peBImCg91cGRhdGVkX2F0X3VuaXgYCSABKANSDXVwZGF0ZWRBdFVuaXgSFgoGcmVhc29uGAog'
    'ASgJUgZyZWFzb24=');

@$core.Deprecated('Use networkInfoDescriptor instead')
const NetworkInfo$json = {
  '1': 'NetworkInfo',
  '2': [
    {'1': 'local_port', '3': 1, '4': 1, '5': 5, '10': 'localPort'},
    {
      '1': 'egresses',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.NetworkEgress',
      '10': 'egresses'
    },
    {'1': 'probed', '3': 3, '4': 1, '5': 5, '10': 'probed'},
    {'1': 'answered', '3': 4, '4': 1, '5': 5, '10': 'answered'},
    {'1': 'probed_at_unix', '3': 5, '4': 1, '5': 3, '10': 'probedAtUnix'},
    {
      '1': 'lan',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.LanInfo',
      '10': 'lan'
    },
  ],
};

/// Descriptor for `NetworkInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List networkInfoDescriptor = $convert.base64Decode(
    'CgtOZXR3b3JrSW5mbxIdCgpsb2NhbF9wb3J0GAEgASgFUglsb2NhbFBvcnQSOAoIZWdyZXNzZX'
    'MYAiADKAsyHC5wYXN0ZWZlcnJ5LnYxLk5ldHdvcmtFZ3Jlc3NSCGVncmVzc2VzEhYKBnByb2Jl'
    'ZBgDIAEoBVIGcHJvYmVkEhoKCGFuc3dlcmVkGAQgASgFUghhbnN3ZXJlZBIkCg5wcm9iZWRfYX'
    'RfdW5peBgFIAEoA1IMcHJvYmVkQXRVbml4EigKA2xhbhgGIAEoCzIWLnBhc3RlZmVycnkudjEu'
    'TGFuSW5mb1IDbGFu');

@$core.Deprecated('Use lanInfoDescriptor instead')
const LanInfo$json = {
  '1': 'LanInfo',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
    {'1': 'port', '3': 2, '4': 1, '5': 5, '10': 'port'},
    {'1': 'local_addresses', '3': 3, '4': 3, '5': 9, '10': 'localAddresses'},
    {'1': 'discovered', '3': 4, '4': 1, '5': 5, '10': 'discovered'},
    {
      '1': 'peers',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.LanPeer',
      '10': 'peers'
    },
    {'1': 'blocked', '3': 6, '4': 1, '5': 8, '10': 'blocked'},
  ],
};

/// Descriptor for `LanInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lanInfoDescriptor = $convert.base64Decode(
    'CgdMYW5JbmZvEhgKB2VuYWJsZWQYASABKAhSB2VuYWJsZWQSEgoEcG9ydBgCIAEoBVIEcG9ydB'
    'InCg9sb2NhbF9hZGRyZXNzZXMYAyADKAlSDmxvY2FsQWRkcmVzc2VzEh4KCmRpc2NvdmVyZWQY'
    'BCABKAVSCmRpc2NvdmVyZWQSLAoFcGVlcnMYBSADKAsyFi5wYXN0ZWZlcnJ5LnYxLkxhblBlZX'
    'JSBXBlZXJzEhgKB2Jsb2NrZWQYBiABKAhSB2Jsb2NrZWQ=');

@$core.Deprecated('Use lanPeerDescriptor instead')
const LanPeer$json = {
  '1': 'LanPeer',
  '2': [
    {'1': 'device_id', '3': 1, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'device_name', '3': 2, '4': 1, '5': 9, '10': 'deviceName'},
    {'1': 'reachable', '3': 3, '4': 1, '5': 8, '10': 'reachable'},
    {'1': 'address', '3': 4, '4': 1, '5': 9, '10': 'address'},
    {'1': 'known_addresses', '3': 5, '4': 3, '5': 9, '10': 'knownAddresses'},
    {'1': 'last_seen_unix', '3': 6, '4': 1, '5': 3, '10': 'lastSeenUnix'},
  ],
};

/// Descriptor for `LanPeer`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lanPeerDescriptor = $convert.base64Decode(
    'CgdMYW5QZWVyEhsKCWRldmljZV9pZBgBIAEoCVIIZGV2aWNlSWQSHwoLZGV2aWNlX25hbWUYAi'
    'ABKAlSCmRldmljZU5hbWUSHAoJcmVhY2hhYmxlGAMgASgIUglyZWFjaGFibGUSGAoHYWRkcmVz'
    'cxgEIAEoCVIHYWRkcmVzcxInCg9rbm93bl9hZGRyZXNzZXMYBSADKAlSDmtub3duQWRkcmVzc2'
    'VzEiQKDmxhc3Rfc2Vlbl91bml4GAYgASgDUgxsYXN0U2VlblVuaXg=');

@$core.Deprecated('Use networkEgressDescriptor instead')
const NetworkEgress$json = {
  '1': 'NetworkEgress',
  '2': [
    {'1': 'address', '3': 1, '4': 1, '5': 9, '10': 'address'},
    {'1': 'port_preserved', '3': 2, '4': 1, '5': 8, '10': 'portPreserved'},
    {'1': 'guessed', '3': 3, '4': 1, '5': 8, '10': 'guessed'},
    {'1': 'via', '3': 4, '4': 3, '5': 9, '10': 'via'},
  ],
};

/// Descriptor for `NetworkEgress`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List networkEgressDescriptor = $convert.base64Decode(
    'Cg1OZXR3b3JrRWdyZXNzEhgKB2FkZHJlc3MYASABKAlSB2FkZHJlc3MSJQoOcG9ydF9wcmVzZX'
    'J2ZWQYAiABKAhSDXBvcnRQcmVzZXJ2ZWQSGAoHZ3Vlc3NlZBgDIAEoCFIHZ3Vlc3NlZBIQCgN2'
    'aWEYBCADKAlSA3ZpYQ==');

@$core.Deprecated('Use statusDescriptor instead')
const Status$json = {
  '1': 'Status',
  '2': [
    {'1': 'device_id', '3': 1, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'device_name', '3': 2, '4': 1, '5': 9, '10': 'deviceName'},
    {
      '1': 'signaling_connected',
      '3': 3,
      '4': 1,
      '5': 8,
      '10': 'signalingConnected'
    },
    {
      '1': 'clipboard_permission',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.ClipboardPermission',
      '10': 'clipboardPermission'
    },
    {'1': 'cache_bytes_used', '3': 5, '4': 1, '5': 3, '10': 'cacheBytesUsed'},
    {'1': 'peers_online', '3': 6, '4': 1, '5': 5, '10': 'peersOnline'},
    {'1': 'version', '3': 7, '4': 1, '5': 9, '10': 'version'},
    {
      '1': 'server_configured',
      '3': 8,
      '4': 1,
      '5': 8,
      '10': 'serverConfigured'
    },
    {'1': 'lan_enabled', '3': 9, '4': 1, '5': 8, '10': 'lanEnabled'},
    {'1': 'lan_blocked', '3': 10, '4': 1, '5': 8, '10': 'lanBlocked'},
    {
      '1': 'verbose_log_until_unix',
      '3': 11,
      '4': 1,
      '5': 3,
      '10': 'verboseLogUntilUnix'
    },
    {
      '1': 'official_usage',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.OfficialUsage',
      '10': 'officialUsage'
    },
    {'1': 'update_available', '3': 13, '4': 1, '5': 9, '10': 'updateAvailable'},
    {
      '1': 'last_update',
      '3': 14,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.UpdateResult',
      '10': 'lastUpdate'
    },
  ],
};

/// Descriptor for `Status`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List statusDescriptor = $convert.base64Decode(
    'CgZTdGF0dXMSGwoJZGV2aWNlX2lkGAEgASgJUghkZXZpY2VJZBIfCgtkZXZpY2VfbmFtZRgCIA'
    'EoCVIKZGV2aWNlTmFtZRIvChNzaWduYWxpbmdfY29ubmVjdGVkGAMgASgIUhJzaWduYWxpbmdD'
    'b25uZWN0ZWQSVQoUY2xpcGJvYXJkX3Blcm1pc3Npb24YBCABKA4yIi5wYXN0ZWZlcnJ5LnYxLk'
    'NsaXBib2FyZFBlcm1pc3Npb25SE2NsaXBib2FyZFBlcm1pc3Npb24SKAoQY2FjaGVfYnl0ZXNf'
    'dXNlZBgFIAEoA1IOY2FjaGVCeXRlc1VzZWQSIQoMcGVlcnNfb25saW5lGAYgASgFUgtwZWVyc0'
    '9ubGluZRIYCgd2ZXJzaW9uGAcgASgJUgd2ZXJzaW9uEisKEXNlcnZlcl9jb25maWd1cmVkGAgg'
    'ASgIUhBzZXJ2ZXJDb25maWd1cmVkEh8KC2xhbl9lbmFibGVkGAkgASgIUgpsYW5FbmFibGVkEh'
    '8KC2xhbl9ibG9ja2VkGAogASgIUgpsYW5CbG9ja2VkEjMKFnZlcmJvc2VfbG9nX3VudGlsX3Vu'
    'aXgYCyABKANSE3ZlcmJvc2VMb2dVbnRpbFVuaXgSQwoOb2ZmaWNpYWxfdXNhZ2UYDCABKAsyHC'
    '5wYXN0ZWZlcnJ5LnYxLk9mZmljaWFsVXNhZ2VSDW9mZmljaWFsVXNhZ2USKQoQdXBkYXRlX2F2'
    'YWlsYWJsZRgNIAEoCVIPdXBkYXRlQXZhaWxhYmxlEjwKC2xhc3RfdXBkYXRlGA4gASgLMhsucG'
    'FzdGVmZXJyeS52MS5VcGRhdGVSZXN1bHRSCmxhc3RVcGRhdGU=');

@$core.Deprecated('Use checkForUpdateRequestDescriptor instead')
const CheckForUpdateRequest$json = {
  '1': 'CheckForUpdateRequest',
  '2': [
    {'1': 'language', '3': 1, '4': 1, '5': 9, '10': 'language'},
    {'1': 'channel', '3': 2, '4': 1, '5': 9, '10': 'channel'},
  ],
};

/// Descriptor for `CheckForUpdateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkForUpdateRequestDescriptor = $convert.base64Decode(
    'ChVDaGVja0ZvclVwZGF0ZVJlcXVlc3QSGgoIbGFuZ3VhZ2UYASABKAlSCGxhbmd1YWdlEhgKB2'
    'NoYW5uZWwYAiABKAlSB2NoYW5uZWw=');

@$core.Deprecated('Use updateReleaseDescriptor instead')
const UpdateRelease$json = {
  '1': 'UpdateRelease',
  '2': [
    {'1': 'version', '3': 1, '4': 1, '5': 9, '10': 'version'},
    {'1': 'date', '3': 2, '4': 1, '5': 9, '10': 'date'},
    {'1': 'changes', '3': 3, '4': 3, '5': 9, '10': 'changes'},
    {'1': 'fixes', '3': 4, '4': 3, '5': 9, '10': 'fixes'},
  ],
};

/// Descriptor for `UpdateRelease`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateReleaseDescriptor = $convert.base64Decode(
    'Cg1VcGRhdGVSZWxlYXNlEhgKB3ZlcnNpb24YASABKAlSB3ZlcnNpb24SEgoEZGF0ZRgCIAEoCV'
    'IEZGF0ZRIYCgdjaGFuZ2VzGAMgAygJUgdjaGFuZ2VzEhQKBWZpeGVzGAQgAygJUgVmaXhlcw==');

@$core.Deprecated('Use updateInfoDescriptor instead')
const UpdateInfo$json = {
  '1': 'UpdateInfo',
  '2': [
    {'1': 'current_version', '3': 1, '4': 1, '5': 9, '10': 'currentVersion'},
    {'1': 'latest_version', '3': 2, '4': 1, '5': 9, '10': 'latestVersion'},
    {'1': 'available', '3': 3, '4': 1, '5': 8, '10': 'available'},
    {
      '1': 'releases',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.UpdateRelease',
      '10': 'releases'
    },
    {'1': 'download_bytes', '3': 5, '4': 1, '5': 3, '10': 'downloadBytes'},
    {'1': 'install_blocker', '3': 6, '4': 1, '5': 9, '10': 'installBlocker'},
    {'1': 'source', '3': 7, '4': 1, '5': 9, '10': 'source'},
    {'1': 'checked_at_unix', '3': 8, '4': 1, '5': 3, '10': 'checkedAtUnix'},
    {'1': 'install_kind', '3': 9, '4': 1, '5': 9, '10': 'installKind'},
    {'1': 'channel', '3': 10, '4': 1, '5': 9, '10': 'channel'},
    {'1': 'is_downgrade', '3': 11, '4': 1, '5': 8, '10': 'isDowngrade'},
    {
      '1': 'alternate_version',
      '3': 12,
      '4': 1,
      '5': 9,
      '10': 'alternateVersion'
    },
  ],
};

/// Descriptor for `UpdateInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateInfoDescriptor = $convert.base64Decode(
    'CgpVcGRhdGVJbmZvEicKD2N1cnJlbnRfdmVyc2lvbhgBIAEoCVIOY3VycmVudFZlcnNpb24SJQ'
    'oObGF0ZXN0X3ZlcnNpb24YAiABKAlSDWxhdGVzdFZlcnNpb24SHAoJYXZhaWxhYmxlGAMgASgI'
    'UglhdmFpbGFibGUSOAoIcmVsZWFzZXMYBCADKAsyHC5wYXN0ZWZlcnJ5LnYxLlVwZGF0ZVJlbG'
    'Vhc2VSCHJlbGVhc2VzEiUKDmRvd25sb2FkX2J5dGVzGAUgASgDUg1kb3dubG9hZEJ5dGVzEicK'
    'D2luc3RhbGxfYmxvY2tlchgGIAEoCVIOaW5zdGFsbEJsb2NrZXISFgoGc291cmNlGAcgASgJUg'
    'Zzb3VyY2USJgoPY2hlY2tlZF9hdF91bml4GAggASgDUg1jaGVja2VkQXRVbml4EiEKDGluc3Rh'
    'bGxfa2luZBgJIAEoCVILaW5zdGFsbEtpbmQSGAoHY2hhbm5lbBgKIAEoCVIHY2hhbm5lbBIhCg'
    'xpc19kb3duZ3JhZGUYCyABKAhSC2lzRG93bmdyYWRlEisKEWFsdGVybmF0ZV92ZXJzaW9uGAwg'
    'ASgJUhBhbHRlcm5hdGVWZXJzaW9u');

@$core.Deprecated('Use downloadUpdateRequestDescriptor instead')
const DownloadUpdateRequest$json = {
  '1': 'DownloadUpdateRequest',
  '2': [
    {'1': 'version', '3': 1, '4': 1, '5': 9, '10': 'version'},
  ],
};

/// Descriptor for `DownloadUpdateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List downloadUpdateRequestDescriptor =
    $convert.base64Decode(
        'ChVEb3dubG9hZFVwZGF0ZVJlcXVlc3QSGAoHdmVyc2lvbhgBIAEoCVIHdmVyc2lvbg==');

@$core.Deprecated('Use updateProgressDescriptor instead')
const UpdateProgress$json = {
  '1': 'UpdateProgress',
  '2': [
    {'1': 'downloaded', '3': 1, '4': 1, '5': 3, '10': 'downloaded'},
    {'1': 'total', '3': 2, '4': 1, '5': 3, '10': 'total'},
    {'1': 'done', '3': 3, '4': 1, '5': 8, '10': 'done'},
  ],
};

/// Descriptor for `UpdateProgress`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateProgressDescriptor = $convert.base64Decode(
    'Cg5VcGRhdGVQcm9ncmVzcxIeCgpkb3dubG9hZGVkGAEgASgDUgpkb3dubG9hZGVkEhQKBXRvdG'
    'FsGAIgASgDUgV0b3RhbBISCgRkb25lGAMgASgIUgRkb25l');

@$core.Deprecated('Use installUpdateRequestDescriptor instead')
const InstallUpdateRequest$json = {
  '1': 'InstallUpdateRequest',
  '2': [
    {'1': 'version', '3': 1, '4': 1, '5': 9, '10': 'version'},
    {'1': 'ui_pid', '3': 2, '4': 1, '5': 5, '10': 'uiPid'},
  ],
};

/// Descriptor for `InstallUpdateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List installUpdateRequestDescriptor = $convert.base64Decode(
    'ChRJbnN0YWxsVXBkYXRlUmVxdWVzdBIYCgd2ZXJzaW9uGAEgASgJUgd2ZXJzaW9uEhUKBnVpX3'
    'BpZBgCIAEoBVIFdWlQaWQ=');

@$core.Deprecated('Use updateResultDescriptor instead')
const UpdateResult$json = {
  '1': 'UpdateResult',
  '2': [
    {'1': 'from_version', '3': 1, '4': 1, '5': 9, '10': 'fromVersion'},
    {'1': 'to_version', '3': 2, '4': 1, '5': 9, '10': 'toVersion'},
    {'1': 'ok', '3': 3, '4': 1, '5': 8, '10': 'ok'},
    {'1': 'error', '3': 4, '4': 1, '5': 9, '10': 'error'},
    {'1': 'at_unix', '3': 5, '4': 1, '5': 3, '10': 'atUnix'},
  ],
};

/// Descriptor for `UpdateResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateResultDescriptor = $convert.base64Decode(
    'CgxVcGRhdGVSZXN1bHQSIQoMZnJvbV92ZXJzaW9uGAEgASgJUgtmcm9tVmVyc2lvbhIdCgp0b1'
    '92ZXJzaW9uGAIgASgJUgl0b1ZlcnNpb24SDgoCb2sYAyABKAhSAm9rEhQKBWVycm9yGAQgASgJ'
    'UgVlcnJvchIXCgdhdF91bml4GAUgASgDUgZhdFVuaXg=');

@$core.Deprecated('Use exportDiagnosticsRequestDescriptor instead')
const ExportDiagnosticsRequest$json = {
  '1': 'ExportDiagnosticsRequest',
  '2': [
    {'1': 'log_lines', '3': 1, '4': 1, '5': 5, '10': 'logLines'},
    {'1': 'ui_version', '3': 2, '4': 1, '5': 9, '10': 'uiVersion'},
  ],
};

/// Descriptor for `ExportDiagnosticsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exportDiagnosticsRequestDescriptor =
    $convert.base64Decode(
        'ChhFeHBvcnREaWFnbm9zdGljc1JlcXVlc3QSGwoJbG9nX2xpbmVzGAEgASgFUghsb2dMaW5lcx'
        'IdCgp1aV92ZXJzaW9uGAIgASgJUgl1aVZlcnNpb24=');

@$core.Deprecated('Use diagnosticsDescriptor instead')
const Diagnostics$json = {
  '1': 'Diagnostics',
  '2': [
    {'1': 'report', '3': 1, '4': 1, '5': 9, '10': 'report'},
  ],
};

/// Descriptor for `Diagnostics`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List diagnosticsDescriptor = $convert
    .base64Decode('CgtEaWFnbm9zdGljcxIWCgZyZXBvcnQYASABKAlSBnJlcG9ydA==');

@$core.Deprecated('Use setVerboseLogRequestDescriptor instead')
const SetVerboseLogRequest$json = {
  '1': 'SetVerboseLogRequest',
  '2': [
    {'1': 'minutes', '3': 1, '4': 1, '5': 5, '10': 'minutes'},
  ],
};

/// Descriptor for `SetVerboseLogRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setVerboseLogRequestDescriptor =
    $convert.base64Decode(
        'ChRTZXRWZXJib3NlTG9nUmVxdWVzdBIYCgdtaW51dGVzGAEgASgFUgdtaW51dGVz');

@$core.Deprecated('Use getImagePreviewRequestDescriptor instead')
const GetImagePreviewRequest$json = {
  '1': 'GetImagePreviewRequest',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
    {'1': 'index', '3': 2, '4': 1, '5': 5, '10': 'index'},
  ],
};

/// Descriptor for `GetImagePreviewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getImagePreviewRequestDescriptor =
    $convert.base64Decode(
        'ChZHZXRJbWFnZVByZXZpZXdSZXF1ZXN0EhcKB2NsaXBfaWQYASABKAlSBmNsaXBJZBIUCgVpbm'
        'RleBgCIAEoBVIFaW5kZXg=');

@$core.Deprecated('Use getImagePreviewResponseDescriptor instead')
const GetImagePreviewResponse$json = {
  '1': 'GetImagePreviewResponse',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'count', '3': 2, '4': 1, '5': 5, '10': 'count'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `GetImagePreviewResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getImagePreviewResponseDescriptor =
    $convert.base64Decode(
        'ChdHZXRJbWFnZVByZXZpZXdSZXNwb25zZRISCgRwYXRoGAEgASgJUgRwYXRoEhQKBWNvdW50GA'
        'IgASgFUgVjb3VudBISCgRuYW1lGAMgASgJUgRuYW1l');

@$core.Deprecated('Use sendFilesRequestDescriptor instead')
const SendFilesRequest$json = {
  '1': 'SendFilesRequest',
  '2': [
    {'1': 'device_id', '3': 1, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'paths', '3': 2, '4': 3, '5': 9, '10': 'paths'},
    {'1': 'allow_relay', '3': 3, '4': 1, '5': 8, '10': 'allowRelay'},
    {'1': 'note', '3': 4, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `SendFilesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendFilesRequestDescriptor = $convert.base64Decode(
    'ChBTZW5kRmlsZXNSZXF1ZXN0EhsKCWRldmljZV9pZBgBIAEoCVIIZGV2aWNlSWQSFAoFcGF0aH'
    'MYAiADKAlSBXBhdGhzEh8KC2FsbG93X3JlbGF5GAMgASgIUgphbGxvd1JlbGF5EhIKBG5vdGUY'
    'BCABKAlSBG5vdGU=');

@$core.Deprecated('Use transferRefDescriptor instead')
const TransferRef$json = {
  '1': 'TransferRef',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `TransferRef`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transferRefDescriptor =
    $convert.base64Decode('CgtUcmFuc2ZlclJlZhIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use transferDescriptor instead')
const Transfer$json = {
  '1': 'Transfer',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'direction',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.TransferDirection',
      '10': 'direction'
    },
    {'1': 'device_id', '3': 3, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'device_name', '3': 4, '4': 1, '5': 9, '10': 'deviceName'},
    {'1': 'status', '3': 5, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'items',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.ClipItem',
      '10': 'items'
    },
    {'1': 'paths', '3': 7, '4': 3, '5': 9, '10': 'paths'},
    {'1': 'total_bytes', '3': 8, '4': 1, '5': 3, '10': 'totalBytes'},
    {'1': 'done_bytes', '3': 9, '4': 1, '5': 3, '10': 'doneBytes'},
    {'1': 'file_count', '3': 10, '4': 1, '5': 3, '10': 'fileCount'},
    {'1': 'bytes_per_second', '3': 11, '4': 1, '5': 1, '10': 'bytesPerSecond'},
    {'1': 'error', '3': 12, '4': 1, '5': 9, '10': 'error'},
    {'1': 'shortfall_bytes', '3': 13, '4': 1, '5': 3, '10': 'shortfallBytes'},
    {'1': 'relayed', '3': 14, '4': 1, '5': 8, '10': 'relayed'},
    {'1': 'seen', '3': 15, '4': 1, '5': 8, '10': 'seen'},
    {'1': 'created_at_unix', '3': 16, '4': 1, '5': 3, '10': 'createdAtUnix'},
    {'1': 'finished_at_unix', '3': 17, '4': 1, '5': 3, '10': 'finishedAtUnix'},
    {'1': 'scanned_files', '3': 18, '4': 1, '5': 3, '10': 'scannedFiles'},
    {'1': 'current_file', '3': 19, '4': 1, '5': 9, '10': 'currentFile'},
    {'1': 'current_index', '3': 20, '4': 1, '5': 3, '10': 'currentIndex'},
    {'1': 'present', '3': 21, '4': 3, '5': 8, '10': 'present'},
    {'1': 'renamed_files', '3': 22, '4': 1, '5': 3, '10': 'renamedFiles'},
    {'1': 'peer_role', '3': 23, '4': 1, '5': 9, '10': 'peerRole'},
    {'1': 'note', '3': 24, '4': 1, '5': 9, '10': 'note'},
    {'1': 'thumbs', '3': 25, '4': 3, '5': 9, '10': 'thumbs'},
  ],
};

/// Descriptor for `Transfer`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transferDescriptor = $convert.base64Decode(
    'CghUcmFuc2ZlchIOCgJpZBgBIAEoCVICaWQSPgoJZGlyZWN0aW9uGAIgASgOMiAucGFzdGVmZX'
    'JyeS52MS5UcmFuc2ZlckRpcmVjdGlvblIJZGlyZWN0aW9uEhsKCWRldmljZV9pZBgDIAEoCVII'
    'ZGV2aWNlSWQSHwoLZGV2aWNlX25hbWUYBCABKAlSCmRldmljZU5hbWUSFgoGc3RhdHVzGAUgAS'
    'gJUgZzdGF0dXMSLQoFaXRlbXMYBiADKAsyFy5wYXN0ZWZlcnJ5LnYxLkNsaXBJdGVtUgVpdGVt'
    'cxIUCgVwYXRocxgHIAMoCVIFcGF0aHMSHwoLdG90YWxfYnl0ZXMYCCABKANSCnRvdGFsQnl0ZX'
    'MSHQoKZG9uZV9ieXRlcxgJIAEoA1IJZG9uZUJ5dGVzEh0KCmZpbGVfY291bnQYCiABKANSCWZp'
    'bGVDb3VudBIoChBieXRlc19wZXJfc2Vjb25kGAsgASgBUg5ieXRlc1BlclNlY29uZBIUCgVlcn'
    'JvchgMIAEoCVIFZXJyb3ISJwoPc2hvcnRmYWxsX2J5dGVzGA0gASgDUg5zaG9ydGZhbGxCeXRl'
    'cxIYCgdyZWxheWVkGA4gASgIUgdyZWxheWVkEhIKBHNlZW4YDyABKAhSBHNlZW4SJgoPY3JlYX'
    'RlZF9hdF91bml4GBAgASgDUg1jcmVhdGVkQXRVbml4EigKEGZpbmlzaGVkX2F0X3VuaXgYESAB'
    'KANSDmZpbmlzaGVkQXRVbml4EiMKDXNjYW5uZWRfZmlsZXMYEiABKANSDHNjYW5uZWRGaWxlcx'
    'IhCgxjdXJyZW50X2ZpbGUYEyABKAlSC2N1cnJlbnRGaWxlEiMKDWN1cnJlbnRfaW5kZXgYFCAB'
    'KANSDGN1cnJlbnRJbmRleBIYCgdwcmVzZW50GBUgAygIUgdwcmVzZW50EiMKDXJlbmFtZWRfZm'
    'lsZXMYFiABKANSDHJlbmFtZWRGaWxlcxIbCglwZWVyX3JvbGUYFyABKAlSCHBlZXJSb2xlEhIK'
    'BG5vdGUYGCABKAlSBG5vdGUSFgoGdGh1bWJzGBkgAygJUgZ0aHVtYnM=');

@$core.Deprecated('Use answerIncomingRequestDescriptor instead')
const AnswerIncomingRequest$json = {
  '1': 'AnswerIncomingRequest',
  '2': [
    {'1': 'transfer_id', '3': 1, '4': 1, '5': 9, '10': 'transferId'},
    {'1': 'accept', '3': 2, '4': 1, '5': 8, '10': 'accept'},
    {'1': 'always', '3': 3, '4': 1, '5': 8, '10': 'always'},
  ],
};

/// Descriptor for `AnswerIncomingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List answerIncomingRequestDescriptor = $convert.base64Decode(
    'ChVBbnN3ZXJJbmNvbWluZ1JlcXVlc3QSHwoLdHJhbnNmZXJfaWQYASABKAlSCnRyYW5zZmVySW'
    'QSFgoGYWNjZXB0GAIgASgIUgZhY2NlcHQSFgoGYWx3YXlzGAMgASgIUgZhbHdheXM=');

@$core.Deprecated('Use listTransfersRequestDescriptor instead')
const ListTransfersRequest$json = {
  '1': 'ListTransfersRequest',
  '2': [
    {
      '1': 'direction',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.TransferDirection',
      '10': 'direction'
    },
    {'1': 'limit', '3': 2, '4': 1, '5': 5, '10': 'limit'},
    {'1': 'before_unix', '3': 3, '4': 1, '5': 3, '10': 'beforeUnix'},
  ],
};

/// Descriptor for `ListTransfersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTransfersRequestDescriptor = $convert.base64Decode(
    'ChRMaXN0VHJhbnNmZXJzUmVxdWVzdBI+CglkaXJlY3Rpb24YASABKA4yIC5wYXN0ZWZlcnJ5Ln'
    'YxLlRyYW5zZmVyRGlyZWN0aW9uUglkaXJlY3Rpb24SFAoFbGltaXQYAiABKAVSBWxpbWl0Eh8K'
    'C2JlZm9yZV91bml4GAMgASgDUgpiZWZvcmVVbml4');

@$core.Deprecated('Use listTransfersResponseDescriptor instead')
const ListTransfersResponse$json = {
  '1': 'ListTransfersResponse',
  '2': [
    {
      '1': 'transfers',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.Transfer',
      '10': 'transfers'
    },
  ],
};

/// Descriptor for `ListTransfersResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTransfersResponseDescriptor = $convert.base64Decode(
    'ChVMaXN0VHJhbnNmZXJzUmVzcG9uc2USNQoJdHJhbnNmZXJzGAEgAygLMhcucGFzdGVmZXJyeS'
    '52MS5UcmFuc2ZlclIJdHJhbnNmZXJz');

@$core.Deprecated('Use deleteTransfersRequestDescriptor instead')
const DeleteTransfersRequest$json = {
  '1': 'DeleteTransfersRequest',
  '2': [
    {'1': 'ids', '3': 1, '4': 3, '5': 9, '10': 'ids'},
    {'1': 'all', '3': 2, '4': 1, '5': 8, '10': 'all'},
    {
      '1': 'direction',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.TransferDirection',
      '10': 'direction'
    },
  ],
};

/// Descriptor for `DeleteTransfersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteTransfersRequestDescriptor = $convert.base64Decode(
    'ChZEZWxldGVUcmFuc2ZlcnNSZXF1ZXN0EhAKA2lkcxgBIAMoCVIDaWRzEhAKA2FsbBgCIAEoCF'
    'IDYWxsEj4KCWRpcmVjdGlvbhgDIAEoDjIgLnBhc3RlZmVycnkudjEuVHJhbnNmZXJEaXJlY3Rp'
    'b25SCWRpcmVjdGlvbg==');

@$core.Deprecated('Use checkReceiveDirRequestDescriptor instead')
const CheckReceiveDirRequest$json = {
  '1': 'CheckReceiveDirRequest',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
  ],
};

/// Descriptor for `CheckReceiveDirRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkReceiveDirRequestDescriptor =
    $convert.base64Decode(
        'ChZDaGVja1JlY2VpdmVEaXJSZXF1ZXN0EhIKBHBhdGgYASABKAlSBHBhdGg=');

@$core.Deprecated('Use checkReceiveDirResponseDescriptor instead')
const CheckReceiveDirResponse$json = {
  '1': 'CheckReceiveDirResponse',
  '2': [
    {'1': 'ok', '3': 1, '4': 1, '5': 8, '10': 'ok'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
    {'1': 'free_bytes', '3': 3, '4': 1, '5': 3, '10': 'freeBytes'},
    {'1': 'path', '3': 4, '4': 1, '5': 9, '10': 'path'},
  ],
};

/// Descriptor for `CheckReceiveDirResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkReceiveDirResponseDescriptor = $convert.base64Decode(
    'ChdDaGVja1JlY2VpdmVEaXJSZXNwb25zZRIOCgJvaxgBIAEoCFICb2sSFAoFZXJyb3IYAiABKA'
    'lSBWVycm9yEh0KCmZyZWVfYnl0ZXMYAyABKANSCWZyZWVCeXRlcxISCgRwYXRoGAQgASgJUgRw'
    'YXRo');

@$core.Deprecated('Use submitTextRequestDescriptor instead')
const SubmitTextRequest$json = {
  '1': 'SubmitTextRequest',
  '2': [
    {'1': 'text', '3': 1, '4': 1, '5': 9, '10': 'text'},
  ],
};

/// Descriptor for `SubmitTextRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitTextRequestDescriptor = $convert
    .base64Decode('ChFTdWJtaXRUZXh0UmVxdWVzdBISCgR0ZXh0GAEgASgJUgR0ZXh0');

@$core.Deprecated('Use submitFilesRequestDescriptor instead')
const SubmitFilesRequest$json = {
  '1': 'SubmitFilesRequest',
  '2': [
    {'1': 'paths', '3': 1, '4': 3, '5': 9, '10': 'paths'},
  ],
};

/// Descriptor for `SubmitFilesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitFilesRequestDescriptor = $convert
    .base64Decode('ChJTdWJtaXRGaWxlc1JlcXVlc3QSFAoFcGF0aHMYASADKAlSBXBhdGhz');

@$core.Deprecated('Use webShareStatusDescriptor instead')
const WebShareStatus$json = {
  '1': 'WebShareStatus',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
    {'1': 'listening', '3': 2, '4': 1, '5': 8, '10': 'listening'},
    {'1': 'port', '3': 3, '4': 1, '5': 5, '10': 'port'},
    {'1': 'port_fallback', '3': 4, '4': 1, '5': 8, '10': 'portFallback'},
    {'1': 'error', '3': 5, '4': 1, '5': 9, '10': 'error'},
    {'1': 'addresses', '3': 6, '4': 3, '5': 9, '10': 'addresses'},
    {
      '1': 'sessions',
      '3': 7,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.WebSession',
      '10': 'sessions'
    },
    {'1': 'invite_used', '3': 8, '4': 1, '5': 9, '10': 'inviteUsed'},
  ],
};

/// Descriptor for `WebShareStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List webShareStatusDescriptor = $convert.base64Decode(
    'Cg5XZWJTaGFyZVN0YXR1cxIYCgdlbmFibGVkGAEgASgIUgdlbmFibGVkEhwKCWxpc3RlbmluZx'
    'gCIAEoCFIJbGlzdGVuaW5nEhIKBHBvcnQYAyABKAVSBHBvcnQSIwoNcG9ydF9mYWxsYmFjaxgE'
    'IAEoCFIMcG9ydEZhbGxiYWNrEhQKBWVycm9yGAUgASgJUgVlcnJvchIcCglhZGRyZXNzZXMYBi'
    'ADKAlSCWFkZHJlc3NlcxI1CghzZXNzaW9ucxgHIAMoCzIZLnBhc3RlZmVycnkudjEuV2ViU2Vz'
    'c2lvblIIc2Vzc2lvbnMSHwoLaW52aXRlX3VzZWQYCCABKAlSCmludml0ZVVzZWQ=');

@$core.Deprecated('Use webSessionDescriptor instead')
const WebSession$json = {
  '1': 'WebSession',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'created_at_unix', '3': 3, '4': 1, '5': 3, '10': 'createdAtUnix'},
    {'1': 'last_seen_unix', '3': 4, '4': 1, '5': 3, '10': 'lastSeenUnix'},
  ],
};

/// Descriptor for `WebSession`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List webSessionDescriptor = $convert.base64Decode(
    'CgpXZWJTZXNzaW9uEg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEiYKD2NyZW'
    'F0ZWRfYXRfdW5peBgDIAEoA1INY3JlYXRlZEF0VW5peBIkCg5sYXN0X3NlZW5fdW5peBgEIAEo'
    'A1IMbGFzdFNlZW5Vbml4');

@$core.Deprecated('Use setWebShareRequestDescriptor instead')
const SetWebShareRequest$json = {
  '1': 'SetWebShareRequest',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
  ],
};

/// Descriptor for `SetWebShareRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setWebShareRequestDescriptor =
    $convert.base64Decode(
        'ChJTZXRXZWJTaGFyZVJlcXVlc3QSGAoHZW5hYmxlZBgBIAEoCFIHZW5hYmxlZA==');

@$core.Deprecated('Use newWebShareInviteRequestDescriptor instead')
const NewWebShareInviteRequest$json = {
  '1': 'NewWebShareInviteRequest',
  '2': [
    {'1': 'address', '3': 1, '4': 1, '5': 9, '10': 'address'},
  ],
};

/// Descriptor for `NewWebShareInviteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List newWebShareInviteRequestDescriptor =
    $convert.base64Decode(
        'ChhOZXdXZWJTaGFyZUludml0ZVJlcXVlc3QSGAoHYWRkcmVzcxgBIAEoCVIHYWRkcmVzcw==');

@$core.Deprecated('Use webShareInviteDescriptor instead')
const WebShareInvite$json = {
  '1': 'WebShareInvite',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'url', '3': 2, '4': 1, '5': 9, '10': 'url'},
    {'1': 'expires_at_unix', '3': 3, '4': 1, '5': 3, '10': 'expiresAtUnix'},
    {'1': 'qr_size', '3': 4, '4': 1, '5': 5, '10': 'qrSize'},
    {'1': 'qr_modules', '3': 5, '4': 1, '5': 12, '10': 'qrModules'},
  ],
};

/// Descriptor for `WebShareInvite`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List webShareInviteDescriptor = $convert.base64Decode(
    'Cg5XZWJTaGFyZUludml0ZRIOCgJpZBgBIAEoCVICaWQSEAoDdXJsGAIgASgJUgN1cmwSJgoPZX'
    'hwaXJlc19hdF91bml4GAMgASgDUg1leHBpcmVzQXRVbml4EhcKB3FyX3NpemUYBCABKAVSBnFy'
    'U2l6ZRIdCgpxcl9tb2R1bGVzGAUgASgMUglxck1vZHVsZXM=');

@$core.Deprecated('Use webShareInviteRefDescriptor instead')
const WebShareInviteRef$json = {
  '1': 'WebShareInviteRef',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `WebShareInviteRef`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List webShareInviteRefDescriptor =
    $convert.base64Decode('ChFXZWJTaGFyZUludml0ZVJlZhIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use webSessionRefDescriptor instead')
const WebSessionRef$json = {
  '1': 'WebSessionRef',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `WebSessionRef`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List webSessionRefDescriptor =
    $convert.base64Decode('Cg1XZWJTZXNzaW9uUmVmEg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use themeInfoDescriptor instead')
const ThemeInfo$json = {
  '1': 'ThemeInfo',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'name',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.ThemeInfo.NameEntry',
      '10': 'name'
    },
    {'1': 'builtin', '3': 3, '4': 1, '5': 8, '10': 'builtin'},
    {'1': 'base', '3': 4, '4': 1, '5': 9, '10': 'base'},
  ],
  '3': [ThemeInfo_NameEntry$json],
};

@$core.Deprecated('Use themeInfoDescriptor instead')
const ThemeInfo_NameEntry$json = {
  '1': 'NameEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `ThemeInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List themeInfoDescriptor = $convert.base64Decode(
    'CglUaGVtZUluZm8SDgoCaWQYASABKAlSAmlkEjYKBG5hbWUYAiADKAsyIi5wYXN0ZWZlcnJ5Ln'
    'YxLlRoZW1lSW5mby5OYW1lRW50cnlSBG5hbWUSGAoHYnVpbHRpbhgDIAEoCFIHYnVpbHRpbhIS'
    'CgRiYXNlGAQgASgJUgRiYXNlGjcKCU5hbWVFbnRyeRIQCgNrZXkYASABKAlSA2tleRIUCgV2YW'
    'x1ZRgCIAEoCVIFdmFsdWU6AjgB');

@$core.Deprecated('Use listThemesResponseDescriptor instead')
const ListThemesResponse$json = {
  '1': 'ListThemesResponse',
  '2': [
    {
      '1': 'themes',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.ThemeInfo',
      '10': 'themes'
    },
  ],
};

/// Descriptor for `ListThemesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listThemesResponseDescriptor = $convert.base64Decode(
    'ChJMaXN0VGhlbWVzUmVzcG9uc2USMAoGdGhlbWVzGAEgAygLMhgucGFzdGVmZXJyeS52MS5UaG'
    'VtZUluZm9SBnRoZW1lcw==');

@$core.Deprecated('Use getThemeRequestDescriptor instead')
const GetThemeRequest$json = {
  '1': 'GetThemeRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'resolved', '3': 2, '4': 1, '5': 8, '10': 'resolved'},
  ],
};

/// Descriptor for `GetThemeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getThemeRequestDescriptor = $convert.base64Decode(
    'Cg9HZXRUaGVtZVJlcXVlc3QSDgoCaWQYASABKAlSAmlkEhoKCHJlc29sdmVkGAIgASgIUghyZX'
    'NvbHZlZA==');

@$core.Deprecated('Use themeJsonDescriptor instead')
const ThemeJson$json = {
  '1': 'ThemeJson',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `ThemeJson`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List themeJsonDescriptor =
    $convert.base64Decode('CglUaGVtZUpzb24SEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use putThemeRequestDescriptor instead')
const PutThemeRequest$json = {
  '1': 'PutThemeRequest',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
    {'1': 'dry_run', '3': 2, '4': 1, '5': 8, '10': 'dryRun'},
  ],
};

/// Descriptor for `PutThemeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List putThemeRequestDescriptor = $convert.base64Decode(
    'Cg9QdXRUaGVtZVJlcXVlc3QSEgoEanNvbhgBIAEoCVIEanNvbhIXCgdkcnlfcnVuGAIgASgIUg'
    'ZkcnlSdW4=');

@$core.Deprecated('Use themeWarningDescriptor instead')
const ThemeWarning$json = {
  '1': 'ThemeWarning',
  '2': [
    {'1': 'mode', '3': 1, '4': 1, '5': 9, '10': 'mode'},
    {'1': 'foreground', '3': 2, '4': 1, '5': 9, '10': 'foreground'},
    {'1': 'background', '3': 3, '4': 1, '5': 9, '10': 'background'},
    {'1': 'ratio', '3': 4, '4': 1, '5': 1, '10': 'ratio'},
    {'1': 'minimum', '3': 5, '4': 1, '5': 1, '10': 'minimum'},
  ],
};

/// Descriptor for `ThemeWarning`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List themeWarningDescriptor = $convert.base64Decode(
    'CgxUaGVtZVdhcm5pbmcSEgoEbW9kZRgBIAEoCVIEbW9kZRIeCgpmb3JlZ3JvdW5kGAIgASgJUg'
    'pmb3JlZ3JvdW5kEh4KCmJhY2tncm91bmQYAyABKAlSCmJhY2tncm91bmQSFAoFcmF0aW8YBCAB'
    'KAFSBXJhdGlvEhgKB21pbmltdW0YBSABKAFSB21pbmltdW0=');

@$core.Deprecated('Use putThemeResponseDescriptor instead')
const PutThemeResponse$json = {
  '1': 'PutThemeResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'warnings',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.ThemeWarning',
      '10': 'warnings'
    },
  ],
};

/// Descriptor for `PutThemeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List putThemeResponseDescriptor = $convert.base64Decode(
    'ChBQdXRUaGVtZVJlc3BvbnNlEg4KAmlkGAEgASgJUgJpZBI3Cgh3YXJuaW5ncxgCIAMoCzIbLn'
    'Bhc3RlZmVycnkudjEuVGhlbWVXYXJuaW5nUgh3YXJuaW5ncw==');

@$core.Deprecated('Use themeRefDescriptor instead')
const ThemeRef$json = {
  '1': 'ThemeRef',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `ThemeRef`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List themeRefDescriptor =
    $convert.base64Decode('CghUaGVtZVJlZhIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use importBackgroundRequestDescriptor instead')
const ImportBackgroundRequest$json = {
  '1': 'ImportBackgroundRequest',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'image', '3': 2, '4': 1, '5': 12, '10': 'image'},
  ],
};

/// Descriptor for `ImportBackgroundRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List importBackgroundRequestDescriptor =
    $convert.base64Decode(
        'ChdJbXBvcnRCYWNrZ3JvdW5kUmVxdWVzdBISCgRwYXRoGAEgASgJUgRwYXRoEhQKBWltYWdlGA'
        'IgASgMUgVpbWFnZQ==');

@$core.Deprecated('Use backgroundInfoDescriptor instead')
const BackgroundInfo$json = {
  '1': 'BackgroundInfo',
  '2': [
    {'1': 'sha256', '3': 1, '4': 1, '5': 9, '10': 'sha256'},
    {'1': 'width', '3': 2, '4': 1, '5': 5, '10': 'width'},
    {'1': 'height', '3': 3, '4': 1, '5': 5, '10': 'height'},
    {'1': 'format', '3': 4, '4': 1, '5': 9, '10': 'format'},
    {'1': 'luminance', '3': 5, '4': 1, '5': 1, '10': 'luminance'},
    {'1': 'luminance_spread', '3': 6, '4': 1, '5': 1, '10': 'luminanceSpread'},
    {'1': 'colors', '3': 7, '4': 3, '5': 9, '10': 'colors'},
    {'1': 'min_scrim_dark', '3': 8, '4': 1, '5': 1, '10': 'minScrimDark'},
    {'1': 'min_scrim_light', '3': 9, '4': 1, '5': 1, '10': 'minScrimLight'},
  ],
};

/// Descriptor for `BackgroundInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backgroundInfoDescriptor = $convert.base64Decode(
    'Cg5CYWNrZ3JvdW5kSW5mbxIWCgZzaGEyNTYYASABKAlSBnNoYTI1NhIUCgV3aWR0aBgCIAEoBV'
    'IFd2lkdGgSFgoGaGVpZ2h0GAMgASgFUgZoZWlnaHQSFgoGZm9ybWF0GAQgASgJUgZmb3JtYXQS'
    'HAoJbHVtaW5hbmNlGAUgASgBUglsdW1pbmFuY2USKQoQbHVtaW5hbmNlX3NwcmVhZBgGIAEoAV'
    'IPbHVtaW5hbmNlU3ByZWFkEhYKBmNvbG9ycxgHIAMoCVIGY29sb3JzEiQKDm1pbl9zY3JpbV9k'
    'YXJrGAggASgBUgxtaW5TY3JpbURhcmsSJgoPbWluX3NjcmltX2xpZ2h0GAkgASgBUg1taW5TY3'
    'JpbUxpZ2h0');

@$core.Deprecated('Use getBackgroundRequestDescriptor instead')
const GetBackgroundRequest$json = {
  '1': 'GetBackgroundRequest',
  '2': [
    {'1': 'sha256', '3': 1, '4': 1, '5': 9, '10': 'sha256'},
    {'1': 'blurred', '3': 2, '4': 1, '5': 8, '10': 'blurred'},
  ],
};

/// Descriptor for `GetBackgroundRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getBackgroundRequestDescriptor = $convert.base64Decode(
    'ChRHZXRCYWNrZ3JvdW5kUmVxdWVzdBIWCgZzaGEyNTYYASABKAlSBnNoYTI1NhIYCgdibHVycm'
    'VkGAIgASgIUgdibHVycmVk');

@$core.Deprecated('Use backgroundImageDescriptor instead')
const BackgroundImage$json = {
  '1': 'BackgroundImage',
  '2': [
    {'1': 'data', '3': 1, '4': 1, '5': 12, '10': 'data'},
    {'1': 'format', '3': 2, '4': 1, '5': 9, '10': 'format'},
  ],
};

/// Descriptor for `BackgroundImage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backgroundImageDescriptor = $convert.base64Decode(
    'Cg9CYWNrZ3JvdW5kSW1hZ2USEgoEZGF0YRgBIAEoDFIEZGF0YRIWCgZmb3JtYXQYAiABKAlSBm'
    'Zvcm1hdA==');

@$core.Deprecated('Use backgroundRefDescriptor instead')
const BackgroundRef$json = {
  '1': 'BackgroundRef',
  '2': [
    {'1': 'sha256', '3': 1, '4': 1, '5': 9, '10': 'sha256'},
  ],
};

/// Descriptor for `BackgroundRef`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backgroundRefDescriptor = $convert
    .base64Decode('Cg1CYWNrZ3JvdW5kUmVmEhYKBnNoYTI1NhgBIAEoCVIGc2hhMjU2');

@$core.Deprecated('Use themesChangedDescriptor instead')
const ThemesChanged$json = {
  '1': 'ThemesChanged',
  '2': [
    {'1': 'ids', '3': 1, '4': 3, '5': 9, '10': 'ids'},
  ],
};

/// Descriptor for `ThemesChanged`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List themesChangedDescriptor =
    $convert.base64Decode('Cg1UaGVtZXNDaGFuZ2VkEhAKA2lkcxgBIAMoCVIDaWRz');

@$core.Deprecated('Use sharedSpacePeerStateDescriptor instead')
const SharedSpacePeerState$json = {
  '1': 'SharedSpacePeerState',
  '2': [
    {'1': 'device_id', '3': 1, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'device_name', '3': 2, '4': 1, '5': 9, '10': 'deviceName'},
    {'1': 'platform', '3': 3, '4': 1, '5': 9, '10': 'platform'},
    {'1': 'online', '3': 4, '4': 1, '5': 8, '10': 'online'},
    {
      '1': 'connection',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.ConnectionKind',
      '10': 'connection'
    },
    {'1': 'supported', '3': 6, '4': 1, '5': 8, '10': 'supported'},
    {'1': 'peer_enabled', '3': 7, '4': 1, '5': 8, '10': 'peerEnabled'},
    {'1': 'excluded', '3': 8, '4': 1, '5': 8, '10': 'excluded'},
    {'1': 'active', '3': 9, '4': 1, '5': 8, '10': 'active'},
    {'1': 'pending_count', '3': 10, '4': 1, '5': 5, '10': 'pendingCount'},
    {'1': 'app_version', '3': 11, '4': 1, '5': 9, '10': 'appVersion'},
  ],
};

/// Descriptor for `SharedSpacePeerState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpacePeerStateDescriptor = $convert.base64Decode(
    'ChRTaGFyZWRTcGFjZVBlZXJTdGF0ZRIbCglkZXZpY2VfaWQYASABKAlSCGRldmljZUlkEh8KC2'
    'RldmljZV9uYW1lGAIgASgJUgpkZXZpY2VOYW1lEhoKCHBsYXRmb3JtGAMgASgJUghwbGF0Zm9y'
    'bRIWCgZvbmxpbmUYBCABKAhSBm9ubGluZRI9Cgpjb25uZWN0aW9uGAUgASgOMh0ucGFzdGVmZX'
    'JyeS52MS5Db25uZWN0aW9uS2luZFIKY29ubmVjdGlvbhIcCglzdXBwb3J0ZWQYBiABKAhSCXN1'
    'cHBvcnRlZBIhCgxwZWVyX2VuYWJsZWQYByABKAhSC3BlZXJFbmFibGVkEhoKCGV4Y2x1ZGVkGA'
    'ggASgIUghleGNsdWRlZBIWCgZhY3RpdmUYCSABKAhSBmFjdGl2ZRIjCg1wZW5kaW5nX2NvdW50'
    'GAogASgFUgxwZW5kaW5nQ291bnQSHwoLYXBwX3ZlcnNpb24YCyABKAlSCmFwcFZlcnNpb24=');

@$core.Deprecated('Use sharedSpaceConflictDescriptor instead')
const SharedSpaceConflict$json = {
  '1': 'SharedSpaceConflict',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'rel_path', '3': 2, '4': 1, '5': 9, '10': 'relPath'},
    {'1': 'conflict_path', '3': 3, '4': 1, '5': 9, '10': 'conflictPath'},
    {'1': 'kind', '3': 4, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'peer_device_id', '3': 5, '4': 1, '5': 9, '10': 'peerDeviceId'},
    {'1': 'peer_device_name', '3': 6, '4': 1, '5': 9, '10': 'peerDeviceName'},
    {'1': 'created_at_unix', '3': 7, '4': 1, '5': 3, '10': 'createdAtUnix'},
  ],
};

/// Descriptor for `SharedSpaceConflict`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpaceConflictDescriptor = $convert.base64Decode(
    'ChNTaGFyZWRTcGFjZUNvbmZsaWN0Eg4KAmlkGAEgASgJUgJpZBIZCghyZWxfcGF0aBgCIAEoCV'
    'IHcmVsUGF0aBIjCg1jb25mbGljdF9wYXRoGAMgASgJUgxjb25mbGljdFBhdGgSEgoEa2luZBgE'
    'IAEoCVIEa2luZBIkCg5wZWVyX2RldmljZV9pZBgFIAEoCVIMcGVlckRldmljZUlkEigKEHBlZX'
    'JfZGV2aWNlX25hbWUYBiABKAlSDnBlZXJEZXZpY2VOYW1lEiYKD2NyZWF0ZWRfYXRfdW5peBgH'
    'IAEoA1INY3JlYXRlZEF0VW5peA==');

@$core.Deprecated('Use sharedSpaceCircuitBreakerDescriptor instead')
const SharedSpaceCircuitBreaker$json = {
  '1': 'SharedSpaceCircuitBreaker',
  '2': [
    {'1': 'triggered', '3': 1, '4': 1, '5': 8, '10': 'triggered'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'deleted_count', '3': 3, '4': 1, '5': 5, '10': 'deletedCount'},
    {'1': 'deleted_bytes', '3': 4, '4': 1, '5': 3, '10': 'deletedBytes'},
    {'1': 'total_before', '3': 5, '4': 1, '5': 5, '10': 'totalBefore'},
  ],
};

/// Descriptor for `SharedSpaceCircuitBreaker`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpaceCircuitBreakerDescriptor = $convert.base64Decode(
    'ChlTaGFyZWRTcGFjZUNpcmN1aXRCcmVha2VyEhwKCXRyaWdnZXJlZBgBIAEoCFIJdHJpZ2dlcm'
    'VkEhYKBnJlYXNvbhgCIAEoCVIGcmVhc29uEiMKDWRlbGV0ZWRfY291bnQYAyABKAVSDGRlbGV0'
    'ZWRDb3VudBIjCg1kZWxldGVkX2J5dGVzGAQgASgDUgxkZWxldGVkQnl0ZXMSIQoMdG90YWxfYm'
    'Vmb3JlGAUgASgFUgt0b3RhbEJlZm9yZQ==');

@$core.Deprecated('Use sharedSpaceStatusDescriptor instead')
const SharedSpaceStatus$json = {
  '1': 'SharedSpaceStatus',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
    {'1': 'dir', '3': 2, '4': 1, '5': 9, '10': 'dir'},
    {'1': 'default_dir', '3': 3, '4': 1, '5': 9, '10': 'defaultDir'},
    {'1': 'sync_mode', '3': 4, '4': 1, '5': 9, '10': 'syncMode'},
    {
      '1': 'sync_interval_minutes',
      '3': 5,
      '4': 1,
      '5': 5,
      '10': 'syncIntervalMinutes'
    },
    {'1': 'state', '3': 6, '4': 1, '5': 9, '10': 'state'},
    {'1': 'error_code', '3': 7, '4': 1, '5': 9, '10': 'errorCode'},
    {'1': 'error_detail', '3': 8, '4': 1, '5': 9, '10': 'errorDetail'},
    {'1': 'total_files', '3': 9, '4': 1, '5': 5, '10': 'totalFiles'},
    {'1': 'total_dirs', '3': 10, '4': 1, '5': 5, '10': 'totalDirs'},
    {'1': 'total_bytes', '3': 11, '4': 1, '5': 3, '10': 'totalBytes'},
    {'1': 'active_transfers', '3': 12, '4': 1, '5': 5, '10': 'activeTransfers'},
    {
      '1': 'transfer_progress',
      '3': 13,
      '4': 1,
      '5': 1,
      '10': 'transferProgress'
    },
    {'1': 'active_file', '3': 14, '4': 1, '5': 9, '10': 'activeFile'},
    {
      '1': 'pending_remote_count',
      '3': 15,
      '4': 1,
      '5': 5,
      '10': 'pendingRemoteCount'
    },
    {'1': 'trash_count', '3': 16, '4': 1, '5': 5, '10': 'trashCount'},
    {'1': 'trash_bytes', '3': 17, '4': 1, '5': 3, '10': 'trashBytes'},
    {'1': 'conflict_count', '3': 18, '4': 1, '5': 5, '10': 'conflictCount'},
    {
      '1': 'conflicts',
      '3': 19,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpaceConflict',
      '10': 'conflicts'
    },
    {
      '1': 'circuit_breaker',
      '3': 20,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpaceCircuitBreaker',
      '10': 'circuitBreaker'
    },
    {
      '1': 'peers',
      '3': 21,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpacePeerState',
      '10': 'peers'
    },
    {'1': 'last_sync_unix', '3': 22, '4': 1, '5': 3, '10': 'lastSyncUnix'},
    {'1': 'next_sync_unix', '3': 23, '4': 1, '5': 3, '10': 'nextSyncUnix'},
    {
      '1': 'watcher_polling_fallback',
      '3': 24,
      '4': 1,
      '5': 8,
      '10': 'watcherPollingFallback'
    },
    {
      '1': 'trash_retention_days',
      '3': 25,
      '4': 1,
      '5': 5,
      '10': 'trashRetentionDays'
    },
    {'1': 'trash_max_bytes', '3': 26, '4': 1, '5': 3, '10': 'trashMaxBytes'},
    {'1': 'max_file_bytes', '3': 27, '4': 1, '5': 3, '10': 'maxFileBytes'},
    {'1': 'max_files', '3': 28, '4': 1, '5': 5, '10': 'maxFiles'},
    {'1': 'excluded_peers', '3': 29, '4': 3, '5': 9, '10': 'excludedPeers'},
    {'1': 'revision', '3': 30, '4': 1, '5': 3, '10': 'revision'},
  ],
};

/// Descriptor for `SharedSpaceStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpaceStatusDescriptor = $convert.base64Decode(
    'ChFTaGFyZWRTcGFjZVN0YXR1cxIYCgdlbmFibGVkGAEgASgIUgdlbmFibGVkEhAKA2RpchgCIA'
    'EoCVIDZGlyEh8KC2RlZmF1bHRfZGlyGAMgASgJUgpkZWZhdWx0RGlyEhsKCXN5bmNfbW9kZRgE'
    'IAEoCVIIc3luY01vZGUSMgoVc3luY19pbnRlcnZhbF9taW51dGVzGAUgASgFUhNzeW5jSW50ZX'
    'J2YWxNaW51dGVzEhQKBXN0YXRlGAYgASgJUgVzdGF0ZRIdCgplcnJvcl9jb2RlGAcgASgJUgll'
    'cnJvckNvZGUSIQoMZXJyb3JfZGV0YWlsGAggASgJUgtlcnJvckRldGFpbBIfCgt0b3RhbF9maW'
    'xlcxgJIAEoBVIKdG90YWxGaWxlcxIdCgp0b3RhbF9kaXJzGAogASgFUgl0b3RhbERpcnMSHwoL'
    'dG90YWxfYnl0ZXMYCyABKANSCnRvdGFsQnl0ZXMSKQoQYWN0aXZlX3RyYW5zZmVycxgMIAEoBV'
    'IPYWN0aXZlVHJhbnNmZXJzEisKEXRyYW5zZmVyX3Byb2dyZXNzGA0gASgBUhB0cmFuc2ZlclBy'
    'b2dyZXNzEh8KC2FjdGl2ZV9maWxlGA4gASgJUgphY3RpdmVGaWxlEjAKFHBlbmRpbmdfcmVtb3'
    'RlX2NvdW50GA8gASgFUhJwZW5kaW5nUmVtb3RlQ291bnQSHwoLdHJhc2hfY291bnQYECABKAVS'
    'CnRyYXNoQ291bnQSHwoLdHJhc2hfYnl0ZXMYESABKANSCnRyYXNoQnl0ZXMSJQoOY29uZmxpY3'
    'RfY291bnQYEiABKAVSDWNvbmZsaWN0Q291bnQSQAoJY29uZmxpY3RzGBMgAygLMiIucGFzdGVm'
    'ZXJyeS52MS5TaGFyZWRTcGFjZUNvbmZsaWN0Ugljb25mbGljdHMSUQoPY2lyY3VpdF9icmVha2'
    'VyGBQgASgLMigucGFzdGVmZXJyeS52MS5TaGFyZWRTcGFjZUNpcmN1aXRCcmVha2VyUg5jaXJj'
    'dWl0QnJlYWtlchI5CgVwZWVycxgVIAMoCzIjLnBhc3RlZmVycnkudjEuU2hhcmVkU3BhY2VQZW'
    'VyU3RhdGVSBXBlZXJzEiQKDmxhc3Rfc3luY191bml4GBYgASgDUgxsYXN0U3luY1VuaXgSJAoO'
    'bmV4dF9zeW5jX3VuaXgYFyABKANSDG5leHRTeW5jVW5peBI4Chh3YXRjaGVyX3BvbGxpbmdfZm'
    'FsbGJhY2sYGCABKAhSFndhdGNoZXJQb2xsaW5nRmFsbGJhY2sSMAoUdHJhc2hfcmV0ZW50aW9u'
    'X2RheXMYGSABKAVSEnRyYXNoUmV0ZW50aW9uRGF5cxImCg90cmFzaF9tYXhfYnl0ZXMYGiABKA'
    'NSDXRyYXNoTWF4Qnl0ZXMSJAoObWF4X2ZpbGVfYnl0ZXMYGyABKANSDG1heEZpbGVCeXRlcxIb'
    'CgltYXhfZmlsZXMYHCABKAVSCG1heEZpbGVzEiUKDmV4Y2x1ZGVkX3BlZXJzGB0gAygJUg1leG'
    'NsdWRlZFBlZXJzEhoKCHJldmlzaW9uGB4gASgDUghyZXZpc2lvbg==');

@$core.Deprecated('Use validateSharedSpaceDirRequestDescriptor instead')
const ValidateSharedSpaceDirRequest$json = {
  '1': 'ValidateSharedSpaceDirRequest',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
  ],
};

/// Descriptor for `ValidateSharedSpaceDirRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List validateSharedSpaceDirRequestDescriptor =
    $convert.base64Decode(
        'Ch1WYWxpZGF0ZVNoYXJlZFNwYWNlRGlyUmVxdWVzdBISCgRwYXRoGAEgASgJUgRwYXRo');

@$core.Deprecated('Use validateSharedSpaceDirResponseDescriptor instead')
const ValidateSharedSpaceDirResponse$json = {
  '1': 'ValidateSharedSpaceDirResponse',
  '2': [
    {'1': 'ok', '3': 1, '4': 1, '5': 8, '10': 'ok'},
    {'1': 'resolved_path', '3': 2, '4': 1, '5': 9, '10': 'resolvedPath'},
    {'1': 'error_code', '3': 3, '4': 1, '5': 9, '10': 'errorCode'},
    {'1': 'error_message', '3': 4, '4': 1, '5': 9, '10': 'errorMessage'},
    {'1': 'exists', '3': 5, '4': 1, '5': 8, '10': 'exists'},
    {'1': 'non_empty', '3': 6, '4': 1, '5': 8, '10': 'nonEmpty'},
    {'1': 'existing_files', '3': 7, '4': 1, '5': 5, '10': 'existingFiles'},
    {'1': 'existing_bytes', '3': 8, '4': 1, '5': 3, '10': 'existingBytes'},
    {
      '1': 'cloud_drive_warning',
      '3': 9,
      '4': 1,
      '5': 8,
      '10': 'cloudDriveWarning'
    },
    {'1': 'cloud_drive_name', '3': 10, '4': 1, '5': 9, '10': 'cloudDriveName'},
    {
      '1': 'removable_warning',
      '3': 11,
      '4': 1,
      '5': 8,
      '10': 'removableWarning'
    },
    {
      '1': 'standard_folder_warning',
      '3': 12,
      '4': 1,
      '5': 8,
      '10': 'standardFolderWarning'
    },
    {'1': 'free_bytes', '3': 13, '4': 1, '5': 3, '10': 'freeBytes'},
  ],
};

/// Descriptor for `ValidateSharedSpaceDirResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List validateSharedSpaceDirResponseDescriptor = $convert.base64Decode(
    'Ch5WYWxpZGF0ZVNoYXJlZFNwYWNlRGlyUmVzcG9uc2USDgoCb2sYASABKAhSAm9rEiMKDXJlc2'
    '9sdmVkX3BhdGgYAiABKAlSDHJlc29sdmVkUGF0aBIdCgplcnJvcl9jb2RlGAMgASgJUgllcnJv'
    'ckNvZGUSIwoNZXJyb3JfbWVzc2FnZRgEIAEoCVIMZXJyb3JNZXNzYWdlEhYKBmV4aXN0cxgFIA'
    'EoCFIGZXhpc3RzEhsKCW5vbl9lbXB0eRgGIAEoCFIIbm9uRW1wdHkSJQoOZXhpc3RpbmdfZmls'
    'ZXMYByABKAVSDWV4aXN0aW5nRmlsZXMSJQoOZXhpc3RpbmdfYnl0ZXMYCCABKANSDWV4aXN0aW'
    '5nQnl0ZXMSLgoTY2xvdWRfZHJpdmVfd2FybmluZxgJIAEoCFIRY2xvdWREcml2ZVdhcm5pbmcS'
    'KAoQY2xvdWRfZHJpdmVfbmFtZRgKIAEoCVIOY2xvdWREcml2ZU5hbWUSKwoRcmVtb3ZhYmxlX3'
    'dhcm5pbmcYCyABKAhSEHJlbW92YWJsZVdhcm5pbmcSNgoXc3RhbmRhcmRfZm9sZGVyX3dhcm5p'
    'bmcYDCABKAhSFXN0YW5kYXJkRm9sZGVyV2FybmluZxIdCgpmcmVlX2J5dGVzGA0gASgDUglmcm'
    'VlQnl0ZXM=');

@$core.Deprecated('Use updateSharedSpaceConfigRequestDescriptor instead')
const UpdateSharedSpaceConfigRequest$json = {
  '1': 'UpdateSharedSpaceConfigRequest',
  '2': [
    {
      '1': 'enabled',
      '3': 1,
      '4': 1,
      '5': 8,
      '9': 0,
      '10': 'enabled',
      '17': true
    },
    {'1': 'dir', '3': 2, '4': 1, '5': 9, '9': 1, '10': 'dir', '17': true},
    {
      '1': 'sync_mode',
      '3': 3,
      '4': 1,
      '5': 9,
      '9': 2,
      '10': 'syncMode',
      '17': true
    },
    {
      '1': 'sync_interval_minutes',
      '3': 4,
      '4': 1,
      '5': 5,
      '9': 3,
      '10': 'syncIntervalMinutes',
      '17': true
    },
    {
      '1': 'set_excluded_peers',
      '3': 5,
      '4': 1,
      '5': 8,
      '10': 'setExcludedPeers'
    },
    {'1': 'excluded_peers', '3': 6, '4': 3, '5': 9, '10': 'excludedPeers'},
    {
      '1': 'trash_retention_days',
      '3': 7,
      '4': 1,
      '5': 5,
      '9': 4,
      '10': 'trashRetentionDays',
      '17': true
    },
    {
      '1': 'trash_max_bytes',
      '3': 8,
      '4': 1,
      '5': 3,
      '9': 5,
      '10': 'trashMaxBytes',
      '17': true
    },
    {
      '1': 'max_file_bytes',
      '3': 9,
      '4': 1,
      '5': 3,
      '9': 6,
      '10': 'maxFileBytes',
      '17': true
    },
    {
      '1': 'max_files',
      '3': 10,
      '4': 1,
      '5': 5,
      '9': 7,
      '10': 'maxFiles',
      '17': true
    },
  ],
  '8': [
    {'1': '_enabled'},
    {'1': '_dir'},
    {'1': '_sync_mode'},
    {'1': '_sync_interval_minutes'},
    {'1': '_trash_retention_days'},
    {'1': '_trash_max_bytes'},
    {'1': '_max_file_bytes'},
    {'1': '_max_files'},
  ],
};

/// Descriptor for `UpdateSharedSpaceConfigRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateSharedSpaceConfigRequestDescriptor = $convert.base64Decode(
    'Ch5VcGRhdGVTaGFyZWRTcGFjZUNvbmZpZ1JlcXVlc3QSHQoHZW5hYmxlZBgBIAEoCEgAUgdlbm'
    'FibGVkiAEBEhUKA2RpchgCIAEoCUgBUgNkaXKIAQESIAoJc3luY19tb2RlGAMgASgJSAJSCHN5'
    'bmNNb2RliAEBEjcKFXN5bmNfaW50ZXJ2YWxfbWludXRlcxgEIAEoBUgDUhNzeW5jSW50ZXJ2YW'
    'xNaW51dGVziAEBEiwKEnNldF9leGNsdWRlZF9wZWVycxgFIAEoCFIQc2V0RXhjbHVkZWRQZWVy'
    'cxIlCg5leGNsdWRlZF9wZWVycxgGIAMoCVINZXhjbHVkZWRQZWVycxI1ChR0cmFzaF9yZXRlbn'
    'Rpb25fZGF5cxgHIAEoBUgEUhJ0cmFzaFJldGVudGlvbkRheXOIAQESKwoPdHJhc2hfbWF4X2J5'
    'dGVzGAggASgDSAVSDXRyYXNoTWF4Qnl0ZXOIAQESKQoObWF4X2ZpbGVfYnl0ZXMYCSABKANIBl'
    'IMbWF4RmlsZUJ5dGVziAEBEiAKCW1heF9maWxlcxgKIAEoBUgHUghtYXhGaWxlc4gBAUIKCghf'
    'ZW5hYmxlZEIGCgRfZGlyQgwKCl9zeW5jX21vZGVCGAoWX3N5bmNfaW50ZXJ2YWxfbWludXRlc0'
    'IXChVfdHJhc2hfcmV0ZW50aW9uX2RheXNCEgoQX3RyYXNoX21heF9ieXRlc0IRCg9fbWF4X2Zp'
    'bGVfYnl0ZXNCDAoKX21heF9maWxlcw==');

@$core.Deprecated('Use sharedSpaceEntryItemDescriptor instead')
const SharedSpaceEntryItem$json = {
  '1': 'SharedSpaceEntryItem',
  '2': [
    {'1': 'rel_path', '3': 1, '4': 1, '5': 9, '10': 'relPath'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'parent_dir', '3': 3, '4': 1, '5': 9, '10': 'parentDir'},
    {'1': 'local_path', '3': 4, '4': 1, '5': 9, '10': 'localPath'},
    {'1': 'is_dir', '3': 5, '4': 1, '5': 8, '10': 'isDir'},
    {'1': 'size', '3': 6, '4': 1, '5': 3, '10': 'size'},
    {'1': 'mtime_unix', '3': 7, '4': 1, '5': 3, '10': 'mtimeUnix'},
    {'1': 'child_count', '3': 8, '4': 1, '5': 5, '10': 'childCount'},
    {'1': 'sync_status', '3': 9, '4': 1, '5': 9, '10': 'syncStatus'},
    {'1': 'progress', '3': 10, '4': 1, '5': 1, '10': 'progress'},
    {'1': 'status_detail', '3': 11, '4': 1, '5': 9, '10': 'statusDetail'},
    {'1': 'last_device_id', '3': 12, '4': 1, '5': 9, '10': 'lastDeviceId'},
    {'1': 'last_device_name', '3': 13, '4': 1, '5': 9, '10': 'lastDeviceName'},
    {
      '1': 'preview_kind',
      '3': 14,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.FilePreviewKind',
      '10': 'previewKind'
    },
    {'1': 'mime_type', '3': 15, '4': 1, '5': 9, '10': 'mimeType'},
    {'1': 'has_conflict', '3': 16, '4': 1, '5': 8, '10': 'hasConflict'},
    {'1': 'local_exists', '3': 17, '4': 1, '5': 8, '10': 'localExists'},
  ],
};

/// Descriptor for `SharedSpaceEntryItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpaceEntryItemDescriptor = $convert.base64Decode(
    'ChRTaGFyZWRTcGFjZUVudHJ5SXRlbRIZCghyZWxfcGF0aBgBIAEoCVIHcmVsUGF0aBISCgRuYW'
    '1lGAIgASgJUgRuYW1lEh0KCnBhcmVudF9kaXIYAyABKAlSCXBhcmVudERpchIdCgpsb2NhbF9w'
    'YXRoGAQgASgJUglsb2NhbFBhdGgSFQoGaXNfZGlyGAUgASgIUgVpc0RpchISCgRzaXplGAYgAS'
    'gDUgRzaXplEh0KCm10aW1lX3VuaXgYByABKANSCW10aW1lVW5peBIfCgtjaGlsZF9jb3VudBgI'
    'IAEoBVIKY2hpbGRDb3VudBIfCgtzeW5jX3N0YXR1cxgJIAEoCVIKc3luY1N0YXR1cxIaCghwcm'
    '9ncmVzcxgKIAEoAVIIcHJvZ3Jlc3MSIwoNc3RhdHVzX2RldGFpbBgLIAEoCVIMc3RhdHVzRGV0'
    'YWlsEiQKDmxhc3RfZGV2aWNlX2lkGAwgASgJUgxsYXN0RGV2aWNlSWQSKAoQbGFzdF9kZXZpY2'
    'VfbmFtZRgNIAEoCVIObGFzdERldmljZU5hbWUSQQoMcHJldmlld19raW5kGA4gASgOMh4ucGFz'
    'dGVmZXJyeS52MS5GaWxlUHJldmlld0tpbmRSC3ByZXZpZXdLaW5kEhsKCW1pbWVfdHlwZRgPIA'
    'EoCVIIbWltZVR5cGUSIQoMaGFzX2NvbmZsaWN0GBAgASgIUgtoYXNDb25mbGljdBIhCgxsb2Nh'
    'bF9leGlzdHMYESABKAhSC2xvY2FsRXhpc3Rz');

@$core.Deprecated('Use listSharedSpaceEntriesRequestDescriptor instead')
const ListSharedSpaceEntriesRequest$json = {
  '1': 'ListSharedSpaceEntriesRequest',
  '2': [
    {'1': 'parent_dir', '3': 1, '4': 1, '5': 9, '10': 'parentDir'},
    {'1': 'query', '3': 2, '4': 1, '5': 9, '10': 'query'},
  ],
};

/// Descriptor for `ListSharedSpaceEntriesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSharedSpaceEntriesRequestDescriptor =
    $convert.base64Decode(
        'Ch1MaXN0U2hhcmVkU3BhY2VFbnRyaWVzUmVxdWVzdBIdCgpwYXJlbnRfZGlyGAEgASgJUglwYX'
        'JlbnREaXISFAoFcXVlcnkYAiABKAlSBXF1ZXJ5');

@$core.Deprecated('Use listSharedSpaceEntriesResponseDescriptor instead')
const ListSharedSpaceEntriesResponse$json = {
  '1': 'ListSharedSpaceEntriesResponse',
  '2': [
    {'1': 'parent_dir', '3': 1, '4': 1, '5': 9, '10': 'parentDir'},
    {
      '1': 'entries',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpaceEntryItem',
      '10': 'entries'
    },
  ],
};

/// Descriptor for `ListSharedSpaceEntriesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSharedSpaceEntriesResponseDescriptor =
    $convert.base64Decode(
        'Ch5MaXN0U2hhcmVkU3BhY2VFbnRyaWVzUmVzcG9uc2USHQoKcGFyZW50X2RpchgBIAEoCVIJcG'
        'FyZW50RGlyEj0KB2VudHJpZXMYAiADKAsyIy5wYXN0ZWZlcnJ5LnYxLlNoYXJlZFNwYWNlRW50'
        'cnlJdGVtUgdlbnRyaWVz');

@$core.Deprecated('Use importToSharedSpaceRequestDescriptor instead')
const ImportToSharedSpaceRequest$json = {
  '1': 'ImportToSharedSpaceRequest',
  '2': [
    {'1': 'source_paths', '3': 1, '4': 3, '5': 9, '10': 'sourcePaths'},
    {'1': 'target_dir', '3': 2, '4': 1, '5': 9, '10': 'targetDir'},
    {'1': 'conflict_policy', '3': 3, '4': 1, '5': 9, '10': 'conflictPolicy'},
  ],
};

/// Descriptor for `ImportToSharedSpaceRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List importToSharedSpaceRequestDescriptor =
    $convert.base64Decode(
        'ChpJbXBvcnRUb1NoYXJlZFNwYWNlUmVxdWVzdBIhCgxzb3VyY2VfcGF0aHMYASADKAlSC3NvdX'
        'JjZVBhdGhzEh0KCnRhcmdldF9kaXIYAiABKAlSCXRhcmdldERpchInCg9jb25mbGljdF9wb2xp'
        'Y3kYAyABKAlSDmNvbmZsaWN0UG9saWN5');

@$core.Deprecated('Use importToSharedSpaceResponseDescriptor instead')
const ImportToSharedSpaceResponse$json = {
  '1': 'ImportToSharedSpaceResponse',
  '2': [
    {'1': 'imported_count', '3': 1, '4': 1, '5': 5, '10': 'importedCount'},
    {'1': 'conflict_names', '3': 2, '4': 3, '5': 9, '10': 'conflictNames'},
    {'1': 'skipped_names', '3': 3, '4': 3, '5': 9, '10': 'skippedNames'},
  ],
};

/// Descriptor for `ImportToSharedSpaceResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List importToSharedSpaceResponseDescriptor =
    $convert.base64Decode(
        'ChtJbXBvcnRUb1NoYXJlZFNwYWNlUmVzcG9uc2USJQoOaW1wb3J0ZWRfY291bnQYASABKAVSDW'
        'ltcG9ydGVkQ291bnQSJQoOY29uZmxpY3RfbmFtZXMYAiADKAlSDWNvbmZsaWN0TmFtZXMSIwoN'
        'c2tpcHBlZF9uYW1lcxgDIAMoCVIMc2tpcHBlZE5hbWVz');

@$core.Deprecated('Use createSharedSpaceFolderRequestDescriptor instead')
const CreateSharedSpaceFolderRequest$json = {
  '1': 'CreateSharedSpaceFolderRequest',
  '2': [
    {'1': 'parent_dir', '3': 1, '4': 1, '5': 9, '10': 'parentDir'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `CreateSharedSpaceFolderRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createSharedSpaceFolderRequestDescriptor =
    $convert.base64Decode(
        'Ch5DcmVhdGVTaGFyZWRTcGFjZUZvbGRlclJlcXVlc3QSHQoKcGFyZW50X2RpchgBIAEoCVIJcG'
        'FyZW50RGlyEhIKBG5hbWUYAiABKAlSBG5hbWU=');

@$core.Deprecated('Use deleteSharedSpaceEntryRequestDescriptor instead')
const DeleteSharedSpaceEntryRequest$json = {
  '1': 'DeleteSharedSpaceEntryRequest',
  '2': [
    {'1': 'rel_path', '3': 1, '4': 1, '5': 9, '10': 'relPath'},
  ],
};

/// Descriptor for `DeleteSharedSpaceEntryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteSharedSpaceEntryRequestDescriptor =
    $convert.base64Decode(
        'Ch1EZWxldGVTaGFyZWRTcGFjZUVudHJ5UmVxdWVzdBIZCghyZWxfcGF0aBgBIAEoCVIHcmVsUG'
        'F0aA==');

@$core.Deprecated('Use forceDownloadSharedSpaceEntryRequestDescriptor instead')
const ForceDownloadSharedSpaceEntryRequest$json = {
  '1': 'ForceDownloadSharedSpaceEntryRequest',
  '2': [
    {'1': 'rel_path', '3': 1, '4': 1, '5': 9, '10': 'relPath'},
    {'1': 'allow_relay', '3': 2, '4': 1, '5': 8, '10': 'allowRelay'},
  ],
};

/// Descriptor for `ForceDownloadSharedSpaceEntryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List forceDownloadSharedSpaceEntryRequestDescriptor =
    $convert.base64Decode(
        'CiRGb3JjZURvd25sb2FkU2hhcmVkU3BhY2VFbnRyeVJlcXVlc3QSGQoIcmVsX3BhdGgYASABKA'
        'lSB3JlbFBhdGgSHwoLYWxsb3dfcmVsYXkYAiABKAhSCmFsbG93UmVsYXk=');

@$core.Deprecated('Use sharedSpaceTrashItemDescriptor instead')
const SharedSpaceTrashItem$json = {
  '1': 'SharedSpaceTrashItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'rel_path', '3': 2, '4': 1, '5': 9, '10': 'relPath'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'is_dir', '3': 4, '4': 1, '5': 8, '10': 'isDir'},
    {'1': 'size', '3': 5, '4': 1, '5': 3, '10': 'size'},
    {'1': 'deleted_by_id', '3': 6, '4': 1, '5': 9, '10': 'deletedById'},
    {'1': 'deleted_by_name', '3': 7, '4': 1, '5': 9, '10': 'deletedByName'},
    {'1': 'deleted_at_unix', '3': 8, '4': 1, '5': 3, '10': 'deletedAtUnix'},
    {'1': 'expires_at_unix', '3': 9, '4': 1, '5': 3, '10': 'expiresAtUnix'},
    {'1': 'trash_path', '3': 10, '4': 1, '5': 9, '10': 'trashPath'},
  ],
};

/// Descriptor for `SharedSpaceTrashItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpaceTrashItemDescriptor = $convert.base64Decode(
    'ChRTaGFyZWRTcGFjZVRyYXNoSXRlbRIOCgJpZBgBIAEoCVICaWQSGQoIcmVsX3BhdGgYAiABKA'
    'lSB3JlbFBhdGgSEgoEbmFtZRgDIAEoCVIEbmFtZRIVCgZpc19kaXIYBCABKAhSBWlzRGlyEhIK'
    'BHNpemUYBSABKANSBHNpemUSIgoNZGVsZXRlZF9ieV9pZBgGIAEoCVILZGVsZXRlZEJ5SWQSJg'
    'oPZGVsZXRlZF9ieV9uYW1lGAcgASgJUg1kZWxldGVkQnlOYW1lEiYKD2RlbGV0ZWRfYXRfdW5p'
    'eBgIIAEoA1INZGVsZXRlZEF0VW5peBImCg9leHBpcmVzX2F0X3VuaXgYCSABKANSDWV4cGlyZX'
    'NBdFVuaXgSHQoKdHJhc2hfcGF0aBgKIAEoCVIJdHJhc2hQYXRo');

@$core.Deprecated('Use listSharedSpaceTrashResponseDescriptor instead')
const ListSharedSpaceTrashResponse$json = {
  '1': 'ListSharedSpaceTrashResponse',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpaceTrashItem',
      '10': 'items'
    },
    {'1': 'total_bytes', '3': 2, '4': 1, '5': 3, '10': 'totalBytes'},
  ],
};

/// Descriptor for `ListSharedSpaceTrashResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSharedSpaceTrashResponseDescriptor =
    $convert.base64Decode(
        'ChxMaXN0U2hhcmVkU3BhY2VUcmFzaFJlc3BvbnNlEjkKBWl0ZW1zGAEgAygLMiMucGFzdGVmZX'
        'JyeS52MS5TaGFyZWRTcGFjZVRyYXNoSXRlbVIFaXRlbXMSHwoLdG90YWxfYnl0ZXMYAiABKANS'
        'CnRvdGFsQnl0ZXM=');

@$core.Deprecated('Use sharedSpaceTrashRefDescriptor instead')
const SharedSpaceTrashRef$json = {
  '1': 'SharedSpaceTrashRef',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `SharedSpaceTrashRef`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpaceTrashRefDescriptor = $convert
    .base64Decode('ChNTaGFyZWRTcGFjZVRyYXNoUmVmEg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use sharedSpaceEventItemDescriptor instead')
const SharedSpaceEventItem$json = {
  '1': 'SharedSpaceEventItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'at_unix', '3': 2, '4': 1, '5': 3, '10': 'atUnix'},
    {'1': 'kind', '3': 3, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'rel_path', '3': 4, '4': 1, '5': 9, '10': 'relPath'},
    {'1': 'peer_name', '3': 5, '4': 1, '5': 9, '10': 'peerName'},
    {'1': 'message', '3': 6, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `SharedSpaceEventItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpaceEventItemDescriptor = $convert.base64Decode(
    'ChRTaGFyZWRTcGFjZUV2ZW50SXRlbRIOCgJpZBgBIAEoA1ICaWQSFwoHYXRfdW5peBgCIAEoA1'
    'IGYXRVbml4EhIKBGtpbmQYAyABKAlSBGtpbmQSGQoIcmVsX3BhdGgYBCABKAlSB3JlbFBhdGgS'
    'GwoJcGVlcl9uYW1lGAUgASgJUghwZWVyTmFtZRIYCgdtZXNzYWdlGAYgASgJUgdtZXNzYWdl');

@$core.Deprecated('Use listSharedSpaceEventsRequestDescriptor instead')
const ListSharedSpaceEventsRequest$json = {
  '1': 'ListSharedSpaceEventsRequest',
  '2': [
    {'1': 'limit', '3': 1, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `ListSharedSpaceEventsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSharedSpaceEventsRequestDescriptor =
    $convert.base64Decode(
        'ChxMaXN0U2hhcmVkU3BhY2VFdmVudHNSZXF1ZXN0EhQKBWxpbWl0GAEgASgFUgVsaW1pdA==');

@$core.Deprecated('Use listSharedSpaceEventsResponseDescriptor instead')
const ListSharedSpaceEventsResponse$json = {
  '1': 'ListSharedSpaceEventsResponse',
  '2': [
    {
      '1': 'events',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpaceEventItem',
      '10': 'events'
    },
  ],
};

/// Descriptor for `ListSharedSpaceEventsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSharedSpaceEventsResponseDescriptor =
    $convert.base64Decode(
        'Ch1MaXN0U2hhcmVkU3BhY2VFdmVudHNSZXNwb25zZRI7CgZldmVudHMYASADKAsyIy5wYXN0ZW'
        'ZlcnJ5LnYxLlNoYXJlZFNwYWNlRXZlbnRJdGVtUgZldmVudHM=');

@$core.Deprecated('Use resolveSharedSpaceConflictRequestDescriptor instead')
const ResolveSharedSpaceConflictRequest$json = {
  '1': 'ResolveSharedSpaceConflictRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'action', '3': 2, '4': 1, '5': 9, '10': 'action'},
  ],
};

/// Descriptor for `ResolveSharedSpaceConflictRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveSharedSpaceConflictRequestDescriptor =
    $convert.base64Decode(
        'CiFSZXNvbHZlU2hhcmVkU3BhY2VDb25mbGljdFJlcXVlc3QSDgoCaWQYASABKAlSAmlkEhYKBm'
        'FjdGlvbhgCIAEoCVIGYWN0aW9u');

@$core
    .Deprecated('Use confirmSharedSpaceCircuitBreakerRequestDescriptor instead')
const ConfirmSharedSpaceCircuitBreakerRequest$json = {
  '1': 'ConfirmSharedSpaceCircuitBreakerRequest',
  '2': [
    {'1': 'confirm_delete', '3': 1, '4': 1, '5': 8, '10': 'confirmDelete'},
  ],
};

/// Descriptor for `ConfirmSharedSpaceCircuitBreakerRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmSharedSpaceCircuitBreakerRequestDescriptor =
    $convert.base64Decode(
        'CidDb25maXJtU2hhcmVkU3BhY2VDaXJjdWl0QnJlYWtlclJlcXVlc3QSJQoOY29uZmlybV9kZW'
        'xldGUYASABKAhSDWNvbmZpcm1EZWxldGU=');
