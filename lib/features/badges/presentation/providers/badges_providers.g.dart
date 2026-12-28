// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badges_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(activeBadges)
final activeBadgesProvider = ActiveBadgesProvider._();

final class ActiveBadgesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Badge>>,
          List<Badge>,
          Stream<List<Badge>>
        >
    with $FutureModifier<List<Badge>>, $StreamProvider<List<Badge>> {
  ActiveBadgesProvider._()
    : super(
        from: null,
        argument: null,
        retry: noRetry,
        name: r'activeBadgesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeBadgesHash();

  @$internal
  @override
  $StreamProviderElement<List<Badge>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Badge>> create(Ref ref) {
    return activeBadges(ref);
  }
}

String _$activeBadgesHash() => r'd6f7d6e319c3957a91163db20cb9e24cb8785490';

@ProviderFor(earnedBadges)
final earnedBadgesProvider = EarnedBadgesFamily._();

final class EarnedBadgesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<EarnedBadge>>,
          List<EarnedBadge>,
          Stream<List<EarnedBadge>>
        >
    with
        $FutureModifier<List<EarnedBadge>>,
        $StreamProvider<List<EarnedBadge>> {
  EarnedBadgesProvider._({
    required EarnedBadgesFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'earnedBadgesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$earnedBadgesHash();

  @override
  String toString() {
    return r'earnedBadgesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<EarnedBadge>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<EarnedBadge>> create(Ref ref) {
    final argument = this.argument as String;
    return earnedBadges(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is EarnedBadgesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$earnedBadgesHash() => r'ddcd540ab3ff1045cdb8ef44ca896bd520a20604';

final class EarnedBadgesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<EarnedBadge>>, String> {
  EarnedBadgesFamily._()
    : super(
        retry: noRetry,
        name: r'earnedBadgesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  EarnedBadgesProvider call(String uid) =>
      EarnedBadgesProvider._(argument: uid, from: this);

  @override
  String toString() => r'earnedBadgesProvider';
}

/// The badges on the profile of [uid] (modules/badges-comments BR-18).

@ProviderFor(badgeShowcase)
final badgeShowcaseProvider = BadgeShowcaseFamily._();

/// The badges on the profile of [uid] (modules/badges-comments BR-18).

final class BadgeShowcaseProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ShowcaseBadge>>,
          AsyncValue<List<ShowcaseBadge>>,
          AsyncValue<List<ShowcaseBadge>>
        >
    with $Provider<AsyncValue<List<ShowcaseBadge>>> {
  /// The badges on the profile of [uid] (modules/badges-comments BR-18).
  BadgeShowcaseProvider._({
    required BadgeShowcaseFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'badgeShowcaseProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$badgeShowcaseHash();

  @override
  String toString() {
    return r'badgeShowcaseProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ShowcaseBadge>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ShowcaseBadge>> create(Ref ref) {
    final argument = this.argument as String;
    return badgeShowcase(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ShowcaseBadge>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<ShowcaseBadge>>>(
        value,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BadgeShowcaseProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$badgeShowcaseHash() => r'2fd90c509993353cff6d6b53c13d53ece54f8d53';

/// The badges on the profile of [uid] (modules/badges-comments BR-18).

final class BadgeShowcaseFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<List<ShowcaseBadge>>, String> {
  BadgeShowcaseFamily._()
    : super(
        retry: null,
        name: r'badgeShowcaseProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The badges on the profile of [uid] (modules/badges-comments BR-18).

  BadgeShowcaseProvider call(String uid) =>
      BadgeShowcaseProvider._(argument: uid, from: this);

  @override
  String toString() => r'badgeShowcaseProvider';
}
