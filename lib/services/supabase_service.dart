import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/supabase_config.dart';
import '../models/location_model.dart';

class SupabaseService {
  Future<List<LocationModel>> getLocations() async {
    final uri = Uri.parse(
      '${SupabaseConfig.url}/rest/v1/locations',
    ).replace(queryParameters: {'select': 'id,name,city', 'order': 'name.asc'});

    final response = await http
        .get(
          uri,
          headers: {
            'apikey': SupabaseConfig.publishableKey,
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) {
        return LocationModel.fromJson(item as Map<String, dynamic>);
      }).toList();
    }

    throw Exception(
      'Unable to load locations. '
      'HTTP error: ${response.statusCode}',
    );
  }
}
