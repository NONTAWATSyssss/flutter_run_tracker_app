import 'package:material_ui/material_ui.dart';

import '../run_style.dart';

class RunForm extends StatelessWidget {
  const RunForm({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final buttonShape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_ios_new, size: 19),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 490),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: const TrackSurface(
                      child: SizedBox(
                          height: 112,
                          child: Center(
                            child: Icon(Icons.camera_alt_outlined,
                                size: 42, color: Colors.white),
                          )),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _RunField(
                      label: 'วิ่งที่ไหน',
                      hint: 'เช่น สวนสาธารณะ',
                      icon: Icons.place_outlined),
                  const SizedBox(height: 16),
                  const _RunField(
                      label: 'วิ่งกับใคร',
                      hint: 'เช่น เพื่อน หรือครอบครัว',
                      icon: Icons.people_outline),
                  const SizedBox(height: 16),
                  const _RunField(
                      label: 'ระยะทาง',
                      hint: 'เช่น 5 กม.',
                      icon: Icons.straighten_outlined),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                        backgroundColor: RunStyle.blue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size(48, 50),
                        shape: buttonShape),
                    child: const Text('บันทึก',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                        foregroundColor: RunStyle.ink,
                        side: const BorderSide(color: RunStyle.rule),
                        minimumSize: const Size(48, 48),
                        shape: buttonShape),
                    child: const Text('ยกเลิก', style: TextStyle(fontSize: 16)),
                  ),
                ],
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
      {required this.label, required this.hint, required this.icon});

  final String label;
  final String hint;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: RunStyle.rule),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: RunStyle.ink)),
        const SizedBox(height: 6),
        Semantics(
          label: label,
          child: TextField(
              decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: RunStyle.slate),
            filled: true,
            fillColor: Colors.white,
            prefixIcon: Icon(icon, color: RunStyle.slate, size: 21),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: border,
            focusedBorder: border.copyWith(
                borderSide: const BorderSide(color: RunStyle.blue, width: 2)),
          )),
        ),
      ],
    );
  }
}
