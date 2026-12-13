// This is a generated file - do not edit.
//
// Generated from pasteferry/v1/wire.proto.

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

@$core.Deprecated('Use compressionDescriptor instead')
const Compression$json = {
  '1': 'Compression',
  '2': [
    {'1': 'COMPRESSION_UNSPECIFIED', '2': 0},
    {'1': 'COMPRESSION_NONE', '2': 1},
    {'1': 'COMPRESSION_ZSTD', '2': 2},
  ],
};

/// Descriptor for `Compression`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List compressionDescriptor = $convert.base64Decode(
    'CgtDb21wcmVzc2lvbhIbChdDT01QUkVTU0lPTl9VTlNQRUNJRklFRBAAEhQKEENPTVBSRVNTSU'
    '9OX05PTkUQARIUChBDT01QUkVTU0lPTl9aU1REEAI=');

@$core.Deprecated('Use packagingDescriptor instead')
const Packaging$json = {
  '1': 'Packaging',
  '2': [
    {'1': 'PACKAGING_UNSPECIFIED', '2': 0},
    {'1': 'PACKAGING_RAW', '2': 1},
    {'1': 'PACKAGING_TAR', '2': 2},
  ],
};

/// Descriptor for `Packaging`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List packagingDescriptor = $convert.base64Decode(
    'CglQYWNrYWdpbmcSGQoVUEFDS0FHSU5HX1VOU1BFQ0lGSUVEEAASEQoNUEFDS0FHSU5HX1JBVx'
    'ABEhEKDVBBQ0tBR0lOR19UQVIQAg==');

@$core.Deprecated('Use signedDescriptor instead')
const Signed$json = {
  '1': 'Signed',
  '2': [
    {'1': 'payload', '3': 1, '4': 1, '5': 12, '10': 'payload'},
    {'1': 'signature', '3': 2, '4': 1, '5': 12, '10': 'signature'},
    {'1': 'from_device_id', '3': 3, '4': 1, '5': 9, '10': 'fromDeviceId'},
  ],
};

/// Descriptor for `Signed`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signedDescriptor = $convert.base64Decode(
    'CgZTaWduZWQSGAoHcGF5bG9hZBgBIAEoDFIHcGF5bG9hZBIcCglzaWduYXR1cmUYAiABKAxSCX'
    'NpZ25hdHVyZRIkCg5mcm9tX2RldmljZV9pZBgDIAEoCVIMZnJvbURldmljZUlk');

@$core.Deprecated('Use signalMessageDescriptor instead')
const SignalMessage$json = {
  '1': 'SignalMessage',
  '2': [
    {'1': 'timestamp_unix', '3': 1, '4': 1, '5': 3, '10': 'timestampUnix'},
    {'1': 'nonce', '3': 2, '4': 1, '5': 12, '10': 'nonce'},
    {'1': 'to_device_id', '3': 3, '4': 1, '5': 9, '10': 'toDeviceId'},
    {
      '1': 'connection_attempt_id',
      '3': 4,
      '4': 1,
      '5': 9,
      '10': 'connectionAttemptId'
    },
    {'1': 'official_relay', '3': 5, '4': 1, '5': 8, '10': 'officialRelay'},
    {'1': 'gateway_capable', '3': 6, '4': 1, '5': 8, '10': 'gatewayCapable'},
    {'1': 'relay_denial_code', '3': 7, '4': 1, '5': 9, '10': 'relayDenialCode'},
    {
      '1': 'offer',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SdpOffer',
      '9': 0,
      '10': 'offer'
    },
    {
      '1': 'answer',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SdpAnswer',
      '9': 0,
      '10': 'answer'
    },
    {
      '1': 'candidate',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.IceCandidate',
      '9': 0,
      '10': 'candidate'
    },
    {
      '1': 'ping',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.Ping',
      '9': 0,
      '10': 'ping'
    },
    {
      '1': 'lan_hello',
      '3': 14,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.LanHello',
      '9': 0,
      '10': 'lanHello'
    },
    {
      '1': 'retry_direct',
      '3': 15,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.RetryDirect',
      '9': 0,
      '10': 'retryDirect'
    },
    {
      '1': 'pair_intent',
      '3': 16,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.PairIntent',
      '9': 0,
      '10': 'pairIntent'
    },
    {
      '1': 'friend_confirm',
      '3': 17,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.FriendConfirm',
      '9': 0,
      '10': 'friendConfirm'
    },
    {
      '1': 'stranger_hello',
      '3': 18,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.StrangerHello',
      '9': 0,
      '10': 'strangerHello'
    },
    {
      '1': 'friend_remove',
      '3': 19,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.FriendRemove',
      '9': 0,
      '10': 'friendRemove'
    },
  ],
  '8': [
    {'1': 'payload'},
  ],
};

/// Descriptor for `SignalMessage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signalMessageDescriptor = $convert.base64Decode(
    'Cg1TaWduYWxNZXNzYWdlEiUKDnRpbWVzdGFtcF91bml4GAEgASgDUg10aW1lc3RhbXBVbml4Eh'
    'QKBW5vbmNlGAIgASgMUgVub25jZRIgCgx0b19kZXZpY2VfaWQYAyABKAlSCnRvRGV2aWNlSWQS'
    'MgoVY29ubmVjdGlvbl9hdHRlbXB0X2lkGAQgASgJUhNjb25uZWN0aW9uQXR0ZW1wdElkEiUKDm'
    '9mZmljaWFsX3JlbGF5GAUgASgIUg1vZmZpY2lhbFJlbGF5EicKD2dhdGV3YXlfY2FwYWJsZRgG'
    'IAEoCFIOZ2F0ZXdheUNhcGFibGUSKgoRcmVsYXlfZGVuaWFsX2NvZGUYByABKAlSD3JlbGF5RG'
    'VuaWFsQ29kZRIvCgVvZmZlchgKIAEoCzIXLnBhc3RlZmVycnkudjEuU2RwT2ZmZXJIAFIFb2Zm'
    'ZXISMgoGYW5zd2VyGAsgASgLMhgucGFzdGVmZXJyeS52MS5TZHBBbnN3ZXJIAFIGYW5zd2VyEj'
    'sKCWNhbmRpZGF0ZRgMIAEoCzIbLnBhc3RlZmVycnkudjEuSWNlQ2FuZGlkYXRlSABSCWNhbmRp'
    'ZGF0ZRIpCgRwaW5nGA0gASgLMhMucGFzdGVmZXJyeS52MS5QaW5nSABSBHBpbmcSNgoJbGFuX2'
    'hlbGxvGA4gASgLMhcucGFzdGVmZXJyeS52MS5MYW5IZWxsb0gAUghsYW5IZWxsbxI/CgxyZXRy'
    'eV9kaXJlY3QYDyABKAsyGi5wYXN0ZWZlcnJ5LnYxLlJldHJ5RGlyZWN0SABSC3JldHJ5RGlyZW'
    'N0EjwKC3BhaXJfaW50ZW50GBAgASgLMhkucGFzdGVmZXJyeS52MS5QYWlySW50ZW50SABSCnBh'
    'aXJJbnRlbnQSRQoOZnJpZW5kX2NvbmZpcm0YESABKAsyHC5wYXN0ZWZlcnJ5LnYxLkZyaWVuZE'
    'NvbmZpcm1IAFINZnJpZW5kQ29uZmlybRJFCg5zdHJhbmdlcl9oZWxsbxgSIAEoCzIcLnBhc3Rl'
    'ZmVycnkudjEuU3RyYW5nZXJIZWxsb0gAUg1zdHJhbmdlckhlbGxvEkIKDWZyaWVuZF9yZW1vdm'
    'UYEyABKAsyGy5wYXN0ZWZlcnJ5LnYxLkZyaWVuZFJlbW92ZUgAUgxmcmllbmRSZW1vdmVCCQoH'
    'cGF5bG9hZA==');

@$core.Deprecated('Use pairIntentDescriptor instead')
const PairIntent$json = {
  '1': 'PairIntent',
  '2': [
    {'1': 'intent', '3': 1, '4': 1, '5': 9, '10': 'intent'},
    {
      '1': 'card',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.FriendCard',
      '10': 'card'
    },
  ],
};

/// Descriptor for `PairIntent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pairIntentDescriptor = $convert.base64Decode(
    'CgpQYWlySW50ZW50EhYKBmludGVudBgBIAEoCVIGaW50ZW50Ei0KBGNhcmQYAiABKAsyGS5wYX'
    'N0ZWZlcnJ5LnYxLkZyaWVuZENhcmRSBGNhcmQ=');

@$core.Deprecated('Use friendConfirmDescriptor instead')
const FriendConfirm$json = {
  '1': 'FriendConfirm',
  '2': [
    {'1': 'accepted', '3': 1, '4': 1, '5': 8, '10': 'accepted'},
  ],
};

/// Descriptor for `FriendConfirm`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List friendConfirmDescriptor = $convert.base64Decode(
    'Cg1GcmllbmRDb25maXJtEhoKCGFjY2VwdGVkGAEgASgIUghhY2NlcHRlZA==');

@$core.Deprecated('Use strangerHelloDescriptor instead')
const StrangerHello$json = {
  '1': 'StrangerHello',
  '2': [
    {
      '1': 'card',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.FriendCard',
      '10': 'card'
    },
    {'1': 'reply', '3': 2, '4': 1, '5': 8, '10': 'reply'},
  ],
};

/// Descriptor for `StrangerHello`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List strangerHelloDescriptor = $convert.base64Decode(
    'Cg1TdHJhbmdlckhlbGxvEi0KBGNhcmQYASABKAsyGS5wYXN0ZWZlcnJ5LnYxLkZyaWVuZENhcm'
    'RSBGNhcmQSFAoFcmVwbHkYAiABKAhSBXJlcGx5');

