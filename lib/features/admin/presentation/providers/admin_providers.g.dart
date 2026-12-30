// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the profile says so. The token may not know yet, see [adminAccess].

@ProviderFor(isAdmin)
final isAdminProvider = IsAdminProvider._();

/// Whether the profile says so. The token may not know yet, see [adminAccess].

final class IsAdminProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the profile says so. The token may not know yet, see [adminAccess].
  IsAdminProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isAdminProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isAdminHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return isAdmin(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isAdminHash() => r'6085092a05264022afa31be4a3ef617e92aab66e';

/// Done once the token says it as well (modules/admin §8.2). Every admin
/// screen waits for it: a listener that was refused does not come back.

@ProviderFor(adminAccess)
final adminAccessProvider = AdminAccessProvider._();

/// Done once the token says it as well (modules/admin §8.2). Every admin
/// screen waits for it: a listener that was refused does not come back.

final class AdminAccessProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Done once the token says it as well (modules/admin §8.2). Every admin
  /// screen waits for it: a listener that was refused does not come back.
  AdminAccessProvider._()
    : super(
        from: null,
        argument: null,
        retry: noRetry,
        name: r'adminAccessProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminAccessHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return adminAccess(ref);
  }
}

String _$adminAccessHash() => r'04f8547ec4b7eaf2e12ad5e22158d76ce61ab0d1';

@ProviderFor(adminCount)
final adminCountProvider = AdminCountFamily._();

