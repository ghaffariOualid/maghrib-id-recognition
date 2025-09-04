import 'package:flutter/material.dart';

/// Widget qui permet de déplacer et redimensionner les bounding boxes
class DraggableBoundingBox extends StatefulWidget {
  final Rect initialRect;
  final Size previewSize;
  final Function(Rect) onPositionChanged;
  final String? label;
  final Color color;

  const DraggableBoundingBox({
    Key? key,
    required this.initialRect,
    required this.previewSize,
    required this.onPositionChanged,
    this.label,
    this.color = Colors.red,
  }) : super(key: key);

  @override
  State<DraggableBoundingBox> createState() => _DraggableBoundingBoxState();
}

class _DraggableBoundingBoxState extends State<DraggableBoundingBox> {
  late Rect _currentRect;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _currentRect = widget.initialRect;
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _currentRect.left,
      top: _currentRect.top,
      width: _currentRect.width,
      height: _currentRect.height,
      child: GestureDetector(
        onPanStart: (details) {
          setState(() {
            _isDragging = true;
          });
        },
        onPanUpdate: (details) {
          setState(() {
            // Calculer la nouvelle position
            final newLeft = (_currentRect.left + details.delta.dx)
                .clamp(0.0, widget.previewSize.width - _currentRect.width);
            final newTop = (_currentRect.top + details.delta.dy)
                .clamp(0.0, widget.previewSize.height - _currentRect.height);

            _currentRect = Rect.fromLTWH(
              newLeft,
              newTop,
              _currentRect.width,
              _currentRect.height,
            );
          });
        },
        onPanEnd: (details) {
          setState(() {
            _isDragging = false;
          });

          // Convertir en coordonnées relatives et notifier le parent
          final relativeRect = Rect.fromLTWH(
            _currentRect.left / widget.previewSize.width,
            _currentRect.top / widget.previewSize.height,
            _currentRect.width / widget.previewSize.width,
            _currentRect.height / widget.previewSize.height,
          );

          widget.onPositionChanged(relativeRect);
        },
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: _isDragging ? widget.color.withOpacity(0.8) : widget.color,
              width: _isDragging ? 3.0 : 2.0,
            ),
            color: widget.color.withOpacity(_isDragging ? 0.2 : 0.1),
          ),
          child: Stack(
            children: [
              // Label en haut à gauche
              if (widget.label != null)
                Positioned(
                  left: 0,
                  top: -25,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: widget.color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      widget.label!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              
              // Indicateur de déplacement au centre
              if (_isDragging)
                const Center(
                  child: Icon(
                    Icons.drag_indicator,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              
              // Poignées de redimensionnement aux coins
              _buildResizeHandle(Alignment.topLeft),
              _buildResizeHandle(Alignment.topRight),
              _buildResizeHandle(Alignment.bottomLeft),
              _buildResizeHandle(Alignment.bottomRight),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResizeHandle(Alignment alignment) {
    return Align(
      alignment: alignment,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            double newLeft = _currentRect.left;
            double newTop = _currentRect.top;
            double newWidth = _currentRect.width;
            double newHeight = _currentRect.height;

            // Ajuster selon la poignée utilisée
            if (alignment == Alignment.topLeft) {
              newLeft = (_currentRect.left + details.delta.dx).clamp(0.0, _currentRect.right - 50);
              newTop = (_currentRect.top + details.delta.dy).clamp(0.0, _currentRect.bottom - 30);
              newWidth = _currentRect.right - newLeft;
              newHeight = _currentRect.bottom - newTop;
            } else if (alignment == Alignment.topRight) {
              newTop = (_currentRect.top + details.delta.dy).clamp(0.0, _currentRect.bottom - 30);
              newWidth = (_currentRect.width + details.delta.dx).clamp(50.0, widget.previewSize.width - _currentRect.left);
              newHeight = _currentRect.bottom - newTop;
            } else if (alignment == Alignment.bottomLeft) {
              newLeft = (_currentRect.left + details.delta.dx).clamp(0.0, _currentRect.right - 50);
              newWidth = _currentRect.right - newLeft;
              newHeight = (_currentRect.height + details.delta.dy).clamp(30.0, widget.previewSize.height - _currentRect.top);
            } else if (alignment == Alignment.bottomRight) {
              newWidth = (_currentRect.width + details.delta.dx).clamp(50.0, widget.previewSize.width - _currentRect.left);
              newHeight = (_currentRect.height + details.delta.dy).clamp(30.0, widget.previewSize.height - _currentRect.top);
            }

            _currentRect = Rect.fromLTWH(newLeft, newTop, newWidth, newHeight);
          });
        },
        onPanEnd: (details) {
          // Convertir en coordonnées relatives et notifier le parent
          final relativeRect = Rect.fromLTWH(
            _currentRect.left / widget.previewSize.width,
            _currentRect.top / widget.previewSize.height,
            _currentRect.width / widget.previewSize.width,
            _currentRect.height / widget.previewSize.height,
          );

          widget.onPositionChanged(relativeRect);
        },
        child: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1),
          ),
        ),
      ),
    );
  }
}