@$core.Deprecated('Use retryDirectDescriptor instead')
const RetryDirect$json = {
  '1': 'RetryDirect',
};

/// Descriptor for `RetryDirect`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List retryDirectDescriptor =
    $convert.base64Decode('CgtSZXRyeURpcmVjdA==');

@$core.Deprecated('Use sdpOfferDescriptor instead')
const SdpOffer$json = {
  '1': 'SdpOffer',
  '2': [
    {'1': 'sdp', '3': 1, '4': 1, '5': 9, '10': 'sdp'},
    {'1': 'dtls_fingerprint', '3': 2, '4': 1, '5': 9, '10': 'dtlsFingerprint'},
    {'1': 'answerer_waits', '3': 3, '4': 1, '5': 8, '10': 'answererWaits'},
  ],
};

/// Descriptor for `SdpOffer`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sdpOfferDescriptor = $convert.base64Decode(
    'CghTZHBPZmZlchIQCgNzZHAYASABKAlSA3NkcBIpChBkdGxzX2ZpbmdlcnByaW50GAIgASgJUg'
    '9kdGxzRmluZ2VycHJpbnQSJQoOYW5zd2VyZXJfd2FpdHMYAyABKAhSDWFuc3dlcmVyV2FpdHM=');

@$core.Deprecated('Use sdpAnswerDescriptor instead')
const SdpAnswer$json = {
  '1': 'SdpAnswer',
  '2': [
    {'1': 'sdp', '3': 1, '4': 1, '5': 9, '10': 'sdp'},
    {'1': 'dtls_fingerprint', '3': 2, '4': 1, '5': 9, '10': 'dtlsFingerprint'},
  ],
};

/// Descriptor for `SdpAnswer`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sdpAnswerDescriptor = $convert.base64Decode(
    'CglTZHBBbnN3ZXISEAoDc2RwGAEgASgJUgNzZHASKQoQZHRsc19maW5nZXJwcmludBgCIAEoCV'
    'IPZHRsc0ZpbmdlcnByaW50');

@$core.Deprecated('Use iceCandidateDescriptor instead')
const IceCandidate$json = {
  '1': 'IceCandidate',
  '2': [
    {'1': 'candidate', '3': 1, '4': 1, '5': 9, '10': 'candidate'},
    {'1': 'sdp_mid', '3': 2, '4': 1, '5': 9, '10': 'sdpMid'},
    {'1': 'sdp_mline_index', '3': 3, '4': 1, '5': 13, '10': 'sdpMlineIndex'},
  ],
};

/// Descriptor for `IceCandidate`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List iceCandidateDescriptor = $convert.base64Decode(
    'CgxJY2VDYW5kaWRhdGUSHAoJY2FuZGlkYXRlGAEgASgJUgljYW5kaWRhdGUSFwoHc2RwX21pZB'
    'gCIAEoCVIGc2RwTWlkEiYKD3NkcF9tbGluZV9pbmRleBgDIAEoDVINc2RwTWxpbmVJbmRleA==');

@$core.Deprecated('Use pingDescriptor instead')
const Ping$json = {
  '1': 'Ping',
  '2': [
    {'1': 'sent_at_unix', '3': 1, '4': 1, '5': 3, '10': 'sentAtUnix'},
  ],
};

/// Descriptor for `Ping`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pingDescriptor = $convert
    .base64Decode('CgRQaW5nEiAKDHNlbnRfYXRfdW5peBgBIAEoA1IKc2VudEF0VW5peA==');

@$core.Deprecated('Use clientHelloDescriptor instead')
const ClientHello$json = {
  '1': 'ClientHello',
  '2': [
    {'1': 'device_id', '3': 1, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'device_name', '3': 2, '4': 1, '5': 9, '10': 'deviceName'},
    {'1': 'platform', '3': 3, '4': 1, '5': 9, '10': 'platform'},
    {'1': 'public_key', '3': 4, '4': 1, '5': 12, '10': 'publicKey'},
    {'1': 'signature', '3': 5, '4': 1, '5': 12, '10': 'signature'},
    {'1': 'paired_device_ids', '3': 6, '4': 3, '5': 9, '10': 'pairedDeviceIds'},
  ],
};

/// Descriptor for `ClientHello`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clientHelloDescriptor = $convert.base64Decode(
    'CgtDbGllbnRIZWxsbxIbCglkZXZpY2VfaWQYASABKAlSCGRldmljZUlkEh8KC2RldmljZV9uYW'
    '1lGAIgASgJUgpkZXZpY2VOYW1lEhoKCHBsYXRmb3JtGAMgASgJUghwbGF0Zm9ybRIdCgpwdWJs'
    'aWNfa2V5GAQgASgMUglwdWJsaWNLZXkSHAoJc2lnbmF0dXJlGAUgASgMUglzaWduYXR1cmUSKg'
    'oRcGFpcmVkX2RldmljZV9pZHMYBiADKAlSD3BhaXJlZERldmljZUlkcw==');

@$core.Deprecated('Use serverHelloDescriptor instead')
const ServerHello$json = {
  '1': 'ServerHello',
  '2': [
    {'1': 'challenge', '3': 1, '4': 1, '5': 12, '10': 'challenge'},
    {
      '1': 'ice_servers',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.IceServer',
      '10': 'iceServers'
    },
    {'1': 'server_time_unix', '3': 3, '4': 1, '5': 3, '10': 'serverTimeUnix'},
  ],
};

/// Descriptor for `ServerHello`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverHelloDescriptor = $convert.base64Decode(
    'CgtTZXJ2ZXJIZWxsbxIcCgljaGFsbGVuZ2UYASABKAxSCWNoYWxsZW5nZRI5CgtpY2Vfc2Vydm'
    'VycxgCIAMoCzIYLnBhc3RlZmVycnkudjEuSWNlU2VydmVyUgppY2VTZXJ2ZXJzEigKEHNlcnZl'
    'cl90aW1lX3VuaXgYAyABKANSDnNlcnZlclRpbWVVbml4');

@$core.Deprecated('Use iceServerDescriptor instead')
const IceServer$json = {
  '1': 'IceServer',
  '2': [
    {'1': 'urls', '3': 1, '4': 3, '5': 9, '10': 'urls'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'credential', '3': 3, '4': 1, '5': 9, '10': 'credential'},
    {'1': 'expires_at_unix', '3': 4, '4': 1, '5': 3, '10': 'expiresAtUnix'},
  ],
};

/// Descriptor for `IceServer`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List iceServerDescriptor = $convert.base64Decode(
    'CglJY2VTZXJ2ZXISEgoEdXJscxgBIAMoCVIEdXJscxIaCgh1c2VybmFtZRgCIAEoCVIIdXNlcm'
    '5hbWUSHgoKY3JlZGVudGlhbBgDIAEoCVIKY3JlZGVudGlhbBImCg9leHBpcmVzX2F0X3VuaXgY'
    'BCABKANSDWV4cGlyZXNBdFVuaXg=');

@$core.Deprecated('Use peerPresenceDescriptor instead')
const PeerPresence$json = {
  '1': 'PeerPresence',
  '2': [
    {'1': 'device_id', '3': 1, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'online', '3': 2, '4': 1, '5': 8, '10': 'online'},
  ],
};

/// Descriptor for `PeerPresence`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List peerPresenceDescriptor = $convert.base64Decode(
    'CgxQZWVyUHJlc2VuY2USGwoJZGV2aWNlX2lkGAEgASgJUghkZXZpY2VJZBIWCgZvbmxpbmUYAi'
    'ABKAhSBm9ubGluZQ==');

@$core.Deprecated('Use pairingCreateRequestDescriptor instead')
const PairingCreateRequest$json = {
  '1': 'PairingCreateRequest',
  '2': [
    {'1': 'device_name', '3': 1, '4': 1, '5': 9, '10': 'deviceName'},
    {'1': 'public_key', '3': 2, '4': 1, '5': 12, '10': 'publicKey'},
  ],
};

/// Descriptor for `PairingCreateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pairingCreateRequestDescriptor = $convert.base64Decode(
    'ChRQYWlyaW5nQ3JlYXRlUmVxdWVzdBIfCgtkZXZpY2VfbmFtZRgBIAEoCVIKZGV2aWNlTmFtZR'
    'IdCgpwdWJsaWNfa2V5GAIgASgMUglwdWJsaWNLZXk=');

@$core.Deprecated('Use pairingCreateResponseDescriptor instead')
const PairingCreateResponse$json = {
  '1': 'PairingCreateResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
    {'1': 'expires_at_unix', '3': 2, '4': 1, '5': 3, '10': 'expiresAtUnix'},
  ],
};

/// Descriptor for `PairingCreateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pairingCreateResponseDescriptor = $convert.base64Decode(
    'ChVQYWlyaW5nQ3JlYXRlUmVzcG9uc2USEgoEY29kZRgBIAEoCVIEY29kZRImCg9leHBpcmVzX2'
    'F0X3VuaXgYAiABKANSDWV4cGlyZXNBdFVuaXg=');

@$core.Deprecated('Use pairingRedeemRequestDescriptor instead')
const PairingRedeemRequest$json = {
  '1': 'PairingRedeemRequest',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
    {'1': 'device_id', '3': 2, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'device_name', '3': 3, '4': 1, '5': 9, '10': 'deviceName'},
    {'1': 'public_key', '3': 4, '4': 1, '5': 12, '10': 'publicKey'},
  ],
};

