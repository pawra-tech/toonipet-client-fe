import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_motion.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

/// 미션 인증 사진 업로드 영역. [image]가 없으면 + 버튼, 있으면 사진과 닫기·다시 선택 버튼을 보여 준다.
/// 가로로 꽉 채우며 높이는 Figma 비율(358:372)을 따른다.
class UploadBox extends StatelessWidget {
  const UploadBox({
    super.key,
    required this.image,
    required this.onAdd,
    required this.onRemove,
  });

  /// 선택한 사진. null이면 빈 상태.
  final ImageProvider? image;

  /// 빈 상태에서 누르거나 "다시 선택"을 누르면 불린다 (카메라·앨범 선택 시트를 띄운다).
  final VoidCallback onAdd;

  /// 닫기(X)로 선택한 사진을 지운다.
  final VoidCallback onRemove;

  /// Figma 기준 기기(390)에서 358×372. 기기 폭이 달라도 사진 영역 모양이 유지되도록 높이를 고정하지 않고 비율로 늘린다.
  static const aspectRatio = 358 / 372;

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.r8),
        // Figma `motion/content-switch`: 사진 지우기(X)는 빈 상태로 120ms 크로스페이드한다.
        // 고를 때도 같은 전환을 쓰지만 사진 선택 시트가 닫히는 동안이라 따로 눈에 띄지 않는다.
        child: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.contentSwitch,
          switchInCurve: AppMotion.curve,
          switchOutCurve: AppMotion.curve,
          // 기본 배치(가운데 정렬)는 자식을 내용 크기로 줄이므로 박스를 꽉 채우도록 바꾼다.
          // 사라지는 이전 상태의 버튼은 전환 중에도 터치·스크린 리더에서 빼 새 상태만 반응하게 한다.
          layoutBuilder: (currentChild, previousChildren) => Stack(
            fit: StackFit.expand,
            children: [
              for (final child in previousChildren)
                _inert(child, isInert: true),
              if (currentChild != null) _inert(currentChild, isInert: false),
            ],
          ),
          child: image == null
              ? _EmptyContent(key: const ValueKey('empty'), onAdd: onAdd)
              : _PhotoContent(
                  key: const ValueKey('photo'),
                  image: image,
                  onRemove: onRemove,
                  onReselect: onAdd,
                ),
        ),
      ),
    );
  }

  // 현재 자식도 같은 모양으로 감싸 두어야 이전 자식이 될 때 새로 만들어지지 않는다 (`MissionPage` 목록 전환과 같은 방식).
  static Widget _inert(Widget child, {required bool isInert}) => IgnorePointer(
    key: child.key,
    ignoring: isInert,
    child: ExcludeSemantics(excluding: isInert, child: child),
  );
}

class _PhotoContent extends StatelessWidget {
  const _PhotoContent({
    super.key,
    required this.image,
    required this.onRemove,
    required this.onReselect,
  });

  final ImageProvider image;
  final VoidCallback onRemove;
  final VoidCallback onReselect;

  // 사진 위 버튼들이 박스 모서리에서 떨어진 거리
  static const _overlayInset = AppPadding.p6;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(
          image: image,
          fit: BoxFit.cover,
          semanticLabel: '선택한 인증 사진',
          errorBuilder: (context, error, stackTrace) =>
              const ColoredBox(color: AppColors.surfaceTertiary),
        ),
        Positioned(
          top: _overlayInset,
          right: _overlayInset,
          child: _RemoveButton(onTap: onRemove),
        ),
        Positioned(
          right: _overlayInset,
          bottom: _overlayInset,
          child: _ReselectButton(onTap: onReselect),
        ),
      ],
    );
  }
}

class _EmptyContent extends StatelessWidget {
  const _EmptyContent({super.key, required this.onAdd});

  final VoidCallback onAdd;

  static const _buttonSize = 44.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '인증 사진 추가',
      onTap: onAdd,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onAdd,
        behavior: HitTestBehavior.opaque,
        child: ColoredBox(
          color: AppColors.surfaceSecondary,
          child: Center(
            child: Container(
              width: _buttonSize,
              height: _buttonSize,
              decoration: const BoxDecoration(
                color: AppColors.surfacePrimary,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: AppIcon(
                  AppIcons.add,
                  size: AppIconSize.l,
                  color: AppColors.iconTertiary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.onTap});

  final VoidCallback onTap;

  static const _size = 32.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '사진 지우기',
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: _size,
          height: _size,
          decoration: const BoxDecoration(
            color: AppColors.surfaceInversedAlpha60,
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: AppIcon(
              AppIcons.x,
              size: AppIconSize.m,
              color: AppColors.iconInversed,
            ),
          ),
        ),
      ),
    );
  }
}

class _ReselectButton extends StatelessWidget {
  const _ReselectButton({required this.onTap});

  final VoidCallback onTap;

  static const _height = 30.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '사진 다시 선택',
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          // Figma 높이 30에 아이콘·글자를 가운데 맞춘다 (아이콘 기준 위아래 7, 글자 기준 위아래 6).
          // 큰 글씨에서는 글자 높이만큼 늘어나도록 최소 높이로 둔다.
          constraints: const BoxConstraints(minHeight: _height),
          alignment: Alignment.center,
          padding: const EdgeInsets.fromLTRB(
            AppPadding.p5,
            0,
            AppPadding.p6,
            0,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceInversedAlpha60,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // TODO(#26): Figma 수치는 아이콘 20이지만 높이 30·아이콘 기준 위아래 7과 맞추려면 16이어야 해 16 사용. 디자이너 확인
              const AppIcon(
                AppIcons.reload,
                size: AppIconSize.s,
                color: AppColors.iconInversed,
              ),
              const SizedBox(width: AppSpacing.s1),
              Text(
                '다시 선택',
                style: AppTypography.body4Medium.copyWith(
                  color: AppColors.textInversed,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
