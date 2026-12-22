import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/route/app_router.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/core/theme/app_typography.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 모든 화면을 세로 기준으로 설계하므로 세로로 고정한다.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await AppTheme.applySystemUiMode();
  runApp(const ProviderScope(retry: appProviderRetry, child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: '투니펫',
      theme: AppTheme.light,
      routerConfig: ref.watch(appRouterProvider),
      // 글자 배율 상한은 Navigator 바깥에 두어 최상위 모달·시트에도 걸린다.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: AppTypography.maxTextScaleFactor,
        // AppBar가 없는 화면(Shell 탭 등)에도 상태바 스타일을 적용한다.
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.systemUiOverlay,
          child: child!,
        ),
      ),
    );
  }
}