/// Descriptor for `PairingRedeemRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pairingRedeemRequestDescriptor = $convert.base64Decode(
    'ChRQYWlyaW5nUmVkZWVtUmVxdWVzdBISCgRjb2RlGAEgASgJUgRjb2RlEhsKCWRldmljZV9pZB'
    'gCIAEoCVIIZGV2aWNlSWQSHwoLZGV2aWNlX25hbWUYAyABKAlSCmRldmljZU5hbWUSHQoKcHVi'
    'bGljX2tleRgEIAEoDFIJcHVibGljS2V5');

@$core.Deprecated('Use pairingRedeemResponseDescriptor instead')
const PairingRedeemResponse$json = {
  '1': 'PairingRedeemResponse',
  '2': [
    {'1': 'peer_device_id', '3': 1, '4': 1, '5': 9, '10': 'peerDeviceId'},
    {'1': 'peer_device_name', '3': 2, '4': 1, '5': 9, '10': 'peerDeviceName'},
    {'1': 'peer_platform', '3': 3, '4': 1, '5': 9, '10': 'peerPlatform'},
    {'1': 'peer_public_key', '3': 4, '4': 1, '5': 12, '10': 'peerPublicKey'},
  ],
};

/// Descriptor for `PairingRedeemResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pairingRedeemResponseDescriptor = $convert.base64Decode(
    'ChVQYWlyaW5nUmVkZWVtUmVzcG9uc2USJAoOcGVlcl9kZXZpY2VfaWQYASABKAlSDHBlZXJEZX'
    'ZpY2VJZBIoChBwZWVyX2RldmljZV9uYW1lGAIgASgJUg5wZWVyRGV2aWNlTmFtZRIjCg1wZWVy'
    'X3BsYXRmb3JtGAMgASgJUgxwZWVyUGxhdGZvcm0SJgoPcGVlcl9wdWJsaWNfa2V5GAQgASgMUg'
    '1wZWVyUHVibGljS2V5');

@$core.Deprecated('Use pairingRedeemedDescriptor instead')
const PairingRedeemed$json = {
  '1': 'PairingRedeemed',
  '2': [
    {'1': 'peer_device_id', '3': 1, '4': 1, '5': 9, '10': 'peerDeviceId'},
    {'1': 'peer_device_name', '3': 2, '4': 1, '5': 9, '10': 'peerDeviceName'},
    {'1': 'peer_platform', '3': 3, '4': 1, '5': 9, '10': 'peerPlatform'},
    {'1': 'peer_public_key', '3': 4, '4': 1, '5': 12, '10': 'peerPublicKey'},
  ],
};

/// Descriptor for `PairingRedeemed`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pairingRedeemedDescriptor = $convert.base64Decode(
    'Cg9QYWlyaW5nUmVkZWVtZWQSJAoOcGVlcl9kZXZpY2VfaWQYASABKAlSDHBlZXJEZXZpY2VJZB'
    'IoChBwZWVyX2RldmljZV9uYW1lGAIgASgJUg5wZWVyRGV2aWNlTmFtZRIjCg1wZWVyX3BsYXRm'
    'b3JtGAMgASgJUgxwZWVyUGxhdGZvcm0SJgoPcGVlcl9wdWJsaWNfa2V5GAQgASgMUg1wZWVyUH'
    'VibGljS2V5');

@$core.Deprecated('Use iceConfigDescriptor instead')
const IceConfig$json = {
  '1': 'IceConfig',
  '2': [
    {
      '1': 'ice_servers',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.IceServer',
      '10': 'iceServers'
    },
  ],
};

/// Descriptor for `IceConfig`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List iceConfigDescriptor = $convert.base64Decode(
    'CglJY2VDb25maWcSOQoLaWNlX3NlcnZlcnMYASADKAsyGC5wYXN0ZWZlcnJ5LnYxLkljZVNlcn'
    'ZlclIKaWNlU2VydmVycw==');

@$core.Deprecated('Use serverEnvelopeDescriptor instead')
const ServerEnvelope$json = {
  '1': 'ServerEnvelope',
  '2': [
    {
      '1': 'hello',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.ServerHello',
      '9': 0,
      '10': 'hello'
    },
    {
      '1': 'forwarded',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.Signed',
      '9': 0,
      '10': 'forwarded'
    },
    {
      '1': 'presence',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.PeerPresence',
      '9': 0,
      '10': 'presence'
    },
    {
      '1': 'pairing_created',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.PairingCreateResponse',
      '9': 0,
      '10': 'pairingCreated'
    },
    {
      '1': 'pairing_redeemed_result',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.PairingRedeemResponse',
      '9': 0,
      '10': 'pairingRedeemedResult'
    },
    {
      '1': 'pairing_redeemed',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.PairingRedeemed',
      '9': 0,
      '10': 'pairingRedeemed'
    },
    {
      '1': 'error',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.ServerError',
      '9': 0,
      '10': 'error'
    },
    {
      '1': 'ice_config',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.IceConfig',
      '9': 0,
      '10': 'iceConfig'
    },
  ],
  '8': [
    {'1': 'payload'},
  ],
};

/// Descriptor for `ServerEnvelope`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverEnvelopeDescriptor = $convert.base64Decode(
    'Cg5TZXJ2ZXJFbnZlbG9wZRIyCgVoZWxsbxgBIAEoCzIaLnBhc3RlZmVycnkudjEuU2VydmVySG'
    'VsbG9IAFIFaGVsbG8SNQoJZm9yd2FyZGVkGAIgASgLMhUucGFzdGVmZXJyeS52MS5TaWduZWRI'
    'AFIJZm9yd2FyZGVkEjkKCHByZXNlbmNlGAMgASgLMhsucGFzdGVmZXJyeS52MS5QZWVyUHJlc2'
    'VuY2VIAFIIcHJlc2VuY2USTwoPcGFpcmluZ19jcmVhdGVkGAQgASgLMiQucGFzdGVmZXJyeS52'
    'MS5QYWlyaW5nQ3JlYXRlUmVzcG9uc2VIAFIOcGFpcmluZ0NyZWF0ZWQSXgoXcGFpcmluZ19yZW'
    'RlZW1lZF9yZXN1bHQYBSABKAsyJC5wYXN0ZWZlcnJ5LnYxLlBhaXJpbmdSZWRlZW1SZXNwb25z'
    'ZUgAUhVwYWlyaW5nUmVkZWVtZWRSZXN1bHQSSwoQcGFpcmluZ19yZWRlZW1lZBgGIAEoCzIeLn'
    'Bhc3RlZmVycnkudjEuUGFpcmluZ1JlZGVlbWVkSABSD3BhaXJpbmdSZWRlZW1lZBIyCgVlcnJv'
    'chgHIAEoCzIaLnBhc3RlZmVycnkudjEuU2VydmVyRXJyb3JIAFIFZXJyb3ISOQoKaWNlX2Nvbm'
    'ZpZxgIIAEoCzIYLnBhc3RlZmVycnkudjEuSWNlQ29uZmlnSABSCWljZUNvbmZpZ0IJCgdwYXls'
    'b2Fk');

@$core.Deprecated('Use clientEnvelopeDescriptor instead')
const ClientEnvelope$json = {
  '1': 'ClientEnvelope',
  '2': [
    {
      '1': 'hello',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.ClientHello',
      '9': 0,
      '10': 'hello'
    },
    {
      '1': 'forward',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.Signed',
      '9': 0,
      '10': 'forward'
    },
    {
      '1': 'pairing_create',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.PairingCreateRequest',
      '9': 0,
      '10': 'pairingCreate'
    },
    {
      '1': 'pairing_redeem',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.PairingRedeemRequest',
      '9': 0,
      '10': 'pairingRedeem'
    },
  ],
  '8': [
    {'1': 'payload'},
  ],
};

/// Descriptor for `ClientEnvelope`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clientEnvelopeDescriptor = $convert.base64Decode(
    'Cg5DbGllbnRFbnZlbG9wZRIyCgVoZWxsbxgBIAEoCzIaLnBhc3RlZmVycnkudjEuQ2xpZW50SG'
    'VsbG9IAFIFaGVsbG8SMQoHZm9yd2FyZBgCIAEoCzIVLnBhc3RlZmVycnkudjEuU2lnbmVkSABS'
    'B2ZvcndhcmQSTAoOcGFpcmluZ19jcmVhdGUYAyABKAsyIy5wYXN0ZWZlcnJ5LnYxLlBhaXJpbm'
    'dDcmVhdGVSZXF1ZXN0SABSDXBhaXJpbmdDcmVhdGUSTAoOcGFpcmluZ19yZWRlZW0YBCABKAsy'
    'Iy5wYXN0ZWZlcnJ5LnYxLlBhaXJpbmdSZWRlZW1SZXF1ZXN0SABSDXBhaXJpbmdSZWRlZW1CCQ'
    'oHcGF5bG9hZA==');

