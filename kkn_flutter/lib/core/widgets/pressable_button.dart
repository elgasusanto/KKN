import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum PressableButtonVariant {
  primary,
  secondary,
}

class PressableButton extends StatefulWidget {
  final String? label;
  final Widget? child;
  final VoidCallback? onPressed;
  final PressableButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  const PressableButton({
    super.key,
    this.label,
    this.child,
    required this.onPressed,
    this.variant = PressableButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  });

  @override
  State<PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<PressableButton> {
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading;

  Color get _bgColor {
    if (!_isEnabled) {
      return AppColors.surfaceSoft;
    }
    if (widget.variant == PressableButtonVariant.primary) {
      return _isPressed ? AppColors.primaryDark : AppColors.primary;
    }
    return _isPressed ? AppColors.primaryLight : AppColors.surface;
  }

  Color get _fgColor {
    if (!_isEnabled) {
      return AppColors.textMuted;
    }
    if (widget.variant == PressableButtonVariant.primary) {
      return Colors.white;
    }
    return AppColors.primary;
  }

  BorderSide get _borderSide {
    if (widget.variant == PressableButtonVariant.primary) {
      return BorderSide.none;
    }
    return BorderSide(
      color: _isEnabled ? AppColors.primary : AppColors.border,
      width: 1.2,
    );
  }

  @override
  Widget build(BuildContext context) {
    final innerContent = widget.child ??
        Row(
          mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.isLoading) ...[
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _fgColor,
                ),
              ),
              const SizedBox(width: 8),
            ] else if (widget.icon != null) ...[
              Icon(widget.icon, size: 18, color: _fgColor),
              const SizedBox(width: 8),
            ],
            Text(
              widget.label ?? '',
              style: AppTextStyles.button.copyWith(color: _fgColor),
            ),
          ],
        );

    final content = AnimatedScale(
      scale: (_isPressed && _isEnabled) ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(14),
          border: widget.variant == PressableButtonVariant.primary
              ? null
              : Border.fromBorderSide(_borderSide),
        ),
        child: innerContent,
      ),
    );

    return GestureDetector(
      onTapDown: _isEnabled ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: _isEnabled ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: _isEnabled ? () => setState(() => _isPressed = false) : null,
      onTap: _isEnabled ? widget.onPressed : null,
      child: content,
    );
  }
}