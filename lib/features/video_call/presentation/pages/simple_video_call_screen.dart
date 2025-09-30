import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:agora_demo/core/constants/app_constants.dart';
import '../bloc/video_call_cubit.dart';
import '../bloc/video_call_state.dart';
import '../../../../shared/theme/app_theme.dart';

class SimpleVideoCallScreen extends StatefulWidget {
  final String channelName;
  final String meetingTitle;
  final String userName;

  const SimpleVideoCallScreen({
    super.key,
    required this.channelName,
    required this.meetingTitle,
    required this.userName,
  });

  @override
  State<SimpleVideoCallScreen> createState() => _SimpleVideoCallScreenState();
}

class _SimpleVideoCallScreenState extends State<SimpleVideoCallScreen> {
  late VideoCallCubit _videoCallCubit;
  late RtcEngine _engine;

  @override
  void initState() {
    super.initState();

    _videoCallCubit = VideoCallCubit();

    // Initialize the cubit first, then get the engine
    _initializeEngine();
  }

  Future<void> _initializeEngine() async {
    try {
      await _videoCallCubit.initialize();
      _engine = _videoCallCubit.engine!;

      // Setup event handlers
      _setupEventHandlers();

      // Join meeting
      await _joinMeeting();
    } catch (e) {
      // Handle initialization error silently
      // Error will be shown through the cubit state
      debugPrint('error initializing engine: $e');
    }
  }

