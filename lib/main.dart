import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toonipet_client_fe/core/theme/app_theme.dart';
import 'package:toonipet_client_fe/features/home/presentation/page/home_page.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '투니펫',
      theme: AppTheme.light,
      // TODO(#7): 라우터(go_router)·Shell 도입 시 바텀내비가 있는 Shell로 교체
      home: const HomePage(),
    );
  }
}
