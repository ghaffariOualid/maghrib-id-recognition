import 'package:flutter/material.dart';
import '../../data/models/moroccan_detection_result.dart';

/// Custom painter that draws bounding boxes and labels for detected Moroccan ID fields
class MoroccanDetectionPainter extends CustomPainter {
  final MoroccanDetectionResult? detectionResult;
  final Size imageSize;
  final Size widgetSize;

  MoroccanDetectionPainter({
    this.detectionResult,
    required this.imageSize,
    required this.widgetSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (detectionResult == null) return;

    // Calculate scale factors to map from image coordinates to widget coordinates
    final scaleX = widgetSize.width / imageSize.width;
    final scaleY = widgetSize.height / imageSize.height;

    for (final field in detectionResult!.detectedFields) {
      _drawFieldDetection(canvas, field, scaleX, scaleY);
    }
  }

  void _drawFieldDetection(Canvas canvas, MoroccanFieldDetection field, double scaleX, double scaleY) {
    // Scale the bounding box to widget coordinates
    final scaledRect = Rect.fromLTRB(
      field.boundingBox.left * scaleX,
      field.boundingBox.top * scaleY,
      field.boundingBox.right * scaleX,
      field.boundingBox.bottom * scaleY,
    );

    // Draw bounding box
    final paint = Paint()
      ..color = field.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    canvas.drawRect(scaledRect, paint);

    // Draw filled background for label
    final labelPaint = Paint()
      ..color = field.color.withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final labelRect = Rect.fromLTWH(
      scaledRect.left,
      scaledRect.top - 25,
      100,
      25,
    );

    canvas.drawRect(labelRect, labelPaint);

    // Draw label text
    final textPainter = TextPainter(
      text: TextSpan(
        text: '${field.label}: ${field.value}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout(maxWidth: 200);
    textPainter.paint(
      canvas,
      Offset(scaledRect.left + 5, scaledRect.top - 20),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate != this;
  }
}

/// Widget that overlays detection results on top of camera preview
class MoroccanCameraOverlay extends StatelessWidget {
  final Widget child;
  final MoroccanDetectionResult? detectionResult;
  final Size imageSize;

  const MoroccanCameraOverlay({
    Key? key,
    required this.child,
    this.detectionResult,
    required this.imageSize,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return CustomPaint(
                painter: MoroccanDetectionPainter(
                  detectionResult: detectionResult,
                  imageSize: imageSize,
                  widgetSize: Size(constraints.maxWidth, constraints.maxHeight),
                ),
              );
            },
          ),
        ),
        // Detection status indicator
        if (detectionResult != null)
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Moroccan ID Detection',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Fields detected: ${detectionResult!.detectedFieldCount}/4',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                  if (detectionResult!.isComplete)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'All fields detected!',
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        // Field legend
        Positioned(
          bottom: 100,
          left: 20,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLegendItem('Nom', Colors.red),
                _buildLegendItem('Prénom', Colors.blue),
                _buildLegendItem('Date de naissance', Colors.green),
                _buildLegendItem('CIN', Colors.orange),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
