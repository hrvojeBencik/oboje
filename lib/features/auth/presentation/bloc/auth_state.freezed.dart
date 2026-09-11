// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthState()';
}


}

/// @nodoc
class $AuthStateCopyWith<$Res>  {
$AuthStateCopyWith(AuthState _, $Res Function(AuthState) __);
}


/// Adds pattern-matching-related methods to [AuthState].
extension AuthStatePatterns on AuthState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AuthIdle value)?  idle,TResult Function( AuthSubmitting value)?  submitting,TResult Function( AuthFailureState value)?  failure,TResult Function( AuthResetEmailSent value)?  resetEmailSent,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AuthIdle() when idle != null:
return idle(_that);case AuthSubmitting() when submitting != null:
return submitting(_that);case AuthFailureState() when failure != null:
return failure(_that);case AuthResetEmailSent() when resetEmailSent != null:
return resetEmailSent(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AuthIdle value)  idle,required TResult Function( AuthSubmitting value)  submitting,required TResult Function( AuthFailureState value)  failure,required TResult Function( AuthResetEmailSent value)  resetEmailSent,}){
final _that = this;
switch (_that) {
case AuthIdle():
return idle(_that);case AuthSubmitting():
return submitting(_that);case AuthFailureState():
return failure(_that);case AuthResetEmailSent():
return resetEmailSent(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AuthIdle value)?  idle,TResult? Function( AuthSubmitting value)?  submitting,TResult? Function( AuthFailureState value)?  failure,TResult? Function( AuthResetEmailSent value)?  resetEmailSent,}){
final _that = this;
switch (_that) {
case AuthIdle() when idle != null:
return idle(_that);case AuthSubmitting() when submitting != null:
return submitting(_that);case AuthFailureState() when failure != null:
return failure(_that);case AuthResetEmailSent() when resetEmailSent != null:
return resetEmailSent(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( AuthMethod method)?  submitting,TResult Function( AuthErrorCode code,  String? message)?  failure,TResult Function()?  resetEmailSent,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthIdle() when idle != null:
return idle();case AuthSubmitting() when submitting != null:
return submitting(_that.method);case AuthFailureState() when failure != null:
return failure(_that.code,_that.message);case AuthResetEmailSent() when resetEmailSent != null:
return resetEmailSent();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( AuthMethod method)  submitting,required TResult Function( AuthErrorCode code,  String? message)  failure,required TResult Function()  resetEmailSent,}) {final _that = this;
switch (_that) {
case AuthIdle():
return idle();case AuthSubmitting():
return submitting(_that.method);case AuthFailureState():
return failure(_that.code,_that.message);case AuthResetEmailSent():
return resetEmailSent();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( AuthMethod method)?  submitting,TResult? Function( AuthErrorCode code,  String? message)?  failure,TResult? Function()?  resetEmailSent,}) {final _that = this;
switch (_that) {
case AuthIdle() when idle != null:
return idle();case AuthSubmitting() when submitting != null:
return submitting(_that.method);case AuthFailureState() when failure != null:
return failure(_that.code,_that.message);case AuthResetEmailSent() when resetEmailSent != null:
return resetEmailSent();case _:
  return null;

}
}

}

/// @nodoc


class AuthIdle implements AuthState {
  const AuthIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthState.idle()';
}


}




/// @nodoc


class AuthSubmitting implements AuthState {
  const AuthSubmitting(this.method);
  

 final  AuthMethod method;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthSubmittingCopyWith<AuthSubmitting> get copyWith => _$AuthSubmittingCopyWithImpl<AuthSubmitting>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthSubmitting&&(identical(other.method, method) || other.method == method));
}


@override
int get hashCode {
    return Object.hash(runtimeType,method);
}

@override
String toString() {
    return 'AuthState.submitting(method: $method)';
}


}

/// @nodoc
abstract mixin class $AuthSubmittingCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory $AuthSubmittingCopyWith(AuthSubmitting value, $Res Function(AuthSubmitting) _then) = _$AuthSubmittingCopyWithImpl;
@useResult
$Res call({
 AuthMethod method
});




}
/// @nodoc
class _$AuthSubmittingCopyWithImpl<$Res>
    implements $AuthSubmittingCopyWith<$Res> {
  _$AuthSubmittingCopyWithImpl(this._self, this._then);

  final AuthSubmitting _self;
  final $Res Function(AuthSubmitting) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? method = null,}) {
  return _then(AuthSubmitting(
null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as AuthMethod,
  ));
}


}

/// @nodoc


class AuthFailureState implements AuthState {
  const AuthFailureState(this.code, {this.message});
  

 final  AuthErrorCode code;
 final  String? message;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthFailureStateCopyWith<AuthFailureState> get copyWith => _$AuthFailureStateCopyWithImpl<AuthFailureState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthFailureState&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,message);
}

@override
String toString() {
    return 'AuthState.failure(code: $code, message: $message)';
}


}

/// @nodoc
abstract mixin class $AuthFailureStateCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory $AuthFailureStateCopyWith(AuthFailureState value, $Res Function(AuthFailureState) _then) = _$AuthFailureStateCopyWithImpl;
@useResult
$Res call({
 AuthErrorCode code, String? message
});




}
/// @nodoc
class _$AuthFailureStateCopyWithImpl<$Res>
    implements $AuthFailureStateCopyWith<$Res> {
  _$AuthFailureStateCopyWithImpl(this._self, this._then);

  final AuthFailureState _self;
  final $Res Function(AuthFailureState) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,Object? message = freezed,}) {
  return _then(AuthFailureState(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as AuthErrorCode,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class AuthResetEmailSent implements AuthState {
  const AuthResetEmailSent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthResetEmailSent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthState.resetEmailSent()';
}


}




// dart format on
