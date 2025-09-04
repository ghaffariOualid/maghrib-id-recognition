import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class PropertyOwner extends Equatable {
  final String nom;
  final String prenom;
  final String dateNaissance;

  const PropertyOwner({
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
  });

  factory PropertyOwner.fromJson(Map<String, dynamic> json) {
    return PropertyOwner(
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      dateNaissance: json['dateNaissance'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'prenom': prenom,
      'dateNaissance': dateNaissance,
    };
  }

  @override
  List<Object?> get props => [nom, prenom, dateNaissance];
}

class Property extends Equatable {
  final String id;
  final String type;
  final String address;
  final int surface;
  final int rooms;
  final int price;
  final String status;
  final LatLng coordinates;
  final List<LatLng> polygon;

  const Property({
    required this.id,
    required this.type,
    required this.address,
    required this.surface,
    required this.rooms,
    required this.price,
    required this.status,
    required this.coordinates,
    required this.polygon,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      address: json['address'] ?? '',
      surface: json['surface'] ?? 0,
      rooms: json['rooms'] ?? 0,
      price: json['price'] ?? 0,
      status: json['status'] ?? '',
      coordinates: LatLng(
        json['coordinates']['lat'] ?? 0.0,
        json['coordinates']['lng'] ?? 0.0,
      ),
      polygon: (json['polygon'] as List<dynamic>?)
              ?.map((point) => LatLng(
                    (point as List<dynamic>)[0] as double,
                    (point as List<dynamic>)[1] as double,
                  ))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'address': address,
      'surface': surface,
      'rooms': rooms,
      'price': price,
      'status': status,
      'coordinates': {
        'lat': coordinates.latitude,
        'lng': coordinates.longitude,
      },
      'polygon': polygon
          .map((point) => [point.latitude, point.longitude])
          .toList(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        type,
        address,
        surface,
        rooms,
        price,
        status,
        coordinates,
        polygon,
      ];
}

class PropertyData extends Equatable {
  final String cni;
  final PropertyOwner owner;
  final List<Property> properties;

  const PropertyData({
    required this.cni,
    required this.owner,
    required this.properties,
  });

  factory PropertyData.fromJson(Map<String, dynamic> json) {
    return PropertyData(
      cni: json['cni'] ?? '',
      owner: PropertyOwner.fromJson(json['owner'] ?? {}),
      properties: (json['properties'] as List<dynamic>?)
              ?.map((prop) => Property.fromJson(prop))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cni': cni,
      'owner': owner.toJson(),
      'properties': properties.map((prop) => prop.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [cni, owner, properties];
}

class PropertiesResponse extends Equatable {
  final List<PropertyData> properties;

  const PropertiesResponse({
    required this.properties,
  });

  factory PropertiesResponse.fromJson(Map<String, dynamic> json) {
    return PropertiesResponse(
      properties: (json['properties'] as List<dynamic>?)
              ?.map((data) => PropertyData.fromJson(data))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'properties': properties.map((data) => data.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [properties];
}
