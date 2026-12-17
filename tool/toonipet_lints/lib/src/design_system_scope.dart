import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';

/// 디자인 시스템 규칙을 적용하는 폴더 (패키지 루트 기준). 테스트 코드는 대상이 아니다.
const _scannedRoots = ['lib/', 'widgetbook/'];

/// 지금 분석 중인 파일의 패키지 루트 기준 경로 (`lib/...`). 패키지 밖이면 null.
String? packageRelativePath(RuleContext context) {
  final filePath = context.currentUnit?.file.path;
  final root = context.package?.root.path;
  if (filePath == null || root == null || !filePath.startsWith(root)) {
    return null;
  }
  return filePath
      .substring(root.length)
      .replaceAll(r'\', '/')
      .replaceFirst(RegExp('^/'), '');
}

/// 디자인 시스템 규칙 검사 대상 파일인지 (`lib/`, `widgetbook/`).
bool isDesignSystemScope(String? relativePath) =>
    relativePath != null && _scannedRoots.any(relativePath.startsWith);

/// 문서 주석(`/// [AppPalette]`) 안의 참조인지. 주석은 코드가 아니므로 검사하지 않는다.
bool isInComment(AstNode node) => node.thisOrAncestorOfType<Comment>() != null;

/// [element]가 [libraryPathSuffix]로 끝나는 라이브러리에 선언된 [name] 클래스인지.
/// 테스트에서는 패키지 이름이 달라지므로 패키지 이름이 아니라 라이브러리 경로 끝으로 비교한다.
bool isClassDeclaredIn(
  Element? element, {
  required String name,
  required String libraryPathSuffix,
}) {
  if (element is! InterfaceElement || element.name != name) return false;
  final uri = element.library.uri;
  return uri.path.endsWith(libraryPathSuffix);
}

/// [element]가 Flutter 패키지(`package:flutter/...`)에 선언된 [name] 클래스인지.
bool isFlutterClass(Element? element, String name) {
  if (element is! InterfaceElement || element.name != name) return false;
  final uri = element.library.uri;
  return uri.scheme == 'package' && uri.pathSegments.first == 'flutter';
}
