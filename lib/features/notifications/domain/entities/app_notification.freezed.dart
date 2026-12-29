// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_notification.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppNotification {

 String get id; NotificationType get type; NotificationEvent get event; bool get isRead;/// Changes when the notification is renewed (BR-01), so it also tells
/// which state of it somebody saw.
 DateTime get createdAt;
/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppNotificationCopyWith<AppNotification> get copyWith => _$AppNotificationCopyWithImpl<AppNotification>(this as AppNotification, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppNotification;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppNotification&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.event, _this.event) || other.event == _this.event)&&(identical(other.isRead, _this.isRead) || other.isRead == _this.isRead)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as AppNotification;
  return Object.hash(runtimeType,_this.id,_this.type,_this.event,_this.isRead,_this.createdAt);
}

@override
String toString() {
  final _this = this as AppNotification;
  return 'AppNotification(id: ${_this.id}, type: ${_this.type}, event: ${_this.event}, isRead: ${_this.isRead}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $AppNotificationCopyWith<$Res>  {
  factory $AppNotificationCopyWith(AppNotification value, $Res Function(AppNotification) _then) = _$AppNotificationCopyWithImpl;
@useResult
$Res call({
 String id, NotificationType type, NotificationEvent event, bool isRead, DateTime createdAt
});


$NotificationEventCopyWith<$Res> get event;

}
/// @nodoc
class _$AppNotificationCopyWithImpl<$Res>
    implements $AppNotificationCopyWith<$Res> {
  _$AppNotificationCopyWithImpl(this._self, this._then);

  final AppNotification _self;
  final $Res Function(AppNotification) _then;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? event = null,Object? isRead = null,Object? createdAt = null,}) {
  return _then(AppNotification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as NotificationType,event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as NotificationEvent,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationEventCopyWith<$Res> get event {
  
  return $NotificationEventCopyWith<$Res>(_self.event, (value) {
    return _then(_self.copyWith(event: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppNotification].
extension AppNotificationPatterns on AppNotification {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppNotification value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppNotification value)  $default,){
final _that = this;
switch (_that) {
case _AppNotification():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppNotification value)?  $default,){
final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  NotificationType type,  NotificationEvent event,  bool isRead,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
return $default(_that.id,_that.type,_that.event,_that.isRead,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  NotificationType type,  NotificationEvent event,  bool isRead,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _AppNotification():
return $default(_that.id,_that.type,_that.event,_that.isRead,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  NotificationType type,  NotificationEvent event,  bool isRead,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
return $default(_that.id,_that.type,_that.event,_that.isRead,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _AppNotification implements AppNotification {
  const _AppNotification({required this.id, required this.type, required this.event, required this.isRead, required this.createdAt});
  

@override final  String id;
@override final  NotificationType type;
@override final  NotificationEvent event;
@override final  bool isRead;
/// Changes when the notification is renewed (BR-01), so it also tells
/// which state of it somebody saw.
@override final  DateTime createdAt;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppNotificationCopyWith<_AppNotification> get copyWith => __$AppNotificationCopyWithImpl<_AppNotification>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppNotification&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.event, event) || other.event == event)&&(identical(other.isRead, isRead) || other.isRead == isRead)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,type,event,isRead,createdAt);
}

@override
String toString() {
    return 'AppNotification(id: $id, type: $type, event: $event, isRead: $isRead, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AppNotificationCopyWith<$Res> implements $AppNotificationCopyWith<$Res> {
  factory _$AppNotificationCopyWith(_AppNotification value, $Res Function(_AppNotification) _then) = __$AppNotificationCopyWithImpl;
@override @useResult
$Res call({
 String id, NotificationType type, NotificationEvent event, bool isRead, DateTime createdAt
});


@override $NotificationEventCopyWith<$Res> get event;

}
/// @nodoc
class __$AppNotificationCopyWithImpl<$Res>
    implements _$AppNotificationCopyWith<$Res> {
  __$AppNotificationCopyWithImpl(this._self, this._then);

  final _AppNotification _self;
  final $Res Function(_AppNotification) _then;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? event = null,Object? isRead = null,Object? createdAt = null,}) {
  return _then(_AppNotification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as NotificationType,event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as NotificationEvent,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationEventCopyWith<$Res> get event {
  
  return $NotificationEventCopyWith<$Res>(_self.event, (value) {
    return _then(_self.copyWith(event: value));
  });
}
}

/// @nodoc
mixin _$NotificationEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationEvent()';
}


}

/// @nodoc
class $NotificationEventCopyWith<$Res>  {
$NotificationEventCopyWith(NotificationEvent _, $Res Function(NotificationEvent) __);
}


/// Adds pattern-matching-related methods to [NotificationEvent].
extension NotificationEventPatterns on NotificationEvent {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( FriendRequestEvent value)?  friendRequest,TResult Function( FriendAcceptedEvent value)?  friendAccepted,TResult Function( ChallengeInviteEvent value)?  challengeInvite,TResult Function( ModeratorInviteEvent value)?  moderatorInvite,TResult Function( ChallengeStartedEvent value)?  challengeStarted,TResult Function( ChallengeEndedEvent value)?  challengeEnded,TResult Function( ChallengeCancelledEvent value)?  challengeCancelled,TResult Function( TermsChangedEvent value)?  termsChanged,TResult Function( ReviewPendingEvent value)?  reviewPending,TResult Function( CheckInDecidedEvent value)?  checkInDecided,TResult Function( PenaltyCreatedEvent value)?  penaltyCreated,TResult Function( PenaltyWaivedEvent value)?  penaltyWaived,TResult Function( CommentEvent value)?  comment,TResult Function( BadgeAwardedEvent value)?  badgeAwarded,TResult Function( WarningEvent value)?  warning,TResult Function( ReportReviewedEvent value)?  reportReviewed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case FriendRequestEvent() when friendRequest != null:
return friendRequest(_that);case FriendAcceptedEvent() when friendAccepted != null:
return friendAccepted(_that);case ChallengeInviteEvent() when challengeInvite != null:
return challengeInvite(_that);case ModeratorInviteEvent() when moderatorInvite != null:
return moderatorInvite(_that);case ChallengeStartedEvent() when challengeStarted != null:
return challengeStarted(_that);case ChallengeEndedEvent() when challengeEnded != null:
return challengeEnded(_that);case ChallengeCancelledEvent() when challengeCancelled != null:
return challengeCancelled(_that);case TermsChangedEvent() when termsChanged != null:
return termsChanged(_that);case ReviewPendingEvent() when reviewPending != null:
return reviewPending(_that);case CheckInDecidedEvent() when checkInDecided != null:
return checkInDecided(_that);case PenaltyCreatedEvent() when penaltyCreated != null:
return penaltyCreated(_that);case PenaltyWaivedEvent() when penaltyWaived != null:
return penaltyWaived(_that);case CommentEvent() when comment != null:
return comment(_that);case BadgeAwardedEvent() when badgeAwarded != null:
return badgeAwarded(_that);case WarningEvent() when warning != null:
return warning(_that);case ReportReviewedEvent() when reportReviewed != null:
return reportReviewed(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( FriendRequestEvent value)  friendRequest,required TResult Function( FriendAcceptedEvent value)  friendAccepted,required TResult Function( ChallengeInviteEvent value)  challengeInvite,required TResult Function( ModeratorInviteEvent value)  moderatorInvite,required TResult Function( ChallengeStartedEvent value)  challengeStarted,required TResult Function( ChallengeEndedEvent value)  challengeEnded,required TResult Function( ChallengeCancelledEvent value)  challengeCancelled,required TResult Function( TermsChangedEvent value)  termsChanged,required TResult Function( ReviewPendingEvent value)  reviewPending,required TResult Function( CheckInDecidedEvent value)  checkInDecided,required TResult Function( PenaltyCreatedEvent value)  penaltyCreated,required TResult Function( PenaltyWaivedEvent value)  penaltyWaived,required TResult Function( CommentEvent value)  comment,required TResult Function( BadgeAwardedEvent value)  badgeAwarded,required TResult Function( WarningEvent value)  warning,required TResult Function( ReportReviewedEvent value)  reportReviewed,}){
final _that = this;
switch (_that) {
case FriendRequestEvent():
return friendRequest(_that);case FriendAcceptedEvent():
return friendAccepted(_that);case ChallengeInviteEvent():
return challengeInvite(_that);case ModeratorInviteEvent():
return moderatorInvite(_that);case ChallengeStartedEvent():
return challengeStarted(_that);case ChallengeEndedEvent():
return challengeEnded(_that);case ChallengeCancelledEvent():
return challengeCancelled(_that);case TermsChangedEvent():
return termsChanged(_that);case ReviewPendingEvent():
return reviewPending(_that);case CheckInDecidedEvent():
return checkInDecided(_that);case PenaltyCreatedEvent():
return penaltyCreated(_that);case PenaltyWaivedEvent():
return penaltyWaived(_that);case CommentEvent():
return comment(_that);case BadgeAwardedEvent():
return badgeAwarded(_that);case WarningEvent():
return warning(_that);case ReportReviewedEvent():
return reportReviewed(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( FriendRequestEvent value)?  friendRequest,TResult? Function( FriendAcceptedEvent value)?  friendAccepted,TResult? Function( ChallengeInviteEvent value)?  challengeInvite,TResult? Function( ModeratorInviteEvent value)?  moderatorInvite,TResult? Function( ChallengeStartedEvent value)?  challengeStarted,TResult? Function( ChallengeEndedEvent value)?  challengeEnded,TResult? Function( ChallengeCancelledEvent value)?  challengeCancelled,TResult? Function( TermsChangedEvent value)?  termsChanged,TResult? Function( ReviewPendingEvent value)?  reviewPending,TResult? Function( CheckInDecidedEvent value)?  checkInDecided,TResult? Function( PenaltyCreatedEvent value)?  penaltyCreated,TResult? Function( PenaltyWaivedEvent value)?  penaltyWaived,TResult? Function( CommentEvent value)?  comment,TResult? Function( BadgeAwardedEvent value)?  badgeAwarded,TResult? Function( WarningEvent value)?  warning,TResult? Function( ReportReviewedEvent value)?  reportReviewed,}){
final _that = this;
switch (_that) {
case FriendRequestEvent() when friendRequest != null:
return friendRequest(_that);case FriendAcceptedEvent() when friendAccepted != null:
return friendAccepted(_that);case ChallengeInviteEvent() when challengeInvite != null:
return challengeInvite(_that);case ModeratorInviteEvent() when moderatorInvite != null:
return moderatorInvite(_that);case ChallengeStartedEvent() when challengeStarted != null:
return challengeStarted(_that);case ChallengeEndedEvent() when challengeEnded != null:
return challengeEnded(_that);case ChallengeCancelledEvent() when challengeCancelled != null:
return challengeCancelled(_that);case TermsChangedEvent() when termsChanged != null:
return termsChanged(_that);case ReviewPendingEvent() when reviewPending != null:
return reviewPending(_that);case CheckInDecidedEvent() when checkInDecided != null:
return checkInDecided(_that);case PenaltyCreatedEvent() when penaltyCreated != null:
return penaltyCreated(_that);case PenaltyWaivedEvent() when penaltyWaived != null:
return penaltyWaived(_that);case CommentEvent() when comment != null:
return comment(_that);case BadgeAwardedEvent() when badgeAwarded != null:
return badgeAwarded(_that);case WarningEvent() when warning != null:
return warning(_that);case ReportReviewedEvent() when reportReviewed != null:
return reportReviewed(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String actorId)?  friendRequest,TResult Function( String actorId)?  friendAccepted,TResult Function( String actorId,  String challengeId,  String title)?  challengeInvite,TResult Function( String actorId,  String challengeId,  String title)?  moderatorInvite,TResult Function( String challengeId,  String title)?  challengeStarted,TResult Function( String challengeId,  String title)?  challengeEnded,TResult Function( String challengeId,  String title,  CancelReason? reason)?  challengeCancelled,TResult Function( String challengeId,  String title)?  termsChanged,TResult Function( String challengeId,  String title,  int count)?  reviewPending,TResult Function( String checkInId,  String title,  CalendarDay day,  ReviewDecision decision)?  checkInDecided,TResult Function( String challengeId,  String title,  CalendarDay day,  int points,  bool hasTask)?  penaltyCreated,TResult Function( String challengeId,  String title,  CalendarDay day)?  penaltyWaived,TResult Function( String actorId,  String checkInId,  String title)?  comment,TResult Function( LocalizedText name,  String icon)?  badgeAwarded,TResult Function( String reason)?  warning,TResult Function()?  reportReviewed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FriendRequestEvent() when friendRequest != null:
return friendRequest(_that.actorId);case FriendAcceptedEvent() when friendAccepted != null:
return friendAccepted(_that.actorId);case ChallengeInviteEvent() when challengeInvite != null:
return challengeInvite(_that.actorId,_that.challengeId,_that.title);case ModeratorInviteEvent() when moderatorInvite != null:
return moderatorInvite(_that.actorId,_that.challengeId,_that.title);case ChallengeStartedEvent() when challengeStarted != null:
return challengeStarted(_that.challengeId,_that.title);case ChallengeEndedEvent() when challengeEnded != null:
return challengeEnded(_that.challengeId,_that.title);case ChallengeCancelledEvent() when challengeCancelled != null:
return challengeCancelled(_that.challengeId,_that.title,_that.reason);case TermsChangedEvent() when termsChanged != null:
return termsChanged(_that.challengeId,_that.title);case ReviewPendingEvent() when reviewPending != null:
return reviewPending(_that.challengeId,_that.title,_that.count);case CheckInDecidedEvent() when checkInDecided != null:
return checkInDecided(_that.checkInId,_that.title,_that.day,_that.decision);case PenaltyCreatedEvent() when penaltyCreated != null:
return penaltyCreated(_that.challengeId,_that.title,_that.day,_that.points,_that.hasTask);case PenaltyWaivedEvent() when penaltyWaived != null:
return penaltyWaived(_that.challengeId,_that.title,_that.day);case CommentEvent() when comment != null:
return comment(_that.actorId,_that.checkInId,_that.title);case BadgeAwardedEvent() when badgeAwarded != null:
return badgeAwarded(_that.name,_that.icon);case WarningEvent() when warning != null:
return warning(_that.reason);case ReportReviewedEvent() when reportReviewed != null:
return reportReviewed();case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String actorId)  friendRequest,required TResult Function( String actorId)  friendAccepted,required TResult Function( String actorId,  String challengeId,  String title)  challengeInvite,required TResult Function( String actorId,  String challengeId,  String title)  moderatorInvite,required TResult Function( String challengeId,  String title)  challengeStarted,required TResult Function( String challengeId,  String title)  challengeEnded,required TResult Function( String challengeId,  String title,  CancelReason? reason)  challengeCancelled,required TResult Function( String challengeId,  String title)  termsChanged,required TResult Function( String challengeId,  String title,  int count)  reviewPending,required TResult Function( String checkInId,  String title,  CalendarDay day,  ReviewDecision decision)  checkInDecided,required TResult Function( String challengeId,  String title,  CalendarDay day,  int points,  bool hasTask)  penaltyCreated,required TResult Function( String challengeId,  String title,  CalendarDay day)  penaltyWaived,required TResult Function( String actorId,  String checkInId,  String title)  comment,required TResult Function( LocalizedText name,  String icon)  badgeAwarded,required TResult Function( String reason)  warning,required TResult Function()  reportReviewed,}) {final _that = this;
switch (_that) {
case FriendRequestEvent():
return friendRequest(_that.actorId);case FriendAcceptedEvent():
return friendAccepted(_that.actorId);case ChallengeInviteEvent():
return challengeInvite(_that.actorId,_that.challengeId,_that.title);case ModeratorInviteEvent():
return moderatorInvite(_that.actorId,_that.challengeId,_that.title);case ChallengeStartedEvent():
return challengeStarted(_that.challengeId,_that.title);case ChallengeEndedEvent():
return challengeEnded(_that.challengeId,_that.title);case ChallengeCancelledEvent():
return challengeCancelled(_that.challengeId,_that.title,_that.reason);case TermsChangedEvent():
return termsChanged(_that.challengeId,_that.title);case ReviewPendingEvent():
return reviewPending(_that.challengeId,_that.title,_that.count);case CheckInDecidedEvent():
return checkInDecided(_that.checkInId,_that.title,_that.day,_that.decision);case PenaltyCreatedEvent():
return penaltyCreated(_that.challengeId,_that.title,_that.day,_that.points,_that.hasTask);case PenaltyWaivedEvent():
return penaltyWaived(_that.challengeId,_that.title,_that.day);case CommentEvent():
return comment(_that.actorId,_that.checkInId,_that.title);case BadgeAwardedEvent():
return badgeAwarded(_that.name,_that.icon);case WarningEvent():
return warning(_that.reason);case ReportReviewedEvent():
return reportReviewed();}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String actorId)?  friendRequest,TResult? Function( String actorId)?  friendAccepted,TResult? Function( String actorId,  String challengeId,  String title)?  challengeInvite,TResult? Function( String actorId,  String challengeId,  String title)?  moderatorInvite,TResult? Function( String challengeId,  String title)?  challengeStarted,TResult? Function( String challengeId,  String title)?  challengeEnded,TResult? Function( String challengeId,  String title,  CancelReason? reason)?  challengeCancelled,TResult? Function( String challengeId,  String title)?  termsChanged,TResult? Function( String challengeId,  String title,  int count)?  reviewPending,TResult? Function( String checkInId,  String title,  CalendarDay day,  ReviewDecision decision)?  checkInDecided,TResult? Function( String challengeId,  String title,  CalendarDay day,  int points,  bool hasTask)?  penaltyCreated,TResult? Function( String challengeId,  String title,  CalendarDay day)?  penaltyWaived,TResult? Function( String actorId,  String checkInId,  String title)?  comment,TResult? Function( LocalizedText name,  String icon)?  badgeAwarded,TResult? Function( String reason)?  warning,TResult? Function()?  reportReviewed,}) {final _that = this;
switch (_that) {
case FriendRequestEvent() when friendRequest != null:
return friendRequest(_that.actorId);case FriendAcceptedEvent() when friendAccepted != null:
return friendAccepted(_that.actorId);case ChallengeInviteEvent() when challengeInvite != null:
return challengeInvite(_that.actorId,_that.challengeId,_that.title);case ModeratorInviteEvent() when moderatorInvite != null:
return moderatorInvite(_that.actorId,_that.challengeId,_that.title);case ChallengeStartedEvent() when challengeStarted != null:
return challengeStarted(_that.challengeId,_that.title);case ChallengeEndedEvent() when challengeEnded != null:
return challengeEnded(_that.challengeId,_that.title);case ChallengeCancelledEvent() when challengeCancelled != null:
return challengeCancelled(_that.challengeId,_that.title,_that.reason);case TermsChangedEvent() when termsChanged != null:
return termsChanged(_that.challengeId,_that.title);case ReviewPendingEvent() when reviewPending != null:
return reviewPending(_that.challengeId,_that.title,_that.count);case CheckInDecidedEvent() when checkInDecided != null:
return checkInDecided(_that.checkInId,_that.title,_that.day,_that.decision);case PenaltyCreatedEvent() when penaltyCreated != null:
return penaltyCreated(_that.challengeId,_that.title,_that.day,_that.points,_that.hasTask);case PenaltyWaivedEvent() when penaltyWaived != null:
return penaltyWaived(_that.challengeId,_that.title,_that.day);case CommentEvent() when comment != null:
return comment(_that.actorId,_that.checkInId,_that.title);case BadgeAwardedEvent() when badgeAwarded != null:
return badgeAwarded(_that.name,_that.icon);case WarningEvent() when warning != null:
return warning(_that.reason);case ReportReviewedEvent() when reportReviewed != null:
return reportReviewed();case _:
  return null;

}
}

}

/// @nodoc


class FriendRequestEvent implements NotificationEvent {
  const FriendRequestEvent({required this.actorId});
  

 final  String actorId;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FriendRequestEventCopyWith<FriendRequestEvent> get copyWith => _$FriendRequestEventCopyWithImpl<FriendRequestEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FriendRequestEvent&&(identical(other.actorId, actorId) || other.actorId == actorId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,actorId);
}

@override
String toString() {
    return 'NotificationEvent.friendRequest(actorId: $actorId)';
}


}

