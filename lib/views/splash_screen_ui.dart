import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../run_style.dart';
import '../services/run_supabase_service.dart';
import 'show_all_run_ui.dart';

class SplashScreenUi extends StatefulWidget {
  const SplashScreenUi({super.key, this.service});
  final RunService? service;

  @override
  State<SplashScreenUi> createState() => _SplashScreenUiState();
}

class _SplashScreenUiState extends State<SplashScreenUi> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    // เปิดหน้ารายการหลังแสดงโลโก้ครบ 3 วินาที
    _navigationTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ShowAllRunUi(service: widget.service),
        ),
      );
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RunStyle.ink,
      body: TrackSurface(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(builder: (context, space) {
                  final logoSize = (space.maxHeight * .29).clamp(62.0, 154.0);
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset('assets/images/logo.png',
                              width: logoSize, height: logoSize),
                          const SizedBox(height: 18),
                          const Text('Run Tracker',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 38,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                  fontStyle: FontStyle.italic,
                                  letterSpacing: -1)),
                          const SizedBox(height: 22),
                          const SizedBox.square(
                              dimension: 23,
                              child: CircularProgressIndicator(
                                  color: RunStyle.cyan, strokeWidth: 2.5)),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 18),
                child: Column(children: [
                  Text('@ 2026 RUN TRACKER',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500)),
                  SizedBox(height: 2),
                  Text('Created by Ninnin SAU TEAM',
                      style: TextStyle(color: Color(0xFFC3D6EA), fontSize: 12)),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
