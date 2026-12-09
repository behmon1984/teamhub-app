import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/format.dart';
import '../../../ui/theme.dart';
import '../data/media_models.dart';
import '../data/media_providers.dart';
import '../data/media_repository.dart';
import '../data/media_services.dart';
import 'media_strings.dart';

/// mm:ss in the digits of the selected language.
String formatClock(Duration d) {
  final m = d.inMinutes.toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return localizeDigits('$m:$s');
}

/// Tap to start, tap to stop (the mockup's record button in
/// `03-bug-form.html`), with a cancel button while recording.
///
/// - shows the elapsed time, hard stop at 5:00 (the server's limit);
/// - explains the microphone permission before the OS prompt;
/// - on stop uploads to `POST /v1/voice` and reports the [VoiceNote] through
///   [onUploaded]; failures are shown inline.
class VoiceRecordButton extends ConsumerStatefulWidget {
  const VoiceRecordButton({
    super.key,
    required this.onUploaded,
    this.voiceContext,
    this.maxDuration = MediaLimits.maxVoiceDuration,
  });

  final ValueChanged<VoiceNote> onUploaded;
  final VoiceContext? voiceContext;
  final Duration maxDuration;

  @override
  ConsumerState<VoiceRecordButton> createState() => _VoiceRecordButtonState();
}

enum _Phase { idle, recording, uploading }

class _VoiceRecordButtonState extends ConsumerState<VoiceRecordButton> {
  static const _minDuration = Duration(seconds: 1);

  _Phase _phase = _Phase.idle;
  RecorderService? _rec;
  Timer? _ticker;
  static const _tick = Duration(milliseconds: 250);
  final _clock = Stopwatch();
  int _ticks = 0;
  Duration _elapsed = Duration.zero;

  /// Real elapsed time (the stopwatch keeps counting while the app is in the
  /// background and timers pause); the tick count is the lower bound that
  /// also works under fake time.
  Duration get _measured {
    final byTicks = _tick * _ticks;
    return _clock.elapsed > byTicks ? _clock.elapsed : byTicks;
  }

  /// Resolved at build time, so it follows a language change.
  String Function()? _error;
  UploadCancel? _uploadCancel;
  bool _busy = false; // guards double taps while async work runs

  @override
  void dispose() {
    _ticker?.cancel();
    _uploadCancel?.cancel();
    final rec = _rec;
    if (rec != null) {
      if (_phase == _Phase.recording) unawaited(rec.cancel());
      unawaited(rec.dispose());
    }
    super.dispose();
  }

