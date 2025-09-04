import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:flutter/material.dart';

import '../../../../core/error/failures.dart';
import 'ktp_ocr_datasource.dart';
import '../mapper/ktp_data_mapper.dart';
import '../models/ktp_data_model.dart';
import '../models/moroccan_detection_result.dart';
import '../mapper/moroccan_detector.dart';

class MoroccanOcrDataSourceImpl extends KtpOcrDataSource {
  final TextRecognizer textRecognizer;

  MoroccanOcrDataSourceImpl({required this.textRecognizer});

  @override
  Future<Either<Failures, KtpDataModel>> execute(File fileImage) async {
    final image = InputImage.fromFile(fileImage);
    final visionText = await textRecognizer.processImage(image);
    
    // Moroccan ID specific fields
    String nomResult = "";
    String prenomResult = "";
    String dateNaissanceResult = "";
    String cinResult = "";
    
    // Keep existing fields for compatibility
    String nikResult = "";
    String nameResult = "";
    String tempatLahirResult = "";
    String tglLahirResult = "";

    // Collections pour l'analyse directe
    List<Map<String, dynamic>> allTextElements = [];
    List<String> potentialNames = [];
    List<String> potentialDates = [];
    List<String> potentialCins = [];

    try {
      // Nouvelle approche: Analyser directement tous les éléments visuels de la CIN
      print("🔍 Analyse directe de la CIN marocaine - Mode capture unique");

      for (int i = 0; i < visionText.blocks.length; i++) {
        for (int j = 0; j < visionText.blocks[i].lines.length; j++) {
          for (int k = 0; k < visionText.blocks[i].lines[j].elements.length; k++) {
            final data = visionText.blocks[i].lines[j].elements[k];
            final text = data.text.trim();

            if (text.isNotEmpty) {
              print("📝 Élément: '$text' à ${data.boundingBox.center}");

              // Stocker tous les éléments avec leurs positions
              allTextElements.add({
                'text': text,
                'boundingBox': data.boundingBox,
                'blockIndex': i,
                'lineIndex': j,
                'elementIndex': k,
                'center': data.boundingBox.center,
              });

              // Détecter directement les valeurs par leur format/contenu

              // 1. Détecter les numéros CIN (format: lettres + chiffres)
              if (containsMoroccanCin(text)) {
                String cleanCin = normalizeMoroccanCin(text);
                if (cleanCin.isNotEmpty && cleanCin.length >= 6) {
                  potentialCins.add(cleanCin);
                  cinResult = cleanCin;
                  print("🆔 CIN détecté: '$cleanCin' de '$text'");
                }
              }

              // 2. Détecter les dates (format français: DD.MM.YYYY)
              if (containsFrenchDate(text)) {
                String cleanDate = normalizeFrenchDate(text);
                if (cleanDate.isNotEmpty) {
                  potentialDates.add(cleanDate);
                  print("📅 Date détectée: '$cleanDate' de '$text'");

                  // Logique pour distinguer date de naissance vs date d'expiration
                  // Date de naissance : généralement dans les années 1900-2010
                  // Date d'expiration : généralement dans les années 2020-2040

                  // Gérer les formats DD/MM/YYYY et DD.MM.YYYY
                  String yearStr = '';
                  if (cleanDate.contains('/')) {
                    yearStr = cleanDate.split('/').last;
                  } else if (cleanDate.contains('.')) {
                    yearStr = cleanDate.split('.').last;
                  }

                  int year = int.tryParse(yearStr) ?? 0;
                  if (year >= 1900 && year <= 2010) {
                    dateNaissanceResult = cleanDate;
                    print("🎂 Date de NAISSANCE identifiée: '$cleanDate'");
                  } else if (year >= 2020 && year <= 2040) {
                    print("⏰ Date d'expiration ignorée: '$cleanDate'");
                  } else {
                    // Si l'année n'est pas dans les plages attendues, c'est probablement une date de naissance
                    dateNaissanceResult = cleanDate;
                    print("📅 Date assignée par défaut: '$cleanDate'");
                  }
                }
              }

              // 3. Détecter les noms potentiels avec contraintes strictes
              if (isValidMoroccanNameStrict(text)) {
                String cleanName = normalizeMoroccanName(text);
                if (cleanName.isNotEmpty && cleanName.length >= 2) {
                  potentialNames.add(cleanName);
                  print("👤 Nom potentiel: '$cleanName' de '$text'");
                }
              }
            }
          }
        }
      }

      print("📊 Éléments détectés - Noms: ${potentialNames.length}, Dates: ${potentialDates.length}, CINs: ${potentialCins.length}");
    } catch (e) {
      print("❌ Erreur lors de l'analyse: $e");
      return left(ServerFailure());
    }

    try {
      // SOLUTION INTELLIGENTE : Détecter les vrais noms marocains DIRECTEMENT
      print("🧠 Phase d'attribution intelligente des champs...");
      
      String detectedNom = '';
      String detectedPrenom = '';
      
      // SOLUTION DURABLE : Détection intelligente automatique des noms
      List<Map<String, dynamic>> candidateNames = [];

      for (var element in allTextElements) {
        String text = element['text'].toString().toUpperCase();

        // Analyser chaque élément pour déterminer s'il s'agit d'un nom probable
        if (isProbableMoroccanName(text, element)) {
          candidateNames.add({
            'text': text,
            'element': element,
            'score': calculateNameScore(text, element),
            'position': element['center'] as Offset,
          });
          print("🎯 Nom candidat détecté: '$text' (score: ${calculateNameScore(text, element)})");
        }
      }

      // Trier les candidats par score (meilleur score en premier)
      candidateNames.sort((a, b) => b['score'].compareTo(a['score']));

      // Filtrer pour garder seulement les meilleurs candidats
      List<Map<String, dynamic>> bestCandidates = candidateNames
          .where((candidate) => candidate['score'] >= 70) // Score minimum de 70%
          .take(4) // Maximum 4 candidats
          .toList();

      if (bestCandidates.length >= 2) {
        // Trier par position verticale (haut vers bas)
        bestCandidates.sort((a, b) {
          Offset posA = a['position'] as Offset;
          Offset posB = b['position'] as Offset;
          return posA.dy.compareTo(posB.dy);
        });

        // Attribution intelligente basée sur la position
        prenomResult = bestCandidates[0]['text']; // Premier nom (plus haut) = prénom
        nomResult = bestCandidates[1]['text'];    // Deuxième nom = nom de famille

        print("🎯 Attribution automatique - Prénom: '$prenomResult', Nom: '$nomResult'");
        detectedPrenom = prenomResult;
        detectedNom = nomResult;
      } else if (bestCandidates.length == 1) {
        // Si un seul nom de qualité, l'attribuer au prénom
        prenomResult = bestCandidates[0]['text'];
        detectedPrenom = prenomResult;
        print("🎯 Un seul nom de qualité détecté: '$prenomResult'");
      }
      
      // Si nous avons trouvé les vrais noms, les utiliser directement
      if (detectedNom.isNotEmpty || detectedPrenom.isNotEmpty) {
        print("✅ Vrais noms marocains détectés et appliqués directement !");
      } else {
        print("🔄 Fallback à la logique de position...");
        
        // Trier les noms potentiels par position (de haut en bas, de gauche à droite)
        potentialNames.sort((a, b) {
          // Trouver les éléments correspondants pour obtenir leurs positions
          var elementA = allTextElements.firstWhere((e) => normalizeMoroccanName(e['text']) == a, orElse: () => {});
          var elementB = allTextElements.firstWhere((e) => normalizeMoroccanName(e['text']) == b, orElse: () => {});

          if (elementA.isEmpty || elementB.isEmpty) return 0;

          var centerA = elementA['center'] as Offset;
          var centerB = elementB['center'] as Offset;

          // Trier d'abord par Y (haut vers bas), puis par X (gauche vers droite)
          int yComparison = centerA.dy.compareTo(centerB.dy);
          if (yComparison != 0) return yComparison;
          return centerA.dx.compareTo(centerB.dx);
        });

        // Attribution des noms selon la logique de la CIN marocaine
        if (potentialNames.isNotEmpty) {
          // Sur une CIN marocaine, généralement:
          // - Le nom de famille (Nom) apparaît en premier
          // - Le prénom apparaît après

          if (potentialNames.length >= 2) {
            // Prendre les deux premiers noms les plus probables
            nomResult = potentialNames[0];
            prenomResult = potentialNames[1];
            print("✅ Attribution: Nom='$nomResult', Prénom='$prenomResult'");
          } else if (potentialNames.length == 1) {
            // Si un seul nom, l'attribuer au nom de famille
            nomResult = potentialNames[0];
            print("✅ Attribution: Nom='$nomResult' (un seul nom détecté)");
          }
        }
      }

      // Validation finale et nettoyage
      if (nomResult.isEmpty && prenomResult.isEmpty) {
        print("⚠️ Aucun nom détecté, tentative de récupération...");

        // Recherche plus permissive pour les noms
        for (var element in allTextElements) {
          String text = element['text'];
          if (text.length >= 2 &&
              text.toUpperCase() == text &&
              !RegExp(r'\d').hasMatch(text) &&
              !text.contains('.') &&
              !text.contains(':')) {

            if (nomResult.isEmpty) {
              nomResult = normalizeMoroccanName(text);
              print("🔄 Nom récupéré: '$nomResult'");
            } else if (prenomResult.isEmpty) {
              prenomResult = normalizeMoroccanName(text);
              print("🔄 Prénom récupéré: '$prenomResult'");
              break;
            }
          }
        }
      }

      print("📋 Résultats finaux - Nom: '$nomResult', Prénom: '$prenomResult', Date: '$dateNaissanceResult', CIN: '$cinResult'");
    } catch (e) {
      print("❌ Erreur lors de l'attribution: $e");
      return left(ServerFailure());
    }

    // Map Moroccan fields to existing structure for compatibility
    nameResult = "$prenomResult $nomResult".trim();
    tglLahirResult = dateNaissanceResult;
    nikResult = cinResult;

    final result = KtpDataEntityMapper.from(
        namaLengkap: nameResult,
        tanggalLahir: tglLahirResult,
        alamatFull: "",
        agama: "",
        statusPerkawinan: "",
        pekerjaan: "",
        nik: nikResult,
        kewarganegaraan: "",
        golDarah: "",
        tempatLahir: tempatLahirResult,
        berlakuHingga: "",
        jenisKelamin: "",
        alamat: "",
        kecamatan: "",
        kelDesa: "",
        rtrw: "",
        // Moroccan specific fields
        nom: nomResult,
        prenom: prenomResult,
        dateNaissance: dateNaissanceResult,
        cin: cinResult);

    return right(result);
  }

