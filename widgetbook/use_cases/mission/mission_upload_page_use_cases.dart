import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/core/media/photo_picker.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_submission.dart';
import 'package:toonipet_client_fe/features/mission/presentation/upload/mission_upload_viewmodel.dart';
import 'package:toonipet_client_fe/features/mission/presentation/upload/mission_upload_page.dart';
import 'package:widgetbook/widgetbook.dart';

final missionUploadPageComponent = WidgetbookComponent(
  name: 'MissionUploadPage',
  useCases: [WidgetbookUseCase(name: 'Playground', builder: _playground)],
);

enum _UploadState { empty, picked, pickFail, submitFail }

const _missionId = 1;
const _samplePhotoAsset = 'asset:///assets/images/mission_sample.jpg';

/// 상태 knob으로 빈 업로드·사진 선택됨·실패 모달을 확인한다.
/// 빈 칸·다시 선택을 누르면 사진 선택 시트가, 더보기(⋯)를 누르면 포기 메뉴·확인 모달이 열린다.
Widget _playground(BuildContext context) {
  final state = context.knobs.object.dropdown(
    label: '상태',
    options: _UploadState.values,
    labelBuilder: (value) => switch (value) {
      _UploadState.empty => '사진 선택 전 (빈 칸 누르면 시트 열림)',
      _UploadState.picked => '사진 선택됨 (제출하기 활성)',
      _UploadState.pickFail => '사진 가져오기 실패 (권한 모달)',
      _UploadState.submitFail => '제출 실패 (실패 모달)',
    },
  );

  final repository = _PreviewMissionRepository(
    failSubmit: state == _UploadState.submitFail,
  );
  final picker = _SamplePhotoPicker(shouldFail: state == _UploadState.pickFail);
  final hasInitialPhoto =
      state == _UploadState.picked || state == _UploadState.submitFail;

  return ProviderScope(
    // 상태를 바꾸면 뷰모델과 선택 사진을 처음부터 다시 만든다.
    key: ValueKey(state),
    retry: appProviderRetry,
    // Widgetbook 루트에 ProviderScope가 이미 있어, 화면이 읽는 provider를 이 scope에서 덮어써야 상태가 바뀐다.
    overrides: [
      missionRepositoryProvider.overrideWithValue(repository),
      photoPickerProvider.overrideWithValue(picker),
      missionUploadViewModelProvider(_missionId).overrideWith(
        () => hasInitialPhoto
            ? _PickedUploadViewModel(_missionId)
            : MissionUploadViewModel(_missionId),
      ),
    ],
    // 앱에서는 업로드 화면을 라우터의 Navigator가 감싼다. Widgetbook에서도 Navigator로 감싸야
    // 사진 선택 시트·더보기 메뉴가 Widgetbook 화면 전체가 아니라 기기 프레임 안에만 뜬다.
    child: Navigator(
      onGenerateRoute: (_) => PageRouteBuilder<void>(
        pageBuilder: (_, _, _) =>
            const MissionUploadPage(missionId: _missionId),
      ),
    ),
  );
}

/// 처음부터 샘플 사진이 선택된 상태로 시작하는 미리보기용 뷰모델
class _PickedUploadViewModel extends MissionUploadViewModel {
  _PickedUploadViewModel(super.missionId);

  @override
  MissionUploadUiState build() =>
      const MissionUploadUiState(photoPath: _samplePhotoAsset);
}

/// Widgetbook(웹)에서도 사진이 보이도록 앱 에셋 샘플 경로를 돌려주는 피커
class _SamplePhotoPicker implements PhotoPicker {
  const _SamplePhotoPicker({required this.shouldFail});

  final bool shouldFail;

  @override
  Future<String?> pick(PhotoSource source) async {
    if (shouldFail) throw Exception('preview photo pick failure');
    return _samplePhotoAsset;
  }
}

/// 제출 실패 모달을 미리볼 수 있는 Fake 레포지토리
class _PreviewMissionRepository extends FakeMissionRepository {
  _PreviewMissionRepository({required this.failSubmit})
    : super(delay: Duration.zero);

  final bool failSubmit;

  @override
  Future<MissionSubmission> submitMission(int missionId, String photoPath) {
    if (failSubmit) return Future.error(Exception('preview submit failure'));
    return super.submitMission(missionId, photoPath);
  }
}
