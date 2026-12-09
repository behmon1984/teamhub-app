import 'package:flutter/foundation.dart';

import 'media_models.dart';
import 'media_repository.dart';

enum PendingState { uploading, done, error }

/// One file in a form, from "picked" to "uploaded".
class PendingAttachment {
  PendingAttachment._(this.localId, this.source)
    : filename = source.filename,
      size = source.size;

  final int localId;
  final UploadFile source;
  final String filename;
  final int size;

  PendingState state = PendingState.uploading;

  /// 0..1 while uploading.
  double progress = 0;
  Attachment? attachment;

  /// Why the upload failed ([FileTooLargeException], ApiException, ...).
  Object? error;
  UploadCancel cancel = UploadCancel();
}

/// Owns the attachments and voice notes of ONE form (message, bug, note,
/// comment...). A form only needs:
///
/// ```dart
/// final c = ComposerAttachments(voiceContext: VoiceContext.bug);
/// // UI: ComposerAttachmentsBar(controller: c, onInsertTranscript: ...)
/// // submit: c.attachmentIds, c.voiceIds   (disabled while c.isUploading)
/// ```
///
/// The repository is bound by the widget (`ComposerAttachmentsBar`) from
/// Riverpod; pass [repository] explicitly in tests or non-widget code.
class ComposerAttachments extends ChangeNotifier {
  ComposerAttachments({this.repository, this.voiceContext});

  MediaRepository? repository;

  /// Sent as the `context` hint of `POST /v1/voice`.
  final VoiceContext? voiceContext;

  final _items = <PendingAttachment>[];
  final _voices = <VoiceNote>[];
  int _nextId = 0;
  bool _disposed = false;

  List<PendingAttachment> get items => List.unmodifiable(_items);
  List<VoiceNote> get voices => List.unmodifiable(_voices);

  /// Ids of fully uploaded attachments, in the order they were added.
  List<String> get attachmentIds => [
    for (final i in _items)
      if (i.state == PendingState.done) i.attachment!.id,
  ];

  List<String> get voiceIds => [for (final v in _voices) v.id];

  int get remainingSlots => MediaLimits.maxFiles - _items.length;
  bool get isUploading => _items.any((i) => i.state == PendingState.uploading);
  bool get hasErrors => _items.any((i) => i.state == PendingState.error);
  bool get isEmpty => _items.isEmpty && _voices.isEmpty;

  /// Adds files and uploads them (extra files beyond 10 are ignored).
  void addFiles(Iterable<UploadFile> files) {
    for (final f in files.take(remainingSlots < 0 ? 0 : remainingSlots)) {
      final p = PendingAttachment._(_nextId++, f);
      _items.add(p);
      _upload(p);
    }
    _notify();
  }

  void retry(int localId) {
    final p = _find(localId);
    if (p == null || p.state != PendingState.error) return;
    p
      ..state = PendingState.uploading
      ..progress = 0
      ..error = null
      ..cancel = UploadCancel();
    _upload(p);
    _notify();
  }

  /// Removes the file from the form (cancels a running upload). The server has
  /// no delete call: an unreferenced upload simply stays private to the user.
  void removeAttachment(int localId) {
    final p = _find(localId);
    if (p == null) return;
    p.cancel.cancel();
    _items.remove(p);
    _notify();
  }

  /// Adds a freshly uploaded voice note (from `VoiceRecordButton`).
  void addVoice(VoiceNote note) {
    if (_voices.any((v) => v.id == note.id)) return;
    _voices.add(note);
    _notify();
  }

  void removeVoice(String id) {
    _voices.removeWhere((v) => v.id == id);
    _notify();
  }

  /// Empties the form state (after a successful submit).
  void clear() {
    for (final p in _items) {
      p.cancel.cancel();
    }
    _items.clear();
    _voices.clear();
    _notify();
  }

  PendingAttachment? _find(int id) {
    for (final p in _items) {
      if (p.localId == id) return p;
    }
    return null;
  }

  Future<void> _upload(PendingAttachment p) async {
    final repo = repository;
    if (repo == null) {
      p
        ..state = PendingState.error
        ..error = StateError('ComposerAttachments has no repository bound');
      return;
    }
    final cancel = p.cancel;
    try {
      final a = await repo.uploadAttachment(
        p.source,
        cancel: cancel,
        onProgress: (sent, total) {
          if (cancel.isCancelled || total <= 0) return;
          p.progress = sent / total;
          _notify();
        },
      );
      if (cancel.isCancelled) return;
      p
        ..state = PendingState.done
        ..progress = 1
        ..attachment = a;
    } on UploadCancelledException {
      return;
    } on Object catch (e) {
      if (cancel.isCancelled) return;
      p
        ..state = PendingState.error
        ..error = e;
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final p in _items) {
      p.cancel.cancel();
    }
    super.dispose();
  }
}
