import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/components/menu_item/app_menu_item.dart';
import 'package:toonipet_client_fe/core/media/photo_picker.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/theme/app_colors.dart';
import 'package:toonipet_client_fe/core/theme/app_spacing.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_submission.dart';
import 'package:toonipet_client_fe/features/mission/presentation/upload/mission_upload_page.dart';
import 'package:toonipet_client_fe/features/mission/presentation/upload/widgets/photo_source_sheet.dart';
import 'package:toonipet_client_fe/features/mission/presentation/upload/widgets/upload_box.dart';

/// 고르면 [path]를 돌려주고, [fails]면 예외를 던진다.
class _StubPhotoPicker implements PhotoPicker {
  _StubPhotoPicker({this.path = defaultPath, this.fails = false});

  static const defaultPath = '/photos/walk.jpg';
  final String path;
  final bool fails;

  @override
  Future<String?> pick(PhotoSource source) async {
    if (fails) throw Exception('permission denied');
    return path;
  }
}

/// [complete]를 부르기 전까지 고르는 중(카메라·앨범 화면이 떠 있는 상태)으로 남는다.
class _PendingPhotoPicker extends _StubPhotoPicker {
  var _result = Completer<String?>();

  void complete(String? path) => _result.complete(path);

  /// 다음 고르기를 다시 대기 상태로 만든다.
  void restart() => _result = Completer<String?>();

  @override
  Future<String?> pick(PhotoSource source) => _result.future;
}

/// [failSubmit]·[failGiveUp]이면 제출·포기가 실패한다.
class _ResultMissionRepository extends FakeMissionRepository {
  _ResultMissionRepository({this.failSubmit = false, this.failGiveUp = false})
    : super(delay: Duration.zero);

  final bool failSubmit;
  final bool failGiveUp;
  var submitCount = 0;

  @override
  Future<MissionSubmission> submitMission(int missionId, String photoPath) {
    submitCount++;
    if (failSubmit) return Future.error(Exception('submit fails'));
    return super.submitMission(missionId, photoPath);
  }

  @override
  Future<void> giveUpMission(int missionId) {
    if (failGiveUp) return Future.error(Exception('give up fails'));
    return super.giveUpMission(missionId);
  }
}

