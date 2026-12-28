/// The five reactions to a check-in (modules/badges-comments BR-10).
enum Reaction {
  fire('🔥'),
  clap('👏'),
  strong('💪'),
  laugh('😂'),
  wow('😮');

  new(this.emoji);

  final String emoji;

  /// What is stored.
  String get wire => name;

  /// `null` for one this version of the app does not know.
  static Reaction? parse(String? wire) =>
      values.where((r) => r.wire == wire).firstOrNull;
}

/// How often each was chosen, in the order of [Reaction.values]; those nobody
/// chose are left out.
Map<Reaction, int> countReactions(Map<String, Reaction> byUser) => {
  for (final reaction in Reaction.values)
    if (byUser.values.where((r) => r == reaction).length case final count
        when count > 0)
      reaction: count,
};

/// [byUser] once [uid] has chosen [reaction]; `null` takes it back.
Map<String, Reaction> withReaction(
  Map<String, Reaction> byUser,
  String uid,
  Reaction? reaction,
) => {
  for (final MapEntry(:key, :value) in byUser.entries)
    if (key != uid) key: value,
  uid: ?reaction,
};
