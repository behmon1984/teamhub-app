import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/features/media/data/composer_attachments.dart';
import 'package:teamhub_app/features/media/data/media_models.dart';
import 'package:teamhub_app/features/media/data/media_repository.dart';
import 'package:teamhub_app/features/media/data/media_services.dart';
import 'package:teamhub_app/features/media/ui/attachment_widgets.dart';
import 'package:teamhub_app/features/media/ui/media_strings.dart';
import 'package:teamhub_app/features/media/ui/voice_note_tile.dart';
import 'package:teamhub_app/features/media/ui/voice_record_button.dart';

import '../../support/media_fakes.dart';

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 5; i++) {
    await t.pump(const Duration(milliseconds: 10));
  }
}

Finder k(String key) => find.byKey(Key(key));

void main() {
  group('VoiceNoteTile', () {
    Future<FakeMediaRepository> pumpTile(
      WidgetTester t,
      String status, {
      String? transcript,
      String? error,
      ValueChanged<String>? onInsert,
      FakePlayer? player,
      FakeMediaRepository? repo,
      Brightness brightness = Brightness.light,
    }) async {
      repo ??= FakeMediaRepository();
      repo.onGetVoice = (id) async =>
          voice(id, status, transcript: transcript, error: error);
      await t.pumpWidget(
        mediaApp(
          VoiceNoteTile(voiceId: 'v1', onInsertTranscript: onInsert),
          repo: repo,
          player: player,
          brightness: brightness,
        ),
      );
      await settle(t);
      return repo;
    }

    testWidgets('loading state before the first response', (t) async {
      var first = true;
      final repo = FakeMediaRepository()
        ..onGetVoice = (id) {
          final slow = first;
          first = false;
          return slow
              ? Future.delayed(
                  const Duration(seconds: 1),
                  () => voice(id, 'done'),
                )
              : Future.value(voice(id, 'done'));
        };
      await t.pumpWidget(
        mediaApp(const VoiceNoteTile(voiceId: 'v1'), repo: repo),
      );
      await t.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await t.pump(const Duration(seconds: 2)); // let the request finish
      await t.pumpWidget(const SizedBox()); // dispose: stops polling
    });

    testWidgets('queued shows «در صف» and the duration', (t) async {
      await pumpTile(t, 'queued');
      expect(find.text(MediaStrings.statusQueued), findsOneWidget);
      expect(find.text('۰۰:۲۴'), findsOneWidget);
      expect(k('voice-tile-insert'), findsNothing);
      await t.pumpWidget(const SizedBox()); // dispose: stops polling
    });

    testWidgets('processing shows «در حال تبدیل»', (t) async {
      await pumpTile(t, 'processing');
      expect(find.text(MediaStrings.statusProcessing), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('done shows the transcript and inserts it', (t) async {
      String? inserted;
      await pumpTile(
        t,
        'done',
        transcript: 'نرخ لحظه‌ای',
        onInsert: (s) => inserted = s,
      );
      expect(find.text(MediaStrings.statusDone), findsOneWidget);
      expect(find.text('نرخ لحظه‌ای'), findsOneWidget);
      await t.tap(k('voice-tile-insert'));
      expect(inserted, 'نرخ لحظه‌ای');
    });

    testWidgets('done without callback hides «درج در متن»', (t) async {
      await pumpTile(t, 'done', transcript: 'متن');
      expect(k('voice-tile-insert'), findsNothing);
    });

    testWidgets('done with empty transcript says nothing was recognised', (
      t,
    ) async {
      await pumpTile(t, 'done', transcript: '  ', onInsert: (_) {});
      expect(find.text(MediaStrings.noTranscript), findsOneWidget);
      expect(k('voice-tile-insert'), findsNothing);
    });

    testWidgets('failed shows the Persian error and «تلاش دوباره»', (t) async {
      final repo = await pumpTile(t, 'failed', error: 'audio_unreadable');
      expect(find.text(MediaStrings.statusFailed), findsOneWidget);
      expect(
        find.text(MediaStrings.voiceError('audio_unreadable')),
        findsOneWidget,
      );
      repo.onRetry = (id) async => voice(id, 'queued');
      repo.onGetVoice = (id) async => voice(id, 'queued');
      await t.tap(k('voice-tile-retry'));
      await settle(t);
      expect(find.text(MediaStrings.statusQueued), findsOneWidget);
      expect(k('voice-tile-retry'), findsNothing);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('404 shows the Persian not-found message and a reload', (
      t,
    ) async {
      final repo = FakeMediaRepository()
        ..onGetVoice = (id) async => throw const ApiException(
          status: 404,
          code: ErrorCode.notFound,
          message: 'nf',
        );
      await t.pumpWidget(
        mediaApp(const VoiceNoteTile(voiceId: 'v1'), repo: repo),
      );
      await settle(t);
      expect(find.text(MediaStrings.notFound), findsOneWidget);
      repo.onGetVoice = (id) async => voice(id, 'done', transcript: 'برگشت');
      await t.tap(k('voice-tile-reload'));
      await settle(t);
      expect(find.text('برگشت'), findsOneWidget);
    });

    testWidgets('still pending after the timeout: «هنوز در حال تبدیل…»', (
      t,
    ) async {
      await pumpTile(t, 'processing');
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 50));
      expect(k('voice-tile-slow'), findsOneWidget);
      expect(find.text(MediaStrings.stillConverting), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('realtime update flips the tile to done', (t) async {
      final rt = FakeRealtime();
      final repo = FakeMediaRepository()
        ..onGetVoice = (id) async => voice(id, 'queued');
      await t.pumpWidget(
        mediaApp(
          const VoiceNoteTile(voiceId: 'v1'),
          repo: repo,
          realtime: rt,
        ),
      );
      await settle(t);
      expect(find.text(MediaStrings.statusQueued), findsOneWidget);
      rt.emitVoice(voiceJson('v1', 'done', transcript: 'زنده'));
      await settle(t);
      expect(find.text('زنده'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('initial note renders at once, before the first fetch', (
      t,
    ) async {
      final repo = FakeMediaRepository()
        ..onGetVoice = (id) =>
            Future.delayed(const Duration(seconds: 1), () => voice(id, 'done'));
      await t.pumpWidget(
        mediaApp(
          VoiceNoteTile(
            voiceId: 'v1',
            initial: voice('v1', 'done', transcript: 'اولیه'),
          ),
          repo: repo,
        ),
      );
      await t.pump();
      expect(find.text('اولیه'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await t.pump(const Duration(seconds: 2));
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('play loads the SIGNED url, toggles, and can pause', (t) async {
      final player = FakePlayer();
      final repo = await pumpTile(t, 'done', transcript: 'x', player: player);
      repo.onSignedUrl = (url) async => AttachmentUrl(
        url: 'https://files.test/signed?sig=abc',
        expiresAt: DateTime.utc(2099),
      );
      await t.tap(k('voice-tile-play'));
      await settle(t);
      expect(player.loaded, ['https://files.test/signed?sig=abc']);
      expect(player.plays, 1);
      expect(find.byIcon(Icons.pause), findsNothing); // material_symbols icon
      await t.tap(k('voice-tile-play'));
      await settle(t);
      expect(player.pauses, 1);
      await t.tap(k('voice-tile-play'));
      await settle(t);
      expect(player.loaded, hasLength(1), reason: 'loaded once');
      expect(player.plays, 2);
    });

    testWidgets('a player/url error shows a Persian message', (t) async {
      final player = FakePlayer()..loadError = Exception('boom');
      await pumpTile(t, 'done', transcript: 'x', player: player);
      await t.tap(k('voice-tile-play'));
      await settle(t);
      expect(find.text(MediaStrings.playFailed), findsOneWidget);
    });

    testWidgets('renders in dark theme too', (t) async {
      await pumpTile(
        t,
        'done',
        transcript: 'تیره',
        brightness: Brightness.dark,
      );
      expect(find.text('تیره'), findsOneWidget);
    });
  });

  group('VoiceRecordButton', () {
    Future<(FakeRecorder, FakeMediaRepository, List<VoiceNote>)> pumpButton(
      WidgetTester t, {
      FakeRecorder? recorder,
    }) async {
      final rec = recorder ?? FakeRecorder();
      final repo = FakeMediaRepository();
      final got = <VoiceNote>[];
      await t.pumpWidget(
        mediaApp(
          VoiceRecordButton(
            voiceContext: VoiceContext.bug,
            onUploaded: got.add,
          ),
          recorder: rec,
          repo: repo,
        ),
      );
      return (rec, repo, got);
    }

    testWidgets('idle shows «شروع ضبط ویس»', (t) async {
      await pumpButton(t);
      expect(find.text(MediaStrings.startRecording), findsOneWidget);
    });

    testWidgets('tap-start, elapsed time ticks, tap-stop uploads', (t) async {
      final (rec, repo, got) = await pumpButton(t);
      await t.tap(k('voice-record-start'));
      await settle(t);
      expect(rec.started, 1);
      expect(find.text(MediaStrings.recording), findsOneWidget);
      expect(find.text('۰۰:۰۰ / ۰۵:۰۰'), findsOneWidget);
      await t.pump(const Duration(seconds: 3));
      expect(find.text('۰۰:۰۳ / ۰۵:۰۰'), findsOneWidget);

      await t.tap(k('voice-record-stop'));
      await settle(t);
      expect(got.single.id, 'v-new');
      expect(repo.lastVoiceContext, VoiceContext.bug);
      expect(find.text(MediaStrings.startRecording), findsOneWidget);
    });

    testWidgets('hard stop at 5:00 uploads automatically', (t) async {
      final (rec, _, got) = await pumpButton(t);
      await t.tap(k('voice-record-start'));
      await settle(t);
      await t.pump(const Duration(minutes: 5, seconds: 1));
      await settle(t);
      expect(got, hasLength(1));
      expect(rec.cancelled, 0);
      expect(k('voice-record-elapsed'), findsNothing);
    });

    testWidgets('cancel discards the recording', (t) async {
      final (rec, repo, got) = await pumpButton(t);
      await t.tap(k('voice-record-start'));
      await settle(t);
      await t.pump(const Duration(seconds: 2));
      await t.tap(k('voice-record-cancel'));
      await settle(t);
      expect(rec.cancelled, 1);
      expect(got, isEmpty);
      expect(repo.lastVoiceContext, isNull);
      expect(find.text(MediaStrings.startRecording), findsOneWidget);
    });

    testWidgets('a < 1 s recording is dropped with a hint', (t) async {
      final (rec, _, got) = await pumpButton(t);
      await t.tap(k('voice-record-start'));
      await settle(t);
      await t.tap(k('voice-record-stop'));
      await settle(t);
      expect(got, isEmpty);
      expect(rec.cancelled, 1);
      expect(find.text(MediaStrings.recordingTooShort), findsOneWidget);
    });

    testWidgets('explains the microphone permission before asking', (t) async {
      final rec = FakeRecorder()..permission = false;
      await pumpButton(t, recorder: rec);
      await t.tap(k('voice-record-start'));
      await settle(t);
      expect(find.text(MediaStrings.micExplain), findsOneWidget);
      expect(rec.permissionRequests, 0, reason: 'not asked yet');
      await t.tap(find.text(MediaStrings.micContinue));
      await settle(t);
      expect(rec.permissionRequests, 1);
      expect(rec.started, 1);
      await t.tap(k('voice-record-cancel'));
      await settle(t);
    });

    testWidgets('declining the explanation does not record', (t) async {
      final rec = FakeRecorder()..permission = false;
      await pumpButton(t, recorder: rec);
      await t.tap(k('voice-record-start'));
      await settle(t);
      await t.tap(find.text(MediaStrings.cancel));
      await settle(t);
      expect(rec.started, 0);
      expect(rec.permissionRequests, 0);
    });

    testWidgets('denied permission shows a Persian message', (t) async {
      final rec = FakeRecorder()
        ..permission = false
        ..grantOnRequest = false;
      await pumpButton(t, recorder: rec);
      await t.tap(k('voice-record-start'));
      await settle(t);
      await t.tap(find.text(MediaStrings.micContinue));
      await settle(t);
      expect(find.text(MediaStrings.micDenied), findsOneWidget);
      expect(rec.started, 0);
    });

    testWidgets('server voice_too_long is shown in Persian', (t) async {
      final (_, repo, got) = await pumpButton(t);
      repo.onUploadVoice = (f, c) async => throw const ApiException(
        status: 400,
        code: ErrorCode.voiceTooLong,
        message: 'x',
      );
      await t.tap(k('voice-record-start'));
      await settle(t);
      await t.pump(const Duration(seconds: 2));
      await t.tap(k('voice-record-stop'));
      await settle(t);
      expect(got, isEmpty);
      expect(find.text(MediaStrings.voiceTooLong), findsOneWidget);
    });
  });

  group('attachments', () {
    Future<void> pumpBar(
      WidgetTester t,
      ComposerAttachments c, {
      FakeMediaRepository? repo,
      FakeFilePicker? picker,
      ValueChanged<String>? onInsert,
    }) => t.pumpWidget(
      mediaApp(
        ComposerAttachmentsBar(controller: c, onInsertTranscript: onInsert),
        repo: repo,
        picker: picker,
        recorder: FakeRecorder(),
      ),
    );

    testWidgets('picker sheet -> upload -> chip shows «بارگذاری شد»', (
      t,
    ) async {
      final repo = FakeMediaRepository(); // returns a video attachment
      final picker = FakeFilePicker([
        UploadFile.bytes('clip.mp4', Uint8List(2048)),
      ]);
      final c = ComposerAttachments();
      addTearDown(c.dispose);
      await pumpBar(t, c, repo: repo, picker: picker);
      expect(k('attachment-picker'), findsOneWidget);

      await t.tap(k('attachment-picker'));
      await t.pumpAndSettle();
      expect(find.text(MediaStrings.attachImage), findsOneWidget);
      expect(find.text(MediaStrings.attachVideo), findsOneWidget);
      expect(find.text(MediaStrings.attachAudio), findsOneWidget);
      expect(find.text(MediaStrings.attachFile), findsOneWidget);
      await t.tap(k('pick-video'));
      await t.pumpAndSettle();

      expect(picker.lastKind, PickKind.video);
      expect(picker.lastMax, 10);
      expect(find.text('clip.mp4'), findsOneWidget);
      expect(c.attachmentIds, ['a-1']);
      expect(find.textContaining(MediaStrings.uploaded), findsOneWidget);
      expect(find.textContaining('۲ کیلوبایت'), findsOneWidget);
    });

    testWidgets('chip shows progress while uploading and can be removed', (
      t,
    ) async {
      final repo = FakeMediaRepository()
        ..onUploadAttachment = (f, p, cancel) {
          p!(50, 100);
          return Future<Attachment>.delayed(
            const Duration(seconds: 5),
            () => Attachment.fromJson(attachmentJson('a-1')),
          );
        };
      final c = ComposerAttachments();
      addTearDown(c.dispose);
      await pumpBar(t, c, repo: repo);
      c.addFiles([UploadFile.bytes('a.png', Uint8List(10))]);
      await t.pump();
      await t.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.textContaining('۵۰٪'), findsOneWidget);
      await t.tap(k('attachment-remove-0'));
      await t.pump();
      expect(find.text('a.png'), findsNothing);
      expect(c.items, isEmpty);
      await t.pump(const Duration(seconds: 6));
    });

    testWidgets('> 10 MB shows «حجم فایل بیشتر از ۱۰ مگابایت است»', (t) async {
      final repo = FakeMediaRepository()
        ..onUploadAttachment = (f, p, cancel) async =>
            throw FileTooLargeException(f.size);
      final c = ComposerAttachments();
      addTearDown(c.dispose);
      await pumpBar(t, c, repo: repo);
      c.addFiles([
        UploadFile.lazy('big.mp4', 11 * 1024 * 1024, () async => Uint8List(1)),
      ]);
      await settle(t);
      expect(find.textContaining(MediaStrings.fileTooLarge), findsOneWidget);
      expect(
        k('attachment-retry-0'),
        findsNothing,
        reason: 'retry is pointless',
      );
    });

    testWidgets('server error shows a Persian message and retry works', (
      t,
    ) async {
      var fail = true;
      final repo = FakeMediaRepository()
        ..onUploadAttachment = (f, p, cancel) async {
          if (fail) {
            throw const ApiException(
              status: 415,
              code: ErrorCode.unsupportedMediaType,
              message: 'x',
            );
          }
          return Attachment.fromJson(attachmentJson('a-1', kind: 'video'));
        };
      final c = ComposerAttachments();
      addTearDown(c.dispose);
      await pumpBar(t, c, repo: repo);
      c.addFiles([UploadFile.bytes('doc.pdf', Uint8List(10))]);
      await settle(t);
      expect(
        find.textContaining(MediaStrings.unsupportedMedia),
        findsOneWidget,
      );
      fail = false;
      await t.tap(k('attachment-retry-0'));
      await settle(t);
      expect(find.textContaining(MediaStrings.uploaded), findsOneWidget);
    });

    testWidgets('picker is disabled when 10 files are in the form', (t) async {
      final c = ComposerAttachments(repository: FakeMediaRepository());
      addTearDown(c.dispose);
      await pumpBar(t, c);
      c.addFiles([
        for (var i = 0; i < 10; i++) UploadFile.bytes('f$i.png', Uint8List(1)),
      ]);
      await settle(t);
      final button = t.widget<IconButton>(k('attachment-picker'));
      expect(button.onPressed, isNull);
    });

    testWidgets('recorded voice becomes a tile; insert + remove work', (
      t,
    ) async {
      final repo = FakeMediaRepository()
        ..onUploadVoice = ((f, c) async =>
            voice('v-9', 'done', transcript: 'گفته شد'))
        ..onGetVoice = ((id) async => voice(id, 'done', transcript: 'گفته شد'));
      final rec = FakeRecorder();
      final c = ComposerAttachments(voiceContext: VoiceContext.message);
      addTearDown(c.dispose);
      String? inserted;
      await t.pumpWidget(
        mediaApp(
          ComposerAttachmentsBar(
            controller: c,
            onInsertTranscript: (s) => inserted = s,
          ),
          repo: repo,
          recorder: rec,
        ),
      );
      await t.tap(k('voice-record-start'));
      await settle(t);
      await t.pump(const Duration(seconds: 2));
      await t.tap(k('voice-record-stop'));
      await settle(t);

      expect(c.voiceIds, ['v-9']);
      expect(repo.lastVoiceContext, VoiceContext.message);
      expect(find.text('گفته شد'), findsOneWidget);
      await t.tap(k('voice-tile-insert'));
      expect(inserted, 'گفته شد');
      await t.tap(k('voice-tile-remove'));
      await settle(t);
      expect(c.voiceIds, isEmpty);
      expect(find.text('گفته شد'), findsNothing);
    });

    testWidgets('showAttach/showVoice can hide either control', (t) async {
      final c = ComposerAttachments(repository: FakeMediaRepository());
      addTearDown(c.dispose);
      await t.pumpWidget(
        mediaApp(
          ComposerAttachmentsBar(controller: c, showVoice: false),
          recorder: FakeRecorder(),
        ),
      );
      expect(k('attachment-picker'), findsOneWidget);
      expect(k('voice-record-start'), findsNothing);
    });
  });

  group('mediaErrorMessage', () {
    test('maps the codes the toolkit can meet', () {
      ApiException e(int s, ErrorCode c) =>
          ApiException(status: s, code: c, message: 'x');
      expect(
        mediaErrorMessage(const FileTooLargeException(1)),
        MediaStrings.fileTooLarge,
      );
      expect(
        mediaErrorMessage(e(404, ErrorCode.notFound)),
        'پیدا نشد یا دسترسی ندارید',
      );
      expect(
        mediaErrorMessage(e(413, ErrorCode.payloadTooLarge)),
        MediaStrings.fileTooLarge,
      );
      expect(
        mediaErrorMessage(e(400, ErrorCode.voiceTooLong)),
        MediaStrings.voiceTooLong,
      );
      expect(
        mediaErrorMessage(e(415, ErrorCode.unsupportedMediaType)),
        MediaStrings.unsupportedMedia,
      );
      expect(
        mediaErrorMessage(const ApiException.network()),
        MediaStrings.offline,
      );
      expect(
        mediaErrorMessage(e(500, ErrorCode.internalError)),
        MediaStrings.generic,
      );
      expect(mediaErrorMessage(StateError('x')), MediaStrings.generic);
    });
  });
}