  /// Validation stricte pour les noms marocains (contraintes renforcées)
  bool isValidMoroccanNameStrict(String text) {
    final cleanText = text.trim();

    // 1. Longueur minimale
    if (cleanText.length < 2) return false;

    // 2. DOIT être entièrement en MAJUSCULES (noms sur CIN marocaine)
    if (cleanText != cleanText.toUpperCase()) return false;

    // 3. NE DOIT PAS contenir de chiffres
    if (RegExp(r'\d').hasMatch(cleanText)) return false;

    // 4. Exclure les mots d'interface et techniques
    final upperText = cleanText.toUpperCase();
    final interfaceWords = [
      'GOOGLE', 'CHATGPT', 'PEUT', 'FAIRE', 'DES', 'ERREURS', 'POSER', 'UNE', 'QUESTION',
      '+OUTILS', 'SPECIMEN', 'VALABLE', 'JUSQAU', 'ENVISAGEZ', 'VÉRIFIER', 'LES', 'INFOMATIONS',
      'IMPO', 'HER', 'ROYAUME', 'MAROC', 'CARTE', 'NATIONALE', 'IDENTITÉ', 'D\'IDENTITÉ','Du','DIDENTITE'
    ];

    for (String excluded in interfaceWords) {
      if (upperText.contains(excluded)) return false;
    }

    // 5. Doit contenir principalement des lettres (au moins 80%)
    final letterCount = RegExp(r'[A-ZÀ-ÿ]').allMatches(cleanText).length;
    final letterRatio = letterCount / cleanText.length;
    if (letterRatio < 0.8) return false;

    // 6. Longueur raisonnable pour un nom marocain (2-15 caractères)
    if (cleanText.length > 15) return false;

    return true;
  }

