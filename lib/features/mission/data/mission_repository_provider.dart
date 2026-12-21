import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_region_repository.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/domain/region_repository.dart';

// 화면·provider는 인터페이스 타입만 보고, 실제 API가 준비되면 여기서 Fake를 Impl로 바꾼다.

// TODO(#27): 미션 목록 API 명세 확정(전체 회의) 후 MissionRepositoryImpl로 교체
final missionRepositoryProvider = Provider<MissionRepository>(
  (ref) => const FakeMissionRepository(),
);

// TODO(#27): 지역 목록 API 명세 확정(전체 회의) 후 RegionRepositoryImpl로 교체
final regionRepositoryProvider = Provider<RegionRepository>(
  (ref) => const FakeRegionRepository(),
);
