import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/auth_user.dart';
import 'package:vow/features/auth/domain/entities/notification_prefs.dart';
import 'package:vow/features/auth/domain/entities/user_stats.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/auth/domain/repositories/auth_repository.dart';
import 'package:vow/features/auth/domain/repositories/user_repository.dart';
import 'package:vow/features/auth/domain/value_objects/password.dart';
import 'package:vow/features/auth/domain/value_objects/username.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/domain/entities/friendship.dart';
import 'package:vow/features/friends/domain/repositories/friendship_repository.dart';
import 'package:vow/features/friends/domain/repositories/user_search_repository.dart';
import 'package:vow/features/profile/domain/entities/profile_update.dart';
import 'package:vow/features/profile/domain/repositories/profile_repository.dart';
import 'package:vow/features/profile/domain/services/avatar_picker.dart';
import 'package:vow/features/reports/domain/entities/report.dart';
import 'package:vow/features/reports/domain/repositories/report_repository.dart';

const verifiedUser = AuthUser(uid: 'u1', email: 'a@b.co', emailVerified: true);
const unverifiedUser = AuthUser(
  uid: 'u1',
  email: 'a@b.co',
  emailVerified: false,
);

AppUser appUser({
  String uid = 'u1',
  String? username = 'ayse',
  UserStatus status = UserStatus.active,
  String displayName = 'Ayşe',
  String? bio,
  String? photoUrl,
  String locale = 'tr',
  NotificationPrefs prefs = const NotificationPrefs(),
  UserStats stats = const UserStats(),
  GlobalRole role = GlobalRole.user,
  DateTime? suspendedUntil,
}) => AppUser(
  uid: uid,
  username: username,
  displayName: displayName,
  status: status,
  globalRole: role,
  timezone: 'Europe/Istanbul',
  locale: locale,
  bio: bio,
  photoUrl: photoUrl,
  notificationPrefs: prefs,
  stats: stats,
  suspendedUntil: suspendedUntil,
);

/// In-memory [AuthRepository]. Set the `*Result` fields to script outcomes;
/// a [Completer] in [pending] keeps the next call in flight.
class FakeAuthRepository implements AuthRepository {
  new({AuthUser? initial}) : _current = initial;

  final _controller = StreamController<AuthUser?>.broadcast();
  AuthUser? _current;

  Result<AuthUser>? signInResult;
  Result<AuthUser>? signUpResult;
  Result<AuthUser>? reloadResult;
  Result<void> resetResult = const Success(null);
  Result<void> sendVerificationResult = const Success(null);
  Result<void> reauthResult = const Success(null);
  Result<void> deleteResult = const Success(null);
  Completer<void>? pending;
  final calls = <String>[];

  void emit(AuthUser? user) {
    _current = user;
    _controller.add(user);
  }

  Future<void> _wait() async {
    final p = pending;
    if (p != null) await p.future;
  }

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  AuthUser? get currentUser => _current;

  @override
  Future<Result<AuthUser>> signIn({
    required String email,
    required String password,
  }) async {
    calls.add('signIn:$email');
    await _wait();
    final r = signInResult ?? const Success(verifiedUser);
    if (r case Success(:final value)) emit(value);
    return r;
  }

  @override
  Future<Result<AuthUser>> signUp({
    required String email,
    required Password password,
  }) async {
    calls.add('signUp:$email');
    // Like the SDK: the new session is emitted before the call returns (the
    // verification e-mail is still being sent).
    final r = signUpResult ?? const Success(unverifiedUser);
    if (r case Success(:final value)) emit(value);
    await _wait();
    return r;
  }

  @override
  Future<Result<void>> sendEmailVerification() async {
    calls.add('sendEmailVerification');
    await _wait();
    return sendVerificationResult;
  }

  @override
  Future<Result<AuthUser>> reloadUser() async {
    calls.add('reload');
    await _wait();
    final r = reloadResult ?? Success(_current ?? unverifiedUser);
    if (r case Success(:final value)) emit(value);
    return r;
  }

