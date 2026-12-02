import 'package:ecomind_parents/features/monetization/application/buy_store_item_use_case.dart';
import 'package:ecomind_parents/features/monetization/domain/monetization_exception.dart';
import 'package:ecomind_parents/features/monetization/domain/inventory.dart';
import 'package:ecomind_parents/features/monetization/domain/store_catalog.dart';
import 'package:ecomind_parents/features/monetization/infrastructure/payment_public_config.dart';
import 'package:ecomind_parents/features/monetization/presentation/store/store_state.dart';
import 'package:ecomind_parents/features/monetization/presentation/store/store_view_model.dart';
import 'package:ecomind_parents/features/monetization/presentation/store/payment_checkout_page.dart';
import 'package:flutter/material.dart';

class StorePage extends StatefulWidget {
  final StoreViewModel viewModel;
  final Future<void> Function()? onBalanceChanged;

  const StorePage({super.key, required this.viewModel, this.onBalanceChanged});

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_feedback);
    widget.viewModel.load();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_feedback);
    super.dispose();
  }

  void _feedback() {
    final state = widget.viewModel.state;
    if (!mounted || (state.error == null && !state.operationSucceeded)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (state.operationSucceeded) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('La tienda se actualizó correctamente.'),
          ),
        );
        await widget.onBalanceChanged?.call();
      } else if (state.error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_errorMessage(state.error!))));
      }
      widget.viewModel.consumeFeedback();
    });
  }

  String _errorMessage(MonetizationError error) => switch (error) {
    MonetizationError.insufficientGems => 'No tienes suficientes gemas.',
    MonetizationError.alreadyOwned => 'Este producto ya está en tu inventario.',
    MonetizationError.connection => 'No se pudo conectar con la tienda.',
    MonetizationError.sessionExpired =>
      'Tu sesión venció. Inicia sesión nuevamente.',
    MonetizationError.notFound => 'El producto ya no está disponible.',
    MonetizationError.paymentRejected => 'El proveedor rechazó el pago.',
    MonetizationError.unknown => 'No pudimos completar la operación.',
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final state = widget.viewModel.state;
        if (state.isLoading && state.catalog.cosmetics.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.error != null && state.catalog.cosmetics.isEmpty) {
          return _StoreError(onRetry: widget.viewModel.load);
        }
        return RefreshIndicator(
          onRefresh: widget.viewModel.load,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _StoreHeader(state: state, viewModel: widget.viewModel),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                sliver: _content(state),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _content(StoreState state) {
    if (state.showInventory) {
      return state.category == StoreCategory.multipliers
          ? _BoostInventoryList(inventory: state.inventory)
          : _InventoryGrid(state: state, viewModel: widget.viewModel);
    }
    return switch (state.category) {
      StoreCategory.cosmetics => _CosmeticsGrid(
        state: state,
        viewModel: widget.viewModel,
      ),
      StoreCategory.multipliers => _BoostersList(
        state: state,
        viewModel: widget.viewModel,
      ),
      StoreCategory.gems => _GemPackagesGrid(
        packages: state.catalog.gemPackages,
        viewModel: widget.viewModel,
      ),
    };
  }
}

class _StoreHeader extends StatelessWidget {
  final StoreState state;
  final StoreViewModel viewModel;
  const _StoreHeader({required this.state, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          Text(
            'Store',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
          Text(
            'Personaliza tu experiencia ecológica.',
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _CategoryTab(
                  text: 'Avatares y\ncosméticos',
                  selected: state.category == StoreCategory.cosmetics,
                  onPressed: () {
                    viewModel.setInventoryVisible(false);
                    viewModel.selectCategory(StoreCategory.cosmetics);
                  },
                ),
              ),
              const SizedBox(width: 3),
              Expanded(
                child: _CategoryTab(
                  text: 'Multiplicadores y\nprotectores',
                  selected: state.category == StoreCategory.multipliers,
                  onPressed: () {
                    viewModel.setInventoryVisible(false);
                    viewModel.selectCategory(StoreCategory.multipliers);
                  },
                ),
              ),
              const SizedBox(width: 3),
              Expanded(
                child: _CategoryTab(
                  text: 'Gemas',
                  selected: state.category == StoreCategory.gems,
                  onPressed: () {
                    viewModel.setInventoryVisible(false);
                    viewModel.selectCategory(StoreCategory.gems);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (state.category != StoreCategory.gems) ...[
            Row(
              children: [
                Expanded(
                  child: _ModeButton(
                    text: 'Tienda',
                    selected: !state.showInventory,
                    onPressed: () => viewModel.setInventoryVisible(false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ModeButton(
                    text: 'Mi inventario',
                    selected: state.showInventory,
                    onPressed: () => viewModel.setInventoryVisible(true),
                  ),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 4),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              state.showInventory
                  ? 'Mi inventario'
                  : switch (state.category) {
                      StoreCategory.cosmetics => 'Avatares y cosméticos',
                      StoreCategory.multipliers =>
                        'Multiplicadores y protectores',
                      StoreCategory.gems => 'Paquetes de gemas',
                    },
              style: TextStyle(
                color: colors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onPressed;
  const _ModeButton({
    required this.text,
    required this.selected,
    required this.onPressed,
  });
  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      backgroundColor: selected ? Theme.of(context).colorScheme.primary : null,
      foregroundColor: selected
          ? Theme.of(context).colorScheme.onPrimary
          : Theme.of(context).colorScheme.onSurface,
      minimumSize: const Size(0, 34),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      shape: const StadiumBorder(),
    ),
    child: Text(text),
  );
}

class _CategoryTab extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onPressed;

  const _CategoryTab({
    required this.text,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: selected ? colors.primary : colors.surfaceContainerHigh,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          height: 36,
          child: Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                fontSize: 9,
                height: 1.15,
                fontWeight: FontWeight.w500,
                color: selected ? colors.onPrimary : colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CosmeticsGrid extends StatelessWidget {
  final StoreState state;
  final StoreViewModel viewModel;
  const _CosmeticsGrid({required this.state, required this.viewModel});
  @override
  Widget build(BuildContext context) => SliverGrid.builder(
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: .78,
    ),
    itemCount: state.catalog.cosmetics.length,
    itemBuilder: (context, index) {
      final item = state.catalog.cosmetics[index];
      final owned = state.inventory.cosmetics
          .where((e) => e.cosmeticId == item.id)
          .firstOrNull;
      return _ProductCard(
        title: item.name,
        subtitle: _cosmeticTypeName(item.type),
        price: owned == null ? item.priceInGems : null,
        icon: _cosmeticIcon(item.type),
        imageReference: item.imageReference,
        busy: state.busyItemId == item.id,
        ownedLabel: owned == null
            ? null
            : (owned.equipped ? 'Equipado' : 'En inventario'),
        isOwned: owned != null,
        actionLabel: owned == null
            ? 'Comprar'
            : (owned.equipped ? 'Desequipar' : 'Equipar'),
        onAction: owned == null
            ? () => viewModel.purchase(StoreItemKind.cosmetic, item.id)
            : () => viewModel.changeEquipment(item.id, !owned.equipped),
      );
    },
  );
}

class _BoostersList extends StatelessWidget {
  final StoreState state;
  final StoreViewModel viewModel;
  const _BoostersList({required this.state, required this.viewModel});
  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      ...state.catalog.multipliers.map((item) {
        final active = state.inventory.multipliers
            .where(
              (owned) =>
                  owned.multiplierId == item.id &&
                  owned.isActive(DateTime.now()),
            )
            .toList();
        return _WideProductCard(
          title: 'Multiplicador x${_formatFactor(item.factor)}',
          description:
              'Recibe ${_formatFactor(item.factor)}x más EcoPoints durante '
              '${item.durationMinutes} minutos.',
          price: item.priceInGems,
          icon: Icons.auto_graph,
          busy: state.busyItemId == item.id,
          statusLabel: active.isEmpty
              ? null
              : 'Activo: ${active.length} ${active.length == 1 ? 'compra' : 'compras'}',
          onBuy: () => viewModel.purchase(StoreItemKind.multiplier, item.id),
        );
      }),
      ...state.catalog.streakProtectors.map((item) {
        final quantity = state.inventory.protectors
            .where((owned) => owned.protectorId == item.id)
            .fold<int>(0, (total, owned) => total + owned.quantity);
        return _WideProductCard(
          title: 'Protector de racha',
          description: 'Evita perder tu racha durante un día.',
          price: item.priceInGems,
          icon: Icons.shield_outlined,
          busy: state.busyItemId == item.id,
          statusLabel: quantity > 0 ? 'En inventario: $quantity' : null,
          onBuy: () => viewModel.purchase(StoreItemKind.protector, item.id),
        );
      }),
    ];
    return SliverList.separated(
      itemCount: items.length,
      itemBuilder: (_, index) => items[index],
      separatorBuilder: (_, _) => const SizedBox(height: 12),
    );
  }
}

class _BoostInventoryList extends StatelessWidget {
  final Inventory inventory;
  const _BoostInventoryList({required this.inventory});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final active = inventory.multipliers
        .where((item) => item.isActive(now))
        .toList();
    final protectors = inventory.protectors
        .where((item) => item.quantity > 0)
        .toList();
    if (active.isEmpty && protectors.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text('No tienes multiplicadores activos ni protectores.'),
        ),
      );
    }
    final colors = Theme.of(context).colorScheme;
    final rows = <Widget>[
      for (final item in active)
        ListTile(
          leading: const Icon(Icons.auto_graph),
          title: Text('Multiplicador x${_formatFactor(item.factor)}'),
          subtitle: Text(
            'Activo hasta ${_timeLabel(item.expiresAt.toLocal())}',
          ),
          trailing: Text('Activo', style: TextStyle(color: colors.primary)),
        ),
      for (final item in protectors)
        ListTile(
          leading: const Icon(Icons.shield_outlined),
          title: const Text('Protector de racha'),
          subtitle: const Text(
            'Se usa automáticamente cuando protege tu racha.',
          ),
          trailing: Text(
            'x${item.quantity}',
            style: TextStyle(color: colors.primary),
          ),
        ),
    ];
    return SliverList.separated(
      itemCount: rows.length,
      itemBuilder: (_, index) =>
          Card(color: colors.surfaceContainer, child: rows[index]),
      separatorBuilder: (_, _) => const SizedBox(height: 8),
    );
  }
}

String _timeLabel(DateTime value) =>
    '${value.day}/${value.month} ${value.hour.toString().padLeft(2, '0')}:'
    '${value.minute.toString().padLeft(2, '0')}';

class _GemPackagesGrid extends StatelessWidget {
  final List<GemPackage> packages;
  final StoreViewModel viewModel;
  const _GemPackagesGrid({required this.packages, required this.viewModel});
  @override
  Widget build(BuildContext context) => SliverGrid.builder(
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: .9,
    ),
    itemCount: packages.length,
    itemBuilder: (context, index) {
      final item = packages[index];
      return _ProductCard(
        title: item.name,
        subtitle: '${item.gemAmount} gemas',
        cashPrice: '${item.currency} ${item.price.toStringAsFixed(2)}',
        icon: Icons.diamond_outlined,
        imageReference: item.price == 3.99 ? 'gem_pack_0' : 'gem_pack_1',
        actionLabel: 'Comprar',
        busy: viewModel.state.busyItemId == item.id,
        onAction: () => showDialog<void>(
          context: context,
          builder: (_) => _GemPaymentDialog(item: item, viewModel: viewModel),
        ),
      );
    },
  );
}

class _GemPaymentDialog extends StatefulWidget {
  final GemPackage item;
  final StoreViewModel viewModel;
  const _GemPaymentDialog({required this.item, required this.viewModel});

  @override
  State<_GemPaymentDialog> createState() => _GemPaymentDialogState();
}

class _GemPaymentDialogState extends State<_GemPaymentDialog> {
  String? _provider;
  bool _processing = false;
  String? _error;

  void _selectProvider(String provider) {
    const culqiKey = PaymentPublicConfig.culqiPublicKey;
    const paypalId = PaymentPublicConfig.paypalClientId;
    if ((provider == 'CULQI' && culqiKey.isEmpty) ||
        (provider == 'PAYPAL' && paypalId.isEmpty)) {
      setState(
        () => _error = 'Falta configurar la clave pública del proveedor.',
      );
      return;
    }
    if (provider == 'PAYPAL' &&
        !{'PEN', 'USD'}.contains(widget.item.currency.toUpperCase())) {
      setState(() => _error = 'PayPal admite paquetes en PEN o USD.');
      return;
    }
    setState(() {
      _provider = provider;
      _error = null;
    });
  }

  Future<void> _pay(PaymentToken result) async {
    if (_processing) return;
    setState(() => _processing = true);
    final ok = await widget.viewModel.payForGems(
      widget.item.id,
      result.method,
      result.token,
      result.email.isNotEmpty ? result.email : 'buyer@ecomind.com',
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _processing = false;
        _provider = null;
        _error = 'No se pudo completar el pago. Inténtalo de nuevo.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      backgroundColor: colors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset('assets/images/ic_gem.png', width: 32, height: 32),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.name,
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${widget.item.gemAmount} gemas',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${widget.item.currency == 'PEN' ? 'S/' : widget.item.currency} '
                  '${widget.item.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: colors.tertiary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: _processing ? null : () => Navigator.pop(context),
                  icon: Icon(
                    Icons.close,
                    color: colors.onSurfaceVariant,
                    size: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_processing) ...[
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  child: CircularProgressIndicator(color: colors.primary),
                ),
              ),
              Center(
                child: Text(
                  'Procesando pago…',
                  style: TextStyle(color: colors.onSurface),
                ),
              ),
            ] else if (_provider == null) ...[
              Text(
                'Elige un método de pago de prueba',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _PaymentMethodCard(
                      title: 'Tarjeta / Yape',
                      subtitle: 'Procesado por Culqi',
                      provider: 'CULQI',
                      onTap: () => _selectProvider('CULQI'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PaymentMethodCard(
                      title: 'PayPal',
                      subtitle: 'Cuenta de PayPal',
                      provider: 'PAYPAL',
                      onTap: () => _selectProvider('PAYPAL'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              TextButton.icon(
                onPressed: () => setState(() => _provider = null),
                icon: const Icon(Icons.chevron_left, size: 18),
                label: const Text('Volver'),
              ),
              SizedBox(
                height: 400,
                child: PaymentCheckoutView(
                  key: ValueKey(_provider),
                  package: widget.item,
                  provider: _provider!,
                  onToken: _pay,
                  onError: () => setState(() {
                    _provider = null;
                    _error = 'El proveedor no pudo completar el pago.';
                  }),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: colors.onErrorContainer,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String provider;
  final VoidCallback onTap;
  const _PaymentMethodCard({
    required this.title,
    required this.subtitle,
    required this.provider,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outline, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: Column(
            children: [
              Container(
                width: 60,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: provider == 'CULQI'
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 33,
                            height: 15,
                            child: Stack(
                              children: [
                                Positioned(
                                  left: 2,
                                  child: Container(
                                    width: 15,
                                    height: 15,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFEB001B),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 15,
                                  child: Container(
                                    width: 15,
                                    height: 15,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFF79E1B),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'yape',
                            style: const TextStyle(
                              color: Color(0xFFD7A7E7),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              height: 1,
                            ),
                          ),
                        ],
                      )
                    : const Text(
                        'PayPal',
                        style: TextStyle(
                          color: Color(0xFF85C8F5),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 9),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InventoryGrid extends StatelessWidget {
  final StoreState state;
  final StoreViewModel viewModel;
  const _InventoryGrid({required this.state, required this.viewModel});
  @override
  Widget build(BuildContext context) {
    final owned = state.inventory.cosmetics;
    if (owned.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: Text('Tu inventario está vacío.')),
      );
    }
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: .78,
      ),
      itemCount: owned.length,
      itemBuilder: (context, index) {
        final inventoryItem = owned[index];
        final item = state.catalog.cosmetics
            .where((e) => e.id == inventoryItem.cosmeticId)
            .firstOrNull;
        if (item == null) return const SizedBox.shrink();
        return _ProductCard(
          title: item.name,
          subtitle: _cosmeticTypeName(item.type),
          icon: _cosmeticIcon(item.type),
          imageReference: item.imageReference,
          busy: state.busyItemId == item.id,
          ownedLabel: inventoryItem.equipped ? 'Equipado' : 'En inventario',
          isOwned: true,
          actionLabel: inventoryItem.equipped ? 'Desequipar' : 'Equipar',
          onAction: () =>
              viewModel.changeEquipment(item.id, !inventoryItem.equipped),
        );
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int? price;
  final String? cashPrice;
  final IconData icon;
  final String? imageReference;
  final String? ownedLabel;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool busy;
  final bool isOwned;
  const _ProductCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.imageReference,
    this.price,
    this.cashPrice,
    this.ownedLabel,
    this.actionLabel,
    this.onAction,
    this.busy = false,
    this.isOwned = false,
  });
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: isOwned ? colors.primaryContainer : colors.surfaceContainer,
      elevation: isOwned ? 0 : 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: !isOwned ? BorderSide.none : BorderSide(color: colors.primary),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
        child: Column(
          children: [
            if (ownedLabel != null)
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  ownedLabel!,
                  style: TextStyle(fontSize: 9, color: colors.primary),
                ),
              ),
            Expanded(
              child: _ProductImage(
                imageReference: imageReference,
                fallbackIcon: icon,
              ),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            if (price != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/ic_gem.png', width: 18),
                  const SizedBox(width: 4),
                  Text('$price'),
                ],
              ),
            if (cashPrice != null)
              Text(
                cashPrice!,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            if (actionLabel != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: SizedBox(
                  height: 30,
                  child: FilledButton(
                    onPressed: busy ? null : onAction,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(72, 26),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      textStyle: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    child: busy
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(actionLabel!),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String? imageReference;
  final IconData fallbackIcon;

  const _ProductImage({
    required this.imageReference,
    required this.fallbackIcon,
  });

  static const assets = <String, String>{
    'avatar_alex': 'assets/images/avatar_alex.png',
    'avatar_leaf': 'assets/images/avatar_leafwings.png',
    'avatar_leafwings': 'assets/images/avatar_leafwings.png',
    'avatar_lunalunette': 'assets/images/avatar_lunalunette.png',
    'avatar_mickey': 'assets/images/avatar_mickey.png',
    'avatar_ranma': 'assets/images/avatar_ranma.png',
    'avatar_rosalina': 'assets/images/avatar_rosalina.png',
    'avatar_salsolcito': 'assets/images/avatar_salsolcito.png',
    'avatar_sonic': 'assets/images/avatar_sonic.png',
    'cosmetic_bun': 'assets/images/cosmetic_bun.png',
    'cosmetic_hat': 'assets/images/cosmetic_hat.png',
    'cosmetic_observatorio': 'assets/images/cosmetic_observatorio.png',
    'gem_pack_0': 'assets/images/gem_pack_0.png',
    'gem_pack_1': 'assets/images/gem_pack_1.png',
    'gem_pack_2': 'assets/images/gem_pack_2.png',
    'gem_pack_3': 'assets/images/gem_pack_3.png',
    'gem_pack_4': 'assets/images/gem_pack_4.png',
  };

  @override
  Widget build(BuildContext context) {
    final asset = assets[imageReference];
    if (asset == null) {
      return Icon(
        fallbackIcon,
        size: 70,
        color: Theme.of(context).colorScheme.primary,
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Image.asset(asset, fit: BoxFit.contain),
    );
  }
}

class _WideProductCard extends StatelessWidget {
  final String title;
  final String description;
  final int price;
  final IconData icon;
  final bool busy;
  final String? statusLabel;
  final VoidCallback onBuy;
  const _WideProductCard({
    required this.title,
    required this.description,
    required this.price,
    required this.icon,
    required this.busy,
    this.statusLabel,
    required this.onBuy,
  });
  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.surfaceContainer,
    elevation: 3,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(description, style: const TextStyle(fontSize: 10)),
                if (statusLabel != null)
                  Text(
                    statusLabel!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Row(
                  children: [
                    Image.asset('assets/images/ic_gem.png', width: 20),
                    Text(' $price'),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: SizedBox(
                    height: 30,
                    child: FilledButton(
                      onPressed: busy ? null : onBuy,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(74, 26),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: const StadiumBorder(),
                      ),
                      child: busy
                          ? const SizedBox.square(
                              dimension: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Comprar',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Image.asset(
            icon == Icons.shield_outlined
                ? 'assets/images/world_streak_protector.png'
                : title.contains('3')
                ? 'assets/images/world_trophy.png'
                : title.contains('2')
                ? 'assets/images/world_run.png'
                : 'assets/images/world_happy.png',
            width: 92,
            height: 92,
            fit: BoxFit.contain,
          ),
        ],
      ),
    ),
  );
}

class _StoreError extends StatelessWidget {
  final VoidCallback onRetry;
  const _StoreError({required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('No pudimos cargar la tienda.'),
        const SizedBox(height: 12),
        FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
      ],
    ),
  );
}

String _cosmeticTypeName(CosmeticType type) => switch (type) {
  CosmeticType.avatar => 'Avatar',
  CosmeticType.head => 'Sombrero',
  CosmeticType.body => 'Vestimenta',
  CosmeticType.accessory => 'Accesorio',
  CosmeticType.unknown => 'Cosmético',
};

IconData _cosmeticIcon(CosmeticType type) => switch (type) {
  CosmeticType.avatar => Icons.person_outline,
  CosmeticType.head => Icons.face_retouching_natural,
  CosmeticType.body => Icons.checkroom,
  CosmeticType.accessory => Icons.auto_awesome,
  CosmeticType.unknown => Icons.redeem,
};

String _formatFactor(double factor) {
  return factor == factor.roundToDouble()
      ? factor.toInt().toString()
      : factor.toStringAsFixed(1);
}