/// @nodoc
abstract mixin class $FriendRequestEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $FriendRequestEventCopyWith(FriendRequestEvent value, $Res Function(FriendRequestEvent) _then) = _$FriendRequestEventCopyWithImpl;
@useResult
$Res call({
 String actorId
});




}
/// @nodoc
class _$FriendRequestEventCopyWithImpl<$Res>
    implements $FriendRequestEventCopyWith<$Res> {
  _$FriendRequestEventCopyWithImpl(this._self, this._then);

  final FriendRequestEvent _self;
  final $Res Function(FriendRequestEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? actorId = null,}) {
  return _then(FriendRequestEvent(
actorId: null == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class FriendAcceptedEvent implements NotificationEvent {
  const FriendAcceptedEvent({required this.actorId});
  

 final  String actorId;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FriendAcceptedEventCopyWith<FriendAcceptedEvent> get copyWith => _$FriendAcceptedEventCopyWithImpl<FriendAcceptedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FriendAcceptedEvent&&(identical(other.actorId, actorId) || other.actorId == actorId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,actorId);
}

@override
String toString() {
    return 'NotificationEvent.friendAccepted(actorId: $actorId)';
}


}

/// @nodoc
abstract mixin class $FriendAcceptedEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $FriendAcceptedEventCopyWith(FriendAcceptedEvent value, $Res Function(FriendAcceptedEvent) _then) = _$FriendAcceptedEventCopyWithImpl;
@useResult
$Res call({
 String actorId
});




}
/// @nodoc
class _$FriendAcceptedEventCopyWithImpl<$Res>
    implements $FriendAcceptedEventCopyWith<$Res> {
  _$FriendAcceptedEventCopyWithImpl(this._self, this._then);

  final FriendAcceptedEvent _self;
  final $Res Function(FriendAcceptedEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? actorId = null,}) {
  return _then(FriendAcceptedEvent(
actorId: null == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ChallengeInviteEvent implements NotificationEvent {
  const ChallengeInviteEvent({required this.actorId, required this.challengeId, required this.title});
  

 final  String actorId;
 final  String challengeId;
 final  String title;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengeInviteEventCopyWith<ChallengeInviteEvent> get copyWith => _$ChallengeInviteEventCopyWithImpl<ChallengeInviteEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengeInviteEvent&&(identical(other.actorId, actorId) || other.actorId == actorId)&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode {
    return Object.hash(runtimeType,actorId,challengeId,title);
}

@override
String toString() {
    return 'NotificationEvent.challengeInvite(actorId: $actorId, challengeId: $challengeId, title: $title)';
}


}

/// @nodoc
abstract mixin class $ChallengeInviteEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $ChallengeInviteEventCopyWith(ChallengeInviteEvent value, $Res Function(ChallengeInviteEvent) _then) = _$ChallengeInviteEventCopyWithImpl;
@useResult
$Res call({
 String actorId, String challengeId, String title
});




}
/// @nodoc
class _$ChallengeInviteEventCopyWithImpl<$Res>
    implements $ChallengeInviteEventCopyWith<$Res> {
  _$ChallengeInviteEventCopyWithImpl(this._self, this._then);

  final ChallengeInviteEvent _self;
  final $Res Function(ChallengeInviteEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? actorId = null,Object? challengeId = null,Object? title = null,}) {
  return _then(ChallengeInviteEvent(
actorId: null == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String,challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ModeratorInviteEvent implements NotificationEvent {
  const ModeratorInviteEvent({required this.actorId, required this.challengeId, required this.title});
  

 final  String actorId;
 final  String challengeId;
 final  String title;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModeratorInviteEventCopyWith<ModeratorInviteEvent> get copyWith => _$ModeratorInviteEventCopyWithImpl<ModeratorInviteEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ModeratorInviteEvent&&(identical(other.actorId, actorId) || other.actorId == actorId)&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode {
    return Object.hash(runtimeType,actorId,challengeId,title);
}

@override
String toString() {
    return 'NotificationEvent.moderatorInvite(actorId: $actorId, challengeId: $challengeId, title: $title)';
}


}

/// @nodoc
abstract mixin class $ModeratorInviteEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $ModeratorInviteEventCopyWith(ModeratorInviteEvent value, $Res Function(ModeratorInviteEvent) _then) = _$ModeratorInviteEventCopyWithImpl;
@useResult
$Res call({
 String actorId, String challengeId, String title
});




}
/// @nodoc
class _$ModeratorInviteEventCopyWithImpl<$Res>
    implements $ModeratorInviteEventCopyWith<$Res> {
  _$ModeratorInviteEventCopyWithImpl(this._self, this._then);

  final ModeratorInviteEvent _self;
  final $Res Function(ModeratorInviteEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? actorId = null,Object? challengeId = null,Object? title = null,}) {
  return _then(ModeratorInviteEvent(
actorId: null == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String,challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ChallengeStartedEvent implements NotificationEvent {
  const ChallengeStartedEvent({required this.challengeId, required this.title});
  

 final  String challengeId;
 final  String title;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengeStartedEventCopyWith<ChallengeStartedEvent> get copyWith => _$ChallengeStartedEventCopyWithImpl<ChallengeStartedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengeStartedEvent&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode {
    return Object.hash(runtimeType,challengeId,title);
}

@override
String toString() {
    return 'NotificationEvent.challengeStarted(challengeId: $challengeId, title: $title)';
}


}

/// @nodoc
abstract mixin class $ChallengeStartedEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $ChallengeStartedEventCopyWith(ChallengeStartedEvent value, $Res Function(ChallengeStartedEvent) _then) = _$ChallengeStartedEventCopyWithImpl;
@useResult
$Res call({
 String challengeId, String title
});




}
/// @nodoc
class _$ChallengeStartedEventCopyWithImpl<$Res>
    implements $ChallengeStartedEventCopyWith<$Res> {
  _$ChallengeStartedEventCopyWithImpl(this._self, this._then);

  final ChallengeStartedEvent _self;
  final $Res Function(ChallengeStartedEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? challengeId = null,Object? title = null,}) {
  return _then(ChallengeStartedEvent(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ChallengeEndedEvent implements NotificationEvent {
  const ChallengeEndedEvent({required this.challengeId, required this.title});
  

 final  String challengeId;
 final  String title;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengeEndedEventCopyWith<ChallengeEndedEvent> get copyWith => _$ChallengeEndedEventCopyWithImpl<ChallengeEndedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengeEndedEvent&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode {
    return Object.hash(runtimeType,challengeId,title);
}

@override
String toString() {
    return 'NotificationEvent.challengeEnded(challengeId: $challengeId, title: $title)';
}


}

/// @nodoc
abstract mixin class $ChallengeEndedEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $ChallengeEndedEventCopyWith(ChallengeEndedEvent value, $Res Function(ChallengeEndedEvent) _then) = _$ChallengeEndedEventCopyWithImpl;
@useResult
$Res call({
 String challengeId, String title
});




}
/// @nodoc
class _$ChallengeEndedEventCopyWithImpl<$Res>
    implements $ChallengeEndedEventCopyWith<$Res> {
  _$ChallengeEndedEventCopyWithImpl(this._self, this._then);

  final ChallengeEndedEvent _self;
  final $Res Function(ChallengeEndedEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? challengeId = null,Object? title = null,}) {
  return _then(ChallengeEndedEvent(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ChallengeCancelledEvent implements NotificationEvent {
  const ChallengeCancelledEvent({required this.challengeId, required this.title, this.reason});
  

 final  String challengeId;
 final  String title;
/// `null` if the owner did it.
 final  CancelReason? reason;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChallengeCancelledEventCopyWith<ChallengeCancelledEvent> get copyWith => _$ChallengeCancelledEventCopyWithImpl<ChallengeCancelledEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChallengeCancelledEvent&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.title, title) || other.title == title)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,challengeId,title,reason);
}

@override
String toString() {
    return 'NotificationEvent.challengeCancelled(challengeId: $challengeId, title: $title, reason: $reason)';
}


}

/// @nodoc
abstract mixin class $ChallengeCancelledEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $ChallengeCancelledEventCopyWith(ChallengeCancelledEvent value, $Res Function(ChallengeCancelledEvent) _then) = _$ChallengeCancelledEventCopyWithImpl;
@useResult
$Res call({
 String challengeId, String title, CancelReason? reason
});




}
/// @nodoc
class _$ChallengeCancelledEventCopyWithImpl<$Res>
    implements $ChallengeCancelledEventCopyWith<$Res> {
  _$ChallengeCancelledEventCopyWithImpl(this._self, this._then);

  final ChallengeCancelledEvent _self;
  final $Res Function(ChallengeCancelledEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? challengeId = null,Object? title = null,Object? reason = freezed,}) {
  return _then(ChallengeCancelledEvent(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as CancelReason?,
  ));
}


}

/// @nodoc


class TermsChangedEvent implements NotificationEvent {
  const TermsChangedEvent({required this.challengeId, required this.title});
  

 final  String challengeId;
 final  String title;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TermsChangedEventCopyWith<TermsChangedEvent> get copyWith => _$TermsChangedEventCopyWithImpl<TermsChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TermsChangedEvent&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode {
    return Object.hash(runtimeType,challengeId,title);
}

@override
String toString() {
    return 'NotificationEvent.termsChanged(challengeId: $challengeId, title: $title)';
}


}

/// @nodoc
abstract mixin class $TermsChangedEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $TermsChangedEventCopyWith(TermsChangedEvent value, $Res Function(TermsChangedEvent) _then) = _$TermsChangedEventCopyWithImpl;
@useResult
$Res call({
 String challengeId, String title
});




}
/// @nodoc
class _$TermsChangedEventCopyWithImpl<$Res>
    implements $TermsChangedEventCopyWith<$Res> {
  _$TermsChangedEventCopyWithImpl(this._self, this._then);

  final TermsChangedEvent _self;
  final $Res Function(TermsChangedEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? challengeId = null,Object? title = null,}) {
  return _then(TermsChangedEvent(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ReviewPendingEvent implements NotificationEvent {
  const ReviewPendingEvent({required this.challengeId, required this.title, required this.count});
  

 final  String challengeId;
 final  String title;
 final  int count;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewPendingEventCopyWith<ReviewPendingEvent> get copyWith => _$ReviewPendingEventCopyWithImpl<ReviewPendingEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewPendingEvent&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.title, title) || other.title == title)&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,challengeId,title,count);
}

@override
String toString() {
    return 'NotificationEvent.reviewPending(challengeId: $challengeId, title: $title, count: $count)';
}


}

/// @nodoc
abstract mixin class $ReviewPendingEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $ReviewPendingEventCopyWith(ReviewPendingEvent value, $Res Function(ReviewPendingEvent) _then) = _$ReviewPendingEventCopyWithImpl;
@useResult
$Res call({
 String challengeId, String title, int count
});




}
/// @nodoc
class _$ReviewPendingEventCopyWithImpl<$Res>
    implements $ReviewPendingEventCopyWith<$Res> {
  _$ReviewPendingEventCopyWithImpl(this._self, this._then);

  final ReviewPendingEvent _self;
  final $Res Function(ReviewPendingEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? challengeId = null,Object? title = null,Object? count = null,}) {
  return _then(ReviewPendingEvent(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CheckInDecidedEvent implements NotificationEvent {
  const CheckInDecidedEvent({required this.checkInId, required this.title, required this.day, required this.decision});
  

 final  String checkInId;
 final  String title;
 final  CalendarDay day;
 final  ReviewDecision decision;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckInDecidedEventCopyWith<CheckInDecidedEvent> get copyWith => _$CheckInDecidedEventCopyWithImpl<CheckInDecidedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckInDecidedEvent&&(identical(other.checkInId, checkInId) || other.checkInId == checkInId)&&(identical(other.title, title) || other.title == title)&&(identical(other.day, day) || other.day == day)&&(identical(other.decision, decision) || other.decision == decision));
}


@override
int get hashCode {
    return Object.hash(runtimeType,checkInId,title,day,decision);
}

@override
String toString() {
    return 'NotificationEvent.checkInDecided(checkInId: $checkInId, title: $title, day: $day, decision: $decision)';
}


}

/// @nodoc
abstract mixin class $CheckInDecidedEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $CheckInDecidedEventCopyWith(CheckInDecidedEvent value, $Res Function(CheckInDecidedEvent) _then) = _$CheckInDecidedEventCopyWithImpl;
@useResult
$Res call({
 String checkInId, String title, CalendarDay day, ReviewDecision decision
});




}
/// @nodoc
class _$CheckInDecidedEventCopyWithImpl<$Res>
    implements $CheckInDecidedEventCopyWith<$Res> {
  _$CheckInDecidedEventCopyWithImpl(this._self, this._then);

  final CheckInDecidedEvent _self;
  final $Res Function(CheckInDecidedEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? checkInId = null,Object? title = null,Object? day = null,Object? decision = null,}) {
  return _then(CheckInDecidedEvent(
checkInId: null == checkInId ? _self.checkInId : checkInId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as CalendarDay,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as ReviewDecision,
  ));
}


}

/// @nodoc


class PenaltyCreatedEvent implements NotificationEvent {
  const PenaltyCreatedEvent({required this.challengeId, required this.title, required this.day, required this.points, required this.hasTask});
  

 final  String challengeId;
 final  String title;
 final  CalendarDay day;
 final  int points;
 final  bool hasTask;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PenaltyCreatedEventCopyWith<PenaltyCreatedEvent> get copyWith => _$PenaltyCreatedEventCopyWithImpl<PenaltyCreatedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PenaltyCreatedEvent&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.title, title) || other.title == title)&&(identical(other.day, day) || other.day == day)&&(identical(other.points, points) || other.points == points)&&(identical(other.hasTask, hasTask) || other.hasTask == hasTask));
}


