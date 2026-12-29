import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Handles back at a tab shell. Routes pushed above the shell pop normally.
class HomeBackScope extends StatefulWidget {
  const HomeBackScope({
    super.key,
    required this.isHome,
    required this.onGoHome,
    required this.child,
    this.onExit,
  });

  final bool isHome;
  final VoidCallback onGoHome;
  final Widget child;

  /// Defaults to closing the platform app window.
  final VoidCallback? onExit;

  @override
  State<HomeBackScope> createState() => _HomeBackScopeState();
}

class _HomeBackScopeState extends State<HomeBackScope> {
  static const _exitWindow = Duration(seconds: 2);
  Timer? _exitTimer;
  OverlayEntry? _prompt;

  void _dismissPrompt() {
    final prompt = _prompt;
    _prompt = null;
    prompt?.remove();
    prompt?.dispose();
  }

  void _reset() {
    _exitTimer?.cancel();
    _exitTimer = null;
    _dismissPrompt();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.of(context)?.isCurrent == false) _reset();
  }

  @override
  void didUpdateWidget(covariant HomeBackScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isHome != widget.isHome) {
      _exitTimer?.cancel();
      _exitTimer = null;
      _dismissPrompt();
    }
  }

  @override
  void dispose() {
    _exitTimer?.cancel();
    _dismissPrompt();
    super.dispose();
  }

  void _handleBack() {
    if (!widget.isHome) {
      _reset();
      widget.onGoHome();
      return;
    }
    if (_exitTimer?.isActive ?? false) {
      _reset();
      if (widget.onExit != null) {
        widget.onExit!();
      } else {
        SystemNavigator.pop();
      }
      return;
    }

    final prompt = OverlayEntry(
      builder: (context) => Positioned(
        left: 24.w,
        right: 24.w,
        bottom: 24.h,
        child: IgnorePointer(
          child: SafeArea(
            top: false,
            child: Center(
              child: Semantics(
                liveRegion: true,
                child: Material(
                  color: const Color(0xFF323232),
                  borderRadius: BorderRadius.circular(24.r),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                    child: const Text(
                      'Press back again to exit',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    _prompt = prompt;
    Overlay.of(context).insert(prompt);
    _exitTimer = Timer(_exitWindow, _reset);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleBack();
      },
      child: widget.child,
    );
  }
}
