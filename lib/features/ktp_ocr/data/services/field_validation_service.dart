import '../models/ktp_data_model.dart';
import '../mapper/moroccan_detector.dart';

/// Service de validation des champs détectés par OCR
class FieldValidationService {
  
  /// Résultat de validation d'un champ
  static const double CONFIDENCE_THRESHOLD = 0.7;
  
  /// Valide tous les champs d'un modèle KTP
  static ValidationResult validateKtpData(KtpDataModel data) {
    final errors = <String>[];
    final warnings = <String>[];
    double overallConfidence = 1.0;
    
    // Validation du nom
    final nomValidation = _validateNom(data.nom);
    if (!nomValidation.isValid) {
      errors.add('Nom invalide: ${nomValidation.error}');
      overallConfidence *= 0.5;
    } else if (nomValidation.confidence < CONFIDENCE_THRESHOLD) {
      warnings.add('Nom peu fiable (${(nomValidation.confidence * 100).toInt()}%)');
      overallConfidence *= nomValidation.confidence;
    }
    
    // Validation du prénom
    final prenomValidation = _validatePrenom(data.prenom);
    if (!prenomValidation.isValid) {
      errors.add('Prénom invalide: ${prenomValidation.error}');
      overallConfidence *= 0.5;
    } else if (prenomValidation.confidence < CONFIDENCE_THRESHOLD) {
      warnings.add('Prénom peu fiable (${(prenomValidation.confidence * 100).toInt()}%)');
      overallConfidence *= prenomValidation.confidence;
    }
    
    // Validation de la date de naissance
    final dateValidation = _validateDateNaissance(data.dateNaissance);
    if (!dateValidation.isValid) {
      errors.add('Date de naissance invalide: ${dateValidation.error}');
      overallConfidence *= 0.3;
    } else if (dateValidation.confidence < CONFIDENCE_THRESHOLD) {
      warnings.add('Date de naissance peu fiable (${(dateValidation.confidence * 100).toInt()}%)');
      overallConfidence *= dateValidation.confidence;
    }
    
    // Validation du CIN
    final cinValidation = _validateCin(data.cin);
    if (!cinValidation.isValid) {
      errors.add('CIN invalide: ${cinValidation.error}');
      overallConfidence *= 0.4;
    } else if (cinValidation.confidence < CONFIDENCE_THRESHOLD) {
      warnings.add('CIN peu fiable (${(cinValidation.confidence * 100).toInt()}%)');
      overallConfidence *= cinValidation.confidence;
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      confidence: overallConfidence,
      errors: errors,
      warnings: warnings,
      needsRescan: errors.isNotEmpty || overallConfidence < CONFIDENCE_THRESHOLD,
    );
  }
  
  /// Valide un nom marocain
  static FieldValidationResult _validateNom(String? nom) {
    if (nom == null || nom.isEmpty) {
      return FieldValidationResult(
        isValid: false,
        confidence: 0.0,
        error: 'Nom vide ou manquant',
      );
    }
    
    // Vérifications de base
    if (nom.length < 2) {
      return FieldValidationResult(
        isValid: false,
        confidence: 0.2,
        error: 'Nom trop court',
      );
    }
    
    if (nom.length > 30) {
      return FieldValidationResult(
        isValid: false,
        confidence: 0.3,
        error: 'Nom trop long',
      );
    }
    
    // Vérifier qu'il ne contient pas de chiffres
    if (RegExp(r'\d').hasMatch(nom)) {
      return FieldValidationResult(
        isValid: false,
        confidence: 0.1,
        error: 'Le nom ne peut pas contenir de chiffres',
      );
    }
    
    // Vérifier qu'il ne s'agit pas d'une date
    if (containsFrenchDate(nom)) {
      return FieldValidationResult(
        isValid: false,
        confidence: 0.0,
        error: 'Détecté comme date au lieu d\'un nom',
      );
    }
    
    // Vérifier qu'il ne s'agit pas d'un CIN
    if (containsMoroccanCin(nom)) {
      return FieldValidationResult(
        isValid: false,
        confidence: 0.0,
        error: 'Détecté comme CIN au lieu d\'un nom',
      );
    }
    
    // Calculer la confiance basée sur les caractéristiques
    double confidence = 1.0;
    
    // Réduire la confiance si trop de caractères spéciaux
    final specialChars = RegExp(r'[^A-ZÀ-ÿ\s-]').allMatches(nom).length;
    if (specialChars > 0) {
      confidence *= (1.0 - (specialChars * 0.2));
    }
    
    // Réduire la confiance si trop court ou trop long
    if (nom.length < 3) confidence *= 0.7;
    if (nom.length > 20) confidence *= 0.8;
    
    return FieldValidationResult(
      isValid: true,
      confidence: confidence.clamp(0.0, 1.0),
    );
  }
  
