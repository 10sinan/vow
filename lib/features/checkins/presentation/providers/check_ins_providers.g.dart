// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_ins_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ownCheckInsOf)
final ownCheckInsOfProvider = OwnCheckInsOfFamily._();

final class OwnCheckInsOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CheckIn>>,
          List<CheckIn>,
          Stream<List<CheckIn>>
        >
    with $FutureModifier<List<CheckIn>>, $StreamProvider<List<CheckIn>> {
  OwnCheckInsOfProvider._({
    required OwnCheckInsOfFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'ownCheckInsOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$ownCheckInsOfHash();

  @override
  String toString() {
    return r'ownCheckInsOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<CheckIn>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CheckIn>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return ownCheckInsOf(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is OwnCheckInsOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$ownCheckInsOfHash() => r'f3298859b165ee03931716a24d1bf64c5ec06f1b';

final class OwnCheckInsOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<CheckIn>>, (String, String)> {
  OwnCheckInsOfFamily._()
    : super(
        retry: noRetry,
        name: r'ownCheckInsOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  OwnCheckInsOfProvider call(String uid, String challengeId) =>
      OwnCheckInsOfProvider._(argument: (uid, challengeId), from: this);

  @override
  String toString() => r'ownCheckInsOfProvider';
}

/// Every check-in of the signed-in user in one challenge, by day.

@ProviderFor(myCheckIns)
final myCheckInsProvider = MyCheckInsFamily._();

/// Every check-in of the signed-in user in one challenge, by day.

final class MyCheckInsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CheckIn>>,
          AsyncValue<List<CheckIn>>,
          AsyncValue<List<CheckIn>>
        >
    with $Provider<AsyncValue<List<CheckIn>>> {
  /// Every check-in of the signed-in user in one challenge, by day.
  MyCheckInsProvider._({
    required MyCheckInsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'myCheckInsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myCheckInsHash();

  @override
  String toString() {
    return r'myCheckInsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<CheckIn>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<CheckIn>> create(Ref ref) {
    final argument = this.argument as String;
    return myCheckIns(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<CheckIn>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<CheckIn>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MyCheckInsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myCheckInsHash() => r'dea5845ac4088e37082146153b87159f78591757';

/// Every check-in of the signed-in user in one challenge, by day.

final class MyCheckInsFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<List<CheckIn>>, String> {
  MyCheckInsFamily._()
    : super(
        retry: null,
        name: r'myCheckInsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Every check-in of the signed-in user in one challenge, by day.

  MyCheckInsProvider call(String challengeId) =>
      MyCheckInsProvider._(argument: challengeId, from: this);

  @override
  String toString() => r'myCheckInsProvider';
}

@ProviderFor(recentCheckInsOf)
final recentCheckInsOfProvider = RecentCheckInsOfFamily._();

final class RecentCheckInsOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CheckIn>>,
          List<CheckIn>,
          Stream<List<CheckIn>>
        >
    with $FutureModifier<List<CheckIn>>, $StreamProvider<List<CheckIn>> {
  RecentCheckInsOfProvider._({
    required RecentCheckInsOfFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'recentCheckInsOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recentCheckInsOfHash();

  @override
  String toString() {
    return r'recentCheckInsOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<CheckIn>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CheckIn>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return recentCheckInsOf(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RecentCheckInsOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recentCheckInsOfHash() => r'faaec48c51e691254770e65192765f56e6a08b32';

final class RecentCheckInsOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<CheckIn>>, (String, String)> {
  RecentCheckInsOfFamily._()
    : super(
        retry: noRetry,
        name: r'recentCheckInsOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  RecentCheckInsOfProvider call(String uid, String challengeId) =>
      RecentCheckInsOfProvider._(argument: (uid, challengeId), from: this);

  @override
  String toString() => r'recentCheckInsOfProvider';
}

@ProviderFor(checkInOf)
final checkInOfProvider = CheckInOfFamily._();

final class CheckInOfProvider
    extends $FunctionalProvider<AsyncValue<CheckIn>, CheckIn, Stream<CheckIn>>
    with $FutureModifier<CheckIn>, $StreamProvider<CheckIn> {
  CheckInOfProvider._({
    required CheckInOfFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'checkInOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$checkInOfHash();

  @override
  String toString() {
    return r'checkInOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<CheckIn> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<CheckIn> create(Ref ref) {
    final argument = this.argument as (String, String);
    return checkInOf(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is CheckInOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$checkInOfHash() => r'2919c9377e76a0ad1c9d6315c8807017571fc6af';

final class CheckInOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<CheckIn>, (String, String)> {
  CheckInOfFamily._()
    : super(
        retry: noRetry,
        name: r'checkInOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CheckInOfProvider call(String uid, String id) =>
      CheckInOfProvider._(argument: (uid, id), from: this);

  @override
  String toString() => r'checkInOfProvider';
}

@ProviderFor(checkIn)
final checkInProvider = CheckInFamily._();

final class CheckInProvider
    extends
        $FunctionalProvider<
          AsyncValue<CheckIn>,
          AsyncValue<CheckIn>,
          AsyncValue<CheckIn>
        >
    with $Provider<AsyncValue<CheckIn>> {
  CheckInProvider._({
    required CheckInFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'checkInProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$checkInHash();

  @override
  String toString() {
    return r'checkInProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<CheckIn>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<CheckIn> create(Ref ref) {
    final argument = this.argument as String;
    return checkIn(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<CheckIn> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<CheckIn>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CheckInProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$checkInHash() => r'2c63ba13ccfd4d9211ca2cc5d3f9c83cc28c41dc';

final class CheckInFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<CheckIn>, String> {
  CheckInFamily._()
    : super(
        retry: null,
        name: r'checkInProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CheckInProvider call(String id) =>
      CheckInProvider._(argument: id, from: this);

  @override
  String toString() => r'checkInProvider';
}

/// The check-ins whose approval was celebrated already, per account.

@ProviderFor(celebratedCheckIns)
final celebratedCheckInsProvider = CelebratedCheckInsProvider._();

/// The check-ins whose approval was celebrated already, per account.

final class CelebratedCheckInsProvider
    extends $FunctionalProvider<Set<String>, Set<String>, Set<String>>
    with $Provider<Set<String>> {
  /// The check-ins whose approval was celebrated already, per account.
  CelebratedCheckInsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'celebratedCheckInsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$celebratedCheckInsHash();

  @$internal
  @override
  $ProviderElement<Set<String>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Set<String> create(Ref ref) {
    return celebratedCheckIns(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$celebratedCheckInsHash() =>
    r'9eb62d1405e46eb44fdcf6968b75fabe4f2d4568';

@ProviderFor(todayCards)
final todayCardsProvider = TodayCardsProvider._();

final class TodayCardsProvider
    extends
        $FunctionalProvider<
          List<TodayEntry>,
          List<TodayEntry>,
          List<TodayEntry>
        >
    with $Provider<List<TodayEntry>> {
  TodayCardsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayCardsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayCardsHash();

  @$internal
  @override
  $ProviderElement<List<TodayEntry>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<TodayEntry> create(Ref ref) {
    return todayCards(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TodayEntry> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TodayEntry>>(value),
    );
  }
}

String _$todayCardsHash() => r'fa98dfa0046f33699a9622bbbb57f0f0bbde3360';

/// Check-ins of earlier days that ask for more proof or can be appealed, the
/// most urgent first. Today's is on its card.

@ProviderFor(needsMyAnswer)
final needsMyAnswerProvider = NeedsMyAnswerProvider._();

/// Check-ins of earlier days that ask for more proof or can be appealed, the
/// most urgent first. Today's is on its card.

final class NeedsMyAnswerProvider
    extends
        $FunctionalProvider<
          List<OpenQuestion>,
          List<OpenQuestion>,
          List<OpenQuestion>
        >
    with $Provider<List<OpenQuestion>> {
  /// Check-ins of earlier days that ask for more proof or can be appealed, the
  /// most urgent first. Today's is on its card.
  NeedsMyAnswerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'needsMyAnswerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$needsMyAnswerHash();

  @$internal
  @override
  $ProviderElement<List<OpenQuestion>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<OpenQuestion> create(Ref ref) {
    return needsMyAnswer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<OpenQuestion> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<OpenQuestion>>(value),
    );
  }
}

String _$needsMyAnswerHash() => r'37c9ec83993d4338b09d2fc94b6d6dc0dcedfc80';

/// Everybody's check-ins in a challenge, page by page. Not live: refreshed by
/// pulling and after every change of one's own.

@ProviderFor(FeedOf)
final feedOfProvider = FeedOfFamily._();

/// Everybody's check-ins in a challenge, page by page. Not live: refreshed by
/// pulling and after every change of one's own.
final class FeedOfProvider extends $AsyncNotifierProvider<FeedOf, Feed> {
  /// Everybody's check-ins in a challenge, page by page. Not live: refreshed by
  /// pulling and after every change of one's own.
  FeedOfProvider._({
    required FeedOfFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'feedOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$feedOfHash();

  @override
  String toString() {
    return r'feedOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  FeedOf create() => FeedOf();

  @override
  bool operator ==(Object other) {
    return other is FeedOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$feedOfHash() => r'ab68cc665738b74d004acc7244f94cda2b0f6100';

/// Everybody's check-ins in a challenge, page by page. Not live: refreshed by
/// pulling and after every change of one's own.

final class FeedOfFamily extends $Family
    with
        $ClassFamilyOverride<
          FeedOf,
          AsyncValue<Feed>,
          Feed,
          FutureOr<Feed>,
          (String, String)
        > {
  FeedOfFamily._()
    : super(
        retry: noRetry,
        name: r'feedOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Everybody's check-ins in a challenge, page by page. Not live: refreshed by
  /// pulling and after every change of one's own.

  FeedOfProvider call(String uid, String challengeId) =>
      FeedOfProvider._(argument: (uid, challengeId), from: this);

  @override
  String toString() => r'feedOfProvider';
}

/// Everybody's check-ins in a challenge, page by page. Not live: refreshed by
/// pulling and after every change of one's own.

abstract class _$FeedOf extends $AsyncNotifier<Feed> {
  late final _$args = ref.$arg as (String, String);
  String get uid => _$args.$1;
  String get challengeId => _$args.$2;

  FutureOr<Feed> build(String uid, String challengeId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Feed>, Feed>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Feed>, Feed>,
              AsyncValue<Feed>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}

@ProviderFor(feed)
final feedProvider = FeedFamily._();

final class FeedProvider
    extends
        $FunctionalProvider<
          AsyncValue<Feed>,
          AsyncValue<Feed>,
          AsyncValue<Feed>
        >
    with $Provider<AsyncValue<Feed>> {
  FeedProvider._({
    required FeedFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'feedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$feedHash();

  @override
  String toString() {
    return r'feedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<Feed>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<Feed> create(Ref ref) {
    final argument = this.argument as String;
    return feed(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Feed> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Feed>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FeedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$feedHash() => r'95a9b5cd5f7a93ca1e8e4956ad5f325dbf45b49c';

final class FeedFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<Feed>, String> {
  FeedFamily._()
    : super(
        retry: null,
        name: r'feedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FeedProvider call(String challengeId) =>
      FeedProvider._(argument: challengeId, from: this);

  @override
  String toString() => r'feedProvider';
}

@ProviderFor(proofMediaOf)
final proofMediaOfProvider = ProofMediaOfFamily._();

final class ProofMediaOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProofMedia>>,
          List<ProofMedia>,
          Stream<List<ProofMedia>>
        >
    with $FutureModifier<List<ProofMedia>>, $StreamProvider<List<ProofMedia>> {
  ProofMediaOfProvider._({
    required ProofMediaOfFamily super.from,
    required (String, String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'proofMediaOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$proofMediaOfHash();

  @override
  String toString() {
    return r'proofMediaOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<ProofMedia>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ProofMedia>> create(Ref ref) {
    final argument = this.argument as (String, String, String);
    return proofMediaOf(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is ProofMediaOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$proofMediaOfHash() => r'cc5f4f8068b7ee2647da3fe1bde5ca1d21ae5747';

final class ProofMediaOfFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<ProofMedia>>,
          (String, String, String)
        > {
  ProofMediaOfFamily._()
    : super(
        retry: noRetry,
        name: r'proofMediaOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ProofMediaOfProvider call(String uid, String challengeId, String checkInId) =>
      ProofMediaOfProvider._(
        argument: (uid, challengeId, checkInId),
        from: this,
      );

  @override
  String toString() => r'proofMediaOfProvider';
}

/// What is known about the photos of a check-in.

@ProviderFor(proofMedia)
final proofMediaProvider = ProofMediaFamily._();

/// What is known about the photos of a check-in.

final class ProofMediaProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProofMedia>>,
          AsyncValue<List<ProofMedia>>,
          AsyncValue<List<ProofMedia>>
        >
    with $Provider<AsyncValue<List<ProofMedia>>> {
  /// What is known about the photos of a check-in.
  ProofMediaProvider._({
    required ProofMediaFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'proofMediaProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$proofMediaHash();

  @override
  String toString() {
    return r'proofMediaProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ProofMedia>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ProofMedia>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return proofMedia(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ProofMedia>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<ProofMedia>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ProofMediaProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$proofMediaHash() => r'0c36156344dd02ccaea8089f6d39d6f881c1acd2';

/// What is known about the photos of a check-in.

final class ProofMediaFamily extends $Family
    with
        $FunctionalFamilyOverride<
          AsyncValue<List<ProofMedia>>,
          (String, String)
        > {
  ProofMediaFamily._()
    : super(
        retry: null,
        name: r'proofMediaProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What is known about the photos of a check-in.

  ProofMediaProvider call(String challengeId, String checkInId) =>
      ProofMediaProvider._(argument: (challengeId, checkInId), from: this);

  @override
  String toString() => r'proofMediaProvider';
}
