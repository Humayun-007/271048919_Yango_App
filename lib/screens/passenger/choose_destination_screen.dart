import 'package:flutter/material.dart';

import '../../models/location_model.dart';
import '../../widgets/map_widget.dart';
import '../../utils/app_theme.dart';
import '../../utils/location_search.dart';

class ChooseDestinationScreen extends StatefulWidget {
  final List<LocationModel> locations;
  final String? pickup, initialDestination;
  const ChooseDestinationScreen({
    super.key,
    required this.locations,
    this.pickup,
    this.initialDestination,
  });
  @override
  State<ChooseDestinationScreen> createState() =>
      _ChooseDestinationScreenState();
}

class _ChooseDestinationScreenState extends State<ChooseDestinationScreen> {
  String? _selected;
  String _query = '';
  @override
  void initState() {
    super.initState();
    _selected = widget.initialDestination;
  }

  @override
  Widget build(BuildContext context) {
    final results = widget.locations.where(
      (p) =>
          p.name != widget.pickup &&
          LocationSearch.matches(p.name, p.city, _query),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Destination')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search destination',
              ),
            ),
            const SizedBox(height: 12),
            RideMap(
              pickup: widget.pickup,
              destination: _selected,
              height: 230,
              candidatePlaces: results.map((p) => p.name),
              onPlaceSelected: (name) => setState(() => _selected = name),
            ),
            const SizedBox(height: 16),
            const Text(
              'Tap a landmark pin or select a destination below',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            if (results.isEmpty)
              const ListTile(title: Text('No matching locations')),
            for (final place in results)
              ListTile(
                leading: Icon(
                  _selected == place.name
                      ? Icons.check_circle
                      : Icons.location_on_outlined,
                  color: _selected == place.name ? yangoOrange : Colors.black54,
                ),
                title: Text(place.name),
                subtitle: Text(place.city),
                onTap: () => setState(() => _selected = place.name),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _selected == null || _selected == widget.pickup
                ? null
                : () => Navigator.pop(context, _selected),
            child: Text(
              _selected == null
                  ? 'Choose a destination'
                  : 'Confirm Destination →',
            ),
          ),
        ),
      ),
    );
  }
}