@override
int get hashCode {
    return Object.hash(runtimeType,challengeId,title,day,points,hasTask);
}

@override
String toString() {
    return 'NotificationEvent.penaltyCreated(challengeId: $challengeId, title: $title, day: $day, points: $points, hasTask: $hasTask)';
}


}

/// @nodoc
abstract mixin class $PenaltyCreatedEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $PenaltyCreatedEventCopyWith(PenaltyCreatedEvent value, $Res Function(PenaltyCreatedEvent) _then) = _$PenaltyCreatedEventCopyWithImpl;
@useResult
$Res call({
 String challengeId, String title, CalendarDay day, int points, bool hasTask
});




}
/// @nodoc
class _$PenaltyCreatedEventCopyWithImpl<$Res>
    implements $PenaltyCreatedEventCopyWith<$Res> {
  _$PenaltyCreatedEventCopyWithImpl(this._self, this._then);

  final PenaltyCreatedEvent _self;
  final $Res Function(PenaltyCreatedEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? challengeId = null,Object? title = null,Object? day = null,Object? points = null,Object? hasTask = null,}) {
  return _then(PenaltyCreatedEvent(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as CalendarDay,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,hasTask: null == hasTask ? _self.hasTask : hasTask // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class PenaltyWaivedEvent implements NotificationEvent {
  const PenaltyWaivedEvent({required this.challengeId, required this.title, required this.day});
  

 final  String challengeId;
 final  String title;
 final  CalendarDay day;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PenaltyWaivedEventCopyWith<PenaltyWaivedEvent> get copyWith => _$PenaltyWaivedEventCopyWithImpl<PenaltyWaivedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PenaltyWaivedEvent&&(identical(other.challengeId, challengeId) || other.challengeId == challengeId)&&(identical(other.title, title) || other.title == title)&&(identical(other.day, day) || other.day == day));
}


@override
int get hashCode {
    return Object.hash(runtimeType,challengeId,title,day);
}

@override
String toString() {
    return 'NotificationEvent.penaltyWaived(challengeId: $challengeId, title: $title, day: $day)';
}


}