  /// Méthode pour la compatibilité avec l'interface de détection visuelle
  Future<Either<Failures, MoroccanDetectionResult>> executeWithBoundingBoxes(File fileImage) async {
    // Utiliser la méthode execute existante
    final result = await execute(fileImage);

    return result.fold(
      (failure) => left(failure),
      (ktpData) {
        // Convertir KtpDataModel en MoroccanDetectionResult
        final detectionResult = MoroccanDetectionResult.create(
          nom: ktpData.nom?.isNotEmpty == true ? ktpData.nom : null,
          prenom: ktpData.prenom?.isNotEmpty == true ? ktpData.prenom : null,
          dateNaissance: ktpData.dateNaissance?.isNotEmpty == true ? ktpData.dateNaissance : null,
          cin: ktpData.cin?.isNotEmpty == true ? ktpData.cin : null,
          // Utiliser des rectangles par défaut pour l'affichage
          nomRect: const Rect.fromLTWH(0.35, 0.45, 0.35, 0.06),
          prenomRect: const Rect.fromLTWH(0.35, 0.52, 0.35, 0.06),
          dateNaissanceRect: const Rect.fromLTWH(0.35, 0.59, 0.25, 0.06),
          cinRect: const Rect.fromLTWH(0.05, 0.75, 0.25, 0.06),
        );

        return right(detectionResult);
      },
    );
  }

