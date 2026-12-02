import 'package:flutter/material.dart';

import '../application/can_create_topic_community_use_case.dart';
import '../application/create_topic_community_use_case.dart';
import '../application/upload_community_icon_use_case.dart';
import '../domain/community.dart';
import '../infrastructure/community_repository.dart';
import 'community_widgets.dart';
import 'local_community_page.dart';
import 'create_community/create_community_page.dart';
import 'create_community/create_community_view_model.dart';

class CommunityHomePage extends StatefulWidget {
  const CommunityHomePage({super.key, required this.repository});

  final CommunityRepository repository;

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
  bool _isCreating = false;
  CreateCommunityViewModel? _createViewModel;
  late Future<bool> _permission = widget.repository.canCreateTopicCommunity();

  late Future<CommunityDirectory> _directory = _loadInitialDirectory();

  Future<CommunityDirectory> _loadInitialDirectory() async {
    final directory = await widget.repository.getDirectory('');
    final joined = directory.communities
        .where(
          (item) => !item.isTopic && directory.membershipIds.contains(item.id),
        )
        .firstOrNull;
    if (mounted && joined != null) {
      setState(() {
        _selected = joined;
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
    if (_joining) return;
    setState(() {
      _more = more;
      _selected = null;
      _query = '';
      _search.clear();
      if (more) _permission = widget.repository.canCreateTopicCommunity();
    });
    _reload();
  }

  void _createCommunity() {
    if (_isCreating) return;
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

    if (!mounted || result == null || result == _locality) return;

    _locality = result;
    _query = '';
    _search.clear();
    await _reload();
  }

  Future<void> _open(Community community, bool isMember) async {
    if (_joining) return;

    if (isMember) {
      setState(() => _selected = community);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(community.name),
        content: SingleChildScrollView(
          child: Text(
            '${community.description}\n\n'
            '${community.isTopic ? 'Tópico: ${community.topic ?? ''}' : 'Localidad: ${community.locality}'}\n\n'
            '${community.isTopic ? 'Límite de miembros: ${community.memberLimit ?? 'Sin límite'}' : 'Solo puedes pertenecer a una comunidad local.'}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Unirme'),
          ),
        ],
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

      setState(() => _selected = community);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(communityError(error))));
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  void _backToDirectory() {
    setState(() => _selected = null);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;

    return PopScope(
      canPop: selected == null && !_isCreating,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_isCreating) {
          _closeCreation();
        } else if (_selected != null) {
          _backToDirectory();
        }
      },
      child: _isCreating
          ? CreateCommunityPage(
              viewModel: _createViewModel!,
              onCancel: _closeCreation,
              onLocal: () => _closeCreation(local: true),
              onCreated: _onCommunityCreated,
            )
          : selected != null
          ? LocalCommunityPage(
              key: ValueKey(selected.id),
              community: selected,
              repository: widget.repository,
              onBack: _backToDirectory,
              onLocal: () => _showDirectory(false),
              onMore: () => _showDirectory(true),
            )
          : _buildDirectory(),
    );
  }

  Widget _buildDirectory() {
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => communityComingSoon(context),
              child: const Text('Mis eventos'),
            ),
          ),
          FutureBuilder<CommunityDirectory>(
            future: _directory,
            builder: (context, snapshot) => CommunitySelector(
              onLocal: () => _showDirectory(false),
              onMore: () => _showDirectory(true),
              isMore: _more,
              moreEnabled: snapshot.data?.membershipIds.isNotEmpty ?? false,
            ),
          ),
          const SizedBox(height: 16),
          CommunitySearch(
            controller: _search,
            hint: 'Buscar comunidad',
            onSearch: () {
              setState(() => _query = _search.text.trim().toLowerCase());
            },
          ),
          const SizedBox(height: 12),
          if (_more) ...[
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Descubrir')),
                ButtonSegment(value: true, label: Text('Mis comunidades')),
              ],
              selected: {_membersOnly},
              onSelectionChanged: (value) =>
                  setState(() => _membersOnly = value.single),
            ),
            FutureBuilder<bool>(
              future: _permission,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LinearProgressIndicator();
                }
                if (snapshot.hasError) {
                  return CommunityFailure(
                    error: snapshot.error,
                    onRetry: () {
                      setState(() {
                        _permission = widget.repository
                            .canCreateTopicCommunity();
                      });
                    },
                  );
                }
                if (snapshot.data != true) return const SizedBox.shrink();
                return Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _joining ? null : _createCommunity,
                    icon: const Icon(Icons.add),
                    label: const Text('Crear comunidad'),
                  ),
                );
              },
            ),
          ],
          if (!_more)
            Align(
              alignment: Alignment.centerRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Localidad: $_locality'),
                  TextButton(
                    onPressed: _joining ? null : _changeLocality,
                    child: const Text('Cambiar'),
                  ),
                ],
              ),
            ),
          if (_joining) const LinearProgressIndicator(),
          const SizedBox(height: 12),
          FutureBuilder<CommunityDirectory>(
            future: _directory,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasError) {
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
                        ? 'No se encontraron comunidades para esta vista.'
                        : 'No se encontraron comunidades. '
                              'Prueba otra búsqueda o cambia la localidad.',
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return Column(
                children: [
                  for (final community in communities)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CommunityCard(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              CommunityImage(url: community.iconUrl),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  community.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: _joining
                                    ? null
                                    : () => _open(
                                        community,
                                        directory.membershipIds.contains(
                                          community.id,
                                        ),
                                      ),
                                child: Text(
                                  directory.membershipIds.contains(community.id)
                                      ? 'Entrar'
                                      : 'Unirme',
                                ),
                              ),
                            ],
                          ),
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
}
