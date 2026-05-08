import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class HeartbeatVisualizer extends StatefulWidget {
  final List<double> fftData;
  final bool isPlaying;

  const HeartbeatVisualizer({
    super.key,
    required this.fftData,
    this.isPlaying = true,
  });

  @override
  State<HeartbeatVisualizer> createState() => _HeartbeatVisualizerState();
}

class _HeartbeatVisualizerState extends State<HeartbeatVisualizer> with SingleTickerProviderStateMixin {
  late AnimationController _idleController;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _idleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _idleController,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(double.infinity, 200),
          painter: HeartbeatPainter(
            fftData: widget.fftData,
            isPlaying: widget.isPlaying,
            idleValue: _idleController.value,
          ),
        );
      },
    );
  }
}

class HeartbeatPainter extends CustomPainter {
  final List<double> fftData;
  final bool isPlaying;
  final double idleValue;

  HeartbeatPainter({
    required this.fftData,
    required this.isPlaying,
    required this.idleValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    final path = Path();
    final centerY = size.height / 2;
    final width = size.width;

    if (!isPlaying && (fftData.isEmpty || fftData.every((e) => e == 0))) {
      // Flatline with subtle idle pulse
      path.moveTo(0, centerY);
      for (double i = 0; i <= width; i += 2) {
        final x = i;
        final y = centerY + math.sin(i * 0.05 + idleValue * math.pi * 2) * 2;
        path.lineTo(x, y);
      }
    } else {
      // Heartbeat pulse reacting to FFT
      path.moveTo(0, centerY);
      
      final intensity = fftData.isNotEmpty ? fftData.reduce((a, b) => a + b) / fftData.length : 0.0;
      final spikeHeight = 40.0 + (intensity * 200).clamp(0, 100);

      for (double i = 0; i <= width; i += 1) {
        final x = i;
        double y = centerY;

        final phase = (i / width * 2) % 1.0; 
        
        if (phase > 0.4 && phase < 0.6) {
          final localT = (phase - 0.4) / 0.2; 
          if (localT < 0.2) {
            y -= localT * 5 * spikeHeight * 0.2; 
          } else if (localT < 0.5) {
            y -= (localT - 0.2) * 10 * spikeHeight; 
          } else if (localT < 0.8) {
            y += (localT - 0.5) * 10 * spikeHeight - spikeHeight; 
          } else {
            y = centerY;
          }
        } else {
          final jitter = fftData.isNotEmpty ? fftData[(i % fftData.length).toInt()] * 10 : 0.0;
          y += math.sin(i * 0.1 + idleValue * math.pi) * 2 + jitter;
        }

        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
    
    final glowPaint = Paint()
      ..color = AppColors.accent.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawPath(path, glowPaint);
  }

  @override
  bool shouldRepaint(covariant HeartbeatPainter oldDelegate) {
    return true; 
  }
}
