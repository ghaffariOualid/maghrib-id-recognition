import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:flutter_firebase_ml_kit/features/ktp_ocr/data/datasource/ktp_ocr_datasource.dart';
import 'package:flutter_firebase_ml_kit/features/ktp_ocr/data/datasource/moroccan_ocr_datasource_impl.dart';
import 'package:flutter_firebase_ml_kit/features/ktp_ocr/data/models/moroccan_detection_result.dart';
import 'package:flutter_firebase_ml_kit/features/ktp_ocr/presentation/bloc/ktp_ocr_cubit.dart';
import 'package:flutter_firebase_ml_kit/features/ktp_ocr/presentation/pages/detail_text_recognition.dart';
import '../../data/services/history_service.dart';
import '../../data/models/scan_history_model.dart';

class MoroccanCameraPreview extends StatefulWidget {
  final CameraDescription cameraDescription;
  final Function(File)? onImageCaptured;
  
  const MoroccanCameraPreview({
    Key? key, 
    required this.cameraDescription,
    this.onImageCaptured,
  }) : super(key: key);

  @override
  State<MoroccanCameraPreview> createState() => _MoroccanCameraPreviewState();
}

class _MoroccanCameraPreviewState extends State<MoroccanCameraPreview> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  late MoroccanOcrDataSourceImpl _moroccanOcrDataSource;

  bool _isProcessing = false;
  bool _showBoundingBoxes = false;
  String? _capturedImagePath; // Chemin de l'image capturée
  MoroccanDetectionResult? _detectionResult;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(
      widget.cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
    );
    _initializeControllerFuture = _controller.initialize();
    _setupDependencies();
  }

  void _setupDependencies() {
    try {
      _moroccanOcrDataSource = GetIt.instance<KtpOcrDataSource>() as MoroccanOcrDataSourceImpl;
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing dependencies: $e');
      }
      _showError('Error initializing camera dependencies');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Capture une image et fait la détection seulement dans le cadre
  Future<void> _captureAndProcess() async {
    if (_isProcessing) return;

    try {
      setState(() {
        _isProcessing = true;
      });

      await _initializeControllerFuture;
      final image = await _controller.takePicture();
      final file = File(image.path);

      if (kDebugMode) {
        print('📸 Image capturée pour détection: ${image.path}');
      }

      setState(() {
        _capturedImagePath = image.path;
        _showBoundingBoxes = true;
      });

      // Étape 1: Découper l'image pour ne garder que la zone du cadre
      final croppedFile = await _cropImageToFrame(file);

      if (croppedFile == null) {
        _showError('Erreur lors du découpage de l\'image.');
        return;
      }

      // Étape 2: Détection OCR seulement sur la zone du cadre
      final detectionResult = await _moroccanOcrDataSource.executeWithBoundingBoxes(croppedFile);

      detectionResult.fold(
        (failure) {
          if (kDebugMode) {
            print('❌ Échec de la détection: $failure');
          }
          _showError('Échec de la détection. Veuillez réessayer.');
          // Nettoyer les fichiers en cas d'erreur
          if (file.existsSync()) file.deleteSync();
          if (croppedFile.existsSync()) croppedFile.deleteSync();
        },
        (detection) {
          if (mounted) {
            setState(() {
              _detectionResult = detection;
              _isProcessing = false;
            });

            if (kDebugMode) {
              print('✅ Détection réussie dans le cadre - Champs détectés: ${detection.detectedFieldCount}/4');
            }
          }

          // Nettoyer le fichier découpé temporaire
          if (croppedFile.existsSync()) {
            croppedFile.deleteSync();
          }
        },
      );

    } catch (e) {
      if (kDebugMode) {
        print('❌ Erreur lors de la capture: $e');
      }
      _showError('Erreur lors de la capture. Veuillez réessayer.');
    }
  }

  /// Procède au traitement OCR final après validation des bounding boxes
  Future<void> _processFinalOcr() async {
    if (_isProcessing || _capturedImagePath == null) return;

    try {
      setState(() {
        _isProcessing = true;
      });

      final file = File(_capturedImagePath!);

      if (!file.existsSync()) {
        _showError('Image capturée introuvable. Veuillez reprendre la photo.');
        return;
      }

      if (kDebugMode) {
        print('🔥 Traitement OCR final sur: $_capturedImagePath');
      }

      // Découper l'image avant le traitement
      final croppedFile = await _cropImageToFrame(file);

      if (croppedFile == null) {
        _showError('Erreur lors du découpage de l\'image pour le traitement final.');
        return;
      }

      if (kDebugMode) {
        print('✂️ Image découpée prête pour traitement: ${croppedFile.path}');
      }

      // Si un callback est fourni, l'utiliser
      if (widget.onImageCaptured != null) {
        widget.onImageCaptured!(croppedFile);
      } else {
        // Sinon, utiliser le comportement par défaut avec le BLoC
        BlocProvider.of<KtpOcrCubit>(context).scanKtp(croppedFile);
      }

    } catch (e) {
      if (kDebugMode) {
        print('❌ Erreur lors du traitement final: $e');
      }
      _showError('Erreur lors du traitement final. Veuillez réessayer.');
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  /// Affiche un message d'erreur
  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );

      _cleanupAndReset();
    }
  }

  /// Nettoie l'image capturée et remet à zéro l'état
  void _cleanupAndReset() {
    // Nettoyer l'image capturée
    if (_capturedImagePath != null) {
      final file = File(_capturedImagePath!);
      if (file.existsSync()) {
        file.deleteSync();
      }
    }

    setState(() {
      _isProcessing = false;
      _showBoundingBoxes = false;
      _capturedImagePath = null;
      _detectionResult = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<KtpOcrCubit, KtpOcrState>(
      listener: (context, state) {
        if (state is KtpOnScanSuccess) {
          // Réinitialiser l'état après succès
          setState(() {
            _isProcessing = false;
          });

          // Sauvegarder dans l'historique
          _saveToHistory(state.ktpDataModel);

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailTextRecognition(
                ktpDataModel: state.ktpDataModel,
              ),
            ),
          );
        } else if (state is KtpOnScanError) {
          // Gérer l'échec du scan
          setState(() {
            _isProcessing = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Échec du scan. Veuillez réessayer avec une meilleure qualité d\'image.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        body: FutureBuilder<void>(
          future: _initializeControllerFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              return Stack(
                children: [
                  // Affichage conditionnel : image figée ou prévisualisation caméra
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: _showBoundingBoxes && _capturedImagePath != null
                        ? _buildCapturedImageWithBoundingBoxes()
                        : CameraPreview(_controller),
                  ),

                  // Focus rectangle with pulsing animation
                  _PulsingFocusRectangle(
                    color: _showBoundingBoxes
                        ? (_detectionResult?.isComplete == true ? Colors.green : Colors.orange)
                        : Colors.cyan,
                    active: !_showBoundingBoxes,
                  ),

                  // Instructions dynamiques
                  Positioned(
                    top: MediaQuery.of(context).size.height * 0.045,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        _getInstructionText(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: MediaQuery.of(context).size.width * 0.04,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          shadows: [
                            Shadow(
                              offset: const Offset(1, 1),
                              blurRadius: 3,
                              color: Colors.black.withOpacity(0.7),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Indicateur de détection
                  if (_showBoundingBoxes && _detectionResult != null)
                    Positioned(
                      top: 100,
                      right: 20,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _detectionResult!.isComplete
                                  ? Icons.check_circle
                                  : Icons.warning,
                              color: _detectionResult!.isComplete
                                  ? Colors.green
                                  : Colors.orange,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${_detectionResult!.detectedFieldCount}/4 champs',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                  // Processing indicator
                  if (_isProcessing)
                    const Positioned(
                      bottom: 150,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan),
                        ),
                      ),
                    ),
                ],
              );
            } else {
              return const Center(child: CircularProgressIndicator());
            }
          },
        ),
        floatingActionButton: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: _buildFloatingActionButton(),
        ),
        floatingActionButtonLocation: _showBoundingBoxes
            ? FloatingActionButtonLocation.centerFloat
            : FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  /// Retourne le texte d'instruction approprié selon l'état
  String _getInstructionText() {
    if (_isProcessing) {
      return "Traitement en cours...";
    } else if (_showBoundingBoxes && _detectionResult != null) {
      if (_detectionResult!.isComplete) {
        return "✅ Tous les champs détectés ! Confirmez pour continuer ou reprenez";
      } else {
        return "⚠️ ${_detectionResult!.detectedFieldCount}/4 champs détectés. Confirmez ou reprenez";
      }
    } else {
      return "Positionnez votre CIN dans le cadre et appuyez sur le bouton pour capturer";
    }
  }

  /// Construit le FloatingActionButton selon l'état
  Widget _buildFloatingActionButton() {
    if (_showBoundingBoxes) {
      // Mode bounding boxes : afficher les boutons de confirmation
      return Row(
        key: const ValueKey('confirm-row'),
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Bouton reprendre
          FloatingActionButton(
            heroTag: "retake",
            onPressed: _isProcessing ? null : _retakePhoto,
            backgroundColor: Colors.orange,
            child: const Icon(Icons.refresh),
          ),
          // Bouton confirmer
          FloatingActionButton(
            heroTag: "confirm",
            onPressed: _isProcessing ? null : _processFinalOcr,
            backgroundColor: _detectionResult?.isComplete == true
                ? Colors.green
                : Colors.blue,
            child: _isProcessing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.check),
          ),
        ],
      );
    } else {
      // Mode normal : bouton de capture
      return FloatingActionButton(
        key: const ValueKey('capture'),
        onPressed: _isProcessing ? null : _captureAndProcess,
        backgroundColor: _isProcessing ? Colors.grey : Colors.cyan,
        child: _isProcessing
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.camera_alt),
      );
    }
  }

  /// Reprendre la photo (retour au mode capture)
  void _retakePhoto() {
    _cleanupAndReset();
  }

  /// Construit l'affichage de l'image capturée avec les bounding boxes dans le cadre
  Widget _buildCapturedImageWithBoundingBoxes() {
    if (_capturedImagePath == null || _detectionResult == null) {
      return Container(color: Colors.black);
    }

    return Stack(
      children: [
        // Image figée en arrière-plan
        Positioned.fill(
          child: Image.file(
            File(_capturedImagePath!),
            fit: BoxFit.cover,
          ),
        ),
        // Overlay personnalisé pour bounding boxes dans le cadre seulement
        Positioned.fill(
          child: _FrameBoundingBoxOverlay(
            detectionResult: _detectionResult!,
            // Maintenant la détection se fait sur l'image découpée, donc les coordonnées
            // sont déjà relatives au cadre
            imageSize: const Size(1, 1), // Taille normalisée
          ),
        ),
      ],
    );
  }

  /// Découpe l'image pour ne garder que la zone du cadre de la CIN
  Future<File?> _cropImageToFrame(File originalImage) async {
    try {
      // Importer la bibliothèque image pour le traitement
      final bytes = await originalImage.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        if (kDebugMode) {
          print('❌ Impossible de décoder l\'image');
        }
        return null;
      }

      // Calculer les dimensions du cadre par rapport à l'image
      final imageWidth = image.width;
      final imageHeight = image.height;

      // Calculer la zone du cadre (même logique que dans l'interface)
      // Le cadre fait 40% de la hauteur avec un aspect ratio de 1.56:1
      final frameHeight = (imageHeight * 0.4).round();
      final frameWidth = (frameHeight * 1.56).round();
      final frameLeft = ((imageWidth - frameWidth) / 2).round();
      final frameTop = ((imageHeight - frameHeight) / 2).round();

      // S'assurer que les coordonnées sont dans les limites
      final cropLeft = frameLeft.clamp(0, imageWidth - 1);
      final cropTop = frameTop.clamp(0, imageHeight - 1);
      final cropWidth = frameWidth.clamp(1, imageWidth - cropLeft);
      final cropHeight = frameHeight.clamp(1, imageHeight - cropTop);

      if (kDebugMode) {
        print('🔲 Découpage: ${cropLeft}x${cropTop} - ${cropWidth}x${cropHeight}');
        print('📐 Image originale: ${imageWidth}x${imageHeight}');
      }

      // Découper l'image
      final croppedImage = img.copyCrop(
        image,
        x: cropLeft,
        y: cropTop,
        width: cropWidth,
        height: cropHeight,
      );

      // Sauvegarder l'image découpée
      final croppedPath = '${originalImage.path}_cropped.jpg';
      final croppedFile = File(croppedPath);
      await croppedFile.writeAsBytes(img.encodeJpg(croppedImage));

      if (kDebugMode) {
        print('✂️ Image découpée sauvegardée: $croppedPath');
      }

      return croppedFile;

    } catch (e) {
      if (kDebugMode) {
        print('❌ Erreur lors du découpage: $e');
      }
      return null;
    }
  }

  /// Sauvegarde le résultat du scan dans l'historique
  Future<void> _saveToHistory(dynamic ktpDataModel) async {
    try {
      final scanHistory = ScanHistoryModel.fromKtpData(
        nom: ktpDataModel.namaLengkap ?? '',
        prenom: ktpDataModel.nom ?? '',
        dateNaissance: ktpDataModel.tanggalLahir ?? '',
        cin: ktpDataModel.cin ?? '',
        imagePath: _capturedImagePath,
      );

      await HistoryService.addToHistory(scanHistory);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Erreur lors de la sauvegarde dans l\'historique: $e');
      }
    }
  }
}

