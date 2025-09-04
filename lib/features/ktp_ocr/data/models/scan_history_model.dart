import 'package:equatable/equatable.dart';

class ScanHistoryModel extends Equatable {
  final String id;
  final String nom;
  final String prenom;
  final String dateNaissance;
  final String cin;
  final DateTime scanDate;
  final String? imagePath;

  const ScanHistoryModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
    required this.cin,
    required this.scanDate,
    this.imagePath,
  });

  factory ScanHistoryModel.fromKtpData({
    required String nom,
    required String prenom,
    required String dateNaissance,
    required String cin,
    String? imagePath,
  }) {
    return ScanHistoryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nom: nom,
      prenom: prenom,
      dateNaissance: dateNaissance,
      cin: cin,
      scanDate: DateTime.now(),
      imagePath: imagePath,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'dateNaissance': dateNaissance,
      'cin': cin,
      'scanDate': scanDate.toIso8601String(),
      'imagePath': imagePath,
    };
  }

  factory ScanHistoryModel.fromJson(Map<String, dynamic> json) {
    return ScanHistoryModel(
      id: json['id'],
      nom: json['nom'],
      prenom: json['prenom'],
      dateNaissance: json['dateNaissance'],
      cin: json['cin'],
      scanDate: DateTime.parse(json['scanDate']),
      imagePath: json['imagePath'],
    );
  }

  @override
  List<Object?> get props => [id, nom, prenom, dateNaissance, cin, scanDate, imagePath];
}