  Future<bool> _ensureMicrophone(RecorderService rec) async {
    if (await rec.hasPermission(request: false)) return true;
    if (!mounted) return false;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(MediaStrings.micTitle),
        content: Text(MediaStrings.micExplain),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(MediaStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(MediaStrings.micContinue),
          ),
        ],
      ),
    );
    if (go != true) return false;
    final granted = await rec.hasPermission(request: true);
    if (!granted && mounted) {
      setState(() => _error = () => MediaStrings.micDenied);
    }
    return granted;
  }

  Future<void> _start() async {
    if (_busy || _phase != _Phase.idle) return;
    _busy = true;
    setState(() => _error = null);
    try {
      final rec = _rec ??= ref.read(recorderFactoryProvider)();
      if (!await _ensureMicrophone(rec)) return;
      await rec.start();
      if (!mounted) return;
      _clock
        ..reset()
        ..start();
      _elapsed = Duration.zero;
      _ticks = 0;
      _ticker = Timer.periodic(_tick, (_) {
        if (!mounted) return;
        _ticks++;
        setState(() => _elapsed = _measured);
        if (_measured >= widget.maxDuration) unawaited(_stop());
      });
      setState(() => _phase = _Phase.recording);
    } on Object {
      if (mounted) setState(() => _error = () => MediaStrings.recordFailed);
    } finally {
      _busy = false;
    }
  }

  Future<void> _cancel() async {
    if (_phase != _Phase.recording) return;
    _ticker?.cancel();
    _clock.stop();
    setState(() => _phase = _Phase.idle);
    try {
      await _rec?.cancel();
    } on Object {
      // nothing left to clean up
    }
  }

  Future<void> _stop() async {
    if (_phase != _Phase.recording || _busy) return;
    _busy = true;
    _ticker?.cancel();
    _clock.stop();
    final length = _measured;
    try {
      if (length < _minDuration) {
        await _rec?.cancel();
        if (mounted) {
          setState(() {
            _phase = _Phase.idle;
            _error = () => MediaStrings.recordingTooShort;
          });
        }
        return;
      }
      final audio = await _rec!.stop();
      if (!mounted) return;
      if (audio == null) {
        setState(() {
          _phase = _Phase.idle;
          _error = () => MediaStrings.recordFailed;
        });
        return;
      }
      setState(() => _phase = _Phase.uploading);
      final cancel = _uploadCancel = UploadCancel();
      try {
        final note = await ref
            .read(mediaRepositoryProvider)
            .uploadVoice(
              audio.toUploadFile(),
              context: widget.voiceContext,
              cancel: cancel,
            );
        if (!mounted) return;
        setState(() => _phase = _Phase.idle);
        widget.onUploaded(note);
      } on UploadCancelledException {
        if (mounted) setState(() => _phase = _Phase.idle);
      } on Object catch (e) {
        if (mounted) {
          setState(() {
            _phase = _Phase.idle;
            _error = () => mediaErrorMessage(e);
          });
        }
      }
    } on Object {
      if (mounted) {
        setState(() {
          _phase = _Phase.idle;
          _error = () => MediaStrings.recordFailed;
        });
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final small = AppText.badgeLabel;

    Widget body;
    switch (_phase) {
      case _Phase.idle:
        body = Align(
          alignment: AlignmentDirectional.centerStart,
          child: InkWell(
            key: const Key('voice-record-start'),
            borderRadius: BorderRadius.circular(AppRadii.lg),
            onTap: _start,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: colors.brand.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Symbols.radio_button_checked,
                    size: 16,
                    color: colors.brand,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    MediaStrings.startRecording,
                    style: small.copyWith(
                      color: colors.brand,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      case _Phase.recording:
        body = Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          child: Row(
            children: [
              IconButton(
                key: const Key('voice-record-cancel'),
                tooltip: MediaStrings.cancelRecording,
                onPressed: _cancel,
                icon: Icon(Symbols.close, color: colors.textSecondary),
              ),
              Icon(Icons.circle, size: 10, color: colors.statusCritical),
              const SizedBox(width: AppSpacing.xs),
              Text(
                MediaStrings.recording,
                style: small.copyWith(color: colors.textSecondary),
              ),
              const Spacer(),
              Text(
                '${formatClock(_elapsed)} / ${formatClock(widget.maxDuration)}',
                key: const Key('voice-record-elapsed'),
                textDirection: TextDirection.ltr,
                style: AppText.labelCode.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton.filled(
                key: const Key('voice-record-stop'),
                tooltip: MediaStrings.stopRecording,
                onPressed: _stop,
                style: IconButton.styleFrom(
                  backgroundColor: colors.brand,
                  foregroundColor: scheme.onPrimaryContainer,
                ),
                icon: const Icon(Symbols.stop),
              ),
            ],
          ),
        );
      case _Phase.uploading:
        body = Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              MediaStrings.sendingVoice,
              style: small.copyWith(color: colors.textSecondary),
            ),
            const Spacer(),
            TextButton(
              key: const Key('voice-upload-cancel'),
              onPressed: () => _uploadCancel?.cancel(),
              child: Text(MediaStrings.cancel),
            ),
          ],
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        body,
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              _error!(),
              key: const Key('voice-record-error'),
              style: small.copyWith(color: colors.statusCritical),
            ),
          ),
      ],
    );
  }
}
