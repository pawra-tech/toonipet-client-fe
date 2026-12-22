import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';

/// Figma `공통 컴포넌트 › Header`. 화면마다 `Scaffold.appBar`에 넣어 쓴다.
/// 바텀내비 탭 화면처럼 Scaffold가 없는 곳에서는 appBar 대신 화면 맨 위에 그대로 놓는다(상태바 여백을 직접 채움).
///
/// AppBar는 상태바 여백·상태바 아이콘 색 처리용 껍데기로만 쓰고, 내용 배치는 직접 그린다.
/// - 기본: 뒤로가기(선택) + 제목 + 오른쪽 액션 (Figma Type=Icon / Button)
/// - [AppHeader.logo]: 로고 + 오른쪽 액션 (Figma Type=Logo)
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({
    super.key,
    required String this.title,
    this.onBack,
    this.actions = const [],
  }) : logo = null;

  const AppHeader.logo({super.key, this.logo, this.actions = const []})
    : title = null,
      onBack = null;

  /// Figma Header 컴포넌트 높이 (상태바 제외)
  static const height = 48.0;

  final VoidCallback? onBack;
  final String? title;

  /// 로고 asset 경로. null이면 Figma와 같은 자리 표시 박스를 그린다.
  // TODO(#6): 로고 파일을 받으면 경로 확정
  final String? logo;

  /// 아이콘 액션은 최대 3개, 텍스트·커스텀 액션은 1개만 단독으로 쓴다 (Figma 기준 + 커스텀 확장).
  final List<AppHeaderAction> actions;

  // 아이콘(24)을 그대로 누르기엔 작아서 좌우로 터치 영역을 넓힌다.
  // 넓힌 만큼 바깥 여백과 아이콘 간격에서 빼서, 보이는 위치는 Figma와 같게 유지한다.
  static const _iconHitInset = 5.0;
  static const _iconGap = AppSpacing.s8; // 아이콘 사이 16 (Figma Header 컴포넌트 실측)
  static const _backToTitleGap = AppSpacing.s4; // 뒤로가기 → 제목 8

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    assert(
      _isValidActions,
      '아이콘 액션은 최대 3개, 텍스트·커스텀 액션은 1개만 단독으로 쓸 수 있습니다.',
    );

    return AppBar(
      // 헤더 배경을 토큰으로 고정한다. 상태바 스타일은 AppTheme.appBarTheme이 정한다.
      backgroundColor: AppColors.surfacePrimary,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      toolbarHeight: height,
      automaticallyImplyLeading: false,
      // AppBar는 title 자리 전체를 헤더 의미 노드 하나로 묶어 버튼 라벨까지 합쳐 버린다.
      // 자동 처리는 끄고 제목 텍스트에만 헤더 의미를 직접 붙인다.
      excludeHeaderSemantics: true,
      centerTitle: false,
      titleSpacing: 0,
      title: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              ..._buildLeading(),
              Expanded(child: title == null ? _buildLogo() : _buildTitle()),
              ..._buildActions(headerWidth: constraints.maxWidth),
            ],
          ),
        ),
      ),
    );
  }

  bool get _isValidActions {
    final iconCount = actions.whereType<AppHeaderIconAction>().length;
    final singleCount = actions.length - iconCount;
    return (singleCount == 0 && iconCount <= 3) ||
        (singleCount == 1 && iconCount == 0);
  }

  List<Widget> _buildLeading() {
    if (onBack == null) {
      return const [SizedBox(width: AppLayout.screenHorizontal)];
    }
    return [
      const SizedBox(width: AppLayout.screenHorizontal - _iconHitInset),
      _HeaderIconButton(
        icon: AppIcons.chevronLeft,
        onTap: onBack!,
        semanticLabel: '뒤로가기',
      ),
      const SizedBox(width: _backToTitleGap - _iconHitInset),
    ];
  }

  // 높이가 고정된 헤더라, 앱 전체 상한이 없는 곳(Widgetbook·단독 사용)에서도 잘리지 않게 직접 제한한다.
  Widget _buildTitle() {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTypography.maxTextScaleFactor,
      child: Semantics(
        header: true,
        child: Text(
          title!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.heading2Bold.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    final path = logo;
    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        height: _logoHeight,
        child: path == null
            ? const ColoredBox(
                color: AppColors.surfaceTertiary,
                child: SizedBox(width: _logoPlaceholderWidth),
              )
            : path.endsWith('.svg')
            ? SvgPicture.asset(path, height: _logoHeight)
            : Image.asset(path, height: _logoHeight),
      ),
    );
  }

  static const _logoHeight = 24.0;
  static const _logoPlaceholderWidth = 74.0;

  // 커스텀 액션은 내용 크기만큼만 차지하고(짧은 제목 옆 빈 공간을 쓰도록) 헤더 폭의 70%까지 늘어난다.
  // 제목은 남은 폭(30%에서 좌우 여백 16씩과 간격 8을 뺀 만큼, 390 기준 약 77)을 쓰고, 둘 사이는 최소 8을 띄운다.
  static const _customActionMaxWidthFactor = 0.7;
  static const _customActionGap = AppSpacing.s4;

  List<Widget> _buildActions({required double headerWidth}) {
    if (actions.isEmpty) {
      return const [SizedBox(width: AppLayout.screenHorizontal)];
    }

    if (actions case [final AppHeaderCustomAction action]) {
      return [
        const SizedBox(width: _customActionGap),
        // 상한 안에서 넘치면 자식이 말줄임 등으로 줄인다.
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: headerWidth * _customActionMaxWidthFactor,
          ),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: AppTypography.maxTextScaleFactor,
            child: action.child,
          ),
        ),
        const SizedBox(width: AppLayout.screenHorizontal),
      ];
    }

    if (actions case [final AppHeaderTextAction action]) {
      return [
        _HeaderTextButton(label: action.label, onTap: action.onTap),
        const SizedBox(width: AppLayout.screenHorizontal),
      ];
    }

    return [
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _iconGap - _iconHitInset * 2,
        children: [
          for (final action in actions.cast<AppHeaderIconAction>())
            _HeaderIconButton(
              icon: action.icon,
              onTap: action.onTap,
              semanticLabel: action.semanticLabel,
            ),
        ],
      ),
      const SizedBox(width: AppLayout.screenHorizontal - _iconHitInset),
    ];
  }
}

