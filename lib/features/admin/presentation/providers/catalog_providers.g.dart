// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// All categories, those that are switched off included (BR-22).

@ProviderFor(categoryRecords)
final categoryRecordsProvider = CategoryRecordsProvider._();

/// All categories, those that are switched off included (BR-22).

final class CategoryRecordsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CategoryDraft>>,
          List<CategoryDraft>,
          Stream<List<CategoryDraft>>
        >
    with
        $FutureModifier<List<CategoryDraft>>,
        $StreamProvider<List<CategoryDraft>> {
  /// All categories, those that are switched off included (BR-22).
  CategoryRecordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: noRetry,
        name: r'categoryRecordsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoryRecordsHash();

  @$internal
  @override
  $StreamProviderElement<List<CategoryDraft>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CategoryDraft>> create(Ref ref) {
    return categoryRecords(ref);
  }
}

String _$categoryRecordsHash() => r'e5caf201ec36f36b571b370de13d54e6e6a7601b';

/// All badges, those that are switched off included (BR-22).

@ProviderFor(badgeRecords)
final badgeRecordsProvider = BadgeRecordsProvider._();

/// All badges, those that are switched off included (BR-22).

final class BadgeRecordsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BadgeDraft>>,
          List<BadgeDraft>,
          Stream<List<BadgeDraft>>
        >
    with $FutureModifier<List<BadgeDraft>>, $StreamProvider<List<BadgeDraft>> {
  /// All badges, those that are switched off included (BR-22).
  BadgeRecordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: noRetry,
        name: r'badgeRecordsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$badgeRecordsHash();

  @$internal
  @override
  $StreamProviderElement<List<BadgeDraft>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<BadgeDraft>> create(Ref ref) {
    return badgeRecords(ref);
  }
}

String _$badgeRecordsHash() => r'f08096530bfc24e676d00eeecc4ce6375d10a630';

/// Saves the category or badge of the form that is open.

@ProviderFor(CatalogController)
final catalogControllerProvider = CatalogControllerProvider._();

/// Saves the category or badge of the form that is open.
final class CatalogControllerProvider
    extends $NotifierProvider<CatalogController, AsyncValue<void>> {
  /// Saves the category or badge of the form that is open.
  CatalogControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogControllerHash();

  @$internal
  @override
  CatalogController create() => CatalogController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$catalogControllerHash() => r'a00b6f2b454d47099a7ef63972148868cfd868cc';

/// Saves the category or badge of the form that is open.

abstract class _$CatalogController extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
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
    return element.handleCreate(ref, build);
  }
}
