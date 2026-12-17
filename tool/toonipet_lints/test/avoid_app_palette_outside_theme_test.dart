import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';
import 'package:toonipet_lints/src/avoid_app_palette_outside_theme.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidAppPaletteOutsideThemeTest);
  });
}

@reflectiveTest
class AvoidAppPaletteOutsideThemeTest extends AnalysisRuleTest {
  static const _paletteImport =
      "import 'package:test/core/theme/app_palette.dart';";

  @override
  void setUp() {
    rule = AvoidAppPaletteOutsideTheme();
    super.setUp();
    newFile('$testPackageRootPath/lib/core/theme/app_palette.dart', '''
abstract final class AppPalette {
  static const gray100 = 0;
}

const paletteVersion = 1;
''');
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

  Future<void> test_lib_staticAccess() => _expectLints(
    'lib/home.dart',
    '''
$_paletteImport
const color = AppPalette.gray100;
''',
    ['AppPalette'],
  );

  Future<void> test_widgetbook() => _expectLints(
    'widgetbook/use_case.dart',
    '''
$_paletteImport
const color = AppPalette.gray100;
''',
    ['AppPalette'],
  );

  Future<void> test_typeAnnotation() => _expectLints(
    'lib/home.dart',
    '''
$_paletteImport
AppPalette? palette;
''',
    ['AppPalette'],
  );

  /// 문자열 보간은 실제 코드이므로 잡는다 (이전 Python 스크립트는 놓치던 경우).
  Future<void> test_stringInterpolation() => _expectLints(
    'lib/home.dart',
    '''
$_paletteImport
final label = 'color: \${AppPalette.gray100}';
''',
    ['AppPalette'],
  );

  Future<void> test_insideTheme_allowed() => _expectLints(
    'lib/core/theme/app_colors.dart',
    '''
$_paletteImport
const textPrimary = AppPalette.gray100;
''',
    [],
  );

  Future<void> test_testDirectory_notChecked() => _expectLints(
    'test/palette_test.dart',
    '''
$_paletteImport
const color = AppPalette.gray100;
''',
    [],
  );

  Future<void> test_commentAndString_notChecked() => _expectLints(
    'lib/home.dart',
    '''
$_paletteImport
/// [AppPalette] 대신 AppColors를 쓴다. // AppPalette.gray100
const note = 'AppPalette.gray100';
''',
    [],
  );

  /// 이름만 같은 다른 클래스는 잡지 않는다.
  Future<void> test_otherClassWithSameName_notChecked() => _expectLints(
    'lib/home.dart',
    '''
abstract final class AppPalette {
  static const gray100 = 0;
}
const color = AppPalette.gray100;
''',
    [],
  );

  Future<void> test_importPrefix() => _expectLints(
    'lib/home.dart',
    '''
import 'package:test/core/theme/app_palette.dart' as p;
const color = p.AppPalette.gray100;
''',
    ['AppPalette'],
  );

  /// hide로 숨기는 것은 사용이 아니므로 잡지 않는다.
  Future<void> test_hideCombinator_notChecked() => _expectLints(
    'lib/home.dart',
    '''
import 'package:test/core/theme/app_palette.dart' hide AppPalette;
const version = paletteVersion;
''',
    [],
  );
}
