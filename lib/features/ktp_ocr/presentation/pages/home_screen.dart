import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'moroccan_text_recognition.dart';
import '../screens/card_scan_screen.dart';
import 'history_page.dart';

class HomeScreen extends StatelessWidget {
  final CameraDescription cameraDescription;

  const HomeScreen({
    Key? key,
    required this.cameraDescription,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ETAFAT - Système de Reconnaissance'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.teal[50]!,
              Colors.white,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _AnimatedHomeContent(cameraDescription: cameraDescription),
        ),
      ),
    );
  }
}

class _AnimatedHomeContent extends StatefulWidget {
  final CameraDescription cameraDescription;
  const _AnimatedHomeContent({Key? key, required this.cameraDescription}) : super(key: key);

  @override
  State<_AnimatedHomeContent> createState() => _AnimatedHomeContentState();
}

class _AnimatedHomeContentState extends State<_AnimatedHomeContent> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade1;
  late Animation<Offset> _slide1;
  late Animation<double> _fade2;
  late Animation<Offset> _slide2;
  late Animation<double> _fade3;
  late Animation<Offset> _slide3;
  late Animation<double> _fadeInfo;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _fade1 = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.4, curve: Curves.easeOut));
    _slide1 = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.4, curve: Curves.easeOut)),
    );

    _fade2 = CurvedAnimation(parent: _controller, curve: const Interval(0.2, 0.7, curve: Curves.easeOut));
    _slide2 = Tween<Offset>(begin: const Offset(0, 0.10), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.2, 0.7, curve: Curves.easeOut)),
    );

    _fade3 = CurvedAnimation(parent: _controller, curve: const Interval(0.35, 0.9, curve: Curves.easeOut));
    _slide3 = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.35, 0.9, curve: Curves.easeOut)),
    );

    _fadeInfo = CurvedAnimation(parent: _controller, curve: const Interval(0.55, 1.0, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Hero(
          tag: 'logo-hero',
          child: Icon(
            Icons.verified_user,
            size: 80,
            color: Colors.teal[600],
          ),
        ),
        const SizedBox(height: 24),
        FadeTransition(
          opacity: _fade1,
          child: Column(
            children: [
              Text(
                'ETAFAT',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal[800],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Système de Reconnaissance et Gestion Immobilière',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 48),

        SlideTransition(
          position: _slide1,
          child: FadeTransition(
            opacity: _fade2,
            child: _buildOptionCard(
              context,
              title: 'Reconnaissance OCR',
              subtitle: 'Scanner et extraire les données de carte d\'identité',
              icon: Icons.camera_alt,
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MoroccanTextRecognition(
                      cameraDescription: widget.cameraDescription,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 16),

        SlideTransition(
          position: _slide2,
          child: FadeTransition(
            opacity: _fade2,
            child: _buildOptionCard(
              context,
              title: 'Scan Carte & Propriétés',
              subtitle: 'Scanner une carte et afficher les propriétés sur carte',
              icon: Icons.map,
              color: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CardScanScreen(
                      cameraDescription: widget.cameraDescription,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 16),

        SlideTransition(
          position: _slide3,
          child: FadeTransition(
            opacity: _fade3,
            child: _buildOptionCard(
              context,
              title: 'Historique',
              subtitle: 'Consulter l\'historique des cartes scannées',
              icon: Icons.history,
              color: Colors.purple,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HistoryPage(),
                  ),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 32),

        FadeTransition(
          opacity: _fadeInfo,
          child: Container(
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
                      'Fonctionnalités disponibles',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[800],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '• Reconnaissance OCR de cartes d\'identité marocaines\n'
                  '• Simulation de scan NFC avec données locales\n'
                  '• Affichage des propriétés immobilières sur carte\n'
                  '• Données fictives pour tests et démonstration',
                  style: TextStyle(color: Colors.orange[700]),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Hero(
      tag: 'card-$title',
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: color,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
