import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/header/app_header.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/components/chip/app_chip.dart';
import 'package:widgetbook/widgetbook.dart';

final headerComponent = WidgetbookComponent(
  name: 'AppHeader',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
    WidgetbookUseCase(name: 'Logo', builder: _logo),
  ],
);

enum _ActionType { none, icons, text, custom }

/// 헤더는 Scaffold.appBar 자리에서 상태바 여백까지 확인해야 해서 Scaffold로 감싼다.
Widget _inScaffold(PreferredSizeWidget header) =>
    Scaffold(appBar: header, body: const SizedBox.expand());

Widget _playground(BuildContext context) {
  final hasBack = context.knobs.boolean(label: '뒤로가기', initialValue: true);
  final actionType = context.knobs.object.dropdown(
    label: '오른쪽 액션',
    options: _ActionType.values,
    initialOption: _ActionType.icons,
    labelBuilder: (value) => switch (value) {
      _ActionType.none => '없음',
      _ActionType.icons => '아이콘',
      _ActionType.text => '텍스트 버튼',
      _ActionType.custom => '커스텀 (예: 미션 지역 선택 버튼)',
    },
  );
  final iconCount = context.knobs.int.slider(
    label: '아이콘 개수',
    initialValue: 3,
    min: 1,
    max: 3,
  );

  const icons = [AppIcons.search, AppIcons.menu, AppIcons.setting];

  return _inScaffold(
    AppHeader(
      title: context.knobs.string(label: 'title', initialValue: '제목'),
      onBack: hasBack ? () {} : null,
      actions: switch (actionType) {
        _ActionType.none => const [],
        _ActionType.icons => [
          for (final icon in icons.take(iconCount))
            AppHeaderAction.icon(
              icon: icon,
              onTap: () {},
              semanticLabel: icon.name,
            ),
        ],
        _ActionType.text => [
          AppHeaderAction.text(
            label: context.knobs.string(
              label: '텍스트 버튼 label',
              initialValue: '버튼',
            ),
            onTap: () {},
          ),
        ],
        _ActionType.custom => [
          AppHeaderAction.custom(
            // 공통 컴포넌트 카탈로그라 기능 위젯 대신 공통 칩으로 예시를 든다 (실사용: 미션 지역 선택 버튼).
            child: AppChip(
              label: context.knobs.string(
                label: '커스텀 액션 예시 label',
                initialValue: '인천광역시 연수구',
              ),
              size: AppChipSize.s,
              onTap: () {},
            ),
          ),
        ],
      },
    ),
  );
}

Widget _logo(BuildContext context) {
  return _inScaffold(
    AppHeader.logo(
      actions: [
        AppHeaderAction.icon(
          icon: AppIcons.menu,
          onTap: () {},
          semanticLabel: '메뉴',
        ),
      ],
    ),
  );
}
