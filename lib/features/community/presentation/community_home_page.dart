import 'package:flutter/material.dart';
import 'package:ecomind_parents/l10n/app_localizations.dart';

import '../application/can_create_topic_community_use_case.dart';
import '../application/create_topic_community_use_case.dart';
import '../application/upload_community_icon_use_case.dart';
import '../application/get_current_locality_use_case.dart';
import '../domain/community.dart';
import '../domain/community_location_repository.dart';
import '../domain/community_locality_repository.dart';
import '../infrastructure/device_community_location_repository.dart';
import '../infrastructure/community_repository.dart';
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
    required this.repository,
    this.isActive = true,
    this.locationRepository = const DeviceCommunityLocationRepository(),
    this.localityRepository,
  });

  final CommunityRepository repository;
  final bool isActive;
  final CommunityLocationRepository locationRepository;
  final CommunityLocalityRepository? localityRepository;

  @override
  State<CommunityHomePage> createState() => _CommunityHomePageState();
}

class _CommunityHomePageState extends State<CommunityHomePage> {
  final _search = TextEditingController();
  String _locality = 'Lima';
  String _query = '';
  bool _joining = false;
  bool _more = false;
  bool _membersOnly = true;
  Community? _selected;
  Community? _localCommunity;
  bool _leaving = false;
  bool _isCreating = false;
  bool _creatingEvent = false;
  bool _showMyEvents = false;
  bool _detectingLocality = false;
  bool _savingLocality = false;
  LocalityFailure? _localityFailure;
  int _localityRequest = 0;
  CreateCommunityViewModel? _createViewModel;
  late Future<bool> _permission = widget.repository.canCreateTopicCommunity();

  late Future<CommunityDirectory> _directory = _loadInitialDirectory();