  void _setupEventHandlers() {
    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          _setupRemoteVideo(remoteUid);
        },
        onUserOffline:
            (
              RtcConnection connection,
              int remoteUid,
              UserOfflineReasonType reason,
            ) {},
        onError: (ErrorCodeType err, String msg) {},
      ),
    );
  }

  Future<void> _joinMeeting() async {
    try {
      await _videoCallCubit.joinMeeting(
        channelName: widget.channelName,
        meetingTitle: widget.meetingTitle,
      );

      // Setup video views after joining
      _setupVideoViews();
    } catch (e) {
      // Handle join meeting error silently
      // Error will be shown through the cubit state
    }
  }

  void _setupVideoViews() {
    // Setup local video view
    _engine.setupLocalVideo(
      const VideoCanvas(
        uid: 0,
        view: null, // Will be set by AgoraVideoView
      ),
    );
  }

  void _setupRemoteVideo(int uid) {
    // Setup remote video view
    _engine.setupRemoteVideo(
      VideoCanvas(
        uid: uid,
        view: null, // Will be set by AgoraVideoView
      ),
    );
  }

  Future<void> _toggleMute() async {
    try {
      debugPrint(
        'Toggling audio mute - current state: ${_videoCallCubit.state.isAudioEnabled}',
      );
      await _videoCallCubit.toggleAudio();
      debugPrint(
        'Audio toggle completed - new state: ${_videoCallCubit.state.isAudioEnabled}',
      );
    } catch (e) {
      debugPrint('Error toggling audio: $e');
    }
  }

  Future<void> _toggleVideo() async {
    try {
      debugPrint(
        'Toggling video - current state: ${_videoCallCubit.state.isVideoEnabled}',
      );
      await _videoCallCubit.toggleVideo();
      debugPrint(
        'Video toggle completed - new state: ${_videoCallCubit.state.isVideoEnabled}',
      );
    } catch (e) {
      debugPrint('Error toggling video: $e');
    }
  }

  Future<void> _toggleScreenSharing() async {
    try {
      // Use the cubit's screen sharing state
      final currentState = _videoCallCubit.state.isScreenSharing;

      if (!currentState) {
        // Start screen sharing - following official documentation

        // Configure screen capture parameters according to official docs
        const screenCaptureParams = ScreenCaptureParameters2(
          captureVideo: true,
          captureAudio: true,
          videoParams: ScreenVideoParameters(
            dimensions: VideoDimensions(width: 1280, height: 720),
            frameRate: 15,
            bitrate: 1130,
          ),
          audioParams: ScreenAudioParameters(
            sampleRate: 16000,
            channels: 2,
            captureSignalVolume: 100,
          ),
        );

        // Start screen capture
        await _engine.startScreenCapture(screenCaptureParams);

        // Update channel media options to publish screen capture
        // Following official documentation pattern
        const options = ChannelMediaOptions(
          publishScreenCaptureVideo: true,
          publishScreenCaptureAudio: true,
          publishCameraTrack: false, // Disable camera when screen sharing
          publishMicrophoneTrack: false, // Disable mic when screen sharing
        );

        await _engine.updateChannelMediaOptions(options);
      } else {
        // Stop screen sharing

        await _engine.stopScreenCapture();

        // Update channel media options to re-enable camera and mic
        const options = ChannelMediaOptions(
          publishScreenCaptureVideo: false,
          publishScreenCaptureAudio: false,
          publishCameraTrack: true, // Re-enable camera
          publishMicrophoneTrack: true, // Re-enable mic
        );

        await _engine.updateChannelMediaOptions(options);
      }

      // Use cubit method to toggle screen sharing state
      await _videoCallCubit.toggleScreenSharing();
    } catch (e) {
      // Handle screen sharing error silently
      // Error will be shown through the cubit state
    }
  }

  Future<void> _leaveChannel() async {
    await _videoCallCubit.leaveMeeting();

    // Navigate back to meeting list
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _videoCallCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _videoCallCubit,
      child: BlocBuilder<VideoCallCubit, VideoCallState>(
        builder: (context, state) {
          return PopScope(
            canPop: false, // Prevent default back behavior
            onPopInvokedWithResult: (didPop, result) async {
              if (!didPop) {
                await _handleBackPress();
              }
            },
            child: Scaffold(
              backgroundColor: AppTheme.blackColor,
              appBar: AppBar(
                title: Text(widget.meetingTitle),
                backgroundColor: AppTheme.blackColor,
                foregroundColor: AppTheme.whiteColor,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => _handleBackPress(),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.info_outline),
                    onPressed: () {
                      _showMeetingInfo();
                    },
                  ),
                ],
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    // Status
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      color: AppTheme.greyDarkColor,
                      child: Text(
                        state.errorMessage ?? 'Status: ${state.status.name}',
                        style: const TextStyle(color: AppTheme.whiteColor),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    // Video area
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        color: AppTheme.greyDarkColor,
                        child:
                            state.status == VideoCallStatus.connected
                                ? Stack(
                                  children: [
                                    // Main video area - shows screen sharing or remote video
                                    if (state.isScreenSharing)
                                      // Screen sharing view (full screen)
                                      SizedBox(
                                        width: double.infinity,
                                        height: double.infinity,
                                        child: AgoraVideoView(
                                          controller: VideoViewController(
                                            rtcEngine: _engine,
                                            canvas: const VideoCanvas(
                                              uid: 0,
                                            ), // Screen sharing from local user
                                          ),
                                        ),
                                      )
                                    else if (state.remoteUid != null)
                                      // Remote user video view
                                      SizedBox(
                                        width: double.infinity,
                                        height: double.infinity,
                                        child: Stack(
                                          children: [
                                            AgoraVideoView(
                                              controller:
                                                  VideoViewController.remote(
                                                    rtcEngine: _engine,
                                                    canvas: VideoCanvas(
                                                      uid: state.remoteUid!,
                                                    ),
                                                    connection: RtcConnection(
                                                      channelId:
                                                          widget.channelName,
                                                    ),
                                                  ),
                                            ),
                                            // Remote user mute indicators
                                            Positioned(
                                              top: 20,
                                              left: 20,
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  // Audio mute indicator for remote user
                                                  if (!_isRemoteUserAudioEnabled(
                                                    state,
                                                  ))
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            6,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color:
                                                            AppTheme.redColor,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              6,
                                                            ),
                                                      ),
                                                      child: const Icon(
                                                        Icons.mic_off,
                                                        color:
                                                            AppTheme.whiteColor,
                                                        size: 16,
                                                      ),
                                                    ),
                                                  // Video mute indicator for remote user
                                                  if (!_isRemoteUserVideoEnabled(
                                                    state,
                                                  ))
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            6,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color:
                                                            AppTheme.redColor,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              6,
                                                            ),
                                                      ),
                                                      child: const Icon(
                                                        Icons.videocam_off,
                                                        color:
                                                            AppTheme.whiteColor,
                                                        size: 16,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            // Remote user name label
                                            Positioned(
                                              bottom: 20,
                                              left: 20,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 6,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: AppTheme.blackColor
                                                      .withValues(alpha: 0.7),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  _getRemoteUserName(state),
                                                  style: const TextStyle(
                                                    color: AppTheme.whiteColor,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    else
                                      // No remote user message
                                      const Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.videocam_off,
                                              color: AppTheme.whiteColor,
                                              size: 64,
                                            ),
                                            SizedBox(height: 16),
                                            Text(
                                              'Waiting for other participants...',
                                              style: TextStyle(
                                                color: AppTheme.whiteColor,
                                                fontSize: 18,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                    // Local video preview (small overlay)
                                    if (!state.isScreenSharing)
                                      Positioned(
                                        top: 20,
                                        right: 20,
                                        child: Container(
                                          width: 120,
                                          height: 160,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: AppTheme.whiteColor,
                                              width: 2,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            child: Stack(
                                              children: [
                                                AgoraVideoView(
                                                  controller:
                                                      VideoViewController(
                                                        rtcEngine: _engine,
                                                        canvas:
                                                            const VideoCanvas(
                                                              uid: 0,
                                                            ),
                                                      ),
                                                ),
                                                // Mute indicators overlay
                                                Positioned(
                                                  top: 8,
                                                  left: 8,
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      // Audio mute indicator
                                                      if (!state.isAudioEnabled)
                                                        Container(
                                                          padding:
                                                              const EdgeInsets.all(
                                                                4,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color:
                                                                AppTheme
                                                                    .redColor,
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  4,
                                                                ),
                                                          ),
                                                          child: const Icon(
                                                            Icons.mic_off,
                                                            color:
                                                                AppTheme
                                                                    .whiteColor,
                                                            size: 12,
                                                          ),
                                                        ),
                                                      // Video mute indicator
                                                      if (!state.isVideoEnabled)
                                                        Container(
                                                          padding:
                                                              const EdgeInsets.all(
                                                                4,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color:
                                                                AppTheme
                                                                    .redColor,
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  4,
                                                                ),
                                                          ),
                                                          child: const Icon(
                                                            Icons.videocam_off,
                                                            color:
                                                                AppTheme
                                                                    .whiteColor,
                                                            size: 12,
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                                // Local user label
                                                Positioned(
                                                  bottom: 8,
                                                  left: 8,
                                                  right: 8,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 6,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: AppTheme.blackColor
                                                          .withValues(
                                                            alpha: 0.7,
                                                          ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            4,
                                                          ),
                                                    ),
                                                    child: const Text(
                                                      'You',
                                                      style: TextStyle(
                                                        color:
                                                            AppTheme.whiteColor,
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                      textAlign:
                                                          TextAlign.center,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),

                                    // Screen sharing indicator
                                    if (state.isScreenSharing)
                                      Positioned(
                                        top: 20,
                                        left: 20,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.redColor,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.screen_share,
                                                color: AppTheme.whiteColor,
                                                size: 16,
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                'Screen Sharing',
                                                style: TextStyle(
                                                  color: AppTheme.whiteColor,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                )
                                : const Center(
                                  child: CircularProgressIndicator(
                                    color: AppTheme.whiteColor,
                                  ),
                                ),
                      ),
                    ),

                    // Control buttons
                    Container(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Mute button
                          FloatingActionButton(
                            heroTag: "mute_button",
                            onPressed: _toggleMute,
                            backgroundColor:
                                state.isAudioEnabled
                                    ? AppTheme.greyDarkColor
                                    : AppTheme.redColor,
                            child: Icon(
                              state.isAudioEnabled ? Icons.mic : Icons.mic_off,
                              color: AppTheme.whiteColor,
                            ),
                          ),

                          // Video button
                          FloatingActionButton(
                            heroTag: "video_button",
                            onPressed: _toggleVideo,
                            backgroundColor:
                                state.isVideoEnabled
                                    ? AppTheme.greyDarkColor
                                    : AppTheme.redColor,
                            child: Icon(
                              state.isVideoEnabled
                                  ? Icons.videocam
                                  : Icons.videocam_off,
                              color: AppTheme.whiteColor,
                            ),
                          ),

                          // Screen sharing button
                          FloatingActionButton(
                            heroTag: "screen_share_button",
                            onPressed: _toggleScreenSharing,
                            backgroundColor:
                                state.isScreenSharing
                                    ? AppTheme.blueColor
                                    : AppTheme.greyDarkColor,
                            child: Icon(
                              state.isScreenSharing
                                  ? Icons.stop_screen_share
                                  : Icons.screen_share,
                              color: AppTheme.whiteColor,
                            ),
                          ),

                          // End call button
                          FloatingActionButton(
                            heroTag: "end_call_button",
                            onPressed: _leaveChannel,
                            backgroundColor: AppTheme.redColor,
                            child: const Icon(
                              Icons.call_end,
                              color: AppTheme.whiteColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleBackPress() async {
    // Show confirmation dialog before leaving
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Leave Meeting?'),
            content: const Text('Are you sure you want to leave this meeting?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.redColor,
                ),
                child: const Text(
                  'Leave',
                  style: TextStyle(color: AppTheme.whiteColor),
                ),
              ),
            ],
          ),
    );

    if (shouldLeave == true) {
      await _leaveChannel();
    }
  }

  void _showMeetingInfo() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Meeting Information'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Channel: ${widget.channelName}'),
                const SizedBox(height: 8),
                Text('Title: ${widget.meetingTitle}'),
                const SizedBox(height: 8),
                Text('User: ${widget.userName}'),
                const SizedBox(height: 8),
                const Text('App ID: ${AppConstants.agoraAppId}'),
                const SizedBox(height: 8),
                Text('Status: ${_videoCallCubit.state.status.name}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  /// Check if remote user audio is enabled
  bool _isRemoteUserAudioEnabled(VideoCallState state) {
    if (state.remoteUid == null) return true;

    final remoteParticipant =
        state.participants
            .where((p) => p.uid == state.remoteUid && !p.isLocalUser)
            .firstOrNull;

    return remoteParticipant?.isAudioEnabled ?? true;
  }

  /// Check if remote user video is enabled
  bool _isRemoteUserVideoEnabled(VideoCallState state) {
    if (state.remoteUid == null) return true;

    final remoteParticipant =
        state.participants
            .where((p) => p.uid == state.remoteUid && !p.isLocalUser)
            .firstOrNull;

    return remoteParticipant?.isVideoEnabled ?? true;
  }

  /// Get remote user name
  String _getRemoteUserName(VideoCallState state) {
    if (state.remoteUid == null) return 'Unknown User';

    final remoteParticipant =
        state.participants
            .where((p) => p.uid == state.remoteUid && !p.isLocalUser)
            .firstOrNull;

    return remoteParticipant?.name ?? 'User ${state.remoteUid}';
  }
}
