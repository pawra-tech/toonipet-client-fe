import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_size.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/mission/domain/region.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/mission_viewmodel.dart';

/// 미션 화면 헤더 아래로 내려오는 지역 선택 패널의 내용 (현재 위치 · 시·도 / 시·군·구 2단 목록 · 초기화·적용).
///
/// 고른 값은 [onApply]를 누를 때만 밖으로 알린다. 패널 안에서 고르는 동안의 선택은 이 위젯이 들고 있다가
/// 닫히면 버린다. 슬라이드·딤 같은 띄우는 방식은 `showRegionSelectPanel`이 맡는다.
///
/// Figma Motion `버튼 상태`: 초기화·적용하기는 처음엔 Disabled이고, 적용되어 있던 지역과 다르게 고르면 Enabled,
/// 원래 지역으로 돌아가면 다시 Disabled다. 초기화는 적용되어 있던 지역으로 되돌린다(핸드오프 `05-1 → 05`).
class RegionSelectPanel extends StatefulWidget {
  const RegionSelectPanel({
    super.key,
    required this.regions,
    required this.initialSelection,
    required this.onApply,
    this.onCurrentLocation,
    this.onClose,
  });

  /// 시·도 목록 (하위 시·군·구 포함)
  final List<Region> regions;

  /// 패널을 열 때 적용되어 있던 지역. null이면 지역을 고르지 않은 상태다.
  final RegionSelection? initialSelection;

  /// "적용하기". 적용되어 있던 지역과 다르게 골랐을 때만 누를 수 있다.
  final ValueChanged<RegionSelection?> onApply;

  /// "현재 위치로 설정". null이면 줄은 보이되 누를 수 없고 스크린 리더에 버튼으로 알리지 않는다.
  final VoidCallback? onCurrentLocation;

  /// 아래 손잡이를 누르거나 위로 끌어 올리면 불린다 (핸드오프: Handle 드래그 / 탭). null이면 손잡이로 닫지 않는다.
  final VoidCallback? onClose;

  /// Figma 실측: 목록 한 줄 46
  static const rowHeight = 46.0;

  /// Figma 실측: 시·도·시·군·구 목록 영역 높이 320. 위 패딩 4 뒤로 7번째 줄이 살짝 잘려 보여 스크롤할 수 있음을 알린다.
  static const listHeight = 320.0;
  static const _listTopPadding = AppPadding.p2;

  /// Figma 실측: 시·도 칸 폭 120
  static const provinceColumnWidth = 120.0;

  @override
  State<RegionSelectPanel> createState() => _RegionSelectPanelState();
}

class _RegionSelectPanelState extends State<RegionSelectPanel> {
  late RegionSelection? _selection = widget.initialSelection;

  /// 오른쪽에 하위 지역을 펼쳐 보여 줄 시·도. 고른 지역의 시·도, 없으면 첫 시·도.
  late Region? _focusedProvince =
      widget.initialSelection?.province ?? widget.regions.firstOrNull;

  // 손잡이를 위로 이만큼 끌면 닫는다.
  static const _dragCloseDistance = AppSpacing.s16;
  double _dragDistance = 0;

  // 패널이 닫히는 동안 손잡이로 닫기를 거듭 알리지 않는다 (탭과 끌기가 겹치거나 한 번에 길게 끌 때).
  bool _hasRequestedClose = false;

  bool get _hasChanges => _selection != widget.initialSelection;

  void _reset() => setState(() {
    _selection = widget.initialSelection;
    _focusedProvince =
        widget.initialSelection?.province ?? widget.regions.firstOrNull;
  });

  void _requestClose() {
    final onClose = widget.onClose;
    if (onClose == null || _hasRequestedClose) return;
    _hasRequestedClose = true;
    onClose();
  }

  @override
  Widget build(BuildContext context) {
    final focusedProvince = _focusedProvince;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CurrentLocationButton(onTap: widget.onCurrentLocation),
        const Divider(
          height: AppBorderWidth.base,
          thickness: AppBorderWidth.base,
          color: AppColors.borderTertiary,
        ),
        SizedBox(
          height: RegionSelectPanel.listHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: RegionSelectPanel.provinceColumnWidth,
                child: _ProvinceList(
                  regions: widget.regions,
                  focused: focusedProvince,
                  onFocus: (province) =>
                      setState(() => _focusedProvince = province),
                ),
              ),
              Expanded(
                child: focusedProvince == null
                    ? const SizedBox.shrink()
                    : _DistrictList(
                        province: focusedProvince,
                        selection: _selection,
                        onSelect: (selection) =>
                            setState(() => _selection = selection),
                      ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppLayout.screenHorizontal,
            AppPadding.p6,
            AppLayout.screenHorizontal,
            0,
          ),
          child: Row(
            spacing: AppSpacing.s4,
            children: [
              Expanded(
                child: AppSolidButton(
                  label: '초기화',
                  variant: SolidButtonVariant.secondary,
                  isExpanded: true,
                  onPressed: _hasChanges ? _reset : null,
                ),
              ),
              Expanded(
                // TODO(#27): Figma에서 적용하기(55)와 초기화(52) 높이가 다름. 공통 버튼 L(52)로 맞춤, 디자이너 확인
                child: AppSolidButton(
                  label: '적용하기',
                  variant: SolidButtonVariant.brand,
                  size: AppButtonSize.l,
                  isExpanded: true,
                  onPressed: _hasChanges
                      ? () => widget.onApply(_selection)
                      : null,
                ),
              ),
            ],
          ),
        ),
        _DragHandle(
          onTap: widget.onClose == null ? null : _requestClose,
          onDragUpdate: widget.onClose == null
              ? null
              : (delta) {
                  _dragDistance += delta;
                  if (_dragDistance <= -_dragCloseDistance) _requestClose();
                },
          onDragEnd: () => _dragDistance = 0,
        ),
      ],
    );
  }
}

