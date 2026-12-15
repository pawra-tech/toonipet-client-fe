import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:toonipet_client_fe/features/home/domain/growth.dart';

part 'growth_response.freezed.dart';
part 'growth_response.g.dart';

/// API-006 응답 본문. 필드는 명세와 1:1로 맞춘다.
@freezed
abstract class GrowthResponse with _$GrowthResponse {
  const GrowthResponse._();

  const factory GrowthResponse({
    required int level,
    required int currentXp,
    required int nextLevelXp,
    required String avatarImageUrl,
  }) = _GrowthResponse;

  factory GrowthResponse.fromJson(Map<String, dynamic> json) =>
      _$GrowthResponseFromJson(json);

  Growth toDomain() => Growth(
    level: level,
    currentXp: currentXp,
    nextLevelXp: nextLevelXp,
    avatarImageUrl: avatarImageUrl,
  );
}
