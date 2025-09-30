import '../models/video_call_models.dart';

/// Demo data and utilities for video call functionality
class VideoCallDemoData {
  /// Generate a random meeting ID
  static String generateMeetingId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'meeting_$timestamp';
  }

  /// Generate a random channel name
  static String generateChannelName() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'channel_$timestamp';
  }

  /// Create a demo participant
  static Participant createDemoParticipant({
    required int uid,
    required String name,
    String? avatar,
    bool isLocalUser = false,
  }) {
    return Participant(
      uid: uid,
      name: name,
      avatar:
          avatar ?? 'https://reqres.in/img/faces/${(uid % 6) + 1}-image.jpg',
      isLocalUser: isLocalUser,
    );
  }

  /// Create a demo meeting
  static Meeting createDemoMeeting({
    required String title,
    String? description,
    String? channelName,
    List<Participant>? participants,
  }) {
    return Meeting(
      id: generateMeetingId(),
      channelName: channelName ?? generateChannelName(),
      title: title,
      description: description,
      participants: participants ?? [],
      createdAt: DateTime.now(),
    );
  }
}