  @override
  Future<Result<void>> sendPasswordReset(String email) async {
    calls.add('reset:$email');
    await _wait();
    return resetResult;
  }

  @override
  Future<Result<void>> reauthenticate(String password) async {
    calls.add('reauth');
    await _wait();
    return reauthResult;
  }

  @override
  Future<Result<void>> signOut() async {
    calls.add('signOut');
    emit(null);
    return const Success(null);
  }

  @override
  Future<Result<void>> deleteAccount() async {
    calls.add('delete');
    // Worst case for the UI: the sign-out is observed before the call returns.
    if (deleteResult.isSuccess) emit(null);
    await _wait();
    return deleteResult;
  }
}

class FakeUserRepository implements UserRepository {
  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? current;

  /// Streams for users other than the signed-in `u1`.
  final others = <String, Stream<AppUser?> Function()>{};
  Result<void> completeResult = const Success(null);

  /// Why the account of a blocked user is closed; an error if it cannot be
  /// loaded, and nothing at all while it loads.
  Stream<String?> Function(String uid) blockReason = (_) =>
      const Stream.empty();
  Completer<void>? pending;
  final calls = <String>[];

  void emit(AppUser? user) {
    current = user;
    _controller.add(user);
  }

  @override
  Stream<AppUser?> watchUser(String uid) async* {
    if (uid != 'u1') {
      yield* others[uid]?.call() ?? const Stream.empty();
      return;
    }
    if (current != null) yield current;
    yield* _controller.stream;
  }

  @override
  Stream<String?> watchBlockReason(String uid) => blockReason(uid);

  @override
  Future<Result<void>> completeProfile({
    required Username username,
    required String displayName,
    required String timezone,
  }) async {
    calls.add('complete:${username.value}:$displayName:$timezone');
    final p = pending;
    if (p != null) await p.future;
    return completeResult;
  }
}

/// Shorthand for an error result.
Err<T> failed<T>(Failure f) => Err<T>(f);

/// The record between `u1` (the signed-in user) and [other].
Friendship friendshipWith(
  String other, {
  FriendshipStatus status = FriendshipStatus.accepted,
  bool iAsked = true,
  String? blockedBy,
  DateTime? updatedAt,
}) => Friendship(
  requesterId: iAsked ? 'u1' : other,
  addresseeId: iAsked ? other : 'u1',
  status: status,
  blockedBy: blockedBy,
  updatedAt: updatedAt,
);

/// The record that puts `u1` into [relation] with [other].
Friendship? friendshipFor(FriendRelation relation, String other) =>
    switch (relation) {
      FriendRelation.none => null,
      FriendRelation.outgoing => friendshipWith(
        other,
        status: FriendshipStatus.pending,
      ),
      FriendRelation.incoming => friendshipWith(
        other,
        status: FriendshipStatus.pending,
        iAsked: false,
      ),
      FriendRelation.friends => friendshipWith(other),
      FriendRelation.declinedByMe => friendshipWith(
        other,
        status: FriendshipStatus.declined,
        iAsked: false,
      ),
      FriendRelation.declinedByThem => friendshipWith(
        other,
        status: FriendshipStatus.declined,
      ),
      FriendRelation.blockedByMe => friendshipWith(
        other,
        status: FriendshipStatus.blocked,
        blockedBy: 'u1',
      ),
      FriendRelation.blockedByThem => friendshipWith(
        other,
        status: FriendshipStatus.blocked,
        blockedBy: other,
      ),
    };

class FakeFriendshipRepository implements FriendshipRepository {
  new([this.records = const []]);

  final _controllers = <String, StreamController<List<Friendship>>>{};

  /// `null` keeps the stream loading.
  List<Friendship>? records;
  Failure? streamFailure;
  Result<void> result = const Success(null);
  Completer<void>? pending;
  final calls = <String>[];

  void emit(List<Friendship> next) {
    records = next;
    for (final c in _controllers.values) {
      c.add(next);
    }
  }

