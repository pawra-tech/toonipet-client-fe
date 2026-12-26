import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/features/mission/presentation/upload/widgets/upload_box.dart';

import '../../test_image.dart';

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

/// [label]을 단 Semantics 위젯 (Image의 semanticLabel도 안에서 Semantics 위젯으로 만들어진다).
Finder _semanticsLabeled(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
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

  testWidgets('빈 상태는 스크린 리더에 "인증 사진 추가" 버튼으로 알린다', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap());

    expect(
      tester.getSemantics(_semanticsLabeled('인증 사진 추가')),
      matchesSemantics(
        label: '인증 사진 추가',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('사진이 있으면 사진·지우기·다시 선택을 각각 알린다', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(image: testImage));

    // 사진 라벨은 이미지 디코딩이 끝나야 의미 트리에 올라오므로(테스트에선 시점이 불확실) 위젯 속성으로 확인한다.
    expect(
      tester.widget<Image>(find.byType(Image)).semanticLabel,
      '선택한 인증 사진',
    );
    for (final label in ['사진 지우기', '사진 다시 선택']) {
      expect(
        tester.getSemantics(_semanticsLabeled(label)),
        matchesSemantics(label: label, isButton: true, hasTapAction: true),
        reason: label,
      );
    }
    handle.dispose();
  });

  testWidgets('사진을 불러오지 못하면 회색 칸을 그리고 버튼은 그대로 둔다', (tester) async {
    await tester.pumpWidget(_wrap(image: const FailingImage()));
    await tester.pump();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox && widget.color == AppColors.surfaceTertiary,
      ),
      findsOneWidget,
    );
    expect(find.text('다시 선택'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('사진 지우기 전환 (Figma motion/content-switch)', () {
    testWidgets('사진을 지우면 120ms 동안 빈 상태와 크로스페이드한 뒤 빈 상태만 남는다', (tester) async {
      await tester.pumpWidget(_wrap(image: testImage));
      await tester.pumpWidget(_wrap());

      await tester.pump(const Duration(milliseconds: 60));
      // 전환 중에는 사라지는 사진과 나타나는 빈 상태가 함께 그려진다.
      expect(_icon(AppIcons.x), findsOneWidget);
      expect(_icon(AppIcons.add), findsOneWidget);
      final emptyFade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: _icon(AppIcons.add),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(emptyFade.opacity.value, inExclusiveRange(0, 1));

      // 120ms가 지나고 다음 프레임이면 사라진 사진을 트리에서 뺀다.
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pump(const Duration(milliseconds: 16));
      expect(_icon(AppIcons.x), findsNothing);
      expect(_icon(AppIcons.add), findsOneWidget);
    });

    testWidgets('전환 중에도 박스를 꽉 채운다', (tester) async {
      _useFigmaScreen(tester);
      await tester.pumpWidget(_wrap(image: testImage));
      await tester.pumpWidget(_wrap());
      await tester.pump(const Duration(milliseconds: 60));

      expect(
        tester.getSize(
          find
              .ancestor(
                of: _icon(AppIcons.add),
                matching: find.byType(FadeTransition),
              )
              .first,
        ),
        const Size(358, 372),
      );
    });

    testWidgets('전환 중 사라지는 사진의 버튼은 누를 수 없고 스크린 리더에도 없다', (tester) async {
      final semantics = tester.ensureSemantics();
      _useFigmaScreen(tester);
      var removeCount = 0;
      var addCount = 0;
      await tester.pumpWidget(
        _wrap(image: testImage, onRemove: () => removeCount++),
      );
      final removeCenter = tester.getCenter(_icon(AppIcons.x));
      await tester.pumpWidget(
        _wrap(onAdd: () => addCount++, onRemove: () => removeCount++),
      );
      await tester.pump(const Duration(milliseconds: 60));

      // 아직 그려지는 지우기(X) 자리를 눌러도 새 빈 상태가 받는다.
      await tester.tapAt(removeCenter);
      expect(removeCount, 0);
      expect(addCount, 1);
      expect(find.semantics.byLabel('사진 지우기'), findsNothing);
      expect(find.semantics.byLabel('인증 사진 추가'), findsOne);
      semantics.dispose();
    });

    testWidgets('동작 줄이기 설정이면 바로 바뀐다', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      await tester.pumpWidget(_wrap(image: testImage));
      await tester.pumpWidget(_wrap());
      await tester.pump();

      expect(_icon(AppIcons.x), findsNothing);
      expect(_icon(AppIcons.add), findsOneWidget);
    });
  });
}
