import 'package:toonipet_client_fe/features/home/domain/pet_profile_repository.dart';

/// 출처 API가 정해지기 전까지 쓰는 가짜 구현. Figma 시안 값을 돌려준다.
class FakePetProfileRepository implements PetProfileRepository {
  const FakePetProfileRepository({
    this.shouldFail = false,
    this.delay = const Duration(milliseconds: 800),
  });

  /// true면 [delay] 뒤 예외를 던진다. 에러 화면 확인용(테스트·Widgetbook)이며 앱에서는 false다.
  final bool shouldFail;

  /// 로딩 화면이 보이도록 넣는 응답 지연
  final Duration delay;

  @override
  Future<String> fetchPetName() async {
    await Future<void>.delayed(delay);
    if (shouldFail) {
      throw Exception('FakePetProfileRepository: shouldFail');
    }
    return '냥냥이';
  }
}
