/// 앱 전체 Riverpod 자동 재시도 정책. `main.dart`·테스트·Widgetbook이 같은 정책을 쓴다.
///
/// 자동 재시도는 끈다. 화면마다 사용자가 누르는 "다시 시도"가 있고, 401처럼 다시 해도 소용없는 오류를
/// 오래(기본 최대 10회) 반복하는 것보다 바로 알리는 편이 낫다. 일시적인 네트워크 오류 재시도는
/// 네트워크 계층(HTTP 클라이언트)에서 짧게 처리한다.
Duration? appProviderRetry(int retryCount, Object error) => null;
