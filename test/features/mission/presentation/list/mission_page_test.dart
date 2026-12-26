import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/components/chip/app_chip.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/theme/app_motion.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_region_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/domain/region.dart';
import 'package:toonipet_client_fe/features/mission/domain/region_repository.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/mission_page.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/mission_card.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/region_select_button.dart';
import 'package:toonipet_client_fe/features/mission/presentation/list/widgets/region_select_panel.dart';

/// 호출 수를 세고, [failFirst]면 첫 호출만 실패하고, [isEmpty]면 빈 목록을 돌려주는 레포지토리
class _CountingMissionRepository extends FakeMissionRepository {
  _CountingMissionRepository({
    this.failFirst = false,
    this.failAfterFirst = false,
    this.isEmpty = false,
  }) : super(delay: Duration.zero);

  final bool failFirst;

  /// 첫 호출만 성공하고 그 뒤로는 실패한다 (새로고침 실패 확인용).
  final bool failAfterFirst;
  final bool isEmpty;
  int calls = 0;

  @override
  Future<List<Mission>> fetchMissions({
    required MissionType type,
    MissionStatus? status,
    String? regionCode,
  }) async {
    calls++;
    if (failFirst && calls == 1) throw Exception('first call fails');
    if (failAfterFirst && calls > 1) throw Exception('refresh fails');
    if (isEmpty) return const [];
    return super.fetchMissions(
      type: type,
      status: status,
      regionCode: regionCode,
    );
  }
}

/// 항상 빈 목록을 돌려주는 레포지토리
class _EmptyMissionRepository extends FakeMissionRepository {
  _EmptyMissionRepository() : super(delay: Duration.zero);

  @override
  Future<List<Mission>> fetchMissions({
    required MissionType type,
    MissionStatus? status,
    String? regionCode,
  }) async => const [];
}

