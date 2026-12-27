// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SessionState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionState()';
}


}

/// @nodoc
class $SessionStateCopyWith<$Res>  {
$SessionStateCopyWith(SessionState _, $Res Function(SessionState) __);
}


/// Adds pattern-matching-related methods to [SessionState].
extension SessionStatePatterns on SessionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SessionLoading value)?  loading,TResult Function( SessionSignedOut value)?  signedOut,TResult Function( SessionOffline value)?  offline,TResult Function( SessionNeedsProfile value)?  needsProfile,TResult Function( SessionSettingUp value)?  settingUp,TResult Function( SessionInvite value)?  invite,TResult Function( SessionGuestData value)?  guestData,TResult Function( SessionReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SessionLoading() when loading != null:
return loading(_that);case SessionSignedOut() when signedOut != null:
return signedOut(_that);case SessionOffline() when offline != null:
return offline(_that);case SessionNeedsProfile() when needsProfile != null:
return needsProfile(_that);case SessionSettingUp() when settingUp != null:
return settingUp(_that);case SessionInvite() when invite != null:
return invite(_that);case SessionGuestData() when guestData != null:
return guestData(_that);case SessionReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SessionLoading value)  loading,required TResult Function( SessionSignedOut value)  signedOut,required TResult Function( SessionOffline value)  offline,required TResult Function( SessionNeedsProfile value)  needsProfile,required TResult Function( SessionSettingUp value)  settingUp,required TResult Function( SessionInvite value)  invite,required TResult Function( SessionGuestData value)  guestData,required TResult Function( SessionReady value)  ready,}){
final _that = this;
switch (_that) {
case SessionLoading():
return loading(_that);case SessionSignedOut():
return signedOut(_that);case SessionOffline():
return offline(_that);case SessionNeedsProfile():
return needsProfile(_that);case SessionSettingUp():
return settingUp(_that);case SessionInvite():
return invite(_that);case SessionGuestData():
return guestData(_that);case SessionReady():
return ready(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SessionLoading value)?  loading,TResult? Function( SessionSignedOut value)?  signedOut,TResult? Function( SessionOffline value)?  offline,TResult? Function( SessionNeedsProfile value)?  needsProfile,TResult? Function( SessionSettingUp value)?  settingUp,TResult? Function( SessionInvite value)?  invite,TResult? Function( SessionGuestData value)?  guestData,TResult? Function( SessionReady value)?  ready,}){
final _that = this;
switch (_that) {
case SessionLoading() when loading != null:
return loading(_that);case SessionSignedOut() when signedOut != null:
return signedOut(_that);case SessionOffline() when offline != null:
return offline(_that);case SessionNeedsProfile() when needsProfile != null:
return needsProfile(_that);case SessionSettingUp() when settingUp != null:
return settingUp(_that);case SessionInvite() when invite != null:
return invite(_that);case SessionGuestData() when guestData != null:
return guestData(_that);case SessionReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( bool canStartGuest)?  signedOut,TResult Function( AuthUser user)?  offline,TResult Function( AuthUser user)?  needsProfile,TResult Function( AuthUser user)?  settingUp,TResult Function( AuthUser user,  Partnership partnership)?  invite,TResult Function( AuthUser user,  Partnership partnership,  bool moneyStays)?  guestData,TResult Function( AuthUser user,  Partnership partnership)?  ready,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SessionLoading() when loading != null:
return loading();case SessionSignedOut() when signedOut != null:
return signedOut(_that.canStartGuest);case SessionOffline() when offline != null:
return offline(_that.user);case SessionNeedsProfile() when needsProfile != null:
return needsProfile(_that.user);case SessionSettingUp() when settingUp != null:
return settingUp(_that.user);case SessionInvite() when invite != null:
return invite(_that.user,_that.partnership);case SessionGuestData() when guestData != null:
return guestData(_that.user,_that.partnership,_that.moneyStays);case SessionReady() when ready != null:
return ready(_that.user,_that.partnership);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( bool canStartGuest)  signedOut,required TResult Function( AuthUser user)  offline,required TResult Function( AuthUser user)  needsProfile,required TResult Function( AuthUser user)  settingUp,required TResult Function( AuthUser user,  Partnership partnership)  invite,required TResult Function( AuthUser user,  Partnership partnership,  bool moneyStays)  guestData,required TResult Function( AuthUser user,  Partnership partnership)  ready,}) {final _that = this;
switch (_that) {
case SessionLoading():
return loading();case SessionSignedOut():
return signedOut(_that.canStartGuest);case SessionOffline():
return offline(_that.user);case SessionNeedsProfile():
return needsProfile(_that.user);case SessionSettingUp():
return settingUp(_that.user);case SessionInvite():
return invite(_that.user,_that.partnership);case SessionGuestData():
return guestData(_that.user,_that.partnership,_that.moneyStays);case SessionReady():
return ready(_that.user,_that.partnership);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( bool canStartGuest)?  signedOut,TResult? Function( AuthUser user)?  offline,TResult? Function( AuthUser user)?  needsProfile,TResult? Function( AuthUser user)?  settingUp,TResult? Function( AuthUser user,  Partnership partnership)?  invite,TResult? Function( AuthUser user,  Partnership partnership,  bool moneyStays)?  guestData,TResult? Function( AuthUser user,  Partnership partnership)?  ready,}) {final _that = this;
switch (_that) {
case SessionLoading() when loading != null:
return loading();case SessionSignedOut() when signedOut != null:
return signedOut(_that.canStartGuest);case SessionOffline() when offline != null:
return offline(_that.user);case SessionNeedsProfile() when needsProfile != null:
return needsProfile(_that.user);case SessionSettingUp() when settingUp != null:
return settingUp(_that.user);case SessionInvite() when invite != null:
return invite(_that.user,_that.partnership);case SessionGuestData() when guestData != null:
return guestData(_that.user,_that.partnership,_that.moneyStays);case SessionReady() when ready != null:
return ready(_that.user,_that.partnership);case _:
  return null;

}
}

}