/// @nodoc
abstract mixin class $PenaltyWaivedEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $PenaltyWaivedEventCopyWith(PenaltyWaivedEvent value, $Res Function(PenaltyWaivedEvent) _then) = _$PenaltyWaivedEventCopyWithImpl;
@useResult
$Res call({
 String challengeId, String title, CalendarDay day
});




}
/// @nodoc
class _$PenaltyWaivedEventCopyWithImpl<$Res>
    implements $PenaltyWaivedEventCopyWith<$Res> {
  _$PenaltyWaivedEventCopyWithImpl(this._self, this._then);

  final PenaltyWaivedEvent _self;
  final $Res Function(PenaltyWaivedEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? challengeId = null,Object? title = null,Object? day = null,}) {
  return _then(PenaltyWaivedEvent(
challengeId: null == challengeId ? _self.challengeId : challengeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as CalendarDay,
  ));
}


}

/// @nodoc


class CommentEvent implements NotificationEvent {
  const CommentEvent({required this.actorId, required this.checkInId, required this.title});
  

 final  String actorId;
 final  String checkInId;
 final  String title;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommentEventCopyWith<CommentEvent> get copyWith => _$CommentEventCopyWithImpl<CommentEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CommentEvent&&(identical(other.actorId, actorId) || other.actorId == actorId)&&(identical(other.checkInId, checkInId) || other.checkInId == checkInId)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode {
    return Object.hash(runtimeType,actorId,checkInId,title);
}

@override
String toString() {
    return 'NotificationEvent.comment(actorId: $actorId, checkInId: $checkInId, title: $title)';
}


}

