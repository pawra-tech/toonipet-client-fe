import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';
import 'package:toonipet_lints/src/avoid_material_icon.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidMaterialIconTest);
  });
}

@reflectiveTest
class AvoidMaterialIconTest extends AnalysisRuleTest {
  static const _materialImport = "import 'package:flutter/material.dart';";

  @override
  bool get addFlutterPackageDep => true;

  @override
  void setUp() {
    rule = AvoidMaterialIcon();
    super.setUp();
  }

  /// [path]에 [content]를 쓰고, [targets] 각각이 처음 나오는 위치에 진단이 있어야 한다.
  Future<void> _expectLints(
    String path,
    String content,
    List<String> targets,
  ) async {
    final file = newFile('$testPackageRootPath/$path', content);
    await assertDiagnosticsInFile(file.path, [
      for (final target in targets)
        lint(content.indexOf(target), target.length),
    ]);
  }

  Future<void> test_iconWithMaterialIcons() => _expectLints(
    'lib/home.dart',
    '''
$_materialImport
final icon = Icon(Icons.alarm);
''',
    ['Icon(Icons.alarm)'],
  );

  /// 트레일링 콤마로 여러 줄에 나뉘어도 잡는다.
  Future<void> test_multiline() => _expectLints(
    'lib/home.dart',
    '''
$_materialImport
const icon = Icon(
  Icons.alarm,
  size: 20,
);
''',
    ['Icon(\n  Icons.alarm,\n  size: 20,\n)'],
  );

  Future<void> test_widgetbook() => _expectLints(
    'widgetbook/use_case.dart',
    '''
$_materialImport
final icon = Icon(Icons.book);
''',
    ['Icon(Icons.book)'],
  );

  /// 머티리얼 아이콘이 아닌 IconData(AppIcon 내부 구현 등)는 잡지 않는다.
  Future<void> test_customIconData_allowed() => _expectLints(
    'lib/home.dart',
    '''
$_materialImport
final icon = Icon(IconData(0xe000));
''',
    [],
  );

  Future<void> test_testDirectory_notChecked() => _expectLints(
    'test/icon_test.dart',
    '''
$_materialImport
final icon = Icon(Icons.alarm);
''',
    [],
  );

  Future<void> test_commentAndString_notChecked() => _expectLints(
    'lib/home.dart',
    '''
$_materialImport
// Icon(Icons.alarm) 대신 AppIcon을 쓴다.
const note = 'Icon(Icons.alarm)';
final widget = Text(note);
''',
    [],
  );

  Future<void> test_importPrefix() => _expectLints(
    'lib/home.dart',
    '''
import 'package:flutter/material.dart' as m;
final icon = m.Icon(m.Icons.alarm);
''',
    ['m.Icon(m.Icons.alarm)'],
  );

  /// 다른 위젯 인자 안에 들어 있어도 잡는다.
  Future<void> test_nestedInWidget() => _expectLints(
    'lib/home.dart',
    '''
$_materialImport
Widget wrap(Widget child) => child;
final button = wrap(const Icon(Icons.alarm));
''',
    ['const Icon(Icons.alarm)'],
  );
}
