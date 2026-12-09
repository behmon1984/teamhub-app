import 'package:flutter/material.dart';

import '../../../ui/l10n.dart';
import '../../../ui/theme.dart';
import '../data/composer_attachments.dart';
import '../data/media_models.dart';
import 'attachment_widgets.dart';

/// `/dev/media` (debug builds only): every media widget wired to the real
/// repository, for manual testing on a device or in the browser.
class MediaDemoPage extends StatefulWidget {
  const MediaDemoPage({super.key});

  @override
  State<MediaDemoPage> createState() => _MediaDemoPageState();
}

class _MediaDemoPageState extends State<MediaDemoPage> {
  final _composer = ComposerAttachments(voiceContext: VoiceContext.note);
  final _text = TextEditingController();

  @override
  void dispose() {
    _composer.dispose();
    _text.dispose();
    super.dispose();
  }

  void _insert(String transcript) {
    final t = _text.text;
    _text.text = t.isEmpty ? transcript : '$t\n$transcript';
    _text.selection = TextSelection.collapsed(offset: _text.text.length);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: Text(l10n.mediaDemoTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.base),
        children: [
          TextField(
            controller: _text,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(hintText: l10n.mediaDemoHint),
          ),
          const SizedBox(height: AppSpacing.md),
          ComposerAttachmentsBar(
            controller: _composer,
            onInsertTranscript: _insert,
          ),
          const SizedBox(height: AppSpacing.lg),
          ListenableBuilder(
            listenable: _composer,
            builder: (context, _) => Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(
                'attachmentIds: ${_composer.attachmentIds}\n'
                'voiceIds: ${_composer.voiceIds}\n'
                'uploading: ${_composer.isUploading}',
                style: AppText.labelCode.copyWith(color: colors.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