/// @nodoc


class SessionLoading implements SessionState {
  const SessionLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionState.loading()';
}


}




/// @nodoc


class SessionSignedOut implements SessionState {
  const SessionSignedOut({this.canStartGuest = true});
  

@JsonKey() final  bool canStartGuest;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionSignedOutCopyWith<SessionSignedOut> get copyWith => _$SessionSignedOutCopyWithImpl<SessionSignedOut>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionSignedOut&&(identical(other.canStartGuest, canStartGuest) || other.canStartGuest == canStartGuest));
}


@override
int get hashCode {
    return Object.hash(runtimeType,canStartGuest);
}

@override
String toString() {
    return 'SessionState.signedOut(canStartGuest: $canStartGuest)';
}


}

/// @nodoc
abstract mixin class $SessionSignedOutCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionSignedOutCopyWith(SessionSignedOut value, $Res Function(SessionSignedOut) _then) = _$SessionSignedOutCopyWithImpl;
@useResult
$Res call({
 bool canStartGuest
});




}
/// @nodoc
class _$SessionSignedOutCopyWithImpl<$Res>
    implements $SessionSignedOutCopyWith<$Res> {
  _$SessionSignedOutCopyWithImpl(this._self, this._then);

  final SessionSignedOut _self;
  final $Res Function(SessionSignedOut) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? canStartGuest = null,}) {
  return _then(SessionSignedOut(
canStartGuest: null == canStartGuest ? _self.canStartGuest : canStartGuest // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class SessionOffline implements SessionState {
  const SessionOffline(this.user);
  

 final  AuthUser user;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionOfflineCopyWith<SessionOffline> get copyWith => _$SessionOfflineCopyWithImpl<SessionOffline>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionOffline&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user);
}

@override
String toString() {
    return 'SessionState.offline(user: $user)';
}


}

/// @nodoc
abstract mixin class $SessionOfflineCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionOfflineCopyWith(SessionOffline value, $Res Function(SessionOffline) _then) = _$SessionOfflineCopyWithImpl;
@useResult
$Res call({
 AuthUser user
});


