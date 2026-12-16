import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:toonipet_client_fe/core/theme/app_colors.dart';

/// 사이즈마다 선 굵기가 다르게 그려져 있어(L 1.5 / M 1.5 / S 1.2) 크기별 SVG를 따로 둔다.
/// Fill 스타일은 일부 아이콘에만 있으므로 [hasFill]로 구분한다.
enum AppIcons {
  add('add'),
  alert('alert'),
  basket('basket', hasFill: true),
  bell('bell', hasFill: true),
  bone('bone', hasFill: true),
  camera('camera'),
  chevronDown('chevron_down'),
  chevronLeft('chevron_left'),
  chevronRight('chevron_right'),
  chevronUp('chevron_up'),
  circleCheck('circle_check'),
  dots('dots'),
  dotsVertical('dots_vertical'),
  flag('flag', hasFill: true),
  heart('heart', hasFill: true),
  home('home', hasFill: true),
  mapPin('map_pin', hasFill: true),
  menu('menu'),
  photo('photo'),
  reload('reload'),
  search('search'),
  setting('setting'),
  shirt('shirt', hasFill: true),
  user('user', hasFill: true),
  x('x');

  const AppIcons(this.fileName, {this.hasFill = false});

  final String fileName;
  final bool hasFill;

  String assetPath(AppIconSize size, {required bool isFilled}) =>
      'assets/icons/${isFilled ? 'fill' : 'line'}_${fileName}_${size.pixels}.svg';
}

/// Figma 아이콘 사이즈: L(24) · M(20) · S(16)
enum AppIconSize {
  l(24),
  m(20),
  s(16);

  const AppIconSize(this.pixels);

  final int pixels;
}

/// 디자인 시스템 아이콘. 색상을 지정하지 않으면 주변 [IconTheme] 색(버튼 안이면 버튼 글자색,
/// 그 외에는 AppTheme의 iconTheme = [AppColors.iconPrimary])을 따른다.
/// 마지막 [AppColors.iconPrimary]는 테마 밖(테스트 등)에서 쓰일 때를 위한 안전장치다.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = AppIconSize.l,
    this.isFilled = false,
    this.color,
    this.semanticLabel,
  });

  final AppIcons icon;
  final AppIconSize size;
  final bool isFilled;
  final Color? color;

  /// 장식용 아이콘은 비워 두고, 버튼처럼 의미가 있는 아이콘만 지정한다.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    // const 생성자에서는 enum 필드를 읽을 수 없어 build에서 검사한다.
    assert(!isFilled || icon.hasFill, '${icon.name}은 Fill 스타일이 없습니다.');
    final resolvedColor =
        color ?? IconTheme.of(context).color ?? AppColors.iconPrimary;
    final dimension = size.pixels.toDouble();

    return SvgPicture.asset(
      icon.assetPath(size, isFilled: isFilled),
      width: dimension,
      height: dimension,
      colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