  Future<CommunityDirectory> _loadInitialDirectory() async {
    final request = _localityRequest;
    try {
      final saved = await widget.localityRepository?.getLocality();
      if (mounted && request == _localityRequest && saved != null) {
        setState(() => _locality = saved);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).communityLocalityLoadFailed,
            ),
          ),
        );
      }
    }
    final directory = await widget.repository.getDirectory('');
    final joined = directory.communities
        .where(
          (item) => !item.isTopic && directory.membershipIds.contains(item.id),
        )
        .firstOrNull;
    if (mounted &&
        joined != null &&
        request == _localityRequest &&
        !_more &&
        _selected == null) {
      setState(() {
        _selected = joined;
        _localCommunity = joined;
        _locality = joined.locality;
      });
    }
    return (
      communities: directory.communities
          .where((item) => item.locality == _locality)
          .toList(),
      membershipIds: directory.membershipIds,
    );
  }

  @override
  void dispose() {
    _search.dispose();
    _createViewModel?.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final request = _more
        ? widget.repository.getTopicDirectory()
        : widget.repository.getDirectory(_locality);
    setState(() {
      _directory = request;
    });

    try {
      await request;
    } catch (_) {
      // FutureBuilder muestra el error y permite reintentar.
    }
  }

  void _showDirectory(bool more) {
    if (_joining || _leaving || _savingLocality) return;
    setState(() {
      _localityRequest++;
      _detectingLocality = false;
      _localityFailure = null;
      _more = more;
      _selected = more ? null : _localCommunity;
      _query = '';
      _search.clear();
      if (more) _permission = widget.repository.canCreateTopicCommunity();
    });
    if (!more && _localCommunity != null) return;
    _reload();
  }

  void _createCommunity() {
    if (_isCreating || _joining || _leaving) return;
    _createViewModel?.dispose();
    _createViewModel = CreateCommunityViewModel(
      checkPermission: CanCreateTopicCommunityUseCase(
        repository: widget.repository,
      ),
      createCommunity: CreateTopicCommunityUseCase(
        repository: widget.repository,
      ),
      uploadIcon: UploadCommunityIconUseCase(repository: widget.repository),
    );
    setState(() => _isCreating = true);
  }

  void _closeCreation({bool local = false}) {
    if (_createViewModel?.state.isSubmitting == true) return;
    setState(() => _isCreating = false);
    if (local) _showDirectory(false);
  }

  void _onCommunityCreated(Community community) {
    setState(() {
      _isCreating = false;
      _more = true;
      _membersOnly = true;
      _query = '';
      _search.clear();
      _selected = community;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Comunidad creada. Ya eres su administrador.'),
      ),
    );
  }

  Future<void> _changeLocality() async {
    if (_joining || _leaving || _savingLocality) return;
    setState(() {
      _localityRequest++;
      _detectingLocality = false;
      _localityFailure = null;
    });
    var value = _locality;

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

    if (!await _persistLocality(result) || !mounted) return;

    _locality = result;
    _query = '';
    _search.clear();
    await _reload();
  }

  Future<bool> _persistLocality(String locality) async {
    setState(() => _savingLocality = true);
    try {
      await widget.localityRepository?.saveLocality(locality);
      return mounted;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).communityLocalitySaveFailed,
            ),
          ),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _savingLocality = false);
    }
  }

  Future<void> _detectLocality() async {
    if (_detectingLocality ||
        _joining ||
        _leaving ||
        _savingLocality ||
        _more) {
      return;
    }
    final request = ++_localityRequest;
    setState(() {
      _detectingLocality = true;
      _localityFailure = null;
    });
    try {
      final locality = await GetCurrentLocalityUseCase(
        widget.locationRepository,
      )();
      if (!mounted ||
          request != _localityRequest ||
          _more ||
          _selected != null) {
        return;
      }
      if (!await _persistLocality(locality) ||
          !mounted ||
          request != _localityRequest) {
        return;
      }
      setState(() {
        _locality = locality;
        _query = '';
        _search.clear();
      });
      await _reload();
    } catch (error) {
      if (!mounted || request != _localityRequest) return;
      setState(() {
        _localityFailure = error is LocalityException
            ? error.reason
            : LocalityFailure.locationUnavailable;
      });
    } finally {
      if (mounted && request == _localityRequest) {
        setState(() => _detectingLocality = false);
      }
    }
  }

  String _localityError(AppLocalizations l10n) => switch (_localityFailure) {
    LocalityFailure.permissionDenied => l10n.communityLocationPermissionDenied,
    LocalityFailure.permissionDeniedForever =>
      l10n.communityLocationPermissionPermanent,
    LocalityFailure.precisionInsufficient =>
      l10n.communityLocationPrecisionRequired,
    LocalityFailure.locationDisabled => l10n.communityLocationDisabled,
    LocalityFailure.geocodingUnavailable => l10n.communityGeocodingUnavailable,
    _ => l10n.communityLocationUnavailable,
  };

  Future<void> _openLocationSettings() async {
    try {
      if (_localityFailure == LocalityFailure.permissionDeniedForever ||
          _localityFailure == LocalityFailure.precisionInsufficient) {
        await widget.locationRepository.openAppSettings();
      } else {
        await widget.locationRepository.openLocationSettings();
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).communityLocationSettingsError,
          ),
        ),
      );
    }
  }

  Future<void> _open(Community community, bool isMember) async {
    if (_joining || _leaving || _savingLocality) return;

    if (isMember) {
      setState(() {
        _selected = community;
        if (!community.isTopic) {
          _localCommunity = community;
          _locality = community.locality;
        }
      });
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (dialogContext) => CommunityJoinDialog(
        community: community,
        loadCreatorName: community.isTopic && community.createdBy != null
            ? () => widget.repository.getCommunityCreatorName(
                community.createdBy!,
              )
            : null,
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() => _joining = true);

    try {
      await widget.repository.join(community.id);
      if (!mounted) return;

      // Actualiza las membresías antes de abrir el detalle.
      await _reload();
      if (!mounted) return;

      setState(() {
        _selected = community;
        if (!community.isTopic) {
          _localCommunity = community;
          _locality = community.locality;
        }
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(communityError(error))));
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  void _backToDirectory() {
    if (_leaving || _selected?.isTopic != true) return;
    setState(() {
      _selected = null;
      _more = true;
    });
    _reload();
  }

  Future<void> _leaveCommunity() async {
    final community = _selected;
    if (community == null || _leaving) return;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (dialogContext) => CommunityLeaveDialog(community: community),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _leaving = true);
    try {
      await widget.repository.leave(community.id);
      if (!mounted) return;
      setState(() {
        if (_localCommunity?.id == community.id) _localCommunity = null;
        _selected = null;
        _more = community.isTopic;
        _query = '';
        _search.clear();
      });
      await _reload();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(communityError(error))));
      }
    } finally {
      if (mounted) setState(() => _leaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final creatingEvent = _creatingEvent;

    return PopScope(
      canPop:
          !_leaving &&
          !_savingLocality &&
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
        } else if (_selected?.isTopic == true) {
          _backToDirectory();
        }
      },
      child: _showMyEvents
          ? MyEventsPage(
              repository: widget.repository,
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
              ignoring: _leaving,
              child: LocalCommunityPage(
                key: ValueKey(selected.id),
                community: selected,
                repository: widget.repository,
                isActive: widget.isActive,
                onCreatingChanged: (value) =>
                    setState(() => _creatingEvent = value),
                onBack: _backToDirectory,
                onLocal: () => _showDirectory(false),
                onMore: () => _showDirectory(true),
                onLeave: _leaveCommunity,
                isLeaving: _leaving,
              ),
            )
          : _buildDirectory(),
    );
  }

  void _searchDirectory() {
    setState(() => _query = _search.text.trim().toLowerCase());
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
          if (!_more) ...[
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _savingLocality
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
            future: _directory,
            builder: (context, snapshot) => CommunitySelector(
              onLocal: () => _showDirectory(false),
              onMore: () => _showDirectory(true),
              isMore: _more,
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
              if (_more)
                SizedBox(
                  width: 84,
                  child: Column(
                    children: [
                      FutureBuilder<bool>(
                        future: _permission,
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
                            _joining ? null : _createCommunity,
                            height: 20,
                            fontSize: 11,
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      _directoryButton(
                        _membersOnly
                            ? l10n.communityDirectoryDiscover
                            : l10n.communityDirectoryCommunities,
                        () => setState(() => _membersOnly = !_membersOnly),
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
          if (_more) ...[
            FutureBuilder<bool>(
              future: _permission,
              builder: (context, snapshot) {
                if (!snapshot.hasError) return const SizedBox.shrink();
                return CommunityFailure(
                  error: snapshot.error,
                  onRetry: () {
                    setState(() {
                      _permission = widget.repository.canCreateTopicCommunity();
                    });
                  },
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
                    l10n.communityDirectoryLocality(_locality),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF73806A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _joining || _savingLocality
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
                        _detectingLocality ||
                            _joining ||
                            _leaving ||
                            _savingLocality
                        ? null
                        : _detectLocality,
                    style: TextButton.styleFrom(
                      foregroundColor: communityPrimary,
                    ),
                    icon: _detectingLocality
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location, size: 18),
                    label: Text(
                      _detectingLocality
                          ? l10n.communityDetectingLocation
                          : l10n.communityDetectLocation,
                    ),
                  ),
                  if (_localityFailure != null) ...[
                    Text(
                      _localityError(l10n),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    if (_localityFailure ==
                            LocalityFailure.precisionInsufficient ||
                        _localityFailure ==
                            LocalityFailure.permissionDeniedForever ||
                        _localityFailure == LocalityFailure.locationDisabled)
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
          if (_joining || _leaving || _savingLocality)
            const LinearProgressIndicator(color: communityPrimary),
          FutureBuilder<CommunityDirectory>(
            key: ValueKey((_more, _locality)),
            future: _directory,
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
              final communities = directory.communities
                  .where(
                    (item) =>
                        (item.name.toLowerCase().contains(_query) ||
                            (_more &&
                                (item.topic ?? '').toLowerCase().contains(
                                  _query,
                                ))) &&
                        (!_more ||
                            directory.membershipIds.contains(item.id) ==
                                _membersOnly),
                  )
                  .toList();
              if (communities.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _more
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
                        left: _more ? 0 : 10,
                        right: _more ? 0 : 10,
                        bottom: 8,
                      ),
                      child: CommunityDirectoryCard(
                        community: community,
                        isMember: directory.membershipIds.contains(
                          community.id,
                        ),
                        enabled: !_joining && !_leaving && !_savingLocality,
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
