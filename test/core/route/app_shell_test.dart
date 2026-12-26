import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/components/bottom_nav/app_bottom_nav.dart';
import 'package:toonipet_client_fe/core/media/photo_picker.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/route/app_router.dart';
import 'package:toonipet_client_fe/core/route/app_shell.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/home/data/fake_growth_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_pet_profile_repository.dart';
import 'package:toonipet_client_fe/features/home/data/fake_point_repository.dart';
import 'package:toonipet_client_fe/features/home/data/home_repository_provider.dart';
import 'package:toonipet_client_fe/features/home/domain/growth.dart';
import 'package:toonipet_client_fe/features/home/domain/growth_repository.dart';
import 'package:toonipet_client_fe/features/home/presentation/page/home_page.dart';
import 'package:toonipet_client_fe/features/home/presentation/widgets/pet_status_card.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_region_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/presentation/detail/mission_detail_page.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/mission_page.dart';
import 'package:toonipet_client_fe/features/mission/presentation/submitted/mission_submitted_page.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/mission_card.dart';
import 'package:toonipet_client_fe/main.dart';

/// 호출 횟수를 세는 성장 레포지토리. 탭을 오가도 홈을 다시 불러오지 않는지 확인한다.
class _CountingGrowthRepository implements GrowthRepository {
  int calls = 0;

  @override
  Future<Growth> fetchGrowth() {
    calls++;
    return const FakeGrowthRepository(delay: Duration.zero).fetchGrowth();
  }
}

/// 항상 샘플 사진 경로를 돌려주는 피커 (업로드 전체 흐름 확인용)
class _StubPhotoPicker implements PhotoPicker {
  const _StubPhotoPicker();

  @override
  Future<String?> pick(PhotoSource source) async => '/photos/walk.jpg';
}

