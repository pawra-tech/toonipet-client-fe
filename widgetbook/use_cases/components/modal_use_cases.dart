import 'package:flutter/material.dart';
import 'package:toonipet_client_fe/core/components/modal/app_modal.dart';
import 'package:toonipet_client_fe/core/components/buttons/app_solid_button.dart';
import 'package:widgetbook/widgetbook.dart';

final modalComponent = WidgetbookComponent(
  name: 'AppModal',
  useCases: [
    WidgetbookUseCase(name: 'Playground', builder: _playground),
  ],
);

enum _ModalType { alert, confirm }

/// 모달은 화면 위에 뜨는 route라서, 버튼을 눌러 실제와 같은 딤·페이드로 띄워 확인한다.
Widget _playground(BuildContext context) {
  final type = context.knobs.object.dropdown(
    label: 'type',
    options: _ModalType.values,
    initialOption: _ModalType.confirm,
    labelBuilder: (value) => value.name,
  );
  final title = context.knobs.string(label: 'title', initialValue: '제목');
  final hasDescription = context.knobs.boolean(
    label: 'description 표시',
    initialValue: true,
  );
  final description = context.knobs.string(
    label: 'description',
    initialValue: '설명',
  );
  final confirmLabel = context.knobs.string(
    label: 'confirmLabel',
    initialValue: type == _ModalType.alert ? '확인' : '예',
  );
  final cancelLabel = context.knobs.string(
    label: 'cancelLabel (confirm)',
    initialValue: '아니요',
  );
  final confirmVariant = context.knobs.object.dropdown(
    label: 'confirmVariant (confirm)',
    options: [SolidButtonVariant.brand, SolidButtonVariant.danger],
    labelBuilder: (value) => value.name,
  );
  final useRootNavigator = context.knobs.boolean(
    label: 'useRootNavigator',
    description:
        'true: 최상위 Navigator(Widgetbook 캔버스 전체를 덮음) / '
        'false: 가장 가까운 Navigator(기기 프레임 안)',
    initialValue: true,
  );

  final modal = switch (type) {
    _ModalType.alert => AppModal.alert(
      title: title,
      description: hasDescription ? description : null,
      confirmLabel: confirmLabel,
    ),
    _ModalType.confirm => AppModal.confirm(
      title: title,
      description: hasDescription ? description : null,
      cancelLabel: cancelLabel,
      confirmLabel: confirmLabel,
      confirmVariant: confirmVariant,
    ),
  };

  // 앱 화면처럼 Navigator로 감싸 두어야 useRootNavigator: false일 때 기기 프레임 안에 뜨는 것을 볼 수 있다.
  return Navigator(
    // Navigator는 첫 화면을 한 번만 만들어 knob을 바꿔도 처음 값이 남으므로, knob 값이 바뀌면 새로 만든다.
    key: ValueKey((
      type,
      title,
      hasDescription,
      description,
      confirmLabel,
      cancelLabel,
      confirmVariant,
      useRootNavigator,
    )),
    onGenerateRoute: (_) => PageRouteBuilder<void>(
      pageBuilder: (context, _, _) => Center(
        child: AppSolidButton(
          label: '모달 열기',
          onPressed: () async {
            final result = await showAppModal(
              context,
              modal,
              useRootNavigator: useRootNavigator,
            );
            if (!context.mounted) return;
            ScaffoldMessenger.maybeOf(
              context,
            )?.showSnackBar(SnackBar(content: Text('결과: $result')));
          },
        ),
      ),
    ),
  );
}
