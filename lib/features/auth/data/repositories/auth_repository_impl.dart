import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:vow/core/errors/firebase_failure_mapper.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/auth/data/datasources/firebase_auth_data_source.dart';
import 'package:vow/features/auth/data/datasources/user_firestore_data_source.dart';
import 'package:vow/features/auth/domain/entities/auth_user.dart';
import 'package:vow/features/auth/domain/repositories/auth_repository.dart';
import 'package:vow/features/auth/domain/value_objects/password.dart';

class AuthRepositoryImpl implements AuthRepository {
  new(this._auth, this._users);

  final FirebaseAuthDataSource _auth;
  final UserFirestoreDataSource _users;

  /// `userChanges` does not always fire after `reload()`, so reloads are
  /// pushed here as well.
  final _reloaded = StreamController<AuthUser?>.broadcast();

  static AuthUser? toAuthUser(User? user) => user == null
      ? null
      : AuthUser(
          uid: user.uid,
          email: user.email,
          emailVerified: user.emailVerified,
        );

  @override
  Stream<AuthUser?> authStateChanges() {
    late final StreamController<AuthUser?> controller;
    final subs = <StreamSubscription<AuthUser?>>[];
    controller = StreamController<AuthUser?>(
      onListen: () {
        subs
          ..add(
            _auth
                .userChanges()
                .map(toAuthUser)
                .listen(controller.add, onError: controller.addError),
          )
          ..add(_reloaded.stream.listen(controller.add));
      },
      onCancel: () => Future.wait(subs.map((s) => s.cancel())),
    );
    return controller.stream.distinct();
  }

  @override
  AuthUser? get currentUser => toAuthUser(_auth.currentUser);

  @override
  Future<Result<AuthUser>> signUp({
    required String email,
    required Password password,
  }) => _guard(() async {
    final user = await _auth.createUser(email.trim(), password.value);
    try {
      await _auth.sendEmailVerification();
    } on FirebaseAuthException {
      // The account exists; the user can resend from /verify-email.
    }
    return toAuthUser(user)!;
  });

  @override
  Future<Result<AuthUser>> signIn({
    required String email,
    required String password,
  }) => _guard(
    () async => toAuthUser(await _auth.signIn(email.trim(), password))!,
  );

  @override
  Future<Result<void>> sendEmailVerification() =>
      _guard(_auth.sendEmailVerification);

  @override
  Future<Result<AuthUser>> reloadUser() => _guard(() async {
    final user = toAuthUser(await _auth.reload())!;
    _reloaded.add(user);
    return user;
  });

  @override
  Future<Result<void>> sendPasswordReset(String email) => _guard(() async {
    try {
      await _auth.sendPasswordReset(email.trim());
    } on FirebaseAuthException catch (e) {
      // US-03: an unknown e-mail looks exactly like a known one.
      if (e.code != 'user-not-found') rethrow;
    }
  });

  @override
  Future<Result<void>> reauthenticate(String password) =>
      _guard(() => _auth.reauthenticate(password));

  @override
  Future<Result<void>> signOut() => _guard(() async {
    await _auth.signOut();
    try {
      await _users.clearLocalCache();
    } on Object catch (e) {
      // Signing out must not fail because the cache could not be cleared.
      debugPrint('clearLocalCache failed: $e');
    }
  });

  @override
  Future<Result<void>> deleteAccount() => _guard(_auth.delete);

  static Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Success(await body());
    } on Object catch (e) {
      return Err(mapFirebaseAuthFailure(e));
    }
  }
}
