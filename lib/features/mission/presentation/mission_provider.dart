import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/domain/region.dart';

/// 미션 목록 조회 조건. 레코드라 값이 같으면 같은 조건으로 보고 캐시를 함께 쓴다.
typedef MissionQuery = ({
  MissionType type,
  MissionStatus? status,
  String? regionCode,
});

/// 조건별 미션 목록. 한 번 본 탭·필터는 캐시해 다시 돌아오면 바로 보여 주고,
/// 미션 상태가 바뀌면 이 provider 전체를 invalidate해 모든 조건을 새로 받게 한다.
final missionsProvider = FutureProvider.family<List<Mission>, MissionQuery>(
  (ref, query) => ref
      .watch(missionRepositoryProvider)
      .fetchMissions(
        type: query.type,
        status: query.status,
        regionCode: query.regionCode,
      ),
);

/// 지역 선택 시트의 시·도·시·군·구 목록
final regionsProvider = FutureProvider<List<Region>>(
  (ref) => ref.watch(regionRepositoryProvider).fetchRegions(),
);
