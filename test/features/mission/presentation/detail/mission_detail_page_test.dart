import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/components/icon/app_icon.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_detail.dart';
import 'package:toonipet_client_fe/features/mission/presentation/detail/mission_detail_page.dart';

/// [failStart]면 시작이 실패하고, [failFirstDetail]이면 첫 상세 조회만 실패한다.
class _StartableMissionRepository extends FakeMissionRepository {
  _StartableMissionRepository({
    this.failStart = false,
    this.failFirstDetail = false,
    this.holdDetail = false,
  }) : super(delay: Duration.zero);

  final bool failStart;
  final bool failFirstDetail;

  /// 상세 응답을 끝내 주지 않는다 (로딩 상태 확인용. 타이머를 남기지 않는다)
  final bool holdDetail;
  int detailCalls = 0;

  @override
  Future<MissionDetail> fetchMissionDetail(int missionId) {
    detailCalls++;
    if (holdDetail) return Completer<MissionDetail>().future;
    if (failFirstDetail && detailCalls == 1) {
      return Future.error(Exception('first detail fails'));
    }
    return super.fetchMissionDetail(missionId);
  }

  @override
  Future<void> startMission(int missionId) {
    if (failStart) return Future.error(Exception('start fails'));
    return super.startMission(missionId);
  }
}

