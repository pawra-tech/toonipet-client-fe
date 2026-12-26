import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:toonipet_client_fe/core/media/photo_picker.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_provider.dart';

part 'mission_upload_viewmodel.freezed.dart';

/// 사진 업로드 화면 상태
@freezed
abstract class MissionUploadUiState with _$MissionUploadUiState {
  const MissionUploadUiState._();

  const factory MissionUploadUiState({
    /// 고른 인증 사진의 기기 안 파일 경로. null이면 아직 고르지 않았다.
    /// Widgetbook(웹) 미리보기에서는 `asset:` 샘플 주소가 들어온다.
    String? photoPath,
    @Default(false) bool isSubmitting,
    @Default(false) bool isGivingUp,
  }) = _MissionUploadUiState;

  /// 요청을 보내는 중에는 다른 동작을 막는다.
  bool get isBusy => isSubmitting || isGivingUp;

  /// Figma `버튼 상태`: 사진을 골라야 제출하기가 켜진다.
  bool get canSubmit => photoPath != null && !isBusy;
}

final missionUploadViewModelProvider = NotifierProvider.autoDispose
    .family<MissionUploadViewModel, MissionUploadUiState, int>(
      MissionUploadViewModel.new,
    );

/// 사진 업로드 화면의 뷰모델. 사진 고르기·지우기, 제출, 포기를 담당한다.
class MissionUploadViewModel extends Notifier<MissionUploadUiState> {
  MissionUploadViewModel(this.missionId);

  final int missionId;

  @override
  MissionUploadUiState build() => const MissionUploadUiState();

  /// 카메라·앨범에서 사진을 고른다. 고르면 true, 취소하면 그대로 두고 true, 실패(권한 거부 등)하면 false.
  Future<bool> pickPhoto(PhotoSource source) async {
    if (state.isBusy) return true;
    try {
      final path = await ref.read(photoPickerProvider).pick(source);
      // 고르는 동안 제출·포기가 시작됐으면 보내는 사진과 화면이 달라지지 않도록 바꾸지 않는다.
      if (path != null && ref.mounted && !state.isBusy) {
        state = state.copyWith(photoPath: path);
      }
      return true;
    } on Exception {
      return false;
    }
  }

  void removePhoto() {
    if (state.isBusy) return;
    state = state.copyWith(photoPath: null);
  }

  /// 고른 사진을 제출한다. 성공하면 목록·상세를 새로 받게 한다.
  Future<bool> submit() async {
    final photoPath = state.photoPath;
    if (photoPath == null || state.isBusy) return false;
    return _request(
      (repository) => repository.submitMission(missionId, photoPath),
      onStart: () => state = state.copyWith(isSubmitting: true),
      onEnd: () => state = state.copyWith(isSubmitting: false),
    );
  }

  /// 미션을 포기해 수락 전으로 되돌린다. 성공하면 목록·상세를 새로 받게 한다.
  Future<bool> giveUp() async {
    if (state.isBusy) return false;
    return _request(
      (repository) => repository.giveUpMission(missionId),
      onStart: () => state = state.copyWith(isGivingUp: true),
      onEnd: () => state = state.copyWith(isGivingUp: false),
    );
  }

  Future<bool> _request(
    Future<Object?> Function(MissionRepository repository) call, {
    required void Function() onStart,
    required void Function() onEnd,
  }) async {
    onStart();
    // 응답 전에 화면을 떠나도 이 뷰모델(autoDispose)을 붙잡아, 끝나면 목록·상세를 꼭 갱신한다.
    final keepAlive = ref.keepAlive();
    try {
      await call(ref.read(missionRepositoryProvider));
      // 응답 전에 컨테이너가 통째로 버려졌으면(앱 종료 등) 갱신할 화면이 없다.
      if (!ref.mounted) return false;
      ref
        ..invalidate(missionsProvider)
        ..invalidate(missionDetailProvider(missionId));
      return true;
    } on Object {
      return false;
    } finally {
      if (ref.mounted) onEnd();
      keepAlive.close();
    }
  }
}
