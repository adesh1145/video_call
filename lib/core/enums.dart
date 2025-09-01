enum CallType { video, audio }

enum CallState { connecting, ringing, connected, ended, failed }

enum CallDirection { incoming, outgoing }

enum IceConnectionState { connected, disconnected, failed }

enum SdpType { offer, answer }

extension SdpTypeExtension on SdpType {
  String get value {
    switch (this) {
      case SdpType.offer:
        return 'offer';
      case SdpType.answer:
        return 'answer';
    }
  }

  static SdpType fromValue(String value) {
    switch (value) {
      case 'offer':
        return SdpType.offer;
      case 'answer':
        return SdpType.answer;
      default:
        throw ArgumentError('Invalid SdpType value: $value');
    }
  }
}
