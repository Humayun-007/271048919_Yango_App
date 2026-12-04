import 'package:flutter/material.dart';

import '../../services/trip_feedback_service.dart';

class TripChatScreen extends StatefulWidget {
  final String rideId;
  const TripChatScreen({super.key, required this.rideId});
  @override
  State<TripChatScreen> createState() => _TripChatScreenState();
}

class _TripChatScreenState extends State<TripChatScreen> {
  final _service = TripFeedbackService();
  bool _busy = false;
  Future<void> _send(String text) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await _service.send(widget.rideId, text);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not send. Check connection or trip status.'),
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
    appBar: AppBar(title: const Text('Trip messages')),
    body: SafeArea(
      child: StreamBuilder(
        stream: _service.watch(widget.rideId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Messages unavailable.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!.data();
          if (data == null) {
            return const Center(child: Text('Trip unavailable.'));
          }
          final passenger = data['passengerId'] == _service.uid;
          final assigned = data['driverId'] == _service.uid;
          if ((!passenger && !assigned) || data['driverId'] == '') {
            return const Center(child: Text('Chat opens after acceptance.'));
          }
          final messages = List<dynamic>.from(
            data['tripMessages'] as List? ?? [],
          );
          final open =
              [
                'accepted',
                'on_the_way',
                'arrived',
                'started',
              ].contains(data['status']) &&
              messages.length < 40;
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Trip messages · quick replies only. No personal contact details.',
                ),
              ),
              Expanded(
                child: messages.isEmpty
                    ? const Center(child: Text('No messages yet.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final message = messages[index] as Map;
                          final mine = message['senderId'] == _service.uid;
                          return Align(
                            alignment: mine
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: mine
                                    ? const Color(0xFFFFEBD7)
                                    : const Color(0xFFF5F5F5),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    mine
                                        ? 'You'
                                        : passenger
                                        ? 'Driver'
                                        : 'Passenger',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall,
                                  ),
                                  Text(message['text'] as String),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: open
                    ? Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final text
                              in passenger
                                  ? TripFeedbackService.passengerMessages
                                  : TripFeedbackService.driverMessages)
                            ActionChip(
                              label: Text(text),
                              onPressed: _busy ? null : () => _send(text),
                            ),
                        ],
                      )
                    : const Text(
                        'Messaging is closed or the trip message limit has been reached.',
                      ),
              ),
              if (_busy) const LinearProgressIndicator(),
            ],
          );
        },
      ),
    ),
  );
}