// Pulsing focus rectangle wrapper
class _PulsingFocusRectangle extends StatefulWidget {
  final Color? color;
  final bool active;
  const _PulsingFocusRectangle({Key? key, this.color, this.active = true}) : super(key: key);

  @override
  State<_PulsingFocusRectangle> createState() => _PulsingFocusRectangleState();
}

class _PulsingFocusRectangleState extends State<_PulsingFocusRectangle> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _scale = Tween<double>(begin: 1.0, end: 1.03).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _opacity = Tween<double>(begin: 0.85, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    if (widget.active) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _PulsingFocusRectangle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Center(
        child: FadeTransition(
          opacity: _opacity,
          child: ScaleTransition(
            scale: _scale,
            child: FocusRectangle(color: widget.color),
          ),
        ),
      ),
    );
  }
}

// Reuse the existing FocusRectangle widget
class FocusRectangle extends StatelessWidget {
  final Color? color;

  const FocusRectangle({Key? key, this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Column(
            children: [
              Flexible(
                flex: 1,
                child: Container(),
              ),
              Padding(
                padding: const EdgeInsets.all(15),
                child: AspectRatio(
                  aspectRatio: (1.56 / 1),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: color ?? Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
              Flexible(
                flex: 1,
                child: Container(),
              )
            ],
          ),
        )
      ],
    );
  }
}

