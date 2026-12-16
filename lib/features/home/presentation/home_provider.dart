import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/features/home/data/home_repository_provider.dart';
import 'package:toonipet_client_fe/features/home/domain/growth.dart';

// 홈 화면 데이터. 출처가 다른 값을 하나로 합치지 않아 한쪽만 실패해도 나머지는 그대로 보여 줄 수 있다.

/// 레벨·경험치·아바타 (PetStatusCard, 아바타 이미지)
final growthProvider = FutureProvider<Growth>(
  (ref) => ref.watch(growthRepositoryProvider).fetchGrowth(),
);

/// 반려동물 이름 (PetStatusCard)
final petNameProvider = FutureProvider<String>(
  (ref) => ref.watch(petProfileRepositoryProvider).fetchPetName(),
);

/// 보유 포인트 (PointChip)
final pointProvider = FutureProvider<int>(
  (ref) => ref.watch(pointRepositoryProvider).fetchPoint(),
);