@$core.Deprecated('Use serverErrorDescriptor instead')
const ServerError$json = {
  '1': 'ServerError',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `ServerError`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverErrorDescriptor = $convert.base64Decode(
    'CgtTZXJ2ZXJFcnJvchISCgRjb2RlGAEgASgJUgRjb2RlEhgKB21lc3NhZ2UYAiABKAlSB21lc3'
    'NhZ2U=');

@$core.Deprecated('Use lanPacketDescriptor instead')
const LanPacket$json = {
  '1': 'LanPacket',
  '2': [
    {
      '1': 'signal',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.Signed',
      '9': 0,
      '10': 'signal'
    },
    {
      '1': 'pair_request',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.LanPairSigned',
      '9': 0,
      '10': 'pairRequest'
    },
    {
      '1': 'pair_response',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.LanPairSigned',
      '9': 0,
      '10': 'pairResponse'
    },
    {
      '1': 'pair_reject',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.LanPairReject',
      '9': 0,
      '10': 'pairReject'
    },
    {
      '1': 'nearby_request',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.LanPairSigned',
      '9': 0,
      '10': 'nearbyRequest'
    },
    {
      '1': 'nearby_ping',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.LanNearbyPing',
      '9': 0,
      '10': 'nearbyPing'
    },
    {
      '1': 'stranger_request',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.LanPairSigned',
      '9': 0,
      '10': 'strangerRequest'
    },
  ],
  '8': [
    {'1': 'payload'},
  ],
};

/// Descriptor for `LanPacket`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lanPacketDescriptor = $convert.base64Decode(
    'CglMYW5QYWNrZXQSLwoGc2lnbmFsGAEgASgLMhUucGFzdGVmZXJyeS52MS5TaWduZWRIAFIGc2'
    'lnbmFsEkEKDHBhaXJfcmVxdWVzdBgCIAEoCzIcLnBhc3RlZmVycnkudjEuTGFuUGFpclNpZ25l'
    'ZEgAUgtwYWlyUmVxdWVzdBJDCg1wYWlyX3Jlc3BvbnNlGAMgASgLMhwucGFzdGVmZXJyeS52MS'
    '5MYW5QYWlyU2lnbmVkSABSDHBhaXJSZXNwb25zZRI/CgtwYWlyX3JlamVjdBgEIAEoCzIcLnBh'
    'c3RlZmVycnkudjEuTGFuUGFpclJlamVjdEgAUgpwYWlyUmVqZWN0EkUKDm5lYXJieV9yZXF1ZX'
    'N0GAUgASgLMhwucGFzdGVmZXJyeS52MS5MYW5QYWlyU2lnbmVkSABSDW5lYXJieVJlcXVlc3QS'
    'PwoLbmVhcmJ5X3BpbmcYBiABKAsyHC5wYXN0ZWZlcnJ5LnYxLkxhbk5lYXJieVBpbmdIAFIKbm'
    'VhcmJ5UGluZxJJChBzdHJhbmdlcl9yZXF1ZXN0GAcgASgLMhwucGFzdGVmZXJyeS52MS5MYW5Q'
    'YWlyU2lnbmVkSABSD3N0cmFuZ2VyUmVxdWVzdEIJCgdwYXlsb2Fk');

@$core.Deprecated('Use lanHelloDescriptor instead')
const LanHello$json = {
  '1': 'LanHello',
  '2': [
    {'1': 'addresses', '3': 1, '4': 3, '5': 9, '10': 'addresses'},
    {'1': 'reply_wanted', '3': 2, '4': 1, '5': 8, '10': 'replyWanted'},
    {'1': 'interval_seconds', '3': 3, '4': 1, '5': 13, '10': 'intervalSeconds'},
    {'1': 'boot', '3': 4, '4': 1, '5': 12, '10': 'boot'},
  ],
};

/// Descriptor for `LanHello`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lanHelloDescriptor = $convert.base64Decode(
    'CghMYW5IZWxsbxIcCglhZGRyZXNzZXMYASADKAlSCWFkZHJlc3NlcxIhCgxyZXBseV93YW50ZW'
    'QYAiABKAhSC3JlcGx5V2FudGVkEikKEGludGVydmFsX3NlY29uZHMYAyABKA1SD2ludGVydmFs'
    'U2Vjb25kcxISCgRib290GAQgASgMUgRib290');

@$core.Deprecated('Use lanPairSignedDescriptor instead')
const LanPairSigned$json = {
  '1': 'LanPairSigned',
  '2': [
    {'1': 'payload', '3': 1, '4': 1, '5': 12, '10': 'payload'},
    {'1': 'signature', '3': 2, '4': 1, '5': 12, '10': 'signature'},
  ],
};

/// Descriptor for `LanPairSigned`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lanPairSignedDescriptor = $convert.base64Decode(
    'Cg1MYW5QYWlyU2lnbmVkEhgKB3BheWxvYWQYASABKAxSB3BheWxvYWQSHAoJc2lnbmF0dXJlGA'
    'IgASgMUglzaWduYXR1cmU=');

@$core.Deprecated('Use lanPairInfoDescriptor instead')
const LanPairInfo$json = {
  '1': 'LanPairInfo',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
    {'1': 'device_id', '3': 2, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'device_name', '3': 3, '4': 1, '5': 9, '10': 'deviceName'},
    {'1': 'platform', '3': 4, '4': 1, '5': 9, '10': 'platform'},
    {'1': 'public_key', '3': 5, '4': 1, '5': 12, '10': 'publicKey'},
    {'1': 'addresses', '3': 6, '4': 3, '5': 9, '10': 'addresses'},
    {'1': 'timestamp_unix', '3': 7, '4': 1, '5': 3, '10': 'timestampUnix'},
    {'1': 'nonce', '3': 8, '4': 1, '5': 12, '10': 'nonce'},
    {'1': 'request_nonce', '3': 9, '4': 1, '5': 12, '10': 'requestNonce'},
    {'1': 'intent', '3': 10, '4': 1, '5': 9, '10': 'intent'},
    {
      '1': 'card',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.FriendCard',
      '10': 'card'
    },
  ],
};

/// Descriptor for `LanPairInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lanPairInfoDescriptor = $convert.base64Decode(
    'CgtMYW5QYWlySW5mbxISCgRjb2RlGAEgASgJUgRjb2RlEhsKCWRldmljZV9pZBgCIAEoCVIIZG'
    'V2aWNlSWQSHwoLZGV2aWNlX25hbWUYAyABKAlSCmRldmljZU5hbWUSGgoIcGxhdGZvcm0YBCAB'
    'KAlSCHBsYXRmb3JtEh0KCnB1YmxpY19rZXkYBSABKAxSCXB1YmxpY0tleRIcCglhZGRyZXNzZX'
    'MYBiADKAlSCWFkZHJlc3NlcxIlCg50aW1lc3RhbXBfdW5peBgHIAEoA1INdGltZXN0YW1wVW5p'
    'eBIUCgVub25jZRgIIAEoDFIFbm9uY2USIwoNcmVxdWVzdF9ub25jZRgJIAEoDFIMcmVxdWVzdE'
    '5vbmNlEhYKBmludGVudBgKIAEoCVIGaW50ZW50Ei0KBGNhcmQYCyABKAsyGS5wYXN0ZWZlcnJ5'
    'LnYxLkZyaWVuZENhcmRSBGNhcmQ=');

