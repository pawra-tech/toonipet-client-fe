import 'package:toonipet_client_fe/features/home/data/growth_response.dart';
import 'package:toonipet_client_fe/features/home/domain/growth.dart';
import 'package:toonipet_client_fe/features/home/domain/growth_repository.dart';

/// API-006 연동 전까지 쓰는 가짜 구현. 명세 응답 예시를 실제 응답처럼 파싱해 돌려준다.
class FakeGrowthRepository implements GrowthRepository {
  const FakeGrowthRepository({
    this.shouldFail = false,
    this.delay = const Duration(milliseconds: 800),
  });

  /// true면 [delay] 뒤 예외를 던진다. 에러 화면 확인용(테스트·Widgetbook)이며 앱에서는 false다.
  final bool shouldFail;

  /// 로딩 화면이 보이도록 넣는 응답 지연
  final Duration delay;

  /// API-006 응답 형식 그대로. 값은 Figma 시안(LV.7, 56%)에 맞췄고, 아바타는 앱에 넣은 샘플 이미지(asset:)를 가리킨다.
  // TODO(#7): API 연동 시 이 Fake와 assets/images/home_avatar_sample.png를 함께 삭제
  static const _sampleResponse = <String, dynamic>{
    'level': 7,
    'currentXp': 56,
    'nextLevelXp': 100,
    'avatarImageUrl': 'asset:///assets/images/home_avatar_sample.png',
  };

  @override
  Future<Growth> fetchGrowth() async {
    await Future<void>.delayed(delay);
    if (shouldFail) {
      throw Exception('FakeGrowthRepository: shouldFail');
    }
    return GrowthResponse.fromJson(_sampleResponse).toDomain();
  }
}
