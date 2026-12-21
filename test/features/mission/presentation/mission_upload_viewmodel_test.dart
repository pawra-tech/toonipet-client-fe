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
import 'package:toonipet_client_fe/features/mission/presentation/mission_upload_viewmodel.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_viewmodel.dart';

/// 고를 때 [path]를 돌려주고, [fails]면 예외(권한 거부 등)를 던진다.
class _StubPhotoPicker implements PhotoPicker {
  _StubPhotoPicker({this.path = '/photos/walk.jpg', this.fails = false});

  final String? path;
  final bool fails;
  final sources = <PhotoSource>[];

  @override
  Future<String?> pick(PhotoSource source) async {
    sources.add(source);
    if (fails) throw Exception('permission denied');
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
  container.listen(missionViewModelProvider, (_, _) {});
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
    .read(missionViewModelProvider)
    .missions
    .value
    ?.firstWhere((Mission m) => m.id == id)
    .status;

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
    final (:container, upload: _) = _setUp();
    final viewModel = container.read(
      missionUploadViewModelProvider(1).notifier,
    );
    await viewModel.pickPhoto(PhotoSource.gallery);

    final container2 = _setUp(picker: _StubPhotoPicker(path: null)).container;
    final viewModel2 = container2.read(
      missionUploadViewModelProvider(1).notifier,
    );
    expect(await viewModel2.pickPhoto(PhotoSource.gallery), isTrue);
    expect(
      container2.read(missionUploadViewModelProvider(1)).photoPath,
      isNull,
    );
    expect(
      container.read(missionUploadViewModelProvider(1)).photoPath,
      '/photos/walk.jpg',
    );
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
