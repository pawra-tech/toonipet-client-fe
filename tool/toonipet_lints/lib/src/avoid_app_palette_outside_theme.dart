import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:toonipet_lints/src/design_system_scope.dart';

/// `lib/core/theme/` 밖에서 Primitive 색(`AppPalette`)을 직접 쓰지 못하게 한다.
/// 위젯은 의미가 붙은 Semantic 토큰(`AppColors`)만 써야 Figma 토큰 변경이 한곳에서 반영된다.
class AvoidAppPaletteOutsideTheme extends AnalysisRule {
  AvoidAppPaletteOutsideTheme()
    : super(name: code.lowerCaseName, description: code.problemMessage);

  static const code = LintCode(
    'avoid_app_palette_outside_theme',
    'AppPalette(Primitive 색)는 lib/core/theme/ 안에서만 쓸 수 있습니다.',
    correctionMessage: '의미에 맞는 AppColors 토큰을 사용하세요.',
  );

  static const _themeDir = 'lib/core/theme/';

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addSimpleIdentifier(this, visitor);
    registry.addNamedType(this, visitor);
  }

  static bool isAppPalette(Element? element) => isClassDeclaredIn(
    element,
    name: 'AppPalette',
    libraryPathSuffix: 'core/theme/app_palette.dart',
  );
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AnalysisRule rule;
  final RuleContext context;

  bool get _isCheckedFile {
    final path = packageRelativePath(context);
    return isDesignSystemScope(path) &&
        !path!.startsWith(AvoidAppPaletteOutsideTheme._themeDir);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (!AvoidAppPaletteOutsideTheme.isAppPalette(node.element)) return;
    // import의 show/hide 목록은 이름을 나열할 뿐 사용이 아니다 (hide는 오히려 사용을 막는다).
    if (node.parent is Combinator) return;
    if (isInComment(node) || !_isCheckedFile) return;
    rule.reportAtNode(node);
  }

  @override
  void visitNamedType(NamedType node) {
    if (!AvoidAppPaletteOutsideTheme.isAppPalette(node.element)) return;
    if (isInComment(node) || !_isCheckedFile) return;
    rule.reportAtToken(node.name);
  }
}
