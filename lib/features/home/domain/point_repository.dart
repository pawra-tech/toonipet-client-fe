// TODO(#7): API 명세서에 포인트 개념이 없음. 백엔드 확인 후 Impl 추가
/// 보유 포인트 조회.
abstract interface class PointRepository {
  /// 현재 보유 포인트를 가져온다. 네트워크·인증 오류는 예외로 던진다.
  Future<int> fetchPoint();
}
