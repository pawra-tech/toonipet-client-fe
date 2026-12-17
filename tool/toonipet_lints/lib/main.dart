import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:toonipet_lints/src/avoid_app_palette_outside_theme.dart';
import 'package:toonipet_lints/src/avoid_material_icon.dart';

/// 분석 서버가 불러오는 진입점. 앱 루트 `analysis_options.yaml`의 `plugins:`에서 path로 등록한다.
final plugin = _ToonipetLintsPlugin();

class _ToonipetLintsPlugin extends Plugin {
  @override
  String get name => 'toonipet_lints';

  @override
  void register(PluginRegistry registry) {
    // 경고 규칙은 별도 설정 없이 켜진다. dart analyze --fatal-infos(CI)에서 위반이면 실패한다.
    registry.registerWarningRule(AvoidAppPaletteOutsideTheme());
    registry.registerWarningRule(AvoidMaterialIcon());
  }
}
