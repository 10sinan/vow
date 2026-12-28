// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reaction_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Shows a reaction at once and takes it back if the server refuses it
/// (modules/badges-comments §8.3).

@ProviderFor(ReactionController)
final reactionControllerProvider = ReactionControllerFamily._();

/// Shows a reaction at once and takes it back if the server refuses it
/// (modules/badges-comments §8.3).
final class ReactionControllerProvider
    extends $NotifierProvider<ReactionController, ChosenReaction?> {
  /// Shows a reaction at once and takes it back if the server refuses it
  /// (modules/badges-comments §8.3).
  ReactionControllerProvider._({
    required ReactionControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'reactionControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reactionControllerHash();

  @override
  String toString() {
    return r'reactionControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ReactionController create() => ReactionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChosenReaction? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChosenReaction?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReactionControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reactionControllerHash() =>
    r'2e8344729cde0838dafef17fb19963c4ec2128f1';

/// Shows a reaction at once and takes it back if the server refuses it
/// (modules/badges-comments §8.3).

final class ReactionControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ReactionController,
          ChosenReaction?,
          ChosenReaction?,
          ChosenReaction?,
          String
        > {
  ReactionControllerFamily._()
    : super(
        retry: null,
        name: r'reactionControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Shows a reaction at once and takes it back if the server refuses it
  /// (modules/badges-comments §8.3).

  ReactionControllerProvider call(String checkInId) =>
      ReactionControllerProvider._(argument: checkInId, from: this);

  @override
  String toString() => r'reactionControllerProvider';
}

/// Shows a reaction at once and takes it back if the server refuses it
/// (modules/badges-comments §8.3).

abstract class _$ReactionController extends $Notifier<ChosenReaction?> {
  late final _$args = ref.$arg as String;
  String get checkInId => _$args;

  ChosenReaction? build(String checkInId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ChosenReaction?, ChosenReaction?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ChosenReaction?, ChosenReaction?>,
              ChosenReaction?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
