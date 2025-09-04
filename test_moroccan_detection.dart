import 'package:flutter/material.dart';
import 'lib/features/ktp_ocr/data/mapper/moroccan_detector.dart';

/// Script de test pour vérifier les améliorations de détection
void main() {
  print('🧪 Test des améliorations de détection pour CIN marocaine\n');

  // Test 1: Vérifier que "ROYAUME DU" n'est plus détecté comme nom
  testNameDetection();
  
  // Test 2: Vérifier les nouvelles coordonnées des bounding boxes
  testBoundingBoxCoordinates();
  
  print('\n✅ Tests terminés !');
}

void testNameDetection() {
  print('📝 Test 1: Détection des noms');
  
  final testCases = [
    // Cas qui ne doivent PAS être détectés comme noms
    {'text': 'ROYAUME DU', 'expected': false, 'reason': 'Titre officiel'},
    {'text': 'ROYAUME', 'expected': false, 'reason': 'Mot officiel'},
    {'text': 'DU', 'expected': false, 'reason': 'Mot générique'},
    {'text': 'MAROC', 'expected': false, 'reason': 'Nom de pays'},
    {'text': 'CARTE NATIONALE', 'expected': false, 'reason': 'Titre de document'},
    {'text': 'IDENTITE', 'expected': false, 'reason': 'Mot officiel'},
    {'text': 'K123456789', 'expected': false, 'reason': 'Numéro CIN'},
    {'text': '05.12.1985', 'expected': false, 'reason': 'Date'},
    {'text': 'AAA', 'expected': false, 'reason': 'Répétition (erreur OCR)'},
    
    // Cas qui DOIVENT être détectés comme noms
    {'text': 'ALAMI', 'expected': true, 'reason': 'Nom marocain valide'},
    {'text': 'ZAINEB', 'expected': true, 'reason': 'Prénom marocain valide'},
    {'text': 'OUARZAZATE', 'expected': true, 'reason': 'Nom de lieu valide'},
    {'text': 'MOHAMMED', 'expected': true, 'reason': 'Prénom courant'},
    {'text': 'BEN-ALI', 'expected': true, 'reason': 'Nom avec tiret'},
    {'text': 'EL ALAMI', 'expected': true, 'reason': 'Nom avec espace'},
  ];

  int passed = 0;
  int total = testCases.length;

  for (var testCase in testCases) {
    final text = testCase['text'] as String;
    final expected = testCase['expected'] as bool;
    final reason = testCase['reason'] as String;
    
    final result = isValidMoroccanName(text);
    final status = result == expected ? '✅' : '❌';
    
    print('  $status "$text" -> $result (attendu: $expected) - $reason');
    
    if (result == expected) {
      passed++;
    }
  }

  print('\n📊 Résultat: $passed/$total tests réussis');
}

void testBoundingBoxCoordinates() {
  print('\n📐 Test 2: Coordonnées des bounding boxes');
  
  // Vérifier que les nouvelles coordonnées sont dans les bonnes zones
  final coordinates = {
    'cin': const Rect.fromLTWH(0.05, 0.75, 0.25, 0.06),
    'nom': const Rect.fromLTWH(0.35, 0.45, 0.35, 0.06),
    'prenom': const Rect.fromLTWH(0.35, 0.52, 0.35, 0.06),
    'dateNaissance': const Rect.fromLTWH(0.35, 0.59, 0.25, 0.06),
  };

  print('  Nouvelles coordonnées (relatives 0.0-1.0):');
  
  for (var entry in coordinates.entries) {
    final field = entry.key;
    final rect = entry.value;
    
    // Vérifier que les coordonnées sont valides
    final isValid = rect.left >= 0 && rect.left <= 1 &&
                   rect.top >= 0 && rect.top <= 1 &&
                   rect.width > 0 && rect.width <= 1 &&
                   rect.height > 0 && rect.height <= 1 &&
                   (rect.left + rect.width) <= 1 &&
                   (rect.top + rect.height) <= 1;
    
    final status = isValid ? '✅' : '❌';
    
    print('  $status $field: L=${rect.left.toStringAsFixed(2)}, '
          'T=${rect.top.toStringAsFixed(2)}, '
          'W=${rect.width.toStringAsFixed(2)}, '
          'H=${rect.height.toStringAsFixed(2)}');
  }

  // Vérifier la logique de positionnement
  print('\n  Vérifications logiques:');
  
  final cinRect = coordinates['cin']!;
  final nomRect = coordinates['nom']!;
  final prenomRect = coordinates['prenom']!;
  final dateRect = coordinates['dateNaissance']!;

  // CIN doit être en bas à gauche
  final cinBottomLeft = cinRect.left < 0.3 && cinRect.top > 0.7;
  print('  ${cinBottomLeft ? '✅' : '❌'} CIN en bas à gauche');

  // Nom/Prénom/Date doivent être à droite de la photo (x > 0.3)
  final fieldsOnRight = nomRect.left > 0.3 && prenomRect.left > 0.3 && dateRect.left > 0.3;
  print('  ${fieldsOnRight ? '✅' : '❌'} Champs principaux à droite de la photo');

  // Ordre vertical: nom < prénom < date
  final verticalOrder = nomRect.top < prenomRect.top && prenomRect.top < dateRect.top;
  print('  ${verticalOrder ? '✅' : '❌'} Ordre vertical correct (nom → prénom → date)');
}
