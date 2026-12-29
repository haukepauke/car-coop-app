import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/paper_icons.dart';
import '../../../core/extensions/string_extensions.dart';
import '../../../core/services/device_location_service.dart';
import '../../../data/api/parking_api.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/car_provider.dart';
import '../../../providers/parking_provider.dart';
import '../../widgets/common/async_value_widget.dart';
import '../../widgets/common/app_message_dialog.dart';
import '../../widgets/common/car_avatar.dart';
import '../../widgets/common/page_header.dart';

class ParkingScreen extends ConsumerStatefulWidget {
  const ParkingScreen({super.key});

  @override
  ConsumerState<ParkingScreen> createState() => _ParkingScreenState();
}

class _ParkingScreenState extends ConsumerState<ParkingScreen> {
  final _mapController = MapController();
  final _locationService = DeviceLocationService();
  bool _saving = false;

  Future<void> _navigateTo(double lat, double lng) async {
    final l10n = AppLocalizations.of(context)!;
    final uri = Uri.parse('geo:$lat,$lng?q=$lat,$lng');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        await showAppMessageDialog(
          context,
          message: l10n.couldNotOpenNav,
          type: AppMessageType.error,
        );
      }
    }
  }

  Future<void> _setCurrentLocation() async {
    final l10n = AppLocalizations.of(context)!;

    var hasPermission = await _locationService.hasPermission();
    if (!hasPermission) {
      hasPermission = await _locationService.requestPermission();
    }
    if (!hasPermission) {
      if (mounted) {
        await showAppMessageDialog(
          context,
          message: l10n.locationPermissionRequired,
          type: AppMessageType.warning,
        );
      }
      return;
    }

    setState(() => _saving = true);
    try {
      final position = await _locationService.getCurrentLocation();

      final carId = ref.read(selectedCarIdProvider)!;
      await ref.read(parkingApiProvider).createParkingLocation({
        'car': toIri('cars', carId),
        'latitude': position.latitude,
        'longitude': position.longitude,
      });

      ref.invalidate(parkingLocationsProvider(carId));

      final currentLatLng = LatLng(position.latitude, position.longitude);
      _mapController.move(currentLatLng, 15);

      if (mounted) {
        await showAppMessageDialog(
          context,
          message: l10n.parkingSaved,
          type: AppMessageType.success,
        );
      }
    } catch (e) {
      if (mounted) {
        await showAppMessageDialog(context, message: e.toString(), type: AppMessageType.error);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final carId = ref.watch(selectedCarIdProvider);
    final l10n = AppLocalizations.of(context)!;

    if (carId == null) return Center(child: Text(l10n.noCarSelected));

    final parkingAsync = ref.watch(parkingLocationsProvider(carId));

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(icon: PaperArt.parking, title: l10n.parkingTitle),
          Expanded(
            child: AsyncValueWidget(
              value: parkingAsync,
              data: (collection) {
                final last = collection.members.isNotEmpty ? collection.members.first : null;
                final markers = last == null
                    ? <Marker>[]
                    : [
                        Marker(
                          point: LatLng(last.latitude, last.longitude),
                          width: 52,
                          height: 60,
                          alignment: Alignment.topCenter,
                          rotate: true,
                          child: const _ParkedCarPin(),
                        ),
                      ];

                final center = last != null
                    ? LatLng(last.latitude, last.longitude)
                    : const LatLng(51.5, 10.0);

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  clipBehavior: Clip.antiAlias,
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(initialCenter: center, initialZoom: 15),
                    children: [
                      const _OpenStreetMapTiles(),
                      MarkerLayer(markers: markers),
                      SimpleAttributionLayer.singleLink(
                        text: '© OpenStreetMap contributors',
                        backgroundColor: Theme.of(context).colorScheme.surface,
                        foregroundColor: Theme.of(context).colorScheme.primary,
                        onTap: () => launchUrl(
                          Uri.parse('https://www.openstreetmap.org/copyright'),
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                parkingAsync.whenData((c) => c.members.isNotEmpty ? c.members.first : null).value !=
                        null
                    ? OutlinedButton.icon(
                        onPressed: () {
                          final loc = parkingAsync.value!.members.first;
                          _navigateTo(loc.latitude, loc.longitude);
                        },
                        icon: const Icon(PaperIcons.personWalking),
                        label: Text(l10n.navigateToVehicle),
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      )
                    : const SizedBox.shrink(),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _saving ? null : _setCurrentLocation,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(PaperIcons.locationCrosshairs),
                  label: Text(l10n.setParking),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}

class _ParkedCarPin extends ConsumerWidget {
  const _ParkedCarPin();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Positioned(bottom: 0, child: Icon(PaperIcons.locationDot, color: scheme.error, size: 40)),
        CircleAvatar(
          radius: 25,
          backgroundColor: scheme.error,
          child: CircleAvatar(
            radius: 22,
            backgroundColor: scheme.surface,
            child: CarAvatar(car: ref.watch(selectedCarProvider), size: 40),
          ),
        ),
      ],
    );
  }
}

/// Keep the tile client alive across parking screen rebuilds. TileLayer
/// disposes its provider when the map is removed.
class _OpenStreetMapTiles extends StatelessWidget {
  const _OpenStreetMapTiles();

  @override
  Widget build(BuildContext context) => TileLayer(
    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    // Only request visible tiles. flutter_map honours the server's cache
    // headers and revalidates stale tiles with conditional requests.
    panBuffer: 0,
    tileProvider: NetworkTileProvider(
      headers: {'User-Agent': 'CarCoop (net.carcoop.app; +https://car-coop.net)'},
    ),
  );
}
