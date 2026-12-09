import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/theme.dart';
import '../data/media_models.dart';
import '../data/media_providers.dart';
import '../data/media_services.dart';
import 'media_strings.dart';
import 'voice_record_button.dart' show formatClock;

/// A voice note: play/pause the ORIGINAL audio, duration, status chip,
/// transcript, "insert into text" and "try again".
///
/// Status comes from [voiceNoteProvider] (realtime + 3 s polling), so a tile
/// created right after upload updates itself. Pass [initial] (the upload
/// response) to render at once instead of a loading state.
class VoiceNoteTile extends ConsumerStatefulWidget {
  const VoiceNoteTile({
    super.key,
    required this.voiceId,
    this.initial,
    this.onInsertTranscript,
    this.onRemove,
  });

  final String voiceId;
  final VoiceNote? initial;

  /// Called with the transcript when the user taps "insert into text".
  final ValueChanged<String>? onInsertTranscript;

  /// Shows a remove button (used inside a composer).
  final VoidCallback? onRemove;

  @override
  ConsumerState<VoiceNoteTile> createState() => _VoiceNoteTileState();
}

class _VoiceNoteTileState extends ConsumerState<VoiceNoteTile> {
  AudioPlayerHandle? _player;
  StreamSubscription<bool>? _playingSub;
  StreamSubscription<Duration>? _posSub;
  bool _playing = false;
  bool _loadingAudio = false;
  bool _loaded = false;
  Duration _position = Duration.zero;
  String? _playError;

  @override
  void dispose() {
    _playingSub?.cancel();
    _posSub?.cancel();
    unawaited(_player?.dispose());
    super.dispose();
  }

