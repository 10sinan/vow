import 'package:vow/features/badges/domain/entities/badge.dart';
import 'package:vow/features/challenges/domain/entities/challenge.dart';
import 'package:vow/features/challenges/domain/value_objects/calendar_day.dart';
import 'package:vow/features/checkins/domain/entities/check_in_review.dart';
import 'package:vow/features/notifications/domain/entities/app_notification.dart';

import '../checkins/check_in_samples.dart';

/// Unread and five minutes old unless told otherwise.
AppNotification notification(
  NotificationEvent event, {
  String id = 'n1',
  NotificationType type = NotificationType.comment,
  bool isRead = false,
  Duration age = const Duration(minutes: 5),
}) => AppNotification(
  id: id,
  type: type,
  event: event,
  isRead: isRead,
  createdAt: activeNow.subtract(age),
);

const commentEvent = NotificationEvent.comment(
  actorId: 'u2',
  checkInId: 'c1_u1_20270113',
  title: 'Koşu',
);

final _day = CalendarDay(2027, 1, 13);

NotificationEvent _decided(ReviewDecision decision) =>
    NotificationEvent.checkInDecided(
      checkInId: 'k1',
      title: 'Koşu',
      day: _day,
      decision: decision,
    );

NotificationEvent _penalty(int points, {required bool hasTask}) =>
    NotificationEvent.penaltyCreated(
      challengeId: 'c1',
      title: 'Koşu',
      day: _day,
      points: points,
      hasTask: hasTask,
    );