  /// Valide un prénom marocain
  static FieldValidationResult _validatePrenom(String? prenom) {
    // Utiliser la même logique que pour le nom
    return _validateNom(prenom);
  }
  
  /// Valide une date de naissance
  static FieldValidationResult _validateDateNaissance(String? date) {
    if (date == null || date.isEmpty) {
      return FieldValidationResult(
        isValid: false,
        confidence: 0.0,
        error: 'Date de naissance vide ou manquante',
      );
    }
    
    // Utiliser la validation stricte des dates
    if (!isValidFrenchDate(date)) {
      return FieldValidationResult(
        isValid: false,
        confidence: 0.2,
        error: 'Format de date invalide ou date incohérente',
      );
    }
    
    // Vérifications supplémentaires pour la date de naissance
    try {
      final parts = date.split('.');
      final year = int.parse(parts[2]);
      final currentYear = DateTime.now().year;
      
      // Vérifier que c'est une date de naissance plausible
      if (year > currentYear - 16) {
        return FieldValidationResult(
          isValid: false,
          confidence: 0.3,
          error: 'Date de naissance trop récente (moins de 16 ans)',
        );
      }
      
      if (year < currentYear - 100) {
        return FieldValidationResult(
          isValid: false,
          confidence: 0.4,
          error: 'Date de naissance trop ancienne (plus de 100 ans)',
        );
      }
      
      return FieldValidationResult(
        isValid: true,
        confidence: 1.0,
      );
    } catch (e) {
      return FieldValidationResult(
        isValid: false,
        confidence: 0.1,
        error: 'Erreur lors de l\'analyse de la date',
      );
    }
  }
  
  /// Valide un numéro CIN marocain
  static FieldValidationResult _validateCin(String? cin) {
    if (cin == null || cin.isEmpty) {
      return FieldValidationResult(
        isValid: false,
        confidence: 0.0,
        error: 'CIN vide ou manquant',
      );
    }
    
    // Format CIN marocain: 1 lettre + 6-9 chiffres
    final cinPattern = RegExp(r'^[A-Z]\d{6,9}$');
    if (!cinPattern.hasMatch(cin)) {
      return FieldValidationResult(
        isValid: false,
        confidence: 0.3,
        error: 'Format CIN invalide (doit être: 1 lettre + 6-9 chiffres)',
      );
    }
    
    // Vérifications supplémentaires
    if (cin.length < 7 || cin.length > 10) {
      return FieldValidationResult(
        isValid: false,
        confidence: 0.4,
        error: 'Longueur CIN invalide',
      );
    }
    
    return FieldValidationResult(
      isValid: true,
      confidence: 1.0,
    );
  }
}

/// Résultat de validation d'un champ individuel
class FieldValidationResult {
  final bool isValid;
  final double confidence;
  final String? error;
  
  const FieldValidationResult({
    required this.isValid,
    required this.confidence,
    this.error,
  });
}

/// Résultat de validation globale
class ValidationResult {
  final bool isValid;
  final double confidence;
  final List<String> errors;
  final List<String> warnings;
  final bool needsRescan;
  
  const ValidationResult({
    required this.isValid,
    required this.confidence,
    required this.errors,
    required this.warnings,
    required this.needsRescan,
  });
  
  /// Retourne un message de résumé pour l'utilisateur
  String get summaryMessage {
    if (isValid && confidence > 0.8) {
      return 'Données validées avec succès (${(confidence * 100).toInt()}% de confiance)';
    } else if (isValid && confidence > 0.6) {
      return 'Données acceptables mais avec quelques incertitudes (${(confidence * 100).toInt()}% de confiance)';
    } else if (needsRescan) {
      return 'Données insuffisantes ou incorrectes. Nouveau scan recommandé.';
    } else {
      return 'Erreurs détectées dans les données.';
    }
  }
}
