import 'package:flutter/material.dart';

import '../models/ride_model.dart';
import '../screens/passenger/ride_tracking_screen.dart';
import '../screens/driver/active_ride_screen.dart';

class RideList extends StatelessWidget {
  final Stream<List<RideModel>> stream;
  final String emptyText;
  final bool driver;
  const RideList({
    super.key,
    required this.stream,
    required this.emptyText,
    this.driver = false,
  });
  @override
  Widget build(BuildContext context) => StreamBuilder<List<RideModel>>(
    stream: stream,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Center(child: Text('Could not load rides.'));
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return RideCards(
        rides: snapshot.data!,
        emptyText: emptyText,
        driver: driver,
      );
    },
  );
}

class RideCards extends StatefulWidget {
  final List<RideModel> rides;
  final String emptyText;
  final bool driver;
  const RideCards({
    super.key,
    required this.rides,
    required this.emptyText,
    this.driver = false,
  });
  @override
  State<RideCards> createState() => _RideCardsState();
}

class _RideCardsState extends State<RideCards> {
  final _search = TextEditingController();
  String _status = 'All', _vehicle = 'All', _sort = 'Newest';
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final rides = widget.rides.where((ride) {
      final match =
          '${ride.pickup} ${ride.destination} ${ride.vehicle} ${ride.statusLabel}'
              .toLowerCase()
              .contains(query);
      final status = switch (_status) {
        'Active' => !ride.finished,
        'Completed' => ride.status == 'completed',
        'Cancelled' => ride.status == 'cancelled',
        _ => true,
      };
      return match && status && (_vehicle == 'All' || ride.vehicle == _vehicle);
    }).toList();
    final pending = DateTime.utc(9999);
    rides.sort(
      (a, b) => switch (_sort) {
        'Oldest' => (a.createdAt ?? pending).compareTo(b.createdAt ?? pending),
        'Lowest fare' => a.fare.compareTo(b.fare),
        'Highest fare' => b.fare.compareTo(a.fare),
        _ => (b.createdAt ?? pending).compareTo(a.createdAt ?? pending),
      },
    );
    Widget filter(
      String label,
      String value,
      List<String> options,
      ValueChanged<String> change,
    ) => DropdownButton<String>(
      isDense: true,
      value: value,
      underline: const SizedBox.shrink(),
      items: options
          .map(
            (option) => DropdownMenuItem(
              value: option,
              child: Text(
                '$label: $option',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          )
          .toList(),
      onChanged: (next) {
        if (next != null) setState(() => change(next));
      },
    );
    final filters = (_status == 'All' ? 0 : 1) + (_vehicle == 'All' ? 0 : 1);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search pickup or destination',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.clear),
                onPressed: () => setState(_search.clear),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              filter('Status', _status, [
                'All',
                'Active',
                'Completed',
                'Cancelled',
              ], (v) => _status = v),
              filter('Vehicle', _vehicle, [
                'All',
                'Economy',
                'Comfort',
                'Bike',
                'Rickshaw',
              ], (v) => _vehicle = v),
              filter('Sort', _sort, [
                'Newest',
                'Oldest',
                'Lowest fare',
                'Highest fare',
              ], (v) => _sort = v),
              TextButton(
                onPressed: () => setState(() {
                  _search.clear();
                  _status = 'All';
                  _vehicle = 'All';
                  _sort = 'Newest';
                }),
                child: const Text('Reset'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${rides.length} result(s) • $filters active filter(s)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
        Expanded(
          child: rides.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      widget.rides.isEmpty
                          ? widget.emptyText
                          : 'No matching rides. Change your filters.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: rides.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final r = rides[i];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.directions_car_outlined),
                        title: Text('${r.pickup} → ${r.destination}'),
                        subtitle: Text('${r.vehicle} • ${r.statusLabel}'),
                        trailing: Text('PKR ${r.fare}'),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => widget.driver
                                ? ActiveRideScreen(rideId: r.id)
                                : RideTrackingScreen(rideId: r.id),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
