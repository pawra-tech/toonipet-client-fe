import 'package:flutter/material.dart';

/// 아바타 이미지. 서버 주소(https)는 네트워크로, `asset:///경로`는 앱 에셋으로 그린다.
///
/// API 연동 전 Fake가 샘플 이미지를 `asset:` 주소로 돌려주므로 두 경우를 모두 받는다.
class AvatarImage extends StatelessWidget {
  const AvatarImage({super.key, required this.url, this.semanticLabel});

  final String url;
  final String? semanticLabel;

  /// [url]에 맞는 이미지 소스. `asset:///assets/a.png` → `AssetImage('assets/a.png')`
  static ImageProvider providerFor(String url) {
    final uri = Uri.tryParse(url);
    if (uri != null && uri.scheme == 'asset') {
      // asset:///a/b.png 와 asset:a/b.png 모두 a/b.png가 되도록 경로 조각으로 다시 잇는다.
      return AssetImage(uri.pathSegments.join('/'));
    }
    return NetworkImage(url);
  }

  @override
  Widget build(BuildContext context) {
    return Image(
      image: providerFor(url),
      fit: BoxFit.contain,
      semanticLabel: semanticLabel,
      // TODO(#7): 이미지 로드 실패 시 보여 줄 대체 화면 디자이너 확인. 그 전까지는 빈 자리로 둔다
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
    );
  }
}
