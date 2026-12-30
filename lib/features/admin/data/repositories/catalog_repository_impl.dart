import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/firebase/confirmed_query.dart';
import 'package:vow/core/firebase/online_write.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/features/admin/data/models/catalog_dtos.dart';
import 'package:vow/features/admin/data/repositories/moderation_repository_impl.dart';
import 'package:vow/features/admin/domain/entities/catalog.dart';
import 'package:vow/features/admin/domain/repositories/catalog_repository.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';

/// Admins write these directly; the rules check them (modules/admin §7).
class CatalogRepositoryImpl implements CatalogRepository {
  const new(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _categories =>
      _firestore.collection('challengeCategories');

  CollectionReference<Map<String, dynamic>> get _badges =>
      _firestore.collection('badges');

  @override
  Stream<List<CategoryDraft>> watchCategories() =>
      watchList(
            _categories,
            (doc) => CategoryRecordDto.fromJson({...doc.data()!, 'id': doc.id}),
          )
          .map(
            (all) => [for (final c in all) c.toDomain()]
              ..sort((a, b) {
                final byOrder = a.order.compareTo(b.order);
                return byOrder != 0 ? byOrder : a.slug.compareTo(b.slug);
              }),
          )
          .handleError(rethrowModeration);

  @override
  Stream<List<BadgeDraft>> watchBadges() =>
      watchList(
            _badges,
            (doc) => BadgeRecordDto.fromJson({...doc.data()!, 'id': doc.id}),
          )
          .map((all) => [for (final b in all) b.toDomain()])
          .handleError(rethrowModeration);

  @override
  Future<Result<void>> saveCategory(
    CategoryDraft draft, {
    required bool isNew,
  }) => _save(
    _categories.doc(draft.slug),
    isNew: isNew,
    fields: {
      'name': _localized(draft.name),
      'icon': draft.icon,
      'color': draft.color,
      'order': draft.order,
      'isActive': draft.isActive,
    },
    fixed: {'suggestedRules': <String>[]},
  );

  @override
  Future<Result<void>> saveBadge(BadgeDraft draft, {required bool isNew}) =>
      _save(
        _badges.doc(draft.slug),
        isNew: isNew,
        fields: {
          'name': _localized(draft.name),
          'description': _localized(draft.description),
          'icon': draft.icon,
          'tier': draft.tier.name,
          'isActive': draft.isActive,
        },
        fixed: {
          'criteria': {
            'type': draft.criteria?.wire,
            'threshold': draft.threshold,
          },
        },
      );

  static Map<String, String> _localized(LocalizedText text) => {
    'tr': text.tr.trim(),
    'en': text.en.trim(),
  };

  /// [fixed] is only written when the record is created.
  Future<Result<void>> _save(
    DocumentReference<Map<String, dynamic>> ref, {
    required bool isNew,
    required Map<String, Object?> fields,
    required Map<String, Object?> fixed,
  }) => tryModeration(() async {
    final isSaved = await onlineWrite(
      _firestore,
      read: ref,
      write: (tx, current) {
        if (isNew && current.exists) return false;
        final now = FieldValue.serverTimestamp();
        if (isNew) {
          tx.set(ref, {
            'slug': ref.id,
            ...fields,
            ...fixed,
            'createdAt': now,
            'updatedAt': now,
          });
        } else {
          tx.update(ref, {...fields, 'updatedAt': now});
        }
        return true;
      },
    );
    // ignore: only_throw_errors, passed on as it is
    if (!isSaved) throw const Failure.conflict();
  });
}
