import 'package:toonipet_client_fe/features/mission/domain/region.dart';
import 'package:toonipet_client_fe/features/mission/domain/region_repository.dart';

/// 지역 목록 API가 정해지기 전까지 쓰는 가짜 구현. Figma 지역 선택 패널에 보이는 지역을 돌려준다.
// TODO(#27): 지역 목록 API 연동 시 삭제
class FakeRegionRepository implements RegionRepository {
  const FakeRegionRepository({
    this.shouldFail = false,
    this.delay = const Duration(milliseconds: 800),
  });

  /// true면 [delay] 뒤 예외를 던진다. 에러 화면 확인용(테스트·Widgetbook)이며 앱에서는 false다.
  final bool shouldFail;

  /// 로딩 화면이 보이도록 넣는 응답 지연
  final Duration delay;

  // 코드는 행정구역 코드 형식(시·도 2자리, 시·군·구 5자리)을 따른 예시 값이다.
  static const regions = <Region>[
    Region(
      code: '11',
      name: '서울',
      districts: [
        Region(code: '11110', name: '종로구'),
        Region(code: '11440', name: '마포구'),
        Region(code: '11680', name: '강남구'),
      ],
    ),
    Region(
      code: '28',
      name: '인천',
      districts: [
        Region(code: '28185', name: '연수구'),
        Region(code: '28200', name: '남동구'),
        Region(code: '28237', name: '부평구'),
        Region(code: '28177', name: '미추홀구'),
        Region(code: '28260', name: '서구'),
        Region(code: '28245', name: '계양구'),
      ],
    ),
    Region(
      code: '41',
      name: '경기',
      districts: [
        Region(code: '41111', name: '수원시 장안구'),
        Region(code: '41135', name: '성남시 분당구'),
      ],
    ),
    Region(
      code: '26',
      name: '부산',
      districts: [Region(code: '26350', name: '해운대구')],
    ),
    Region(
      code: '27',
      name: '대구',
      districts: [Region(code: '27110', name: '중구')],
    ),
    Region(
      code: '29',
      name: '광주',
      districts: [Region(code: '29110', name: '동구')],
    ),
    Region(
      code: '30',
      name: '대전',
      districts: [Region(code: '30200', name: '유성구')],
    ),
  ];

  @override
  Future<List<Region>> fetchRegions() async {
    await Future<void>.delayed(delay);
    if (shouldFail) {
      throw Exception('FakeRegionRepository: shouldFail');
    }
    return regions;
  }
}
