// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reviews_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(reviewQueueOf)
final reviewQueueOfProvider = ReviewQueueOfFamily._();

final class ReviewQueueOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CheckIn>>,
          List<CheckIn>,
          Stream<List<CheckIn>>
        >
    with $FutureModifier<List<CheckIn>>, $StreamProvider<List<CheckIn>> {
  ReviewQueueOfProvider._({
    required ReviewQueueOfFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'reviewQueueOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reviewQueueOfHash();

  @override
  String toString() {
    return r'reviewQueueOfProvider'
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
    return reviewQueueOf(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ReviewQueueOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reviewQueueOfHash() => r'9e2965b83258f97a11f8ecfcb51c36a3b2bec5f6';

final class ReviewQueueOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<CheckIn>>, (String, String)> {
  ReviewQueueOfFamily._()
    : super(
        retry: noRetry,
        name: r'reviewQueueOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ReviewQueueOfProvider call(String uid, String challengeId) =>
      ReviewQueueOfProvider._(argument: (uid, challengeId), from: this);

  @override
  String toString() => r'reviewQueueOfProvider';
}

/// What the signed-in moderator can decide now, the most urgent first. Without
/// their own check-ins, and without those whose time is up: the scheduler
/// settles them.

@ProviderFor(reviewQueue)
final reviewQueueProvider = ReviewQueueFamily._();

/// What the signed-in moderator can decide now, the most urgent first. Without
/// their own check-ins, and without those whose time is up: the scheduler
/// settles them.

final class ReviewQueueProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CheckIn>>,
          AsyncValue<List<CheckIn>>,
          AsyncValue<List<CheckIn>>
        >
    with $Provider<AsyncValue<List<CheckIn>>> {
  /// What the signed-in moderator can decide now, the most urgent first. Without
  /// their own check-ins, and without those whose time is up: the scheduler
  /// settles them.
  ReviewQueueProvider._({
    required ReviewQueueFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'reviewQueueProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reviewQueueHash();

  @override
  String toString() {
    return r'reviewQueueProvider'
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
    return reviewQueue(ref, argument);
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
    return other is ReviewQueueProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reviewQueueHash() => r'abf5be68d5f06bf82f0a91887aa44bd10ee454ee';

/// What the signed-in moderator can decide now, the most urgent first. Without
/// their own check-ins, and without those whose time is up: the scheduler
/// settles them.

final class ReviewQueueFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<List<CheckIn>>, String> {
  ReviewQueueFamily._()
    : super(
        retry: null,
        name: r'reviewQueueProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the signed-in moderator can decide now, the most urgent first. Without
  /// their own check-ins, and without those whose time is up: the scheduler
  /// settles them.

  ReviewQueueProvider call(String challengeId) =>
      ReviewQueueProvider._(argument: challengeId, from: this);

  @override
  String toString() => r'reviewQueueProvider';
}

@ProviderFor(pendingReviewCount)
final pendingReviewCountProvider = PendingReviewCountFamily._();

final class PendingReviewCountProvider
    extends
        $FunctionalProvider<AsyncValue<int>, AsyncValue<int>, AsyncValue<int>>
    with $Provider<AsyncValue<int>> {
  PendingReviewCountProvider._({
    required PendingReviewCountFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'pendingReviewCountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pendingReviewCountHash();

  @override
  String toString() {
    return r'pendingReviewCountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<int>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<int> create(Ref ref) {
    final argument = this.argument as String;
    return pendingReviewCount(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<int>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PendingReviewCountProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pendingReviewCountHash() =>
    r'8166ea8bd3607663bf5d3194b0a88f4b50345b7f';

final class PendingReviewCountFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<int>, String> {
  PendingReviewCountFamily._()
    : super(
        retry: null,
        name: r'pendingReviewCountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PendingReviewCountProvider call(String challengeId) =>
      PendingReviewCountProvider._(argument: challengeId, from: this);

  @override
  String toString() => r'pendingReviewCountProvider';
}

/// The running challenges the signed-in user moderates.

@ProviderFor(moderatedChallenges)
final moderatedChallengesProvider = ModeratedChallengesProvider._();

/// The running challenges the signed-in user moderates.

final class ModeratedChallengesProvider
    extends
        $FunctionalProvider<List<Challenge>, List<Challenge>, List<Challenge>>
    with $Provider<List<Challenge>> {
  /// The running challenges the signed-in user moderates.
  ModeratedChallengesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'moderatedChallengesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$moderatedChallengesHash();

  @$internal
  @override
  $ProviderElement<List<Challenge>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Challenge> create(Ref ref) {
    return moderatedChallenges(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Challenge> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Challenge>>(value),
    );
  }
}

String _$moderatedChallengesHash() =>
    r'ecc41126111b6d786d8227a4b4f684856cdf46b1';

@ProviderFor(reviewHistoryOf)
final reviewHistoryOfProvider = ReviewHistoryOfFamily._();

final class ReviewHistoryOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CheckInReview>>,
          List<CheckInReview>,
          Stream<List<CheckInReview>>
        >
    with
        $FutureModifier<List<CheckInReview>>,
        $StreamProvider<List<CheckInReview>> {
  ReviewHistoryOfProvider._({
    required ReviewHistoryOfFamily super.from,
    required (String, String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'reviewHistoryOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reviewHistoryOfHash();

  @override
  String toString() {
    return r'reviewHistoryOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<CheckInReview>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CheckInReview>> create(Ref ref) {
    final argument = this.argument as (String, String, String);
    return reviewHistoryOf(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is ReviewHistoryOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reviewHistoryOfHash() => r'387ba7e5ce4da749c085d711cf7ad983352ddb6c';

final class ReviewHistoryOfFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<CheckInReview>>,
          (String, String, String)
        > {
  ReviewHistoryOfFamily._()
    : super(
        retry: noRetry,
        name: r'reviewHistoryOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ReviewHistoryOfProvider call(
    String uid,
    String challengeId,
    String checkInId,
  ) => ReviewHistoryOfProvider._(
    argument: (uid, challengeId, checkInId),
    from: this,
  );

  @override
  String toString() => r'reviewHistoryOfProvider';
}

/// Every decision about a check-in, oldest first.

@ProviderFor(reviewHistory)
final reviewHistoryProvider = ReviewHistoryFamily._();

/// Every decision about a check-in, oldest first.

final class ReviewHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CheckInReview>>,
          AsyncValue<List<CheckInReview>>,
          AsyncValue<List<CheckInReview>>
        >
    with $Provider<AsyncValue<List<CheckInReview>>> {
  /// Every decision about a check-in, oldest first.
  ReviewHistoryProvider._({
    required ReviewHistoryFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'reviewHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reviewHistoryHash();

  @override
  String toString() {
    return r'reviewHistoryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<CheckInReview>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<CheckInReview>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return reviewHistory(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<CheckInReview>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<CheckInReview>>>(
        value,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReviewHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reviewHistoryHash() => r'ad77fba22cc220f67465324423a28b22c23f3833';

/// Every decision about a check-in, oldest first.

final class ReviewHistoryFamily extends $Family
    with
        $FunctionalFamilyOverride<
          AsyncValue<List<CheckInReview>>,
          (String, String)
        > {
  ReviewHistoryFamily._()
    : super(
        retry: null,
        name: r'reviewHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Every decision about a check-in, oldest first.

  ReviewHistoryProvider call(String challengeId, String checkInId) =>
      ReviewHistoryProvider._(argument: (challengeId, checkInId), from: this);

  @override
  String toString() => r'reviewHistoryProvider';
}
