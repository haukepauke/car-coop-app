import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/paper_icons.dart';
import '../../../data/models/car.dart';
import '../../../providers/settings_provider.dart';

class CarAvatar extends ConsumerWidget {
  const CarAvatar({super.key, required this.car, required this.size});

  final Car? car;
  final double size;

  static const _vehicles = {
    'bubble-car',
    'camper',
    'cargo-bike',
    'ice-cream-van',
    'off-road',
    'pickup',
    'scooter',
    'wagon',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (car == null) return SizedBox.square(dimension: size);
    final avatar = car?.avatar;
    if (_vehicles.contains(avatar)) {
      return Image.asset(
        'assets/paper/avatar-$avatar.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      );
    }
    final photo = car?.profilePicturePath;
    if (photo == null || photo.isEmpty) return PaperArt.tuktuk.image(size);
    final server = ref.watch(apiUrlProvider);
    if (server == null || server.isEmpty) return PaperArt.tuktuk.image(size);
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: '$server/uploads/cars/${Uri.encodeComponent(photo)}',
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, _) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        errorWidget: (_, _, _) => PaperArt.tuktuk.image(size),
      ),
    );
  }
}
