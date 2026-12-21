import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/core/riverpod/app_retry.dart';
import 'package:toonipet_client_fe/core/route/app_router.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 모든 화면을 세로 기준으로 설계하므로 세로로 고정한다.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Android 14 이하도 15+처럼 시스템 바 아래까지 그린다. 하단 여백은 SafeArea·바텀내비가 시스템 여백만큼 띄운다.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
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
      // AppBar가 없는 화면(Shell 탭 등)에도 상태바 스타일을 적용한다.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.systemUiOverlay,
        child: child!,
      ),
    );
  }
}
