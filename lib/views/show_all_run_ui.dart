import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/run.dart';
import '../run_style.dart';
import '../services/run_supabase_service.dart';
import 'run_form.dart';

class ShowAllRunUi extends StatefulWidget {
  const ShowAllRunUi({super.key, this.service});
  final RunService? service;

  @override
  State<ShowAllRunUi> createState() => _ShowAllRunUiState();
}

class _ShowAllRunUiState extends State<ShowAllRunUi> {
  late final RunService _service = widget.service ?? PreviewRunService();
  List<Run> _runs = [];
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final rows = await _service.getAllRun();
      if (mounted) setState(() => _runs = rows);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([Run? run]) async {
    final message = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (_) => RunForm(service: _service, runData: run),
        ));
    if (!mounted || message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    await _load();
  }

  Widget _buildBanner(BoxConstraints bounds) {
    final compact = _runs.isNotEmpty || _failed;
    final height =
        compact ? 164.0 : (bounds.maxHeight - 160).clamp(220.0, 450.0);
    final logoSize = math.min(height * .37, bounds.maxWidth * .36);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: TrackSurface(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Image.asset('assets/images/logo.png',
                  width: logoSize, height: logoSize),
              SizedBox(height: compact ? 8 : 18),
              Text('วิ่งกันเถอะ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: compact
                          ? 28
                          : bounds.maxWidth < 600
                              ? 36
                              : 46,
                      fontWeight: FontWeight.w600,
                      height: 1.25)),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const RunWordmark()),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, bounds) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                  itemCount: _runs.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildBanner(bounds),
                            if (widget.service == null)
                              const Padding(
                                  padding: EdgeInsets.only(top: 12),
                                  child: Text(
                                      'โหมดทดลอง • ข้อมูลจะหายเมื่อปิดหรือรีโหลดแอป',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: RunStyle.slate,
                                          fontSize: 13))),
                            if (_loading) const LinearProgressIndicator(),
                            if (_failed)
                              TextButton.icon(
                                  onPressed: _load,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text(
                                      'โหลดรายการไม่สำเร็จ แตะเพื่อลองอีกครั้ง')),
                            if (_runs.isNotEmpty)
                              const Padding(
                                padding: EdgeInsets.only(top: 20, bottom: 10),
                                child: Text('ประวัติการวิ่ง',
                                    style: TextStyle(
                                        color: RunStyle.ink,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600)),
                              ),
                          ]);
                    }
                    final run = _runs[index - 1];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          onTap:
                              _loading || _failed ? null : () => _openForm(run),
                          leading: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox.square(
                                  dimension: 48,
                                  child: RunPhoto(run.runImageUrl))),
                          title: Text(run.runWhere,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: RunStyle.ink,
                                  fontWeight: FontWeight.w600)),
                          subtitle: Text(
                              '${run.runDistance} กม.  •  ${run.runPerson}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                          trailing: const Icon(Icons.chevron_right,
                              color: RunStyle.blue),
                        ),
                      ),
                    );
                  },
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
        onPressed: _loading ? null : () => _openForm(),
      ),
    );
  }
}
