import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/features/home/data/fake_growth_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_pet_profile_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_point_repository.dart';
import 'package:toonipet_client_fe/features/home/domain/growth_repository.dart';
import 'package:toonipet_client_fe/features/home/domain/pet_profile_repository.dart';
import 'package:toonipet_client_fe/features/home/domain/point_repository.dart';

// 화면·provider는 인터페이스 타입만 보고, 실제 API가 준비되면 여기서 Fake를 Impl로 바꾼다.

// TODO(#7): API-006 개발 서버 확인 후 GrowthRepositoryImpl로 교체
final growthRepositoryProvider = Provider<GrowthRepository>(
  (ref) => const FakeGrowthRepository(),
);

final petProfileRepositoryProvider = Provider<PetProfileRepository>(
  (ref) => const FakePetProfileRepository(),
);

final pointRepositoryProvider = Provider<PointRepository>(
  (ref) => const FakePointRepository(),
);
