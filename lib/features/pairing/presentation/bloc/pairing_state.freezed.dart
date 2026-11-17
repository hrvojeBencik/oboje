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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PairingChoose value)?  choose,TResult Function( PairingGenerating value)?  generating,TResult Function( PairingWaiting value)?  waiting,TResult Function( PairingConnected value)?  connected,TResult Function( PairingEntering value)?  entering,TResult Function( PairingFailureState value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PairingChoose() when choose != null:
return choose(_that);case PairingGenerating() when generating != null:
return generating(_that);case PairingWaiting() when waiting != null:
return waiting(_that);case PairingConnected() when connected != null:
return connected(_that);case PairingEntering() when entering != null:
return entering(_that);case PairingFailureState() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PairingChoose value)  choose,required TResult Function( PairingGenerating value)  generating,required TResult Function( PairingWaiting value)  waiting,required TResult Function( PairingConnected value)  connected,required TResult Function( PairingEntering value)  entering,required TResult Function( PairingFailureState value)  failure,}){
final _that = this;
switch (_that) {
case PairingChoose():
return choose(_that);case PairingGenerating():
return generating(_that);case PairingWaiting():
return waiting(_that);case PairingConnected():
return connected(_that);case PairingEntering():
return entering(_that);case PairingFailureState():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PairingChoose value)?  choose,TResult? Function( PairingGenerating value)?  generating,TResult? Function( PairingWaiting value)?  waiting,TResult? Function( PairingConnected value)?  connected,TResult? Function( PairingEntering value)?  entering,TResult? Function( PairingFailureState value)?  failure,}){
final _that = this;
switch (_that) {
case PairingChoose() when choose != null:
return choose(_that);case PairingGenerating() when generating != null:
return generating(_that);case PairingWaiting() when waiting != null:
return waiting(_that);case PairingConnected() when connected != null:
return connected(_that);case PairingEntering() when entering != null:
return entering(_that);case PairingFailureState() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( bool hasArchived)?  choose,TResult Function()?  generating,TResult Function( Partnership pending)?  waiting,TResult Function( String partnerName)?  connected,TResult Function( String code,  String? errorCode,  bool submitting)?  entering,TResult Function( String code)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PairingChoose() when choose != null:
return choose(_that.hasArchived);case PairingGenerating() when generating != null:
return generating();case PairingWaiting() when waiting != null:
return waiting(_that.pending);case PairingConnected() when connected != null:
return connected(_that.partnerName);case PairingEntering() when entering != null:
return entering(_that.code,_that.errorCode,_that.submitting);case PairingFailureState() when failure != null:
return failure(_that.code);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( bool hasArchived)  choose,required TResult Function()  generating,required TResult Function( Partnership pending)  waiting,required TResult Function( String partnerName)  connected,required TResult Function( String code,  String? errorCode,  bool submitting)  entering,required TResult Function( String code)  failure,}) {final _that = this;
switch (_that) {
case PairingChoose():
return choose(_that.hasArchived);case PairingGenerating():
return generating();case PairingWaiting():
return waiting(_that.pending);case PairingConnected():
return connected(_that.partnerName);case PairingEntering():
return entering(_that.code,_that.errorCode,_that.submitting);case PairingFailureState():
return failure(_that.code);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( bool hasArchived)?  choose,TResult? Function()?  generating,TResult? Function( Partnership pending)?  waiting,TResult? Function( String partnerName)?  connected,TResult? Function( String code,  String? errorCode,  bool submitting)?  entering,TResult? Function( String code)?  failure,}) {final _that = this;
switch (_that) {
case PairingChoose() when choose != null:
return choose(_that.hasArchived);case PairingGenerating() when generating != null:
return generating();case PairingWaiting() when waiting != null:
return waiting(_that.pending);case PairingConnected() when connected != null:
return connected(_that.partnerName);case PairingEntering() when entering != null:
return entering(_that.code,_that.errorCode,_that.submitting);case PairingFailureState() when failure != null:
return failure(_that.code);case _:
  return null;

}
}

}

/// @nodoc


class PairingChoose implements PairingState {
  const PairingChoose({this.hasArchived = false});
  

@JsonKey() final  bool hasArchived;

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PairingChooseCopyWith<PairingChoose> get copyWith => _$PairingChooseCopyWithImpl<PairingChoose>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PairingChoose&&(identical(other.hasArchived, hasArchived) || other.hasArchived == hasArchived));
}


@override
int get hashCode {
    return Object.hash(runtimeType,hasArchived);
}

@override
String toString() {
    return 'PairingState.choose(hasArchived: $hasArchived)';
}


}

/// @nodoc
abstract mixin class $PairingChooseCopyWith<$Res> implements $PairingStateCopyWith<$Res> {
  factory $PairingChooseCopyWith(PairingChoose value, $Res Function(PairingChoose) _then) = _$PairingChooseCopyWithImpl;
@useResult
$Res call({
 bool hasArchived
});




}
/// @nodoc
class _$PairingChooseCopyWithImpl<$Res>
    implements $PairingChooseCopyWith<$Res> {
  _$PairingChooseCopyWithImpl(this._self, this._then);

  final PairingChoose _self;
  final $Res Function(PairingChoose) _then;

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? hasArchived = null,}) {
  return _then(PairingChoose(
hasArchived: null == hasArchived ? _self.hasArchived : hasArchived // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class PairingGenerating implements PairingState {
  const PairingGenerating();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PairingGenerating);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PairingState.generating()';
}


}