final class AdminCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  AdminCountProvider._({
    required AdminCountFamily super.from,
    required AdminCount super.argument,
  }) : super(
         retry: noRetry,
         name: r'adminCountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adminCountHash();

  @override
  String toString() {
    return r'adminCountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    final argument = this.argument as AdminCount;
    return adminCount(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AdminCountProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adminCountHash() => r'393eb41064db29f0b6e6761cc34fdcefa0ba6908';

final class AdminCountFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<int>, AdminCount> {
  AdminCountFamily._()
    : super(
        retry: noRetry,
        name: r'adminCountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AdminCountProvider call(AdminCount what) =>
      AdminCountProvider._(argument: what, from: this);

  @override
  String toString() => r'adminCountProvider';
}

@ProviderFor(reportQueue)
final reportQueueProvider = ReportQueueFamily._();

final class ReportQueueProvider
    extends
        $FunctionalProvider<
          AsyncValue<ReportPage>,
          ReportPage,
          Stream<ReportPage>
        >
    with $FutureModifier<ReportPage>, $StreamProvider<ReportPage> {
  ReportQueueProvider._({
    required ReportQueueFamily super.from,
    required int super.argument,
  }) : super(
         retry: noRetry,
         name: r'reportQueueProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reportQueueHash();

  @override
  String toString() {
    return r'reportQueueProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ReportPage> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<ReportPage> create(Ref ref) {
    final argument = this.argument as int;
    return reportQueue(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ReportQueueProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reportQueueHash() => r'50854c9a876c208525e8b971d5adfa7c774f5d59';

final class ReportQueueFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ReportPage>, int> {
  ReportQueueFamily._()
    : super(
        retry: noRetry,
        name: r'reportQueueProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ReportQueueProvider call(int limit) =>
      ReportQueueProvider._(argument: limit, from: this);

  @override
  String toString() => r'reportQueueProvider';
}

@ProviderFor(adminReport)
final adminReportProvider = AdminReportFamily._();

final class AdminReportProvider
    extends $FunctionalProvider<AsyncValue<Report>, Report, Stream<Report>>
    with $FutureModifier<Report>, $StreamProvider<Report> {
  AdminReportProvider._({
    required AdminReportFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'adminReportProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adminReportHash();

  @override
  String toString() {
    return r'adminReportProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Report> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Report> create(Ref ref) {
    final argument = this.argument as String;
    return adminReport(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AdminReportProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adminReportHash() => r'e3ad926377098c951aa03bc51591302c6c47fc3f';

final class AdminReportFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Report>, String> {
  AdminReportFamily._()
    : super(
        retry: noRetry,
        name: r'adminReportProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AdminReportProvider call(String id) =>
      AdminReportProvider._(argument: id, from: this);

  @override
  String toString() => r'adminReportProvider';
}

@ProviderFor(openReportsOf)
final openReportsOfProvider = OpenReportsOfFamily._();

final class OpenReportsOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Report>>,
          List<Report>,
          Stream<List<Report>>
        >
    with $FutureModifier<List<Report>>, $StreamProvider<List<Report>> {
  OpenReportsOfProvider._({
    required OpenReportsOfFamily super.from,
    required (ReportTargetType, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'openReportsOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$openReportsOfHash();

  @override
  String toString() {
    return r'openReportsOfProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<Report>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Report>> create(Ref ref) {
    final argument = this.argument as (ReportTargetType, String);
    return openReportsOf(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is OpenReportsOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$openReportsOfHash() => r'774815c2793142adc8d646e7e667f98db51ba6c2';

final class OpenReportsOfFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<Report>>,
          (ReportTargetType, String)
        > {
  OpenReportsOfFamily._()
    : super(
        retry: noRetry,
        name: r'openReportsOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  OpenReportsOfProvider call(ReportTargetType type, String targetId) =>
      OpenReportsOfProvider._(argument: (type, targetId), from: this);

  @override
  String toString() => r'openReportsOfProvider';
}

@ProviderFor(moderatedComment)
final moderatedCommentProvider = ModeratedCommentFamily._();

final class ModeratedCommentProvider
    extends
        $FunctionalProvider<
          AsyncValue<ModeratedComment>,
          ModeratedComment,
          Stream<ModeratedComment>
        >
    with $FutureModifier<ModeratedComment>, $StreamProvider<ModeratedComment> {
  ModeratedCommentProvider._({
    required ModeratedCommentFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'moderatedCommentProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$moderatedCommentHash();

  @override
  String toString() {
    return r'moderatedCommentProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ModeratedComment> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ModeratedComment> create(Ref ref) {
    final argument = this.argument as String;
    return moderatedComment(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ModeratedCommentProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$moderatedCommentHash() => r'ddfc9f023c32f3ec1aba926e5079d2efbc9a5c3b';

final class ModeratedCommentFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ModeratedComment>, String> {
  ModeratedCommentFamily._()
    : super(
        retry: noRetry,
        name: r'moderatedCommentProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ModeratedCommentProvider call(String id) =>
      ModeratedCommentProvider._(argument: id, from: this);

  @override
  String toString() => r'moderatedCommentProvider';
}

@ProviderFor(photoTimes)
final photoTimesProvider = PhotoTimesFamily._();

final class PhotoTimesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, DateTime>>,
          Map<String, DateTime>,
          Stream<Map<String, DateTime>>
        >
    with
        $FutureModifier<Map<String, DateTime>>,
        $StreamProvider<Map<String, DateTime>> {
  PhotoTimesProvider._({
    required PhotoTimesFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: noRetry,
         name: r'photoTimesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$photoTimesHash();

  @override
  String toString() {
    return r'photoTimesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<Map<String, DateTime>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, DateTime>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return photoTimes(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is PhotoTimesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$photoTimesHash() => r'd129048ff2afec94292fb1a0646b62900333a94f';

final class PhotoTimesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<Map<String, DateTime>>,
          (String, String)
        > {
  PhotoTimesFamily._()
    : super(
        retry: noRetry,
        name: r'photoTimesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PhotoTimesProvider call(String challengeId, String checkInId) =>
      PhotoTimesProvider._(argument: (challengeId, checkInId), from: this);

  @override
  String toString() => r'photoTimesProvider';
}

@ProviderFor(hiddenComments)
final hiddenCommentsProvider = HiddenCommentsFamily._();

final class HiddenCommentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ModeratedComment>>,
          List<ModeratedComment>,
          Stream<List<ModeratedComment>>
        >
    with
        $FutureModifier<List<ModeratedComment>>,
        $StreamProvider<List<ModeratedComment>> {
  HiddenCommentsProvider._({
    required HiddenCommentsFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'hiddenCommentsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$hiddenCommentsHash();

  @override
  String toString() {
    return r'hiddenCommentsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ModeratedComment>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ModeratedComment>> create(Ref ref) {
    final argument = this.argument as String;
    return hiddenComments(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HiddenCommentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$hiddenCommentsHash() => r'302c05ba1a2b822e976831266e8191cf63b70c27';

final class HiddenCommentsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ModeratedComment>>, String> {
  HiddenCommentsFamily._()
    : super(
        retry: noRetry,
        name: r'hiddenCommentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  HiddenCommentsProvider call(String uid) =>
      HiddenCommentsProvider._(argument: uid, from: this);

  @override
  String toString() => r'hiddenCommentsProvider';
}

@ProviderFor(moderationHistory)
final moderationHistoryProvider = ModerationHistoryFamily._();

final class ModerationHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ModerationAction>>,
          List<ModerationAction>,
          Stream<List<ModerationAction>>
        >
    with
        $FutureModifier<List<ModerationAction>>,
        $StreamProvider<List<ModerationAction>> {
  ModerationHistoryProvider._({
    required ModerationHistoryFamily super.from,
    required (String, int) super.argument,
  }) : super(
         retry: noRetry,
         name: r'moderationHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$moderationHistoryHash();

  @override
  String toString() {
    return r'moderationHistoryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<ModerationAction>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ModerationAction>> create(Ref ref) {
    final argument = this.argument as (String, int);
    return moderationHistory(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ModerationHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$moderationHistoryHash() => r'5a012ab3738fbf45cffa17a4109c58088236475e';

final class ModerationHistoryFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<ModerationAction>>,
          (String, int)
        > {
  ModerationHistoryFamily._()
    : super(
        retry: noRetry,
        name: r'moderationHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ModerationHistoryProvider call(String uid, int limit) =>
      ModerationHistoryProvider._(argument: (uid, limit), from: this);

  @override
  String toString() => r'moderationHistoryProvider';
}

/// What a report is about, as it is now (BR-08).

@ProviderFor(reportTarget)
final reportTargetProvider = ReportTargetFamily._();

/// What a report is about, as it is now (BR-08).

final class ReportTargetProvider
    extends
        $FunctionalProvider<
          AsyncValue<ReportTarget>,
          AsyncValue<ReportTarget>,
          AsyncValue<ReportTarget>
        >
    with $Provider<AsyncValue<ReportTarget>> {
  /// What a report is about, as it is now (BR-08).
  ReportTargetProvider._({
    required ReportTargetFamily super.from,
    required (ReportTargetType, String) super.argument,
  }) : super(
         retry: null,
         name: r'reportTargetProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reportTargetHash();

  @override
  String toString() {
    return r'reportTargetProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<ReportTarget>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<ReportTarget> create(Ref ref) {
    final argument = this.argument as (ReportTargetType, String);
    return reportTarget(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<ReportTarget> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<ReportTarget>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReportTargetProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reportTargetHash() => r'f54ded7e21ed0bb28d011e5fca07b31f09263aa8';

/// What a report is about, as it is now (BR-08).

final class ReportTargetFamily extends $Family
    with
        $FunctionalFamilyOverride<
          AsyncValue<ReportTarget>,
          (ReportTargetType, String)
        > {
  ReportTargetFamily._()
    : super(
        retry: null,
        name: r'reportTargetProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What a report is about, as it is now (BR-08).

  ReportTargetProvider call(ReportTargetType type, String targetId) =>
      ReportTargetProvider._(argument: (type, targetId), from: this);

  @override
  String toString() => r'reportTargetProvider';
}
