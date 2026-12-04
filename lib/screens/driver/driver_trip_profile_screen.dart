import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/profile_service.dart';
import '../../widgets/assigned_driver_card.dart';

class DriverTripProfileScreen extends StatefulWidget {
  const DriverTripProfileScreen({super.key});

  @override
  State<DriverTripProfileScreen> createState() =>
      _DriverTripProfileScreenState();
}

class _DriverTripProfileScreenState extends State<DriverTripProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _color = TextEditingController();
  final _plate = TextEditingController();
  late final DocumentReference<Map<String, dynamic>> _user;
  String _photo = '';
  bool _busy = true;
  bool _ready = false;

  DocumentReference<Map<String, dynamic>> get _card =>
      _user.collection('driverTripDetails').doc('card');

  @override
  void initState() {
    super.initState();
    _user = FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid);
    _load();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _load() async {
    setState(() => _busy = true);
    try {
      final snapshot = await _card.get(const GetOptions(source: Source.server));
      if (!mounted) return;
      final data = snapshot.data() ?? <String, dynamic>{};
      setState(() {
        _name.text = data['displayName'] as String? ?? '';
        _make.text = data['make'] as String? ?? '';
        _model.text = data['model'] as String? ?? '';
        _color.text = data['color'] as String? ?? '';
        _plate.text = data['plate'] as String? ?? '';
        _photo = data['photo'] as String? ?? '';
        _ready = true;
      });
    } catch (_) {
      if (mounted) {
        _message('Could not load the trip card. Reconnect and retry.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _usePhoto() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Share your trip avatar?'),
        content: const Text(
          'Use an illustration or object photo only. A copy appears on future accepted trip cards and may remain in passenger history. Your private profile is not shared.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Share avatar'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _busy = true);
    try {
      final snapshot = await _user
          .collection('privateMedia')
          .doc('avatar')
          .get(const GetOptions(source: Source.server));
      final data = snapshot.data();
      final encoded = data?['data'];
      final bytes = ProfileService.decode(data);
      if (!mounted) return;
      if (encoded is! String ||
          encoded.isEmpty ||
          encoded.length > 160000 ||
          bytes == null ||
          bytes.isEmpty) {
        _message('Save a sample avatar in Account → Change photo first.');
        return;
      }
      setState(() => _photo = encoded);
      _message('Avatar selected. Save your trip card to apply it.');
    } catch (_) {
      if (mounted) {
        _message('Could not load the saved avatar. Check your connection.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Map<String, dynamic> _values() => {
    'displayName': _name.text.trim(),
    'make': _make.text.trim(),
    'model': _model.text.trim(),
    'color': _color.text.trim(),
    'plate': _plate.text.trim().toUpperCase(),
    'photo': _photo,
  };

  Future<void> _save() async {
    if (_busy || !_ready || !_form.currentState!.validate()) return;
    final data = _values();
    setState(() => _busy = true);
    try {
      await _card.set(data).timeout(const Duration(seconds: 20));
      if (mounted) {
        _message('Driver and vehicle details saved.');
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        _message(
          'Save not confirmed. Check your connection and try again. Pending changes may sync later.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String hint,
    int max, {
    bool plate = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        controller: controller,
        enabled: !_busy,
        maxLength: max,
        textCapitalization: plate
            ? TextCapitalization.characters
            : TextCapitalization.words,
        decoration: InputDecoration(labelText: label, hintText: hint),
        validator: (value) {
          final text = value?.trim() ?? '';
          if (text.isEmpty || text.length > max) return 'Enter a valid $label.';
          if (plate &&
              !RegExp(r'^DEMO-[A-Z0-9-]{1,16}$').hasMatch(text.toUpperCase())) {
            return 'Use a fictional plate such as DEMO-123.';
          }
          return null;
        },
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _make.dispose();
    _model.dispose();
    _color.dispose();
    _plate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Driver & vehicle details')),
    body: SafeArea(
      child: !_ready
          ? Center(
              child: _busy
                  ? const CircularProgressIndicator()
                  : FilledButton(
                      onPressed: _load,
                      child: const Text('Retry loading'),
                    ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Passenger trip card',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Enter fictional driver and vehicle details. They appear on accepted trip cards and are not verified real-world identities.',
                ),
                const SizedBox(height: 18),
                Center(child: DemoDriverAvatar(encoded: _photo, radius: 48)),
                TextButton.icon(
                  onPressed: _busy ? null : _usePhoto,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Use saved avatar'),
                ),
                if (_photo.isNotEmpty)
                  TextButton(
                    onPressed: _busy ? null : () => setState(() => _photo = ''),
                    child: const Text('Remove avatar from future trip cards'),
                  ),
                const SizedBox(height: 12),
                Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _field(
                        _name,
                        'Driver display name',
                        'Alex (fictional)',
                        60,
                      ),
                      _field(_make, 'Vehicle make', 'Toyota', 40),
                      _field(_model, 'Vehicle model', 'Corolla', 40),
                      _field(_color, 'Vehicle color', 'White', 30),
                      _field(
                        _plate,
                        'Test registration',
                        'DEMO-123',
                        21,
                        plate: true,
                      ),
                      FilledButton(
                        onPressed: _busy ? null : _save,
                        child: const Text('Save driver & vehicle details'),
                      ),
                    ],
                  ),
                ),
                if (_busy) const LinearProgressIndicator(),
                const SizedBox(height: 8),
                const Text(
                  'Changes apply to future accepted rides. Removing an avatar here does not remove copies already attached to older trip records.',
                ),
              ],
            ),
    ),
  );
}
