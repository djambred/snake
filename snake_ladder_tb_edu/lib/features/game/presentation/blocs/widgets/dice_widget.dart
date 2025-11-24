import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../../core/themes/colors.dart';

class DiceWidget extends StatefulWidget {
  final int value;
  final bool isRolling;
  final VoidCallback? onTap;
  final double size;

  const DiceWidget({
    super.key,
    required this.value,
    this.isRolling = false,
    this.onTap,
    this.size = 80,
  });

  @override
  State<DiceWidget> createState() => _DiceWidgetState();
}

class _DiceWidgetState extends State<DiceWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 4 * math.pi,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(DiceWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRolling && !oldWidget.isRolling) {
      _controller.repeat();
    } else if (!widget.isRolling && oldWidget.isRolling) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.isRolling ? null : widget.onTap,
      child: AnimatedBuilder(
        animation: _rotationAnimation,
        builder: (context, child) {
          return Transform.rotate(
            angle: widget.isRolling ? _rotationAnimation.value : 0,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: AppColors.diceBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.diceBorder,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: widget.isRolling
                  ? const Center(
                      child: Icon(
                        Icons.refresh,
                        size: 40,
                        color: AppColors.primary,
                      ),
                    )
                  : _buildDiceFace(widget.value),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDiceFace(int value) {
    return CustomPaint(
      painter: DiceFacePainter(value: value),
      size: Size(widget.size, widget.size),
    );
  }
}

class DiceFacePainter extends CustomPainter {
  final int value;

  DiceFacePainter({required this.value});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.diceDots
      ..style = PaintingStyle.fill;

    final dotRadius = size.width * 0.08;
    final offset = size.width * 0.25;
    final center = Offset(size.width / 2, size.height / 2);

    switch (value) {
      case 1:
        canvas.drawCircle(center, dotRadius, paint);
        break;
      case 2:
        canvas.drawCircle(
          Offset(center.dx - offset, center.dy - offset),
          dotRadius,
          paint,
        );
        canvas.drawCircle(
          Offset(center.dx + offset, center.dy + offset),
          dotRadius,
          paint,
        );
        break;
      case 3:
        canvas.drawCircle(
          Offset(center.dx - offset, center.dy - offset),
          dotRadius,
          paint,
        );
        canvas.drawCircle(center, dotRadius, paint);
        canvas.drawCircle(
          Offset(center.dx + offset, center.dy + offset),
          dotRadius,
          paint,
        );
        break;
      case 4:
        canvas.drawCircle(
          Offset(center.dx - offset, center.dy - offset),
          dotRadius,
          paint,
        );
        canvas.drawCircle(
          Offset(center.dx + offset, center.dy - offset),
          dotRadius,
          paint,
        );
        canvas.drawCircle(
          Offset(center.dx - offset, center.dy + offset),
          dotRadius,
          paint,
        );
        canvas.drawCircle(
          Offset(center.dx + offset, center.dy + offset),
          dotRadius,
          paint,
        );
        break;
      case 5:
        canvas.drawCircle(
          Offset(center.dx - offset, center.dy - offset),
          dotRadius,
          paint,
        );
        canvas.drawCircle(
          Offset(center.dx + offset, center.dy - offset),
          dotRadius,
          paint,
        );
        canvas.drawCircle(center, dotRadius, paint);
        canvas.drawCircle(
          Offset(center.dx - offset, center.dy + offset),
          dotRadius,
          paint,
        );
        canvas.drawCircle(
          Offset(center.dx + offset, center.dy + offset),
          dotRadius,
          paint,
        );
        break;
      case 6:
        canvas.drawCircle(
          Offset(center.dx - offset, center.dy - offset),
          dotRadius,
          paint,
        );
        canvas.drawCircle(
          Offset(center.dx + offset, center.dy - offset),
          dotRadius,
          paint,
        );
        canvas.drawCircle(
          Offset(center.dx - offset, center.dy),
          dotRadius,
          paint,
        );
        canvas.drawCircle(
          Offset(center.dx + offset, center.dy),
          dotRadius,
          paint,
        );
        canvas.drawCircle(
          Offset(center.dx - offset, center.dy + offset),
          dotRadius,
          paint,
        );
        canvas.drawCircle(
          Offset(center.dx + offset, center.dy + offset),
          dotRadius,
          paint,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(DiceFacePainter oldDelegate) {
    return oldDelegate.value != value;
  }
}