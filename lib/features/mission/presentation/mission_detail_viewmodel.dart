import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_detail.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_provider.dart';

part 'mission_detail_viewmodel.freezed.dart';

/// 미션 상세 화면 상태
@freezed
abstract class MissionDetailUiState with _$MissionDetailUiState {
  const MissionDetailUiState._();

  const factory MissionDetailUiState({
    required AsyncValue<MissionDetail> detail,

    /// 미션 시작 요청을 보내는 중 (버튼을 비활성화해 두 번 보내지 않는다)
    @Default(false) bool isStarting,
  }) = _MissionDetailUiState;

  /// 수락 전 미션만 시작할 수 있다.
  bool get canStart => detail.value?.status == MissionStatus.available;
}

final missionDetailViewModelProvider = NotifierProvider.autoDispose
    .family<MissionDetailViewModel, MissionDetailUiState, int>(
      MissionDetailViewModel.new,
    );

/// 미션 상세 화면의 뷰모델. 상세를 보여 주고 미션 시작을 담당한다.
class MissionDetailViewModel extends Notifier<MissionDetailUiState> {
  MissionDetailViewModel(this.missionId);

  final int missionId;

  // 상세를 다시 받아 build가 다시 불려도 시작 중 표시가 풀리지 않도록 따로 들고 있는다.
  bool _isStarting = false;

  @override
  MissionDetailUiState build() => MissionDetailUiState(
    detail: ref.watch(missionDetailProvider(missionId)),
    isStarting: _isStarting,
  );

  /// 미션을 시작한다. 성공하면 true를 돌려주고 목록·상세를 새로 받게 해 "대기중"이 보이게 한다.
  Future<bool> start() async {
    if (_isStarting || !state.canStart) return false;
    _setStarting(true);
    try {
      await ref.read(missionRepositoryProvider).startMission(missionId);
      if (!ref.mounted) return true;
      // 목록은 탭·칩별로 캐시돼 있어 전체를 버린다.
      ref
        ..invalidate(missionsProvider)
        ..invalidate(missionDetailProvider(missionId));
      return true;
    } on Object {
      return false;
    } finally {
      if (ref.mounted) _setStarting(false);
    }
  }

  /// 상세 조회가 실패했을 때 다시 받는다.
  void retry() {
    final detail = state.detail;
    if (detail.hasError && !detail.isLoading) {
      ref.invalidate(missionDetailProvider(missionId));
    }
  }

  void _setStarting(bool isStarting) {
    _isStarting = isStarting;
    state = state.copyWith(isStarting: isStarting);
  }
}
