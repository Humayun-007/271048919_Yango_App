import 'package:flutter/material.dart';

import '../../services/trip_feedback_service.dart';

class RateDriverScreen extends StatefulWidget {
  final String rideId;
  const RateDriverScreen({super.key, required this.rideId});
  @override
  State<RateDriverScreen> createState() => _RateDriverScreenState();
}

class _RateDriverScreenState extends State<RateDriverScreen> {
  final _service = TripFeedbackService();
  int _stars = 5;
  String _review = TripFeedbackService.reviewOptions.first;
  bool _busy = false;
  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await _service.rate(widget.rideId, _stars, _review);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Rating could not be saved. Check connection or existing rating.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Rate your ride')),
    body: SafeArea(
      child: StreamBuilder(
        stream: _service.watch(widget.rideId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Rating unavailable.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!.data();
          if (data == null ||
              data['passengerId'] != _service.uid ||
              data['status'] != 'completed') {
            return const Center(child: Text('Complete your ride first.'));
          }
          final existing = data['tripRating'] as Map?;
          if (existing != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 56,
                      color: Colors.green,
                    ),
                    const Text('Rating saved'),
                    Text('${existing['stars']} / 5 stars'),
                    Text('${existing['review']}'),
                  ],
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'How was your trip?',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      tooltip: '$i stars',
                      onPressed: _busy
                          ? null
                          : () => setState(() => _stars = i),
                      icon: Icon(
                        i <= _stars ? Icons.star : Icons.star_border,
                        color: Colors.orange,
                        size: 32,
                      ),
                    ),
                ],
              ),
              Text('$_stars / 5 stars'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final review in TripFeedbackService.reviewOptions)
                    ChoiceChip(
                      label: Text(review),
                      selected: _review == review,
                      onSelected: _busy
                          ? null
                          : (_) => setState(() => _review = review),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_busy ? 'Saving…' : 'Submit rating'),
              ),
            ],
          );
        },
      ),
    ),
  );
}
