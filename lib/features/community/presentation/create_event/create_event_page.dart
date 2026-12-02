import 'package:ecomind_parents/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../domain/community.dart';
import '../../domain/community_icon.dart';
import '../community_widgets.dart';
import 'create_event_view_model.dart';
import 'event_location_map.dart';

class CreateEventPage extends StatefulWidget {
  const CreateEventPage({
    super.key,
    required this.community,
    required this.viewModel,
    required this.onCancel,
    required this.onCreated,
    this.onLocal,
    this.onMore,
  });

  final Community community;
  final CreateEventViewModel viewModel;
  final VoidCallback onCancel;
  final VoidCallback onCreated;
  final VoidCallback? onLocal;
  final VoidCallback? onMore;

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  final _name = TextEditingController();
  final _limit = TextEditingController();
  final _description = TextEditingController();
  final _date = TextEditingController();
  final _time = TextEditingController();
  final _address = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  final _picker = ImagePicker();
  bool _picking = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_changed);
    widget.viewModel.checkPermission();
    _recoverImage();
  }

  void _changed() {
    if (mounted && widget.viewModel.created != null && !_completed) {
      _completed = true;
      widget.onCreated();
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
    final image = CommunityIcon(await file.readAsBytes());
    if (mounted) widget.viewModel.selectImage(image);
  }

  Future<void> _pickImage() async {
    if (_picking || widget.viewModel.submitting) return;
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

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_date.text) ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) {
      _date.text = DateFormat('yyyy-MM-dd').format(date);
    }
  }

  Future<void> _selectTime() async {
    final parts = _time.text.split(':');
    final time = await showTimePicker(
      context: context,
      initialTime: parts.length == 2
          ? TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]))
          : TimeOfDay.now(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time != null && mounted) {
      _time.text =
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_changed);
    for (final controller in [
      _name,
      _limit,
      _description,
      _date,
      _time,
      _address,
      _latitude,
      _longitude,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool enabled = true,
    bool multiline = false,
    bool numeric = false,
    VoidCallback? onTap,
    ValueChanged<String>? onChanged,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 2, bottom: 3),
        child: Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black),
        ),
      ),
      TextField(
        key: ValueKey(label),
        controller: controller,
        enabled: enabled,
        readOnly: onTap != null,
        onTap: onTap,
        onChanged: onChanged,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true, signed: true)
            : multiline
            ? TextInputType.multiline
            : TextInputType.text,
        minLines: multiline ? 3 : 1,
        maxLines: multiline ? 3 : 1,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          color: Colors.black,
        ),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: const Color(0xFFEEEEEE),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 7,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(color: Colors.grey),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(color: Colors.grey),
          ),
        ),
      ),
    ],
  );

  Widget _row(Widget left, Widget right, {int leftFlex = 1}) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(flex: leftFlex, child: left),
      const SizedBox(width: 14),
      Expanded(child: right),
    ],
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.viewModel,
    builder: (context, _) {
      final vm = widget.viewModel;
      final l10n = AppLocalizations.of(context);
      final enabled = !vm.submitting && !_picking;
      final error = switch (vm.validation) {
        EventFormError.name => l10n.eventInvalidName,
        EventFormError.capacity => l10n.eventInvalidCapacity,
        EventFormError.schedule => l10n.eventInvalidSchedule,
        EventFormError.coordinates => l10n.eventInvalidCoordinates,
        null => vm.error == null ? null : communityError(vm.error),
      };
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && enabled) widget.onCancel();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            IgnorePointer(
              ignoring: !enabled,
              child: CommunitySelector(
                isMore: widget.community.isTopic,
                onLocal: widget.onLocal ?? widget.onCancel,
                onMore: widget.onMore ?? widget.onCancel,
              ),
            ),
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                widget.community.name,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  color: communityPrimary,
                ),
              ),
            ),
            const SizedBox(height: 26),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 30),
                child: Image.asset(
                  'assets/images/world_peeking.png',
                  width: 90,
                  height: 34,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 22, 12, 22),
              decoration: BoxDecoration(
                color: const Color(0xFFE4F6D7),
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 10,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 9,
                children: [
                  _row(
                    _field(l10n.eventName, _name, enabled: enabled),
                    _field(
                      l10n.eventLimit,
                      _limit,
                      numeric: true,
                      enabled: enabled,
                    ),
                    leftFlex: 3,
                  ),
                  _field(
                    l10n.eventDescription,
                    _description,
                    multiline: true,
                    enabled: enabled,
                  ),
                  _row(
                    _field(
                      l10n.eventDate,
                      _date,
                      enabled: enabled,
                      onTap: _selectDate,
                    ),
                    _field(
                      l10n.eventTime,
                      _time,
                      enabled: enabled,
                      onTap: _selectTime,
                    ),
                  ),
                  _row(
                    _field(l10n.eventAddress, _address, enabled: enabled),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.eventIcon,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          height: 34,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEEEEE),
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: enabled ? _pickImage : null,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.attach_file,
                                          size: 20,
                                          color: Colors.black,
                                        ),
                                        if (vm.image != null)
                                          Expanded(
                                            child: Text(
                                              l10n.eventImageSelected,
                                              style: const TextStyle(
                                                fontSize: 9,
                                                color: Colors.black,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              if (vm.image != null)
                                SizedBox(
                                  width: 28,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    tooltip: l10n.eventRemoveImage,
                                    icon: const Icon(Icons.close, size: 16),
                                    onPressed: enabled
                                        ? () => vm.selectImage(null)
                                        : null,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _row(
                    _field(
                      l10n.eventLatitude,
                      _latitude,
                      numeric: true,
                      enabled: enabled,
                      onChanged: (_) => setState(() {}),
                    ),
                    _field(
                      l10n.eventLongitude,
                      _longitude,
                      numeric: true,
                      enabled: enabled,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 3,
                    ),
                    child: SizedBox(
                      height: 144,
                      child: EventLocationMap(
                        latitude: _latitude.text,
                        longitude: _longitude.text,
                        enabled: enabled,
                        onSelected: (lat, lng) => setState(() {
                          _latitude.text = lat.toStringAsFixed(6);
                          _longitude.text = lng.toStringAsFixed(6);
                        }),
                      ),
                    ),
                  ),
                  if (error != null)
                    Text(
                      error,
                      style: const TextStyle(
                        color: Color(0xFFB3261E),
                        fontSize: 12,
                      ),
                    ),
                  if (!vm.checkingPermission &&
                      !vm.canCreate &&
                      vm.error == null)
                    Text(
                      l10n.eventParentRequired,
                      style: const TextStyle(
                        color: Color(0xFFB3261E),
                        fontSize: 12,
                      ),
                    ),
                  if (!vm.checkingPermission &&
                      !vm.canCreate &&
                      vm.error != null)
                    TextButton(
                      onPressed: vm.checkPermission,
                      child: Text(l10n.questsRetry),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: communityPrimary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              minimumSize: const Size(0, 32),
                            ),
                            onPressed:
                                enabled &&
                                    vm.canCreate &&
                                    !vm.checkingPermission
                                ? () {
                                    FocusScope.of(context).unfocus();
                                    vm.submit(
                                      name: _name.text,
                                      capacity: _limit.text,
                                      description: _description.text,
                                      date: _date.text,
                                      time: _time.text,
                                      address: _address.text,
                                      latitude: _latitude.text,
                                      longitude: _longitude.text,
                                    );
                                  }
                                : null,
                            child: Text(
                              vm.submitting
                                  ? l10n.eventSaving
                                  : l10n.eventCreate,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: FilledButton(
                            onPressed: enabled ? widget.onCancel : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFE85B64),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              minimumSize: const Size(0, 32),
                            ),
                            child: Text(
                              l10n.eventCancel,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (vm.submitting || vm.checkingPermission)
                    const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: communityPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
