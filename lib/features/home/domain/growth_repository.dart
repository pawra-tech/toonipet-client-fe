import 'package:toonipet_client_fe/features/home/domain/growth.dart';

/// 성장 상태 조회 (API-006 `GET /users/me/growth`).
abstract interface class GrowthRepository {
  /// 현재 레벨·경험치·아바타를 가져온다. 네트워크·인증 오류는 예외로 던진다.
  Future<Growth> fetchGrowth();
}
