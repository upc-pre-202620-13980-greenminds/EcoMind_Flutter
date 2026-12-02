import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'package:ecomind_parents/l10n/app_localizations.dart';

import '../../domain/community.dart';
import '../../domain/community_icon.dart';
import '../community_widgets.dart';
import 'create_community_view_model.dart';

class CreateCommunityPage extends StatefulWidget {
  const CreateCommunityPage({
    super.key,
    required this.viewModel,
    required this.onCancel,
    required this.onLocal,
    required this.onCreated,
  });

  final CreateCommunityViewModel viewModel;
  final VoidCallback onCancel;
  final VoidCallback onLocal;
  final ValueChanged<Community> onCreated;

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
      widget.onCreated(community);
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
      final l10n = AppLocalizations.of(context);
      final light = Theme.of(context).brightness == Brightness.light;
      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          IgnorePointer(
            ignoring: !enabled,
            child: CommunitySelector(
              onLocal: widget.onLocal,
              onMore: widget.onCancel,
              isMore: true,
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 36,
            child: Stack(
              alignment: Alignment.bottomLeft,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 82),
                  child: Text(
                    l10n.communityFormTitle,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      color: communityPrimary,
                    ),
                  ),
                ),
                Positioned(
                  right: 1,
                  bottom: 3,
                  child: Image.asset(
                    'assets/images/world_peeking.png',
                    width: 78,
                    height: 31,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 24),
            decoration: BoxDecoration(
              color: light
                  ? const Color(0xFFE3F6D8)
                  : Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 8,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _field(
                  label: l10n.communityFormName,
                  value: state.name,
                  enabled: enabled,
                  onChanged: (value) => widget.viewModel.change(name: value),
                ),
                const SizedBox(height: 8),
                _field(
                  label: l10n.communityFormDescription,
                  value: state.description,
                  enabled: enabled,
                  height: 62,
                  multiline: true,
                  onChanged: (value) =>
                      widget.viewModel.change(description: value),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 13,
                      child: _field(
                        label: l10n.communityFormTopic,
                        value: state.topic,
                        enabled: enabled,
                        onChanged: (value) =>
                            widget.viewModel.change(topic: value),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      flex: 10,
                      child: _field(
                        label: l10n.communityFormLimit,
                        value: state.limit,
                        enabled: enabled,
                        number: true,
                        onChanged: (value) =>
                            widget.viewModel.change(limit: value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(l10n.communityFormIcon, style: _labelStyle),
                const SizedBox(height: 8),
                Semantics(
                  button: true,
                  label: l10n.communityFormChooseIcon,
                  child: Material(
                    color: light
                        ? const Color(0xFFEFEFEF)
                        : Theme.of(context).colorScheme.surfaceContainerHigh,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                      side: const BorderSide(
                        color: Color(0xFF8D8D8D),
                        width: 0.8,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: enabled ? _pickImage : null,
                      child: SizedBox(
                        height: 136,
                        child: Stack(
                          children: [
                            if (state.icon != null)
                              Positioned.fill(
                                child: Image.memory(
                                  state.icon!.bytes,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, error, stack) => Center(
                                    child: Text(l10n.communityFormImageError),
                                  ),
                                ),
                              ),
                            const Positioned(
                              top: 7,
                              left: 8,
                              child: Icon(Icons.attach_file, size: 22),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (state.icon != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: enabled
                          ? () => widget.viewModel.selectIcon(null)
                          : null,
                      child: Text(l10n.communityFormRemoveIcon),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  l10n.communityFormIconHint,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (state.isCheckingPermission ||
                    state.isSubmitting ||
                    _picking) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(color: communityPrimary),
                ],
                if (state.permissionError != null)
                  CommunityFailure(
                    error: state.permissionError,
                    onRetry: widget.viewModel.refreshPermission,
                  )
                else if (!state.isCheckingPermission && !state.canCreate)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(l10n.communityFormParentOnly),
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
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _action(
                        state.isSubmitting
                            ? l10n.communityFormSaving
                            : l10n.communityCreate,
                        color: communityPrimary,
                        onPressed:
                            enabled &&
                                state.canCreate &&
                                !state.isCheckingPermission
                            ? widget.viewModel.submit
                            : null,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _action(
                        l10n.communityFormCancel,
                        color: const Color(0xFFE65D64),
                        onPressed: enabled ? widget.onCancel : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    },
  );

  static const _labelStyle = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  Widget _field({
    required String label,
    required String value,
    required bool enabled,
    required ValueChanged<String> onChanged,
    double height = 32,
    bool multiline = false,
    bool number = false,
  }) {
    final light = Theme.of(context).brightness == Brightness.light;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: Color(0xFF8D8D8D), width: 0.8),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: _labelStyle),
        const SizedBox(height: 3),
        SizedBox(
          height: height,
          child: TextFormField(
            initialValue: value,
            enabled: enabled,
            onChanged: onChanged,
            expands: multiline,
            minLines: multiline ? null : 1,
            maxLines: multiline ? null : 1,
            textAlignVertical: multiline
                ? TextAlignVertical.top
                : TextAlignVertical.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
            keyboardType: number
                ? TextInputType.number
                : multiline
                ? TextInputType.multiline
                : TextInputType.text,
            textInputAction: multiline
                ? TextInputAction.newline
                : TextInputAction.next,
            inputFormatters: number
                ? [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ]
                : null,
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: light
                  ? const Color(0xFFEFEFEF)
                  : Theme.of(context).colorScheme.surfaceContainerHigh,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 5,
              ),
              border: border,
              enabledBorder: border,
              disabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: const BorderSide(
                  color: communityPrimary,
                  width: 1.2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _action(
    String label, {
    required Color color,
    required VoidCallback? onPressed,
  }) => SizedBox(
    height: 36,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      child: Text(label),
    ),
  );
}
