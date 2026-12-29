// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'root_messenger.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Shows snackbars from where there is no screen, such as the route guard.

@ProviderFor(rootMessengerKey)
final rootMessengerKeyProvider = RootMessengerKeyProvider._();

/// Shows snackbars from where there is no screen, such as the route guard.

final class RootMessengerKeyProvider
    extends
        $FunctionalProvider<
          GlobalKey<ScaffoldMessengerState>,
          GlobalKey<ScaffoldMessengerState>,
          GlobalKey<ScaffoldMessengerState>
        >
    with $Provider<GlobalKey<ScaffoldMessengerState>> {
  /// Shows snackbars from where there is no screen, such as the route guard.
  RootMessengerKeyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rootMessengerKeyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rootMessengerKeyHash();

  @$internal
  @override
  $ProviderElement<GlobalKey<ScaffoldMessengerState>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GlobalKey<ScaffoldMessengerState> create(Ref ref) {
    return rootMessengerKey(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GlobalKey<ScaffoldMessengerState> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GlobalKey<ScaffoldMessengerState>>(
        value,
      ),
    );
  }
}

String _$rootMessengerKeyHash() => r'93d1f2b192463ce0cd9ff4b8710886b45d916eb2';
