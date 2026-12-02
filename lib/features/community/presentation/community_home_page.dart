import 'package:flutter/material.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';

import '../community_view_model_factory.dart';
import '../domain/community.dart';
import '../domain/community_location_repository.dart';
import 'community_home_view_model.dart';
import 'community_widgets.dart';
import 'community_directory_card.dart';
import 'community_join_dialog.dart';
import 'community_leave_dialog.dart';
import 'local_community_page.dart';
import 'my_events_page.dart';
import 'create_community/create_community_page.dart';
import 'create_community/create_community_view_model.dart';

class CommunityHomePage extends StatefulWidget {
  const CommunityHomePage({
    super.key,
    required this.viewModels,
    this.isActive = true,
  });
  final CommunityViewModelFactory viewModels;
  final bool isActive;
  @override
  State<CommunityHomePage> createState() => _CommunityHomePageState();
}

class _CommunityHomePageState extends State<CommunityHomePage> {
  final _search = TextEditingController();
  late final CommunityHomeViewModel _vm = widget.viewModels.home();
  bool _isCreating = false;
  bool _creatingEvent = false;
  bool _showMyEvents = false;
  CreateCommunityViewModel? _createViewModel;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onChanged);
  }

  void _onChanged() {
    final notice = _vm.takeNotice();
    if (notice == null || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final message = switch (notice) {
        CommunityLocalityNotice.loadFailed => l10n.communityLocalityLoadFailed,
        CommunityLocalityNotice.saveFailed => l10n.communityLocalitySaveFailed,
        CommunityLocalityNotice.settingsFailed =>
          l10n.communityLocationSettingsError,
      };
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    });
  }

  @override
  void dispose() {
    _vm.removeListener(_onChanged);
    _vm.dispose();
    _search.dispose();
    _createViewModel?.dispose();
    super.dispose();
  }

  Future<void> _reload() => _vm.reload();
  void _showDirectory(bool more) {
    if (_vm.busy) return;
    _search.clear();
    _vm.showDirectory(more);
  }

  void _createCommunity() {
    if (_isCreating || _vm.busy) return;
    _createViewModel?.dispose();
    _createViewModel = widget.viewModels.createCommunity();
    setState(() => _isCreating = true);
  }

  void _closeCreation({bool local = false}) {
    if (_createViewModel?.state.isSubmitting == true) return;
    setState(() => _isCreating = false);
    if (local) _showDirectory(false);
  }

  void _onCommunityCreated(Community community) {
    setState(() => _isCreating = false);
    _search.clear();
    _vm.onCreated(community);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Comunidad creada. Ya eres su administrador.'),
      ),
    );
  }

  Future<void> _changeLocality() async {
    if (_vm.busy) return;
    _vm.cancelDetection();
    var value = _vm.locality;

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cambiar localidad'),
        content: TextFormField(
          initialValue: value,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Localidad',
            hintText: 'Ejemplo: Lima',
          ),
          onChanged: (text) => value = text,
          onFieldSubmitted: (text) {
            if (text.trim().isNotEmpty) {
              Navigator.pop(dialogContext, text.trim());
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (value.trim().isNotEmpty) {
                Navigator.pop(dialogContext, value.trim());
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (!mounted || result == null) return;

    if (await _vm.chooseLocality(result) && mounted) _search.clear();
  }

  String _localityError(AppLocalizations l10n) => switch (_vm.localityFailure) {
    LocalityFailure.permissionDenied => l10n.communityLocationPermissionDenied,
    LocalityFailure.permissionDeniedForever =>
      l10n.communityLocationPermissionPermanent,
    LocalityFailure.precisionInsufficient =>
      l10n.communityLocationPrecisionRequired,
    LocalityFailure.locationDisabled => l10n.communityLocationDisabled,
    LocalityFailure.geocodingUnavailable => l10n.communityGeocodingUnavailable,
    _ => l10n.communityLocationUnavailable,
  };

  Future<void> _detectLocality() async {
    if (await _vm.detectLocality() && mounted) _search.clear();
  }

  Future<void> _openLocationSettings() => _vm.openSettings();

  Future<void> _open(Community community, bool isMember) async {
    if (_vm.busy) return;
    if (isMember) {
      _vm.selectCommunity(community);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (_) => CommunityJoinDialog(
        community: community,
        loadCreatorName: community.isTopic && community.createdBy != null
            ? () => _vm.loadCreatorName(community.createdBy!)
            : null,
      ),
    );
    if (!mounted || confirmed != true) return;
    final joined = await _vm.join(community);
    if (mounted && !joined && _vm.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(communityError(_vm.error))));
    }
  }

  void _backToDirectory() => _vm.backToDirectory();
  Future<void> _leaveCommunity() async {
    final community = _vm.selected;
    if (community == null || _vm.busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (_) => CommunityLeaveDialog(community: community),
    );
    if (!mounted || confirmed != true) return;
    final left = await _vm.leave();
    if (!mounted) return;
    if (left) {
      _search.clear();
    } else if (_vm.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(communityError(_vm.error))));
    }
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: _vm, builder: _buildPage);

  Widget _buildPage(BuildContext context, Widget? child) {
    final selected = _vm.selected;
    final creatingEvent = _creatingEvent;

    return PopScope(
      canPop:
          !_vm.leaving &&
          !_vm.savingLocality &&
          !_isCreating &&
          !_creatingEvent &&
          !_showMyEvents &&
          (selected == null || !selected.isTopic),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (creatingEvent) return;
        if (_showMyEvents) {
          setState(() => _showMyEvents = false);
        } else if (_isCreating) {
          _closeCreation();
        } else if (_vm.selected?.isTopic == true) {
          _backToDirectory();
        }
      },
      child: _showMyEvents
          ? MyEventsPage(
              viewModels: widget.viewModels,
              onBack: () => setState(() => _showMyEvents = false),
            )
          : _isCreating
          ? CreateCommunityPage(
              viewModel: _createViewModel!,
              onCancel: _closeCreation,
              onLocal: () => _closeCreation(local: true),
              onCreated: _onCommunityCreated,
            )
          : selected != null
          ? IgnorePointer(
              ignoring: _vm.leaving,
              child: LocalCommunityPage(
                key: ValueKey(selected.id),
                community: selected,
                viewModels: widget.viewModels,
                isActive: widget.isActive,
                onCreatingChanged: (value) =>
                    setState(() => _creatingEvent = value),
                onBack: _backToDirectory,
                onLocal: () => _showDirectory(false),
                onMore: () => _showDirectory(true),
                onLeave: _leaveCommunity,
                isLeaving: _vm.leaving,
              ),
            )
          : _buildDirectory(),
    );
  }

  void _searchDirectory() {
    _vm.search(_search.text);
  }

  Widget _buildDirectory() {
    final l10n = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: _reload,
      color: communityPrimary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
        children: [
          if (!_vm.more) ...[
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _vm.savingLocality
                    ? null
                    : () => setState(() => _showMyEvents = true),
                style: TextButton.styleFrom(
                  foregroundColor: communityPrimary,
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 0,
                    vertical: 4,
                  ),
                  textStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                child: Text(l10n.communityMyEvents),
              ),
            ),
            const SizedBox(height: 12),
          ],
          FutureBuilder<CommunityDirectory>(
            future: _vm.directory,
            builder: (context, snapshot) => CommunitySelector(
              onLocal: () => _showDirectory(false),
              onMore: () => _showDirectory(true),
              isMore: _vm.more,
              moreEnabled: snapshot.data?.membershipIds.isNotEmpty ?? false,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: CommunitySearch(
                  controller: _search,
                  hint: l10n.communitySearch,
                  onSearch: _searchDirectory,
                ),
              ),
              const SizedBox(width: 7),
              if (_vm.more)
                SizedBox(
                  width: 84,
                  child: Column(
                    children: [
                      FutureBuilder<bool>(
                        future: _vm.permission,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const SizedBox(
                              height: 20,
                              child: Center(
                                child: SizedBox(
                                  height: 14,
                                  width: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            );
                          }
                          if (snapshot.data != true) {
                            return const SizedBox.shrink();
                          }
                          return _directoryButton(
                            l10n.communityCreate,
                            _vm.joining ? null : _createCommunity,
                            height: 20,
                            fontSize: 11,
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      _directoryButton(
                        _vm.membersOnly
                            ? l10n.communityDirectoryDiscover
                            : l10n.communityDirectoryCommunities,
                        _vm.toggleMembers,
                        height: 20,
                        fontSize: 10.5,
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  width: 76,
                  child: _directoryButton(
                    l10n.communitySearch,
                    _searchDirectory,
                    height: 36,
                    fontSize: 14,
                  ),
                ),
            ],
          ),
          if (_vm.more) ...[
            FutureBuilder<bool>(
              future: _vm.permission,
              builder: (context, snapshot) {
                if (!snapshot.hasError) return const SizedBox.shrink();
                return CommunityFailure(
                  error: snapshot.error,
                  onRetry: _vm.refreshPermission,
                );
              },
            ),
            const SizedBox(height: 14),
          ] else ...[
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l10n.communityDirectoryLocality(_vm.locality),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF73806A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _vm.joining || _vm.savingLocality
                        ? null
                        : _changeLocality,
                    style: TextButton.styleFrom(
                      foregroundColor: communityPrimary,
                      minimumSize: const Size(0, 28),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      textStyle: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    child: Text(l10n.communityChangeLocality),
                  ),
                  TextButton.icon(
                    onPressed:
                        _vm.detectingLocality ||
                            _vm.joining ||
                            _vm.leaving ||
                            _vm.savingLocality
                        ? null
                        : _detectLocality,
                    style: TextButton.styleFrom(
                      foregroundColor: communityPrimary,
                    ),
                    icon: _vm.detectingLocality
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location, size: 18),
                    label: Text(
                      _vm.detectingLocality
                          ? l10n.communityDetectingLocation
                          : l10n.communityDetectLocation,
                    ),
                  ),
                  if (_vm.localityFailure != null) ...[
                    Text(
                      _localityError(l10n),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    if (_vm.localityFailure ==
                            LocalityFailure.precisionInsufficient ||
                        _vm.localityFailure ==
                            LocalityFailure.permissionDeniedForever ||
                        _vm.localityFailure == LocalityFailure.locationDisabled)
                      TextButton(
                        onPressed: _openLocationSettings,
                        child: Text(l10n.communityLocationSettings),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (_vm.joining || _vm.leaving || _vm.savingLocality)
            const LinearProgressIndicator(color: communityPrimary),
          FutureBuilder<CommunityDirectory>(
            key: ValueKey((_vm.more, _vm.locality)),
            future: _vm.directory,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done &&
                  !snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: CircularProgressIndicator(color: communityPrimary),
                  ),
                );
              }
              if (snapshot.hasError && !snapshot.hasData) {
                return CommunityFailure(
                  error: snapshot.error,
                  onRetry: _reload,
                );
              }
              final directory = snapshot.data!;
              final communities = _vm.visibleCommunities(directory);
              if (communities.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _vm.more
                        ? l10n.communityDirectoryTopicEmpty
                        : l10n.communityDirectoryLocalEmpty,
                    textAlign: TextAlign.center,
                  ),
                );
              }
              return Column(
                children: [
                  for (final community in communities)
                    Padding(
                      padding: EdgeInsets.only(
                        left: _vm.more ? 0 : 10,
                        right: _vm.more ? 0 : 10,
                        bottom: 8,
                      ),
                      child: CommunityDirectoryCard(
                        community: community,
                        isMember: directory.membershipIds.contains(
                          community.id,
                        ),
                        enabled:
                            !_vm.joining && !_vm.leaving && !_vm.savingLocality,
                        onOpen: () => _open(
                          community,
                          directory.membershipIds.contains(community.id),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _directoryButton(
    String label,
    VoidCallback? onPressed, {
    required double height,
    required double fontSize,
  }) => SizedBox(
    width: double.infinity,
    height: height,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: communityPrimary,
        foregroundColor: Colors.white,
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
        textStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: fontSize,
          fontWeight: FontWeight.w400,
        ),
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
    ),
  );
}
