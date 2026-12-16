import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

// TODO(#20): 각 탭 화면이 구현되면 이 파일과 라우트 연결을 교체하고 삭제
/// 아직 구현되지 않은 탭 자리에 보여 주는 임시 화면.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    // Scaffold는 Shell이 하나만 두므로 여기서는 배경과 내용만 그린다.
    return ColoredBox(
      color: AppColors.surfaceSecondary,
      child: Center(
        child: Text(
          '$title 화면 준비 중',
          style: AppTypography.body1Medium.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}
