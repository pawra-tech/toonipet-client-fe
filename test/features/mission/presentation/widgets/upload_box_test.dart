import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/upload_box.dart';

import 'test_image.dart';

Widget _wrap({
  ImageProvider? image,
  VoidCallback? onAdd,
  VoidCallback? onRemove,
}) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Align(
        alignment: Alignment.topCenter,
        child: UploadBox(
          image: image,
          onAdd: onAdd ?? () {},
          onRemove: onRemove ?? () {},
        ),
      ),
    ),
  ),
);

void _useFigmaScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Finder _icon(AppIcons icon) => find.byWidgetPredicate(
  (widget) => widget is AppIcon && widget.icon == icon,
);

void main() {
  testWidgets('390 화면에서 Figma 크기 358×372로 그린다', (tester) async {
    _useFigmaScreen(tester);
    await tester.pumpWidget(_wrap());

    expect(tester.getSize(find.byType(UploadBox)), const Size(358, 372));
  });

  testWidgets('기기 폭이 넓어지면 358:372 비율을 유지한 채 커진다', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap());

    final size = tester.getSize(find.byType(UploadBox));
    expect(size.width, 398);
    expect(size.height, closeTo(398 * 372 / 358, 0.01));
  });

  testWidgets('빈 상태에서는 + 버튼만 있고 누르면 onAdd가 불린다', (tester) async {
    var adds = 0;
    await tester.pumpWidget(_wrap(onAdd: () => adds++));

    expect(_icon(AppIcons.add), findsOneWidget);
    expect(find.text('다시 선택'), findsNothing);
    expect(_icon(AppIcons.x), findsNothing);

    await tester.tap(find.byType(UploadBox));
    expect(adds, 1);
  });

  testWidgets('사진이 있으면 닫기·다시 선택이 보이고 각각 콜백을 부른다', (tester) async {
    var adds = 0;
    var removes = 0;
    await tester.pumpWidget(
      _wrap(
        image: testImage,
        onAdd: () => adds++,
        onRemove: () => removes++,
      ),
    );

    expect(_icon(AppIcons.add), findsNothing);

    await tester.tap(_icon(AppIcons.x));
    await tester.tap(find.text('다시 선택'));
    expect(removes, 1);
    expect(adds, 1);
  });

  testWidgets('사진 위 버튼은 박스 모서리에서 12 떨어진 위·오른쪽, 아래·오른쪽에 놓인다', (
    tester,
  ) async {
    _useFigmaScreen(tester);
    await tester.pumpWidget(_wrap(image: testImage));

    final box = tester.getRect(find.byType(UploadBox));
    final remove = tester.getRect(
      find.ancestor(of: _icon(AppIcons.x), matching: find.byType(Container)),
    );
    final reselect = tester.getRect(
      find
          .ancestor(of: find.text('다시 선택'), matching: find.byType(Container))
          .first,
    );

    expect(remove.size, const Size.square(32));
    expect(box.right - remove.right, 12);
    expect(remove.top - box.top, 12);
    expect(reselect.height, 30);
    // 높이 30에 아이콘 위아래 7을 두려면 아이콘은 16이다.
    expect(
      tester.widget<AppIcon>(_icon(AppIcons.reload)).size,
      AppIconSize.s,
    );
    expect(
      tester.widget<AppIcon>(_icon(AppIcons.x)).size,
      AppIconSize.m,
    );
    expect(box.right - reselect.right, 12);
    expect(box.bottom - reselect.bottom, 12);
  });

  testWidgets('글자 2배에서도 넘치지 않는다', (tester) async {
    _useFigmaScreen(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(_wrap(image: testImage));
    expect(tester.takeException(), isNull);
  });
}
