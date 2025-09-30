import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import '../constants/app_constants.dart';

/// Agora SDK Configuration and Initialization Service
class AgoraConfig {
  /// Initialize Agora RTC Engine
  static Future<RtcEngine> initialize() async {
    // Request permissions
    await _requestPermissions();

    // Create RTC Engine instance
    final engine = createAgoraRtcEngine();

    // Initialize the engine
    await engine.initialize(
      const RtcEngineContext(
        appId: AppConstants.agoraAppId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ),
    );

    // Enable video
    await engine.enableVideo();

    // Enable audio
    await engine.enableAudio();

    // Set audio profile
    await engine.setAudioProfile(
      profile: AudioProfileType.audioProfileDefault,
      scenario: AudioScenarioType.audioScenarioDefault,
    );

    // Set video encoder configuration for better performance
    await engine.setVideoEncoderConfiguration(
      const VideoEncoderConfiguration(
        dimensions: VideoDimensions(width: 640, height: 480),
        frameRate: 15,
        bitrate: 0, // Use default bitrate
        orientationMode: OrientationMode.orientationModeFixedPortrait,
        degradationPreference: DegradationPreference.maintainQuality,
      ),
    );

    // Enable audio and video modules by default
    await engine.enableAudio();
    await engine.enableVideo();

    debugPrint('Agora RTC Engine initialized successfully');
    debugPrint('Audio module enabled: true, Video module enabled: true');
    return engine;
  }

  /// Request necessary permissions for video calls
  static Future<void> _requestPermissions() async {
    // Request camera permission
    final cameraStatus = await Permission.camera.request();
    if (cameraStatus != PermissionStatus.granted) {
      throw Exception('Camera permission denied');
    }

    // Request microphone permission
    final microphoneStatus = await Permission.microphone.request();
    if (microphoneStatus != PermissionStatus.granted) {
      throw Exception('Microphone permission denied');
    }

    // Request storage permission for screen recording
    final storageStatus = await Permission.storage.request();
    if (storageStatus != PermissionStatus.granted) {
      // Storage permission is optional for basic functionality
    }
  }

  /// Get the Agora App ID
  static String get appId => AppConstants.agoraAppId;

  /// Check if permissions are granted
  static Future<bool> checkPermissions() async {
    final cameraGranted = await Permission.camera.isGranted;
    final microphoneGranted = await Permission.microphone.isGranted;

    return cameraGranted && microphoneGranted;
  }

  /// Request permissions if not granted
  static Future<bool> requestPermissions() async {
    try {
      await _requestPermissions();
      return true;
    } catch (e) {
      debugPrint('Permission request failed: $e');
      return false;
    }
  }
}
