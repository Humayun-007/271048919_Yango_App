import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../models/location_model.dart';
import '../../services/supabase_service.dart';

class BackendTestScreen extends StatefulWidget {
  const BackendTestScreen({super.key});

  @override
  State<BackendTestScreen> createState() => _BackendTestScreenState();
}

class _BackendTestScreenState extends State<BackendTestScreen> {
  final SupabaseService _service = SupabaseService();

  late Future<List<LocationModel>> _locations;

  @override
  void initState() {
    super.initState();
    _locations = _service.getLocations();
  }

  void _retry() {
    setState(() {
      _locations = _service.getLocations();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Yango Backend Test'),
        backgroundColor: const Color(0xFFE31837),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: const Text('Firebase Initialized'),
              subtitle: Text(Firebase.app().options.projectId),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<LocationModel>>(
              future: _locations,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _retry,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final locations = snapshot.data ?? [];

                return Column(
                  children: [
                    Card(
                      margin: const EdgeInsets.all(16),
                      child: ListTile(
                        leading: const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                        ),
                        title: const Text('Supabase Connected'),
                        subtitle: Text('${locations.length} locations loaded'),
                      ),
                    ),
                    Expanded(
                      child: locations.isEmpty
                          ? const Center(child: Text('No locations found'))
                          : ListView.builder(
                              itemCount: locations.length,
                              itemBuilder: (context, index) {
                                final location = locations[index];

                                return ListTile(
                                  leading: const Icon(
                                    Icons.location_on,
                                    color: Colors.red,
                                  ),
                                  title: Text(location.name),
                                  subtitle: Text(location.city),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