/// 보이는 아이콘은 24, 터치 영역은 좌우로 [AppHeader._iconHitInset]만큼 넓고 세로는 헤더 높이 전체.
class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
  });

  final AppIcons icon;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: AppHeader.height,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppHeader._iconHitInset,
            ),
            child: Center(
              child: AppIcon(icon, color: AppColors.iconPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma Header Type=Button의 오른쪽 텍스트 버튼. 13px Bold, 좌우 12 패딩(PNG 실측).
class _HeaderTextButton extends StatelessWidget {
  const _HeaderTextButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: AppHeader.height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppPadding.p6),
            child: Center(
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: AppTypography.maxTextScaleFactor,
                child: Text(
                  label,
                  maxLines: 1,
                  style: AppTypography.labelS.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 헤더 오른쪽 액션. 화면은 "무엇을, 눌렀을 때 뭘 할지"만 넘기고 모양은 헤더가 정한다.
sealed class AppHeaderAction {
  const AppHeaderAction();

  const factory AppHeaderAction.icon({
    required AppIcons icon,
    required VoidCallback onTap,
    required String semanticLabel,
  }) = AppHeaderIconAction;

  const factory AppHeaderAction.text({
    required String label,
    required VoidCallback onTap,
  }) = AppHeaderTextAction;

  /// 아이콘·텍스트 버튼으로 표현할 수 없는 요소(예: 미션 화면의 지역 선택 버튼). 오른쪽 여백 16 안쪽에 놓고,
  /// 내용 크기만큼(헤더 폭의 70%까지) 차지하며 제목과는 최소 8을 띄운다. 더 좁아지면 [child]가 말줄임 등으로 줄인다.
  /// 탭 처리·스크린 리더 문구는 [child]가 직접 갖는다. Figma Header 컴포넌트에 없는 확장이라 꼭 필요할 때만 쓴다.
  const factory AppHeaderAction.custom({required Widget child}) =
      AppHeaderCustomAction;
}

final class AppHeaderIconAction extends AppHeaderAction {
  const AppHeaderIconAction({
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
  });

  final AppIcons icon;
  final VoidCallback onTap;
  final String semanticLabel;
}

final class AppHeaderTextAction extends AppHeaderAction {
  const AppHeaderTextAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;
}

final class AppHeaderCustomAction extends AppHeaderAction {
  const AppHeaderCustomAction({required this.child});

  final Widget child;
}
