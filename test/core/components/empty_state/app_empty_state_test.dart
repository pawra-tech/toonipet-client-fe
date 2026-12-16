import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/empty_state/app_empty_state.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_button_size.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: Center(child: child)),
);

Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

void main() {
  group('AppEmptyState', () {
    testWidgets('제목·설명을 가운데 정렬로 그리고 버튼은 없으면 생략한다', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const AppEmptyState(
            title: '아직 미션이 없어요',
            description: '새로운 미션이 생기면 알려드릴게요.',
          ),
        ),
      );

      expect(_textColor(tester, '아직 미션이 없어요'), AppColors.textSecondary);
      expect(
        _textColor(tester, '새로운 미션이 생기면 알려드릴게요.'),
        AppColors.textTertiary,
      );
      expect(
        tester.widget<Text>(find.text('아직 미션이 없어요')).textAlign,
        TextAlign.center,
      );
      expect(find.byType(AppSolidButton), findsNothing);
    });

    testWidgets('버튼은 Secondary M이고 누르면 onAction이 호출된다', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        _wrap(
          AppEmptyState(
            title: '아직 미션이 없어요',
            actionLabel: '다른 지역 보기',
            onAction: () => count++,
          ),
        ),
      );

      final button = tester.widget<AppSolidButton>(find.byType(AppSolidButton));
      expect(button.variant, SolidButtonVariant.secondary);
      expect(button.size, AppButtonSize.m);

      await tester.tap(find.text('다른 지역 보기'));
      expect(count, 1);
    });

    testWidgets('위 패딩 52, 제목·설명 간격 4, 설명→버튼 16으로 Figma 높이 159와 같다', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          AppEmptyState(
            title: '아직 미션이 없어요',
            description: '새로운 미션이 생기면 알려드릴게요.',
            actionLabel: '버튼',
            onAction: () {},
          ),
        ),
      );

      final state = tester.getRect(find.byType(AppEmptyState));
      final title = tester.getRect(find.text('아직 미션이 없어요'));
      final description = tester.getRect(find.text('새로운 미션이 생기면 알려드릴게요.'));
      final button = tester.getRect(find.byType(FilledButton));
      expect(title.top - state.top, 52);
      expect(description.top - title.bottom, 4);
      expect(button.top - description.bottom, 16);
      expect(state.height, 159);
    });

    test('actionLabel과 onAction 중 하나만 주면 assert로 막는다', () {
      expect(
        () => AppEmptyState(title: '제목', actionLabel: '버튼'),
        throwsAssertionError,
      );
    });
  });
}
