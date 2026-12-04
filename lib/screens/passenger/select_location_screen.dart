import 'package:flutter/material.dart';

import '../../utils/user_message.dart';
import '../../utils/location_search.dart';
import '../../models/location_model.dart';
import '../../services/location_service.dart';
import '../../widgets/map_widget.dart';

class SelectLocationScreen extends StatefulWidget {
  final List<LocationModel> locations;
  final String? initialPickup;
  const SelectLocationScreen({
    super.key,
    required this.locations,
    this.initialPickup,
  });
  @override
  State<SelectLocationScreen> createState() => _SelectLocationScreenState();
}

class _SelectLocationScreenState extends State<SelectLocationScreen> {
  final _service = LocationService();
  final _search = TextEditingController();
  String? _selected, _message;
  DeviceLocationFix? _fix;
  LandmarkMatch? _nearest;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialPickup;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _select(String name) {
    if (_busy) return;
    setState(() {
      _selected = name;
      _message = null;
    });
  }

  Future<void> _locate() async {
    setState(() {
      _busy = true;
      _message = null;
      _fix = null;
      _nearest = null;
    });
    try {
      final fix = await _service.currentFix();
      final nearest = LocationSearch.nearest(
        fix.point,
        widget.locations.map((l) => l.name),
      );
      if (!mounted) return;
      setState(() {
        _fix = fix;
        _nearest = nearest;
        if (nearest == null) {
          _message =
              'Outside the supported area. Choose a Lahore landmark manually.';
        }
      });
    } catch (e) {
      if (mounted) {
        setState(
          () => _message = userMessage(
            e,
            fallback: 'Location unavailable. Check GPS settings or choose a landmark manually.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final saved = await _service.savedPickup();
      if (!mounted) return;
      setState(() {
        if (saved != null && widget.locations.any((l) => l.name == saved)) {
          _selected = saved;
          _message = 'Saved pickup restored.';
        } else {
          _message = 'No saved pickup yet.';
        }
      });
    } catch (_) {
      if (mounted) setState(() => _message = 'Unable to load saved pickup.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _usePickup() async {
    final name = _selected;
    if (name == null || _busy) return;
    setState(() => _busy = true);
    try {
      await _service.savePickup(name);
      if (!mounted) return;
      Navigator.pop(context, name);
    } catch (_) {
      if (mounted) setState(() => _message = 'Unable to save. Please retry.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.locations
        .where((l) => LocationSearch.matches(l.name, l.city, _search.text))
        .toList();
    final fix = _fix;
    final nearest = _nearest;
    return Scaffold(
      appBar: AppBar(title: const Text('Choose pickup')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search landmarks',
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            RideMap(
              pickup: _selected,
              devicePosition: fix?.point,
              height: 260,
              candidatePlaces: visible.map((l) => l.name),
              onPlaceSelected: _select,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap a landmark pin or choose from the list. Blue = device position; orange = selected pickup.',
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _locate,
              icon: const Icon(Icons.my_location),
              label: const Text('Use device location'),
            ),
            TextButton(
              onPressed: _busy ? null : _restore,
              child: const Text('Load saved pickup'),
            ),
            if (_busy) const LinearProgressIndicator(),
            if (_message != null)
              Padding(padding: const EdgeInsets.all(8), child: Text(_message!)),
            if (fix != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fix.accuracyMeters.isFinite && fix.accuracyMeters > 0
                            ? 'Estimated device accuracy: ±${fix.accuracyMeters.round()} m'
                            : 'Device accuracy unavailable',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (!fix.accuracyMeters.isFinite ||
                          fix.accuracyMeters <= 0 ||
                          fix.accuracyMeters > 100)
                        const Text(
                          'Location may be approximate. Retry or select a landmark manually.',
                        ),
                      if (nearest != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Closest supported landmark: ${nearest.name} · ${LocationSearch.distanceLabel(nearest.meters)} away (straight line).',
                        ),
                        TextButton(
                          onPressed: _busy ? null : () => _select(nearest.name),
                          child: const Text('Choose this landmark'),
                        ),
                      ],
                      const Text(
                        'Only the selected landmark is saved to the trip. Online map tiles are requested for the displayed area.',
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              '${visible.length} supported locations',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (visible.isEmpty)
              const ListTile(
                title: Text('No matching landmarks'),
                subtitle: Text(
                  'Try a different name or a nearby supported place.',
                ),
              ),
            for (final location in visible)
              ListTile(
                leading: Icon(
                  location.name == _selected
                      ? Icons.check_circle
                      : Icons.location_on_outlined,
                ),
                title: Text(location.name),
                subtitle: Text(location.city),
                selected: location.name == _selected,
                onTap: _busy ? null : () => _select(location.name),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_selected != null)
                Text(
                  'Selected: $_selected',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _selected == null || _busy ? null : _usePickup,
                  child: const Text('Confirm pickup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
