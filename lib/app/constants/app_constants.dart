class AppConstants {
  static const String appName = 'ETAFAT_OCR';
  static const String appTitle = 'ETAFAT - Système de Reconnaissance';
  static const String appSubtitle = 'Système de Reconnaissance et Gestion Immobilière';
  
  // Feature names
  static const String ocrFeatureTitle = 'Reconnaissance OCR';
  static const String ocrFeatureSubtitle = 'Scanner et extraire les données de carte d\'identité';
  static const String propertyFeatureTitle = 'Scan Carte & Propriétés';
  static const String propertyFeatureSubtitle = 'Afficher les propriétés sur carte';
  
  // Error messages
  static const String cameraInitError = 'Erreur d\'initialisation de la caméra';
  static const String imageCaptureError = 'Erreur lors de la capture de l\'image';
  static const String imageProcessingError = 'Erreur lors du traitement de l\'image';
  
  // Success messages
  static const String scanSuccess = 'Scan réussi';
  static const String processingComplete = 'Traitement terminé';
  
  // UI text
  static const String noHistory = 'Aucun scan dans l\'historique';
  static const String placeIdCard = 'Placez votre carte d\'identité dans le cadre';
  
  // Map defaults
  static const double defaultMapZoom = 10.0;
  static const double defaultMapLat = 31.7917;  // Morocco center
  static const double defaultMapLng = -7.0926;
}
