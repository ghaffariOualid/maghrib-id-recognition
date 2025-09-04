import 'package:flutter/material.dart';

/// Represents a detected field on a Moroccan ID card with its bounding box and visual properties
class MoroccanFieldDetection {
  final String fieldName;
  final String value;
  final Rect boundingBox;
  final Color color;
  final String label;

  const MoroccanFieldDetection({
    required this.fieldName,
    required this.value,
    required this.boundingBox,
    required this.color,
    required this.label,
  });
}

/// Contains all detection results for a Moroccan ID card with visual information
class MoroccanDetectionResult {
  final String? nom;
  final String? prenom;
  final String? dateNaissance;
  final String? cin;
  
  final List<MoroccanFieldDetection> detectedFields;
  
  const MoroccanDetectionResult({
    this.nom,
    this.prenom,
    this.dateNaissance,
    this.cin,
    required this.detectedFields,
  });

  /// Creates a MoroccanDetectionResult with predefined colors for each field type
  factory MoroccanDetectionResult.create({
    String? nom,
    String? prenom,
    String? dateNaissance,
    String? cin,
    Rect? nomRect,
    Rect? prenomRect,
    Rect? dateNaissanceRect,
    Rect? cinRect,
  }) {
    List<MoroccanFieldDetection> fields = [];

    if (nom != null && nom.isNotEmpty && nomRect != null) {
      fields.add(MoroccanFieldDetection(
        fieldName: 'nom',
        value: nom,
        boundingBox: nomRect,
        color: Colors.red,
        label: 'Nom',
      ));
    }

    if (prenom != null && prenom.isNotEmpty && prenomRect != null) {
      fields.add(MoroccanFieldDetection(
        fieldName: 'prenom',
        value: prenom,
        boundingBox: prenomRect,
        color: Colors.blue,
        label: 'Prénom',
      ));
    }

    if (dateNaissance != null && dateNaissance.isNotEmpty && dateNaissanceRect != null) {
      fields.add(MoroccanFieldDetection(
        fieldName: 'dateNaissance',
        value: dateNaissance,
        boundingBox: dateNaissanceRect,
        color: Colors.green,
        label: 'Date de naissance',
      ));
    }

    if (cin != null && cin.isNotEmpty && cinRect != null) {
      fields.add(MoroccanFieldDetection(
        fieldName: 'cin',
        value: cin,
        boundingBox: cinRect,
        color: Colors.orange,
        label: 'CIN',
      ));
    }

    return MoroccanDetectionResult(
      nom: nom,
      prenom: prenom,
      dateNaissance: dateNaissance,
      cin: cin,
      detectedFields: fields,
    );
  }

  /// Returns true if all required Moroccan ID fields are detected
  bool get isComplete {
    return nom != null && nom!.isNotEmpty &&
           prenom != null && prenom!.isNotEmpty &&
           dateNaissance != null && dateNaissance!.isNotEmpty &&
           cin != null && cin!.isNotEmpty;
  }

  /// Returns the number of successfully detected fields
  int get detectedFieldCount => detectedFields.length;

  /// Returns a field detection by field name
  MoroccanFieldDetection? getFieldByName(String fieldName) {
    try {
      return detectedFields.firstWhere((field) => field.fieldName == fieldName);
    } catch (e) {
      return null;
    }
  }
}
