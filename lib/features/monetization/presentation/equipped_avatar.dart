import 'package:ecomind_parents/core/widgets/user_avatar.dart';
import 'package:ecomind_parents/features/monetization/domain/equipped_cosmetics.dart';
import 'package:flutter/material.dart';

class EquippedAvatar extends StatelessWidget {
  final String name;
  final String? avatarImageReference;
  final EquippedCosmetics equipped;
  const EquippedAvatar({
    super.key,
    required this.name,
    required this.avatarImageReference,
    required this.equipped,
  });

  static const _overlayAssets = <String, String>{
    'cosmetic_hat': 'assets/images/cosmetic_hat.png',
    'cosmetic_bun': 'assets/images/cosmetic_bun.png',
    'cosmetic_observatorio': 'assets/images/cosmetic_observatorio.png',
  };

  Widget? _layer(String? reference, double size) {
    final asset = _overlayAssets[reference];
    if (asset == null) return null;
    return Image.asset(asset, width: size, height: size, fit: BoxFit.contain);
  }

  @override
  Widget build(BuildContext context) {
    final body = _layer(equipped.body?.imageReference, 76);
    final head = _layer(equipped.head?.imageReference, 44);
    final accessory = _layer(equipped.accessory?.imageReference, 34);
    return SizedBox(
      width: 110,
      height: 110,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          UserAvatar(
            name: name,
            imageReference:
                equipped.avatar?.imageReference ?? avatarImageReference,
            size: 76,
          ),
          ?body,
          if (head != null) Positioned(top: -4, child: head),
          if (accessory != null)
            Positioned(right: 0, bottom: 0, child: accessory),
        ],
      ),
    );
  }
}
