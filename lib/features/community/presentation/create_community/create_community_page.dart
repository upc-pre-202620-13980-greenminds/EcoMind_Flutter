import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/community_icon.dart';
import '../community_widgets.dart';
import 'create_community_view_model.dart';

class CreateCommunityPage extends StatefulWidget {
  const CreateCommunityPage({super.key, required this.viewModel});

  final CreateCommunityViewModel viewModel;

  @override
  State<CreateCommunityPage> createState() => _CreateCommunityPageState();
}

class _CreateCommunityPageState extends State<CreateCommunityPage> {
  final _picker = ImagePicker();
  bool _picking = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onChanged);
    widget.viewModel.refreshPermission();
    _recoverImage();
  }

  void _onChanged() {
    if (!mounted) return;
    final community = widget.viewModel.state.createdCommunity;
    if (community != null && !_completed) {
      _completed = true;
      Navigator.pop(context, community);
    }
  }

  Future<void> _recoverImage() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final response = await _picker.retrieveLostData();
      if (!mounted) return;
      if (response.files?.isNotEmpty == true) {
        await _readImage(response.files!.first);
      } else if (response.exception != null) {
        widget.viewModel.imageFailed(response.exception!);
      }
    } catch (error) {
      if (mounted) widget.viewModel.imageFailed(error);
    }
  }

  Future<void> _readImage(XFile file) async {
    if (await file.length() > CommunityIcon.maxBytes) {
      throw const FormatException('La imagen debe pesar como máximo 5 MiB.');
    }
    final icon = CommunityIcon(await file.readAsBytes());
    if (mounted) widget.viewModel.selectIcon(icon);
  }

  Future<void> _pickImage() async {
    if (_picking || widget.viewModel.state.isSubmitting) return;
    setState(() => _picking = true);
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file != null && mounted) await _readImage(file);
    } catch (error) {
      if (mounted) widget.viewModel.imageFailed(error);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.viewModel,
    builder: (context, _) {
      final state = widget.viewModel.state;
      final enabled = !state.isSubmitting && !_picking;
      return PopScope(
        canPop: !state.isSubmitting,
        child: Scaffold(
          appBar: AppBar(title: const Text('Crear comunidad')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              CommunityCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        initialValue: state.name,
                        enabled: enabled,
                        decoration: const InputDecoration(labelText: 'Nombre'),
                        onChanged: (value) =>
                            widget.viewModel.change(name: value),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: state.description,
                        enabled: enabled,
                        minLines: 3,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Descripción (opcional)',
                        ),
                        onChanged: (value) =>
                            widget.viewModel.change(description: value),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: state.topic,
                        enabled: enabled,
                        decoration: const InputDecoration(labelText: 'Tópico'),
                        onChanged: (value) =>
                            widget.viewModel.change(topic: value),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: state.limit,
                        enabled: enabled,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Límite de miembros',
                        ),
                        onChanged: (value) =>
                            widget.viewModel.change(limit: value),
                      ),
                      const SizedBox(height: 20),
                      if (state.icon != null) ...[
                        Image.memory(
                          state.icon!.bytes,
                          height: 154,
                          fit: BoxFit.contain,
                          errorBuilder: (_, error, stack) =>
                              const Text('No se pudo mostrar la imagen.'),
                        ),
                        TextButton(
                          onPressed: enabled
                              ? () => widget.viewModel.selectIcon(null)
                              : null,
                          child: const Text('Quitar ícono'),
                        ),
                      ],
                      OutlinedButton.icon(
                        onPressed: enabled ? _pickImage : null,
                        icon: const Icon(Icons.attach_file),
                        label: const Text('Seleccionar ícono'),
                      ),
                      const Text(
                        'Opcional. JPEG o PNG, máximo 5 MiB y 4096 × 4096 píxeles.',
                      ),
                      if (state.isCheckingPermission ||
                          state.isSubmitting ||
                          _picking) ...[
                        const SizedBox(height: 16),
                        const LinearProgressIndicator(),
                      ],
                      if (state.permissionError != null)
                        CommunityFailure(
                          error: state.permissionError,
                          onRetry: widget.viewModel.refreshPermission,
                        )
                      else if (!state.isCheckingPermission && !state.canCreate)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Solo los usuarios con rol padre pueden crear comunidades.',
                          ),
                        ),
                      if (state.error != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            communityError(state.error),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed:
                            enabled &&
                                state.canCreate &&
                                !state.isCheckingPermission
                            ? widget.viewModel.submit
                            : null,
                        child: Text(
                          state.isSubmitting ? 'Creando…' : 'Crear comunidad',
                        ),
                      ),
                      TextButton(
                        onPressed: enabled
                            ? () => Navigator.pop(context)
                            : null,
                        child: const Text('Cancelar'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
