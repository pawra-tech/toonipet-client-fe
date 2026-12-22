import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/header/app_header.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_layout.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

Widget _scaffold(PreferredSizeWidget header) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(appBar: header, body: const SizedBox()),
);

void main() {
  testWidgets('툴바 높이는 48이고 Scaffold에 그대로 들어간다', (tester) async {
    await tester.pumpWidget(_scaffold(const AppHeader(title: '꾸미기')));

    expect(tester.getSize(find.byType(AppBar)).height, AppHeader.height);
  });

  testWidgets('뒤로가기를 누르면 onBack이 호출되고, 없으면 아이콘도 없다', (tester) async {
    var count = 0;
    await tester.pumpWidget(
      _scaffold(AppHeader(title: '꾸미기', onBack: () => count++)),
    );
    await tester.tap(find.bySemanticsLabel('뒤로가기'));
    expect(count, 1);

    await tester.pumpWidget(_scaffold(const AppHeader(title: '꾸미기')));
    expect(find.byType(AppIcon), findsNothing);
    // 뒤로가기가 없으면 제목이 화면 좌우 여백에서 시작한다.
    expect(tester.getTopLeft(find.text('꾸미기')).dx, AppLayout.screenHorizontal);
  });

  testWidgets('뒤로가기 아이콘과 제목 위치가 Figma와 같다 (16 / 48)', (tester) async {
    await tester.pumpWidget(
      _scaffold(AppHeader(title: '꾸미기', onBack: () {})),
    );

    expect(tester.getTopLeft(find.byType(AppIcon)).dx, 16);
    expect(tester.getTopLeft(find.text('꾸미기')).dx, 48);
  });

  testWidgets('아이콘 액션은 보이는 간격 16, 마지막 아이콘은 오른쪽 여백 16', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var tapped = '';
    await tester.pumpWidget(
      _scaffold(
        AppHeader(
          title: '미션',
          actions: [
            AppHeaderAction.icon(
              icon: AppIcons.search,
              onTap: () => tapped = 'search',
              semanticLabel: '검색',
            ),
            AppHeaderAction.icon(
              icon: AppIcons.setting,
              onTap: () => tapped = 'setting',
              semanticLabel: '설정',
            ),
          ],
        ),
      ),
    );

    final icons = find.byType(AppIcon);
    final first = tester.getRect(icons.at(0));
    final second = tester.getRect(icons.at(1));
    expect(second.left - first.right, 16);
    expect(390 - second.right, 16);

    await tester.tap(find.bySemanticsLabel('설정'));
    expect(tapped, 'setting');
  });

  testWidgets('텍스트 액션을 누르면 onTap이 호출된다', (tester) async {
    var count = 0;
    await tester.pumpWidget(
      _scaffold(
        AppHeader(
          title: '꾸미기',
          actions: [AppHeaderAction.text(label: '저장', onTap: () => count++)],
        ),
      ),
    );
    await tester.tap(find.text('저장'));

    expect(count, 1);
  });

  testWidgets('커스텀 액션은 오른쪽 여백 16 안쪽에 그대로 놓고 누르면 자식이 처리한다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var count = 0;
    const key = Key('custom');
    await tester.pumpWidget(
      _scaffold(
        AppHeader(
          title: '미션',
          actions: [
            AppHeaderAction.custom(
              child: GestureDetector(
                key: key,
                behavior: HitTestBehavior.opaque,
                onTap: () => count++,
                child: const SizedBox(width: 120, height: 32),
              ),
            ),
          ],
        ),
      ),
    );

    final rect = tester.getRect(find.byKey(key));
    expect(390 - rect.right, AppLayout.screenHorizontal);
    expect(rect.size, const Size(120, 32));
    await tester.tap(find.byKey(key));
    expect(count, 1);
  });

  testWidgets('커스텀 액션이 넓으면 제목과 폭을 나눠 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _scaffold(
        const AppHeader(
          title: '미션',
          actions: [
            AppHeaderAction.custom(
              child: Text(
                '아주 긴 지역 이름이 들어간 버튼 문구입니다 아주 길어요',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('미션'), findsOneWidget);
  });

  testWidgets('짧은 제목 옆에서는 커스텀 액션이 절반보다 넓게 내용 크기만큼 차지한다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const key = Key('custom');
    await tester.pumpWidget(
      _scaffold(
        const AppHeader(
          title: '미션',
          actions: [
            AppHeaderAction.custom(child: SizedBox(key: key, width: 250)),
          ],
        ),
      ),
    );

    expect(tester.getSize(find.byKey(key)).width, 250);
    expect(390 - tester.getRect(find.byKey(key)).right, 16);
  });

  testWidgets('제목과 커스텀 액션이 모두 길면 액션은 헤더 폭의 70%까지, 둘 사이는 8 이상 띄운다', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const key = Key('custom');
    await tester.pumpWidget(
      _scaffold(
        const AppHeader(
          title: '아주 긴 화면 제목이 들어가는 경우입니다 아주 길어요',
          actions: [
            AppHeaderAction.custom(child: SizedBox(key: key, width: 1000)),
          ],
        ),
      ),
    );

    final action = tester.getRect(find.byKey(key));
    final title = tester.getRect(
      find.text('아주 긴 화면 제목이 들어가는 경우입니다 아주 길어요'),
    );
    expect(action.width, closeTo(390 * 0.7, 0.01));
    expect(action.left - title.right, greaterThanOrEqualTo(8));
    expect(tester.takeException(), isNull);
  });

  testWidgets('커스텀 액션은 다른 액션과 함께 쓸 수 없다', (tester) async {
    await tester.pumpWidget(
      _scaffold(
        AppHeader(
          title: '미션',
          actions: [
            const AppHeaderAction.custom(child: SizedBox()),
            AppHeaderAction.icon(
              icon: AppIcons.menu,
              onTap: () {},
              semanticLabel: '메뉴',
            ),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('로고형은 제목과 뒤로가기 없이 그린다', (tester) async {
    await tester.pumpWidget(_scaffold(const AppHeader.logo()));

    expect(find.byType(Text), findsNothing);
    expect(find.byType(AppIcon), findsNothing);
  });

  // 높이가 고정된 헤더라 앱 전체 상한이 없는 곳(Widgetbook·단독 사용)에서도 상한까지만 키워야 한다.
  testWidgets('글자 2배여도 제목·텍스트 액션·커스텀 액션은 상한(1.3배)까지만 키우고 넘치지 않는다', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    double scaleOf(String text) => MediaQuery.textScalerOf(
      tester.element(find.text(text)),
    ).scale(1);

    await tester.pumpWidget(
      _scaffold(
        AppHeader(
          title: '꾸미기',
          onBack: () {},
          actions: [AppHeaderAction.text(label: '저장', onTap: () {})],
        ),
      ),
    );
    expect(scaleOf('꾸미기'), AppTypography.maxTextScaleFactor);
    expect(scaleOf('저장'), AppTypography.maxTextScaleFactor);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _scaffold(
        const AppHeader(
          title: '미션',
          actions: [AppHeaderAction.custom(child: Text('지역'))],
        ),
      ),
    );
    expect(scaleOf('지역'), AppTypography.maxTextScaleFactor);
    expect(tester.takeException(), isNull);
  });
}
