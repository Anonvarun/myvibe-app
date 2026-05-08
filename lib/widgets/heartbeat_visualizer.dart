import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../providers/player_provider.dart';

class HeartbeatVisualizer extends ConsumerStatefulWidget {
  const HeartbeatVisualizer({super.key});

  @override
  ConsumerState<HeartbeatVisualizer> createState() => _HeartbeatVisualizerState();
}

class _HeartbeatVisualizerState extends ConsumerState<HeartbeatVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<double> _points = List.generate(100, (index) => 0.0);
  double _phase = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..addListener(_updatePoints);
    _controller.repeat();
  }

  void _updatePoints() {
    if (!mounted) return;
    
    final handler = ref.read(audioHandlerProvider);
    final isPlaying = handler.player.playing;
    
    setState(() {
      _phase += 0.15;
      
      // Shift points to the left
      for (int i = 0; i < _points.length - 1; i++) {
        _points[i] = _points[i + 1];
      }

      // Generate new point based on "heartbeat" logic
      if (isPlaying) {
        // Active EKG pulse
        double newPoint = 0.0;
        double t = _phase % (2 * math.pi);
        
        // Simulating P-QRS-T complex
        if (t < 0.5) {
          newPoint = math.sin(t * math.pi * 2) * 0.1; // P wave
        } else if (t >= 0.6 && t < 0.8) {
          newPoint = (t - 0.7).abs() < 0.05 ? 1.0 : -0.2; // QRS complex (spike)
        } else if (t >= 1.0 && t < 1.5) {
          newPoint = math.sin((t - 1.0) * math.pi) * 0.2; // T wave
        }
        
        // Add some noise/reactivity if we had real-time frequency data
        // For now, we simulate with a bit of randomness
        newPoint += (math.Random().nextDouble() - 0.5) * 0.05;
        
        _points[_points.length - 1] = newPoint;
      } else {
        // Idle/Flatline pulse
        _points[_points.length - 1] = math.sin(_phase * 0.5) * 0.02;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: CustomPaint(
        painter: EKGPainter(_points),
      ),
    );
  }
}

class EKGPainter extends CustomPainter {
  final List<double> points;

  EKGPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.neonGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2); // Glow effect

    final path = Path();
    double dx = size.width / (points.length - 1);
    double centerY = size.height / 2;

    for (int i = 0; i < points.length; i++) {
      double x = i * dx;
      double y = centerY - (points[i] * size.height * 0.4);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Draw the main line
    canvas.drawPath(path, paint);
    
    // Draw a fading tail effect or grid if desired
    _drawGrid(canvas, size);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppTheme.neonGreen.withOpacity(0.05)
      ..strokeWidth = 0.5;

    double spacing = 20.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant EKGPainter oldDelegate) => true;
}
