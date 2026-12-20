import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toonipet_client_fe/core/components/badge/app_badge.dart';
import 'package:toonipet_client_fe/core/components/chip/app_chip.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_region_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_status.dart';
import 'package:toonipet_client_fe/features/mission/presentation/page/mission_page.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/mission_card.dart';

/// 호출 수를 세고, [failFirst]면 첫 호출만 실패하고, [isEmpty]면 빈 목록을 돌려주는 레포지토리
class _CountingMissionRepository implements MissionRepository {
  _CountingMissionRepository({this.failFirst = false, this.isEmpty = false});

  final bool failFirst;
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
    if (isEmpty) return const [];
    return const FakeMissionRepository(delay: Duration.zero).fetchMissions(
      type: type,
      status: status,
      regionCode: regionCode,
    );
  }
}

/// 항상 빈 목록을 돌려주는 레포지토리
class _EmptyMissionRepository implements MissionRepository {
  const _EmptyMissionRepository();

  @override
  Future<List<Mission>> fetchMissions({
    required MissionType type,
    MissionStatus? status,
    String? regionCode,
  }) async => const [];
}

Future<void> _pumpPage(
  WidgetTester tester, {
  MissionRepository missions = const FakeMissionRepository(
    delay: Duration.zero,
  ),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: appProviderRetry,
      overrides: [
        missionRepositoryProvider.overrideWithValue(missions),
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
  await tester.pumpAndSettle();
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
    expect(_cardTitles(tester), hasLength(5));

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

  group('빈 목록', () {
    testWidgets('활동 탭 · 전체: 활동 미션 안내 (버튼 없음)', (tester) async {
      await _pumpPage(tester, missions: const _EmptyMissionRepository());

      expect(find.text('아직 활동 미션이 없어요'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('장소 탭 · 전체: 지역 안내와 다른 지역 보기', (tester) async {
      await _pumpPage(tester, missions: const _EmptyMissionRepository());
      await tester.tap(find.text('장소 미션'));
      await tester.pumpAndSettle();

      expect(find.text('이 지역에는 아직 장소 미션이 없어요'), findsOneWidget);
      expect(find.text('다른 지역 보기'), findsOneWidget);
    });

    testWidgets('대기중 칩: 전체 미션 보기를 누르면 전체 칩으로 돌아간다', (tester) async {
      await _pumpPage(tester, missions: const _EmptyMissionRepository());
      await tester.tap(_chip('대기중'));
      await tester.pumpAndSettle();
      expect(find.text('대기중인 미션이 없어요'), findsOneWidget);

      await tester.tap(find.text('전체 미션 보기'));
      await tester.pumpAndSettle();
      expect(find.text('아직 활동 미션이 없어요'), findsOneWidget);
    });

    testWidgets('완료 칩: 미션 하러 가기를 누르면 전체 칩으로 돌아간다', (tester) async {
      await _pumpPage(tester, missions: const _EmptyMissionRepository());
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
            const FakeMissionRepository(delay: Duration(seconds: 1)),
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

  testWidgets('글자 2배에서도 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _pumpPage(tester);
    expect(tester.takeException(), isNull);
  });
}
