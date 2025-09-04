import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import '../models/property_model.dart';

/// Service local pour récupérer les données de propriétés immobilières
/// Remplace la fonctionnalité NFC par une simulation locale
class LocalPropertyService {
  static List<PropertyData>? _cachedProperties;

  /// Recherche une propriété selon un prédicat
  Future<PropertyData?> findProperty(bool Function(PropertyData) predicate) async {
    final List<PropertyData> properties = await _loadPropertiesData();
    try {
      return properties.firstWhere(predicate);
    } catch (e) {
      return null;
    }
  }

  /// Charge les données de propriétés depuis le fichier JSON local
  static Future<List<PropertyData>> _loadPropertiesData() async {
    if (_cachedProperties != null) {
      print('📦 Utilisation du cache : ${_cachedProperties!.length} propriétaires');
      return _cachedProperties!;
    }

    try {
      print('📂 Chargement des données de propriétés...');
      
      // Vérifier si le fichier existe
      try {
        await rootBundle.load('assets/data/properties_data.json');
        print('✅ Le fichier properties_data.json existe');
      } catch (e) {
        print('❌ ERREUR: Le fichier properties_data.json n\'existe pas dans les assets');
        print('📍 Assurez-vous que le fichier existe dans le dossier assets/data/');
        print('🔍 Erreur détaillée: $e');
        rethrow;
      }
      
      // Charger le fichier JSON depuis les assets
      String jsonString;
      try {
        jsonString = await rootBundle.loadString('assets/data/properties_data.json');
        print('✅ Fichier JSON chargé avec succès');
      } catch (e) {
        print('❌ ERREUR: Impossible de lire le contenu du fichier JSON');
        print('🔍 Erreur détaillée: $e');
        rethrow;
      }
      
      // Parser le JSON
      Map<String, dynamic> jsonData;
      try {
        jsonData = json.decode(jsonString);
        print('✅ JSON parsé avec succès');
      } catch (e) {
        print('❌ ERREUR: Le fichier JSON est mal formaté');
        print('🔍 Erreur détaillée: $e');
        rethrow;
      }
      
      // Convertir en objets
      try {
        final PropertiesResponse response = PropertiesResponse.fromJson(jsonData);
        _cachedProperties = response.properties;
        print('✅ ${_cachedProperties!.length} propriétaires chargés avec succès');
        return _cachedProperties!;
      } catch (e) {
        print('❌ ERREUR: Impossible de convertir les données JSON en objets');
        print('🔍 Erreur détaillée: $e');
        rethrow;
      }
    } catch (e) {
      print('❌ ERREUR CRITIQUE lors du chargement des données');
      print('🔍 Erreur détaillée: $e');
      return [];
    }
  }

  /// Simule la lecture d'une carte d'identité et retourne les propriétés
  /// Remplace la fonctionnalité NFC par une recherche locale
  static Future<PropertyData?> scanCardId({
    required String cni,
    required Function(String) onStatusUpdate,
    Duration timeout = const Duration(seconds: 2),
  }) async {
    print('🔄 ========== SIMULATION SCAN CARTE ==========');
    print('🔍 Recherche pour CNI: $cni');

    onStatusUpdate('Chargement des données...');

    try {
      // Charger les données
      final List<PropertyData> properties = await _loadPropertiesData();
      
      if (properties.isEmpty) {
        print('❌ Aucune donnée de propriété n\'a été chargée');
        onStatusUpdate('Erreur: Impossible de charger les données');
        return null;
      }

      print('📊 Nombre total de propriétaires: ${properties.length}');
      
      // Rechercher la propriété correspondant au CNI
      try {
        onStatusUpdate('Recherche des propriétés...');
        final PropertyData foundProperty = properties.firstWhere(
          (property) => property.cni.toUpperCase() == cni.toUpperCase(),
          orElse: () => throw Exception('CNI non trouvé'),
        );

        print('✅ Propriétés trouvées:');
        print('👤 Propriétaire: ${foundProperty.owner.nom} ${foundProperty.owner.prenom}');
        print('🏠 Nombre de propriétés: ${foundProperty.properties.length}');
        
        // Vérifier si les propriétés sont accessibles
        if (foundProperty.properties.isEmpty) {
          print('⚠️ Le propriétaire n\'a pas de propriétés enregistrées');
          onStatusUpdate('Aucune propriété enregistrée pour ce propriétaire');
          return foundProperty;
        }

        onStatusUpdate('Propriétés trouvées !');
        return foundProperty;

      } catch (e) {
        print('❌ CNI non trouvé: $cni');
        print('📋 CNIs disponibles: ${properties.map((p) => p.cni).join(", ")}');
        onStatusUpdate('Aucune propriété trouvée pour ce CNI');
        return null;
      }

    } catch (e) {
      print('❌ ERREUR CRITIQUE: $e');
      onStatusUpdate('Erreur système. Veuillez réessayer.');
      return null;
    }
  }

  /// Récupère toutes les propriétés disponibles (pour debug/test)
  static Future<List<PropertyData>> getAllProperties() async {
    return await _loadPropertiesData();
  }

  /// Recherche une propriété par CNI sans simulation de scan
  static Future<PropertyData?> getPropertyByCni(String cni) async {
    try {
      final List<PropertyData> properties = await _loadPropertiesData();
      
      return properties.firstWhere(
        (property) => property.cni.toUpperCase() == cni.toUpperCase(),
        orElse: () => throw Exception('CNI non trouvé'),
      );
    } catch (e) {
      print('❌ CNI non trouvé: $cni');
      return null;
    }
  }

  /// Génère des données de test pour un CNI donné
  static Future<PropertyData> generateTestData(String cni) async {
    print('🎲 Génération de données de test pour CNI: $cni');
    
    // Créer des données fictives basées sur le CNI
    final String nom = _generateNameFromCni(cni);
    final String prenom = _generateFirstNameFromCni(cni);
    
    return PropertyData(
      cni: cni,
      owner: PropertyOwner(
        nom: nom,
        prenom: prenom,
        dateNaissance: '1985-01-01',
      ),
      properties: [
        Property(
          id: 'TEST_${cni}_001',
          type: 'Appartement',
          address: '123 Rue Test, Ville Test',
          surface: 85,
          rooms: 3,
          price: 850000,
          status: 'Occupé',
          coordinates: const LatLng(33.5731, -7.5898),
          polygon: [
            const LatLng(33.5731, -7.5898),
            const LatLng(33.5732, -7.5898),
            const LatLng(33.5732, -7.5897),
            const LatLng(33.5731, -7.5897),
            const LatLng(33.5731, -7.5898),
          ],
        ),
      ],
    );
  }

  /// Génère un nom basé sur le CNI (pour les données de test)
  static String _generateNameFromCni(String cni) {
    final List<String> noms = ['Alami', 'Benjelloun', 'Tazi', 'El Fassi', 'Bennani'];
    final int index = cni.hashCode % noms.length;
    return noms[index.abs()];
  }

  /// Génère un prénom basé sur le CNI (pour les données de test)
  static String _generateFirstNameFromCni(String cni) {
    final List<String> prenoms = ['Fatima', 'Ahmed', 'Leila', 'Karim', 'Sara'];
    final int index = cni.hashCode % prenoms.length;
    return prenoms[index.abs()];
  }

  /// Efface le cache des propriétés
  static void clearCache() {
    _cachedProperties = null;
    print('🗑️ Cache des propriétés effacé');
  }
}
