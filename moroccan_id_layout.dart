import 'package:flutter/material.dart';

// Represents a field on the ID card.
class IdField {
  final String key;
  final Rect targetRect; // Predefined position

  IdField({required this.key, required this.targetRect});
}

// Defines the standard layout of a Moroccan ID card.
// The Rect values are relative (0.0 to 1.0) to the size of the camera preview.
// These are example values and should be calibrated for your specific UI.
class MoroccanIdLayout {
  static final Map<String, IdField> fields = {
    // CIN : En bas à gauche, sous la photo
    'cin': IdField(
      key: 'cin',
      targetRect: const Rect.fromLTWH(0.05, 0.75, 0.25, 0.06),
    ),
    // Nom : À droite de la photo, première ligne de texte principal
    'nom': IdField(
      key: 'nom',
      targetRect: const Rect.fromLTWH(0.35, 0.45, 0.35, 0.06),
    ),
    // Prénom : À droite de la photo, deuxième ligne de texte principal
    'prenom': IdField(
      key: 'prenom',
      targetRect: const Rect.fromLTWH(0.35, 0.52, 0.35, 0.06),
    ),
    // Date de naissance : À droite de la photo, troisième ligne
    'dateNaissance': IdField(
      key: 'dateNaissance',
      targetRect: const Rect.fromLTWH(0.35, 0.59, 0.25, 0.06),
    ),
    // Add other Moroccan ID fields here
  };

  static IdField? getNearestField(Rect box, Size previewSize) {
    final boxCenter = box.center;
    // Find the closest predefined field center to the dragged box center
    return fields.values.fold<IdField?>(null, (previousValue, field) {
      if (previousValue == null) return field;
      final prevDistance = (boxCenter - (field.targetRect.center.scale(previewSize.width, previewSize.height))).distance;
      final newDistance = (boxCenter - (previousValue.targetRect.center.scale(previewSize.width, previewSize.height))).distance;
      return newDistance < prevDistance ? previousValue : field;
    });
  }
}