  /// UIDs whose stream is being listened to right now.
  Set<String> get listening => {
    for (final e in _controllers.entries)
      if (e.value.hasListener) e.key,
  };

  @override
  Stream<List<Friendship>> watchAll(String uid) {
    calls.add('watch:$uid');
    late final StreamController<List<Friendship>> controller;
    controller = StreamController(
      onListen: () {
        final (failure, records) = (streamFailure, this.records);
        if (failure != null) {
          controller.addError(failure);
        } else if (records != null) {
          controller.add(records);
        }
      },
    );
    return (_controllers[uid] = controller).stream;
  }

  @override
  Future<Result<void>> perform(
    FriendAction action, {
    required String me,
    required String other,
  }) async {
    calls.add('${action.name}:$me:$other');
    final p = pending;
    if (p != null) await p.future;
    return result;
  }
}

class FakeUserSearchRepository implements UserSearchRepository {
  Result<List<AppUser>> result = const Success([]);
  Completer<void>? pending;
  final queries = <String>[];

  @override
  Future<Result<List<AppUser>>> searchByUsername(String prefix) async {
    queries.add(prefix);
    final p = pending;
    if (p != null) await p.future;
    return result;
  }
}

class FakeAvatarUpload implements AvatarUpload {
  final progressController = StreamController<double>();
  final completer = Completer<Result<String>>();
  bool cancelled = false;

  /// Set for a failure after the bytes were stored; success implies it.
  @override
  bool isStored = false;

  void finish(Result<String> r) {
    isStored = isStored || r.isSuccess;
    completer.complete(r);
    unawaited(progressController.close());
  }

  @override
  Stream<double> get progress => progressController.stream;

  @override
  Future<Result<String>> get result => completer.future;

  @override
  Future<void> cancel() async {
    cancelled = true;
    finish(const Err(Failure.cancelled()));
  }
}

class FakeProfileRepository implements ProfileRepository {
  final updates = <ProfileUpdate>[];
  final uploads = <FakeAvatarUpload>[];

  /// Results for the next updates; success once used up.
  final updateResults = <Result<void>>[];
  Completer<void>? pending;
  Result<void> removeResult = const Success(null);
  int removed = 0;

  /// Completes uploads by itself unless `false`.
  bool autoUpload = true;

  /// Files deleted without touching the profile.
  int discarded = 0;

  Completer<void>? discarding;

  @override
  Future<void> discardAvatar(String uid) async {
    discarded++;
    await discarding?.future;
  }

  @override
  Future<Result<void>> updateProfile(String uid, ProfileUpdate update) async {
    updates.add(update);
    final p = pending;
    if (p != null) await p.future;
    return updateResults.isEmpty
        ? const Success(null)
        : updateResults.removeAt(0);
  }

  @override
  AvatarUpload uploadAvatar(String uid, Uint8List jpeg) {
    final upload = FakeAvatarUpload();
    uploads.add(upload);
    if (autoUpload) upload.finish(Success('https://photo/${uploads.length}'));
    return upload;
  }

  @override
  Future<Result<void>> removeAvatar(String uid) async {
    removed++;
    return removeResult;
  }
}

class FakeAvatarPicker implements AvatarPicker {
  Result<Uint8List?> result = Success(onePixelPng);
  Uint8List? lost;
  final sources = <AvatarSource>[];

  @override
  Future<Result<Uint8List?>> pick(AvatarSource source) async {
    sources.add(source);
    return result;
  }

  @override
  Future<Uint8List?> retrieveLost() async => lost;
}

class FakeReportRepository implements ReportRepository {
  Result<void> result = const Success(null);
  final reports = <(String, ReportTargetType, String, String)>[];

  @override
  Future<Result<void>> create({
    required String reporterId,
    required ReportTargetType targetType,
    required String targetId,
    required String reason,
  }) async {
    reports.add((reporterId, targetType, targetId, reason));
    return result;
  }
}

/// A valid 1×1 image, so that `Image.memory` can decode it.
final Uint8List onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);