/// @nodoc


class PairingWaiting implements PairingState {
  const PairingWaiting(this.pending);
  

 final  Partnership pending;

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PairingWaitingCopyWith<PairingWaiting> get copyWith => _$PairingWaitingCopyWithImpl<PairingWaiting>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PairingWaiting&&(identical(other.pending, pending) || other.pending == pending));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pending);
}

@override
String toString() {
    return 'PairingState.waiting(pending: $pending)';
}


}

/// @nodoc
abstract mixin class $PairingWaitingCopyWith<$Res> implements $PairingStateCopyWith<$Res> {
  factory $PairingWaitingCopyWith(PairingWaiting value, $Res Function(PairingWaiting) _then) = _$PairingWaitingCopyWithImpl;
@useResult
$Res call({
 Partnership pending
});


$PartnershipCopyWith<$Res> get pending;

}
/// @nodoc
class _$PairingWaitingCopyWithImpl<$Res>
    implements $PairingWaitingCopyWith<$Res> {
  _$PairingWaitingCopyWithImpl(this._self, this._then);

  final PairingWaiting _self;
  final $Res Function(PairingWaiting) _then;

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? pending = null,}) {
  return _then(PairingWaiting(
null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as Partnership,
  ));
}

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnershipCopyWith<$Res> get pending {
  
  return $PartnershipCopyWith<$Res>(_self.pending, (value) {
    return _then(_self.copyWith(pending: value));
  });
}
}

/// @nodoc


class PairingConnected implements PairingState {
  const PairingConnected({this.partnerName = ''});
  

@JsonKey() final  String partnerName;

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PairingConnectedCopyWith<PairingConnected> get copyWith => _$PairingConnectedCopyWithImpl<PairingConnected>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PairingConnected&&(identical(other.partnerName, partnerName) || other.partnerName == partnerName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,partnerName);
}

@override
String toString() {
    return 'PairingState.connected(partnerName: $partnerName)';
}


}

/// @nodoc
abstract mixin class $PairingConnectedCopyWith<$Res> implements $PairingStateCopyWith<$Res> {
  factory $PairingConnectedCopyWith(PairingConnected value, $Res Function(PairingConnected) _then) = _$PairingConnectedCopyWithImpl;
@useResult
$Res call({
 String partnerName
});




}
/// @nodoc
class _$PairingConnectedCopyWithImpl<$Res>
    implements $PairingConnectedCopyWith<$Res> {
  _$PairingConnectedCopyWithImpl(this._self, this._then);

  final PairingConnected _self;
  final $Res Function(PairingConnected) _then;

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? partnerName = null,}) {
  return _then(PairingConnected(
partnerName: null == partnerName ? _self.partnerName : partnerName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PairingEntering implements PairingState {
  const PairingEntering({this.code = '', this.errorCode, this.submitting = false});
  

@JsonKey() final  String code;
 final  String? errorCode;
@JsonKey() final  bool submitting;

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PairingEnteringCopyWith<PairingEntering> get copyWith => _$PairingEnteringCopyWithImpl<PairingEntering>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PairingEntering&&(identical(other.code, code) || other.code == code)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.submitting, submitting) || other.submitting == submitting));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,errorCode,submitting);
}

@override
String toString() {
    return 'PairingState.entering(code: $code, errorCode: $errorCode, submitting: $submitting)';
}


}

/// @nodoc
abstract mixin class $PairingEnteringCopyWith<$Res> implements $PairingStateCopyWith<$Res> {
  factory $PairingEnteringCopyWith(PairingEntering value, $Res Function(PairingEntering) _then) = _$PairingEnteringCopyWithImpl;
@useResult
$Res call({
 String code, String? errorCode, bool submitting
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
@pragma('vm:prefer-inline') $Res call({Object? code = null,Object? errorCode = freezed,Object? submitting = null,}) {
  return _then(PairingEntering(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class PairingFailureState implements PairingState {
  const PairingFailureState(this.code);
  

 final  String code;

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PairingFailureStateCopyWith<PairingFailureState> get copyWith => _$PairingFailureStateCopyWithImpl<PairingFailureState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PairingFailureState&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code);
}

@override
String toString() {
    return 'PairingState.failure(code: $code)';
}


}

/// @nodoc
abstract mixin class $PairingFailureStateCopyWith<$Res> implements $PairingStateCopyWith<$Res> {
  factory $PairingFailureStateCopyWith(PairingFailureState value, $Res Function(PairingFailureState) _then) = _$PairingFailureStateCopyWithImpl;
@useResult
$Res call({
 String code
});




}
/// @nodoc
class _$PairingFailureStateCopyWithImpl<$Res>
    implements $PairingFailureStateCopyWith<$Res> {
  _$PairingFailureStateCopyWithImpl(this._self, this._then);

  final PairingFailureState _self;
  final $Res Function(PairingFailureState) _then;

/// Create a copy of PairingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(PairingFailureState(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
