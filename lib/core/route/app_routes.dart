// 경로 상수만 두는 파일. 화면이 경로를 쓸 때 라우터(모든 화면을 import)를 통째로 가져와
// 화면 ↔ 라우터 import 순환이 생기지 않도록 라우터와 분리한다.

/// 앱 라우트 경로. 화면 이동은 문자열을 직접 쓰지 않고 이 상수로 한다.
abstract final class AppRoutes {
  static const home = '/home';
  static const mission = '/mission';
  static const shop = '/shop';
  static const my = '/my';

  /// 미션 상세 (바텀내비를 가리는 전체 화면)
  static String missionDetail(int missionId) => '$mission/$missionId';

  /// 미션 시작 뒤 사진 업로드
  static String missionUpload(int missionId) =>
      '${missionDetail(missionId)}/upload';

  /// 사진 제출 완료
  static String missionSubmitted(int missionId) =>
      '${missionUpload(missionId)}/done';
}
