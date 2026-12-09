/// @mention helpers. The contract's `Mention` is `{user_id, offset, length}`
/// where offset/length address the `@name` text inside `body`. We count in
/// Unicode code points (the server is not specified; for Persian text UTF-16
/// units and code points are equal, they differ only for emoji).
library;

import 'models.dart';

/// A mention chosen from the autocomplete: [token] is the literal `@name`
/// text that was inserted into the body.
class PickedMention {
  const PickedMention({required this.userId, required this.token});

  final String userId;
  final String token;
}

int _runeIndex(String s, int utf16Index) =>
    s.substring(0, utf16Index).runes.length;

/// Builds contract mentions for [body]: every picked mention is located (in
/// order) in the text, so deleting or moving text never leaves a stale
/// offset. Mentions whose token no longer appears are dropped.
List<Mention> resolveMentions(String body, Iterable<PickedMention> picked) {
  final out = <Mention>[];
  var from = 0;
  for (final p in picked) {
    final i = body.indexOf(p.token, from);
    if (i < 0) continue;
    out.add(
      Mention(
        userId: p.userId,
        offset: _runeIndex(body, i),
        length: p.token.runes.length,
      ),
    );
    from = i + p.token.length;
  }
  return out;
}

/// Mentions of [oldBody] as picked mentions (for editing a message).
List<PickedMention> pickedFromMessage(String oldBody, List<Mention> mentions) {
  final runes = oldBody.runes.toList();
  return [
    for (final m in mentions)
      if (m.offset != null &&
          m.length != null &&
          m.offset! >= 0 &&
          m.offset! + m.length! <= runes.length)
        PickedMention(
          userId: m.userId,
          token: String.fromCharCodes(
            runes.sublist(m.offset!, m.offset! + m.length!),
          ),
        ),
  ];
}

/// The `@query` the caret is in, or null.
class MentionQuery {
  const MentionQuery({required this.start, required this.query});

  /// UTF-16 index of the `@`.
  final int start;
  final String query;
}

/// Finds an active mention query at [caret]: an `@` at the start of the text
/// or after whitespace, followed by non-space characters up to the caret.
MentionQuery? activeMentionQuery(String text, int caret) {
  if (caret < 0 || caret > text.length) return null;
  var i = caret - 1;
  while (i >= 0) {
    final c = text[i];
    if (c == '@') {
      final before = i == 0 ? ' ' : text[i - 1];
      if (before.trim().isNotEmpty) return null;
      return MentionQuery(start: i, query: text.substring(i + 1, caret));
    }
    if (c.trim().isEmpty) return null;
    i--;
  }
  return null;
}

/// Splits [body] into plain and mention parts for rendering. Mentions with
/// out-of-range offsets are ignored.
List<({String text, bool mention})> splitMentions(
  String body,
  List<Mention> mentions,
) {
  final runes = body.runes.toList();
  final valid = [
    for (final m in mentions)
      if (m.offset != null &&
          m.length != null &&
          m.length! > 0 &&
          m.offset! >= 0 &&
          m.offset! + m.length! <= runes.length)
        m,
  ]..sort((a, b) => a.offset!.compareTo(b.offset!));
  final parts = <({String text, bool mention})>[];
  var pos = 0;
  for (final m in valid) {
    if (m.offset! < pos) continue; // overlapping
    if (m.offset! > pos) {
      parts.add((
        text: String.fromCharCodes(runes.sublist(pos, m.offset!)),
        mention: false,
      ));
    }
    parts.add((
      text: String.fromCharCodes(
        runes.sublist(m.offset!, m.offset! + m.length!),
      ),
      mention: true,
    ));
    pos = m.offset! + m.length!;
  }
  if (pos < runes.length) {
    parts.add((text: String.fromCharCodes(runes.sublist(pos)), mention: false));
  }
  return parts;
}
