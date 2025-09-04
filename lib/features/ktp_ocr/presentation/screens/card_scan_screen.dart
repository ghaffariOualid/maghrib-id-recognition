import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import '../../data/models/property_model.dart';
import '../../data/services/local_property_service.dart';
import '../bloc/ktp_ocr_cubit.dart';
import '../widgets/moroccan_camera_preview.dart';
import 'property_map_screen.dart';

class CardScanScreen extends StatefulWidget {
  final CameraDescription cameraDescription;

  const CardScanScreen({
    Key? key,
    required this.cameraDescription,
  }) : super(key: key);

  @override
  State<CardScanScreen> createState() => _CardScanScreenState();
}

class _CardScanScreenState extends State<CardScanScreen> {
  late final KtpOcrCubit _ocrCubit;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _ocrCubit = BlocProvider.of<KtpOcrCubit>(context);
  }

  void _showError(String message) {
    setState(() {
      _statusMessage = message;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _processScannedImage(File imageFile) async {
    setState(() {
      _statusMessage = 'Traitement de l\'image...';
    });

    _ocrCubit.scanKtp(imageFile);

    // Wait for the state to change
    await for (final state in _ocrCubit.stream) {
      if (state is KtpOnScanSuccess) {
        if (mounted) {
          // Find property using CIN number from scanned card
          final propertyService = LocalPropertyService();
          final property = await propertyService.findProperty(
            (prop) => prop.cni == state.ktpDataModel.cin,
          );
          
          if (property != null) {
            Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 350),
                pageBuilder: (_, __, ___) => PropertyMapScreen(propertyData: property),
                transitionsBuilder: (_, animation, __, child) {
                  final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
                  return FadeTransition(opacity: curved, child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(curved),
                    child: child,
                  ));
                },
              ),
            );
          } else {
            _showError('Aucune propriété trouvée pour ce CIN');
          }
        }
        break;
      } else if (state is KtpOnScanError) {
        _showError('Erreur lors du scan de la carte');
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan de Carte'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<KtpOcrCubit, KtpOcrState>(
        builder: (context, state) {
          return Stack(
            children: [
              // Camera Preview avec callback
              Positioned.fill(
                child: MoroccanCameraPreview(
                  cameraDescription: widget.cameraDescription,
                  onImageCaptured: _processScannedImage,
                ),
              ),

              // Status Message animé
              if (_statusMessage.isNotEmpty)
                Positioned(
                  bottom: 100,
                  left: 16,
                  right: 16,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: Container(
                      key: ValueKey(_statusMessage),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _statusMessage.contains('Erreur')
                            ? Colors.red[50]
                            : Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _statusMessage.contains('Erreur')
                              ? Colors.red[200]!
                              : Colors.blue[200]!,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            offset: const Offset(0, 6),
                            blurRadius: 12,
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: Icon(
                              _statusMessage.contains('Erreur') ? Icons.error : Icons.info,
                              key: ValueKey(_statusMessage.contains('Erreur')),
                              color: _statusMessage.contains('Erreur')
                                  ? Colors.red[600]
                                  : Colors.blue[600],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _statusMessage,
                              style: TextStyle(
                                color: _statusMessage.contains('Erreur')
                                    ? Colors.red[700]
                                    : Colors.blue[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Loading Indicator
              if (state is KtpOnLoading)
                Container(
                  color: Colors.black.withOpacity(0.5),
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
