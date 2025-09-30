import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import '../../data/models/video_call_models.dart';
import '../../data/datasources/video_call_service.dart';
import '../../data/datasources/video_call_demo_data.dart';
import '../../../../core/services/agora_config.dart';
import 'video_call_state.dart';

/// Video Call Cubit for managing video call state and operations
class VideoCallCubit extends Cubit<VideoCallState> {
  final VideoCallService _videoCallService;
  RtcEngine? _engine;
  bool _isInitialized = false;

  VideoCallCubit({VideoCallService? videoCallService})
    : _videoCallService = videoCallService ?? VideoCallService(),
      super(const VideoCallState());

  /// Initialize the video call system
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    try {
      emit(state.copyWith(status: VideoCallStatus.joining));

      // Initialize Agora RTC Engine
      _engine = await AgoraConfig.initialize();
      _videoCallService.setEngine(_engine);

      // Set up event handlers
      _setupEventHandlers();

      _isInitialized = true;
      emit(state.copyWith(status: VideoCallStatus.idle));
    } catch (e) {
      debugPrint('Video call initialization failed: $e');
      emit(
        state.copyWith(
          status: VideoCallStatus.failed,
          errorMessage: 'Failed to initialize video call system: $e',
        ),
      );
    }
  }

  /// Join a meeting
  Future<void> joinMeeting({
    required String channelName,
    required String meetingTitle,
    int? uid,
  }) async {
    try {
      if (!_isInitialized) {
        await initialize();
      }

      emit(state.copyWith(status: VideoCallStatus.joining, errorMessage: null));

      // Generate UID if not provided
      final participantUid =
          uid ?? DateTime.now().millisecondsSinceEpoch % 100000;

      // Create meeting
      final meeting = VideoCallDemoData.createDemoMeeting(
        title: meetingTitle,
        channelName: channelName,
      );

      // Create local participant
      final localParticipant = VideoCallDemoData.createDemoParticipant(
        uid: participantUid,
        name: 'You',
        isLocalUser: true,
      );

      // Join channel
      await _videoCallService.joinChannel(
        channelName: channelName,
        uid: participantUid,
      );

      // Update state
      emit(
        state.copyWith(
          status: VideoCallStatus.connected,
          currentMeeting: meeting,
          participants: [localParticipant],
          localUid: participantUid,
          isAudioEnabled: true,
          isVideoEnabled: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: VideoCallStatus.failed,
          errorMessage: 'Failed to join meeting: $e',
        ),
      );
    }
  }

  /// Leave the current meeting
  Future<void> leaveMeeting() async {
    try {
      emit(state.copyWith(status: VideoCallStatus.disconnected));

      await _videoCallService.leaveChannel();

      emit(const VideoCallState());
    } catch (e) {
      emit(
        state.copyWith(
          status: VideoCallStatus.failed,
          errorMessage: 'Failed to leave meeting: $e',
        ),
      );
    }
  }

  /// Toggle audio mute/unmute
  Future<void> toggleAudio() async {
    try {
      if (_engine == null) {
        debugPrint('Engine not initialized for audio toggle');
        return;
      }

      if (state.status != VideoCallStatus.connected) {
        debugPrint('Cannot toggle audio - not connected to channel');
        return;
      }

      final newAudioState = !state.isAudioEnabled;

      debugPrint('Attempting to ${newAudioState ? 'unmute' : 'mute'} audio...');
      debugPrint('Engine state: ${_engine != null ? 'initialized' : 'null'}');
      debugPrint('Channel status: ${state.status}');

      // Use muteLocalAudioStream for safer toggling during active call
      // This stops/resumes publishing without disabling the entire audio module
      await _engine!.muteLocalAudioStream(!newAudioState);
      debugPrint('Local audio stream ${newAudioState ? 'unmuted' : 'muted'}');

      debugPrint('Audio ${newAudioState ? 'enabled' : 'muted'}');

      // Update local participant
      final updatedParticipants =
          state.participants.map((participant) {
            if (participant.isLocalUser) {
              return participant.copyWith(isAudioEnabled: newAudioState);
            }
            return participant;
          }).toList();

      emit(
        state.copyWith(
          isAudioEnabled: newAudioState,
          participants: updatedParticipants,
        ),
      );
    } catch (e) {
      debugPrint('Failed to toggle audio: $e');
      emit(
        state.copyWith(
          status: VideoCallStatus.failed,
          errorMessage: 'Failed to toggle audio: $e',
        ),
      );
    }
  }

  /// Toggle video enable/disable
  Future<void> toggleVideo() async {
    try {
      if (_engine == null) {
        debugPrint('Engine not initialized for video toggle');
        return;
      }

      if (state.status != VideoCallStatus.connected) {
        debugPrint('Cannot toggle video - not connected to channel');
        return;
      }

      final newVideoState = !state.isVideoEnabled;

      debugPrint(
        'Attempting to ${newVideoState ? 'enable' : 'disable'} video...',
      );
      debugPrint('Engine state: ${_engine != null ? 'initialized' : 'null'}');
      debugPrint('Channel status: ${state.status}');

      // Use muteLocalVideoStream for safer toggling during active call
      // This stops/resumes publishing without disabling the entire video module
      await _engine!.muteLocalVideoStream(!newVideoState);
      debugPrint('Local video stream ${newVideoState ? 'unmuted' : 'muted'}');

      debugPrint('Video ${newVideoState ? 'enabled' : 'disabled'}');

      // Update local participant
      final updatedParticipants =
          state.participants.map((participant) {
            if (participant.isLocalUser) {
              return participant.copyWith(isVideoEnabled: newVideoState);
            }
            return participant;
          }).toList();

      emit(
        state.copyWith(
          isVideoEnabled: newVideoState,
          participants: updatedParticipants,
        ),
      );
    } catch (e) {
      debugPrint('Failed to toggle video: $e');
      emit(
        state.copyWith(
          status: VideoCallStatus.failed,
          errorMessage: 'Failed to toggle video: $e',
        ),
      );
    }
  }

  /// Toggle screen sharing
  Future<void> toggleScreenSharing() async {
    try {
      if (_engine == null) return;

      final newScreenSharingState = !state.isScreenSharing;

      if (newScreenSharingState) {
        await _engine!.startScreenCapture(
          const ScreenCaptureParameters2(
            captureVideo: true,
            captureAudio: true,
            videoParams: ScreenVideoParameters(
              dimensions: VideoDimensions(width: 1280, height: 720),
              frameRate: 15,
              bitrate: 1130,
            ),
          ),
        );
      } else {
        await _engine!.stopScreenCapture();
      }

      // Update local participant
      final updatedParticipants =
          state.participants.map((participant) {
            if (participant.isLocalUser) {
              return participant.copyWith(
                isScreenSharing: newScreenSharingState,
              );
            }
            return participant;
          }).toList();

      emit(
        state.copyWith(
          isScreenSharing: newScreenSharingState,
          participants: updatedParticipants,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: VideoCallStatus.failed,
          errorMessage: 'Failed to toggle screen sharing: $e',
        ),
      );
    }
  }

  /// Add a remote participant
  void addRemoteParticipant(int uid, String name) {
    final participant = VideoCallDemoData.createDemoParticipant(
      uid: uid,
      name: name,
    );

    final updatedParticipants = List<Participant>.from(state.participants)
      ..add(participant);

    emit(state.copyWith(participants: updatedParticipants, remoteUid: uid));
  }

  /// Remove a remote participant
  void removeRemoteParticipant(int uid) {
    final updatedParticipants =
        state.participants
            .where((participant) => participant.uid != uid)
            .toList();

    emit(
      state.copyWith(
        participants: updatedParticipants,
        remoteUid:
            updatedParticipants.isNotEmpty
                ? updatedParticipants.first.uid
                : null,
      ),
    );
  }

  /// Update participant state
  void updateParticipantState(
    int uid, {
    bool? isAudioEnabled,
    bool? isVideoEnabled,
    bool? isScreenSharing,
  }) {
    final updatedParticipants =
        state.participants.map((participant) {
          if (participant.uid == uid) {
            return participant.copyWith(
              isAudioEnabled: isAudioEnabled ?? participant.isAudioEnabled,
              isVideoEnabled: isVideoEnabled ?? participant.isVideoEnabled,
              isScreenSharing: isScreenSharing ?? participant.isScreenSharing,
            );
          }
          return participant;
        }).toList();

    emit(state.copyWith(participants: updatedParticipants));
  }

  /// Clear error message
  void clearError() {
    if (state.hasError) {
      emit(state.copyWith(errorMessage: null));
    }
  }

  /// Set up Agora event handlers
  void _setupEventHandlers() {
    if (_engine == null) return;

    // User joined event
    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          addRemoteParticipant(remoteUid, 'User $remoteUid');
        },
        onUserOffline: (
          RtcConnection connection,
          int remoteUid,
          UserOfflineReasonType reason,
        ) {
          removeRemoteParticipant(remoteUid);
        },
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          emit(state.copyWith(status: VideoCallStatus.connected));
        },
        onLeaveChannel: (RtcConnection connection, RtcStats stats) {
          emit(state.copyWith(status: VideoCallStatus.idle));
        },
        onError: (ErrorCodeType err, String msg) {
          emit(
            state.copyWith(
              status: VideoCallStatus.failed,
              errorMessage: 'Agora error: $msg',
            ),
          );
        },
        onConnectionStateChanged: (
          RtcConnection connection,
          ConnectionStateType connectionState,
          ConnectionChangedReasonType reason,
        ) {
          if (connectionState ==
              ConnectionStateType.connectionStateReconnecting) {
            emit(state.copyWith(status: VideoCallStatus.reconnecting));
          }
        },
        onRemoteAudioStateChanged: (
          RtcConnection connection,
          int remoteUid,
          RemoteAudioState state,
          RemoteAudioStateReason reason,
          int elapsed,
        ) {
          debugPrint(
            'Remote audio state changed: UID=$remoteUid, State=$state, Reason=$reason',
          );
          // Update remote participant audio state
          updateParticipantState(
            remoteUid,
            isAudioEnabled:
                state == RemoteAudioState.remoteAudioStateStarting ||
                state == RemoteAudioState.remoteAudioStateDecoding,
          );
        },
        onRemoteVideoStateChanged: (
          RtcConnection connection,
          int remoteUid,
          RemoteVideoState state,
          RemoteVideoStateReason reason,
          int elapsed,
        ) {
          debugPrint(
            'Remote video state changed: UID=$remoteUid, State=$state, Reason=$reason',
          );
          // Update remote participant video state
          updateParticipantState(
            remoteUid,
            isVideoEnabled:
                state == RemoteVideoState.remoteVideoStateStarting ||
                state == RemoteVideoState.remoteVideoStateDecoding,
          );
        },
      ),
    );
  }

  /// Get the RTC engine instance
  RtcEngine? get engine => _engine;

  /// Check if engine is initialized
  bool get isEngineInitialized => _engine != null && _isInitialized;

  @override
  Future<void> close() async {
    await _videoCallService.dispose();
    await _engine?.release();
    return super.close();
  }
}
