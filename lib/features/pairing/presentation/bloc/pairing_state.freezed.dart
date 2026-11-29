// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pairing_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PairingState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PairingState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PairingState()';
}


}

/// @nodoc
class $PairingStateCopyWith<$Res>  {
$PairingStateCopyWith(PairingState _, $Res Function(PairingState) __);
}


/// Adds pattern-matching-related methods to [PairingState].
extension PairingStatePatterns on PairingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PairingLoading value)?  loading,TResult Function( PairingInvite value)?  invite,TResult Function( PairingEntering value)?  entering,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PairingLoading() when loading != null:
return loading(_that);case PairingInvite() when invite != null:
return invite(_that);case PairingEntering() when entering != null:
return entering(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PairingLoading value)  loading,required TResult Function( PairingInvite value)  invite,required TResult Function( PairingEntering value)  entering,}){
final _that = this;
switch (_that) {
case PairingLoading():
return loading(_that);case PairingInvite():
return invite(_that);case PairingEntering():
return entering(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PairingLoading value)?  loading,TResult? Function( PairingInvite value)?  invite,TResult? Function( PairingEntering value)?  entering,}){
final _that = this;
switch (_that) {
case PairingLoading() when loading != null:
return loading(_that);case PairingInvite() when invite != null:
return invite(_that);case PairingEntering() when entering != null:
return entering(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( Partnership space,  bool refreshing)?  invite,TResult Function( String code,  String? errorCode,  bool submitting,  bool askBring)?  entering,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PairingLoading() when loading != null:
return loading();case PairingInvite() when invite != null:
return invite(_that.space,_that.refreshing);case PairingEntering() when entering != null:
return entering(_that.code,_that.errorCode,_that.submitting,_that.askBring);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( Partnership space,  bool refreshing)  invite,required TResult Function( String code,  String? errorCode,  bool submitting,  bool askBring)  entering,}) {final _that = this;
switch (_that) {
case PairingLoading():
return loading();case PairingInvite():
return invite(_that.space,_that.refreshing);case PairingEntering():
return entering(_that.code,_that.errorCode,_that.submitting,_that.askBring);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( Partnership space,  bool refreshing)?  invite,TResult? Function( String code,  String? errorCode,  bool submitting,  bool askBring)?  entering,}) {final _that = this;
switch (_that) {
case PairingLoading() when loading != null:
return loading();case PairingInvite() when invite != null:
return invite(_that.space,_that.refreshing);case PairingEntering() when entering != null:
return entering(_that.code,_that.errorCode,_that.submitting,_that.askBring);case _:
  return null;

}
}

}

/// @nodoc


class PairingLoading implements PairingState {
  const PairingLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PairingLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PairingState.loading()';
}


}




/// @nodoc


class PairingInvite implements PairingState {
  const PairingInvite(this.space, {this.refreshing = false});
  

 final  Partnership space;
@JsonKey() final  bool refreshing;

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PairingInviteCopyWith<PairingInvite> get copyWith => _$PairingInviteCopyWithImpl<PairingInvite>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PairingInvite&&(identical(other.space, space) || other.space == space)&&(identical(other.refreshing, refreshing) || other.refreshing == refreshing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,space,refreshing);
}

@override
String toString() {
    return 'PairingState.invite(space: $space, refreshing: $refreshing)';
}


}

/// @nodoc
abstract mixin class $PairingInviteCopyWith<$Res> implements $PairingStateCopyWith<$Res> {
  factory $PairingInviteCopyWith(PairingInvite value, $Res Function(PairingInvite) _then) = _$PairingInviteCopyWithImpl;
@useResult
$Res call({
 Partnership space, bool refreshing
});


$PartnershipCopyWith<$Res> get space;

}
/// @nodoc
class _$PairingInviteCopyWithImpl<$Res>
    implements $PairingInviteCopyWith<$Res> {
  _$PairingInviteCopyWithImpl(this._self, this._then);

  final PairingInvite _self;
  final $Res Function(PairingInvite) _then;

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? space = null,Object? refreshing = null,}) {
  return _then(PairingInvite(
null == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as Partnership,refreshing: null == refreshing ? _self.refreshing : refreshing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnershipCopyWith<$Res> get space {
  
  return $PartnershipCopyWith<$Res>(_self.space, (value) {
    return _then(_self.copyWith(space: value));
  });
}
}

/// @nodoc


class PairingEntering implements PairingState {
  const PairingEntering({this.code = '', this.errorCode, this.submitting = false, this.askBring = false});
  

@JsonKey() final  String code;
 final  String? errorCode;
@JsonKey() final  bool submitting;
@JsonKey() final  bool askBring;

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PairingEnteringCopyWith<PairingEntering> get copyWith => _$PairingEnteringCopyWithImpl<PairingEntering>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PairingEntering&&(identical(other.code, code) || other.code == code)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.askBring, askBring) || other.askBring == askBring));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,errorCode,submitting,askBring);
}

@override
String toString() {
    return 'PairingState.entering(code: $code, errorCode: $errorCode, submitting: $submitting, askBring: $askBring)';
}


}

/// @nodoc
abstract mixin class $PairingEnteringCopyWith<$Res> implements $PairingStateCopyWith<$Res> {
  factory $PairingEnteringCopyWith(PairingEntering value, $Res Function(PairingEntering) _then) = _$PairingEnteringCopyWithImpl;
@useResult
$Res call({
 String code, String? errorCode, bool submitting, bool askBring
});




}
/// @nodoc
class _$PairingEnteringCopyWithImpl<$Res>
    implements $PairingEnteringCopyWith<$Res> {
  _$PairingEnteringCopyWithImpl(this._self, this._then);

  final PairingEntering _self;
  final $Res Function(PairingEntering) _then;

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,Object? errorCode = freezed,Object? submitting = null,Object? askBring = null,}) {
  return _then(PairingEntering(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,askBring: null == askBring ? _self.askBring : askBring // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
