class LocationModel {
  final int id;
  final String name;
  final String city;

  const LocationModel({
    required this.id,
    required this.name,
    required this.city,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      city: json['city'] as String,
    );
  }
}
