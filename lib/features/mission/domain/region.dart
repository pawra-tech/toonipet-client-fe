import 'package:freezed_annotation/freezed_annotation.dart';

part 'region.freezed.dart';

/// 장소 미션 지역 필터에 쓰는 행정구역. 시·도는 [districts]에 하위 시·군·구를 담고, 시·군·구는 빈 목록이다.
// TODO(#27): 지역 목록 API·코드 형식이 백엔드와 미정. 정해지면 필드 이름과 구조를 맞춘다
@freezed
abstract class Region with _$Region {
  const factory Region({
    /// 미션 목록 조회에 넘기는 지역 코드. 시·도 코드를 넘기면 그 시·도 전체를 뜻한다.
    required String code,
    required String name,
    @Default(<Region>[]) List<Region> districts,
  }) = _Region;
}
