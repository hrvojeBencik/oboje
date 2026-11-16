// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sign_out_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SignOutState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignOutState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignOutState()';
}


}

/// @nodoc
class $SignOutStateCopyWith<$Res>  {
$SignOutStateCopyWith(SignOutState _, $Res Function(SignOutState) __);
}


/// Adds pattern-matching-related methods to [SignOutState].
extension SignOutStatePatterns on SignOutState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SignOutIdle value)?  idle,TResult Function( SignOutWorking value)?  working,TResult Function( SignOutNeedsConfirmation value)?  needsConfirmation,TResult Function( SignOutFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SignOutIdle() when idle != null:
return idle(_that);case SignOutWorking() when working != null:
return working(_that);case SignOutNeedsConfirmation() when needsConfirmation != null:
return needsConfirmation(_that);case SignOutFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SignOutIdle value)  idle,required TResult Function( SignOutWorking value)  working,required TResult Function( SignOutNeedsConfirmation value)  needsConfirmation,required TResult Function( SignOutFailed value)  failed,}){
final _that = this;
switch (_that) {
case SignOutIdle():
return idle(_that);case SignOutWorking():
return working(_that);case SignOutNeedsConfirmation():
return needsConfirmation(_that);case SignOutFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SignOutIdle value)?  idle,TResult? Function( SignOutWorking value)?  working,TResult? Function( SignOutNeedsConfirmation value)?  needsConfirmation,TResult? Function( SignOutFailed value)?  failed,}){
final _that = this;
switch (_that) {
case SignOutIdle() when idle != null:
return idle(_that);case SignOutWorking() when working != null:
return working(_that);case SignOutNeedsConfirmation() when needsConfirmation != null:
return needsConfirmation(_that);case SignOutFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  working,TResult Function( int pendingCount)?  needsConfirmation,TResult Function()?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SignOutIdle() when idle != null:
return idle();case SignOutWorking() when working != null:
return working();case SignOutNeedsConfirmation() when needsConfirmation != null:
return needsConfirmation(_that.pendingCount);case SignOutFailed() when failed != null:
return failed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  working,required TResult Function( int pendingCount)  needsConfirmation,required TResult Function()  failed,}) {final _that = this;
switch (_that) {
case SignOutIdle():
return idle();case SignOutWorking():
return working();case SignOutNeedsConfirmation():
return needsConfirmation(_that.pendingCount);case SignOutFailed():
return failed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  working,TResult? Function( int pendingCount)?  needsConfirmation,TResult? Function()?  failed,}) {final _that = this;
switch (_that) {
case SignOutIdle() when idle != null:
return idle();case SignOutWorking() when working != null:
return working();case SignOutNeedsConfirmation() when needsConfirmation != null:
return needsConfirmation(_that.pendingCount);case SignOutFailed() when failed != null:
return failed();case _:
  return null;

}
}

}

/// @nodoc


class SignOutIdle implements SignOutState {
  const SignOutIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignOutIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignOutState.idle()';
}


}




/// @nodoc


class SignOutWorking implements SignOutState {
  const SignOutWorking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignOutWorking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignOutState.working()';
}


}




/// @nodoc


class SignOutNeedsConfirmation implements SignOutState {
  const SignOutNeedsConfirmation(this.pendingCount);
  

 final  int pendingCount;

/// Create a copy of SignOutState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignOutNeedsConfirmationCopyWith<SignOutNeedsConfirmation> get copyWith => _$SignOutNeedsConfirmationCopyWithImpl<SignOutNeedsConfirmation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignOutNeedsConfirmation&&(identical(other.pendingCount, pendingCount) || other.pendingCount == pendingCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pendingCount);
}

@override
String toString() {
    return 'SignOutState.needsConfirmation(pendingCount: $pendingCount)';
}


}

/// @nodoc
abstract mixin class $SignOutNeedsConfirmationCopyWith<$Res> implements $SignOutStateCopyWith<$Res> {
  factory $SignOutNeedsConfirmationCopyWith(SignOutNeedsConfirmation value, $Res Function(SignOutNeedsConfirmation) _then) = _$SignOutNeedsConfirmationCopyWithImpl;
@useResult
$Res call({
 int pendingCount
});




}
/// @nodoc
class _$SignOutNeedsConfirmationCopyWithImpl<$Res>
    implements $SignOutNeedsConfirmationCopyWith<$Res> {
  _$SignOutNeedsConfirmationCopyWithImpl(this._self, this._then);

  final SignOutNeedsConfirmation _self;
  final $Res Function(SignOutNeedsConfirmation) _then;

/// Create a copy of SignOutState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? pendingCount = null,}) {
  return _then(SignOutNeedsConfirmation(
null == pendingCount ? _self.pendingCount : pendingCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class SignOutFailed implements SignOutState {
  const SignOutFailed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SignOutFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SignOutState.failed()';
}


}




// dart format on
