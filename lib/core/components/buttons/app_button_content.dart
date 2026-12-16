import 'package:flutter/widgets.dart';

import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_size.dart';

/// [AppSolidButton]·[AppTextButton] 공용 내용 배치: [아이콘] 4 [라벨] 4 [아이콘].
///
/// 색과 글꼴은 지정하지 않는다. 버튼의 foregroundColor·textStyle을 그대로 따라야
/// 비활성 등 상태 변화가 아이콘·라벨에 함께 반영된다.
class AppButtonContent extends StatelessWidget {
  const AppButtonContent({
    super.key,
    required this.label,
    required this.size,
    this.leadingIcon,
    this.trailingIcon,
  });

  final String label;
  final AppButtonSize size;
  final AppIcons? leadingIcon;
  final AppIcons? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leadingIcon != null) ...[
          AppIcon(leadingIcon!, size: size.iconSize),
          const SizedBox(width: AppSpacing.s2),
        ],
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: AppSpacing.s2),
          AppIcon(trailingIcon!, size: size.iconSize),
        ],
      ],
    );
  }
}
