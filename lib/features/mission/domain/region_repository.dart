import 'package:toonipet_client_fe/features/mission/domain/region.dart';

/// 지역 목록 조회 (API 미정).
abstract interface class RegionRepository {
  /// 시·도 목록을 하위 시·군·구와 함께 가져온다. 네트워크·인증 오류는 예외로 던진다.
  Future<List<Region>> fetchRegions();
}
