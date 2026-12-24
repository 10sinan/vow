// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'challenges_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(currentChallengesOf)
final currentChallengesOfProvider = CurrentChallengesOfFamily._();

final class CurrentChallengesOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Challenge>>,
          List<Challenge>,
          Stream<List<Challenge>>
        >
    with $FutureModifier<List<Challenge>>, $StreamProvider<List<Challenge>> {
  CurrentChallengesOfProvider._({
    required CurrentChallengesOfFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'currentChallengesOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$currentChallengesOfHash();

  @override
  String toString() {
    return r'currentChallengesOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Challenge>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Challenge>> create(Ref ref) {
    final argument = this.argument as String;
    return currentChallengesOf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CurrentChallengesOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$currentChallengesOfHash() =>
    r'042e59cf15a44f83a9184b851e210d359499fb1e';

final class CurrentChallengesOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Challenge>>, String> {
  CurrentChallengesOfFamily._()
    : super(
        retry: noRetry,
        name: r'currentChallengesOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CurrentChallengesOfProvider call(String uid) =>
      CurrentChallengesOfProvider._(argument: uid, from: this);

  @override
  String toString() => r'currentChallengesOfProvider';
}

/// Active, frozen and pending challenges of the signed-in user: the single
/// stream behind the lists, the home screen and shared challenges.

@ProviderFor(myChallenges)
final myChallengesProvider = MyChallengesProvider._();

/// Active, frozen and pending challenges of the signed-in user: the single
/// stream behind the lists, the home screen and shared challenges.

final class MyChallengesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Challenge>>,
          AsyncValue<List<Challenge>>,
          AsyncValue<List<Challenge>>
        >
    with $Provider<AsyncValue<List<Challenge>>> {
  /// Active, frozen and pending challenges of the signed-in user: the single
  /// stream behind the lists, the home screen and shared challenges.
  MyChallengesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myChallengesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myChallengesHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Challenge>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Challenge>> create(Ref ref) {
    return myChallenges(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Challenge>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Challenge>>>(value),
    );
  }
}

String _$myChallengesHash() => r'4bb4dab1020b61b832766356a4f258bd2dbc81ba';

@ProviderFor(draftsOf)
final draftsOfProvider = DraftsOfFamily._();

final class DraftsOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Challenge>>,
          List<Challenge>,
          Stream<List<Challenge>>
        >
    with $FutureModifier<List<Challenge>>, $StreamProvider<List<Challenge>> {
  DraftsOfProvider._({
    required DraftsOfFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'draftsOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$draftsOfHash();

  @override
  String toString() {
    return r'draftsOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Challenge>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Challenge>> create(Ref ref) {
    final argument = this.argument as String;
    return draftsOf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DraftsOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$draftsOfHash() => r'd96f3b999a92b6da99c94d6a08b9f0aec75a082a';

final class DraftsOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Challenge>>, String> {
  DraftsOfFamily._()
    : super(
        retry: noRetry,
        name: r'draftsOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DraftsOfProvider call(String uid) =>
      DraftsOfProvider._(argument: uid, from: this);

  @override
  String toString() => r'draftsOfProvider';
}

@ProviderFor(myDrafts)
final myDraftsProvider = MyDraftsProvider._();

final class MyDraftsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Challenge>>,
          AsyncValue<List<Challenge>>,
          AsyncValue<List<Challenge>>
        >
    with $Provider<AsyncValue<List<Challenge>>> {
  MyDraftsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myDraftsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myDraftsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Challenge>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Challenge>> create(Ref ref) {
    return myDrafts(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Challenge>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Challenge>>>(value),
    );
  }
}

String _$myDraftsHash() => r'c2e134481d3902e748764b4eeeb5d7f9a91b8fd9';

@ProviderFor(pendingInvitesOf)
final pendingInvitesOfProvider = PendingInvitesOfFamily._();

final class PendingInvitesOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChallengeInvite>>,
          List<ChallengeInvite>,
          Stream<List<ChallengeInvite>>
        >
    with
        $FutureModifier<List<ChallengeInvite>>,
        $StreamProvider<List<ChallengeInvite>> {
  PendingInvitesOfProvider._({
    required PendingInvitesOfFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'pendingInvitesOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pendingInvitesOfHash();

  @override
  String toString() {
    return r'pendingInvitesOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ChallengeInvite>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ChallengeInvite>> create(Ref ref) {
    final argument = this.argument as String;
    return pendingInvitesOf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PendingInvitesOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pendingInvitesOfHash() => r'24d354d8fc54f2e5e24a439365e2ac393677583f';

final class PendingInvitesOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ChallengeInvite>>, String> {
  PendingInvitesOfFamily._()
    : super(
        retry: noRetry,
        name: r'pendingInvitesOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PendingInvitesOfProvider call(String uid) =>
      PendingInvitesOfProvider._(argument: uid, from: this);

  @override
  String toString() => r'pendingInvitesOfProvider';
}

@ProviderFor(pendingInvites)
final pendingInvitesProvider = PendingInvitesProvider._();

final class PendingInvitesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChallengeInvite>>,
          AsyncValue<List<ChallengeInvite>>,
          AsyncValue<List<ChallengeInvite>>
        >
    with $Provider<AsyncValue<List<ChallengeInvite>>> {
  PendingInvitesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingInvitesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingInvitesHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ChallengeInvite>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ChallengeInvite>> create(Ref ref) {
    return pendingInvites(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ChallengeInvite>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<ChallengeInvite>>>(
        value,
      ),
    );
  }
}

String _$pendingInvitesHash() => r'3faf6d3d0d26a3ffbbb036ae3244849ebd52b71c';

/// Badge on the Challenges tab.

@ProviderFor(pendingInviteCount)
final pendingInviteCountProvider = PendingInviteCountProvider._();

/// Badge on the Challenges tab.

final class PendingInviteCountProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Badge on the Challenges tab.
  PendingInviteCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingInviteCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingInviteCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return pendingInviteCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$pendingInviteCountHash() =>
    r'ad8b103d02407f1ccf135568d7371aa53a600b87';

/// Challenges the signed-in user and [uid] are both in.

@ProviderFor(sharedChallenges)
final sharedChallengesProvider = SharedChallengesFamily._();

/// Challenges the signed-in user and [uid] are both in.

final class SharedChallengesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Challenge>>,
          AsyncValue<List<Challenge>>,
          AsyncValue<List<Challenge>>
        >
    with $Provider<AsyncValue<List<Challenge>>> {
  /// Challenges the signed-in user and [uid] are both in.
  SharedChallengesProvider._({
    required SharedChallengesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'sharedChallengesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sharedChallengesHash();

  @override
  String toString() {
    return r'sharedChallengesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Challenge>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Challenge>> create(Ref ref) {
    final argument = this.argument as String;
    return sharedChallenges(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Challenge>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Challenge>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SharedChallengesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sharedChallengesHash() => r'9d2893045468084b401eea97b1031690369b100c';

/// Challenges the signed-in user and [uid] are both in.

final class SharedChallengesFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<List<Challenge>>, String> {
  SharedChallengesFamily._()
    : super(
        retry: null,
        name: r'sharedChallengesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Challenges the signed-in user and [uid] are both in.

  SharedChallengesProvider call(String uid) =>
      SharedChallengesProvider._(argument: uid, from: this);

  @override
  String toString() => r'sharedChallengesProvider';
}

@ProviderFor(challengeOf)
final challengeOfProvider = ChallengeOfFamily._();

final class ChallengeOfProvider
    extends
        $FunctionalProvider<AsyncValue<Challenge>, Challenge, Stream<Challenge>>
    with $FutureModifier<Challenge>, $StreamProvider<Challenge> {
  ChallengeOfProvider._({
    required ChallengeOfFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'challengeOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$challengeOfHash();

  @override
  String toString() {
    return r'challengeOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<Challenge> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Challenge> create(Ref ref) {
    final argument = this.argument as (String, String);
    return challengeOf(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ChallengeOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$challengeOfHash() => r'b3c0ebd5ef295eb43076f0d1de44c408915ac4c5';

final class ChallengeOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Challenge>, (String, String)> {
  ChallengeOfFamily._()
    : super(
        retry: noRetry,
        name: r'challengeOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChallengeOfProvider call(String uid, String id) =>
      ChallengeOfProvider._(argument: (uid, id), from: this);

  @override
  String toString() => r'challengeOfProvider';
}

@ProviderFor(challenge)
final challengeProvider = ChallengeFamily._();

final class ChallengeProvider
    extends
        $FunctionalProvider<
          AsyncValue<Challenge>,
          AsyncValue<Challenge>,
          AsyncValue<Challenge>
        >
    with $Provider<AsyncValue<Challenge>> {
  ChallengeProvider._({
    required ChallengeFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'challengeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$challengeHash();

  @override
  String toString() {
    return r'challengeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<Challenge>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<Challenge> create(Ref ref) {
    final argument = this.argument as String;
    return challenge(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Challenge> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Challenge>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChallengeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$challengeHash() => r'1854ca922d6cad070b7f069169399c21408d7cf4';

final class ChallengeFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<Challenge>, String> {
  ChallengeFamily._()
    : super(
        retry: null,
        name: r'challengeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChallengeProvider call(String id) =>
      ChallengeProvider._(argument: id, from: this);

  @override
  String toString() => r'challengeProvider';
}

@ProviderFor(participantsOf)
final participantsOfProvider = ParticipantsOfFamily._();

final class ParticipantsOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChallengeParticipant>>,
          List<ChallengeParticipant>,
          Stream<List<ChallengeParticipant>>
        >
    with
        $FutureModifier<List<ChallengeParticipant>>,
        $StreamProvider<List<ChallengeParticipant>> {
  ParticipantsOfProvider._({
    required ParticipantsOfFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'participantsOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$participantsOfHash();

  @override
  String toString() {
    return r'participantsOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<ChallengeParticipant>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ChallengeParticipant>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return participantsOf(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ParticipantsOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$participantsOfHash() => r'eac4e86a1bcf511a1c7289a6e1db4d3bfb080eba';

final class ParticipantsOfFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<ChallengeParticipant>>,
          (String, String)
        > {
  ParticipantsOfFamily._()
    : super(
        retry: noRetry,
        name: r'participantsOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ParticipantsOfProvider call(String uid, String id) =>
      ParticipantsOfProvider._(argument: (uid, id), from: this);

  @override
  String toString() => r'participantsOfProvider';
}

@ProviderFor(participants)
final participantsProvider = ParticipantsFamily._();

final class ParticipantsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChallengeParticipant>>,
          AsyncValue<List<ChallengeParticipant>>,
          AsyncValue<List<ChallengeParticipant>>
        >
    with $Provider<AsyncValue<List<ChallengeParticipant>>> {
  ParticipantsProvider._({
    required ParticipantsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'participantsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$participantsHash();

  @override
  String toString() {
    return r'participantsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ChallengeParticipant>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ChallengeParticipant>> create(Ref ref) {
    final argument = this.argument as String;
    return participants(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ChallengeParticipant>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<List<ChallengeParticipant>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ParticipantsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$participantsHash() => r'4a467e48e3132002e7389209d068c2db1ef669a8';

final class ParticipantsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          AsyncValue<List<ChallengeParticipant>>,
          String
        > {
  ParticipantsFamily._()
    : super(
        retry: null,
        name: r'participantsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ParticipantsProvider call(String id) =>
      ParticipantsProvider._(argument: id, from: this);

  @override
  String toString() => r'participantsProvider';
}

@ProviderFor(sentInvitesOf)
final sentInvitesOfProvider = SentInvitesOfFamily._();

final class SentInvitesOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChallengeInvite>>,
          List<ChallengeInvite>,
          Stream<List<ChallengeInvite>>
        >
    with
        $FutureModifier<List<ChallengeInvite>>,
        $StreamProvider<List<ChallengeInvite>> {
  SentInvitesOfProvider._({
    required SentInvitesOfFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'sentInvitesOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sentInvitesOfHash();

  @override
  String toString() {
    return r'sentInvitesOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<ChallengeInvite>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ChallengeInvite>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return sentInvitesOf(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is SentInvitesOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sentInvitesOfHash() => r'1f4225326151a8c75b6466b0701e8db712075dfc';

final class SentInvitesOfFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<ChallengeInvite>>,
          (String, String)
        > {
  SentInvitesOfFamily._()
    : super(
        retry: noRetry,
        name: r'sentInvitesOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SentInvitesOfProvider call(String uid, String id) =>
      SentInvitesOfProvider._(argument: (uid, id), from: this);

  @override
  String toString() => r'sentInvitesOfProvider';
}

/// Every invite of a challenge the signed-in user owns.

@ProviderFor(sentInvites)
final sentInvitesProvider = SentInvitesFamily._();

/// Every invite of a challenge the signed-in user owns.

final class SentInvitesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChallengeInvite>>,
          AsyncValue<List<ChallengeInvite>>,
          AsyncValue<List<ChallengeInvite>>
        >
    with $Provider<AsyncValue<List<ChallengeInvite>>> {
  /// Every invite of a challenge the signed-in user owns.
  SentInvitesProvider._({
    required SentInvitesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'sentInvitesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sentInvitesHash();

  @override
  String toString() {
    return r'sentInvitesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ChallengeInvite>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ChallengeInvite>> create(Ref ref) {
    final argument = this.argument as String;
    return sentInvites(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ChallengeInvite>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<ChallengeInvite>>>(
        value,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SentInvitesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sentInvitesHash() => r'eac2b5c1c3b97f7dbe27838402a3126cc6748b4b';

/// Every invite of a challenge the signed-in user owns.

final class SentInvitesFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<List<ChallengeInvite>>, String> {
  SentInvitesFamily._()
    : super(
        retry: null,
        name: r'sentInvitesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Every invite of a challenge the signed-in user owns.

  SentInvitesProvider call(String id) =>
      SentInvitesProvider._(argument: id, from: this);

  @override
  String toString() => r'sentInvitesProvider';
}

@ProviderFor(categories)
final categoriesProvider = CategoriesProvider._();

final class CategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChallengeCategory>>,
          List<ChallengeCategory>,
          Stream<List<ChallengeCategory>>
        >
    with
        $FutureModifier<List<ChallengeCategory>>,
        $StreamProvider<List<ChallengeCategory>> {
  CategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: noRetry,
        name: r'categoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoriesHash();

  @$internal
  @override
  $StreamProviderElement<List<ChallengeCategory>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ChallengeCategory>> create(Ref ref) {
    return categories(ref);
  }
}

String _$categoriesHash() => r'c378479cc8b50d84a574d29c7c64f11af4649309';

@ProviderFor(previewOf)
final previewOfProvider = PreviewOfFamily._();

final class PreviewOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChallengePreview>,
          ChallengePreview,
          FutureOr<ChallengePreview>
        >
    with $FutureModifier<ChallengePreview>, $FutureProvider<ChallengePreview> {
  PreviewOfProvider._({
    required PreviewOfFamily super.from,
    required (String, PreviewSource) super.argument,
  }) : super(
         retry: noRetry,
         name: r'previewOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$previewOfHash();

  @override
  String toString() {
    return r'previewOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<ChallengePreview> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChallengePreview> create(Ref ref) {
    final argument = this.argument as (String, PreviewSource);
    return previewOf(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is PreviewOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$previewOfHash() => r'e0fb8eec0022c85f342f1b4970b3fbce5bf64b54';

final class PreviewOfFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<ChallengePreview>,
          (String, PreviewSource)
        > {
  PreviewOfFamily._()
    : super(
        retry: noRetry,
        name: r'previewOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PreviewOfProvider call(String uid, PreviewSource source) =>
      PreviewOfProvider._(argument: (uid, source), from: this);

  @override
  String toString() => r'previewOfProvider';
}

@ProviderFor(preview)
final previewProvider = PreviewFamily._();

final class PreviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChallengePreview>,
          AsyncValue<ChallengePreview>,
          AsyncValue<ChallengePreview>
        >
    with $Provider<AsyncValue<ChallengePreview>> {
  PreviewProvider._({
    required PreviewFamily super.from,
    required PreviewSource super.argument,
  }) : super(
         retry: null,
         name: r'previewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$previewHash();

  @override
  String toString() {
    return r'previewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<ChallengePreview>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<ChallengePreview> create(Ref ref) {
    final argument = this.argument as PreviewSource;
    return preview(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<ChallengePreview> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<ChallengePreview>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PreviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$previewHash() => r'5abb7a4bb75386f00a9733e7b7e1407914d7758b';

final class PreviewFamily extends $Family
    with
        $FunctionalFamilyOverride<AsyncValue<ChallengePreview>, PreviewSource> {
  PreviewFamily._()
    : super(
        retry: null,
        name: r'previewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PreviewProvider call(PreviewSource source) =>
      PreviewProvider._(argument: source, from: this);

  @override
  String toString() => r'previewProvider';
}

@ProviderFor(FinishedChallengesOf)
final finishedChallengesOfProvider = FinishedChallengesOfFamily._();

final class FinishedChallengesOfProvider
    extends $AsyncNotifierProvider<FinishedChallengesOf, FinishedChallenges> {
  FinishedChallengesOfProvider._({
    required FinishedChallengesOfFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'finishedChallengesOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$finishedChallengesOfHash();

  @override
  String toString() {
    return r'finishedChallengesOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FinishedChallengesOf create() => FinishedChallengesOf();

  @override
  bool operator ==(Object other) {
    return other is FinishedChallengesOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$finishedChallengesOfHash() =>
    r'7788ef5d264137078d8ccf0258fd8d113ebd51a6';

final class FinishedChallengesOfFamily extends $Family
    with
        $ClassFamilyOverride<
          FinishedChallengesOf,
          AsyncValue<FinishedChallenges>,
          FinishedChallenges,
          FutureOr<FinishedChallenges>,
          String
        > {
  FinishedChallengesOfFamily._()
    : super(
        retry: noRetry,
        name: r'finishedChallengesOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FinishedChallengesOfProvider call(String uid) =>
      FinishedChallengesOfProvider._(argument: uid, from: this);

  @override
  String toString() => r'finishedChallengesOfProvider';
}

abstract class _$FinishedChallengesOf
    extends $AsyncNotifier<FinishedChallenges> {
  late final _$args = ref.$arg as String;
  String get uid => _$args;

  FutureOr<FinishedChallenges> build(String uid);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<FinishedChallenges>, FinishedChallenges>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<FinishedChallenges>, FinishedChallenges>,
              AsyncValue<FinishedChallenges>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
