import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:toonipet_lints/src/design_system_scope.dart';

/// Flutter 기본 머티리얼 아이콘(`Icon(Icons.*)`)을 쓰지 못하게 한다.
/// 아이콘은 Figma 아이콘 세트와 크기 토큰을 따르는 `AppIcon`만 쓴다.
class AvoidMaterialIcon extends AnalysisRule {
  AvoidMaterialIcon()
    : super(name: code.lowerCaseName, description: code.problemMessage);

  static const code = LintCode(
    'avoid_material_icon',
    'Flutter 기본 아이콘 Icon(Icons.*)은 쓸 수 없습니다.',
    correctionMessage: 'AppIcon(AppIcons.*, size: AppIconSize.*)을 사용하세요.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addInstanceCreationExpression(this, _Visitor(this, context));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AnalysisRule rule;
  final RuleContext context;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (!isFlutterClass(node.constructorName.type.element, 'Icon')) return;
    final iconArgument = node.argumentList.arguments
        .where((argument) => argument is! NamedArgument)
        .firstOrNull
        ?.argumentExpression;
    if (iconArgument == null || !_isMaterialIconsMember(iconArgument)) return;
    if (!isDesignSystemScope(packageRelativePath(context))) return;
    rule.reportAtNode(node);
  }

  /// `Icons.add`처럼 Flutter `Icons` 클래스의 멤버를 가리키는지.
  bool _isMaterialIconsMember(Expression expression) => switch (expression) {
    PrefixedIdentifier(:final prefix) => isFlutterClass(
      prefix.element,
      'Icons',
    ),
    PropertyAccess(target: final Identifier target) => isFlutterClass(
      target.element,
      'Icons',
    ),
    _ => false,
  };
}
