/// 미션 진행 상태 (API `status`). 목록·상세·제출 결과가 함께 쓴다.
enum MissionStatus {
  /// 수락 전 (`AVAILABLE`). 카드에 상태 뱃지 없이 보상만 보인다.
  available,

  /// 수락해서 진행 중 (`IN_PROGRESS`). 제출 후 검토를 기다리는 동안도 포함하며 화면에는 "대기중"으로 표기한다.
  inProgress,

  /// 달성 (`COMPLETED`). 화면에는 "완료"로 표기한다.
  completed,
}
