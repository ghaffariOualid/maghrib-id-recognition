import 'package:flutter/material.dart';
import '../../data/services/local_property_service.dart';
import '../../data/models/property_model.dart';
import 'property_map_screen.dart';

class CardScanSimulationScreen extends StatefulWidget {
  const CardScanSimulationScreen({Key? key}) : super(key: key);

  @override
  State<CardScanSimulationScreen> createState() => _CardScanSimulationScreenState();
}

class _CardScanSimulationScreenState extends State<CardScanSimulationScreen> {
  final TextEditingController _cniController = TextEditingController();
  String _statusMessage = '';
  bool _isLoading = false;

  // CNI de test disponibles
  final List<String> _testCnis = [
    'AB123456',
    'CD789012',
    'EF345678',
    'GH901234',
    'IJ567890',
  ];

  @override
  void dispose() {
    _cniController.dispose();
    super.dispose();
  }

  Future<void> _scanCard() async {
    if (_cniController.text.trim().isEmpty) {
      setState(() {
        _statusMessage = 'Veuillez entrer un numéro CNI';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = '';
    });

    try {
      final PropertyData? property = await LocalPropertyService.scanCardId(
        cni: _cniController.text.trim(),
        onStatusUpdate: (status) {
          setState(() {
            _statusMessage = status;
          });
        },
      );

      setState(() {
        _isLoading = false;
      });

      if (property != null) {
        // Naviguer vers l'écran de carte
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PropertyMapScreen(propertyData: property),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Erreur: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _generateTestData() async {
    if (_cniController.text.trim().isEmpty) {
      setState(() {
        _statusMessage = 'Veuillez entrer un numéro CNI';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Génération de données de test...';
    });

    try {
      final PropertyData testProperty = await LocalPropertyService.generateTestData(
        _cniController.text.trim(),
      );

      setState(() {
        _isLoading = false;
        _statusMessage = 'Données de test générées !';
      });

      // Naviguer vers l'écran de carte
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PropertyMapScreen(propertyData: testProperty),
        ),
      );
    } catch (e) {
      setState(() {
        _statusMessage = 'Erreur: $e';
        _isLoading = false;
      });
    }
  }

  void _selectTestCni(String cni) {
    setState(() {
      _cniController.text = cni;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulation Scan Carte'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Titre
            Text(
              'Simulation de Scan de Carte d\'Identité',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Entrez un numéro CNI pour simuler la lecture d\'une carte et afficher les propriétés',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // CNI de test disponibles
            Text(
              'CNI de test disponibles:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _testCnis.map((cni) {
                return ActionChip(
                  label: Text(cni),
                  onPressed: () => _selectTestCni(cni),
                  backgroundColor: Colors.blue[100],
                  labelStyle: TextStyle(color: Colors.blue[800]),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Champ de saisie CNI
            TextField(
              controller: _cniController,
              decoration: InputDecoration(
                labelText: 'Numéro CNI',
                hintText: 'Ex: AB123456',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.credit_card),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 24),

            // Boutons d'action
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _scanCard,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.search),
                    label: Text(_isLoading ? 'Recherche...' : 'Rechercher'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _generateTestData,
                    icon: const Icon(Icons.add),
                    label: const Text('Générer Test'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Message de statut
            if (_statusMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _statusMessage.contains('Erreur')
                      ? Colors.red[50]
                      : _statusMessage.contains('trouvé')
                          ? Colors.green[50]
                          : Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _statusMessage.contains('Erreur')
                        ? Colors.red[200]!
                        : _statusMessage.contains('trouvé')
                            ? Colors.green[200]!
                            : Colors.blue[200]!,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _statusMessage.contains('Erreur')
                          ? Icons.error
                          : _statusMessage.contains('trouvé')
                              ? Icons.check_circle
                              : Icons.info,
                      color: _statusMessage.contains('Erreur')
                          ? Colors.red[600]
                          : _statusMessage.contains('trouvé')
                              ? Colors.green[600]
                              : Colors.blue[600],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _statusMessage,
                        style: TextStyle(
                          color: _statusMessage.contains('Erreur')
                              ? Colors.red[700]
                              : _statusMessage.contains('trouvé')
                                  ? Colors.green[700]
                                  : Colors.blue[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Informations sur les données disponibles
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Colors.orange[600]),
                      const SizedBox(width: 8),
                      Text(
                        'Données disponibles',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[800],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• 5 propriétaires avec leurs propriétés\n'
                    '• Localisation GPS et polygones\n'
                    '• Informations détaillées (surface, prix, statut)\n'
                    '• Carte interactive avec marqueurs',
                    style: TextStyle(color: Colors.orange[700]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
