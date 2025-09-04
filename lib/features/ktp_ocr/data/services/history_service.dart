import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scan_history_model.dart';

class HistoryService {
  static const String _historyKey = 'scan_history';
  
  static Future<List<ScanHistoryModel>> getHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(_historyKey) ?? [];
      
      return historyJson
          .map((jsonString) => ScanHistoryModel.fromJson(json.decode(jsonString)))
          .toList()
          ..sort((a, b) => b.scanDate.compareTo(a.scanDate)); // Plus récent en premier
    } catch (e) {
      print('Erreur lors de la récupération de l\'historique: $e');
      return [];
    }
  }
  
  static Future<void> addToHistory(ScanHistoryModel scan) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentHistory = await getHistory();
      
      // Ajouter le nouveau scan au début
      currentHistory.insert(0, scan);
      
      // Limiter à 50 entrées maximum
      if (currentHistory.length > 50) {
        currentHistory.removeRange(50, currentHistory.length);
      }
      
      // Sauvegarder
      final historyJson = currentHistory
          .map((scan) => json.encode(scan.toJson()))
          .toList();
      
      await prefs.setStringList(_historyKey, historyJson);
      print('✅ Scan ajouté à l\'historique: ${scan.nom} ${scan.prenom}');
    } catch (e) {
      print('❌ Erreur lors de l\'ajout à l\'historique: $e');
    }
  }
  
  static Future<void> clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_historyKey);
      print('✅ Historique effacé');
    } catch (e) {
      print('❌ Erreur lors de l\'effacement de l\'historique: $e');
    }
  }
  
  static Future<void> removeFromHistory(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentHistory = await getHistory();
      
      currentHistory.removeWhere((scan) => scan.id == id);
      
      final historyJson = currentHistory
          .map((scan) => json.encode(scan.toJson()))
          .toList();
      
      await prefs.setStringList(_historyKey, historyJson);
      print('✅ Scan supprimé de l\'historique');
    } catch (e) {
      print('❌ Erreur lors de la suppression: $e');
    }
  }
}
