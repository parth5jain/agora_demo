import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'video_call_models.g.dart';

/// Participant model for video call users
@JsonSerializable()
class Participant extends Equatable {
  final int uid;
  final String name;
  final String? avatar;
  final bool isAudioEnabled;
  final bool isVideoEnabled;
  final bool isScreenSharing;
  final bool isLocalUser;

  const Participant({
    required this.uid,
    required this.name,
    this.avatar,
    this.isAudioEnabled = true,
    this.isVideoEnabled = true,
    this.isScreenSharing = false,
    this.isLocalUser = false,
  });

  factory Participant.fromJson(Map<String, dynamic> json) =>
      _$ParticipantFromJson(json);
  Map<String, dynamic> toJson() => _$ParticipantToJson(this);

  Participant copyWith({
    int? uid,
    String? name,
    String? avatar,
    bool? isAudioEnabled,
    bool? isVideoEnabled,
    bool? isScreenSharing,
    bool? isLocalUser,
  }) {
    return Participant(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      isAudioEnabled: isAudioEnabled ?? this.isAudioEnabled,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,
      isScreenSharing: isScreenSharing ?? this.isScreenSharing,
      isLocalUser: isLocalUser ?? this.isLocalUser,
    );
  }

  @override
  List<Object?> get props => [
    uid,
    name,
    avatar,
    isAudioEnabled,
    isVideoEnabled,
    isScreenSharing,
    isLocalUser,
  ];
}

/// Meeting model for video call sessions
@JsonSerializable()
class Meeting extends Equatable {
  final String id;
  final String channelName;
  final String title;
  final String? description;
  final List<Participant> participants;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final bool isActive;

  const Meeting({
    required this.id,
    required this.channelName,
    required this.title,
    this.description,
    this.participants = const [],
    required this.createdAt,
    this.startedAt,
    this.endedAt,
    this.isActive = false,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) =>
      _$MeetingFromJson(json);
  Map<String, dynamic> toJson() => _$MeetingToJson(this);

  Meeting copyWith({
    String? id,
    String? channelName,
    String? title,
    String? description,
    List<Participant>? participants,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? endedAt,
    bool? isActive,
  }) {
    return Meeting(
      id: id ?? this.id,
      channelName: channelName ?? this.channelName,
      title: title ?? this.title,
      description: description ?? this.description,
      participants: participants ?? this.participants,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  int get participantCount => participants.length;
  Duration? get duration {
    if (startedAt == null) return null;
    final endTime = endedAt ?? DateTime.now();
    return endTime.difference(startedAt!);
  }

  @override
  List<Object?> get props => [
    id,
    channelName,
    title,
    description,
    participants,
    createdAt,
    startedAt,
    endedAt,
    isActive,
  ];
}
