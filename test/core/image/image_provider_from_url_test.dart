import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/image/image_provider_from_url.dart';

void main() {
  test('asset:/// 주소는 앞의 슬래시를 뗀 경로로 AssetImage를 만든다', () {
    final provider = imageProviderFromUrl(
      'asset:///assets/images/home_avatar_sample.png',
    );

    expect(provider, isA<AssetImage>());
    expect(
      (provider as AssetImage).assetName,
      'assets/images/home_avatar_sample.png',
    );
  });

  test('슬래시 없는 asset: 주소도 같은 경로가 된다', () {
    final provider = imageProviderFromUrl('asset:assets/images/a.png');

    expect((provider as AssetImage).assetName, 'assets/images/a.png');
  });

  test('https 주소는 NetworkImage를 만든다', () {
    final provider = imageProviderFromUrl(
      'https://example.com/avatar.png',
    );

    expect(provider, isA<NetworkImage>());
    expect((provider as NetworkImage).url, 'https://example.com/avatar.png');
  });
}
