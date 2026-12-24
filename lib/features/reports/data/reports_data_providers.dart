import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vow/core/firebase/firebase_providers.dart';
import 'package:vow/features/reports/data/repositories/report_repository_impl.dart';
import 'package:vow/features/reports/domain/repositories/report_repository.dart';

part 'reports_data_providers.g.dart';

@Riverpod(keepAlive: true)
ReportRepository reportRepository(Ref ref) =>
    ReportRepositoryImpl(ref.watch(firebaseFirestoreProvider));