  Future<void> _togglePlay(VoiceNote note) async {
    if (_loadingAudio) return;
    final audioUrl = note.audioUrl;
    if (audioUrl == null) {
      setState(() => _playError = MediaStrings.playFailed);
      return;
    }
    try {
      if (_playing) {
        await _player?.pause();
        return;
      }
      if (!_loaded) {
        setState(() {
          _loadingAudio = true;
          _playError = null;
        });
        // The access token never goes into a URL: the signed URL does.
        final signed = await ref
            .read(mediaRepositoryProvider)
            .signedUrlFor(audioUrl);
        final p = _player ??= _newPlayer();
        await p.load(signed.url);
        _loaded = true;
      }
      if (mounted) setState(() => _loadingAudio = false);
      await _player!.play();
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _loadingAudio = false;
          _playError = mediaErrorMessage(e) == MediaStrings.generic
              ? MediaStrings.playFailed
              : mediaErrorMessage(e);
        });
      }
    }
  }

  AudioPlayerHandle _newPlayer() {
    final p = ref.read(audioPlayerFactoryProvider)();
    _playingSub = p.playing.listen((v) {
      if (mounted) setState(() => _playing = v);
    });
    _posSub = p.position.listen((d) {
      if (mounted) setState(() => _position = d);
    });
    return p;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final track = ref.watch(voiceNoteProvider(widget.voiceId));
    // [initial] (the upload response) is shown until the first fetch lands.
    final note = track.note ?? (track.error == null ? widget.initial : null);

    if (note == null) {
      if (track.error != null) {
        return _Frame(
          child: Row(
            children: [
              Icon(Symbols.error, size: 18, color: colors.statusCritical),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  mediaErrorMessage(track.error!),
                  key: const Key('voice-tile-error'),
                  style: AppText.bodySm.copyWith(color: colors.statusCritical),
                ),
              ),
              TextButton(
                key: const Key('voice-tile-reload'),
                onPressed: () => ref
                    .read(voiceNoteProvider(widget.voiceId).notifier)
                    .refresh(),
                child: Text(MediaStrings.retry),
              ),
            ],
          ),
        );
      }
      return const _Frame(
        child: SizedBox(
          height: 32,
          child: Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      );
    }

    final total = note.durationSeconds == null
        ? null
        : Duration(milliseconds: (note.durationSeconds! * 1000).round());
    final fraction = (total == null || total == Duration.zero)
        ? 0.0
        : (_position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);

    return _Frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _PlayButton(
                playing: _playing,
                loading: _loadingAudio,
                onTap: () => _togglePlay(note),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _Bars(progress: fraction)),
              const SizedBox(width: AppSpacing.sm),
              if (total != null)
                Text(
                  formatClock(_playing || fraction > 0 ? _position : total),
                  key: const Key('voice-tile-duration'),
                  textDirection: TextDirection.ltr,
                  style: AppText.labelCode.copyWith(color: colors.textMuted),
                ),
              if (widget.onRemove != null)
                IconButton(
                  key: const Key('voice-tile-remove'),
                  tooltip: MediaStrings.remove,
                  visualDensity: VisualDensity.compact,
                  onPressed: widget.onRemove,
                  icon: Icon(Symbols.close, size: 18, color: colors.textMuted),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              _StatusChip(status: note.status),
              if (track.slow && note.status.isPending) ...[
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    MediaStrings.stillConverting,
                    key: const Key('voice-tile-slow'),
                    style: AppText.bodySm.copyWith(color: colors.textSecondary),
                  ),
                ),
              ],
            ],
          ),
          if (_playError != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                _playError!,
                key: const Key('voice-tile-play-error'),
                style: AppText.bodySm.copyWith(color: colors.statusCritical),
              ),
            ),
          if (note.status == VoiceStatus.done) _transcript(context, note),
          if (note.status == VoiceStatus.failed) _failed(context, note, track),
        ],
      ),
    );
  }

  Widget _transcript(BuildContext context, VoiceNote note) {
    final colors = context.appColors;
    final text = note.transcript?.trim() ?? '';
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Symbols.auto_awesome, size: 16, color: colors.brand),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  text.isEmpty ? MediaStrings.noTranscript : text,
                  key: const Key('voice-tile-transcript'),
                  style: AppText.bodySm.copyWith(
                    color: text.isEmpty
                        ? colors.textMuted
                        : colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (text.isNotEmpty && widget.onInsertTranscript != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: const Key('voice-tile-insert'),
                onPressed: () => widget.onInsertTranscript!(text),
                icon: const Icon(Symbols.arrow_downward, size: 14),
                label: Text(MediaStrings.insertTranscript),
              ),
            ),
        ],
      ),
    );
  }

  Widget _failed(BuildContext context, VoiceNote note, VoiceTrackState track) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              MediaStrings.voiceError(note.error),
              key: const Key('voice-tile-failed'),
              style: AppText.bodySm.copyWith(color: colors.statusCritical),
            ),
          ),
          TextButton(
            key: const Key('voice-tile-retry'),
            onPressed: () =>
                ref.read(voiceNoteProvider(widget.voiceId).notifier).retry(),
            child: Text(MediaStrings.retry),
          ),
        ],
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: child,
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.playing,
    required this.loading,
    required this.onTap,
  });
  final bool playing;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.brand,
      shape: const CircleBorder(),
      child: InkWell(
        key: const Key('voice-tile-play'),
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: loading
              ? const Padding(
                  padding: EdgeInsets.all(9),
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  playing ? Symbols.pause : Symbols.play_arrow,
                  size: 20,
                  semanticLabel: playing
                      ? MediaStrings.pause
                      : MediaStrings.play,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
        ),
      ),
    );
  }
}

/// The mockup's decorative bar group; bars up to [progress] are solid.
class _Bars extends StatelessWidget {
  const _Bars({required this.progress});
  final double progress;
  static const _heights = [
    12.0,
    20.0,
    8.0,
    24.0,
    16.0,
    12.0,
    20.0,
    8.0,
    16.0,
    12.0,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final n = _heights.length;
    return Row(
      children: [
        for (var i = 0; i < n; i++)
          Container(
            width: 4,
            height: _heights[i],
            margin: const EdgeInsetsDirectional.only(end: 4),
            decoration: BoxDecoration(
              color: i / n < progress
                  ? colors.brand
                  : colors.brand.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppRadii.full),
            ),
          ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final VoiceStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (label, color) = switch (status) {
      VoiceStatus.queued => (MediaStrings.statusQueued, colors.textSecondary),
      VoiceStatus.processing => (
        MediaStrings.statusProcessing,
        colors.statusSync,
      ),
      VoiceStatus.done => (MediaStrings.statusDone, colors.statusCompleted),
      VoiceStatus.failed => (MediaStrings.statusFailed, colors.statusCritical),
    };
    return Container(
      key: Key('voice-status-${status.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Text(label, style: AppText.badgeLabel.copyWith(color: color)),
    );
  }
}
