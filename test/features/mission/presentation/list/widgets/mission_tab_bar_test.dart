import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/mission_tab_bar.dart';

Widget _wrap({
  MissionType selected = MissionType.activity,
  ValueChanged<MissionType>? onSelect,
}) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Align(
      alignment: Alignment.topCenter,
      child: MissionTabBar(selected: selected, onSelect: onSelect ?? (_) {}),
    ),
  ),
);

Finder _tab(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

void main() {
  testWidgets('두 탭이 폭을 반씩 나누고 높이는 47이다', (tester) async {
    tester.view.physicalSize = const Size(358, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap());

    for (final label in ['활동 미션', '장소 미션']) {
      expect(tester.getSize(_tab(label)), const Size(179, 47), reason: label);
    }
  });

  testWidgets('탭을 누르면 그 종류로 onSelect가 불린다', (tester) async {
    final selected = <MissionType>[];
    await tester.pumpWidget(_wrap(onSelect: selected.add));

    await tester.tap(find.text('장소 미션'));
    await tester.tap(find.text('활동 미션'));

    expect(selected, [MissionType.place, MissionType.activity]);
  });

  testWidgets('선택한 탭만 스크린 리더에 선택됨으로 알린다', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(selected: MissionType.place));

    expect(
      tester.getSemantics(_tab('장소 미션')),
      matchesSemantics(
        label: '장소 미션',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(_tab('활동 미션')),
      matchesSemantics(
        label: '활동 미션',
        isButton: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('글자 2배에서도 넘치지 않는다', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(_wrap());
    expect(tester.takeException(), isNull);
  });
}
