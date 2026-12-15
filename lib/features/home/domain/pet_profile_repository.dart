// TODO(#7): 출처 API 미정. 후보는 API-007 내 프로필(nickname) 또는 API-008 반려동물 목록(pets[].name, 대표 반려동물 기준 미정). 백엔드 확인 후 Impl 추가
/// 홈에 표시할 반려동물 이름 조회.
abstract interface class PetProfileRepository {
  /// 홈 상태 카드에 보여 줄 이름을 가져온다. 네트워크·인증 오류는 예외로 던진다.
  Future<String> fetchPetName();
}
