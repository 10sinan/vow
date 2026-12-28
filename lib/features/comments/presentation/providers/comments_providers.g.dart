// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comments_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(commentsOf)
final commentsOfProvider = CommentsOfFamily._();

final class CommentsOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<CommentPage>,
          CommentPage,
          Stream<CommentPage>
        >
    with $FutureModifier<CommentPage>, $StreamProvider<CommentPage> {
  CommentsOfProvider._({
    required CommentsOfFamily super.from,
    required (String, String, String, int) super.argument,
  }) : super(
         retry: noRetry,
         name: r'commentsOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$commentsOfHash();

  @override
  String toString() {
    return r'commentsOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<CommentPage> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<CommentPage> create(Ref ref) {
    final argument = this.argument as (String, String, String, int);
    return commentsOf(ref, argument.$1, argument.$2, argument.$3, argument.$4);
  }

  @override
  bool operator ==(Object other) {
    return other is CommentsOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$commentsOfHash() => r'68b8f1e9f08b61268c9e0af5a22c92fe45dcc61e';

final class CommentsOfFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<CommentPage>,
          (String, String, String, int)
        > {
  CommentsOfFamily._()
    : super(
        retry: noRetry,
        name: r'commentsOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CommentsOfProvider call(
    String uid,
    String challengeId,
    String checkInId,
    int limit,
  ) => CommentsOfProvider._(
    argument: (uid, challengeId, checkInId, limit),
    from: this,
  );

  @override
  String toString() => r'commentsOfProvider';
}

/// The latest [limit] comments below a check-in, live. All of them, so that
/// one that is taken away disappears wherever it was.

@ProviderFor(comments)
final commentsProvider = CommentsFamily._();

/// The latest [limit] comments below a check-in, live. All of them, so that
/// one that is taken away disappears wherever it was.

final class CommentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<CommentPage>,
          AsyncValue<CommentPage>,
          AsyncValue<CommentPage>
        >
    with $Provider<AsyncValue<CommentPage>> {
  /// The latest [limit] comments below a check-in, live. All of them, so that
  /// one that is taken away disappears wherever it was.
  CommentsProvider._({
    required CommentsFamily super.from,
    required (String, String, int) super.argument,
  }) : super(
         retry: null,
         name: r'commentsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$commentsHash();

  @override
  String toString() {
    return r'commentsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<CommentPage>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<CommentPage> create(Ref ref) {
    final argument = this.argument as (String, String, int);
    return comments(ref, argument.$1, argument.$2, argument.$3);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<CommentPage> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<CommentPage>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CommentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$commentsHash() => r'54be3f385a66951234ad7b78738543510ca63b7d';

/// The latest [limit] comments below a check-in, live. All of them, so that
/// one that is taken away disappears wherever it was.

final class CommentsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          AsyncValue<CommentPage>,
          (String, String, int)
        > {
  CommentsFamily._()
    : super(
        retry: null,
        name: r'commentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The latest [limit] comments below a check-in, live. All of them, so that
  /// one that is taken away disappears wherever it was.

  CommentsProvider call(String challengeId, String checkInId, int limit) =>
      CommentsProvider._(argument: (challengeId, checkInId, limit), from: this);

  @override
  String toString() => r'commentsProvider';
}

/// Sends a comment. Returns the outcome, or `null` if it was ignored because
/// another one is on its way or nobody is signed in.

@ProviderFor(CommentSender)
final commentSenderProvider = CommentSenderFamily._();

/// Sends a comment. Returns the outcome, or `null` if it was ignored because
/// another one is on its way or nobody is signed in.
final class CommentSenderProvider
    extends $NotifierProvider<CommentSender, AsyncValue<void>> {
  /// Sends a comment. Returns the outcome, or `null` if it was ignored because
  /// another one is on its way or nobody is signed in.
  CommentSenderProvider._({
    required CommentSenderFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'commentSenderProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$commentSenderHash();

  @override
  String toString() {
    return r'commentSenderProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CommentSender create() => CommentSender();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CommentSenderProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$commentSenderHash() => r'6f99face75cbd75a82876d7f7d405755036efde9';

/// Sends a comment. Returns the outcome, or `null` if it was ignored because
/// another one is on its way or nobody is signed in.

final class CommentSenderFamily extends $Family
    with
        $ClassFamilyOverride<
          CommentSender,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  CommentSenderFamily._()
    : super(
        retry: null,
        name: r'commentSenderProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Sends a comment. Returns the outcome, or `null` if it was ignored because
  /// another one is on its way or nobody is signed in.

  CommentSenderProvider call(String checkInId) =>
      CommentSenderProvider._(argument: checkInId, from: this);

  @override
  String toString() => r'commentSenderProvider';
}

/// Sends a comment. Returns the outcome, or `null` if it was ignored because
/// another one is on its way or nobody is signed in.

abstract class _$CommentSender extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get checkInId => _$args;

  AsyncValue<void> build(String checkInId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// Takes comments of one check-in away, one at a time.

@ProviderFor(CommentRemover)
final commentRemoverProvider = CommentRemoverFamily._();

/// Takes comments of one check-in away, one at a time.
final class CommentRemoverProvider
    extends $NotifierProvider<CommentRemover, AsyncValue<void>> {
  /// Takes comments of one check-in away, one at a time.
  CommentRemoverProvider._({
    required CommentRemoverFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'commentRemoverProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$commentRemoverHash();

  @override
  String toString() {
    return r'commentRemoverProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CommentRemover create() => CommentRemover();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CommentRemoverProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$commentRemoverHash() => r'1798dbe228b28e756470a8eae924b794c06cb8a7';

/// Takes comments of one check-in away, one at a time.

final class CommentRemoverFamily extends $Family
    with
        $ClassFamilyOverride<
          CommentRemover,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  CommentRemoverFamily._()
    : super(
        retry: null,
        name: r'commentRemoverProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Takes comments of one check-in away, one at a time.

  CommentRemoverProvider call(String checkInId) =>
      CommentRemoverProvider._(argument: checkInId, from: this);

  @override
  String toString() => r'commentRemoverProvider';
}

/// Takes comments of one check-in away, one at a time.

abstract class _$CommentRemover extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get checkInId => _$args;

  AsyncValue<void> build(String checkInId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
