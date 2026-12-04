import 'package:flutter/material.dart';

import '../../widgets/yango_ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About Yango')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Center(child: YangoBrandMark(size: 76)),
          const SizedBox(height: 12),
          const Center(child: YangoWordmark()),
          const SizedBox(height: 8),
          const Text('Version 1.0', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Text('About this app', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text(
            'Yango is an independent educational ride-booking prototype. It is not affiliated with the commercial Yango service. Trips, fares and driver availability are simulations. No real vehicle is dispatched and no payment is collected.',
          ),
          const SizedBox(height: 24),
          Text(
            'Privacy and terms',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Use fictional names, vehicle details and illustrated avatars. Firebase stores account and trip records; Supabase provides the location catalogue. Favorites and preferences are saved locally. Device location suggests an approximate landmark. Online maps are provided by OpenStreetMap. The shared driver trip card is visible to assigned passengers and can remain in trip history.',
          ),
          const SizedBox(height: 16),
          const Text(
            'Do not use this prototype for real transport, emergencies or payments. Log out on shared devices. Profile images can be removed from the profile screen; previously shared trip-card snapshots may remain.',
          ),
          const SizedBox(height: 24),
          Text('Technology', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text(
            'Flutter • Dart • Firebase Authentication • Cloud Firestore • Supabase • SQLite • OpenStreetMap • fl_chart',
          ),
        ],
      ),
    ),
  );
}