class _CurrentLocationButton extends StatelessWidget {
  const _CurrentLocationButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: '현재 위치로 설정',
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        // Figma: 높이 45 = 위아래 12 + 글자 줄높이 21 (아래 구분선 1 별도)
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppLayout.screenHorizontal,
            vertical: AppPadding.p6,
          ),
          child: Row(
            children: [
              const AppIcon(
                AppIcons.mapPin,
                size: AppIconSize.m,
                color: AppColors.iconBrand,
              ),
              const SizedBox(width: AppSpacing.s2),
              Flexible(
                child: Text(
                  '현재 위치로 설정',
                  style: AppTypography.body3Bold.copyWith(
                    color: AppColors.textBrand,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 왼쪽 시·도 칸. 누른 시·도의 하위 지역이 오른쪽에 펼쳐진다 (누르는 것만으로 지역이 선택되지는 않는다).
class _ProvinceList extends StatelessWidget {
  const _ProvinceList({
    required this.regions,
    required this.focused,
    required this.onFocus,
  });

  final List<Region> regions;
  final Region? focused;
  final ValueChanged<Region> onFocus;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surfaceSubtle,
      child: ListView.builder(
        padding: const EdgeInsets.only(
          top: RegionSelectPanel._listTopPadding,
        ),
        itemCount: regions.length,
        itemBuilder: (context, index) {
          final region = regions[index];
          final isFocused = region == focused;
          return _RegionRow(
            label: region.name,
            isSelected: isFocused,
            onTap: () => onFocus(region),
            background: isFocused ? AppColors.surfacePrimary : null,
            textStyle: isFocused
                ? AppTypography.body2Bold.copyWith(
                    color: AppColors.textPrimary,
                  )
                : AppTypography.body2Regular.copyWith(
                    color: AppColors.textTertiary,
                  ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppLayout.screenHorizontal,
            ),
          );
        },
      ),
    );
  }
}

/// 오른쪽 시·군·구 칸. 맨 위에 "시·도 전체"를 두고, 고른 줄은 주황 배경으로 강조한다.
class _DistrictList extends StatelessWidget {
  const _DistrictList({
    required this.province,
    required this.selection,
    required this.onSelect,
  });

  final Region province;
  final RegionSelection? selection;
  final ValueChanged<RegionSelection> onSelect;

  // Figma: 강조 배경은 칸 좌우에서 8 안쪽(X 8, W 254), 글자는 강조 배경 안쪽 12(패딩)
  static const _highlightInset = AppSpacing.s4;
  static const _textInset = AppPadding.p6;

  @override
  Widget build(BuildContext context) {
    final options = [
      RegionSelection(province: province),
      for (final district in province.districts)
        RegionSelection(province: province, district: district),
    ];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        _highlightInset,
        RegionSelectPanel._listTopPadding,
        _highlightInset,
        0,
      ),
      itemCount: options.length,
      itemBuilder: (context, index) {
        final option = options[index];
        final isSelected = option == selection;
        return _RegionRow(
          label: option.district?.name ?? '${province.name} 전체',
          isSelected: isSelected,
          onTap: () => onSelect(option),
          background: isSelected ? AppColors.surfaceBrandSecondary : null,
          borderRadius: AppRadius.r4,
          textStyle: isSelected
              ? AppTypography.body2Bold.copyWith(color: AppColors.textBrand)
              : AppTypography.body2Regular.copyWith(
                  color: AppColors.textSecondary,
                ),
          padding: const EdgeInsets.symmetric(horizontal: _textInset),
        );
      },
    );
  }
}

class _RegionRow extends StatelessWidget {
  const _RegionRow({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.textStyle,
    required this.padding,
    this.background,
    this.borderRadius = 0,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final TextStyle textStyle;
  final EdgeInsets padding;
  final Color? background;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          // 큰 글씨에서는 글자 높이만큼 늘어나도록 최소 높이로 둔다.
          constraints: const BoxConstraints(
            minHeight: RegionSelectPanel.rowHeight,
          ),
          padding: padding,
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle,
          ),
        ),
      ),
    );
  }
}

/// 패널 아래 손잡이. 누르거나 위로 끌어 올리면 패널을 닫는다.
class _DragHandle extends StatelessWidget {
  const _DragHandle({
    required this.onTap,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final VoidCallback? onTap;
  final ValueChanged<double>? onDragUpdate;
  final VoidCallback onDragEnd;

  // Figma 실측: 40×4, 적용하기 버튼 아래 14 · 패널 끝 위 12
  static const _width = 40.0;
  static const _height = 4.0;

  @override
  Widget build(BuildContext context) {
    final onDragUpdate = this.onDragUpdate;
    return Semantics(
      button: onTap != null,
      label: '지역 선택 닫기',
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onVerticalDragUpdate: onDragUpdate == null
            ? null
            : (details) => onDragUpdate(details.delta.dy),
        onVerticalDragEnd: (_) => onDragEnd(),
        child: Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.s7,
            bottom: AppSpacing.s6,
          ),
          child: Center(
            child: Container(
              width: _width,
              height: _height,
              decoration: BoxDecoration(
                color: AppColors.borderTertiary,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