@$core.Deprecated('Use lanPairRejectDescriptor instead')
const LanPairReject$json = {
  '1': 'LanPairReject',
  '2': [
    {'1': 'request_nonce', '3': 1, '4': 1, '5': 12, '10': 'requestNonce'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `LanPairReject`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lanPairRejectDescriptor = $convert.base64Decode(
    'Cg1MYW5QYWlyUmVqZWN0EiMKDXJlcXVlc3Rfbm9uY2UYASABKAxSDHJlcXVlc3ROb25jZRIWCg'
    'ZyZWFzb24YAiABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use lanNearbyPingDescriptor instead')
const LanNearbyPing$json = {
  '1': 'LanNearbyPing',
  '2': [
    {'1': 'instance', '3': 1, '4': 1, '5': 9, '10': 'instance'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'platform', '3': 3, '4': 1, '5': 9, '10': 'platform'},
    {'1': 'token', '3': 4, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `LanNearbyPing`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lanNearbyPingDescriptor = $convert.base64Decode(
    'Cg1MYW5OZWFyYnlQaW5nEhoKCGluc3RhbmNlGAEgASgJUghpbnN0YW5jZRISCgRuYW1lGAIgAS'
    'gJUgRuYW1lEhoKCHBsYXRmb3JtGAMgASgJUghwbGF0Zm9ybRIUCgV0b2tlbhgEIAEoCVIFdG9r'
    'ZW4=');

@$core.Deprecated('Use peerMessageDescriptor instead')
const PeerMessage$json = {
  '1': 'PeerMessage',
  '2': [
    {
      '1': 'offer',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.ClipOffer',
      '9': 0,
      '10': 'offer'
    },
    {
      '1': 'fetch',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.PeerFetch',
      '9': 0,
      '10': 'fetch'
    },
    {
      '1': 'reject',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.FetchReject',
      '9': 0,
      '10': 'reject'
    },
    {
      '1': 'header',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.TransferHeader',
      '9': 0,
      '10': 'header'
    },
    {
      '1': 'done',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.TransferDone',
      '9': 0,
      '10': 'done'
    },
    {
      '1': 'link',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.LinkInfo',
      '9': 0,
      '10': 'link'
    },
    {
      '1': 'display',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.PeerDisplay',
      '9': 0,
      '10': 'display'
    },
    {
      '1': 'features',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.PeerFeatures',
      '9': 0,
      '10': 'features'
    },
    {
      '1': 'send_offer',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SendOffer',
      '9': 0,
      '10': 'sendOffer'
    },
    {
      '1': 'send_answer',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SendAnswer',
      '9': 0,
      '10': 'sendAnswer'
    },
    {
      '1': 'send_cancel',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SendCancel',
      '9': 0,
      '10': 'sendCancel'
    },
    {
      '1': 'send_result',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SendResult',
      '9': 0,
      '10': 'sendResult'
    },
    {
      '1': 'friend_card',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.FriendCard',
      '9': 0,
      '10': 'friendCard'
    },
    {
      '1': 'avatar_request',
      '3': 14,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.AvatarRequest',
      '9': 0,
      '10': 'avatarRequest'
    },
    {
      '1': 'avatar_data',
      '3': 15,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.AvatarData',
      '9': 0,
      '10': 'avatarData'
    },
    {
      '1': 'shared_space_hello',
      '3': 16,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpaceHello',
      '9': 0,
      '10': 'sharedSpaceHello'
    },
    {
      '1': 'shared_space_manifest',
      '3': 17,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpaceManifest',
      '9': 0,
      '10': 'sharedSpaceManifest'
    },
    {
      '1': 'shared_space_pull_request',
      '3': 18,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpacePullRequest',
      '9': 0,
      '10': 'sharedSpacePullRequest'
    },
    {
      '1': 'shared_space_pull_answer',
      '3': 19,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpacePullAnswer',
      '9': 0,
      '10': 'sharedSpacePullAnswer'
    },
    {
      '1': 'shared_space_pull_cancel',
      '3': 20,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpacePullCancel',
      '9': 0,
      '10': 'sharedSpacePullCancel'
    },
    {
      '1': 'shared_space_pull_result',
      '3': 21,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpacePullResult',
      '9': 0,
      '10': 'sharedSpacePullResult'
    },
  ],
  '8': [
    {'1': 'payload'},
  ],
};

/// Descriptor for `PeerMessage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List peerMessageDescriptor = $convert.base64Decode(
    'CgtQZWVyTWVzc2FnZRIwCgVvZmZlchgBIAEoCzIYLnBhc3RlZmVycnkudjEuQ2xpcE9mZmVySA'
    'BSBW9mZmVyEjAKBWZldGNoGAIgASgLMhgucGFzdGVmZXJyeS52MS5QZWVyRmV0Y2hIAFIFZmV0'
    'Y2gSNAoGcmVqZWN0GAMgASgLMhoucGFzdGVmZXJyeS52MS5GZXRjaFJlamVjdEgAUgZyZWplY3'
    'QSNwoGaGVhZGVyGAQgASgLMh0ucGFzdGVmZXJyeS52MS5UcmFuc2ZlckhlYWRlckgAUgZoZWFk'
    'ZXISMQoEZG9uZRgFIAEoCzIbLnBhc3RlZmVycnkudjEuVHJhbnNmZXJEb25lSABSBGRvbmUSLQ'
    'oEbGluaxgGIAEoCzIXLnBhc3RlZmVycnkudjEuTGlua0luZm9IAFIEbGluaxI2CgdkaXNwbGF5'
    'GAcgASgLMhoucGFzdGVmZXJyeS52MS5QZWVyRGlzcGxheUgAUgdkaXNwbGF5EjkKCGZlYXR1cm'
    'VzGAggASgLMhsucGFzdGVmZXJyeS52MS5QZWVyRmVhdHVyZXNIAFIIZmVhdHVyZXMSOQoKc2Vu'
    'ZF9vZmZlchgJIAEoCzIYLnBhc3RlZmVycnkudjEuU2VuZE9mZmVySABSCXNlbmRPZmZlchI8Cg'
    'tzZW5kX2Fuc3dlchgKIAEoCzIZLnBhc3RlZmVycnkudjEuU2VuZEFuc3dlckgAUgpzZW5kQW5z'
    'd2VyEjwKC3NlbmRfY2FuY2VsGAsgASgLMhkucGFzdGVmZXJyeS52MS5TZW5kQ2FuY2VsSABSCn'
    'NlbmRDYW5jZWwSPAoLc2VuZF9yZXN1bHQYDCABKAsyGS5wYXN0ZWZlcnJ5LnYxLlNlbmRSZXN1'
    'bHRIAFIKc2VuZFJlc3VsdBI8CgtmcmllbmRfY2FyZBgNIAEoCzIZLnBhc3RlZmVycnkudjEuRn'
    'JpZW5kQ2FyZEgAUgpmcmllbmRDYXJkEkUKDmF2YXRhcl9yZXF1ZXN0GA4gASgLMhwucGFzdGVm'
    'ZXJyeS52MS5BdmF0YXJSZXF1ZXN0SABSDWF2YXRhclJlcXVlc3QSPAoLYXZhdGFyX2RhdGEYDy'
    'ABKAsyGS5wYXN0ZWZlcnJ5LnYxLkF2YXRhckRhdGFIAFIKYXZhdGFyRGF0YRJPChJzaGFyZWRf'
    'c3BhY2VfaGVsbG8YECABKAsyHy5wYXN0ZWZlcnJ5LnYxLlNoYXJlZFNwYWNlSGVsbG9IAFIQc2'
    'hhcmVkU3BhY2VIZWxsbxJYChVzaGFyZWRfc3BhY2VfbWFuaWZlc3QYESABKAsyIi5wYXN0ZWZl'
    'cnJ5LnYxLlNoYXJlZFNwYWNlTWFuaWZlc3RIAFITc2hhcmVkU3BhY2VNYW5pZmVzdBJiChlzaG'
    'FyZWRfc3BhY2VfcHVsbF9yZXF1ZXN0GBIgASgLMiUucGFzdGVmZXJyeS52MS5TaGFyZWRTcGFj'
    'ZVB1bGxSZXF1ZXN0SABSFnNoYXJlZFNwYWNlUHVsbFJlcXVlc3QSXwoYc2hhcmVkX3NwYWNlX3'
    'B1bGxfYW5zd2VyGBMgASgLMiQucGFzdGVmZXJyeS52MS5TaGFyZWRTcGFjZVB1bGxBbnN3ZXJI'
    'AFIVc2hhcmVkU3BhY2VQdWxsQW5zd2VyEl8KGHNoYXJlZF9zcGFjZV9wdWxsX2NhbmNlbBgUIA'
    'EoCzIkLnBhc3RlZmVycnkudjEuU2hhcmVkU3BhY2VQdWxsQ2FuY2VsSABSFXNoYXJlZFNwYWNl'
    'UHVsbENhbmNlbBJfChhzaGFyZWRfc3BhY2VfcHVsbF9yZXN1bHQYFSABKAsyJC5wYXN0ZWZlcn'
    'J5LnYxLlNoYXJlZFNwYWNlUHVsbFJlc3VsdEgAUhVzaGFyZWRTcGFjZVB1bGxSZXN1bHRCCQoH'
    'cGF5bG9hZA==');

@$core.Deprecated('Use friendCardDescriptor instead')
const FriendCard$json = {
  '1': 'FriendCard',
  '2': [
    {'1': 'display_name', '3': 1, '4': 1, '5': 9, '10': 'displayName'},
    {'1': 'device_name', '3': 2, '4': 1, '5': 9, '10': 'deviceName'},
    {'1': 'platform', '3': 3, '4': 1, '5': 9, '10': 'platform'},
    {'1': 'service', '3': 4, '4': 1, '5': 9, '10': 'service'},
    {
      '1': 'custom_server_hash',
      '3': 5,
      '4': 1,
      '5': 12,
      '10': 'customServerHash'
    },
    {'1': 'avatar_hash', '3': 6, '4': 1, '5': 12, '10': 'avatarHash'},
  ],
};

/// Descriptor for `FriendCard`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List friendCardDescriptor = $convert.base64Decode(
    'CgpGcmllbmRDYXJkEiEKDGRpc3BsYXlfbmFtZRgBIAEoCVILZGlzcGxheU5hbWUSHwoLZGV2aW'
    'NlX25hbWUYAiABKAlSCmRldmljZU5hbWUSGgoIcGxhdGZvcm0YAyABKAlSCHBsYXRmb3JtEhgK'
    'B3NlcnZpY2UYBCABKAlSB3NlcnZpY2USLAoSY3VzdG9tX3NlcnZlcl9oYXNoGAUgASgMUhBjdX'
    'N0b21TZXJ2ZXJIYXNoEh8KC2F2YXRhcl9oYXNoGAYgASgMUgphdmF0YXJIYXNo');

@$core.Deprecated('Use friendRemoveDescriptor instead')
const FriendRemove$json = {
  '1': 'FriendRemove',
  '2': [
    {'1': 'at_unix', '3': 1, '4': 1, '5': 3, '10': 'atUnix'},
    {'1': 'ack', '3': 2, '4': 1, '5': 8, '10': 'ack'},
  ],
};

/// Descriptor for `FriendRemove`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List friendRemoveDescriptor = $convert.base64Decode(
    'CgxGcmllbmRSZW1vdmUSFwoHYXRfdW5peBgBIAEoA1IGYXRVbml4EhAKA2FjaxgCIAEoCFIDYW'
    'Nr');

@$core.Deprecated('Use avatarRequestDescriptor instead')
const AvatarRequest$json = {
  '1': 'AvatarRequest',
  '2': [
    {'1': 'avatar_hash', '3': 1, '4': 1, '5': 12, '10': 'avatarHash'},
  ],
};

/// Descriptor for `AvatarRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List avatarRequestDescriptor = $convert.base64Decode(
    'Cg1BdmF0YXJSZXF1ZXN0Eh8KC2F2YXRhcl9oYXNoGAEgASgMUgphdmF0YXJIYXNo');

@$core.Deprecated('Use avatarDataDescriptor instead')
const AvatarData$json = {
  '1': 'AvatarData',
  '2': [
    {'1': 'avatar_hash', '3': 1, '4': 1, '5': 12, '10': 'avatarHash'},
    {'1': 'jpeg', '3': 2, '4': 1, '5': 12, '10': 'jpeg'},
  ],
};

/// Descriptor for `AvatarData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List avatarDataDescriptor = $convert.base64Decode(
    'CgpBdmF0YXJEYXRhEh8KC2F2YXRhcl9oYXNoGAEgASgMUgphdmF0YXJIYXNoEhIKBGpwZWcYAi'
    'ABKAxSBGpwZWc=');

@$core.Deprecated('Use peerFeaturesDescriptor instead')
const PeerFeatures$json = {
  '1': 'PeerFeatures',
  '2': [
    {'1': 'features', '3': 1, '4': 3, '5': 9, '10': 'features'},
    {'1': 'app_version', '3': 2, '4': 1, '5': 9, '10': 'appVersion'},
  ],
};

/// Descriptor for `PeerFeatures`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List peerFeaturesDescriptor = $convert.base64Decode(
    'CgxQZWVyRmVhdHVyZXMSGgoIZmVhdHVyZXMYASADKAlSCGZlYXR1cmVzEh8KC2FwcF92ZXJzaW'
    '9uGAIgASgJUgphcHBWZXJzaW9u');

