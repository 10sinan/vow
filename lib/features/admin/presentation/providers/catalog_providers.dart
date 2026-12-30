import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/result/no_retry.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/admin/data/admin_data_providers.dart';
import 'package:vow/features/admin/domain/entities/catalog.dart';
import 'package:vow/features/admin/domain/repositories/catalog_repository.dart';
import 'package:vow/features/admin/presentation/providers/admin_providers.dart';
import 'package:vow/features/auth/presentation/providers/action_state.dart';

part 'catalog_providers.g.dart';

/// All categories, those that are switched off included (BR-22).
@Riverpod(retry: noRetry)
Stream<List<CategoryDraft>> categoryRecords(Ref ref) =>
    ref.watch(isAdminProvider)
    ? ref.watch(catalogRepositoryProvider).watchCategories()
    : const Stream.empty();

/// All badges, those that are switched off included (BR-22).
@Riverpod(retry: noRetry)
Stream<List<BadgeDraft>> badgeRecords(Ref ref) => ref.watch(isAdminProvider)
    ? ref.watch(catalogRepositoryProvider).watchBadges()
    : const Stream.empty();

/// Saves the category or badge of the form that is open.
@riverpod
class CatalogController extends _$CatalogController {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<Result<void>?> saveCategory(
    CategoryDraft draft, {
    required bool isNew,
  }) => _save((r) => r.saveCategory(draft, isNew: isNew));

  Future<Result<void>?> saveBadge(BadgeDraft draft, {required bool isNew}) =>
      _save((r) => r.saveBadge(draft, isNew: isNew));

  /// The outcome, or `null` if one is under way already.
  Future<Result<void>?> _save(
    Future<Result<void>> Function(CatalogRepository repository) run,
  ) async {
    if (state.isLoading) return null;
    final link = ref.keepAlive();
    state = const AsyncLoading();
    final result = await run(ref.read(catalogRepositoryProvider));
    if (ref.mounted) state = asyncFromResult(result);
    link.close();
    return result;
  }
}
