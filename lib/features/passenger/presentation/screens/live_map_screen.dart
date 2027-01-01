import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/repositories/passenger_repository.dart';

class LiveMapScreen extends StatefulWidget {
  const LiveMapScreen({super.key});

  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  bool _isTracking = true;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bus = PassengerRepository()
        .getBusById(ModalRoute.of(context)?.settings.arguments as String?);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Vector Live Map Custom Painter Canvas (Full Screen)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _animController,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size.infinite,
                    painter: _LiveMapPainter(
                      animValue: _animController.value,
                      busLabel: bus.busId.split(' ').last,
                      destination: bus.stops.last,
                    ),
                  );
                },
              ),
            ),

            // Top Header Bar Overlay
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  // Circular Back Button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.textPrimary,
                        size: 22,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Central Bus Info Pill Bar
                  Expanded(
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(23),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.directions_bus_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                                children: [
                                  TextSpan(
                                    text: '${bus.busId} ',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  TextSpan(
                                    text: '— ${bus.predictedEtaMinutes} min away',
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // Green Pulse Live Dot
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.success,
                                  blurRadius: 6,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Floating Sheet Panel
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 24,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 3 Stat Cards Row (ETA, Distance, Occupancy)
                    Row(
                      children: [
                        Expanded(
                          child: _buildMapStatCard(
                            value: '${bus.predictedEtaMinutes} min',
                            valueColor: AppColors.successText,
                            label: 'ETA',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMapStatCard(
                            value: '${bus.distanceKm} km',
                            valueColor: AppColors.primary,
                            label: 'Distance',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMapStatCard(
                            value: '${bus.occupancyPercent}%',
                            valueColor: bus.occupancyLevel.foreground,
                            label: 'Occupancy',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Start Tracking Primary Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isTracking = !_isTracking;
                          });
                          if (_isTracking) {
                            _animController.repeat(reverse: true);
                          } else {
                            _animController.stop();
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                _isTracking
                                    ? 'Live tracking on for ${bus.busId}.'
                                    : 'Tracking paused.',
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                          shadowColor: AppColors.primary.withValues(alpha: 0.35),
                        ),
                        child: Ink(
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Container(
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isTracking ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isTracking ? 'Pause Tracking' : 'Start Tracking',
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapStatCard({
    required String value,
    required Color valueColor,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// Vector Live Map Painter
class _LiveMapPainter extends CustomPainter {
  final double animValue;
  final String busLabel;
  final String destination;

  _LiveMapPainter({
    required this.animValue,
    required this.busLabel,
    required this.destination,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Background Fill
    final bgPaint = Paint()..color = AppColors.track;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Water River Body at Bottom
    final waterPaint = Paint()..color = AppColors.primaryTint;
    final waterPath = Path()
      ..moveTo(0, size.height * 0.72)
      ..cubicTo(size.width * 0.3, size.height * 0.70, size.width * 0.7, size.height * 0.74, size.width, size.height * 0.71)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(waterPath, waterPaint);

    // City Block Rectangles & Parks
    final blockPaint = Paint()..color = AppColors.divider;
    final parkPaint = Paint()..color = AppColors.successTint;

    // Blocks
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.12, 100, size.width * 0.2, 50), const Radius.circular(6)), blockPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.36, 100, size.width * 0.25, 50), const Radius.circular(6)), blockPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.65, 100, size.width * 0.2, 50), const Radius.circular(6)), blockPaint);

    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.12, 180, size.width * 0.2, 70), const Radius.circular(6)), blockPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.36, 180, size.width * 0.25, 70), const Radius.circular(6)), blockPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.65, 180, size.width * 0.2, 70), const Radius.circular(6)), blockPaint);

    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.12, 270, size.width * 0.2, 60), const Radius.circular(6)), blockPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.36, 270, size.width * 0.25, 60), const Radius.circular(6)), blockPaint);

    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.65, 270, size.width * 0.15, 60), const Radius.circular(6)), parkPaint);

    // Roads Lines
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 18
      ..style = PaintingStyle.stroke;

    final verticalX1 = size.width * 0.08;
    final verticalX2 = size.width * 0.34;
    final verticalX3 = size.width * 0.63;
    final verticalX4 = size.width * 0.88;

    canvas.drawLine(Offset(verticalX1, 0), Offset(verticalX1, size.height * 0.72), roadPaint);
    canvas.drawLine(Offset(verticalX2, 0), Offset(verticalX2, size.height * 0.72), roadPaint);
    canvas.drawLine(Offset(verticalX3, 0), Offset(verticalX3, size.height * 0.72), roadPaint);
    canvas.drawLine(Offset(verticalX4, 0), Offset(verticalX4, size.height * 0.72), roadPaint);

    canvas.drawLine(const Offset(0, 90), Offset(size.width, 90), roadPaint);
    canvas.drawLine(const Offset(0, 165), Offset(size.width, 165), roadPaint);
    canvas.drawLine(const Offset(0, 260), Offset(size.width, 260), roadPaint);

    // Street Names Text
    _drawText(canvas, busLabel, Offset(verticalX3 - 6, 80), fontSize: 9.5, color: Colors.white70);
    _drawText(canvas, destination, Offset(verticalX3 - 25, 120), fontSize: 9.5, color: AppColors.textSecondary);
    _drawText(canvas, 'MG Road', Offset(verticalX2 + 10, 158), fontSize: 9.5, color: AppColors.textSecondary);
    _drawText(canvas, 'FC Road', Offset(verticalX2 + 10, 252), fontSize: 9.5, color: AppColors.textSecondary);

    // Dotted Route Polyline (Blue)
    final routePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 5.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final routePath = Path()
      ..moveTo(verticalX2, 340)
      ..lineTo(verticalX2, 260)
      ..lineTo(verticalX3, 260)
      ..lineTo(verticalX3, 130);

    _drawDottedPath(canvas, routePath, routePaint);

    // Route Waypoint Rings
    _drawWaypoint(canvas, Offset(verticalX2, 340));
    _drawWaypoint(canvas, Offset(verticalX2, 260));
    _drawWaypoint(canvas, Offset(verticalX3, 260));
    _drawWaypoint(canvas, Offset(verticalX3, 165));
    _drawWaypoint(canvas, Offset(verticalX3, 130));

    // User Location Halo Dot
    final userPaint = Paint()..color = AppColors.primary.withValues(alpha: 0.2);
    canvas.drawCircle(Offset(verticalX3, 300), 16, userPaint);
    final userInnerPaint = Paint()..color = AppColors.primary;
    canvas.drawCircle(Offset(verticalX3, 300), 8, userInnerPaint);
    final userCenterPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(verticalX3, 300), 3.5, userCenterPaint);

    // Moving Live Bus Marker (Orange Circle)
    final busY = 260.0 - (animValue * 80.0);
    final busPaint = Paint()..color = AppColors.warning;
    canvas.drawCircle(Offset(verticalX3, busY), 13, busPaint);
    final busBorder = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(verticalX3, busY), 13, busBorder);

    // Destination Pin Marker at Airport
    final pinPaint = Paint()..color = AppColors.danger;
    canvas.drawCircle(Offset(verticalX3, 122), 7, pinPaint);
  }

  void _drawWaypoint(Canvas canvas, Offset point) {
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawCircle(point, 8, bgPaint);
    final borderPaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(point, 8, borderPaint);
    final innerDot = Paint()..color = AppColors.primary;
    canvas.drawCircle(point, 3.5, innerDot);
  }

  void _drawDottedPath(Canvas canvas, Path path, Paint paint) {
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final extractPath = metric.extractPath(distance, distance + 7);
        canvas.drawPath(extractPath, paint);
        distance += 13;
      }
    }
  }

  void _drawText(Canvas canvas, String text, Offset offset, {double fontSize = 10, Color color = Colors.black}) {
    final textSpan = TextSpan(
      text: text,
      style: TextStyle(fontSize: fontSize, color: color, fontWeight: FontWeight.w600),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _LiveMapPainter oldDelegate) {
    return oldDelegate.animValue != animValue ||
        oldDelegate.busLabel != busLabel;
  }
}
