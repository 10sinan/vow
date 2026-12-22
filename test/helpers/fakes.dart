import 'dart:async';

import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';
import 'package:vow/features/auth/domain/entities/auth_user.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';
import 'package:vow/features/auth/domain/repositories/auth_repository.dart';
import 'package:vow/features/auth/domain/repositories/user_repository.dart';
import 'package:vow/features/auth/domain/value_objects/password.dart';
import 'package:vow/features/auth/domain/value_objects/username.dart';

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
}) => AppUser(
  uid: uid,
  username: username,
  displayName: 'Ayşe',
  status: status,
  globalRole: GlobalRole.user,
  timezone: 'Europe/Istanbul',
  locale: 'tr',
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
  Result<void> completeResult = const Success(null);
  Completer<void>? pending;
  final calls = <String>[];

  void emit(AppUser? user) {
    current = user;
    _controller.add(user);
  }

  @override
  Stream<AppUser?> watchUser(String uid) async* {
    if (current != null) yield current;
    yield* _controller.stream;
  }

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
