import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_ml_kit/features/ktp_ocr/presentation/widgets/moroccan_camera_preview.dart';
import 'history_page.dart';

class MoroccanTextRecognition extends StatefulWidget {
  final CameraDescription cameraDescription;
  const MoroccanTextRecognition({Key? key, required this.cameraDescription})
      : super(key: key);

  @override
  State<MoroccanTextRecognition> createState() => _MoroccanTextRecognitionState();
}

class _MoroccanTextRecognitionState extends State<MoroccanTextRecognition> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ETAFAT_OCR"),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              _showInfoDialog(context);
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: MoroccanCameraPreview(cameraDescription: widget.cameraDescription),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Moroccan ID Scanner"),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "This scanner is optimized for Moroccan National ID Cards (Carte d'Identité Nationale).",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text("Target Fields:"),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.circle, color: Colors.red, size: 12),
                  SizedBox(width: 8),
                  Text("Nom (Last Name)"),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.circle, color: Colors.blue, size: 12),
                  SizedBox(width: 8),
                  Text("Prénom (First Name)"),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.circle, color: Colors.green, size: 12),
                  SizedBox(width: 8),
                  Text("Date de naissance (Date of Birth)"),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.circle, color: Colors.orange, size: 12),
                  SizedBox(width: 8),
                  Text("CIN (National ID Number)"),
                ],
              ),
              SizedBox(height: 16),
              Text(
                "Tips:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text("• Ensure good lighting"),
              Text("• Keep the ID card flat and stable"),
              Text("• Position the card within the frame"),
              Text("• Wait for all fields to be detected (green checkmark)"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("Got it"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Colors.teal,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo de l'application
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'lib/logo.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.document_scanner,
                          size: 40,
                          color: Colors.teal,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'ETAFAT_OCR',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Scanner de CIN Marocaine',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt, color: Colors.teal),
            title: const Text('Scanner OCR'),
            subtitle: const Text('Scanner avec la caméra'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.history, color: Colors.teal),
            title: const Text('Historique'),
            subtitle: const Text('Voir les scans précédents'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryPage()),
              );
            },
          ),

          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline, color: Colors.teal),
            title: const Text('À propos'),
            onTap: () {
              Navigator.pop(context);
              _showInfoDialog(context);
            },
          ),
        ],
      ),
    );
  }
}
