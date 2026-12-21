import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:toonipet_client_fe/core/media/photo_picker.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/features/mission/data/fake_mission_repository.dart';
import 'package:toonipet_client_fe/features/mission/data/mission_repository_provider.dart';
import 'package:toonipet_client_fe/features/mission/domain/mission_submission.dart';
import 'package:toonipet_client_fe/features/mission/presentation/page/mission_upload_page.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/photo_source_sheet.dart';
import 'package:toonipet_client_fe/features/mission/presentation/widgets/upload_box.dart';

/// 고르면 [path]를 돌려주고, [fails]면 예외를 던진다.
class _StubPhotoPicker implements PhotoPicker {
  _StubPhotoPicker({this.fails = false});

  final bool fails;
  static const path = '/photos/walk.jpg';

  @override
  Future<String?> pick(PhotoSource source) async {
    if (fails) throw Exception('permission denied');
    return path;
  }
}

/// [failSubmit]·[failGiveUp]이면 제출·포기가 실패한다.
class _ResultMissionRepository extends FakeMissionRepository {
  _ResultMissionRepository({this.failSubmit = false, this.failGiveUp = false})
    : super(delay: Duration.zero);

  final bool failSubmit;
  final bool failGiveUp;

  @override
  Future<MissionSubmission> submitMission(int missionId, String photoPath) {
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
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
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
    expect(tester.widget<UploadBox>(find.byType(UploadBox)).image, isNotNull);
    expect(_isSubmitEnabled(tester), isTrue);

    await tester.tap(find.bySemanticsLabel('사진 지우기'));
    await tester.pumpAndSettle();
    expect(tester.widget<UploadBox>(find.byType(UploadBox)).image, isNull);
    expect(_isSubmitEnabled(tester), isFalse);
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

  testWidgets('글자 2배에서도 넘치지 않는다', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _pumpUpload(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.bySemanticsLabel('인증 사진 추가'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
