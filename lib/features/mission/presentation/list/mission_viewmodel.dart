import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/domain/region.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_provider.dart';

part 'mission_viewmodel.freezed.dart';

/// 지역 선택 결과. [district]가 null이면 [province] 전체("인천 전체")다.
@freezed
abstract class RegionSelection with _$RegionSelection {
  const RegionSelection._();

  const factory RegionSelection({required Region province, Region? district}) =
      _RegionSelection;

  /// 미션 목록 조회에 넘기는 코드. 시·도 전체면 시·도 코드다.
  String get code => district?.code ?? province.code;

  /// 헤더 지역 버튼 문구
  // TODO(#27): 시안은 "인천광역시 연수구"처럼 시·도 정식 명칭. 지역 API에 정식 명칭이 오는지 확인 후 맞춘다
  String get label => '${province.name} ${district?.name ?? '전체'}';
}

/// 사용자가 고른 탭·상태 필터·지역. 화면을 떠나도 유지되어 다시 들어오면 마지막 선택을 보여 준다.
@freezed
abstract class MissionFilter with _$MissionFilter {
  const MissionFilter._();

  const factory MissionFilter({
    @Default(MissionType.activity) MissionType tab,

    /// null이면 "전체" 칩
    MissionStatus? status,

    /// null이면 지역을 고르지 않은 상태로, 장소 미션을 지역 구분 없이 보여 준다.
    // TODO(#27): 처음 진입 시 기본 지역(회원 저장 지역·현재 위치 등)은 전체 회의 후 결정
    RegionSelection? region,
  }) = _MissionFilter;

  /// 이 선택으로 조회할 조건. 지역은 장소 미션에만 적용한다.
  /// 활동 탭 조건에 지역을 넣지 않아야 지역을 바꿔도 활동 목록 캐시를 그대로 쓰고 목록 전환도 일어나지 않는다.
  MissionQuery get query => (
    type: tab,
    status: status,
    regionCode: tab == MissionType.place ? region?.code : null,
  );
}

/// 목록이 비었을 때 보여 줄 안내 종류 (Figma 빈 상태 4종)
enum MissionEmptyReason {
  /// 장소 탭 · 전체: "이 지역에는 아직 장소 미션이 없어요"
  noPlaceMission,

  /// 활동 탭 · 전체: "아직 활동 미션이 없어요"
  noActivityMission,

  /// 대기중 칩: "대기중인 미션이 없어요"
  noInProgressMission,

  /// 완료 칩: "아직 완료한 미션이 없어요"
  noCompletedMission,
}

/// 미션 목록 화면 상태
@freezed
abstract class MissionUiState with _$MissionUiState {
  const MissionUiState._();

  const factory MissionUiState({
    required MissionFilter filter,
    required AsyncValue<List<Mission>> missions,

    /// 지역 선택 패널에 쓰는 지역 목록
    required AsyncValue<List<Region>> regions,
  }) = _MissionUiState;

  /// 목록이 비었을 때 어떤 안내를 보여 줄지. 상태 칩이 우선이고, "전체"일 때는 탭에 따라 나뉜다.
  MissionEmptyReason get emptyReason => switch ((filter.status, filter.tab)) {
    (MissionStatus.inProgress, _) => MissionEmptyReason.noInProgressMission,
    (MissionStatus.completed, _) => MissionEmptyReason.noCompletedMission,
    (_, MissionType.place) => MissionEmptyReason.noPlaceMission,
    (_, MissionType.activity) => MissionEmptyReason.noActivityMission,
  };
}

final _missionFilterProvider =
    NotifierProvider<_MissionFilterNotifier, MissionFilter>(
      _MissionFilterNotifier.new,
    );

class _MissionFilterNotifier extends Notifier<MissionFilter> {
  @override
  MissionFilter build() => const MissionFilter();

  // Notifier의 state는 바깥에서 바로 쓰지 않도록 뷰모델 메서드로만 바꾼다.
  void update(MissionFilter Function(MissionFilter) change) =>
      state = change(state);
}

final missionViewModelProvider =
    NotifierProvider<MissionViewModel, MissionUiState>(MissionViewModel.new);

/// 미션 목록 화면의 뷰모델. 선택 상태로 조회 조건을 만들어 목록을 조합하고 화면 동작을 담당한다.
class MissionViewModel extends Notifier<MissionUiState> {
  @override
  MissionUiState build() {
    final filter = ref.watch(_missionFilterProvider);
    return MissionUiState(
      filter: filter,
      missions: ref.watch(missionsProvider(filter.query)),
      regions: ref.watch(regionsProvider),
    );
  }

  void selectTab(MissionType tab) =>
      _updateFilter((filter) => filter.copyWith(tab: tab));

  /// null이면 "전체" 칩
  void selectStatus(MissionStatus? status) =>
      _updateFilter((filter) => filter.copyWith(status: status));

  /// 지역 패널에서 "적용"한 결과. 지역은 장소 탭 조회에만 쓰지만 활동 탭에서도 고를 수 있다.
  // TODO(#27): 활동 탭에서 지역 버튼 노출 방식(숨김/비활성/유지)은 팀 합의 필요. 지금은 유지
  void selectRegion(RegionSelection? region) =>
      _updateFilter((filter) => filter.copyWith(region: region));

  /// 실패한 조회만 다시 불러온다. 성공한 값은 그대로 두어 요청을 아낀다.
  void retry() {
    // 다시 불러오는 중에도 이전 에러가 남아 hasError가 true이므로, 로딩 중이면 건너뛰어 같은 요청을 거듭 보내지 않는다.
    bool needsRetry(AsyncValue<Object?> value) =>
        value.hasError && !value.isLoading;

    final missions = missionsProvider(state.filter.query);
    if (needsRetry(ref.read(missions))) ref.invalidate(missions);
    if (needsRetry(ref.read(regionsProvider))) ref.invalidate(regionsProvider);
  }

  /// 당겨서 새로고침. 다른 탭·필터의 캐시도 오래됐을 수 있어 모든 조건을 버리고 지금 조건만 다시 받는다.
  Future<void> refresh() async {
    ref.invalidate(missionsProvider);
    try {
      await ref.read(missionsProvider(state.filter.query).future);
    } on Object {
      // 실패하면 missions는 이전 목록을 가진 AsyncError가 되고, 화면은 이전 목록을 그대로 보여 준다.
      // 여기서는 새로고침 표시만 끝낸다.
      // TODO(#27): 새로고침 실패 안내(스낵바·토스트 등) 디자인 없음. 정해지면 실패를 화면에 알린다
    }
  }

  void _updateFilter(MissionFilter Function(MissionFilter) change) =>
      ref.read(_missionFilterProvider.notifier).update(change);
}
