import 'package:ecomind_parents/features/monetization/domain/monetization_repository.dart';

class PurchaseGemPackageUseCase {
  final MonetizationRepository repository;
  const PurchaseGemPackageUseCase({required this.repository});

  Future<int> execute(
    String packageId,
    String paymentMethod,
    String sourceToken,
    String email,
  ) => repository.purchaseGemPackage(
    packageId,
    paymentMethod,
    sourceToken,
    email,
  );
}
