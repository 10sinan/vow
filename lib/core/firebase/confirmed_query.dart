import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/firebase/online_write.dart';
import 'package:vow/core/firebase/server_confirmed.dart';

typedef JsonDoc = DocumentSnapshot<Map<String, dynamic>>;
typedef JsonQuery = Query<Map<String, dynamic>>;

/// The parsed results of [query]. An empty list from the cache is not taken
/// at face value, see [serverConfirmed].
Stream<List<T>> watchList<T>(JsonQuery query, T Function(JsonDoc) parse) =>
    serverConfirmed(
      query.snapshots(includeMetadataChanges: true),
      unconfirmed: (page) => page.docs.isEmpty && page.metadata.isFromCache,
    ).map((page) => [for (final doc in page.docs) parse(doc)]);

/// One parsed document. Fails with a [NotFoundFailure] if it does not exist.
Stream<T> watchOne<T>(
  DocumentReference<Map<String, dynamic>> ref,
  T Function(JsonDoc) parse,
) =>
    serverConfirmed(
      ref.snapshots(includeMetadataChanges: true),
      unconfirmed: (snap) => !snap.exists && snap.metadata.isFromCache,
    ).map((snap) {
      // ignore: only_throw_errors, the repository passes it on
      if (!snap.exists) throw const Failure.notFound();
      return parse(snap);
    }).distinct();

/// Up to [size] results after the cursor [after], and the cursor of the next
/// page, which is `null` on the last one.
Future<(List<T>, Object?)> readPage<T>(
  JsonQuery query,
  T Function(JsonDoc) parse, {
  required int size,
  Object? after,
}) async {
  final from = after == null
      ? query
      : query.startAfterDocument(after as JsonDoc);
  final page = await from.limit(size).get().timeout(onlineTimeout);
  // Offline, "nothing in the cache" is not the same as "nothing there".
  if (page.docs.isEmpty && page.metadata.isFromCache) {
    throw TimeoutException('no answer from the server', onlineTimeout);
  }
  return (
    [for (final doc in page.docs) parse(doc)],
    page.docs.length < size ? null : page.docs.last,
  );
}
