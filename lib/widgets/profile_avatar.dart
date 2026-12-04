import 'package:flutter/material.dart';

import '../services/profile_service.dart';
import '../utils/app_theme.dart';

class ProfileAvatar extends StatefulWidget {
  final double radius;
  const ProfileAvatar({super.key, this.radius = 43});
  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  final _stream = ProfileService().watchPhoto();
  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _stream,
    builder: (context, snapshot) {
      final bytes = ProfileService.decode(snapshot.data?.data());
      final fallback = Icon(
        Icons.person_outline,
        size: widget.radius,
        color: yangoOrange,
      );
      return CircleAvatar(
        radius: widget.radius,
        backgroundColor: const Color(0xFFFFEBD7),
        child: bytes == null
            ? fallback
            : ClipOval(
                child: Image.memory(
                  bytes,
                  width: widget.radius * 2,
                  height: widget.radius * 2,
                  fit: BoxFit.cover,
                  errorBuilder: (_, error, stack) => fallback,
                ),
              ),
      );
    },
  );
}
