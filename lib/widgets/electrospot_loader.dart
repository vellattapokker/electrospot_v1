import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../config/theme.dart';

class ElectroSpotLoadingScreen extends StatefulWidget {
  final String? message;
  final bool isFullScreen;

  const ElectroSpotLoadingScreen({
    super.key,
    this.message,
    this.isFullScreen = true,
  });

  @override
  State<ElectroSpotLoadingScreen> createState() =>
      _ElectroSpotLoadingScreenState();
}

class _ElectroSpotLoadingScreenState extends State<ElectroSpotLoadingScreen>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Rotation animation for the ring
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    // Pulse animation for the logo
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Check if we should use a transparent background (for overlays) or white (for full screen)
    final backgroundColor = widget.isFullScreen ? Colors.white : Colors.white.withOpacity(0.9);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Rotating gradient ring
                RotationTransition(
                  turns: _rotationController,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: SweepGradient(
                        colors: [
                          AppColors.primary, // Forest Green
                          AppColors.primary.withOpacity(0.0), // Transparent Green
                        ],
                        stops: [0.7, 1.0],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
                
                // Pulsing Logo
                ScaleTransition(
                  scale: _pulseAnimation,
                  child: Image.asset(
                    'assets/images/logoes.png',
                    width: 50,
                    height: 50,
                  ),
                ),
              ],
            ),
            
            if (widget.message != null) ...[
              const SizedBox(height: 24),
              Text(
                widget.message!,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  fontFamily: 'Groote',
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ElectroSpotSpinner extends StatefulWidget {
  final double size;
  final Color color;
  final Color? secondaryColor;

  const ElectroSpotSpinner({
    super.key,
    this.size = 50.0,
    this.color = AppColors.primary,
    this.secondaryColor,
  });

  @override
  State<ElectroSpotSpinner> createState() => _ElectroSpotSpinnerState();
}

class _ElectroSpotSpinnerState extends State<ElectroSpotSpinner>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Rotating ring
          RotationTransition(
            turns: _rotationController,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    widget.color,
                    widget.secondaryColor ?? widget.color.withOpacity(0.0),
                  ],
                  stops: const [0.7, 1.0],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(widget.size * 0.05), // Border width based on size
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.transparent, // Inner circle is transparent
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          
          // Pulsing Logo (or dot if too small)
          if (widget.size >= 20)
            ScaleTransition(
              scale: _pulseAnimation,
              child: Image.asset(
                'assets/images/logoes.png',
                width: widget.size * 0.5,
                height: widget.size * 0.5,
              ),
            ),
        ],
      ),
    );
  }
}
