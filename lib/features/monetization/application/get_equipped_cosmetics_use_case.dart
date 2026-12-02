import 'package:ecomind_parents/features/monetization/domain/equipped_cosmetics.dart';
import 'package:ecomind_parents/features/monetization/domain/monetization_repository.dart';
import 'package:ecomind_parents/features/monetization/domain/store_catalog.dart';

class GetEquippedCosmeticsUseCase {
  final MonetizationRepository repository;
  const GetEquippedCosmeticsUseCase({required this.repository});

  Future<EquippedCosmetics> execute() async {
    final catalog = await repository.getCatalog();
    final inventory = await repository.getInventory();
    final equippedIds = inventory.cosmetics
        .where((item) => item.equipped)
        .map((item) => item.cosmeticId)
        .toSet();

    Cosmetic? inSlot(CosmeticType type) {
      for (final item in catalog.cosmetics) {
        if (item.type == type && equippedIds.contains(item.id)) return item;
      }
      return null;
    }

    return EquippedCosmetics(
      avatar: inSlot(CosmeticType.avatar),
      head: inSlot(CosmeticType.head),
      body: inSlot(CosmeticType.body),
      accessory: inSlot(CosmeticType.accessory),
    );
  }
}