Future<void> _pumpApp(
  WidgetTester tester, {
  GrowthRepository? growth,
  PhotoPicker? photoPicker,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      retry: appProviderRetry,
      overrides: [
        growthRepositoryProvider.overrideWithValue(
          growth ?? const FakeGrowthRepository(delay: Duration.zero),
        ),
        petProfileRepositoryProvider.overrideWithValue(
          const FakePetProfileRepository(delay: Duration.zero),
        ),
        pointRepositoryProvider.overrideWithValue(
          const FakePointRepository(delay: Duration.zero),
        ),
        missionRepositoryProvider.overrideWithValue(
          FakeMissionRepository(delay: Duration.zero),
        ),
        regionRepositoryProvider.overrideWithValue(
          const FakeRegionRepository(delay: Duration.zero),
        ),
        if (photoPicker != null)
          photoPickerProvider.overrideWithValue(photoPicker),
      ],
      child: const MyApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// 바텀내비의 탭 이름. 미션 화면 제목도 "미션"이라 바텀내비 안으로 한정한다.
Finder _navLabel(String label) => find.descendant(
  of: find.byType(AppBottomNav),
  matching: find.text(label),
);

AppBottomNav _bottomNav(WidgetTester tester) =>
    tester.widget<AppBottomNav>(find.byType(AppBottomNav));

void main() {
  testWidgets('앱을 열면 바텀내비와 함께 홈 탭이 선택되어 있다', (tester) async {
    await _pumpApp(tester);

    expect(find.byType(HomePage), findsOneWidget);
    expect(_bottomNav(tester).currentIndex, 0);
  });

  testWidgets('탭을 누르면 해당 탭 화면으로 바뀌고 선택 상태가 따라간다', (tester) async {
    await _pumpApp(tester);

    await tester.tap(_navLabel('미션'));
    await tester.pumpAndSettle();
    expect(_bottomNav(tester).currentIndex, 1);
    expect(find.byType(MissionPage), findsOneWidget);

    for (final (index, label) in [(2, '상점'), (3, '마이')]) {
      await tester.tap(_navLabel(label));
      await tester.pumpAndSettle();

      expect(_bottomNav(tester).currentIndex, index);
      expect(find.text('$label 화면 준비 중'), findsOneWidget);
    }
  });

  testWidgets('지금 탭을 다시 눌러도 같은 탭에 머물고 화면을 다시 불러오지 않는다', (tester) async {
    final growth = _CountingGrowthRepository();
    await _pumpApp(tester, growth: growth);

    await tester.tap(_navLabel('홈'));
    await tester.pumpAndSettle();

    expect(_bottomNav(tester).currentIndex, 0);
    expect(find.byType(HomePage), findsOneWidget);
    expect(growth.calls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('다른 탭에 갔다가 돌아와도 홈을 다시 불러오지 않는다', (tester) async {
    final growth = _CountingGrowthRepository();
    await _pumpApp(tester, growth: growth);
    expect(growth.calls, 1);

    await tester.tap(_navLabel('미션'));
    await tester.pumpAndSettle();
    // 조회 횟수만으로는 부족하다(데이터는 provider가 캐시). 다른 탭에 있는 동안 홈 화면 자체가 살아 있어야 한다.
    expect(find.byType(HomePage, skipOffstage: false), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
    await tester.tap(_navLabel('홈'));
    await tester.pumpAndSettle();

    expect(_bottomNav(tester).currentIndex, 0);
    expect(find.byType(HomePage), findsOneWidget);
    expect(growth.calls, 1);
    expect(find.byType(MissionPage, skipOffstage: false), findsOneWidget);
  });

  testWidgets('홈 상태 카드는 바텀내비 위 14에 놓여 바에 가리지 않는다', (tester) async {
    await _pumpApp(tester);

    final cardBottom = tester.getBottomLeft(find.byType(PetStatusCard)).dy;
    final navTop = tester.getTopLeft(find.byType(AppBottomNav)).dy;

    expect(navTop - cardBottom, moreOrLessEquals(14));
  });

  testWidgets('바텀내비가 붙은 상태로 작은 화면(375×667)·글자 최대(1.3배)에서도 넘치지 않는다', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue =
        AppTypography.maxTextScaleFactor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpApp(tester);
    tester.view.physicalSize = const Size(375, 667);
    tester.view.padding = const FakeViewPadding(top: 20, bottom: 0);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // 카드가 실제로 그려진 상태여야 넘침 검사가 의미 있다.
    expect(find.byType(PetStatusCard), findsOneWidget);
    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  testWidgets('상태바는 어느 탭에서나 투명 배경에 어두운 아이콘으로 전달된다', (tester) async {
    await _pumpApp(tester);
    // 위젯 값이 아니라 RenderView가 실제로 시스템에 넘긴 스타일을 확인한다.
    void expectDarkStatusBar(String reason) {
      final style = SystemChrome.latestStyle;
      expect(style?.statusBarColor, Colors.transparent, reason: reason);
      expect(
        style?.statusBarIconBrightness,
        Brightness.dark,
        reason: reason,
      );
      expect(style?.statusBarBrightness, Brightness.light, reason: reason);
    }

    expectDarkStatusBar('홈');
    await tester.tap(_navLabel('미션'));
    await tester.pumpAndSettle();
    expectDarkStatusBar('미션');
    await tester.tap(_navLabel('마이'));
    await tester.pumpAndSettle();
    expectDarkStatusBar('마이');
  });

  // 회귀: Android 15+ 3버튼 내비에 기본 반투명 회색 막이 깔려 바텀내비가 시스템 바에 붙어 보였다.
  testWidgets('시스템 내비게이션 바는 투명·회색 막 없음·어두운 아이콘으로 전달된다', (tester) async {
    await _pumpApp(tester);

    for (final label in ['홈', '미션']) {
      await tester.tap(_navLabel(label));
      await tester.pumpAndSettle();
      final style = SystemChrome.latestStyle;
      expect(
        style?.systemNavigationBarColor,
        Colors.transparent,
        reason: label,
      );
      expect(
        style?.systemNavigationBarContrastEnforced,
        isFalse,
        reason: label,
      );
      expect(
        style?.systemNavigationBarIconBrightness,
        Brightness.dark,
        reason: label,
      );
    }
  });

  testWidgets('앱 시작 시 시스템 바 아래까지 그리도록(edge-to-edge) 요청한다', (tester) async {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await AppTheme.applySystemUiMode();

    expect(
      calls.map((call) => (call.method, call.arguments)),
      contains((
        'SystemChrome.setEnabledSystemUIMode',
        'SystemUiMode.edgeToEdge',
      )),
    );
  });

  group('Android 뒤로가기', () {
    /// 앱 종료 요청(SystemNavigator.pop)을 기록한다. 실제 종료 대신 횟수만 센다.
    List<String> recordAppExit(WidgetTester tester) {
      final exits = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemNavigator.pop') exits.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      return exits;
    }

    testWidgets('홈이 아닌 탭에서 누르면 앱을 끄지 않고 홈 탭으로 간다', (tester) async {
      await _pumpApp(tester);
      final exits = recordAppExit(tester);

      await tester.tap(find.text('상점'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(_bottomNav(tester).currentIndex, 0);
      expect(find.byType(HomePage), findsOneWidget);
      expect(exits, isEmpty);
    });

    testWidgets('홈 탭에서 누르면 앱을 종료한다', (tester) async {
      await _pumpApp(tester);
      final exits = recordAppExit(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(exits, hasLength(1));
    });
  });

  group('overlayNavigatorOf', () {
    testWidgets('Shell이 더 큰 앱 안에 있어도 Shell을 감싸는 Navigator를 돌려준다', (
      tester,
    ) async {
      final innerKey = GlobalKey<NavigatorState>();
      late BuildContext tabContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Navigator(
            key: innerKey,
            onGenerateRoute: (_) => PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => AppShellScaffold(
                destinations: navDestinations,
                currentIndex: 0,
                onTap: (_) {},
                body: Builder(
                  builder: (context) {
                    tabContext = context;
                    return const SizedBox.expand();
                  },
                ),
              ),
            ),
          ),
        ),
      );

      expect(
        AppShellScaffold.overlayNavigatorOf(tabContext),
        same(innerKey.currentState),
      );
      expect(
        Navigator.of(tabContext, rootNavigator: true),
        isNot(same(innerKey.currentState)),
      );
    });

    testWidgets('Shell 밖에서는 최상위 Navigator를 돌려준다', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(
        AppShellScaffold.overlayNavigatorOf(context),
        same(Navigator.of(context, rootNavigator: true)),
      );
    });
  });

  group('미션 상세', () {
    testWidgets('카드를 누르면 바텀내비를 가린 상세가 오른쪽에서 들어오고, 뒤로가면 목록으로 돌아온다', (
      tester,
    ) async {
      await _pumpApp(tester);
      await tester.tap(_navLabel('미션'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(MissionCard).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      // Figma push-in: 300ms 동안 오른쪽에서 들어온다.
      final enteringLeft = tester.getTopLeft(find.byType(MissionDetailPage)).dx;
      expect(enteringLeft, greaterThan(0));
      expect(enteringLeft, lessThan(390));

      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(MissionDetailPage)).dx, 0);
      expect(find.text('산책하러 나가기'), findsWidgets);
      // 상세는 Shell 바깥에 떠서 바텀내비가 보이지 않는다.
      expect(
        tester.getRect(find.byType(MissionDetailPage)).bottom,
        844,
      );
      expect(find.byType(AppBottomNav).hitTestable(), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(MissionDetailPage), findsNothing);
      expect(find.byType(MissionPage), findsOneWidget);
      expect(_bottomNav(tester).currentIndex, 1);
    });

    testWidgets('상세에서 미션을 시작하고 목록으로 돌아오면 그 미션이 대기중이다', (tester) async {
      await _pumpApp(tester);
      await tester.tap(_navLabel('미션'));
      await tester.pumpAndSettle();

      // 수락 전인 "기본 훈련하기"
      await tester.tap(find.text('기본 훈련하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('미션 시작하기'));
      await tester.pumpAndSettle();
      expect(find.text('사진을 업로드해주세요'), findsOneWidget);

      // 사진 업로드 → 상세 → 목록
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      final card = tester.widget<MissionCard>(
        find.widgetWithText(MissionCard, '기본 훈련하기'),
      );
      expect(card.status, MissionCardStatus.waiting);
    });
  });

  group('미션 제출·포기 흐름', () {
    /// 미션 탭 → 수락 전("기본 훈련하기") 상세 → 시작하기 → 업로드 화면까지 진입한다.
    Future<void> openUploadForBasicTraining(WidgetTester tester) async {
      await _pumpApp(tester, photoPicker: const _StubPhotoPicker());
      await tester.tap(_navLabel('미션'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('기본 훈련하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('미션 시작하기'));
      await tester.pumpAndSettle();
      expect(find.text('사진을 업로드해주세요'), findsOneWidget);
    }

    Future<void> pickAndSubmitPhoto(WidgetTester tester) async {
      await tester.tap(find.bySemanticsLabel('인증 사진 추가'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('앨범에서 선택하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('제출하기'));
      await tester.pumpAndSettle();
    }

    testWidgets('사진을 제출하면 완료 화면으로 가고, 뒤로가면 목록에서 대기중을 유지한다', (tester) async {
      await openUploadForBasicTraining(tester);
      await pickAndSubmitPhoto(tester);

      expect(find.byType(MissionSubmittedPage), findsOneWidget);
      expect(find.text('미션을 제출했어요!'), findsOneWidget);
      expect(find.text('300'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(MissionPage), findsOneWidget);
      expect(_bottomNav(tester).currentIndex, 1);
      final card = tester.widget<MissionCard>(
        find.widgetWithText(MissionCard, '기본 훈련하기'),
      );
      // 검토 완료 전이므로 제출 후에도 목록에서는 계속 "대기중"이다.
      expect(card.status, MissionCardStatus.waiting);
    });

    testWidgets('제출 완료에서 홈으로 돌아가기를 누르면 홈 탭으로 이동한다', (tester) async {
      await openUploadForBasicTraining(tester);
      await pickAndSubmitPhoto(tester);

      await tester.tap(find.text('홈으로 돌아가기'));
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);
      expect(_bottomNav(tester).currentIndex, 0);
    });

    testWidgets('업로드 화면에서 미션을 포기하면 목록으로 돌아가고 수락 전 상태가 된다', (tester) async {
      await openUploadForBasicTraining(tester);

      await tester.tap(find.bySemanticsLabel('더보기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('미션 포기하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('포기하기'));
      await tester.pumpAndSettle();

      expect(find.byType(MissionPage), findsOneWidget);
      expect(_bottomNav(tester).currentIndex, 1);
      final card = tester.widget<MissionCard>(
        find.widgetWithText(MissionCard, '기본 훈련하기'),
      );
      expect(card.status, MissionCardStatus.available);
    });
  });

  testWidgets('숫자가 아닌 미션 ID 주소로 들어오면 오류 없이 미션 목록으로 보낸다', (tester) async {
    await _pumpApp(tester);

    GoRouter.of(tester.element(find.byType(AppBottomNav))).go('/mission/abc');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MissionDetailPage), findsNothing);
    expect(find.byType(MissionPage), findsOneWidget);
  });
}