@$core.Deprecated('Use linkInfoDescriptor instead')
const LinkInfo$json = {
  '1': 'LinkInfo',
  '2': [
    {'1': 'relayed', '3': 1, '4': 1, '5': 8, '10': 'relayed'},
  ],
};

/// Descriptor for `LinkInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List linkInfoDescriptor =
    $convert.base64Decode('CghMaW5rSW5mbxIYCgdyZWxheWVkGAEgASgIUgdyZWxheWVk');

@$core.Deprecated('Use peerDisplayDescriptor instead')
const PeerDisplay$json = {
  '1': 'PeerDisplay',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'platform', '3': 2, '4': 1, '5': 9, '10': 'platform'},
  ],
};

/// Descriptor for `PeerDisplay`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List peerDisplayDescriptor = $convert.base64Decode(
    'CgtQZWVyRGlzcGxheRISCgRuYW1lGAEgASgJUgRuYW1lEhoKCHBsYXRmb3JtGAIgASgJUghwbG'
    'F0Zm9ybQ==');

@$core.Deprecated('Use clipOfferDescriptor instead')
const ClipOffer$json = {
  '1': 'ClipOffer',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
    {
      '1': 'kind',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.ClipKind',
      '10': 'kind'
    },
    {
      '1': 'items',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.ClipItem',
      '10': 'items'
    },
    {'1': 'total_size', '3': 4, '4': 1, '5': 3, '10': 'totalSize'},
    {'1': 'text_content', '3': 5, '4': 1, '5': 9, '10': 'textContent'},
    {'1': 'created_at_unix', '3': 6, '4': 1, '5': 3, '10': 'createdAtUnix'},
    {'1': 'will_push', '3': 7, '4': 1, '5': 8, '10': 'willPush'},
    {'1': 'plain_text', '3': 8, '4': 1, '5': 9, '10': 'plainText'},
    {'1': 'backlog', '3': 9, '4': 1, '5': 8, '10': 'backlog'},
  ],
};

/// Descriptor for `ClipOffer`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clipOfferDescriptor = $convert.base64Decode(
    'CglDbGlwT2ZmZXISFwoHY2xpcF9pZBgBIAEoCVIGY2xpcElkEisKBGtpbmQYAiABKA4yFy5wYX'
    'N0ZWZlcnJ5LnYxLkNsaXBLaW5kUgRraW5kEi0KBWl0ZW1zGAMgAygLMhcucGFzdGVmZXJyeS52'
    'MS5DbGlwSXRlbVIFaXRlbXMSHQoKdG90YWxfc2l6ZRgEIAEoA1IJdG90YWxTaXplEiEKDHRleH'
    'RfY29udGVudBgFIAEoCVILdGV4dENvbnRlbnQSJgoPY3JlYXRlZF9hdF91bml4GAYgASgDUg1j'
    'cmVhdGVkQXRVbml4EhsKCXdpbGxfcHVzaBgHIAEoCFIId2lsbFB1c2gSHQoKcGxhaW5fdGV4dB'
    'gIIAEoCVIJcGxhaW5UZXh0EhgKB2JhY2tsb2cYCSABKAhSB2JhY2tsb2c=');

@$core.Deprecated('Use peerFetchDescriptor instead')
const PeerFetch$json = {
  '1': 'PeerFetch',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
  ],
};

/// Descriptor for `PeerFetch`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List peerFetchDescriptor =
    $convert.base64Decode('CglQZWVyRmV0Y2gSFwoHY2xpcF9pZBgBIAEoCVIGY2xpcElk');

@$core.Deprecated('Use fetchRejectDescriptor instead')
const FetchReject$json = {
  '1': 'FetchReject',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `FetchReject`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchRejectDescriptor = $convert.base64Decode(
    'CgtGZXRjaFJlamVjdBIXCgdjbGlwX2lkGAEgASgJUgZjbGlwSWQSFgoGcmVhc29uGAIgASgJUg'
    'ZyZWFzb24=');

@$core.Deprecated('Use transferHeaderDescriptor instead')
const TransferHeader$json = {
  '1': 'TransferHeader',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
    {'1': 'stream_id', '3': 2, '4': 1, '5': 9, '10': 'streamId'},
    {'1': 'total_bytes', '3': 3, '4': 1, '5': 3, '10': 'totalBytes'},
    {
      '1': 'compression',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.Compression',
      '10': 'compression'
    },
    {
      '1': 'packaging',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.pasteferry.v1.Packaging',
      '10': 'packaging'
    },
  ],
};

/// Descriptor for `TransferHeader`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transferHeaderDescriptor = $convert.base64Decode(
    'Cg5UcmFuc2ZlckhlYWRlchIXCgdjbGlwX2lkGAEgASgJUgZjbGlwSWQSGwoJc3RyZWFtX2lkGA'
    'IgASgJUghzdHJlYW1JZBIfCgt0b3RhbF9ieXRlcxgDIAEoA1IKdG90YWxCeXRlcxI8Cgtjb21w'
    'cmVzc2lvbhgEIAEoDjIaLnBhc3RlZmVycnkudjEuQ29tcHJlc3Npb25SC2NvbXByZXNzaW9uEj'
    'YKCXBhY2thZ2luZxgFIAEoDjIYLnBhc3RlZmVycnkudjEuUGFja2FnaW5nUglwYWNrYWdpbmc=');

@$core.Deprecated('Use transferDoneDescriptor instead')
const TransferDone$json = {
  '1': 'TransferDone',
  '2': [
    {'1': 'clip_id', '3': 1, '4': 1, '5': 9, '10': 'clipId'},
    {'1': 'stream_id', '3': 2, '4': 1, '5': 9, '10': 'streamId'},
    {'1': 'ok', '3': 3, '4': 1, '5': 8, '10': 'ok'},
    {'1': 'error', '3': 4, '4': 1, '5': 9, '10': 'error'},
    {'1': 'sha256', '3': 5, '4': 1, '5': 12, '10': 'sha256'},
  ],
};

/// Descriptor for `TransferDone`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transferDoneDescriptor = $convert.base64Decode(
    'CgxUcmFuc2ZlckRvbmUSFwoHY2xpcF9pZBgBIAEoCVIGY2xpcElkEhsKCXN0cmVhbV9pZBgCIA'
    'EoCVIIc3RyZWFtSWQSDgoCb2sYAyABKAhSAm9rEhQKBWVycm9yGAQgASgJUgVlcnJvchIWCgZz'
    'aGEyNTYYBSABKAxSBnNoYTI1Ng==');