/// @nodoc
abstract mixin class $CommentEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $CommentEventCopyWith(CommentEvent value, $Res Function(CommentEvent) _then) = _$CommentEventCopyWithImpl;
@useResult
$Res call({
 String actorId, String checkInId, String title
});




}
/// @nodoc
class _$CommentEventCopyWithImpl<$Res>
    implements $CommentEventCopyWith<$Res> {
  _$CommentEventCopyWithImpl(this._self, this._then);

  final CommentEvent _self;
  final $Res Function(CommentEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? actorId = null,Object? checkInId = null,Object? title = null,}) {
  return _then(CommentEvent(
actorId: null == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String,checkInId: null == checkInId ? _self.checkInId : checkInId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class BadgeAwardedEvent implements NotificationEvent {
  const BadgeAwardedEvent({required this.name, required this.icon});
  

 final  LocalizedText name;
 final  String icon;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BadgeAwardedEventCopyWith<BadgeAwardedEvent> get copyWith => _$BadgeAwardedEventCopyWithImpl<BadgeAwardedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BadgeAwardedEvent&&(identical(other.name, name) || other.name == name)&&(identical(other.icon, icon) || other.icon == icon));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,icon);
}

@override
String toString() {
    return 'NotificationEvent.badgeAwarded(name: $name, icon: $icon)';
}


}

