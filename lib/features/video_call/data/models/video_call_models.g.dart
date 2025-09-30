// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'video_call_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Participant _$ParticipantFromJson(Map<String, dynamic> json) => Participant(
      uid: (json['uid'] as num).toInt(),
      name: json['name'] as String,
      avatar: json['avatar'] as String?,
      isAudioEnabled: json['isAudioEnabled'] as bool? ?? true,
      isVideoEnabled: json['isVideoEnabled'] as bool? ?? true,
      isScreenSharing: json['isScreenSharing'] as bool? ?? false,
      isLocalUser: json['isLocalUser'] as bool? ?? false,
    );

Map<String, dynamic> _$ParticipantToJson(Participant instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'name': instance.name,
      'avatar': instance.avatar,
      'isAudioEnabled': instance.isAudioEnabled,
      'isVideoEnabled': instance.isVideoEnabled,
      'isScreenSharing': instance.isScreenSharing,
      'isLocalUser': instance.isLocalUser,
    };

Meeting _$MeetingFromJson(Map<String, dynamic> json) => Meeting(
      id: json['id'] as String,
      channelName: json['channelName'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      participants: (json['participants'] as List<dynamic>?)
              ?.map((e) => Participant.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      startedAt: json['startedAt'] == null
          ? null
          : DateTime.parse(json['startedAt'] as String),
      endedAt: json['endedAt'] == null
          ? null
          : DateTime.parse(json['endedAt'] as String),
      isActive: json['isActive'] as bool? ?? false,
    );

Map<String, dynamic> _$MeetingToJson(Meeting instance) => <String, dynamic>{
      'id': instance.id,
      'channelName': instance.channelName,
      'title': instance.title,
      'description': instance.description,
      'participants': instance.participants,
      'createdAt': instance.createdAt.toIso8601String(),
      'startedAt': instance.startedAt?.toIso8601String(),
      'endedAt': instance.endedAt?.toIso8601String(),
      'isActive': instance.isActive,
    };