@$core.Deprecated('Use sendOfferDescriptor instead')
const SendOffer$json = {
  '1': 'SendOffer',
  '2': [
    {'1': 'transfer_id', '3': 1, '4': 1, '5': 9, '10': 'transferId'},
    {'1': 'attempt', '3': 2, '4': 1, '5': 13, '10': 'attempt'},
    {
      '1': 'items',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.ClipItem',
      '10': 'items'
    },
    {'1': 'total_bytes', '3': 4, '4': 1, '5': 3, '10': 'totalBytes'},
    {'1': 'file_count', '3': 5, '4': 1, '5': 3, '10': 'fileCount'},
    {'1': 'largest_file', '3': 6, '4': 1, '5': 3, '10': 'largestFile'},
    {'1': 'created_at_unix', '3': 7, '4': 1, '5': 3, '10': 'createdAtUnix'},
    {'1': 'resume', '3': 8, '4': 1, '5': 8, '10': 'resume'},
    {'1': 'note', '3': 9, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `SendOffer`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendOfferDescriptor = $convert.base64Decode(
    'CglTZW5kT2ZmZXISHwoLdHJhbnNmZXJfaWQYASABKAlSCnRyYW5zZmVySWQSGAoHYXR0ZW1wdB'
    'gCIAEoDVIHYXR0ZW1wdBItCgVpdGVtcxgDIAMoCzIXLnBhc3RlZmVycnkudjEuQ2xpcEl0ZW1S'
    'BWl0ZW1zEh8KC3RvdGFsX2J5dGVzGAQgASgDUgp0b3RhbEJ5dGVzEh0KCmZpbGVfY291bnQYBS'
    'ABKANSCWZpbGVDb3VudBIhCgxsYXJnZXN0X2ZpbGUYBiABKANSC2xhcmdlc3RGaWxlEiYKD2Ny'
    'ZWF0ZWRfYXRfdW5peBgHIAEoA1INY3JlYXRlZEF0VW5peBIWCgZyZXN1bWUYCCABKAhSBnJlc3'
    'VtZRISCgRub3RlGAkgASgJUgRub3Rl');

@$core.Deprecated('Use sendAnswerDescriptor instead')
const SendAnswer$json = {
  '1': 'SendAnswer',
  '2': [
    {'1': 'transfer_id', '3': 1, '4': 1, '5': 9, '10': 'transferId'},
    {'1': 'attempt', '3': 2, '4': 1, '5': 13, '10': 'attempt'},
    {'1': 'accepted', '3': 3, '4': 1, '5': 8, '10': 'accepted'},
    {'1': 'reason', '3': 4, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'shortfall_bytes', '3': 5, '4': 1, '5': 3, '10': 'shortfallBytes'},
    {'1': 'resume_index', '3': 6, '4': 1, '5': 3, '10': 'resumeIndex'},
    {'1': 'resume_offset', '3': 7, '4': 1, '5': 3, '10': 'resumeOffset'},
    {'1': 'lan_addr', '3': 8, '4': 1, '5': 9, '10': 'lanAddr'},
  ],
};

/// Descriptor for `SendAnswer`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendAnswerDescriptor = $convert.base64Decode(
    'CgpTZW5kQW5zd2VyEh8KC3RyYW5zZmVyX2lkGAEgASgJUgp0cmFuc2ZlcklkEhgKB2F0dGVtcH'
    'QYAiABKA1SB2F0dGVtcHQSGgoIYWNjZXB0ZWQYAyABKAhSCGFjY2VwdGVkEhYKBnJlYXNvbhgE'
    'IAEoCVIGcmVhc29uEicKD3Nob3J0ZmFsbF9ieXRlcxgFIAEoA1IOc2hvcnRmYWxsQnl0ZXMSIQ'
    'oMcmVzdW1lX2luZGV4GAYgASgDUgtyZXN1bWVJbmRleBIjCg1yZXN1bWVfb2Zmc2V0GAcgASgD'
    'UgxyZXN1bWVPZmZzZXQSGQoIbGFuX2FkZHIYCCABKAlSB2xhbkFkZHI=');

@$core.Deprecated('Use sendCancelDescriptor instead')
const SendCancel$json = {
  '1': 'SendCancel',
  '2': [
    {'1': 'transfer_id', '3': 1, '4': 1, '5': 9, '10': 'transferId'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `SendCancel`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendCancelDescriptor = $convert.base64Decode(
    'CgpTZW5kQ2FuY2VsEh8KC3RyYW5zZmVyX2lkGAEgASgJUgp0cmFuc2ZlcklkEhYKBnJlYXNvbh'
    'gCIAEoCVIGcmVhc29u');

@$core.Deprecated('Use sendResultDescriptor instead')
const SendResult$json = {
  '1': 'SendResult',
  '2': [
    {'1': 'transfer_id', '3': 1, '4': 1, '5': 9, '10': 'transferId'},
    {'1': 'attempt', '3': 2, '4': 1, '5': 13, '10': 'attempt'},
    {'1': 'ok', '3': 3, '4': 1, '5': 8, '10': 'ok'},
    {'1': 'error', '3': 4, '4': 1, '5': 9, '10': 'error'},
    {'1': 'failed_index', '3': 5, '4': 1, '5': 3, '10': 'failedIndex'},
  ],
};

/// Descriptor for `SendResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendResultDescriptor = $convert.base64Decode(
    'CgpTZW5kUmVzdWx0Eh8KC3RyYW5zZmVyX2lkGAEgASgJUgp0cmFuc2ZlcklkEhgKB2F0dGVtcH'
    'QYAiABKA1SB2F0dGVtcHQSDgoCb2sYAyABKAhSAm9rEhQKBWVycm9yGAQgASgJUgVlcnJvchIh'
    'CgxmYWlsZWRfaW5kZXgYBSABKANSC2ZhaWxlZEluZGV4');

@$core.Deprecated('Use sendFrameDescriptor instead')
const SendFrame$json = {
  '1': 'SendFrame',
  '2': [
    {
      '1': 'file',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SendFileStart',
      '9': 0,
      '10': 'file'
    },
    {
      '1': 'file_end',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SendFileEnd',
      '9': 0,
      '10': 'fileEnd'
    },
    {
      '1': 'end',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.pasteferry.v1.SendStreamEnd',
      '9': 0,
      '10': 'end'
    },
  ],
  '8': [
    {'1': 'payload'},
  ],
};

/// Descriptor for `SendFrame`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendFrameDescriptor = $convert.base64Decode(
    'CglTZW5kRnJhbWUSMgoEZmlsZRgBIAEoCzIcLnBhc3RlZmVycnkudjEuU2VuZEZpbGVTdGFydE'
    'gAUgRmaWxlEjcKCGZpbGVfZW5kGAIgASgLMhoucGFzdGVmZXJyeS52MS5TZW5kRmlsZUVuZEgA'
    'UgdmaWxlRW5kEjAKA2VuZBgDIAEoCzIcLnBhc3RlZmVycnkudjEuU2VuZFN0cmVhbUVuZEgAUg'
    'NlbmRCCQoHcGF5bG9hZA==');

@$core.Deprecated('Use sendFileStartDescriptor instead')
const SendFileStart$json = {
  '1': 'SendFileStart',
  '2': [
    {'1': 'index', '3': 1, '4': 1, '5': 3, '10': 'index'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'size', '3': 3, '4': 1, '5': 3, '10': 'size'},
    {'1': 'is_dir', '3': 4, '4': 1, '5': 8, '10': 'isDir'},
    {'1': 'mode', '3': 5, '4': 1, '5': 13, '10': 'mode'},
    {'1': 'mtime_unix', '3': 6, '4': 1, '5': 3, '10': 'mtimeUnix'},
    {'1': 'offset', '3': 7, '4': 1, '5': 3, '10': 'offset'},
    {'1': 'link_target', '3': 8, '4': 1, '5': 9, '10': 'linkTarget'},
  ],
};

/// Descriptor for `SendFileStart`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendFileStartDescriptor = $convert.base64Decode(
    'Cg1TZW5kRmlsZVN0YXJ0EhQKBWluZGV4GAEgASgDUgVpbmRleBISCgRwYXRoGAIgASgJUgRwYX'
    'RoEhIKBHNpemUYAyABKANSBHNpemUSFQoGaXNfZGlyGAQgASgIUgVpc0RpchISCgRtb2RlGAUg'
    'ASgNUgRtb2RlEh0KCm10aW1lX3VuaXgYBiABKANSCW10aW1lVW5peBIWCgZvZmZzZXQYByABKA'
    'NSBm9mZnNldBIfCgtsaW5rX3RhcmdldBgIIAEoCVIKbGlua1RhcmdldA==');

@$core.Deprecated('Use sendFileEndDescriptor instead')
const SendFileEnd$json = {
  '1': 'SendFileEnd',
  '2': [
    {'1': 'sha256', '3': 1, '4': 1, '5': 12, '10': 'sha256'},
  ],
};

/// Descriptor for `SendFileEnd`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendFileEndDescriptor = $convert
    .base64Decode('CgtTZW5kRmlsZUVuZBIWCgZzaGEyNTYYASABKAxSBnNoYTI1Ng==');

@$core.Deprecated('Use sendStreamEndDescriptor instead')
const SendStreamEnd$json = {
  '1': 'SendStreamEnd',
};

/// Descriptor for `SendStreamEnd`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendStreamEndDescriptor =
    $convert.base64Decode('Cg1TZW5kU3RyZWFtRW5k');

@$core.Deprecated('Use sharedSpaceHelloDescriptor instead')
const SharedSpaceHello$json = {
  '1': 'SharedSpaceHello',
  '2': [
    {'1': 'space_protocol', '3': 1, '4': 1, '5': 9, '10': 'spaceProtocol'},
    {'1': 'total_entries', '3': 2, '4': 1, '5': 3, '10': 'totalEntries'},
    {'1': 'root_hash', '3': 3, '4': 1, '5': 12, '10': 'rootHash'},
    {'1': 'initial_merge', '3': 4, '4': 1, '5': 8, '10': 'initialMerge'},
    {'1': 'max_local_seq', '3': 5, '4': 1, '5': 4, '10': 'maxLocalSeq'},
    {'1': 'ack_peer_seq', '3': 6, '4': 1, '5': 4, '10': 'ackPeerSeq'},
    {
      '1': 'request_full_resync',
      '3': 7,
      '4': 1,
      '5': 8,
      '10': 'requestFullResync'
    },
    {'1': 'sent_at_unix', '3': 8, '4': 1, '5': 3, '10': 'sentAtUnix'},
  ],
};

/// Descriptor for `SharedSpaceHello`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpaceHelloDescriptor = $convert.base64Decode(
    'ChBTaGFyZWRTcGFjZUhlbGxvEiUKDnNwYWNlX3Byb3RvY29sGAEgASgJUg1zcGFjZVByb3RvY2'
    '9sEiMKDXRvdGFsX2VudHJpZXMYAiABKANSDHRvdGFsRW50cmllcxIbCglyb290X2hhc2gYAyAB'
    'KAxSCHJvb3RIYXNoEiMKDWluaXRpYWxfbWVyZ2UYBCABKAhSDGluaXRpYWxNZXJnZRIiCg1tYX'
    'hfbG9jYWxfc2VxGAUgASgEUgttYXhMb2NhbFNlcRIgCgxhY2tfcGVlcl9zZXEYBiABKARSCmFj'
    'a1BlZXJTZXESLgoTcmVxdWVzdF9mdWxsX3Jlc3luYxgHIAEoCFIRcmVxdWVzdEZ1bGxSZXN5bm'
    'MSIAoMc2VudF9hdF91bml4GAggASgDUgpzZW50QXRVbml4');

@$core.Deprecated('Use sharedSpaceManifestDescriptor instead')
const SharedSpaceManifest$json = {
  '1': 'SharedSpaceManifest',
  '2': [
    {'1': 'is_delta', '3': 1, '4': 1, '5': 8, '10': 'isDelta'},
    {'1': 'page_index', '3': 2, '4': 1, '5': 13, '10': 'pageIndex'},
    {'1': 'has_more', '3': 3, '4': 1, '5': 8, '10': 'hasMore'},
    {
      '1': 'entries',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpaceEntry',
      '10': 'entries'
    },
    {'1': 'through_seq', '3': 5, '4': 1, '5': 4, '10': 'throughSeq'},
  ],
};

/// Descriptor for `SharedSpaceManifest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpaceManifestDescriptor = $convert.base64Decode(
    'ChNTaGFyZWRTcGFjZU1hbmlmZXN0EhkKCGlzX2RlbHRhGAEgASgIUgdpc0RlbHRhEh0KCnBhZ2'
    'VfaW5kZXgYAiABKA1SCXBhZ2VJbmRleBIZCghoYXNfbW9yZRgDIAEoCFIHaGFzTW9yZRI5Cgdl'
    'bnRyaWVzGAQgAygLMh8ucGFzdGVmZXJyeS52MS5TaGFyZWRTcGFjZUVudHJ5UgdlbnRyaWVzEh'
    '8KC3Rocm91Z2hfc2VxGAUgASgEUgp0aHJvdWdoU2Vx');

