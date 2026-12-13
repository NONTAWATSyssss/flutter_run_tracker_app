import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/run.dart';
import '../run_style.dart';
import '../services/run_supabase_service.dart';

class RunForm extends StatefulWidget {
  const RunForm({super.key, required this.service, this.runData});

  final RunService service;
  final Run? runData;

  @override
  State<RunForm> createState() => _RunFormState();
}

class _RunFormState extends State<RunForm> {
  final _formKey = GlobalKey<FormState>();
  late final _where = TextEditingController(text: widget.runData?.runWhere);
  late final _person = TextEditingController(text: widget.runData?.runPerson);
  late final _distance =
      TextEditingController(text: widget.runData?.runDistance.toString());
  XFile? _photo;
  Uint8List? _preview;
  bool _busy = false;

  @override
  void dispose() {
    _where.dispose();
    _person.dispose();
    _distance.dispose();
    super.dispose();
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('ถ่ายรูป'),
              onTap: () => Navigator.pop(sheet, ImageSource.camera)),
          ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('เลือกจากคลังภาพ'),
              onTap: () => Navigator.pop(sheet, ImageSource.gallery)),
        ]),
      ),
    );
    if (source == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final file = await ImagePicker().pickImage(
          source: source, maxWidth: 1600, maxHeight: 1600, imageQuality: 85);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photo = file;
        _preview = bytes;
      });
    } catch (_) {
      if (mounted) {
        _notify('เปิดรูปไม่ได้ กรุณาตรวจสอบสิทธิ์หรือลองเลือกรูปอีกครั้ง');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _reset() {
    _formKey.currentState!.reset();
    _where.clear();
    _person.clear();
    _distance.clear();
    setState(() {
      _photo = null;
      _preview = null;
    });
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final original = widget.runData;
    final run = Run(
      id: original?.id,
      createdAt: original?.createdAt,
      runWhere: _where.text.trim(),
      runPerson: _person.text.trim(),
      runDistance: int.parse(_distance.text.trim(), radix: 10),
      runImageUrl: original?.runImageUrl ?? '',
    );
    await _perform(
      () => original == null
          ? widget.service.addRun(run, _photo)
          : widget.service.updateRun(run, _photo),
      original == null ? 'บันทึกการวิ่งแล้ว' : 'บันทึกการแก้ไขแล้ว',
    );
  }

  Future<void> _confirmDelete() async {
    final run = widget.runData!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('ลบรายการวิ่งนี้?'),
        content: Text(
            '${run.runWhere} • ${run.runDistance} กม.\nรูปที่แนบจะถูกลบด้วย'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('ยกเลิก')),
          FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error),
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('ยืนยันการลบ')),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _perform(() => widget.service.deleteRun(run), 'ลบรายการวิ่งแล้ว');
    }
  }

  Future<void> _perform(Future<void> Function() action, String message) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await action();
    } on PhotoCleanupFailed {
      message = '$message แต่ลบรูปเดิมไม่สำเร็จ';
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        _notify(
            'ทำรายการไม่สำเร็จ กรุณาตรวจสอบการเชื่อมต่อและสิทธิ์ใน Supabase');
      }
      return;
    }
    if (mounted) Navigator.of(context).pop(message);
  }

  Widget _buildPhotoPicker() {
    return Semantics(
      button: true,
      label: 'ถ่ายรูปหรือเลือกจากคลังภาพ',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: TrackSurface(
          child: SizedBox(
              height: 112,
              child: Stack(fit: StackFit.expand, children: [
                if (_preview != null)
                  Image.memory(_preview!, fit: BoxFit.cover)
                else if (widget.runData?.runImageUrl.isNotEmpty ?? false)
                  RunPhoto(widget.runData!.runImageUrl),
                Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _busy ? null : _choosePhoto,
                      child: _preview == null &&
                              (widget.runData?.runImageUrl.isEmpty ?? true)
                          ? const Center(
                              child: Icon(Icons.camera_alt_outlined,
                                  size: 42, color: Colors.white))
                          : const Align(
                              alignment: Alignment.bottomRight,
                              child: Padding(
                                padding: EdgeInsets.all(8),
                                child: CircleAvatar(
                                    backgroundColor: RunStyle.ink,
                                    child: Icon(Icons.camera_alt_outlined,
                                        color: Colors.white)),
                              )),
                    )),
              ])),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.runData != null;
    final buttonShape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    final errorColor = Theme.of(context).colorScheme.error;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'ย้อนกลับ',
            icon: const Icon(Icons.arrow_back_ios_new, size: 19),
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
          ),
          title: Text(
              editing ? 'Run Tracker (แก้ไข/ลบ)' : 'Run Tracker (เพิ่ม)',
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 490),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildPhotoPicker(),
                      const SizedBox(height: 24),
                      _RunField(
                          controller: _where,
                          enabled: !_busy,
                          label: 'วิ่งที่ไหน',
                          hint: 'เช่น สวนสาธารณะ',
                          icon: Icons.place_outlined),
                      const SizedBox(height: 16),
                      _RunField(
                          controller: _person,
                          enabled: !_busy,
                          label: 'วิ่งกับใคร',
                          hint: 'เช่น เพื่อน หรือครอบครัว',
                          icon: Icons.people_outline),
                      const SizedBox(height: 16),
                      _RunField(
                          controller: _distance,
                          enabled: !_busy,
                          label: 'ระยะทาง',
                          hint: 'เช่น 5',
                          icon: Icons.straighten_outlined,
                          distance: true),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _busy ? null : _submit,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: RunStyle.blue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: const Size(48, 50),
                            shape: buttonShape),
                        child: _busy
                            ? const SizedBox.square(
                                dimension: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : Text(editing ? 'บันทึกแก้ไข' : 'บันทึก',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: _busy
                            ? null
                            : editing
                                ? _confirmDelete
                                : _reset,
                        style: OutlinedButton.styleFrom(
                            foregroundColor:
                                editing ? errorColor : RunStyle.ink,
                            side: BorderSide(
                                color: editing ? errorColor : RunStyle.rule),
                            minimumSize: const Size(48, 48),
                            shape: buttonShape),
                        child: Text(editing ? 'ลบข้อมูล' : 'ยกเลิก',
                            style: const TextStyle(fontSize: 16)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RunField extends StatelessWidget {
  const _RunField(
      {required this.label,
      required this.hint,
      required this.icon,
      required this.controller,
      required this.enabled,
      this.distance = false});

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final bool enabled;
  final bool distance;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: RunStyle.rule));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w600, color: RunStyle.ink)),
      const SizedBox(height: 6),
      Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            keyboardType: distance ? TextInputType.number : TextInputType.text,
            textInputAction:
                distance ? TextInputAction.done : TextInputAction.next,
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return 'กรุณากรอกข้อมูล';
              if (distance) {
                final km = int.tryParse(text, radix: 10);
                if (km == null || km <= 0 || km > 2147483647) {
                  return 'กรอกจำนวนเต็มบวก เช่น 5';
                }
              }
              return null;
            },
            decoration: InputDecoration(
              hintText: hint,
              suffixText: distance ? 'กม.' : null,
              hintStyle: const TextStyle(color: RunStyle.slate),
              filled: true,
              fillColor: Colors.white,
              prefixIcon: Icon(icon, color: RunStyle.slate, size: 21),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                  borderSide: const BorderSide(color: RunStyle.blue, width: 2)),
            ),
          )),
    ]);
  }
}
