import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/flushbar_ui_provider.dart';

class CustomFlushbar {
  static void showSuccess(
    BuildContext context, {
    String title = 'Success',
    String message = 'Request submitted successfully',
    Duration duration = const Duration(seconds: 3),
  }) {
    _show(
      context,
      title,
      message,
      const Color(0xFF10B981),
      Icons.check_circle,
      duration,
    );
  }

  static void showError(
    BuildContext context, {
    String title = 'Error',
    String message = 'Request failed. Please try again.',
    Duration duration = const Duration(seconds: 3),
  }) {
    _show(
      context,
      title,
      message,
      const Color(0xFFEF4444),
      Icons.error,
      duration,
    );
  }

  static void showInfo(
    BuildContext context, {
    String title = 'Info',
    String message = 'This is an information message',
    Duration duration = const Duration(seconds: 3),
  }) {
    _show(
      context,
      title,
      message,
      const Color(0xFF3B82F6),
      Icons.info,
      duration,
    );
  }

  static void showWarning(
    BuildContext context, {
    String title = 'Warning',
    String message = 'This is a warning message',
    Duration duration = const Duration(seconds: 3),
  }) {
    _show(
      context,
      title,
      message,
      const Color(0xFFF59E0B),
      Icons.warning,
      duration,
    );
  }

  static void _show(
    BuildContext context,
    String title,
    String message,
    Color color,
    IconData icon,
    Duration duration,
  ) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;
    bool isRemoved = false;

    void removeEntry() {
      if (isRemoved) return;
      isRemoved = true;
      try {
        overlayEntry.remove();
      } catch (e) {
        // Ignore if already removed or detached
        debugPrint('CustomFlushbar remove error: $e');
      }
    }

    overlayEntry = OverlayEntry(
      builder: (context) => _FlushbarWidget(
        title: title,
        message: message,
        backgroundColor: color,
        icon: icon,
        onDismiss: removeEntry,
        duration: duration,
      ),
    );

    overlay.insert(overlayEntry);
  }
}

class _FlushbarWidget extends StatelessWidget {
  final String title;
  final String message;
  final Color backgroundColor;
  final IconData icon;
  final VoidCallback onDismiss;
  final Duration duration;

  const _FlushbarWidget({
    required this.title,
    required this.message,
    required this.backgroundColor,
    required this.icon,
    required this.onDismiss,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<FlushbarUIProvider>(context);

    // Auto-dismiss after duration
    Future.delayed(duration, () {
      // In a real stateless scenario we might just call onDismiss()
      // or trigger an animation out if we had a local provider
      onDismiss();
    });

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 300),
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, -50 * (1 - value)),
              child: child,
            ),
          );
        },
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 40, 16, 0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                TweenAnimationBuilder<double>(
                  tween: uiProvider.blinkReverse
                      ? Tween(begin: 1.0, end: 0.4)
                      : Tween(begin: 0.4, end: 1.0),
                  duration: const Duration(milliseconds: 1000),
                  onEnd: () => uiProvider.toggleBlink(),
                  builder: (context, blinkValue, child) {
                    return Opacity(
                      opacity: blinkValue,
                      child: Icon(icon, color: Colors.white, size: 24),
                    );
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        message,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onDismiss,
                  child: const Icon(Icons.close, color: Colors.white, size: 18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
