import 'package:vow/features/admin/domain/entities/catalog.dart';
import 'package:vow/features/admin/domain/entities/moderation.dart';
import 'package:vow/features/admin/domain/entities/report.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';
import 'package:vow/features/reports/domain/entities/report.dart';

final reportedAt = DateTime.utc(2027, 1, 12, 9);

Report report({
  String id = 'r1',
  ReportTargetType type = ReportTargetType.comment,
  String targetId = 'k1',
  String reason = 'Hakaret ediyor',
  bool isOpen = true,
  DateTime? at,
}) => Report(
  id: id,
  targetType: type,
  targetId: targetId,
  reason: reason,
  isOpen: isOpen,
  createdAt: at ?? reportedAt,
);

ModeratedComment moderatedComment({
  String id = 'k1',
  String authorId = 'u2',
  String text = 'Kaba bir yorum',
  CommentStatus status = CommentStatus.visible,
  DateTime? checkInCreatedAt,
}) => ModeratedComment(
  id: id,
  authorId: authorId,
  text: text,
  status: status,
  createdAt: reportedAt.subtract(const Duration(hours: 1)),
  checkInCreatedAt: checkInCreatedAt,
);

ModerationAction moderationAction({
  String id = 'a1',
  AccountAction account = AccountAction.warn,
  ContentAction content = ContentAction.none,
  ReportTargetType type = ReportTargetType.user,
  int? days,
  String? reason = 'Kurallara aykırı davrandı',
}) => ModerationAction(
  id: id,
  targetType: type,
  content: content,
  account: account,
  days: days,
  reason: reason,
  createdAt: reportedAt,
);

const readingCategory = CategoryDraft(
  slug: 'reading',
  name: LocalizedText(tr: 'Okuma', en: 'Reading'),
  icon: 'menu_book',
  color: '#3F6FB5',
  order: 2,
);

const streakBadge = BadgeDraft(
  slug: 'streak-7',
  name: LocalizedText(tr: '7 Gün Seri', en: '7-Day Streak'),
  description: LocalizedText(tr: '7 gün üst üste.', en: '7 days in a row.'),
  icon: 'whatshot',
  threshold: 7,
);
