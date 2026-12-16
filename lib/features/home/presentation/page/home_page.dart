import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:toonipet_client_fe/core/components/empty_state/app_empty_state.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_gradients.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/features/home/presentation/home_viewmodel.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/avatar_image.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/pet_status_card.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/point_chip.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/quick_menu_button.dart';

/// 메인 홈. Scaffold와 바텀내비는 이 화면이 아니라 Shell(`AppShellScaffold`)이 붙인다.
///
/// 세로 배치는 기기 높이가 달라도 Figma(390×844)와 같은 비율로 보이도록 나눈다.
/// 윗줄·상태 카드·간격 14는 고정하고, 그 사이 영역을 Figma 간격 136 : 아바타 266 : 간격 74 비율로 나눈다.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const _topRowTopPadding = AppSpacing.s7;
  static const _bottomGap = AppSpacing.s7;

  // Figma 기준 높이. 비율(flex)로만 쓰고 실제 크기는 화면 높이에 따라 정해진다.
  static const _gapAboveAvatar = 136;
  static const _avatarHeight = 266;
  static const _gapBelowAvatar = 74;

  /// 큰 화면에서 아바타가 지나치게 커지지 않게 Figma 크기의 1.3배까지만 키운다.
  static const _maxAvatarHeight = _avatarHeight * 1.3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Shell이 바텀내비를 붙이면 extendBody 때문에 이 값에 바텀내비 높이까지 포함된다.
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    // Scaffold는 Shell(AppShellScaffold)이 하나만 둔다. 탭 화면마다 Scaffold를 겹치면 SnackBar·안전영역 처리가
    // 바깥과 안쪽에 나뉘므로, 탭 화면은 Shell의 body 안에서 배경과 내용만 그린다.
    // Shell이 body를 바텀내비 아래까지 늘리므로 그라데이션도 바 뒤까지 이어진다.
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.homeBackground),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppLayout.screenHorizontal,
          ),
          child: Column(
            children: [
              const SizedBox(height: _topRowTopPadding),
              const _TopRow(),
              const Expanded(child: _GrowthSection()),
              SizedBox(height: _bottomGap + bottomInset),
            ],
          ),
        ),
      ),
    );
  }
}

/// 꾸미기 바로가기와 포인트 칩.
class _TopRow extends ConsumerWidget {
  const _TopRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final point = ref.watch(
      homeViewModelProvider.select((state) => state.point),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        QuickMenuButton(
          label: '꾸미기',
          image: SvgPicture.asset('assets/images/home_shirt.svg'),
          // TODO(#7): 꾸미기 화면은 이번 범위 밖(명세에 꾸미기 API 없음). 화면이 생기면 이동 연결
          onTap: () {},
        ),
        const Spacer(),
        // TODO(#7): 포인트 로딩·실패 시 표시 방식 디자이너 확인. 그 전까지는 칩을 숨긴다
        if (point case AsyncData(:final value)) PointChip(point: value),
      ],
    );
  }
}

/// 윗줄 아래 영역: 간격 136 : 아바타 266 : 간격 74 비율 + 상태 카드.
class _GrowthSection extends ConsumerWidget {
  const _GrowthSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(
      homeViewModelProvider.select((state) => state.status),
    );

    return switch (status) {
      AsyncData(value: final status) => _StatusContent(status: status),
      // TODO(#7): 홈 에러 화면 디자인 없음. 공통 빈 상태 컴포넌트로 임시 처리
      AsyncError() => Center(
        child: AppEmptyState(
          title: '정보를 불러오지 못했어요',
          description: '잠시 후 다시 시도해 주세요.',
          actionLabel: '다시 시도',
          onAction: () => ref.read(homeViewModelProvider.notifier).retry(),
        ),
      ),
      // TODO(#7): 홈 로딩 화면 디자인 없음. 그 전까지 기본 인디케이터로 임시 처리
      _ => const Center(
        child: CircularProgressIndicator(color: AppColors.iconBrand),
      ),
    };
  }
}

class _StatusContent extends StatelessWidget {
  const _StatusContent({required this.status});

  final HomeStatus status;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Spacer(flex: HomePage._gapAboveAvatar),
        Expanded(
          flex: HomePage._avatarHeight,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxHeight: HomePage._maxAvatarHeight,
              ),
              // TODO(#7): Figma는 강아지 몸통을 가운데로 보이게 박스를 오른쪽으로 8.5 밀었음.
              // 서버 아바타마다 모양이 달라 레이아웃은 가운데 정렬로 두고, 이미지 캔버스에서 맞추도록 요청
              child: AvatarImage(
                url: status.avatarImageUrl,
                semanticLabel: '${status.name} 아바타',
              ),
            ),
          ),
        ),
        const Spacer(flex: HomePage._gapBelowAvatar),
        PetStatusCard(
          name: status.name,
          level: status.level,
          progress: status.progress,
        ),
      ],
    );
  }
}
