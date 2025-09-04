import 'dart:io';
import 'dart:ui';

import 'package:dartz/dartz.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;

import '../../../../core/error/failures.dart';
import '../models/ktp_data_model.dart'; // Nous réutilisons votre modèle existant

/// Une source de données pour extraire le texte d'une carte d'identité marocaine.
/// Cette implémentation utilise les boîtes de délimitation ajustées par l'utilisateur pour une extraction ciblée.
class MoroccanIdOcrDataSource {
  final TextRecognizer textRecognizer;

  MoroccanIdOcrDataSource({required this.textRecognizer});

  /// Traite un fichier image pour extraire les données de la carte d'identité en utilisant les boîtes ajustées.
  ///
  /// [fileImage]: Le fichier image de la carte d'identité.
  /// [adjustedBoxes]: Une carte où les clés sont les noms des champs (ex: 'nom', 'prenom')
  /// et les valeurs sont les boîtes de délimitation RELATIVES (0.0-1.0) pour ces champs.
  Future<Either<Failures, KtpDataModel>> execute(
      File fileImage, Map<String, Rect> adjustedBoxes) async {
    try {
      final inputImage = InputImage.fromFile(fileImage);
      final recognizedText = await textRecognizer.processImage(inputImage);

      // Obtenir la taille de l'image en lisant le fichier
      final bytes = await fileImage.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) {
        return Left(ServerFailure());
      }
      final imageSize = Size(image.width.toDouble(), image.height.toDouble());

      final Map<String, String> extractedData = {};

      // Convertir les boîtes relatives ajustées en boîtes de pixels absolues
      final absoluteBoxes = adjustedBoxes.map((key, relRect) {
        return MapEntry(
            key,
            Rect.fromLTWH(
              relRect.left * imageSize.width,
              relRect.top * imageSize.height,
              relRect.width * imageSize.width,
              relRect.height * imageSize.height,
            ));
      });

      // Itérer sur chaque champ que nous voulons extraire
      for (var fieldEntry in absoluteBoxes.entries) {
        final fieldKey = fieldEntry.key;
        final fieldBox = fieldEntry.value;
        String fieldValue = "";

        // Trouver tous les blocs de texte qui se trouvent à l'intérieur de la boîte de ce champ
        for (var block in recognizedText.blocks) {
          // On vérifie si la boîte du texte chevauche la boîte du champ. C'est plus robuste.
          if (fieldBox.overlaps(block.boundingBox)) {
            fieldValue += block.text + ' ';
          }
        }
        extractedData[fieldKey] = fieldValue.trim();
      }

      print("--- Données extraites avec les boîtes ajustées ---");
      print(extractedData);

      // Créer le modèle avec les données extraites
      final result = KtpDataModel(
        // Champs marocains
        cin: extractedData['cin'] ?? '',
        nom: extractedData['nom'] ?? '',
        prenom: extractedData['prenom'] ?? '',
        dateNaissance: extractedData['dateNaissance'] ?? '',

        // Champs compatibilité (vides pour CIN marocaine)
        nik: extractedData['cin'] ?? '',
        namaLengkap: '${extractedData['prenom'] ?? ''} ${extractedData['nom'] ?? ''}'.trim(),
        tempatLahir: '',
        tanggalLahir: extractedData['dateNaissance'] ?? '',
        jenisKelamin: '',
        golDarah: '',
        alamatFull: '',
        alamat: '',
        rtrw: '',
        kelDesa: '',
        kecamatan: '',
        agama: '',
        statusPerkawinan: '',
        pekerjaan: '',
        kewarganegaraan: '',
        berlakuHingga: '',
      );

      return Right(result);
    } catch (e) {
      print("Erreur pendant le traitement OCR avec les boîtes ajustées: $e");
      return Left(ServerFailure());
    }
  }
}