import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../data/models/property_model.dart';

class PropertyMapScreen extends StatefulWidget {
  final PropertyData propertyData;

  const PropertyMapScreen({
    Key? key,
    required this.propertyData,
  }) : super(key: key);

  @override
  State<PropertyMapScreen> createState() => _PropertyMapScreenState();
}

class _PropertyMapScreenState extends State<PropertyMapScreen> {
  late MapController _mapController;
  Property? _selectedProperty;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    
    // Centrer la carte sur la première propriété
    if (widget.propertyData.properties.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mapController.move(
          widget.propertyData.properties.first.coordinates,
          13.0,
        );
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Propriétés de ${widget.propertyData.owner.nom} ${widget.propertyData.owner.prenom}'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Informations du propriétaire
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              border: Border(
                bottom: BorderSide(color: Colors.blue[200]!),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Propriétaire',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${widget.propertyData.owner.nom} ${widget.propertyData.owner.prenom}',
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  'CNI: ${widget.propertyData.cni}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  '${widget.propertyData.properties.length} propriété(s)',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          // Carte
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: widget.propertyData.properties.isNotEmpty
                    ? widget.propertyData.properties.first.coordinates
                    : const LatLng(31.7917, -7.0926), // Centre du Maroc
                initialZoom: 10.0,
                onTap: (_, __) => setState(() => _selectedProperty = null),
              ),
              children: [
                // Couche de tuiles CartoDB (alternative à OpenStreetMap)
                TileLayer(
                  urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  userAgentPackageName: 'com.example.app',
                ),
                
                // Marqueurs des propriétés
                MarkerLayer(
                  markers: widget.propertyData.properties.map((property) {
                    return Marker(
                      point: property.coordinates,
                      width: 40,
                      height: 40,
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedProperty = property),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _getStatusColor(property.status),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            _getPropertyIcon(property.type),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                
                // Polygones des propriétés
                PolygonLayer(
                  polygons: widget.propertyData.properties.map((property) {
                    return Polygon(
                      points: property.polygon,
                      color: _getStatusColor(property.status).withOpacity(0.3),
                      borderColor: _getStatusColor(property.status),
                      borderStrokeWidth: 2,
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          
          // Détails de la propriété sélectionnée
          if (_selectedProperty != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _getPropertyIcon(_selectedProperty!.type),
                        color: _getStatusColor(_selectedProperty!.status),
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _selectedProperty!.type,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(_selectedProperty!.status),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _selectedProperty!.status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _selectedProperty!.address,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildInfoChip('${_selectedProperty!.surface}m²', Icons.square_foot),
                      const SizedBox(width: 8),
                      _buildInfoChip('${_selectedProperty!.rooms} pièces', Icons.room),
                      const SizedBox(width: 8),
                      _buildInfoChip(
                        '${(_selectedProperty!.price / 1000).toStringAsFixed(0)}k DH',
                        Icons.attach_money,
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'occupé':
        return Colors.red;
      case 'libre':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }

  IconData _getPropertyIcon(String type) {
    switch (type.toLowerCase()) {
      case 'appartement':
        return Icons.apartment;
      case 'maison':
        return Icons.home;
      case 'villa':
        return Icons.villa;
      case 'studio':
        return Icons.single_bed;
      default:
        return Icons.location_on;
    }
  }
}