$AuthUserCopyWith<$Res> get user;

}
/// @nodoc
class _$SessionOfflineCopyWithImpl<$Res>
    implements $SessionOfflineCopyWith<$Res> {
  _$SessionOfflineCopyWithImpl(this._self, this._then);

  final SessionOffline _self;
  final $Res Function(SessionOffline) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,}) {
  return _then(SessionOffline(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthUser,
  ));
}

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserCopyWith<$Res> get user {
  
  return $AuthUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

/// @nodoc


class SessionNeedsProfile implements SessionState {
  const SessionNeedsProfile(this.user);
  

 final  AuthUser user;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionNeedsProfileCopyWith<SessionNeedsProfile> get copyWith => _$SessionNeedsProfileCopyWithImpl<SessionNeedsProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionNeedsProfile&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user);
}

@override
String toString() {
    return 'SessionState.needsProfile(user: $user)';
}


}

/// @nodoc
abstract mixin class $SessionNeedsProfileCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionNeedsProfileCopyWith(SessionNeedsProfile value, $Res Function(SessionNeedsProfile) _then) = _$SessionNeedsProfileCopyWithImpl;
@useResult
$Res call({
 AuthUser user
});


$AuthUserCopyWith<$Res> get user;

}
/// @nodoc
class _$SessionNeedsProfileCopyWithImpl<$Res>
    implements $SessionNeedsProfileCopyWith<$Res> {
  _$SessionNeedsProfileCopyWithImpl(this._self, this._then);

  final SessionNeedsProfile _self;
  final $Res Function(SessionNeedsProfile) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,}) {
  return _then(SessionNeedsProfile(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthUser,
  ));
}

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserCopyWith<$Res> get user {
  
  return $AuthUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

/// @nodoc


class SessionSettingUp implements SessionState {
  const SessionSettingUp(this.user);
  

 final  AuthUser user;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionSettingUpCopyWith<SessionSettingUp> get copyWith => _$SessionSettingUpCopyWithImpl<SessionSettingUp>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionSettingUp&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user);
}

@override
String toString() {
    return 'SessionState.settingUp(user: $user)';
}


}

/// @nodoc
abstract mixin class $SessionSettingUpCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionSettingUpCopyWith(SessionSettingUp value, $Res Function(SessionSettingUp) _then) = _$SessionSettingUpCopyWithImpl;
@useResult
$Res call({
 AuthUser user
});


$AuthUserCopyWith<$Res> get user;

}
/// @nodoc
class _$SessionSettingUpCopyWithImpl<$Res>
    implements $SessionSettingUpCopyWith<$Res> {
  _$SessionSettingUpCopyWithImpl(this._self, this._then);

  final SessionSettingUp _self;
  final $Res Function(SessionSettingUp) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,}) {
  return _then(SessionSettingUp(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthUser,
  ));
}

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserCopyWith<$Res> get user {
  
  return $AuthUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

/// @nodoc


class SessionInvite implements SessionState {
  const SessionInvite(this.user, this.partnership);
  

 final  AuthUser user;
 final  Partnership partnership;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionInviteCopyWith<SessionInvite> get copyWith => _$SessionInviteCopyWithImpl<SessionInvite>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionInvite&&(identical(other.user, user) || other.user == user)&&(identical(other.partnership, partnership) || other.partnership == partnership));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user,partnership);
}

@override
String toString() {
    return 'SessionState.invite(user: $user, partnership: $partnership)';
}


}

/// @nodoc
abstract mixin class $SessionInviteCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionInviteCopyWith(SessionInvite value, $Res Function(SessionInvite) _then) = _$SessionInviteCopyWithImpl;
@useResult
$Res call({
 AuthUser user, Partnership partnership
});


$AuthUserCopyWith<$Res> get user;$PartnershipCopyWith<$Res> get partnership;

}
/// @nodoc
class _$SessionInviteCopyWithImpl<$Res>
    implements $SessionInviteCopyWith<$Res> {
  _$SessionInviteCopyWithImpl(this._self, this._then);

  final SessionInvite _self;
  final $Res Function(SessionInvite) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,Object? partnership = null,}) {
  return _then(SessionInvite(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthUser,null == partnership ? _self.partnership : partnership // ignore: cast_nullable_to_non_nullable
as Partnership,
  ));
}

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserCopyWith<$Res> get user {
  
  return $AuthUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnershipCopyWith<$Res> get partnership {
  
  return $PartnershipCopyWith<$Res>(_self.partnership, (value) {
    return _then(_self.copyWith(partnership: value));
  });
}
}

