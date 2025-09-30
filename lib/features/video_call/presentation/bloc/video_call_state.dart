import 'package:equatable/equatable.dart';
import '../../data/models/video_call_models.dart';

/// Video call state model
class VideoCallState extends Equatable {
  final VideoCallStatus status;
  final Meeting? currentMeeting;
  final List<Participant> participants;
  final bool isAudioEnabled;
  final bool isVideoEnabled;
  final bool isScreenSharing;
  final String? errorMessage;
  final int? localUid;
  final int? remoteUid;

  const VideoCallState({
    this.status = VideoCallStatus.idle,
    this.currentMeeting,
    this.participants = const [],
    this.isAudioEnabled = true,
    this.isVideoEnabled = true,
    this.isScreenSharing = false,
    this.errorMessage,
    this.localUid,
    this.remoteUid,
  });

  /// Check if there's an error
  bool get hasError => errorMessage != null;

  /// Get remote participants only
  List<Participant> get remoteParticipants =>
      participants.where((p) => !p.isLocalUser).toList();

  /// Get local participant
  Participant? get localParticipant =>
      participants.where((p) => p.isLocalUser).firstOrNull;

  /// Copy with method for immutable updates
  VideoCallState copyWith({
    VideoCallStatus? status,
    Meeting? currentMeeting,
    List<Participant>? participants,
    bool? isAudioEnabled,
    bool? isVideoEnabled,
    bool? isScreenSharing,
    String? errorMessage,
    int? localUid,
    int? remoteUid,
  }) {
    return VideoCallState(
      status: status ?? this.status,
      currentMeeting: currentMeeting ?? this.currentMeeting,
      participants: participants ?? this.participants,
      isAudioEnabled: isAudioEnabled ?? this.isAudioEnabled,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,
      isScreenSharing: isScreenSharing ?? this.isScreenSharing,
      errorMessage: errorMessage ?? this.errorMessage,
      localUid: localUid ?? this.localUid,
      remoteUid: remoteUid ?? this.remoteUid,
    );
  }

  @override
  List<Object?> get props => [
    status,
    currentMeeting,
    participants,
    isAudioEnabled,
    isVideoEnabled,
    isScreenSharing,
    errorMessage,
    localUid,
    remoteUid,
  ];

  @override
  String toString() {
    return 'VideoCallState('
        'status: $status, '
        'currentMeeting: $currentMeeting, '
        'participants: ${participants.length}, '
        'isAudioEnabled: $isAudioEnabled, '
        'isVideoEnabled: $isVideoEnabled, '
        'isScreenSharing: $isScreenSharing, '
        'errorMessage: $errorMessage, '
        'localUid: $localUid, '
        'remoteUid: $remoteUid'
        ')';
  }
}

/// Video call status enum
enum VideoCallStatus {
  idle,
  joining,
  connected,
  reconnecting,
  disconnected,
  failed,
}
