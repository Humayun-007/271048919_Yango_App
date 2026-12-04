import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/profile_service.dart';
import '../../widgets/profile_avatar.dart';

class ProfilePhotoScreen extends StatefulWidget {
  const ProfilePhotoScreen({super.key});
  @override
  State<ProfilePhotoScreen> createState() => _ProfilePhotoScreenState();
}

class _ProfilePhotoScreenState extends State<ProfilePhotoScreen> {
  final _picker = ImagePicker();
  final _profile = ProfileService();
  Uint8List? _preview;
  bool _busy = false;
  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Future<void> _pick(ImageSource source) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final image = await _picker.pickImage(
        source: source,
        maxWidth: 320,
        maxHeight: 320,
        imageQuality: 60,
        requestFullMetadata: false,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      if (bytes.isEmpty || bytes.length > 120000) {
        _message('Image is too large. Choose a smaller image.');
        return;
      }
      setState(() => _preview = bytes);
    } catch (_) {
      if (mounted) {
        _message('Unable to open the camera or gallery. Check device access.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final bytes = _preview;
    if (_busy || bytes == null) return;
    setState(() => _busy = true);
    try {
      await _profile.savePhoto(bytes).timeout(const Duration(seconds: 20));
      if (mounted) {
        setState(() => _preview = null);
        _message('Profile photo saved.');
      }
    } catch (_) {
      if (mounted) {
        _message(
          'Photo not confirmed by the server. Check your connection; a pending write may sync later.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Remove profile photo?'),
        content: const Text('This removes the saved avatar from your account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _busy = true);
    try {
      await _profile.removePhoto().timeout(const Duration(seconds: 20));
      if (mounted) {
        setState(() => _preview = null);
        _message('Profile photo removed.');
      }
    } catch (_) {
      if (mounted) _message('Removal not confirmed. Check your connection.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profile photo')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: _preview == null
                ? const ProfileAvatar(radius: 66)
                : ClipOval(
                    child: Image.memory(
                      _preview!,
                      width: 132,
                      height: 132,
                      fit: BoxFit.cover,
                      errorBuilder: (_, error, stack) =>
                          const Icon(Icons.broken_image_outlined, size: 100),
                    ),
                  ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Choose an illustration or object photo. Your profile image stays private unless you explicitly share a driver avatar.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy ? null : () => _pick(ImageSource.camera),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Take photo'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _pick(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Choose from gallery'),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy || _preview == null ? null : _save,
            child: const Text('Save photo'),
          ),
          TextButton(
            onPressed: _busy ? null : _remove,
            child: const Text('Remove saved photo'),
          ),
          if (_busy) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          const Text(
            'Your image is compressed before saving. A connection is required to confirm changes.',
          ),
        ],
      ),
    ),
  );
}
