import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';

void main() {
  test('모든 아이콘·사이즈·스타일 조합의 SVG 파일이 존재한다', () {
    final missing = <String>[];
    for (final icon in AppIcons.values) {
      for (final size in AppIconSize.values) {
        for (final isFilled in [false, if (icon.hasFill) true]) {
          final path = icon.assetPath(size, isFilled: isFilled);
          if (!File(path).existsSync()) missing.add(path);
        }
      }
    }

    expect(missing, isEmpty);
  });

  testWidgets('사이즈와 색상을 지정해 렌더링한다', (tester) async {
    await tester.pumpWidget(
      const Center(
        child: AppIcon(
          AppIcons.home,
          size: AppIconSize.m,
          isFilled: true,
          color: AppColors.iconBrand,
        ),
      ),
    );

    final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(svg.width, 20);
    expect(svg.height, 20);
    expect(
      svg.colorFilter,
      const ColorFilter.mode(AppColors.iconBrand, BlendMode.srcIn),
    );
  });

  testWidgets('색상을 지정하지 않으면 IconTheme 색을 따른다', (tester) async {
    await tester.pumpWidget(
      const IconTheme(
        data: IconThemeData(color: AppColors.iconTertiary),
        child: Center(child: AppIcon(AppIcons.search)),
      ),
    );

    final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(
      svg.colorFilter,
      const ColorFilter.mode(AppColors.iconTertiary, BlendMode.srcIn),
    );
  });

  testWidgets('색을 지정하지 않으면 AppTheme 기준 iconPrimary로 그린다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: AppIcon(AppIcons.home)),
      ),
    );

    final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(
      svg.colorFilter,
      const ColorFilter.mode(AppColors.iconPrimary, BlendMode.srcIn),
    );
  });
}
