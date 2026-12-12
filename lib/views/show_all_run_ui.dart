import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../run_style.dart';
import 'add_run_ui.dart';

class ShowAllRunUi extends StatelessWidget {
  const ShowAllRunUi({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const RunWordmark()),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, bounds) {
          final height = (bounds.maxHeight - 112).clamp(242.0, 450.0);
          final logoSize = math.min(height * .37, bounds.maxWidth * .36);
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: TrackSurface(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: height),
                      child: SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 24, horizontal: 12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset('assets/images/logo.png',
                                  width: logoSize, height: logoSize),
                              const SizedBox(height: 18),
                              Text('วิ่งกันเถอะ',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: bounds.maxWidth < 600 ? 36 : 46,
                                      fontWeight: FontWeight.w600,
                                      height: 1.25)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: RunStyle.blue,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: const StadiumBorder(),
        icon: const Icon(Icons.add),
        label: const Text('เพิ่มการวิ่ง',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        onPressed: () => Navigator.push(
            context, MaterialPageRoute<void>(builder: (_) => const AddRunUi())),
      ),
    );
  }
}