/// 목록 위에 상세를 띄운 상태로 시작한다 (뒤로가기 확인용). 시작 뒤 이동할 업로드 자리는 글자로 대신한다.
Future<void> _pumpDetail(
  WidgetTester tester, {
  int missionId = 2,
  _StartableMissionRepository? repository,
  bool settle = true,
  Size size = const Size(390, 844),
  double topInset = 47,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(top: topInset, bottom: 34);
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/mission/$missionId',
    routes: [
      GoRoute(
        path: '/mission',
        builder: (context, state) => const Scaffold(body: Text('미션 목록')),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) => MissionDetailPage(
              missionId: int.parse(state.pathParameters['id']!),
            ),
            routes: [
              GoRoute(
                path: 'upload',
                builder: (context, state) =>
                    const Scaffold(body: Text('사진 업로드 자리')),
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
        missionRepositoryProvider.overrideWithValue(
          repository ?? _StartableMissionRepository(),
        ),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

/// 뒤로가기 아이콘에 지정한 색 (null이면 기본 아이콘 색)
Color? _backIconColor(WidgetTester tester) => tester
    .widget<AppIcon>(
      find.descendant(
        of: find.bySemanticsLabel('뒤로가기'),
        matching: find.byType(AppIcon),
      ),
    )
    .color;

Finder _handle(String label) => find.bySemanticsLabel(label);

/// 사진 위에 덮인 딤 색 (사진과 같은 Stack 안의 ColoredBox)
Color _photoDim(WidgetTester tester) => tester
    .widget<ColoredBox>(
      find
          .descendant(
            of: find
                .ancestor(
                  of: find.byType(Image),
                  matching: find.byType(Stack),
                )
                .first,
            matching: find.byType(ColoredBox),
          )
          .last,
    )
    .color;

/// 시트 위 끝 = 손잡이 영역 위 끝
double _sheetTop(WidgetTester tester) => tester
    .getTopLeft(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            (widget.properties.label == '미션 설명 펼치기' ||
                widget.properties.label == '미션 설명 접기'),
      ),
    )
    .dy;

void main() {
  testWidgets('보상·제목·설명·미션 내용·달성 조건을 보여 준다', (tester) async {
    await _pumpDetail(tester);
    final (description, content, condition) = FakeMissionRepository.details[2]!;

    expect(find.text('+100'), findsOneWidget);
    expect(find.text('기본 훈련하기'), findsOneWidget);
    expect(find.text(description), findsOneWidget);
    expect(find.text('미션 내용'), findsOneWidget);
    expect(find.text(content), findsOneWidget);
    expect(find.text('달성 조건'), findsOneWidget);
    expect(find.text(condition), findsOneWidget);
  });

  testWidgets('미션 내용·달성 조건 라벨은 Caption-1 Medium이다', (tester) async {
    await _pumpDetail(tester);

    for (final label in ['미션 내용', '달성 조건']) {
      final style = tester.widget<Text>(find.text(label)).style!;
      expect(style.fontSize, AppTypography.caption1Medium.fontSize);
      expect(style.fontWeight, AppTypography.caption1Medium.fontWeight);
    }
  });

  testWidgets('처음에는 시트가 접혀 위 326에 있다', (tester) async {
    await _pumpDetail(tester);

    expect(_sheetTop(tester), MissionDetailPage.collapsedSheetTop);
  });

  testWidgets('수락 전 미션에만 미션 시작하기 버튼이 있다', (tester) async {
    await _pumpDetail(tester);
    expect(find.text('미션 시작하기'), findsOneWidget);
  });

  testWidgets('진행 중 미션에는 시작 버튼이 없다', (tester) async {
    await _pumpDetail(tester, missionId: 1);
    expect(find.text('미션 시작하기'), findsNothing);
  });

  testWidgets('미션을 시작하면 사진 업로드로 이동하고, 돌아오면 시작 버튼이 없다', (tester) async {
    await _pumpDetail(tester);

    await tester.tap(find.text('미션 시작하기'));
    await tester.pumpAndSettle();
    expect(find.text('사진 업로드 자리'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('기본 훈련하기'), findsOneWidget);
    expect(find.text('미션 시작하기'), findsNothing);
  });

  testWidgets('시작이 실패하면 안내 모달을 띄우고 상세에 머문다', (tester) async {
    await _pumpDetail(
      tester,
      repository: _StartableMissionRepository(failStart: true),
    );

    await tester.tap(find.text('미션 시작하기'));
    await tester.pumpAndSettle();

    expect(find.text('미션을 시작하지 못했어요'), findsOneWidget);
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.text('미션 시작하기'), findsOneWidget);
    expect(find.text('사진 업로드 자리'), findsNothing);
  });

  group('펼침 시트', () {
    testWidgets('손잡이를 누르면 위 100으로 펼치고, 다시 누르면 접는다', (tester) async {
      await _pumpDetail(tester);

      await tester.tap(_handle('미션 설명 펼치기'));
      await tester.pumpAndSettle();
      expect(_sheetTop(tester), MissionDetailPage.expandedSheetTop);

      await tester.tap(_handle('미션 설명 접기'));
      await tester.pumpAndSettle();
      expect(_sheetTop(tester), MissionDetailPage.collapsedSheetTop);
    });

    testWidgets('보이는 손잡이(위 20)보다 아래, 시트 위 40을 눌러도 펼친다', (tester) async {
      await _pumpDetail(tester);

      await tester.tapAt(
        const Offset(195, MissionDetailPage.collapsedSheetTop + 40),
      );
      await tester.pumpAndSettle();

      expect(_sheetTop(tester), MissionDetailPage.expandedSheetTop);
    });

    testWidgets('사진 위 딤은 접힘 overlay-dim-subtle, 펼침 overlay-scrim-heavy다', (
      tester,
    ) async {
      await _pumpDetail(tester);
      expect(_photoDim(tester), AppColors.overlayDimSubtle);

      await tester.tap(_handle('미션 설명 펼치기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 175));
      // 펼치는 도중에는 두 값 사이
      final midway = _photoDim(tester);
      expect(midway, isNot(AppColors.overlayDimSubtle));
      expect(midway, isNot(AppColors.overlayScrimHeavy));

      await tester.pumpAndSettle();
      expect(_photoDim(tester), AppColors.overlayScrimHeavy);
    });

    testWidgets('본문은 손잡이 띠(시트 위 20) 아래에서 스크롤해 손잡이에 겹치지 않는다', (tester) async {
      // 글자 배율 지원 범위가 아니라 본문을 시트보다 길게 만들어 스크롤을 일으키려는 값이다.
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pumpDetail(tester);
      final scroll = find.byType(SingleChildScrollView);

      expect(
        tester.getTopLeft(scroll).dy,
        MissionDetailPage.collapsedSheetTop + 20,
      );
      await tester.drag(scroll, const Offset(0, -300));
      await tester.pumpAndSettle();
      // 본문은 스크롤됐고(제목이 위로 올라감), 스크롤 영역은 그대로 손잡이 띠 아래에 있어 그 위는 잘려 보이지 않는다.
      expect(
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
        greaterThan(0),
      );
      expect(
        tester.getTopLeft(find.text('기본 훈련하기')).dy,
        lessThan(MissionDetailPage.collapsedSheetTop + 20),
      );
      expect(
        tester.getTopLeft(scroll).dy,
        MissionDetailPage.collapsedSheetTop + 20,
      );
    });

    testWidgets('펼치는 데 350ms가 걸린다', (tester) async {
      await _pumpDetail(tester);

      await tester.tap(_handle('미션 설명 펼치기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final midway = _sheetTop(tester);
      expect(midway, lessThan(MissionDetailPage.collapsedSheetTop));
      expect(midway, greaterThan(MissionDetailPage.expandedSheetTop));

      await tester.pump(const Duration(milliseconds: 150));
      expect(_sheetTop(tester), MissionDetailPage.expandedSheetTop);
    });

    testWidgets('위로 반 넘게 끌면 펼치고, 조금만 끌면 제자리로 돌아간다', (tester) async {
      await _pumpDetail(tester);

      await tester.timedDrag(
        _handle('미션 설명 펼치기'),
        const Offset(0, -40),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(_sheetTop(tester), MissionDetailPage.collapsedSheetTop);

      await tester.timedDrag(
        _handle('미션 설명 펼치기'),
        const Offset(0, -150),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(_sheetTop(tester), MissionDetailPage.expandedSheetTop);
    });

    testWidgets('빠르게 아래로 쓸면 조금만 끌어도 접는다', (tester) async {
      await _pumpDetail(tester);
      await tester.tap(_handle('미션 설명 펼치기'));
      await tester.pumpAndSettle();

      // 반(113)도 안 끌었지만 빠르게 쓸어 내렸다.
      await tester.fling(_handle('미션 설명 접기'), const Offset(0, 60), 1500);
      await tester.pumpAndSettle();

      expect(_sheetTop(tester), MissionDetailPage.collapsedSheetTop);
    });

    testWidgets('동작 줄이기가 켜져 있으면 바로 펼친다', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _pumpDetail(tester);

      await tester.tap(_handle('미션 설명 펼치기'));
      await tester.pump();
      await tester.pump();

      expect(_sheetTop(tester), MissionDetailPage.expandedSheetTop);
    });

    testWidgets('손잡이는 스크린 리더에 펼치기/접기 버튼으로 알린다', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpDetail(tester);

      expect(
        tester.getSemantics(_handle('미션 설명 펼치기')),
        matchesSemantics(
          label: '미션 설명 펼치기',
          isButton: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });
  });

  // 회귀: 아이콘이 AppHeader보다 8 위에 있어 사진 업로드로 넘어갈 때 튀고, 누르는 영역이 상태바를 침범했다.
  testWidgets('뒤로가기는 AppHeader와 같은 자리(상태바 아래 12, 왼쪽 16)이고 상태바를 침범하지 않는다', (
    tester,
  ) async {
    await _pumpDetail(tester);
    final back = find.bySemanticsLabel('뒤로가기');
    final icon = find.descendant(of: back, matching: find.byType(AppIcon));

    expect(tester.getTopLeft(icon), const Offset(16, 47 + 12));
    expect(tester.getTopLeft(back).dy, 47);
  });

  testWidgets('완료한 미션은 받은 보상("+N 획득")으로 보여 준다', (tester) async {
    await _pumpDetail(tester, missionId: 3);

    expect(find.text('+200 획득'), findsOneWidget);
  });

  testWidgets('시작 버튼이 없으면 본문 아래에 안전 영역만큼 더 띄운다', (tester) async {
    await _pumpDetail(tester, missionId: 1);
    final padding = tester
        .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
        .padding!
        .resolve(TextDirection.ltr);

    expect(padding.bottom, 16 + 34);
  });

  testWidgets('시작 버튼이 있으면 버튼이 안전 영역을 띄우므로 본문은 16만 띄운다', (tester) async {
    await _pumpDetail(tester);
    final padding = tester
        .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
        .padding!
        .resolve(TextDirection.ltr);

    expect(padding.bottom, 16);
  });

  testWidgets('상세를 불러오는 중에는 로딩과 어두운 뒤로가기를 보여 준다', (tester) async {
    await _pumpDetail(
      tester,
      repository: _StartableMissionRepository(holdDetail: true),
      settle: false,
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(_backIconColor(tester), isNull);
  });

  testWidgets('사진 위에서는 흰 뒤로가기, 에러 화면에서는 어두운 뒤로가기다', (tester) async {
    await _pumpDetail(tester);
    expect(_backIconColor(tester), AppColors.iconInversed);

    await tester.pumpWidget(const SizedBox());
    await _pumpDetail(
      tester,
      repository: _StartableMissionRepository(failFirstDetail: true),
    );
    expect(find.text('미션을 불러오지 못했어요'), findsOneWidget);
    expect(_backIconColor(tester), isNull);
  });

  testWidgets('작은 화면(375×667)·글자 최대(1.3배)에서 펼쳐도 넘치지 않는다', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue =
        AppTypography.maxTextScaleFactor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpDetail(tester, size: const Size(375, 667), topInset: 20);

    expect(tester.takeException(), isNull);
    await tester.tap(_handle('미션 설명 펼치기'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('뒤로가기를 누르면 목록으로 돌아간다', (tester) async {
    await _pumpDetail(tester);

    await tester.tap(find.bySemanticsLabel('뒤로가기'));
    await tester.pumpAndSettle();

    expect(find.text('미션 목록'), findsOneWidget);
  });

  testWidgets('상세를 못 불러오면 다시 시도로 다시 받는다', (tester) async {
    final repository = _StartableMissionRepository(failFirstDetail: true);
    await _pumpDetail(tester, repository: repository);
    expect(find.text('미션을 불러오지 못했어요'), findsOneWidget);

    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();

    expect(repository.detailCalls, 2);
    expect(find.text('기본 훈련하기'), findsOneWidget);
  });

  testWidgets('글자 최대(1.3배)에서도 넘치지 않는다', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue =
        AppTypography.maxTextScaleFactor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _pumpDetail(tester);
    expect(tester.takeException(), isNull);
  });
}
