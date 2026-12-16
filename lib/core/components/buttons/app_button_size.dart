import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';

/// 버튼 공통 사이즈. 글꼴과 가로 패딩은 버튼 종류마다 달라 각 버튼에서 정한다.
enum AppButtonSize {
  l(
    height: 52,
    iconSize: AppIconSize.l,
    radius: AppRadius.r6,
  ),
  m(
    height: 42,
    iconSize: AppIconSize.m,
    radius: AppRadius.r5,
  ),
  s(
    height: 36,
    iconSize: AppIconSize.s,
    radius: AppRadius.r4,
  );

  const AppButtonSize({
    required this.height,
    required this.iconSize,
    required this.radius,
  });

  final double height;
  final AppIconSize iconSize;
  final double radius;
}
