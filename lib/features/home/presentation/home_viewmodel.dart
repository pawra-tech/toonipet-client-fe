import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:toonipet_client_fe/features/home/domain/growth.dart';
import 'package:toonipet_client_fe/features/home/presentation/home_provider.dart';

part 'home_viewmodel.freezed.dart';

/// 상태 카드·아바타에 필요한 값. 성장(API-006)과 이름이 둘 다 와야 만들어진다.
@freezed
abstract class HomeStatus with _$HomeStatus {
  const factory HomeStatus({
    required String name,
    required int level,
    required double progress,
    required String avatarImageUrl,
  }) = _HomeStatus;
}

/// 홈 화면 상태. 출처가 다른 포인트는 따로 두어 포인트만 실패해도 나머지는 그린다.
@freezed
abstract class HomeUiState with _$HomeUiState {
  const factory HomeUiState({
    required AsyncValue<HomeStatus> status,
    required AsyncValue<int> point,
  }) = _HomeUiState;
}

final homeViewModelProvider = NotifierProvider<HomeViewModel, HomeUiState>(
  HomeViewModel.new,
);

/// 홈 화면의 뷰모델. 데이터 provider를 화면 상태로 조합하고 화면 동작(다시 시도)을 담당한다.
class HomeViewModel extends Notifier<HomeUiState> {
  @override
  HomeUiState build() {
    return HomeUiState(
      status: _combineStatus(
        ref.watch(growthProvider),
        ref.watch(petNameProvider),
      ),
      point: ref.watch(pointProvider),
    );
  }

  /// 실패한 조회만 다시 불러온다. 성공한 값은 그대로 두어 요청을 아낀다.
  void retry() {
    // 다시 불러오는 중에도 이전 에러가 남아 hasError가 true이므로, 로딩 중이면 건너뛰어 같은 요청을 거듭 보내지 않는다.
    bool needsRetry(AsyncValue<Object?> value) =>
        value.hasError && !value.isLoading;

    if (needsRetry(ref.read(growthProvider))) ref.invalidate(growthProvider);
    if (needsRetry(ref.read(petNameProvider))) ref.invalidate(petNameProvider);
    if (needsRetry(ref.read(pointProvider))) ref.invalidate(pointProvider);
  }

  // 에러 뒤 다시 불러오는 동안 Riverpod 3은 이전 에러를 함께 가진 AsyncLoading을 내므로(hasError도 true),
  // 에러보다 "값 없이 로딩 중"을 먼저 확인해야 다시 시도 중에 이전 에러 대신 로딩을 보여 준다.
  AsyncValue<HomeStatus> _combineStatus(
    AsyncValue<Growth> growth,
    AsyncValue<String> name,
  ) {
    bool isReloadingWithoutValue(AsyncValue<Object?> value) =>
        value.isLoading && !value.hasValue;

    if (isReloadingWithoutValue(growth) || isReloadingWithoutValue(name)) {
      return const AsyncLoading();
    }
    if (growth case AsyncValue(:final error?, :final stackTrace)) {
      return AsyncError(error, stackTrace ?? StackTrace.current);
    }
    if (name case AsyncValue(:final error?, :final stackTrace)) {
      return AsyncError(error, stackTrace ?? StackTrace.current);
    }
    if (growth case AsyncValue(value: final growthValue?)) {
      if (name case AsyncValue(value: final nameValue?)) {
        return AsyncData(
          HomeStatus(
            name: nameValue,
            level: growthValue.level,
            progress: growthValue.progress,
            avatarImageUrl: growthValue.avatarImageUrl,
          ),
        );
      }
    }
    return const AsyncLoading();
  }
}
