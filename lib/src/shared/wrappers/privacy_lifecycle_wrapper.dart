import 'package:flutter/material.dart';

/// Hides app content in task-switcher snapshots while the app is inactive.
class PrivacyLifecycleWrapper extends StatefulWidget {
  const PrivacyLifecycleWrapper({super.key, required this.child});

  final Widget child;

  @override
  State<PrivacyLifecycleWrapper> createState() =>
      _PrivacyLifecycleWrapperState();
}

class _PrivacyLifecycleWrapperState extends State<PrivacyLifecycleWrapper>
    with WidgetsBindingObserver {
  bool _obscured = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final obscured = state != AppLifecycleState.resumed;
    if (obscured != _obscured && mounted) {
      setState(() => _obscured = obscured);
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_obscured)
            const ColoredBox(
              key: ValueKey('privacy-lifecycle-cover'),
              color: Colors.black,
            ),
        ],
      );

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