/// Widget personnalisé pour afficher les bounding boxes seulement dans le cadre de la CIN
class _FrameBoundingBoxOverlay extends StatelessWidget {
  final MoroccanDetectionResult detectionResult;
  final Size imageSize;

  const _FrameBoundingBoxOverlay({
    required this.detectionResult,
    required this.imageSize,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculer la zone du cadre (même logique que FocusRectangle)
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;

        // Zone du cadre (aspect ratio 1.56:1 comme une CIN)
        final frameHeight = screenHeight * 0.4; // 40% de la hauteur
        final frameWidth = frameHeight * 1.56; // Ratio CIN
        final frameLeft = (screenWidth - frameWidth) / 2;
        final frameTop = (screenHeight - frameHeight) / 2;

        return Positioned(
          left: frameLeft,
          top: frameTop,
          width: frameWidth,
          height: frameHeight,
          child: CustomPaint(
            painter: _FrameBoundingBoxPainter(
              detectionResult: detectionResult,
              imageSize: imageSize,
              frameSize: Size(frameWidth, frameHeight),
            ),
          ),
        );
      },
    );
  }
}

/// Painter personnalisé pour dessiner les bounding boxes dans le cadre
class _FrameBoundingBoxPainter extends CustomPainter {
  final MoroccanDetectionResult detectionResult;
  final Size imageSize;
  final Size frameSize;