@$core.Deprecated('Use sharedSpaceEntryDescriptor instead')
const SharedSpaceEntry$json = {
  '1': 'SharedSpaceEntry',
  '2': [
    {'1': 'rel_path', '3': 1, '4': 1, '5': 9, '10': 'relPath'},
    {'1': 'is_dir', '3': 2, '4': 1, '5': 8, '10': 'isDir'},
    {'1': 'size', '3': 3, '4': 1, '5': 3, '10': 'size'},
    {'1': 'mtime_unix', '3': 4, '4': 1, '5': 3, '10': 'mtimeUnix'},
    {'1': 'mode', '3': 5, '4': 1, '5': 13, '10': 'mode'},
    {'1': 'sha256', '3': 6, '4': 1, '5': 12, '10': 'sha256'},
    {
      '1': 'version',
      '3': 7,
      '4': 3,
      '5': 11,
      '6': '.pasteferry.v1.SharedSpaceEntry.VersionEntry',
      '10': 'version'
    },
    {'1': 'last_device_id', '3': 8, '4': 1, '5': 9, '10': 'lastDeviceId'},
    {'1': 'last_mod_unix', '3': 9, '4': 1, '5': 3, '10': 'lastModUnix'},
    {'1': 'deleted', '3': 10, '4': 1, '5': 8, '10': 'deleted'},
    {'1': 'deleted_at_unix', '3': 11, '4': 1, '5': 3, '10': 'deletedAtUnix'},
    {'1': 'deleted_by', '3': 12, '4': 1, '5': 9, '10': 'deletedBy'},
    {'1': 'seq', '3': 13, '4': 1, '5': 4, '10': 'seq'},
  ],
  '3': [SharedSpaceEntry_VersionEntry$json],
};

@$core.Deprecated('Use sharedSpaceEntryDescriptor instead')
const SharedSpaceEntry_VersionEntry$json = {
  '1': 'VersionEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 4, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `SharedSpaceEntry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpaceEntryDescriptor = $convert.base64Decode(
    'ChBTaGFyZWRTcGFjZUVudHJ5EhkKCHJlbF9wYXRoGAEgASgJUgdyZWxQYXRoEhUKBmlzX2Rpch'
    'gCIAEoCFIFaXNEaXISEgoEc2l6ZRgDIAEoA1IEc2l6ZRIdCgptdGltZV91bml4GAQgASgDUglt'
    'dGltZVVuaXgSEgoEbW9kZRgFIAEoDVIEbW9kZRIWCgZzaGEyNTYYBiABKAxSBnNoYTI1NhJGCg'
    'd2ZXJzaW9uGAcgAygLMiwucGFzdGVmZXJyeS52MS5TaGFyZWRTcGFjZUVudHJ5LlZlcnNpb25F'
    'bnRyeVIHdmVyc2lvbhIkCg5sYXN0X2RldmljZV9pZBgIIAEoCVIMbGFzdERldmljZUlkEiIKDW'
    'xhc3RfbW9kX3VuaXgYCSABKANSC2xhc3RNb2RVbml4EhgKB2RlbGV0ZWQYCiABKAhSB2RlbGV0'
    'ZWQSJgoPZGVsZXRlZF9hdF91bml4GAsgASgDUg1kZWxldGVkQXRVbml4Eh0KCmRlbGV0ZWRfYn'
    'kYDCABKAlSCWRlbGV0ZWRCeRIQCgNzZXEYDSABKARSA3NlcRo6CgxWZXJzaW9uRW50cnkSEAoD'
    'a2V5GAEgASgJUgNrZXkSFAoFdmFsdWUYAiABKARSBXZhbHVlOgI4AQ==');

@$core.Deprecated('Use sharedSpacePullRequestDescriptor instead')
const SharedSpacePullRequest$json = {
  '1': 'SharedSpacePullRequest',
  '2': [
    {'1': 'pull_id', '3': 1, '4': 1, '5': 9, '10': 'pullId'},
    {'1': 'attempt', '3': 2, '4': 1, '5': 13, '10': 'attempt'},
    {'1': 'rel_path', '3': 3, '4': 1, '5': 9, '10': 'relPath'},
    {'1': 'expected_sha256', '3': 4, '4': 1, '5': 12, '10': 'expectedSha256'},
    {'1': 'offset', '3': 5, '4': 1, '5': 3, '10': 'offset'},
    {'1': 'lan_addr', '3': 6, '4': 1, '5': 9, '10': 'lanAddr'},
    {'1': 'base_sha256', '3': 7, '4': 1, '5': 12, '10': 'baseSha256'},
  ],
};

/// Descriptor for `SharedSpacePullRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpacePullRequestDescriptor = $convert.base64Decode(
    'ChZTaGFyZWRTcGFjZVB1bGxSZXF1ZXN0EhcKB3B1bGxfaWQYASABKAlSBnB1bGxJZBIYCgdhdH'
    'RlbXB0GAIgASgNUgdhdHRlbXB0EhkKCHJlbF9wYXRoGAMgASgJUgdyZWxQYXRoEicKD2V4cGVj'
    'dGVkX3NoYTI1NhgEIAEoDFIOZXhwZWN0ZWRTaGEyNTYSFgoGb2Zmc2V0GAUgASgDUgZvZmZzZX'
    'QSGQoIbGFuX2FkZHIYBiABKAlSB2xhbkFkZHISHwoLYmFzZV9zaGEyNTYYByABKAxSCmJhc2VT'
    'aGEyNTY=');

@$core.Deprecated('Use sharedSpacePullAnswerDescriptor instead')
const SharedSpacePullAnswer$json = {
  '1': 'SharedSpacePullAnswer',
  '2': [
    {'1': 'pull_id', '3': 1, '4': 1, '5': 9, '10': 'pullId'},
    {'1': 'attempt', '3': 2, '4': 1, '5': 13, '10': 'attempt'},
    {'1': 'accepted', '3': 3, '4': 1, '5': 8, '10': 'accepted'},
    {'1': 'reason', '3': 4, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'size', '3': 5, '4': 1, '5': 3, '10': 'size'},
    {'1': 'from_offset', '3': 6, '4': 1, '5': 3, '10': 'fromOffset'},
  ],
};

/// Descriptor for `SharedSpacePullAnswer`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpacePullAnswerDescriptor = $convert.base64Decode(
    'ChVTaGFyZWRTcGFjZVB1bGxBbnN3ZXISFwoHcHVsbF9pZBgBIAEoCVIGcHVsbElkEhgKB2F0dG'
    'VtcHQYAiABKA1SB2F0dGVtcHQSGgoIYWNjZXB0ZWQYAyABKAhSCGFjY2VwdGVkEhYKBnJlYXNv'
    'bhgEIAEoCVIGcmVhc29uEhIKBHNpemUYBSABKANSBHNpemUSHwoLZnJvbV9vZmZzZXQYBiABKA'
    'NSCmZyb21PZmZzZXQ=');

@$core.Deprecated('Use sharedSpacePullCancelDescriptor instead')
const SharedSpacePullCancel$json = {
  '1': 'SharedSpacePullCancel',
  '2': [
    {'1': 'pull_id', '3': 1, '4': 1, '5': 9, '10': 'pullId'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `SharedSpacePullCancel`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpacePullCancelDescriptor = $convert.base64Decode(
    'ChVTaGFyZWRTcGFjZVB1bGxDYW5jZWwSFwoHcHVsbF9pZBgBIAEoCVIGcHVsbElkEhYKBnJlYX'
    'NvbhgCIAEoCVIGcmVhc29u');

@$core.Deprecated('Use sharedSpacePullResultDescriptor instead')
const SharedSpacePullResult$json = {
  '1': 'SharedSpacePullResult',
  '2': [
    {'1': 'pull_id', '3': 1, '4': 1, '5': 9, '10': 'pullId'},
    {'1': 'attempt', '3': 2, '4': 1, '5': 13, '10': 'attempt'},
    {'1': 'ok', '3': 3, '4': 1, '5': 8, '10': 'ok'},
    {'1': 'error', '3': 4, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `SharedSpacePullResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharedSpacePullResultDescriptor = $convert.base64Decode(
    'ChVTaGFyZWRTcGFjZVB1bGxSZXN1bHQSFwoHcHVsbF9pZBgBIAEoCVIGcHVsbElkEhgKB2F0dG'
    'VtcHQYAiABKA1SB2F0dGVtcHQSDgoCb2sYAyABKAhSAm9rEhQKBWVycm9yGAQgASgJUgVlcnJv'
    'cg==');
