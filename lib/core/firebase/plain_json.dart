/// Callable results arrive as `Map<Object?, Object?>` all the way down, which
/// generated `fromJson` constructors cannot cast.
Object? plainJson(Object? value) => switch (value) {
  Map() => <String, dynamic>{
    for (final MapEntry(:key, :value) in value.entries)
      '$key': plainJson(value),
  },
  List() => [for (final item in value) plainJson(item)],
  _ => value,
};

/// [plainJson] for a result that should be an object; empty if it is not.
Map<String, dynamic> plainObject(Object? value) => switch (plainJson(value)) {
  final Map<String, dynamic> map => map,
  _ => const {},
};
