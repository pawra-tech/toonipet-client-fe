import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// 사진을 가져올 곳
enum PhotoSource { camera, gallery }

/// 기기 카메라·앨범에서 사진 한 장을 고른다. 화면은 이 인터페이스만 보고, 테스트에서는 가짜로 바꾼다.
abstract interface class PhotoPicker {
  /// 고른 사진의 기기 안 파일 경로. 사용자가 취소하면 null이다.
  Future<String?> pick(PhotoSource source);
}

/// `image_picker`로 카메라·앨범을 연다. 권한 요청 문구는 iOS `Info.plist`에 있다.
class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  // 인증 사진은 확인용이라 원본 해상도가 필요 없어, 올리는 용량을 줄이도록 긴 변을 줄여 받는다.
  // TODO(#29): 서버의 이미지 용량·형식 제한이 정해지면 크기·품질 값을 맞춘다
  static const _maxDimension = 2048.0;
  static const _imageQuality = 85;

  // TODO(#29): Android는 카메라를 여는 동안 메모리 부족으로 앱이 종료되면 찍은 사진을 앱 재시작 때
  // `retrieveLostData()`로 되찾아야 한다. 실기기에서 재현되는지 확인 후 처리
  @override
  Future<String?> pick(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: switch (source) {
        PhotoSource.camera => ImageSource.camera,
        PhotoSource.gallery => ImageSource.gallery,
      },
      maxWidth: _maxDimension,
      maxHeight: _maxDimension,
      imageQuality: _imageQuality,
    );
    return file?.path;
  }
}

final photoPickerProvider = Provider<PhotoPicker>(
  (ref) => ImagePickerPhotoPicker(),
);
