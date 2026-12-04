import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/favorite_model.dart';
import '../../services/favorites_service.dart';
import '../../utils/demo_locations.dart';

class FavoritesScreen extends StatefulWidget {
  final bool pickMode;
  const FavoritesScreen({super.key, this.pickMode = false});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late final FavoritesService _service;
  Timer? _timer;
  List<FavoriteModel> _items = [];
  int _pending = 0;
  bool _loading = true, _syncing = false, _editing = false;
  String _status = 'Loading saved places…';

  @override
  void initState() {
    super.initState();
    _service = FavoritesService(FirebaseAuth.instance.currentUser!.uid);
    unawaited(_start());
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!_editing) unawaited(_sync());
    });
  }

  Future<void> _start() async {
    try {
      await _refresh();
      await _sync();
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _status = 'Could not open saved places. Tap Sync to retry.';
        });
      }
    }
  }

  Future<void> _refresh() async {
    final items = await _service.list();
    final pending = await _service.list(pendingOnly: true);
    if (!mounted) return;
    setState(() {
      _items = items;
      _pending = pending.length;
      _loading = false;
    });
  }

  Future<void> _sync() async {
    if (!mounted || _syncing || _editing) return;
    setState(() {
      _syncing = true;
      _status = 'Checking cloud…';
    });
    try {
      await _refresh();
      await _service.sync();
      await _refresh();
      if (mounted) {
        setState(
          () => _status = _pending == 0
              ? 'Synced with Firebase'
              : 'Changes waiting to sync',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _status = 'Cloud unavailable — local changes are kept.');
      }
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _edit([FavoriteModel? item]) async {
    if (_editing) return;
    setState(() => _editing = true);
    final label = TextEditingController(text: item?.label ?? '');
    final places = DemoLocations.points.keys.toList()..sort();
    String place = item?.place ?? places.first;
    if (!places.contains(place)) place = places.first;
    final form = GlobalKey<FormState>();
    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (dialog) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(item == null ? 'Add favorite' : 'Edit favorite'),
            content: SingleChildScrollView(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: label,
                      maxLength: 50,
                      decoration: const InputDecoration(
                        labelText: 'Label (e.g. Campus)',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter a label'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: place,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Location'),
                      items: places
                          .map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text(p, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (p) {
                        if (p != null) setDialogState(() => place = p);
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (form.currentState!.validate()) {
                    Navigator.pop(dialog, true);
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      );
      if (result == true && mounted) {
        await _service.save(label.text, place, id: item?.id);
        await _refresh();
        if (mounted) {
          setState(() => _status = 'Saved locally; waiting for cloud sync.');
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save favorite. Please retry.'),
          ),
        );
      }
    } finally {
      // Let the dialog's exit animation finish before releasing its controller.
      Future<void>.delayed(const Duration(milliseconds: 400), label.dispose);
      if (mounted) {
        setState(() => _editing = false);
        unawaited(_sync());
      }
    }
  }

  Future<void> _delete(FavoriteModel item) async {
    if (_editing) return;
    setState(() => _editing = true);
    try {
      final yes = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Delete favorite?'),
          content: Text('Remove ${item.label} from your saved places?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Keep'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (yes == true && mounted) {
        await _service.remove(item);
        await _refresh();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not delete favorite. Please retry.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _editing = false);
        unawaited(_sync());
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.pickMode ? 'Choose saved place' : 'Favorite places'),
      actions: [
        IconButton(
          tooltip: 'Sync',
          onPressed: _syncing || _editing ? null : _sync,
          icon: const Icon(Icons.sync),
        ),
      ],
    ),
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: ListTile(
                leading: Icon(
                  _pending > 0
                      ? Icons.cloud_upload_outlined
                      : Icons.cloud_outlined,
                ),
                title: Text(_status),
                subtitle: Text(
                  '$_pending pending change(s) • SQLite + Firestore',
                ),
              ),
            ),
          ),
          if (_syncing) const LinearProgressIndicator(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No saved places. Add one to get started.'),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.star_outline),
                          title: Text(item.label),
                          subtitle: Text(
                            '${item.place}${item.pending ? ' • Pending sync' : ''}',
                          ),
                          onTap: widget.pickMode
                              ? () => Navigator.pop(context, item.place)
                              : () => _edit(item),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Edit',
                                onPressed: _editing ? null : () => _edit(item),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                onPressed: _editing
                                    ? null
                                    : () => _delete(item),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _loading || _editing ? null : () => _edit(),
      icon: const Icon(Icons.add),
      label: const Text('Add favorite'),
    ),
  );
}