  _FrameBoundingBoxPainter({
    required this.detectionResult,
    required this.imageSize,
    required this.frameSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Maintenant que la détection se fait sur l'image découpée du cadre,
    // les coordonnées des bounding boxes sont déjà relatives au cadre.
    // On utilise directement les coordonnées avec un facteur d'échelle 1:1
    // car l'image découpée a les mêmes proportions que le cadre affiché.

    for (final field in detectionResult.detectedFields) {
      _drawFieldInFrame(canvas, field, 1.0, 1.0);
    }
  }

  void _drawFieldInFrame(Canvas canvas, MoroccanFieldDetection field, double scaleX, double scaleY) {
    // Transformer les coordonnées du bounding box vers le cadre
    final scaledRect = Rect.fromLTRB(
      field.boundingBox.left * scaleX,
      field.boundingBox.top * scaleY,
      field.boundingBox.right * scaleX,
      field.boundingBox.bottom * scaleY,
    );

    // Vérifier que le bounding box est dans les limites du cadre
    if (scaledRect.left < 0 || scaledRect.top < 0 ||
        scaledRect.right > frameSize.width || scaledRect.bottom > frameSize.height) {
      // Si le bounding box dépasse, on l'ajuste
      final clampedRect = Rect.fromLTRB(
        scaledRect.left.clamp(0.0, frameSize.width - 50),
        scaledRect.top.clamp(0.0, frameSize.height - 30),
        scaledRect.right.clamp(50.0, frameSize.width),
        scaledRect.bottom.clamp(30.0, frameSize.height),
      );
      _drawBoundingBox(canvas, clampedRect, field);
    } else {
      _drawBoundingBox(canvas, scaledRect, field);
    }
  }

  void _drawBoundingBox(Canvas canvas, Rect rect, MoroccanFieldDetection field) {
    // Dessiner le rectangle de bounding box
    final paint = Paint()
      ..color = field.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      paint,
    );

    // Dessiner le fond du label
    final labelHeight = 20.0;
    final labelWidth = _calculateLabelWidth(field.label);
    final labelRect = Rect.fromLTWH(
      rect.left,
      rect.top - labelHeight,
      labelWidth,
      labelHeight,
    );

    final labelPaint = Paint()
      ..color = field.color
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(labelRect, const Radius.circular(4)),
      labelPaint,
    );

    // Dessiner le texte du label
    final textPainter = TextPainter(
      text: TextSpan(
        text: field.label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        rect.left + 4,
        rect.top - labelHeight + 2,
      ),
    );
  }

  double _calculateLabelWidth(String label) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    return textPainter.width + 8; // Padding
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
