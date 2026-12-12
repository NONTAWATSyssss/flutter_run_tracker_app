import 'package:material_ui/material_ui.dart';

import 'run_form.dart';

class UpdateDeleteRunUi extends StatelessWidget {
  const UpdateDeleteRunUi({super.key});

  @override
  Widget build(BuildContext context) =>
      const RunForm(title: 'Run Tracker (แก้ไข/ลบ)');
}
