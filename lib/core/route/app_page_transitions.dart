import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:toonipet_client_fe/core/theme/app_motion.dart';

/// Figma Motion `화면 이동`(push-in / push-out): 새 화면이 오른쪽에서 들어와 위를 덮고(300ms ease-out),
/// 뒤로 가면 오른쪽으로 빠진다. 아래 화면은 움직이지 않는다.
///
/// 기본 iOS 화면 전환(CupertinoPage)을 쓰지 않으므로 iOS 왼쪽 가장자리 스와이프 뒤로가기는 없다.
/// 뒤로가기 버튼과 Android 뒤로가기로 돌아간다.
CustomTransitionPage<T> pushTransitionPage<T>({
  required LocalKey key,
  required Widget child,
}) => CustomTransitionPage<T>(
  key: key,
  child: child,
  transitionDuration: AppMotion.push,
  reverseTransitionDuration: AppMotion.push,
  transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      _PushTransition(animation: animation, child: child),
);

class _PushTransition extends StatefulWidget {
  const _PushTransition({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_PushTransition> createState() => _PushTransitionState();
}

class _PushTransitionState extends State<_PushTransition> {
  late CurvedAnimation _curved;
  late Animation<Offset> _position;

  @override
  void initState() {
    super.initState();
    _bind();
  }

  @override
  void didUpdateWidget(_PushTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animation != oldWidget.animation) {
      _curved.dispose();
      _bind();
    }
  }

  void _bind() {
    // 뒤로 갈 때도 빠르게 시작해 천천히 끝나도록(ease-out) 역방향 곡선을 뒤집는다.
    _curved = CurvedAnimation(
      parent: widget.animation,
      curve: AppMotion.curve,
      reverseCurve: AppMotion.curve.flipped,
    );
    _position = Tween(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(_curved);
  }

  @override
  void dispose() {
    _curved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 동작 줄이기를 켜면 미끄러지지 않고 바로 바뀐다.
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return SlideTransition(position: _position, child: widget.child);
  }
}
