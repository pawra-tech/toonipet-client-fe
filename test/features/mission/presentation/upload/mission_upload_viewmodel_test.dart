import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/media/photo_picker.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_region_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_submission.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_provider.dart';
import 'package:toonipet_client_fe/features/mission/presentation/upload/mission_upload_viewmodel.dart';

/// 고를 때 [path]를 돌려주고(null이면 취소), [fails]면 예외(권한 거부 등)를 던진다.
/// [path]는 테스트 도중 바꿔 "한 번 고른 뒤 취소"를 만들 수 있다.
/// [pending]이 있으면 그 Future가 끝날 때까지 고르는 중(카메라·앨범 화면이 떠 있음)으로 남는다.
class _StubPhotoPicker implements PhotoPicker {
  _StubPhotoPicker({this.fails = false});

  String? path = '/photos/walk.jpg';
  Completer<String?>? pending;
  final bool fails;
  final sources = <PhotoSource>[];

  @override
  Future<String?> pick(PhotoSource source) async {
    sources.add(source);
    if (fails) throw Exception('permission denied');
    final pending = this.pending;
    if (pending != null) return pending.future;
    return path;
  }
}

/// 제출·포기 요청을 세고, [failSubmit]·[failGiveUp]이면 실패한다. [delay]만큼 응답을 늦춘다.
class _CountingMissionRepository extends FakeMissionRepository {
  _CountingMissionRepository({
    this.failSubmit = false,
    this.failGiveUp = false,
    this.requestDelay = Duration.zero,
  }) : super(delay: Duration.zero);

  final bool failSubmit;
  final bool failGiveUp;
  final Duration requestDelay;
  final submittedPaths = <String>[];

  @override
  Future<MissionSubmission> submitMission(
    int missionId,
    String photoPath,
  ) async {
    await Future<void>.delayed(requestDelay);
    submittedPaths.add(photoPath);
    if (failSubmit) throw Exception('submit fails');
    return super.submitMission(missionId, photoPath);
  }

  @override
  Future<void> giveUpMission(int missionId) async {
    await Future<void>.delayed(requestDelay);
    if (failGiveUp) throw Exception('give up fails');
    return super.giveUpMission(missionId);
  }
}

({
  ProviderContainer container,
  ProviderSubscription<MissionUploadUiState> upload,
})
_setUp({
  _CountingMissionRepository? repository,
  _StubPhotoPicker? picker,
}) {
  final container = ProviderContainer(
    retry: appProviderRetry,
    overrides: [
      missionRepositoryProvider.overrideWithValue(
        repository ?? _CountingMissionRepository(),
      ),
      regionRepositoryProvider.overrideWithValue(
        const FakeRegionRepository(delay: Duration.zero),
      ),
      photoPickerProvider.overrideWithValue(picker ?? _StubPhotoPicker()),
    ],
  );
  addTearDown(container.dispose);
  container.listen(missionsProvider(_listQuery), (_, _) {});
  final upload = container.listen(
    missionUploadViewModelProvider(1),
    (_, _) {},
  );
  return (container: container, upload: upload);
}

