import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/components/header/app_header.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/route/app_routes.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/home/data/fake_growth_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_point_repository.dart';
import 'package:toonipet_client_fe/features/home/data/home_repository_provider.dart';
import 'package:toonipet_client_fe/features/home/domain/growth.dart';
import 'package:toonipet_client_fe/features/home/domain/growth_repository.dart';
import 'package:toonipet_client_fe/features/home/domain/point_repository.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/avatar_image.dart';
import 'package:toonipet_client_fe/features/mission/presentation/submitted/mission_submitted_page.dart';

/// 응답을 끝내 주지 않는 성장 레포지토리 (로딩 상태 확인용. 타이머를 남기지 않는다)
class _PendingGrowthRepository implements GrowthRepository {
  final _response = Completer<Growth>();

  @override
  Future<Growth> fetchGrowth() => _response.future;
}

/// 응답을 끝내 주지 않는 포인트 레포지토리 (로딩 상태 확인용. 타이머를 남기지 않는다)
class _PendingPointRepository implements PointRepository {
  final _response = Completer<int>();

  @override
  Future<int> fetchPoint() => _response.future;
}

/// 업로드 화면 위에 제출 완료 화면을 쌓아 둔 상태로 시작한다 (뒤로가기·홈 이동 확인용).
Future<void> _pumpSubmitted(
  WidgetTester tester, {
  GrowthRepository growth = const FakeGrowthRepository(delay: Duration.zero),
  PointRepository point = const FakePointRepository(delay: Duration.zero),
  Size size = const Size(390, 844),
  FakeViewPadding padding = const FakeViewPadding(top: 47, bottom: 34),
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = padding;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: AppRoutes.missionSubmitted(1),
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const Scaffold(body: Text('홈 화면')),
      ),
      GoRoute(
        path: AppRoutes.mission,
        builder: (context, state) => const Scaffold(body: Text('미션 목록')),
        routes: [
          GoRoute(
            path: ':id/upload',
            builder: (context, state) => const Scaffold(body: Text('업로드 화면')),
            routes: [
              GoRoute(
                path: 'done',
                builder: (context, state) => const MissionSubmittedPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      retry: appProviderRetry,
      overrides: [
        growthRepositoryProvider.overrideWithValue(growth),
        pointRepositoryProvider.overrideWithValue(point),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

void main() {
  testWidgets('완료 문구·아바타·보유 뼈다귀를 보여 준다', (tester) async {
    await _pumpSubmitted(tester);

    expect(find.text('미션을 제출했어요!'), findsOneWidget);
    expect(find.text('미션 검토가 완료되면 뼈다귀가 적립돼요.'), findsOneWidget);
    expect(find.byType(AvatarImage), findsOneWidget);
    expect(find.text('내 뼈다귀'), findsOneWidget);
    // 보유 뼈다귀는 보상 뱃지와 같은 모양(뼈다귀 아이콘 + 브랜드 채움)이다.
    final badge = tester.widget<AppBadge>(find.widgetWithText(AppBadge, '300'));
    expect(badge.color, AppBadgeColor.brand);
    expect(badge.leadingIcon, AppIcons.bone);
    expect(find.text('홈으로 돌아가기'), findsOneWidget);
  });

  testWidgets('아바타와 포인트가 로딩 중이면 오류 없이 숫자 자리를 비워 둔다', (tester) async {
    await _pumpSubmitted(
      tester,
      growth: _PendingGrowthRepository(),
      point: _PendingPointRepository(),
      settle: false,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('미션을 제출했어요!'), findsOneWidget);
    expect(find.text('내 뼈다귀'), findsOneWidget);
    expect(find.byType(AvatarImage), findsNothing);
    expect(find.text('300'), findsNothing);
  });

  testWidgets('아바타와 포인트 조회가 실패해도 오류 없이 완료 화면을 보여 준다', (tester) async {
    await _pumpSubmitted(
      tester,
      growth: const FakeGrowthRepository(
        shouldFail: true,
        delay: Duration.zero,
      ),
      point: const FakePointRepository(shouldFail: true, delay: Duration.zero),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('미션을 제출했어요!'), findsOneWidget);
    expect(find.text('내 뼈다귀'), findsOneWidget);
    expect(find.byType(AvatarImage), findsNothing);
    expect(find.text('300'), findsNothing);
  });

  testWidgets('홈으로 돌아가기를 누르면 홈으로 이동한다', (tester) async {
    await _pumpSubmitted(tester);

    await tester.tap(find.text('홈으로 돌아가기'));
    await tester.pumpAndSettle();

    expect(find.text('홈 화면'), findsOneWidget);
  });

  testWidgets('헤더 뒤로가기를 누르면 업로드가 아니라 미션 목록으로 이동한다', (tester) async {
    await _pumpSubmitted(tester);

    await tester.tap(find.bySemanticsLabel('뒤로가기'));
    await tester.pumpAndSettle();

    expect(find.text('미션 목록'), findsOneWidget);
    expect(find.text('업로드 화면'), findsNothing);
  });

  testWidgets('Android 뒤로가기를 눌러도 업로드가 아니라 미션 목록으로 이동한다', (tester) async {
    await _pumpSubmitted(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('미션 목록'), findsOneWidget);
    expect(find.text('업로드 화면'), findsNothing);
  });

  group('하단 홈으로 돌아가기 여백', () {
    testWidgets('하단 안전 영역(34)이 있으면 그 바로 위에 놓는다', (tester) async {
      await _pumpSubmitted(tester);

      expect(
        tester
            .getBottomLeft(find.widgetWithText(AppSolidButton, '홈으로 돌아가기'))
            .dy,
        844 - 34,
      );
    });

    testWidgets('하단 안전 영역이 없으면(홈 버튼 기기) 바닥에서 16 띄운다', (tester) async {
      await _pumpSubmitted(
        tester,
        padding: const FakeViewPadding(top: 20, bottom: 0),
      );

      expect(
        tester
            .getBottomLeft(find.widgetWithText(AppSolidButton, '홈으로 돌아가기'))
            .dy,
        844 - 16,
      );
    });
  });

  testWidgets('Figma 화면(390×844)에서는 헤더 아래 145, 카드 아래 153을 띄운다', (tester) async {
    await _pumpSubmitted(tester);

    final headerBottom = tester.getBottomLeft(find.byType(AppHeader)).dy;
    final titleTop = tester.getTopLeft(find.text('미션을 제출했어요!')).dy;
    final buttonTop = tester
        .getTopLeft(find.widgetWithText(AppSolidButton, '홈으로 돌아가기'))
        .dy;
    final cardBottom = tester
        .getBottomLeft(
          find
              .ancestor(
                of: find.text('내 뼈다귀'),
                matching: find.byType(Container),
              )
              .first,
        )
        .dy;
    // 버튼 영역 위 여백 12를 빼면 카드 → 버튼 영역까지가 153이다.
    expect(titleTop - headerBottom, moreOrLessEquals(145, epsilon: 0.5));
    expect(buttonTop - 12 - cardBottom, moreOrLessEquals(153, epsilon: 0.5));
  });

  testWidgets('스크롤이 생겨도 제목은 헤더에서, 카드는 하단 버튼에서 16 이상 떨어진다', (tester) async {
    // 글자 배율 지원 범위가 아니라 내용을 화면보다 길게 만들어 스크롤을 일으키려는 값이다.
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpSubmitted(
      tester,
      size: const Size(375, 667),
      padding: const FakeViewPadding(top: 20, bottom: 0),
    );

    final headerBottom = tester.getBottomLeft(find.byType(AppHeader)).dy;
    final titleTop = tester.getTopLeft(find.text('미션을 제출했어요!')).dy;
    expect(titleTop - headerBottom, greaterThanOrEqualTo(16));

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();
    final cardBottom = tester
        .getBottomLeft(
          find
              .ancestor(
                of: find.text('내 뼈다귀'),
                matching: find.byType(Container),
              )
              .first,
        )
        .dy;
    final buttonAreaTop =
        tester.getTopLeft(find.widgetWithText(AppSolidButton, '홈으로 돌아가기')).dy -
        12;
    expect(buttonAreaTop - cardBottom, greaterThanOrEqualTo(16));
  });

  testWidgets('작은 화면(375×667)·글자 최대(1.3배)에서도 넘치지 않는다', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue =
        AppTypography.maxTextScaleFactor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _pumpSubmitted(
      tester,
      size: const Size(375, 667),
      padding: const FakeViewPadding(top: 20, bottom: 0),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('미션을 제출했어요!'), findsOneWidget);
    expect(find.text('홈으로 돌아가기'), findsOneWidget);
  });
}
