import 'package:json_annotation/json_annotation.dart';

part 'support.g.dart';

/// Support information from API
@JsonSerializable()
class Support {
  final String url;
  final String text;

  const Support({required this.url, required this.text});

  factory Support.fromJson(Map<String, dynamic> json) =>
      _$SupportFromJson(json);
  Map<String, dynamic> toJson() => _$SupportToJson(this);
}
