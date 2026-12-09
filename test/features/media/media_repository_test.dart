import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/features/media/data/media_models.dart';
import 'package:teamhub_app/features/media/data/media_repository.dart';

import 'package:teamhub_app/features/media/ui/media_strings.dart';

import '../../support/fakes.dart';
import '../../support/media_fakes.dart';

Uint8List _bytes(int n) => Uint8List(n);

void main() {
  late Harness h;
  late MediaRepository repo;
  late DateTime now;

  Future<void> setUpWith(FakeHandler handler) async {
    h = Harness(handler);
    await h.signIn('access-1', 'refresh-1');
    now = DateTime.utc(2030, 1, 1);
    repo = MediaRepository(api: h.api, now: () => now);
  }

  group('uploadAttachment', () {
    test('POSTs multipart `file` with the bearer token', () async {
      await setUpWith((o) => jsonBody(attachmentJson('a-1'), 201));
      final a = await repo.uploadAttachment(
        UploadFile.bytes('shot.png', _bytes(10), contentType: 'image/png'),
      );
      expect(a.id, 'a-1');
      expect(a.kind, AttachmentKind.image);
      final r = h.adapter.requests.single;
      expect(r.method, 'POST');
      expect(r.path, '/v1/uploads');
      expect(r.headers['Authorization'], 'Bearer access-1');
      expect(r.headers['content-type'], startsWith('multipart/form-data'));
      final form = r.data as FormData;
      expect(form.files.single.key, 'file');
      expect(form.files.single.value.filename, 'shot.png');
      expect(form.fields, isEmpty);
    });

    test('rejects > 10 MB before reading or sending', () async {
      await setUpWith((o) => jsonBody(attachmentJson('a-1'), 201));
      var read = false;
      final big = UploadFile.lazy('v.mp4', MediaLimits.maxFileBytes + 1, () {
        read = true;
        return Future.value(_bytes(1));
      });
      await expectLater(
        repo.uploadAttachment(big),
        throwsA(isA<FileTooLargeException>()),
      );
      expect(read, isFalse);
      expect(h.adapter.requests, isEmpty);
    });

    test(
      'rejects types the contract does not accept, before any request',
      () async {
        await setUpWith((o) => jsonBody(attachmentJson('a-1'), 201));
        await expectLater(
          repo.uploadAttachment(UploadFile.bytes('report.PDF', _bytes(5))),
          throwsA(isA<UnsupportedFileTypeException>()),
        );
        expect(h.adapter.requests, isEmpty);
        // allowed (any case) and extension-less names go through
        await repo.uploadAttachment(UploadFile.bytes('IMG_1.JPG', _bytes(5)));
        await repo.uploadAttachment(UploadFile.bytes('shot.PNG', _bytes(5)));
        await repo.uploadAttachment(UploadFile.bytes('camera', _bytes(5)));
        expect(h.adapter.requests, hasLength(3));
        expect(
          mediaErrorMessage(const UnsupportedFileTypeException('x.pdf')),
          MediaStrings.unsupportedMedia,
        );
      },
    );

    test('HEIC/HEIF/AVIF and MOV are rejected client-side', () async {
      await setUpWith((o) => jsonBody(attachmentJson('a-1'), 201));
      for (final name in ['a.heic', 'b.HEIF', 'c.avif', 'd.mov', 'e.MOV']) {
        await expectLater(
          repo.uploadAttachment(UploadFile.bytes(name, _bytes(5))),
          throwsA(isA<UnsupportedFileTypeException>()),
          reason: name,
        );
      }
      expect(h.adapter.requests, isEmpty);
    });

    test('every extension the backend sniffer accepts is allowed', () {
      for (final ext in [
        'jpg', 'jpeg', 'png', 'webp', 'gif', 'mp4', 'webm', //
        'm4a', 'aac', 'mp3', 'ogg', 'opus', 'wav',
      ]) {
        expect(MediaLimits.isAllowedName('f.$ext'), isTrue, reason: ext);
      }
      expect(MediaLimits.allowedExtensions, hasLength(13));
    });

    test('exactly 10 MB is allowed', () async {
      await setUpWith((o) => jsonBody(attachmentJson('a-1'), 201));
      await repo.uploadAttachment(
        UploadFile.bytes('a.png', _bytes(MediaLimits.maxFileBytes)),
      );
      expect(h.adapter.requests, hasLength(1));
    });

    test('maps 413 / 415 to ApiException codes', () async {
      await setUpWith((o) => jsonBody(problem(413, 'payload_too_large'), 413));
      await expectLater(
        repo.uploadAttachment(UploadFile.bytes('a.png', _bytes(5))),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            ErrorCode.payloadTooLarge,
          ),
        ),
      );
      h.adapter.handler = (o) =>
          jsonBody(problem(415, 'unsupported_media_type'), 415);
      await expectLater(
        repo.uploadAttachment(UploadFile.bytes('a.png', _bytes(5))),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            ErrorCode.unsupportedMediaType,
          ),
        ),
      );
    });

    test('cancel aborts the request with UploadCancelledException', () async {
      await setUpWith((o) async {
        await o.cancelToken!.whenCancel;
        throw DioException.requestCancelled(
          requestOptions: o,
          reason: 'cancelled',
        );
      });
      final cancel = UploadCancel();
      final f = repo.uploadAttachment(
        UploadFile.bytes('a.png', _bytes(5)),
        cancel: cancel,
      );
      final expectation = expectLater(
        f,
        throwsA(isA<UploadCancelledException>()),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      cancel.cancel();
      await expectation;
    });

    test('a 401 is refreshed and the multipart body is rebuilt', () async {
      var uploads = 0;
      await setUpWith((o) {
        if (o.path == '/v1/auth/refresh') {
          return jsonBody(tokenJson('access-2', 'refresh-2'));
        }
        uploads++;
        return uploads == 1
            ? jsonBody(problem(401, 'token_expired'), 401)
            : jsonBody(attachmentJson('a-2'), 201);
      });
      final a = await repo.uploadAttachment(
        UploadFile.bytes('a.png', _bytes(5)),
      );
      expect(a.id, 'a-2');
      expect(uploads, 2);
      expect(
        h.adapter.requests.last.headers['Authorization'],
        'Bearer access-2',
      );
    });
  });

  group('uploadVoice', () {
    test('sends file + context and parses the 202 VoiceNote', () async {
      await setUpWith((o) => jsonBody(voiceJson('v-1', 'queued'), 202));
      final v = await repo.uploadVoice(
        UploadFile.bytes('voice.m4a', _bytes(100), contentType: 'audio/mp4'),
        context: VoiceContext.bug,
      );
      expect(v.id, 'v-1');
      expect(v.status, VoiceStatus.queued);
      expect(v.durationSeconds, 24);
      final r = h.adapter.requests.single;
      expect(r.path, '/v1/voice');
      final form = r.data as FormData;
      expect(form.fields.single.key, 'context');
      expect(form.fields.single.value, 'bug');
      expect(form.files.single.key, 'file');
    });

    test('omits context when null', () async {
      await setUpWith((o) => jsonBody(voiceJson('v-1', 'queued'), 202));
      await repo.uploadVoice(UploadFile.bytes('voice.m4a', _bytes(100)));
      expect((h.adapter.requests.single.data as FormData).fields, isEmpty);
    });

    test('voice_too_long surfaces as ErrorCode.voiceTooLong', () async {
      await setUpWith((o) => jsonBody(problem(400, 'voice_too_long'), 400));
      await expectLater(
        repo.uploadVoice(UploadFile.bytes('voice.m4a', _bytes(100))),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            ErrorCode.voiceTooLong,
          ),
        ),
      );
    });
  });

  group('getVoice / retryVoice', () {
    test('getVoice GETs /v1/voice/{id}', () async {
      await setUpWith(
        (o) => jsonBody(voiceJson('v-1', 'done', transcript: 'سلام')),
      );
      final v = await repo.getVoice('v-1');
      expect(v.transcript, 'سلام');
      expect(h.adapter.requests.single.path, '/v1/voice/v-1');
      expect(h.adapter.requests.single.method, 'GET');
    });

    test('retryVoice POSTs /retry; 409 is an ApiException', () async {
      await setUpWith((o) => jsonBody(voiceJson('v-1', 'queued'), 202));
      final v = await repo.retryVoice('v-1');
      expect(v.status, VoiceStatus.queued);
      expect(h.adapter.requests.single.path, '/v1/voice/v-1/retry');
      h.adapter.handler = (o) => jsonBody(problem(409, 'conflict'), 409);
      await expectLater(
        repo.retryVoice('v-1'),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 409)),
      );
    });
  });

  group('signed urls', () {
    Map<String, dynamic> urlJson(String url, DateTime exp) => {
      'url': url,
      'expires_at': exp.toIso8601String(),
    };

    test('attachmentUrl uses redirect=false and caches until expiry', () async {
      await setUpWith(
        (o) => jsonBody(
          urlJson('https://files.test/s1', now.add(const Duration(minutes: 5))),
        ),
      );
      final a = await repo.attachmentUrl('a-1');
      expect(a.url, 'https://files.test/s1');
      final r = h.adapter.requests.single;
      expect(r.path, '/v1/attachments/a-1');
      expect(r.queryParameters['redirect'], false);
      // The access token is a header, never part of the URL.
      expect(r.uri.toString(), isNot(contains('access-1')));
      expect(a.url, isNot(contains('access-1')));

      await repo.attachmentUrl('a-1');
      expect(h.adapter.requests, hasLength(1)); // cached

      now = now.add(const Duration(minutes: 5)); // inside the 30 s margin
      await repo.attachmentUrl('a-1');
      expect(h.adapter.requests, hasLength(2));
    });

    test('signedUrlFor maps an attachment audio_url to the endpoint', () async {
      await setUpWith(
        (o) => jsonBody(
          urlJson('https://files.test/s2', now.add(const Duration(minutes: 5))),
        ),
      );
      final u = await repo.signedUrlFor(
        'https://api.test/v1/attachments/aud-9',
      );
      expect(u.url, 'https://files.test/s2');
      expect(h.adapter.requests.single.path, '/v1/attachments/aud-9');
    });

    test(
      'signedUrlFor maps /v1/media/<id>?exp&sig to the attachments call',
      () async {
        await setUpWith(
          (o) => jsonBody(
            urlJson(
              'https://files.test/fresh',
              now.add(const Duration(minutes: 5)),
            ),
          ),
        );
        // even an already-expired exp is replaced by a fresh signed URL
        final u = await repo.signedUrlFor(
          'https://api.test/v1/media/aud-7?exp=1&sig=abc',
        );
        expect(u.url, 'https://files.test/fresh');
        final r = h.adapter.requests.single;
        expect(r.path, '/v1/attachments/aud-7');
        expect(r.queryParameters['redirect'], false);
      },
    );

    test('unknown shape with a valid exp is returned unchanged', () async {
      await setUpWith((o) => jsonBody({}, 500));
      final exp = now.add(const Duration(minutes: 5));
      final url =
          'https://cdn.test/x/y.m4a?exp=${exp.millisecondsSinceEpoch ~/ 1000}&sig=s';
      final u = await repo.signedUrlFor(url);
      expect(u.url, url);
      expect(u.expiresAt, exp);
      expect(h.adapter.requests, isEmpty, reason: 'no request at all');
    });

    test('unknown shape without (or with a stale) exp throws', () async {
      await setUpWith((o) => jsonBody({}, 500));
      await expectLater(
        repo.signedUrlFor('https://cdn.test/x/y.m4a'),
        throwsA(isA<ApiException>()),
      );
      final stale = now.subtract(const Duration(minutes: 1));
      await expectLater(
        repo.signedUrlFor(
          'https://cdn.test/x/y.m4a?exp=${stale.millisecondsSinceEpoch ~/ 1000}',
        ),
        throwsA(isA<ApiException>()),
      );
      expect(h.adapter.requests, isEmpty, reason: 'no blind GET');
    });

    test('404 is reported as ApiException', () async {
      await setUpWith((o) => jsonBody(problem(404, 'not_found'), 404));
      await expectLater(
        repo.attachmentUrl('nope'),
        throwsA(isA<ApiException>().having((e) => e.status, 's', 404)),
      );
    });
  });
}
