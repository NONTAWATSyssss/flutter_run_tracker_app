import 'dart:math';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/run.dart';

abstract interface class RunService {
  Future<List<Run>> getAllRun();
  Future<void> addRun(Run run, XFile? image);
  Future<void> updateRun(Run run, XFile? image);
  Future<void> deleteRun(Run run);
}

class RunSupabaseService implements RunService {
  RunSupabaseService(this.client);

  final SupabaseClient client;
  StorageFileApi get _photos => client.storage.from('run_bk');

  @override
  Future<List<Run>> getAllRun() async {
    final data = await client
        .from('run_tb')
        .select()
        .order('created_at', ascending: false);
    return data.map(Run.fromJson).toList();
  }

  Future<String> uploadFile(XFile image) async {
    final extension = image.name.split('.').last.toLowerCase();
    final suffix =
        RegExp(r'^[a-z0-9]{2,5}$').hasMatch(extension) ? '.$extension' : '';
    final name =
        '${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 30)}$suffix';
    await _photos.uploadBinary(name, await image.readAsBytes(),
        fileOptions: FileOptions(contentType: image.mimeType));
    return _photos.getPublicUrl(name);
  }

  Future<void> removeFile(String url) async {
    if (url.isEmpty) return;
    final prefix = _photos.getPublicUrl('');
    if (!url.startsWith(prefix)) return;
    final name = Uri.decodeComponent(url.substring(prefix.length));
    if (name.isEmpty ||
        name.contains('/') ||
        name.contains('\\') ||
        name == '..') {
      return;
    }
    await _photos.remove([name]);
  }

  @override
  Future<void> addRun(Run run, XFile? image) =>
      _save(run, image, editing: false);

  @override
  Future<void> updateRun(Run run, XFile? image) =>
      _save(run, image, editing: true);

  Future<void> _save(Run run, XFile? image, {required bool editing}) async {
    final data = run.toJson();
    if (image != null) data['runImageUrl'] = await uploadFile(image);
    try {
      if (editing) {
        await client
            .from('run_tb')
            .update(data)
            .eq('id', run.id!)
            .select('id')
            .single();
      } else {
        await client.from('run_tb').insert(data);
      }
    } on PostgrestException {
      if (image != null) await removeFile(data['runImageUrl'] as String);
      rethrow;
    }
    // ลบรูปเดิมหลังฐานข้อมูลยืนยันการเปลี่ยนรูปแล้ว
    if (editing && image != null) await _cleanUp(run.runImageUrl);
  }

  @override
  Future<void> deleteRun(Run run) async {
    await client
        .from('run_tb')
        .delete()
        .eq('id', run.id!)
        .select('id')
        .single();
    await _cleanUp(run.runImageUrl);
  }

  Future<void> _cleanUp(String url) async {
    try {
      await removeFile(url);
    } catch (_) {
      throw const PhotoCleanupFailed();
    }
  }
}

// ข้อมูลถูกบันทึกแล้ว จึงไม่ควรส่งคำสั่งเดิมซ้ำ
class PhotoCleanupFailed implements Exception {
  const PhotoCleanupFailed();
}

// ใช้ทดลองในหน่วยความจำเมื่อยังไม่ได้ตั้งค่า Supabase
class PreviewRunService implements RunService {
  final _runs = <String, Run>{};
  int _nextId = 1;

  @override
  Future<List<Run>> getAllRun() async =>
      _runs.values.toList().reversed.toList();

  @override
  Future<void> addRun(Run run, XFile? image) =>
      _store('${_nextId++}', run, image);

  @override
  Future<void> updateRun(Run run, XFile? image) => _store(run.id!, run, image);

  Future<void> _store(String id, Run run, XFile? image) async {
    final url = image == null
        ? run.runImageUrl
        : Uri.dataFromBytes(
            await image.readAsBytes(),
            mimeType: image.mimeType ?? 'application/octet-stream',
          ).toString();
    _runs[id] = Run(
        id: id,
        createdAt: run.createdAt ?? DateTime.now(),
        runWhere: run.runWhere,
        runPerson: run.runPerson,
        runDistance: run.runDistance,
        runImageUrl: url);
  }

  @override
  Future<void> deleteRun(Run run) async {
    _runs.remove(run.id);
  }
}