Future<void> _settle() async {
  for (var i = 0; i < 3; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

MissionStatus? _listStatus(ProviderContainer container, int id) => container
    .read(missionsProvider(_listQuery))
    .value
    ?.firstWhere((Mission m) => m.id == id)
    .status;

/// 목록 화면 첫 진입(활동 탭·전체)이 조회하는 조건. 화면 폴더끼리 import하지 않도록 목록 뷰모델 대신 공용 provider를 본다.
const MissionQuery _listQuery = (
  type: MissionType.activity,
  status: null,
  regionCode: null,
);

void main() {
  test('처음에는 사진이 없어 제출할 수 없다', () {
    final (:container, upload: _) = _setUp();

    final state = container.read(missionUploadViewModelProvider(1));
    expect(state.photoPath, isNull);
    expect(state.canSubmit, isFalse);
  });

  test('고른 곳에서 사진을 가져오면 제출할 수 있고, 지우면 다시 못 한다', () async {
    final picker = _StubPhotoPicker();
    final (:container, upload: _) = _setUp(picker: picker);
    final viewModel = container.read(
      missionUploadViewModelProvider(1).notifier,
    );

    expect(await viewModel.pickPhoto(PhotoSource.camera), isTrue);
    expect(picker.sources, [PhotoSource.camera]);
    expect(
      container.read(missionUploadViewModelProvider(1)).photoPath,
      '/photos/walk.jpg',
    );
    expect(container.read(missionUploadViewModelProvider(1)).canSubmit, isTrue);

    viewModel.removePhoto();
    expect(
      container.read(missionUploadViewModelProvider(1)).canSubmit,
      isFalse,
    );
  });

  test('고르다 취소하면 이전 사진을 그대로 둔다', () async {
    final picker = _StubPhotoPicker();
    final (:container, upload: _) = _setUp(picker: picker);
    final viewModel = container.read(
      missionUploadViewModelProvider(1).notifier,
    );
    await viewModel.pickPhoto(PhotoSource.gallery);

    // 같은 화면에서 다시 열었다가 취소한다.
    picker.path = null;
    expect(await viewModel.pickPhoto(PhotoSource.gallery), isTrue);

    expect(
      container.read(missionUploadViewModelProvider(1)).photoPath,
      '/photos/walk.jpg',
    );
  });

  // 회귀 방지: 보내는 사진과 화면의 사진이 달라지면 안 된다.
  test('고르는 동안 제출이 시작되면 고른 사진으로 바꾸지 않는다', () async {
    final picker = _StubPhotoPicker();
    final repository = _CountingMissionRepository(
      requestDelay: const Duration(milliseconds: 50),
    );
    final (:container, upload: _) = _setUp(
      repository: repository,
      picker: picker,
    );
    final viewModel = container.read(
      missionUploadViewModelProvider(1).notifier,
    );
    await viewModel.pickPhoto(PhotoSource.gallery);

    picker.pending = Completer<String?>();
    final picking = viewModel.pickPhoto(PhotoSource.gallery);
    final submitting = viewModel.submit();
    picker.pending!.complete('/photos/new.jpg');
    await picking;

    expect(
      container.read(missionUploadViewModelProvider(1)).photoPath,
      '/photos/walk.jpg',
    );
    expect(await submitting, isTrue);
    expect(repository.submittedPaths, ['/photos/walk.jpg']);
  });

  test('사진을 가져오지 못하면(권한 거부 등) false', () async {
    final (:container, upload: _) = _setUp(
      picker: _StubPhotoPicker(fails: true),
    );

    final isPicked = await container
        .read(missionUploadViewModelProvider(1).notifier)
        .pickPhoto(PhotoSource.camera);

    expect(isPicked, isFalse);
    expect(container.read(missionUploadViewModelProvider(1)).photoPath, isNull);
  });

  test('제출하면 고른 사진 경로를 보내고, 제출 중에는 다시 제출할 수 없다', () async {
    final repository = _CountingMissionRepository();
    final (:container, upload: _) = _setUp(repository: repository);
    final viewModel = container.read(
      missionUploadViewModelProvider(1).notifier,
    );
    await viewModel.pickPhoto(PhotoSource.gallery);

    final first = viewModel.submit();
    expect(
      container.read(missionUploadViewModelProvider(1)).isSubmitting,
      isTrue,
    );
    expect(
      container.read(missionUploadViewModelProvider(1)).canSubmit,
      isFalse,
    );
    expect(await viewModel.submit(), isFalse);

    expect(await first, isTrue);
    expect(repository.submittedPaths, ['/photos/walk.jpg']);
    expect(
      container.read(missionUploadViewModelProvider(1)).isSubmitting,
      isFalse,
    );
  });

  test('제출이 실패하면 false이고 다시 제출할 수 있다', () async {
    final (:container, upload: _) = _setUp(
      repository: _CountingMissionRepository(failSubmit: true),
    );
    final viewModel = container.read(
      missionUploadViewModelProvider(1).notifier,
    );
    await viewModel.pickPhoto(PhotoSource.gallery);

    expect(await viewModel.submit(), isFalse);
    expect(container.read(missionUploadViewModelProvider(1)).canSubmit, isTrue);
  });

  test('포기하면 목록에서 그 미션이 수락 전으로 돌아간다', () async {
    final (:container, upload: _) = _setUp();
    await _settle();
    expect(_listStatus(container, 1), MissionStatus.inProgress);

    final isGivenUp = await container
        .read(missionUploadViewModelProvider(1).notifier)
        .giveUp();
    await _settle();

    expect(isGivenUp, isTrue);
    expect(_listStatus(container, 1), MissionStatus.available);
  });

  // 회귀 방지: 응답 전에 화면을 떠나도(autoDispose) 끝나면 목록을 갱신해야 한다.
  test('포기 응답 전에 화면을 떠나도 끝나면 목록이 수락 전으로 바뀐다', () async {
    final (:container, :upload) = _setUp(
      repository: _CountingMissionRepository(
        requestDelay: const Duration(milliseconds: 50),
      ),
    );
    await _settle();

    final givingUp = container
        .read(missionUploadViewModelProvider(1).notifier)
        .giveUp();
    upload.close();
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(await givingUp, isTrue);
    await _settle();
    expect(_listStatus(container, 1), MissionStatus.available);
  });

  test('포기가 실패하면 false', () async {
    final (:container, upload: _) = _setUp(
      repository: _CountingMissionRepository(failGiveUp: true),
    );

    expect(
      await container.read(missionUploadViewModelProvider(1).notifier).giveUp(),
      isFalse,
    );
    expect(
      container.read(missionUploadViewModelProvider(1)).isGivingUp,
      isFalse,
    );
  });
}
