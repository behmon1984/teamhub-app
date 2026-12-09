import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/features/media/data/composer_attachments.dart';
import 'package:teamhub_app/features/media/data/media_models.dart';
import 'package:teamhub_app/features/media/data/media_repository.dart';

import '../../support/media_fakes.dart';

UploadFile _file(String name, {int size = 10}) =>
    UploadFile.bytes(name, Uint8List(size));

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeMediaRepository repo;
  late ComposerAttachments c;
  var n = 0;

  setUp(() {
    n = 0;
    repo = FakeMediaRepository()
      ..onUploadAttachment = (f, p, cancel) async =>
          Attachment.fromJson(attachmentJson('a-${++n}'));
    c = ComposerAttachments(repository: repo, voiceContext: VoiceContext.bug);
  });
  tearDown(() => c.dispose());

  test('starts empty', () {
    expect(c.attachmentIds, isEmpty);
    expect(c.voiceIds, isEmpty);
    expect(c.isEmpty, isTrue);
    expect(c.isUploading, isFalse);
    expect(c.remainingSlots, 10);
  });

  test('uploads files and exposes ids in order', () async {
    c.addFiles([_file('a.png'), _file('b.png')]);
    expect(c.isUploading, isTrue);
    expect(c.attachmentIds, isEmpty, reason: 'ids only once uploaded');
    await _settle();
    await _settle();
    expect(c.isUploading, isFalse);
    expect(c.attachmentIds, ['a-1', 'a-2']);
    expect(c.items.every((i) => i.state == PendingState.done), isTrue);
  });

  test('progress is reported and listeners notified', () async {
    final gate = Completer<Attachment>();
    UploadProgress? cb;
    repo.onUploadAttachment = (f, p, cancel) {
      cb = p;
      return gate.future;
    };
    var notified = 0;
    c.addListener(() => notified++);
    c.addFiles([_file('a.png')]);
    await _settle();
    cb!(50, 100);
    expect(c.items.single.progress, 0.5);
    gate.complete(Attachment.fromJson(attachmentJson('a-1')));
    await _settle();
    await _settle();
    expect(c.items.single.progress, 1);
    expect(notified, greaterThanOrEqualTo(3));
  });

  test('caps the form at 10 files', () async {
    c.addFiles([for (var i = 0; i < 12; i++) _file('f$i.png')]);
    expect(c.items, hasLength(10));
    expect(c.remainingSlots, 0);
    c.addFiles([_file('extra.png')]);
    expect(c.items, hasLength(10));
  });

  test('a failed upload keeps the item as error and can be retried', () async {
    var fail = true;
    repo.onUploadAttachment = (f, p, cancel) async {
      if (fail) {
        throw const ApiException(
          status: 415,
          code: ErrorCode.unsupportedMediaType,
          message: 'x',
        );
      }
      return Attachment.fromJson(attachmentJson('a-9'));
    };
    c.addFiles([_file('a.pdf')]);
    await _settle();
    await _settle();
    expect(c.hasErrors, isTrue);
    expect(c.attachmentIds, isEmpty);
    fail = false;
    c.retry(c.items.single.localId);
    await _settle();
    await _settle();
    expect(c.hasErrors, isFalse);
    expect(c.attachmentIds, ['a-9']);
  });

  test('FileTooLargeException is kept as the item error', () async {
    repo.onUploadAttachment = (f, p, cancel) async =>
        throw const FileTooLargeException(11 * 1024 * 1024);
    c.addFiles([_file('big.mp4')]);
    await _settle();
    await _settle();
    expect(c.items.single.error, isA<FileTooLargeException>());
  });

  test('removing cancels a running upload and drops the item', () async {
    UploadCancel? token;
    repo.onUploadAttachment = (f, p, cancel) {
      token = cancel;
      return Completer<Attachment>().future;
    };
    c.addFiles([_file('a.png')]);
    await _settle();
    c.removeAttachment(c.items.single.localId);
    expect(token!.isCancelled, isTrue);
    expect(c.items, isEmpty);
    expect(c.isUploading, isFalse);
  });

  test('voice ids: add (deduplicated), remove, clear', () {
    c.addVoice(voice('v1', 'queued'));
    c.addVoice(voice('v1', 'queued'));
    c.addVoice(voice('v2', 'queued'));
    expect(c.voiceIds, ['v1', 'v2']);
    c.removeVoice('v1');
    expect(c.voiceIds, ['v2']);
    c.clear();
    expect(c.voiceIds, isEmpty);
    expect(c.isEmpty, isTrue);
  });

  test(
    'without a repository an upload becomes an error, not a crash',
    () async {
      final bare = ComposerAttachments();
      addTearDown(bare.dispose);
      bare.addFiles([_file('a.png')]);
      expect(bare.items.single.state, PendingState.error);
    },
  );
}
