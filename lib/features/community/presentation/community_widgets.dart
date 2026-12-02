import 'package:ecomind_parents/core/api_exception.dart';
import 'package:flutter/material.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';

const communityPrimary = Color(0xFF69A44E);
const communityDarkGreen = Color(0xFF4D7C38);
const communityGoalGreen = Color(0xFF27894A);

Color communityGreen(BuildContext context) {
  final theme = Theme.of(context);
  return theme.brightness == Brightness.light
      ? theme.colorScheme.onPrimaryContainer
      : theme.colorScheme.primary;
}

void communityComingSoon(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Esta función estará disponible próximamente.'),
    ),
  );
}

String communityError(Object? error) {
  if (error is FormatException) return error.message;
  if (error is ApiException) {
    if (error.statusCode == 401) {
      return 'Tu sesión venció. Vuelve a iniciar sesión.';
    }
    if (error.statusCode == 403) {
      if (error.code == 'COMMUNITY_CREATOR_NOT_PARENT') {
        return 'Solo los usuarios con rol padre pueden crear comunidades.';
      }
      return 'No tienes permiso para realizar esta acción.';
    }
    if (error.message.trim().isNotEmpty &&
        error.code != ApiException.unknownCode) {
      return error.message;
    }
    if (error.statusCode == 409) {
      return 'No se pudo completar la operación. '
          'Actualiza el listado para revisar tu membresía.';
    }
  }
  return 'No se pudo completar la solicitud. Inténtalo nuevamente.';
}

class CommunityCard extends StatelessWidget {
  const CommunityCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class CommunitySelector extends StatelessWidget {
  const CommunitySelector({
    super.key,
    required this.onLocal,
    this.onMore,
    this.isMore = false,
    this.moreEnabled = true,
  });

  final VoidCallback onLocal;
  final VoidCallback? onMore;
  final bool isMore;
  final bool moreEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(100),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 7,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            _segment(context, l10n.communityLocal, !isMore, onLocal),
            _segment(
              context,
              l10n.communityMore,
              isMore,
              moreEnabled ? onMore ?? () => communityComingSoon(context) : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    String label,
    bool selected,
    VoidCallback? onTap,
  ) => Expanded(
    child: TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: selected ? communityPrimary : Colors.transparent,
        foregroundColor: selected ? Colors.white : communityDarkGreen,
        disabledForegroundColor: const Color(0xFFAAAAAA),
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Text(label, textAlign: TextAlign.center),
    ),
  );
}

class CommunitySearch extends StatelessWidget {
  const CommunitySearch({
    super.key,
    required this.controller,
    required this.onSearch,
    this.hint = 'Buscar',
  });

  final TextEditingController controller;
  final VoidCallback onSearch;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: TextField(
        controller: controller,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => onSearch(),
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
          isDense: true,
          prefixIcon: Icon(
            Icons.menu,
            size: 22,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 42,
            minHeight: 42,
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 40,
            minHeight: 42,
          ),
          suffixIcon: IconButton(
            tooltip: AppLocalizations.of(context).communitySearch,
            onPressed: onSearch,
            icon: Icon(
              Icons.search,
              size: 24,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
        ),
      ),
    );
  }
}

class CommunityFailure extends StatelessWidget {
  const CommunityFailure({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Text(communityError(error), textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    );
  }
}

class CommunityImage extends StatelessWidget {
  const CommunityImage({super.key, required this.url, this.size = 48});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final placeholder = ColoredBox(
      color: colors.primaryContainer,
      child: Center(
        child: Icon(Icons.eco_outlined, color: colors.onPrimaryContainer),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox.square(
        dimension: size,
        child: url == null || url!.trim().isEmpty
            ? placeholder
            : Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, error, stackTrace) => placeholder,
              ),
      ),
    );
  }
}
