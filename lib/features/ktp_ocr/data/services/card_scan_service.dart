import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import '../models/ktp_data_model.dart';
import '../models/property_model.dart';
import '../datasource/moroccan_ocr_datasource_impl.dart';
import 'local_property_service.dart';

class CardScanService {
  final MoroccanOcrDataSourceImpl ocrDataSource;

  CardScanService({required this.ocrDataSource});

  Future<Either<String, PropertyData>> processCard({
    required File imageFile,
    required Function(String) onStatusUpdate,
  }) async {
    try {
      onStatusUpdate('Analyse de la carte d\'identité...');
      
      // Traitement OCR de l'image
      final detectionResult = await ocrDataSource.executeWithBoundingBoxes(imageFile);
      
      return detectionResult.fold(
        (failure) => Left(failure.toString()),
        (detection) async {
          if (!detection.isComplete) {
            return const Left('Scan incomplet. Veuillez réessayer.');
          }

          onStatusUpdate('Recherche des propriétés...');
          
          // Recherche des propriétés avec le CNI détecté
          final String? cni = detection.detectedFields
              .firstWhere((f) => f.label == 'CNI', orElse: () => detection.detectedFields.first)
              .value;
              
          if (cni == null || cni.isEmpty) {
            return const Left('Numéro CNI non détecté');
          }

          try {
            final PropertyData? propertyData = await LocalPropertyService.scanCardId(
              cni: cni,
              onStatusUpdate: onStatusUpdate,
            );

            if (propertyData == null) {
              return const Left('Aucune propriété trouvée pour cette carte');
            }

            return Right(propertyData);
          } catch (e) {
            if (kDebugMode) {
              print('Erreur lors de la recherche des propriétés: $e');
            }
            return Left('Erreur lors de la recherche des propriétés: $e');
          }
        },
      );
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors du traitement de la carte: $e');
      }
      return Left('Erreur lors du traitement de la carte: $e');
    }
  }
}
