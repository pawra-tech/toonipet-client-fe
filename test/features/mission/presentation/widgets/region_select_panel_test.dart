import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_region_repository.dart';
import 'package:toonipet_client_fe/features/mission/domain/region.dart';
import 'package:toonipet_client_fe/features/mission/presentation/mission_viewmodel.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/region_select_panel.dart';

const _regions = FakeRegionRepository.regions;
final Region _seoul = _regions[0];
final Region _incheon = _regions[1];
final Region _yeonsu = _incheon.districts[0];
final Region _namdong = _incheon.districts[1];

/// 적용하기로 받은 값. 한 번도 안 눌렀으면 [_notApplied].
const _notApplied = Object();

class _Harness {
  Object? applied = _notApplied;
  int currentLocationTaps = 0;
  int dragCloses = 0;
}

Future<_Harness> _pump(
  WidgetTester tester, {
  RegionSelection? initial,
}) async {
  final harness = _Harness();
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: RegionSelectPanel(
            regions: _regions,
            initialSelection: initial,
            onApply: (selection) => harness.applied = selection,
            onCurrentLocation: () => harness.currentLocationTaps++,
            onDragClose: () => harness.dragCloses++,
          ),
        ),
      ),
    ),
  );
  return harness;
}

Finder _row(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

void main() {
  testWidgets('고른 지역의 시·도를 펼치고, 맨 위에 "시·도 전체"를 둔다', (tester) async {
    await _pump(
      tester,
      initial: RegionSelection(province: _incheon, district: _yeonsu),
    );

    expect(find.text('인천 전체'), findsOneWidget);
    expect(find.text('연수구'), findsOneWidget);
    expect(find.text('종로구'), findsNothing);
    expect(
      tester.getTopLeft(find.text('인천 전체')).dy,
      lessThan(tester.getTopLeft(find.text('연수구')).dy),
    );
  });

  testWidgets('고른 지역이 없으면 첫 시·도를 펼친다', (tester) async {
    await _pump(tester);

    expect(find.text('서울 전체'), findsOneWidget);
    expect(find.text('종로구'), findsOneWidget);
  });

  testWidgets('시·도를 누르면 오른쪽만 바뀌고 선택은 그대로다', (tester) async {
    final harness = await _pump(
      tester,
      initial: RegionSelection(province: _incheon, district: _yeonsu),
    );

    await tester.tap(find.text('서울'));
    await tester.pump();
    expect(find.text('서울 전체'), findsOneWidget);

    await tester.tap(find.text('적용하기'));
    expect(
      harness.applied,
      RegionSelection(province: _incheon, district: _yeonsu),
    );
  });

  testWidgets('시·군·구를 고르고 적용하면 그 지역을 넘긴다', (tester) async {
    final harness = await _pump(tester);

    await tester.tap(find.text('인천'));
    await tester.pump();
    await tester.tap(find.text('남동구'));
    await tester.pump();
    await tester.tap(find.text('적용하기'));

    expect(
      harness.applied,
      RegionSelection(province: _incheon, district: _namdong),
    );
  });

  testWidgets('"시·도 전체"를 고르면 시·군·구 없이 시·도만 넘긴다', (tester) async {
    final harness = await _pump(tester);

    await tester.tap(find.text('서울 전체'));
    await tester.pump();
    await tester.tap(find.text('적용하기'));

    expect(harness.applied, RegionSelection(province: _seoul));
  });

  testWidgets('초기화한 뒤 적용하면 null을 넘긴다', (tester) async {
    final harness = await _pump(
      tester,
      initial: RegionSelection(province: _incheon, district: _yeonsu),
    );

    await tester.tap(find.text('초기화'));
    await tester.pump();
    await tester.tap(find.text('적용하기'));

    expect(harness.applied, isNull);
  });

  testWidgets('적용하기를 누르기 전에는 밖으로 알리지 않는다', (tester) async {
    final harness = await _pump(tester);

    await tester.tap(find.text('종로구'));
    await tester.tap(find.text('초기화'));
    await tester.pump();

    expect(harness.applied, _notApplied);
  });

  testWidgets('펼친 시·도와 고른 지역만 스크린 리더에 선택됨으로 알린다', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      initial: RegionSelection(province: _incheon, district: _yeonsu),
    );

    for (final label in ['인천', '연수구']) {
      expect(
        tester.getSemantics(_row(label)),
        matchesSemantics(
          label: label,
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
        reason: label,
      );
    }
    expect(
      tester.getSemantics(_row('남동구')),
      matchesSemantics(
        label: '남동구',
        isButton: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('줄 높이는 46, 목록 영역은 320이고 시·도 칸 폭은 120이다', (tester) async {
    await _pump(tester);

    expect(tester.getSize(_row('서울')).height, RegionSelectPanel.rowHeight);
    expect(
      tester.getSize(_row('서울')).width,
      RegionSelectPanel.provinceColumnWidth,
    );
    final listTop = tester.getTopLeft(_row('서울')).dy;
    final buttonsTop = tester.getTopLeft(find.text('초기화')).dy;
    expect(buttonsTop - listTop, greaterThan(RegionSelectPanel.listHeight));
  });

  testWidgets('현재 위치로 설정을 누르면 콜백을 부른다', (tester) async {
    final harness = await _pump(tester);

    await tester.tap(find.text('현재 위치로 설정'));

    expect(harness.currentLocationTaps, 1);
  });

  testWidgets('현재 위치 동작이 없으면 스크린 리더에 버튼으로 알리지 않는다', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: RegionSelectPanel(
            regions: _regions,
            initialSelection: null,
            onApply: (_) {},
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(_row('현재 위치로 설정')),
      matchesSemantics(label: '현재 위치로 설정'),
    );
    handle.dispose();
  });

  testWidgets('손잡이를 위로 끌어 올리면 닫기를 부르고, 아래로 끌면 부르지 않는다', (tester) async {
    final harness = await _pump(tester);
    final handle = find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.constraints ==
              const BoxConstraints.tightFor(width: 40, height: 4),
    );

    await tester.drag(handle, const Offset(0, 60));
    expect(harness.dragCloses, 0);

    await tester.drag(handle, const Offset(0, -60));
    expect(harness.dragCloses, 1);
  });

  testWidgets('글자 2배에서도 넘치지 않는다', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _pump(
      tester,
      initial: RegionSelection(province: _incheon, district: _yeonsu),
    );
    expect(tester.takeException(), isNull);
  });
}