  /// SOLUTION DURABLE : Analyse intelligente pour déterminer si un texte est probablement un nom
  bool isProbableMoroccanName(String text, Map<String, dynamic> element) {
    final cleanText = text.trim().toUpperCase();

    // 1. Validation de base
    if (cleanText.length < 2 || cleanText.length > 20) return false;

    // 2. Doit être principalement des lettres
    final letterCount = RegExp(r'[A-ZÀ-ÿ]').allMatches(cleanText).length;
    final letterRatio = letterCount / cleanText.length;
    if (letterRatio < 0.7) return false;

    // 3. Pas trop de caractères spéciaux (chiffres, symboles)
    final digitCount = RegExp(r'\d').allMatches(cleanText).length;
    final symbolCount = RegExp(r'[^\w\sÀ-ÿ]').allMatches(cleanText).length;
    if (digitCount > 1 || symbolCount > 2) return false;

    // 4. Exclure les mots officiels et techniques
    final excludedWords = [
      'ROYAUME', 'MAROC', 'CARTE', 'NATIONALE', 'IDENTITÉ', 'DIDENTITE',
      'VALABLE', 'SPECIMEN', 'GOOGLE', 'CHATGPT', 'DU'
    ];

    for (String excluded in excludedWords) {
      if (cleanText.contains(excluded)) return false;
    }

    // 5. Position raisonnable (pas trop en bas ou sur les bords)
    final position = element['center'] as Offset;
    if (position.dy > 400) return false; // Pas trop bas (zone de validité)

    return true;
  }

  /// SOLUTION DURABLE : Calcul du score de probabilité qu'un texte soit un nom
  int calculateNameScore(String text, Map<String, dynamic> element) {
    int score = 0;
    final cleanText = text.trim().toUpperCase();
    final position = element['center'] as Offset;

    // 1. Score de base pour la longueur (noms typiques: 4-12 caractères)
    if (cleanText.length >= 4 && cleanText.length <= 12) {
      score += 30;
    } else if (cleanText.length >= 3 && cleanText.length <= 15) {
      score += 20;
    } else {
      score += 10;
    }

    // 2. Score pour la composition (lettres uniquement = meilleur)
    final letterCount = RegExp(r'[A-ZÀ-ÿ]').allMatches(cleanText).length;
    final letterRatio = letterCount / cleanText.length;
    if (letterRatio == 1.0) {
      score += 25; // 100% lettres
    } else if (letterRatio >= 0.9) {
      score += 20; // 90%+ lettres
    } else if (letterRatio >= 0.8) {
      score += 15; // 80%+ lettres
    }

    // 3. Score pour la position (zone des noms sur CIN marocaine)
    if (position.dy >= 150 && position.dy <= 300 && position.dx >= 80 && position.dx <= 400) {
      score += 25; // Zone optimale des noms
    } else if (position.dy >= 120 && position.dy <= 350) {
      score += 15; // Zone acceptable
    }

    // 4. Score pour les patterns de noms marocains
    if (cleanText.startsWith('EL') || cleanText.startsWith('AL') ||
        cleanText.endsWith('I') || cleanText.endsWith('INE')) {
      score += 15; // Patterns typiques marocains
    }

    // 5. Bonus pour les noms en majuscules (format CIN)
    if (cleanText == cleanText.toUpperCase() && cleanText.length >= 4) {
      score += 10;
    }

    // 6. Pénalité pour les mots trop courts ou trop longs
    if (cleanText.length < 3) {
      score -= 20;
    } else if (cleanText.length > 15) {
      score -= 15;
    }

    // 7. Pénalité pour les caractères numériques
    final digitCount = RegExp(r'\d').allMatches(cleanText).length;
    score -= (digitCount * 10);

    return score.clamp(0, 100); // Score entre 0 et 100
  }
}