/// Every text there is, with the screen it leads to (modules/notifications
/// BR-11).
final List<({NotificationEvent event, String? location, String tr, String en})>
notificationCases = [
  (
    event: const NotificationEvent.friendRequest(actorId: 'u2'),
    location: '/users/u2',
    tr: 'Bora sana arkadaşlık isteği gönderdi',
    en: 'Bora sent you a friend request',
  ),
  (
    event: const NotificationEvent.friendAccepted(actorId: 'u2'),
    location: '/users/u2',
    tr: 'Bora arkadaşlık isteğini kabul etti',
    en: 'Bora accepted your friend request',
  ),
  (
    event: const NotificationEvent.challengeInvite(
      actorId: 'u2',
      challengeId: 'c1',
      title: 'Koşu',
    ),
    location: '/invites/c1',
    tr: 'Bora seni Koşu düellosuna davet etti',
    en: 'Bora invited you to Koşu',
  ),
  (
    event: const NotificationEvent.moderatorInvite(
      actorId: 'u2',
      challengeId: 'c1',
      title: 'Koşu',
    ),
    location: '/invites/c1',
    tr: 'Bora, Koşu için hakem olmanı istiyor',
    en: 'Bora wants you to moderate Koşu',
  ),
  (
    event: const NotificationEvent.challengeStarted(
      challengeId: 'c1',
      title: 'Koşu',
    ),
    location: '/challenges/c1',
    tr: 'Koşu başladı',
    en: 'Koşu has started',
  ),
  (
    event: const NotificationEvent.challengeEnded(
      challengeId: 'c1',
      title: 'Koşu',
    ),
    location: '/challenges/c1/leaderboard',
    tr: 'Koşu bitti, sonuçlara bak',
    en: 'Koşu is over, see the results',
  ),
  for (final (reason, tr, en) in [
    (null, '', ''),
    (
      CancelReason.moderatorMissing,
      ': başlangıçta kabul etmiş bir hakem yoktu',
      ': no moderator had accepted by the start',
    ),
    (
      CancelReason.notEnoughPlayers,
      ': başlangıçta en az iki oyuncu yoktu',
      ': there were fewer than two players at the start',
    ),
    (
      CancelReason.ownerDeleted,
      ': sahibi hesabını sildi',
      ': its owner deleted their account',
    ),
  ])
    (
      event: NotificationEvent.challengeCancelled(
        challengeId: 'c1',
        title: 'Koşu',
        reason: reason,
      ),
      location: '/challenges/c1',
      tr: 'Koşu iptal edildi$tr',
      en: 'Koşu was cancelled$en',
    ),
  (
    event: const NotificationEvent.termsChanged(
      challengeId: 'c1',
      title: 'Koşu',
    ),
    location: '/challenges/c1',
    tr: 'Koşu düellosunun şartları değişti',
    en: 'The terms of Koşu have changed',
  ),
  for (final (count, en) in [
    (1, '1 check-in is waiting for your review'),
    (3, '3 check-ins are waiting for your review'),
  ])
    (
      event: NotificationEvent.reviewPending(
        challengeId: 'c1',
        title: 'Koşu',
        count: count,
      ),
      location: '/challenges/c1/review',
      tr: 'Koşu: $count kanıt incelemeni bekliyor',
      en: 'Koşu: $en',
    ),
  for (final (decision, tr, en) in [
    (
      ReviewDecision.approve,
      '13 Oca kanıtın onaylandı',
      'Your check-in of Jan 13 was approved',
    ),
    (
      ReviewDecision.autoApprove,
      '13 Oca kanıtın, inceleme süresi dolunca otomatik onaylandı',
      'Your check-in of Jan 13 was approved automatically when the time for '
          'the review was up',
    ),
    (
      ReviewDecision.appealApprove,
      'İtirazın kabul edildi, 13 Oca kanıtın onaylandı',
      'Your appeal was accepted, your check-in of Jan 13 is approved',
    ),
    (
      ReviewDecision.reject,
      '13 Oca kanıtın reddedildi. İtiraz edebilirsin',
      'Your check-in of Jan 13 was rejected. You can appeal',
    ),
    (
      ReviewDecision.autoReject,
      '13 Oca kanıtın, ek fotoğraf süresi dolduğu için reddedildi. '
          'İtiraz edebilirsin',
      'Your check-in of Jan 13 was rejected because the time for more photos '
          'was up. You can appeal',
    ),
    (
      ReviewDecision.appealReject,
      'İtirazın reddedildi, 13 Oca kanıtı için karar kesin',
      'Your appeal was rejected, the decision on your check-in of Jan 13 is '
          'final',
    ),
    (
      ReviewDecision.requestMoreProof,
      '13 Oca kanıtın için ek fotoğraf istendi',
      'More photos are needed for your check-in of Jan 13',
    ),
  ])
    (event: _decided(decision), location: '/check-ins/k1', tr: tr, en: en),
  for (final (points, hasTask, tr, en) in [
    (5, false, '−5 puan', '−5 points'),
    (0, true, 'görev', 'a task'),
    (5, true, '−5 puan ve görev', '−5 points and a task'),
  ])
    (
      event: _penalty(points, hasTask: hasTask),
      location: '/challenges/c1/penalties',
      tr: 'Koşu: 13 Oca için ceza aldın ($tr)',
      en: 'Koşu: you got a penalty for Jan 13 ($en)',
    ),
  (
    event: NotificationEvent.penaltyWaived(
      challengeId: 'c1',
      title: 'Koşu',
      day: _day,
    ),
    location: '/challenges/c1/penalties',
    tr: 'Koşu: 13 Oca cezan affedildi',
    en: 'Koşu: your penalty for Jan 13 was waived',
  ),
  (
    event: commentEvent,
    location: '/check-ins/c1_u1_20270113',
    tr: 'Bora kanıtına yorum yaptı',
    en: 'Bora commented on your check-in',
  ),
  (
    event: const NotificationEvent.badgeAwarded(
      name: LocalizedText(tr: 'Şampiyon', en: 'Champion'),
      icon: 'emoji_events',
    ),
    location: '/profile',
    tr: 'Şampiyon rozetini kazandın',
    en: 'You earned the Champion badge',
  ),
  (
    event: _decided(ReviewDecision.remove),
    location: '/check-ins/k1',
    tr: '13 Oca kanıtın kurallara aykırı olduğu için kaldırıldı',
    en: 'Your proof for Jan 13 was removed because it breaks the rules',
  ),
  (
    event: const NotificationEvent.warning(reason: 'Kaba bir dil kullandın.'),
    location: null,
    tr: 'Yönetimden uyarı: Kaba bir dil kullandın.',
    en: 'Warning from the Vow team: Kaba bir dil kullandın.',
  ),
  (
    event: const NotificationEvent.reportReviewed(),
    location: null,
    tr: 'Bildirimini inceledik. Teşekkürler',
    en: 'We looked into your report. Thank you',
  ),
];
