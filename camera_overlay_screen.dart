import 'dart:io'; // Requis pour File

import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'lib/features/ktp_ocr/data/datasource/moroccan_id_ocr_datasource.dart';
import 'lib/features/ktp_ocr/data/models/ktp_data_model.dart';
import 'widgets/draggable_bounding_box.dart';

class CameraOverlayScreen extends StatefulWidget {
  final File imageFile;

  const CameraOverlayScreen({Key? key, required this.imageFile})
      : super(key: key);

  @override
  State<CameraOverlayScreen> createState() => _CameraOverlayScreenState();
}

class _CameraOverlayScreenState extends State<CameraOverlayScreen> {
  // This would come from your ML Kit text recognition result
  late Map<String, Rect> _detectedBoxes;

  // This will store the user-adjusted positions
  late Map<String, Rect> _adjustedBoxes;

  // Instance de notre nouvelle source de données OCR fiable
  late final MoroccanIdOcrDataSource _ocrDataSource;

  @override
  void initState() {
    super.initState();
    // 1. Initialize with boxes from ML Kit or previously saved positions
    _detectedBoxes = _getInitialBoundingBoxes();
    _adjustedBoxes = Map.from(_detectedBoxes);

    // Initialiser la source de données OCR
    _ocrDataSource = MoroccanIdOcrDataSource(
      textRecognizer: TextRecognizer(script: TextRecognitionScript.latin),
    );
  }

  @override
  void dispose() {
    // Très important pour libérer les ressources natives de ML Kit
    _ocrDataSource.textRecognizer.close();
    super.dispose();
  }

  Map<String, Rect> _getInitialBoundingBoxes() {
    // Coordonnées ajustées pour une CIN marocaine standard
    // Ces coordonnées sont RELATIVES (0.0 à 1.0) par rapport à la taille de l'image
    // Basées sur l'analyse de la structure typique d'une CIN marocaine
    return {
      // CIN : En haut à gauche, sous la photo
      'cin': const Rect.fromLTWH(0.05, 0.75, 0.25, 0.06),

      // Nom : À droite de la photo, première ligne de texte principal
      'nom': const Rect.fromLTWH(0.35, 0.45, 0.35, 0.06),

      // Prénom : À droite de la photo, deuxième ligne de texte principal
      'prenom': const Rect.fromLTWH(0.35, 0.52, 0.35, 0.06),

      // Date de naissance : À droite de la photo, troisième ligne
      'dateNaissance': const Rect.fromLTWH(0.35, 0.59, 0.25, 0.06),
    };
  }

  void _onBoxPositionChanged(String fieldKey, Rect newRelativeRect) {
    setState(() {
      _adjustedBoxes[fieldKey] = newRelativeRect;
    });
    print("Adjusted position for $fieldKey: $newRelativeRect");
  }

  Future<void> _saveAndProcessOcr() async {
    // Afficher un indicateur de chargement
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(child: CircularProgressIndicator());
      },
    );

    // 4. Sauvegarder les positions ajustées pour améliorer la précision future
    print("Utilisation des positions ajustées: $_adjustedBoxes");

    // 6. Utiliser notre nouvelle source de données avec les boîtes ajustées
    final result =
        await _ocrDataSource.execute(widget.imageFile, _adjustedBoxes);

    // Masquer l'indicateur de chargement
    Navigator.of(context).pop();

    result.fold(
      (failure) {
        // Gérer l'échec
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur OCR. Veuillez réessayer.")),
        );
      },
      (data) {
        // Gérer le succès et afficher les résultats
        _showResultsDialog(data);
      },
    );
  }

  void _showResultsDialog(KtpDataModel data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Données Extraites"),
        content: Text('CIN: ${data.cin}\n'
            'Nom: ${data.nom}\n'
            'Prénom: ${data.prenom}\n'
            'Date de Naissance: ${data.dateNaissance}'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("OK")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Adjust Bounding Boxes"),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveAndProcessOcr,
            tooltip: "Sauvegarder et Traiter",
          )
        ],
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        // Utiliser LayoutBuilder pour obtenir la taille réelle du parent pour un positionnement précis
        final Size screenSize =
            Size(constraints.maxWidth, constraints.maxHeight);
        return Stack(
          fit: StackFit.expand,
          children: [
            // Afficher l'image capturée en arrière-plan
            Image.file(
              widget.imageFile,
              fit: BoxFit.cover,
            ),
            ..._detectedBoxes.entries.map((entry) {
              // Convertir les coordonnées relatives en coordonnées absolues pour l'affichage
              final initialAbsoluteRect = Rect.fromLTWH(
                  entry.value.left * screenSize.width,
                  entry.value.top * screenSize.height,
                  entry.value.width * screenSize.width,
                  entry.value.height * screenSize.height);

              // Définir les labels et couleurs pour chaque champ
              String label;
              Color color;
              switch (entry.key) {
                case 'cin':
                  label = 'CIN';
                  color = Colors.orange;
                  break;
                case 'nom':
                  label = 'Nom';
                  color = Colors.red;
                  break;
                case 'prenom':
                  label = 'Prénom';
                  color = Colors.blue;
                  break;
                case 'dateNaissance':
                  label = 'Date de naissance';
                  color = Colors.green;
                  break;
                default:
                  label = entry.key;
                  color = Colors.purple;
              }

              return DraggableBoundingBox(
                  key: ValueKey(entry.key),
                  initialRect: initialAbsoluteRect,
                  previewSize: screenSize,
                  label: label,
                  color: color,
                  onPositionChanged: (newRelativeRect) =>
                      _onBoxPositionChanged(entry.key, newRelativeRect));
            }).toList(),
          ],
        );
      }),
    );
  }
}