Future<void> _pumpPage(
  WidgetTester tester, {
  MissionRepository? missions,
  RegionRepository regions = const FakeRegionRepository(delay: Duration.zero),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: appProviderRetry,
      overrides: [
        missionRepositoryProvider.overrideWithValue(
          missions ?? FakeMissionRepository(delay: Duration.zero),
        ),
        regionRepositoryProvider.overrideWithValue(regions),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: MissionPage()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// 응답을 끝내 주지 않는 지역 레포지토리 (로딩 상태 확인용. 타이머를 남기지 않는다)
class _PendingRegionRepository implements RegionRepository {
  final _response = Completer<List<Region>>();

  @override
  Future<List<Region>> fetchRegions() => _response.future;
}

/// 첫 호출만 실패하는 지역 레포지토리 (지역 패널의 다시 시도 확인용)
class _FlakyRegionRepository implements RegionRepository {
  int calls = 0;

  @override
  Future<List<Region>> fetchRegions() async {
    calls++;
    if (calls == 1) throw Exception('first call fails');
    return FakeRegionRepository.regions;
  }
}

/// 카드 뱃지에도 같은 글자(대기중·완료)가 있어 칩으로 한정한다.
Finder _chip(String label) => find.widgetWithText(AppChip, label);

List<String> _cardTitles(WidgetTester tester) => [
  for (final card in tester.widgetList<MissionCard>(find.byType(MissionCard)))
    card.title,
];

void main() {
  testWidgets('처음에는 활동 미션 전체를 카드로 보여 준다', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpPage(tester);

    expect(find.text('미션'), findsOneWidget);
    expect(find.text('지역 선택'), findsOneWidget);
    expect(_cardTitles(tester), [
      '산책하러 나가기',
      '기본 훈련하기',
      '온라인 매장 구매하기',
      '간식 만들어주기',
    ]);
  });

  testWidgets('카드에 요약·보상과 상태(진행 중 → 대기중)를 넘긴다', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpPage(tester);

    final cards = tester
        .widgetList<MissionCard>(find.byType(MissionCard))
        .toList();
    expect(cards.first.summary, '간단하게 산책하러 가볼까요?');
    // 카드를 누르면 상세로 간다 (이동 자체는 app_shell_test에서 앱 라우터로 확인).
    expect(cards.every((card) => card.onTap != null), isTrue);
    expect(cards.first.rewardPoint, 160);
    expect(cards.map((card) => card.status), [
      MissionCardStatus.waiting,
      MissionCardStatus.available,
      MissionCardStatus.completed,
      MissionCardStatus.completed,
    ]);
  });

  test('도메인 상태를 카드 상태로 바꾼다', () {
    expect(cardStatusOf(MissionStatus.available), MissionCardStatus.available);
    expect(cardStatusOf(MissionStatus.inProgress), MissionCardStatus.waiting);
    expect(cardStatusOf(MissionStatus.completed), MissionCardStatus.completed);
  });

  testWidgets('장소 탭과 완료 칩을 누르면 그 조건의 목록으로 바뀐다', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpPage(tester);

    await tester.tap(find.text('장소 미션'));
    await tester.pumpAndSettle();
    expect(_cardTitles(tester), hasLength(8));

    await tester.tap(_chip('완료'));
    await tester.pumpAndSettle();
    expect(_cardTitles(tester), ['펫 미용실 방문하기', '반려견 놀이터 가기']);
    expect(
      find.descendant(
        of: find.byType(MissionCard),
        matching: find.widgetWithText(AppBadge, '완료'),
      ),
      findsNWidgets(2),
    );
  });

  group('목록 전환 모션 (Figma Content Switch)', () {
    testWidgets('칩을 바꾸면 이전 목록이 120ms 동안 사라지며 새 목록과 겹친다', (tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpPage(tester);
      expect(
        tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
        AppMotion.contentSwitch,
      );

      await tester.tap(_chip('완료'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      // 전환 중에는 사라지는 이전 목록(대기중 미션)이 아직 남아 있고, 터치는 받지 않는다.
      expect(find.text('산책하러 나가기'), findsOneWidget);
      expect(
        find.ancestor(
          of: find.text('산책하러 나가기'),
          matching: find.byWidgetPredicate(
            (widget) => widget is IgnorePointer && widget.ignoring,
          ),
        ),
        findsOneWidget,
      );

      await tester.pumpAndSettle();
      expect(find.text('산책하러 나가기'), findsNothing);
      expect(_cardTitles(tester), ['온라인 매장 구매하기', '간식 만들어주기']);
    });

    // 회귀: 조건을 전환 키로 쓰면 A→B→A를 120ms 안에 바꿀 때 사라지는 A와 새 A가 같은 키로 겹쳐 오류가 났다.
    testWidgets('칩을 빠르게 오가도 키 중복 오류 없이 마지막 조건의 목록을 보여 준다', (tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpPage(tester);

      for (final label in ['완료', '전체', '완료', '전체', '대기중', '완료']) {
        await tester.tap(_chip(label));
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(_cardTitles(tester), ['온라인 매장 구매하기', '간식 만들어주기']);
    });

    testWidgets('같은 조건을 새로고침할 때는 전환하지 않는다', (tester) async {
      await _pumpPage(tester);
      final before = tester.element(find.byType(RefreshIndicator));

      await tester.fling(
        find.byType(MissionCard).first,
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(tester.element(find.byType(RefreshIndicator)), same(before));
    });

    testWidgets('동작 줄이기가 켜져 있으면 바로 바꾼다', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _pumpPage(tester);

      expect(
        tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
        Duration.zero,
      );
    });
  });

  group('빈 목록', () {
    testWidgets('활동 탭 · 전체: 활동 미션 안내 (버튼 없음)', (tester) async {
      await _pumpPage(tester, missions: _EmptyMissionRepository());

      expect(find.text('아직 활동 미션이 없어요'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('장소 탭 · 전체: 지역 안내와 다른 지역 보기', (tester) async {
      await _pumpPage(tester, missions: _EmptyMissionRepository());
      await tester.tap(find.text('장소 미션'));
      await tester.pumpAndSettle();

      expect(find.text('이 지역에는 아직 장소 미션이 없어요'), findsOneWidget);
      expect(find.text('다른 지역 보기'), findsOneWidget);
    });

    testWidgets('대기중 칩: 전체 미션 보기를 누르면 전체 칩으로 돌아간다', (tester) async {
      await _pumpPage(tester, missions: _EmptyMissionRepository());
      await tester.tap(_chip('대기중'));
      await tester.pumpAndSettle();
      expect(find.text('대기중인 미션이 없어요'), findsOneWidget);

      await tester.tap(find.text('전체 미션 보기'));
      await tester.pumpAndSettle();
      expect(find.text('아직 활동 미션이 없어요'), findsOneWidget);
    });

    testWidgets('완료 칩: 미션 하러 가기를 누르면 전체 칩으로 돌아간다', (tester) async {
      await _pumpPage(tester, missions: _EmptyMissionRepository());
      await tester.tap(_chip('완료'));
      await tester.pumpAndSettle();
      expect(find.text('아직 완료한 미션이 없어요'), findsOneWidget);

      await tester.tap(find.text('미션 하러 가기'));
      await tester.pumpAndSettle();
      expect(find.text('아직 활동 미션이 없어요'), findsOneWidget);
    });
  });

  testWidgets('조회 중에는 로딩 표시를 보여 준다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: appProviderRetry,
        overrides: [
          missionRepositoryProvider.overrideWithValue(
            FakeMissionRepository(delay: const Duration(seconds: 1)),
          ),
          regionRepositoryProvider.overrideWithValue(
            const FakeRegionRepository(delay: Duration.zero),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: MissionPage()),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(MissionCard), findsWidgets);
  });

  testWidgets('조회가 실패하면 다시 시도로 다시 불러온다', (tester) async {
    final repository = _CountingMissionRepository(failFirst: true);
    await _pumpPage(tester, missions: repository);
    expect(find.text('미션을 불러오지 못했어요'), findsOneWidget);

    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
    expect(find.byType(MissionCard), findsWidgets);
  });

  testWidgets('목록을 당기면 다시 불러온다', (tester) async {
    final repository = _CountingMissionRepository();
    await _pumpPage(tester, missions: repository);
    expect(repository.calls, 1);

    await tester.fling(
      find.byType(MissionCard).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
  });

  testWidgets('새로고침이 실패해도 이전 목록을 그대로 보여 준다', (tester) async {
    final repository = _CountingMissionRepository(failAfterFirst: true);
    await _pumpPage(tester, missions: repository);

    await tester.fling(
      find.byType(MissionCard).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
    expect(find.text('미션을 불러오지 못했어요'), findsNothing);
    expect(find.byType(MissionCard), findsWidgets);
  });

  testWidgets('빈 목록도 당기면 다시 불러온다', (tester) async {
    final repository = _CountingMissionRepository(isEmpty: true);
    await _pumpPage(tester, missions: repository);
    expect(find.text('아직 활동 미션이 없어요'), findsOneWidget);

    await tester.fling(
      find.text('아직 활동 미션이 없어요'),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
  });

  group('지역 선택 패널', () {
    RegionSelectButton regionButton(WidgetTester tester) =>
        tester.widget<RegionSelectButton>(find.byType(RegionSelectButton));

    Future<void> openPanel(WidgetTester tester) async {
      await tester.tap(find.byType(RegionSelectButton));
      await tester.pumpAndSettle();
    }

    testWidgets('지역 버튼을 누르면 패널이 열리고 버튼이 열림 모양이 된다', (tester) async {
      await _pumpPage(tester);
      expect(regionButton(tester).isOpen, isFalse);

      await openPanel(tester);

      expect(find.byType(RegionSelectPanel), findsOneWidget);
      expect(regionButton(tester).isOpen, isTrue);
    });

    testWidgets('지역을 골라 적용하면 닫히고 헤더 문구와 장소 목록이 바뀐다', (tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpPage(tester);
      await tester.tap(find.text('장소 미션'));
      await tester.pumpAndSettle();

      await openPanel(tester);
      await tester.tap(find.text('인천'));
      await tester.pump();
      await tester.tap(find.text('연수구'));
      await tester.pump();
      await tester.tap(find.text('적용하기'));
      await tester.pumpAndSettle();

      expect(find.byType(RegionSelectPanel), findsNothing);
      expect(regionButton(tester).isOpen, isFalse);
      expect(regionButton(tester).label, '인천 연수구');
      expect(_cardTitles(tester), [
        '업장 이용하기',
        '애견카페 방문하기',
        '펫 미용실 방문하기',
        '펫 동반 식당 방문하기',
      ]);
    });

    testWidgets('적용하면 패널이 다 닫히기 전에 헤더 지역명이 바로 바뀐다', (tester) async {
      await _pumpPage(tester);
      await openPanel(tester);
      await tester.tap(find.text('종로구'));
      await tester.pump();

      await tester.tap(find.text('적용하기'));
      await tester.pump();

      expect(regionButton(tester).label, '서울 종로구');
      // 열림 표시는 닫힘 애니메이션이 끝난 뒤에 푼다 (그동안 다시 열리지 않게).
      expect(regionButton(tester).isOpen, isTrue);
      await tester.pumpAndSettle();
      expect(regionButton(tester).isOpen, isFalse);
    });

    testWidgets('긴 지역명도 글자 최대(1.3배)에서 말줄임 없이 헤더에 들어간다', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue =
          AppTypography.maxTextScaleFactor;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pumpPage(tester);
      await openPanel(tester);
      await tester.tap(find.text('경기'));
      await tester.pump();
      await tester.tap(find.text('성남시 분당구'));
      await tester.pump();
      await tester.tap(find.text('적용하기'));
      await tester.pumpAndSettle();

      final label = find.descendant(
        of: find.byType(RegionSelectButton),
        matching: find.text('경기 성남시 분당구'),
      );
      expect(
        tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
        isFalse,
      );
    });

    testWidgets('딤을 누르면 적용하지 않고 닫는다', (tester) async {
      await _pumpPage(tester);
      await openPanel(tester);
      await tester.tap(find.text('종로구'));
      await tester.pump();

      // 딤 중앙은 패널에 가려지므로 패널 아래 빈 곳(화면 맨 아래)을 누른다.
      final screen = tester.getSize(find.byType(MaterialApp));
      await tester.tapAt(Offset(screen.width / 2, screen.height - 4));
      await tester.pumpAndSettle();

      expect(find.byType(RegionSelectPanel), findsNothing);
      expect(regionButton(tester).label, '지역 선택');
    });

    testWidgets('헤더 지역 버튼을 다시 누르면 닫는다', (tester) async {
      await _pumpPage(tester);
      await openPanel(tester);

      await tester.tapAt(tester.getCenter(find.byType(RegionSelectButton)));
      await tester.pumpAndSettle();

      expect(find.byType(RegionSelectPanel), findsNothing);
      expect(regionButton(tester).isOpen, isFalse);
    });

    testWidgets('손잡이를 위로 길게 끌어도 패널만 닫히고 화면은 남는다', (tester) async {
      await _pumpPage(tester);
      await openPanel(tester);
      final handle = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.constraints ==
                const BoxConstraints.tightFor(width: 40, height: 4),
      );

      // 닫히는 거리(40)를 여러 번 넘도록 한 제스처로 160 끌어 올린다.
      final gesture = await tester.startGesture(tester.getCenter(handle));
      for (var i = 0; i < 8; i++) {
        await gesture.moveBy(const Offset(0, -20));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(RegionSelectPanel), findsNothing);
      expect(find.byType(MissionPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('닫히는 동안 지역 버튼을 다시 눌러도 패널이 겹쳐 열리지 않는다', (tester) async {
      await _pumpPage(tester);
      await openPanel(tester);
      final screen = tester.getSize(find.byType(MaterialApp));

      await tester.tapAt(Offset(screen.width / 2, screen.height - 4));
      await tester.pump(const Duration(milliseconds: 100));
      // 닫힘 애니메이션 중에는 패널이 입력을 아래로 흘려보내 지역 버튼에 닿는다.
      await tester.tap(find.byType(RegionSelectButton), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.byType(RegionSelectPanel), findsNothing);
      expect(regionButton(tester).isOpen, isFalse);
    });

    testWidgets('헤더 자리는 스크린 리더에 닫기 버튼으로 알린다', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpPage(tester);
      await openPanel(tester);

      // 딤·헤더 자리·손잡이가 모두 같은 닫기 동작이다.
      expect(find.bySemanticsLabel('지역 선택 닫기'), findsNWidgets(3));
      semantics.dispose();
    });

    testWidgets('지역 목록을 불러오는 중이면 패널에 로딩을 보여 준다', (tester) async {
      await _pumpPage(tester, regions: _PendingRegionRepository());
      await tester.tap(find.byType(RegionSelectButton));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(RegionSelectPanel), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('지역 목록을 못 불러오면 다시 시도로 다시 받아 패널을 보여 준다', (tester) async {
      final regions = _FlakyRegionRepository();
      await _pumpPage(tester, regions: regions);
      await openPanel(tester);
      expect(find.text('지역 목록을 불러오지 못했어요'), findsOneWidget);

      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();

      expect(regions.calls, 2);
      expect(find.byType(RegionSelectPanel), findsOneWidget);
    });

    testWidgets('작은 화면(375×667)·글자 최대(1.3배)에서 패널을 열어도 넘치지 않는다', (tester) async {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 20);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue =
          AppTypography.maxTextScaleFactor;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pumpPage(tester);

      await openPanel(tester);

      expect(find.byType(RegionSelectPanel), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('뒤로가기로 닫는다', (tester) async {
      await _pumpPage(tester);
      await openPanel(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(RegionSelectPanel), findsNothing);
    });

    testWidgets('장소 미션 빈 상태의 다른 지역 보기로도 연다', (tester) async {
      await _pumpPage(tester, missions: _EmptyMissionRepository());
      await tester.tap(find.text('장소 미션'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('다른 지역 보기'));
      await tester.pumpAndSettle();

      expect(find.byType(RegionSelectPanel), findsOneWidget);
    });
  });

  testWidgets('빈 상태·에러 화면은 바텀내비 높이만큼 아래를 띄워 버튼이 가리지 않는다', (tester) async {
    // Shell이 바텀내비를 붙이면 탭 화면의 하단 padding에 바 높이가 더해진다.
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: 120);
    addTearDown(tester.view.reset);

    Future<void> expectBottomPadding(MissionRepository missions) async {
      await _pumpPage(tester, missions: missions);
      final list = tester.widget<ListView>(find.byType(ListView).last);
      expect(list.padding?.resolve(TextDirection.ltr).bottom, 16 + 120);
    }

    await expectBottomPadding(_EmptyMissionRepository());
    await expectBottomPadding(
      FakeMissionRepository(shouldFail: true, delay: Duration.zero),
    );
  });

  testWidgets('글자 최대(1.3배)에서도 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue =
        AppTypography.maxTextScaleFactor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _pumpPage(tester);
    expect(tester.takeException(), isNull);
  });
}
