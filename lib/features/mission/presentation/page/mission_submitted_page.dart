import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_size.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/components/header/app_header.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/route/app_routes.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/home/presentation/home_provider.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/avatar_image.dart';

/// 미션 제출 완료. 검토 뒤 뼈다귀가 쌓인다는 안내와 지금 가진 뼈다귀를 보여 준다.
///
/// 아바타·보유 뼈다귀는 홈과 같은 데이터라 홈 provider를 그대로 읽는다.
/// 뒤로가기(헤더·Android)는 업로드 화면이 아니라 미션 목록으로 간다 (Figma: 14 미션 제출 완료 → 01 활동 미션).
class MissionSubmittedPage extends ConsumerWidget {
  const MissionSubmittedPage({super.key});

  /// Figma 실측: 아바타 높이
  static const _avatarHeight = 185.0;

  // Figma 기준 헤더 아래 → 내용, 내용 → 하단 버튼 여백.
  static const _gapAboveContent = 145.0;
  static const _gapBelowContent = 153.0;

  /// 작은 화면·큰 글씨로 스크롤이 생겨도 제목이 헤더에, 카드가 버튼에 붙지 않도록 남기는 최소 여백
  static const _minGap = AppSpacing.s8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avatarUrl = ref.watch(
      growthProvider.select((growth) => growth.value?.avatarImageUrl),
    );
    final point = ref.watch(pointProvider).value;

    void goToMissionList() => GoRouter.maybeOf(context)?.go(AppRoutes.mission);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goToMissionList();
      },
      child: Scaffold(
        backgroundColor: AppColors.surfacePrimary,
        appBar: AppHeader(title: '', onBack: goToMissionList),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppLayout.screenHorizontal,
                    vertical: _minGap,
                  ),
                  // 화면이 내용보다 크면 Figma(390×844)의 위·아래 여백(145 · 153)을 최소 여백을 뺀
                  // 나머지 비율로 나눠 맞추고, 작은 화면·큰 글씨로 넘치면 스크롤한다.
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(
                        0,
                        constraints.maxHeight - _minGap * 2,
                      ),
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          Spacer(flex: (_gapAboveContent - _minGap).round()),
                          Semantics(
                            header: true,
                            child: Text(
                              '미션을 제출했어요!',
                              textAlign: TextAlign.center,
                              style: AppTypography.title1Bold.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          // TODO(#29): 보상 이름(뼈다귀 vs 경험치)·검토 흐름은 전체 회의 후 문구 확인
                          Text(
                            '미션 검토가 완료되면 뼈다귀가 적립돼요.',
                            textAlign: TextAlign.center,
                            style: AppTypography.body3Regular.copyWith(
                              color: AppColors.textTertiary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          SizedBox(
                            height: _avatarHeight,
                            child: avatarUrl == null
                                ? null
                                : AvatarImage(url: avatarUrl),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          _PointCard(point: point),
                          Spacer(flex: (_gapBelowContent - _minGap).round()),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: AppLayout.bottomCtaPaddingOf(
                MediaQuery.paddingOf(context).bottom,
              ),
              // TODO(#29): Figma 버튼 높이 55, 공통 버튼 L은 52. 디자이너 확인
              // TODO(#30): 홈에 "포인트 적립 완료" 모달·적립 배지 연결
              child: AppSolidButton(
                label: '홈으로 돌아가기',
                variant: SolidButtonVariant.brand,
                size: AppButtonSize.l,
                isExpanded: true,
                onPressed: () => GoRouter.maybeOf(context)?.go(AppRoutes.home),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "내 뼈다귀  [🦴 320]" 회색 카드. 보유 뼈다귀는 보상 뱃지와 같은 모양(브랜드 채움)으로 보여 준다.
class _PointCard extends StatelessWidget {
  const _PointCard({required this.point});

  /// 아직 불러오지 못했으면 null (숫자 자리를 비워 둔다)
  final int? point;

  /// Figma 실측: 카드 높이
  static const _minHeight = 60.0;

  @override
  Widget build(BuildContext context) {
    final point = this.point;
    return Container(
      // 숫자를 작은 뱃지로 그려도 카드 높이는 Figma(60)를 유지한다.
      constraints: const BoxConstraints(minHeight: _minHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: AppPadding.p8,
        vertical: AppPadding.p8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(AppRadius.r8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '내 뼈다귀',
              style: AppTypography.body3Bold.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          // Figma는 주황 원 뼈다귀 + 회색 숫자지만, 앱의 보상 표기와 맞춰 보상 뱃지 모양(브랜드 채움)으로 통일한다.
          if (point != null)
            AppBadge(
              label: '$point',
              color: AppBadgeColor.brand,
              size: AppBadgeSize.m,
              leadingIcon: AppIcons.bone,
            ),
        ],
      ),
    );
  }
}