/// @nodoc


class SessionGuestData implements SessionState {
  const SessionGuestData(this.user, this.partnership, {required this.moneyStays});
  

 final  AuthUser user;
 final  Partnership partnership;
 final  bool moneyStays;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionGuestDataCopyWith<SessionGuestData> get copyWith => _$SessionGuestDataCopyWithImpl<SessionGuestData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionGuestData&&(identical(other.user, user) || other.user == user)&&(identical(other.partnership, partnership) || other.partnership == partnership)&&(identical(other.moneyStays, moneyStays) || other.moneyStays == moneyStays));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user,partnership,moneyStays);
}

@override
String toString() {
    return 'SessionState.guestData(user: $user, partnership: $partnership, moneyStays: $moneyStays)';
}


}

/// @nodoc
abstract mixin class $SessionGuestDataCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionGuestDataCopyWith(SessionGuestData value, $Res Function(SessionGuestData) _then) = _$SessionGuestDataCopyWithImpl;
@useResult
$Res call({
 AuthUser user, Partnership partnership, bool moneyStays
});


$AuthUserCopyWith<$Res> get user;$PartnershipCopyWith<$Res> get partnership;

}
/// @nodoc
class _$SessionGuestDataCopyWithImpl<$Res>
    implements $SessionGuestDataCopyWith<$Res> {
  _$SessionGuestDataCopyWithImpl(this._self, this._then);

  final SessionGuestData _self;
  final $Res Function(SessionGuestData) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,Object? partnership = null,Object? moneyStays = null,}) {
  return _then(SessionGuestData(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthUser,null == partnership ? _self.partnership : partnership // ignore: cast_nullable_to_non_nullable
as Partnership,moneyStays: null == moneyStays ? _self.moneyStays : moneyStays // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserCopyWith<$Res> get user {
  
  return $AuthUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnershipCopyWith<$Res> get partnership {
  
  return $PartnershipCopyWith<$Res>(_self.partnership, (value) {
    return _then(_self.copyWith(partnership: value));
  });
}
}

/// @nodoc


class SessionReady implements SessionState {
  const SessionReady(this.user, this.partnership);
  

 final  AuthUser user;
 final  Partnership partnership;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionReadyCopyWith<SessionReady> get copyWith => _$SessionReadyCopyWithImpl<SessionReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionReady&&(identical(other.user, user) || other.user == user)&&(identical(other.partnership, partnership) || other.partnership == partnership));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user,partnership);
}

@override
String toString() {
    return 'SessionState.ready(user: $user, partnership: $partnership)';
}


}

/// @nodoc
abstract mixin class $SessionReadyCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionReadyCopyWith(SessionReady value, $Res Function(SessionReady) _then) = _$SessionReadyCopyWithImpl;
@useResult
$Res call({
 AuthUser user, Partnership partnership
});


$AuthUserCopyWith<$Res> get user;$PartnershipCopyWith<$Res> get partnership;

}
/// @nodoc
class _$SessionReadyCopyWithImpl<$Res>
    implements $SessionReadyCopyWith<$Res> {
  _$SessionReadyCopyWithImpl(this._self, this._then);

  final SessionReady _self;
  final $Res Function(SessionReady) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,Object? partnership = null,}) {
  return _then(SessionReady(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthUser,null == partnership ? _self.partnership : partnership // ignore: cast_nullable_to_non_nullable
as Partnership,
  ));
}

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserCopyWith<$Res> get user {
  
  return $AuthUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnershipCopyWith<$Res> get partnership {
  
  return $PartnershipCopyWith<$Res>(_self.partnership, (value) {
    return _then(_self.copyWith(partnership: value));
  });
}
}

// dart format on
