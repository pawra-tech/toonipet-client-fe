import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/header/app_header.dart';
import 'package:toonipet_client_fe/core/route/placeholder_page.dart';

// TODO(#29): 사진 업로드 화면이 생기면 이 파일과 라우트 연결을 교체하고 삭제
/// 미션 시작 뒤 이동하는 사진 업로드 자리. #29 전까지 "준비 중"만 보여 준다.
class MissionUploadPlaceholderPage extends StatelessWidget {
  const MissionUploadPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(
        title: '사진 업로드',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: const PlaceholderPage(title: '사진 업로드'),
    );
  }
}
