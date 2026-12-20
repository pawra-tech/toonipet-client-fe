import 'package:flutter/widgets.dart';

/// 이미지 주소에 맞는 이미지 소스. 서버 주소(https)는 네트워크로, `asset:///경로`는 앱 에셋으로 읽는다.
///
/// API 연동 전 Fake 레포지토리가 샘플 이미지를 `asset:` 주소로 돌려주므로 두 경우를 모두 받는다.
/// 예: `asset:///assets/a.png` → `AssetImage('assets/a.png')`
ImageProvider imageProviderFromUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri != null && uri.scheme == 'asset') {
    // asset:///a/b.png 와 asset:a/b.png 모두 a/b.png가 되도록 경로 조각으로 다시 잇는다.
    return AssetImage(uri.pathSegments.join('/'));
  }
  return NetworkImage(url);
}
