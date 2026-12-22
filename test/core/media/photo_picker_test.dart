import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:toonipet_client_fe/core/media/photo_picker.dart';

/// 받은 인자를 기록하고 [result]를 돌려주는 가짜 `ImagePicker`
class _RecordingImagePicker extends Fake implements ImagePicker {
  _RecordingImagePicker({this.result});

  final XFile? result;
  ImageSource? source;
  double? maxWidth;
  double? maxHeight;
  int? imageQuality;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    this.source = source;
    this.maxWidth = maxWidth;
    this.maxHeight = maxHeight;
    this.imageQuality = imageQuality;
    return result;
  }
}

void main() {
  test('카메라는 ImageSource.camera로, 앨범은 ImageSource.gallery로 연다', () async {
    for (final (photoSource, imageSource) in [
      (PhotoSource.camera, ImageSource.camera),
      (PhotoSource.gallery, ImageSource.gallery),
    ]) {
      final picker = _RecordingImagePicker(result: XFile('/photos/a.jpg'));

      await ImagePickerPhotoPicker(picker).pick(photoSource);

      expect(picker.source, imageSource);
    }
  });

  test('긴 변 2048·품질 85로 줄여 받는다', () async {
    final picker = _RecordingImagePicker(result: XFile('/photos/a.jpg'));

    await ImagePickerPhotoPicker(picker).pick(PhotoSource.gallery);

    expect(picker.maxWidth, 2048);
    expect(picker.maxHeight, 2048);
    expect(picker.imageQuality, 85);
  });

  test('고른 사진의 파일 경로를 돌려준다', () async {
    final picker = _RecordingImagePicker(result: XFile('/photos/a.jpg'));

    expect(
      await ImagePickerPhotoPicker(picker).pick(PhotoSource.camera),
      '/photos/a.jpg',
    );
  });

  test('사용자가 취소하면 null', () async {
    final picker = _RecordingImagePicker();

    expect(
      await ImagePickerPhotoPicker(picker).pick(PhotoSource.camera),
      isNull,
    );
  });
}