/// @nodoc
abstract mixin class $BadgeAwardedEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $BadgeAwardedEventCopyWith(BadgeAwardedEvent value, $Res Function(BadgeAwardedEvent) _then) = _$BadgeAwardedEventCopyWithImpl;
@useResult
$Res call({
 LocalizedText name, String icon
});


$LocalizedTextCopyWith<$Res> get name;

}
/// @nodoc
class _$BadgeAwardedEventCopyWithImpl<$Res>
    implements $BadgeAwardedEventCopyWith<$Res> {
  _$BadgeAwardedEventCopyWithImpl(this._self, this._then);

  final BadgeAwardedEvent _self;
  final $Res Function(BadgeAwardedEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? icon = null,}) {
  return _then(BadgeAwardedEvent(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as LocalizedText,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get name {
  
  return $LocalizedTextCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}
}

/// @nodoc


class WarningEvent implements NotificationEvent {
  const WarningEvent({required this.reason});
  

 final  String reason;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WarningEventCopyWith<WarningEvent> get copyWith => _$WarningEventCopyWithImpl<WarningEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WarningEvent&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'NotificationEvent.warning(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $WarningEventCopyWith<$Res> implements $NotificationEventCopyWith<$Res> {
  factory $WarningEventCopyWith(WarningEvent value, $Res Function(WarningEvent) _then) = _$WarningEventCopyWithImpl;
@useResult
$Res call({
 String reason
});




}
/// @nodoc
class _$WarningEventCopyWithImpl<$Res>
    implements $WarningEventCopyWith<$Res> {
  _$WarningEventCopyWithImpl(this._self, this._then);

  final WarningEvent _self;
  final $Res Function(WarningEvent) _then;

/// Create a copy of NotificationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(WarningEvent(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ReportReviewedEvent implements NotificationEvent {
  const ReportReviewedEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportReviewedEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationEvent.reportReviewed()';
}


}




// dart format on