/// 목록 → 업로드 순으로 쌓아 둔다. 제출 완료는 글자로 대신한다. (미션 1 = 진행 중)
Future<void> _pumpUpload(
  WidgetTester tester, {
  _ResultMissionRepository? repository,
  _StubPhotoPicker? picker,
  FakeViewPadding padding = const FakeViewPadding(top: 47, bottom: 34),
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = padding;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/mission/1/upload',
    routes: [
      GoRoute(
        path: '/mission',
        builder: (context, state) => const Scaffold(body: Text('미션 목록')),
        routes: [
          GoRoute(
            path: ':id/upload',
            builder: (context, state) => const MissionUploadPage(missionId: 1),
            routes: [
              GoRoute(
                path: 'done',
                builder: (context, state) =>
                    const Scaffold(body: Text('제출 완료 자리')),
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
          repository ?? _ResultMissionRepository(),
        ),
        photoPickerProvider.overrideWithValue(picker ?? _StubPhotoPicker()),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

bool _isSubmitEnabled(WidgetTester tester) =>
    tester
        .widget<AppSolidButton>(find.widgetWithText(AppSolidButton, '제출하기'))
        .onPressed !=
    null;

Future<void> _pickFromAlbum(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('인증 사진 추가'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('앨범에서 선택하기'));
  await tester.pumpAndSettle();
}

Future<void> _openGiveUpConfirm(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('더보기'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('미션 포기하기'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('처음에는 빈 업로드 칸이고 제출하기가 꺼져 있다', (tester) async {
    await _pumpUpload(tester);

    expect(find.text('사진을 업로드해주세요'), findsOneWidget);
    expect(tester.widget<UploadBox>(find.byType(UploadBox)).image, isNull);
    expect(_isSubmitEnabled(tester), isFalse);
  });

  testWidgets('칸을 누르면 사진 선택 시트가 뜨고, 취소하면 닫힌다', (tester) async {
    await _pumpUpload(tester);

    await tester.tap(find.bySemanticsLabel('인증 사진 추가'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoSourceSheet), findsOneWidget);

    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoSourceSheet), findsNothing);
  });

  testWidgets('앨범에서 고르면 사진이 들어가고 제출하기가 켜지며, 지우면 다시 꺼진다', (tester) async {
    await _pumpUpload(tester);

    await _pickFromAlbum(tester);
    expect(find.byType(PhotoSourceSheet), findsNothing);
    expect(
      tester.widget<UploadBox>(find.byType(UploadBox)).image,
      isA<FileImage>(),
    );
    expect(_isSubmitEnabled(tester), isTrue);

    await tester.tap(find.bySemanticsLabel('사진 지우기'));
    await tester.pumpAndSettle();
    expect(tester.widget<UploadBox>(find.byType(UploadBox)).image, isNull);
    expect(_isSubmitEnabled(tester), isFalse);
  });

  testWidgets('asset 주소로 고른 샘플 사진은 AssetImage로 표시한다', (tester) async {
    await _pumpUpload(
      tester,
      picker: _StubPhotoPicker(
        path: 'asset:///assets/images/mission_sample.jpg',
      ),
    );

    await _pickFromAlbum(tester);

    expect(
      tester.widget<UploadBox>(find.byType(UploadBox)).image,
      isA<AssetImage>(),
    );
  });

  testWidgets('사진을 가져오지 못하면 안내 모달을 띄운다', (tester) async {
    await _pumpUpload(tester, picker: _StubPhotoPicker(fails: true));

    await _pickFromAlbum(tester);

    expect(find.text('사진을 가져오지 못했어요'), findsOneWidget);
  });

  testWidgets('제출하면 제출 완료로 이동한다', (tester) async {
    await _pumpUpload(tester);
    await _pickFromAlbum(tester);

    await tester.tap(find.text('제출하기'));
    await tester.pumpAndSettle();

    expect(find.text('제출 완료 자리'), findsOneWidget);
  });

  testWidgets('제출이 실패하면 안내 모달을 띄우고 업로드에 머문다', (tester) async {
    await _pumpUpload(
      tester,
      repository: _ResultMissionRepository(failSubmit: true),
    );
    await _pickFromAlbum(tester);

    await tester.tap(find.text('제출하기'));
    await tester.pumpAndSettle();

    expect(find.text('사진을 제출하지 못했어요'), findsOneWidget);
    expect(find.text('제출 완료 자리'), findsNothing);
  });

  group('미션 포기', () {
    testWidgets('더보기 → 미션 포기하기 → 포기하기면 목록으로 간다', (tester) async {
      await _pumpUpload(tester);

      await _openGiveUpConfirm(tester);
      expect(find.text('미션을 포기할까요?'), findsOneWidget);
      await tester.tap(find.text('포기하기'));
      await tester.pumpAndSettle();

      expect(find.text('미션 목록'), findsOneWidget);
    });

    testWidgets('계속하기를 누르면 업로드에 머문다', (tester) async {
      await _pumpUpload(tester);

      await _openGiveUpConfirm(tester);
      await tester.tap(find.text('계속하기'));
      await tester.pumpAndSettle();

      expect(find.text('사진을 업로드해주세요'), findsOneWidget);
    });

    testWidgets('메뉴는 헤더 아래 오른쪽에 폭 160, 모서리 12, 그림자 6%·blur 8로 뜬다', (
      tester,
    ) async {
      await _pumpUpload(tester);
      await tester.tap(find.bySemanticsLabel('더보기'));
      await tester.pumpAndSettle();

      final menu = find.ancestor(
        of: find.byType(AppMenuItem),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).boxShadow != null,
        ),
      );
      final decoration =
          tester.widget<DecoratedBox>(menu).decoration as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(AppRadius.r6));
      expect(decoration.boxShadow!.single.color, AppColors.shadowMenu);
      expect(decoration.boxShadow!.single.blurRadius, 8);

      // Figma 실측: 폭 160, 화면 오른쪽에서 16, 위에서 88 (상태바 47 + 헤더 48 - 8 겹침 + 1 반올림 오차 허용)
      final rect = tester.getRect(menu);
      expect(rect.width, 160);
      expect(rect.right, 390 - 16);
      expect(rect.top, closeTo(88, 1));
    });

    testWidgets('동작 줄이기 설정이면 메뉴가 움직임·페이드 없이 바로 보인다', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _pumpUpload(tester);

      await tester.tap(find.bySemanticsLabel('더보기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));

      final menuItem = find.byType(AppMenuItem);
      expect(
        find.ancestor(of: menuItem, matching: find.byType(FadeTransition)),
        findsNothing,
      );
      expect(tester.getRect(menuItem).top, closeTo(88, 1));

      // 닫을 때도 딤까지 바로 사라진다.
      await tester.tapAt(const Offset(195, 600));
      await tester.pump();
      await tester.pump();
      expect(find.byType(AppMenuItem), findsNothing);
      expect(find.byType(ModalBarrier), findsOneWidget);
    });

    testWidgets('메뉴 바깥을 누르면 메뉴만 닫힌다', (tester) async {
      await _pumpUpload(tester);
      await tester.tap(find.bySemanticsLabel('더보기'));
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(195, 600));
      await tester.pumpAndSettle();

      expect(find.text('미션 포기하기'), findsNothing);
      expect(find.text('미션을 포기할까요?'), findsNothing);
    });

    testWidgets('포기가 실패하면 안내 모달을 띄우고 업로드에 머문다', (tester) async {
      await _pumpUpload(
        tester,
        repository: _ResultMissionRepository(failGiveUp: true),
      );

      await _openGiveUpConfirm(tester);
      await tester.tap(find.text('포기하기'));
      await tester.pumpAndSettle();

      expect(find.text('미션을 포기하지 못했어요'), findsOneWidget);
      expect(find.text('미션 목록'), findsNothing);
    });
  });

  testWidgets('뒤로가기를 누르면 이전 화면으로 간다', (tester) async {
    await _pumpUpload(tester);

    await tester.tap(find.bySemanticsLabel('뒤로가기'));
    await tester.pumpAndSettle();

    expect(find.text('미션 목록'), findsOneWidget);
  });

  // 시트가 닫힌 뒤 카메라·앨범 화면이 뜨기 전까지는 업로드 화면이 그대로 눌린다.
  group('사진을 가져오는 중에는 다른 흐름을 시작하지 않는다', () {
    testWidgets('칸을 다시 눌러도 시트가 또 뜨지 않는다', (tester) async {
      final picker = _PendingPhotoPicker();
      await _pumpUpload(tester, picker: picker);
      await _pickFromAlbum(tester);

      await tester.tap(find.bySemanticsLabel('인증 사진 추가'));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoSourceSheet), findsNothing);

      picker.complete(null);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('인증 사진 추가'));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoSourceSheet), findsOneWidget);
    });

    testWidgets('사진을 다시 고르는 중에는 제출하기를 눌러도 제출하지 않는다', (tester) async {
      final repository = _ResultMissionRepository();
      final picker = _PendingPhotoPicker();
      await _pumpUpload(tester, repository: repository, picker: picker);
      picker.complete('/photos/walk.jpg');
      await _pickFromAlbum(tester);

      // 다시 선택 → 앨범: 카메라·앨범 화면이 뜨기 전 틈에 제출하기를 누른다.
      picker.restart();
      await tester.tap(find.bySemanticsLabel('사진 다시 선택'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('앨범에서 선택하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppSolidButton, '제출하기'));
      await tester.pumpAndSettle();

      expect(repository.submitCount, 0);
      expect(find.text('제출 완료 자리'), findsNothing);
      picker.complete(null);
      await tester.pumpAndSettle();
    });

    testWidgets('더보기를 눌러도 메뉴가 뜨지 않는다', (tester) async {
      final picker = _PendingPhotoPicker();
      await _pumpUpload(tester, picker: picker);
      await _pickFromAlbum(tester);

      await tester.tap(find.bySemanticsLabel('더보기'));
      await tester.pumpAndSettle();
      expect(find.text('미션 포기하기'), findsNothing);

      picker.complete(null);
      await tester.pumpAndSettle();
    });
  });

  testWidgets('시트를 닫으면 다시 열 수 있다', (tester) async {
    await _pumpUpload(tester);

    await tester.tap(find.bySemanticsLabel('인증 사진 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('인증 사진 추가'));
    await tester.pumpAndSettle();

    expect(find.byType(PhotoSourceSheet), findsOneWidget);
  });

  testWidgets('메뉴는 스크린 리더에 "더보기 메뉴" 화면으로 알린다', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpUpload(tester);

    await tester.tap(find.bySemanticsLabel('더보기'));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.bySemanticsLabel('더보기 메뉴')),
      isSemantics(label: '더보기 메뉴', scopesRoute: true, namesRoute: true),
    );
    semantics.dispose();
  });

  group('하단 제출하기 여백', () {
    testWidgets('하단 안전 영역(34)이 있으면 그 바로 위에 놓는다', (tester) async {
      await _pumpUpload(tester);

      expect(
        tester.getBottomLeft(find.widgetWithText(AppSolidButton, '제출하기')).dy,
        844 - 34,
      );
    });

    testWidgets('하단 안전 영역이 없으면(홈 버튼 기기) 바닥에서 16 띄운다', (tester) async {
      await _pumpUpload(
        tester,
        padding: const FakeViewPadding(top: 20, bottom: 0),
      );

      expect(
        tester.getBottomLeft(find.widgetWithText(AppSolidButton, '제출하기')).dy,
        844 - 16,
      );
    });
  });

  testWidgets('글자 최대(1.3배)에서도 넘치지 않는다', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue =
        AppTypography.maxTextScaleFactor;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _pumpUpload(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.bySemanticsLabel('인증 사진 추가'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
