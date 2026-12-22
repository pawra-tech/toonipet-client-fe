import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/components/empty_state/app_empty_state.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/home/data/fake_growth_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_pet_profile_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_point_repository.dart';
import 'package:toonipet_client_fe/features/home/data/home_repository_provider.dart';
import 'package:toonipet_client_fe/features/home/domain/growth.dart';
import 'package:toonipet_client_fe/features/home/domain/growth_repository.dart';
import 'package:toonipet_client_fe/features/home/presentation/page/home_page.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/avatar_image.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/pet_status_card.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/point_chip.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/quick_menu_button.dart';

/// 호출 횟수를 세는 성장 레포지토리. 첫 호출만 실패시켜 "다시 시도"를 검증한다.
class _FlakyGrowthRepository implements GrowthRepository {
  int calls = 0;

  @override
  Future<Growth> fetchGrowth() async {
    calls++;
    if (calls == 1) throw Exception('first call fails');
    return const FakeGrowthRepository(delay: Duration.zero).fetchGrowth();
  }
}

Widget _app({
  GrowthRepository? growth,
  bool nameFails = false,
  bool pointFails = false,
  Duration delay = Duration.zero,
}) => ProviderScope(
  retry: appProviderRetry,
  overrides: [
    growthRepositoryProvider.overrideWithValue(
      growth ?? FakeGrowthRepository(delay: delay),
    ),
    petProfileRepositoryProvider.overrideWithValue(
      FakePetProfileRepository(shouldFail: nameFails, delay: delay),
    ),
    pointRepositoryProvider.overrideWithValue(
      FakePointRepository(shouldFail: pointFails, delay: delay),
    ),
  ],
  // 앱에서는 Shell의 Scaffold body로 들어가므로 바텀내비 없는 Scaffold로 감싼다.
  child: const MaterialApp(home: Scaffold(body: HomePage())),
);

void _useFigmaScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('응답 전에는 로딩 인디케이터를 보여 준다', (tester) async {
    await tester.pumpWidget(_app(delay: const Duration(seconds: 1)));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(PetStatusCard), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('응답이 오면 꾸미기·포인트·아바타·상태 카드를 그린다', (tester) async {
    _useFigmaScreen(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byType(QuickMenuButton), findsOneWidget);
    expect(tester.widget<PointChip>(find.byType(PointChip)).point, 300);
    expect(find.byType(AvatarImage), findsOneWidget);
    final card = tester.widget<PetStatusCard>(find.byType(PetStatusCard));
    expect(card.name, '냥냥이');
    expect(card.level, 7);
    expect(card.progress, 0.56);
  });

  testWidgets('390×844에서 윗줄은 상태바 아래 14, 카드는 아래 여백 위 14에 놓인다', (tester) async {
    _useFigmaScreen(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.byType(QuickMenuButton)),
      const Offset(16, 61),
    );
    final card = tester.getRect(find.byType(PetStatusCard));
    expect(card.left, 16);
    expect(card.right, 390 - 16);
    // 바텀내비가 없을 때는 하단 안전영역(34) 위 14
    expect(card.bottom, 844 - 34 - 14);
  });

  testWidgets('아바타 위·아래 간격이 Figma 비율 136 : 74를 유지한다', (tester) async {
    for (final height in [667.0, 844.0, 932.0]) {
      tester.view.physicalSize = Size(390, height);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      final topRow = tester.getRect(find.byType(QuickMenuButton));
      final avatarArea = tester.getRect(
        find
            .ancestor(
              of: find.byType(AvatarImage),
              matching: find.byType(Center),
            )
            .first,
      );
      final card = tester.getRect(find.byType(PetStatusCard));
      final above = avatarArea.top - topRow.bottom;
      final below = card.top - avatarArea.bottom;
      expect(
        above / below,
        moreOrLessEquals(136 / 74, epsilon: 0.05),
        reason: '$height',
      );
      expect(avatarArea.center.dx, 195, reason: '$height');
    }
  });

  testWidgets('포인트만 실패하면 칩만 숨기고 나머지는 정상으로 그린다', (tester) async {
    await tester.pumpWidget(_app(pointFails: true));
    await tester.pumpAndSettle();

    expect(find.byType(PointChip), findsNothing);
    expect(find.byType(PetStatusCard), findsOneWidget);
  });

  testWidgets('이름 조회가 실패하면 에러 안내를 보여 준다', (tester) async {
    await tester.pumpWidget(_app(nameFails: true));
    await tester.pumpAndSettle();

    expect(find.byType(AppEmptyState), findsOneWidget);
    expect(find.byType(PetStatusCard), findsNothing);
  });

  testWidgets('에러 화면에서 다시 시도하면 다시 불러와 카드를 그린다', (tester) async {
    final growth = _FlakyGrowthRepository();
    await tester.pumpWidget(_app(growth: growth));
    await tester.pumpAndSettle();
    expect(find.text('정보를 불러오지 못했어요'), findsOneWidget);

    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();

    expect(growth.calls, 2);
    expect(find.byType(PetStatusCard), findsOneWidget);
  });

  testWidgets('글자 최대(1.3배)에서도 작은 화면(375×667)과 기준 화면에서 넘치지 않는다', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue =
        AppTypography.maxTextScaleFactor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final size in [const Size(375, 667), const Size(390, 844)]) {
      for (final nameFails in [false, true]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 20, bottom: 0);
        addTearDown(tester.view.reset);

        // 반복마다 새 scope로 만들어 이전 상태가 남지 않게 한다.
        await tester.pumpWidget(
          KeyedSubtree(
            key: UniqueKey(),
            child: _app(nameFails: nameFails),
          ),
        );
        await tester.pumpAndSettle();

        final reason = '$size nameFails=$nameFails';
        expect(tester.takeException(), isNull, reason: reason);
        // 에러·데이터 화면이 실제로 그려졌는지 확인해야 overflow 검사가 의미 있다.
        expect(
          find.byType(nameFails ? AppEmptyState : PetStatusCard),
          findsOneWidget,
          reason: reason,
        );
      }
    }
  });
}
