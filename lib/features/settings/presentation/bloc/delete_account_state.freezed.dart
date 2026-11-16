// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delete_account_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeleteAccountState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState()';
}


}

/// @nodoc
class $DeleteAccountStateCopyWith<$Res>  {
$DeleteAccountStateCopyWith(DeleteAccountState _, $Res Function(DeleteAccountState) __);
}


/// Adds pattern-matching-related methods to [DeleteAccountState].
extension DeleteAccountStatePatterns on DeleteAccountState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DeleteAccountIdle value)?  idle,TResult Function( DeleteAccountWorking value)?  working,TResult Function( DeleteAccountDeleted value)?  deleted,TResult Function( DeleteAccountOffline value)?  offline,TResult Function( DeleteAccountFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DeleteAccountIdle() when idle != null:
return idle(_that);case DeleteAccountWorking() when working != null:
return working(_that);case DeleteAccountDeleted() when deleted != null:
return deleted(_that);case DeleteAccountOffline() when offline != null:
return offline(_that);case DeleteAccountFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DeleteAccountIdle value)  idle,required TResult Function( DeleteAccountWorking value)  working,required TResult Function( DeleteAccountDeleted value)  deleted,required TResult Function( DeleteAccountOffline value)  offline,required TResult Function( DeleteAccountFailed value)  failed,}){
final _that = this;
switch (_that) {
case DeleteAccountIdle():
return idle(_that);case DeleteAccountWorking():
return working(_that);case DeleteAccountDeleted():
return deleted(_that);case DeleteAccountOffline():
return offline(_that);case DeleteAccountFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DeleteAccountIdle value)?  idle,TResult? Function( DeleteAccountWorking value)?  working,TResult? Function( DeleteAccountDeleted value)?  deleted,TResult? Function( DeleteAccountOffline value)?  offline,TResult? Function( DeleteAccountFailed value)?  failed,}){
final _that = this;
switch (_that) {
case DeleteAccountIdle() when idle != null:
return idle(_that);case DeleteAccountWorking() when working != null:
return working(_that);case DeleteAccountDeleted() when deleted != null:
return deleted(_that);case DeleteAccountOffline() when offline != null:
return offline(_that);case DeleteAccountFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  working,TResult Function()?  deleted,TResult Function()?  offline,TResult Function()?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DeleteAccountIdle() when idle != null:
return idle();case DeleteAccountWorking() when working != null:
return working();case DeleteAccountDeleted() when deleted != null:
return deleted();case DeleteAccountOffline() when offline != null:
return offline();case DeleteAccountFailed() when failed != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  working,required TResult Function()  deleted,required TResult Function()  offline,required TResult Function()  failed,}) {final _that = this;
switch (_that) {
case DeleteAccountIdle():
return idle();case DeleteAccountWorking():
return working();case DeleteAccountDeleted():
return deleted();case DeleteAccountOffline():
return offline();case DeleteAccountFailed():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  working,TResult? Function()?  deleted,TResult? Function()?  offline,TResult? Function()?  failed,}) {final _that = this;
switch (_that) {
case DeleteAccountIdle() when idle != null:
return idle();case DeleteAccountWorking() when working != null:
return working();case DeleteAccountDeleted() when deleted != null:
return deleted();case DeleteAccountOffline() when offline != null:
return offline();case DeleteAccountFailed() when failed != null:
return failed();case _:
  return null;

}
}

}

/// @nodoc


class DeleteAccountIdle implements DeleteAccountState {
  const DeleteAccountIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState.idle()';
}


}




/// @nodoc


class DeleteAccountWorking implements DeleteAccountState {
  const DeleteAccountWorking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountWorking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState.working()';
}


}




/// @nodoc


class DeleteAccountDeleted implements DeleteAccountState {
  const DeleteAccountDeleted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountDeleted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState.deleted()';
}


}




/// @nodoc


class DeleteAccountOffline implements DeleteAccountState {
  const DeleteAccountOffline();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountOffline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState.offline()';
}


}




/// @nodoc


class DeleteAccountFailed implements DeleteAccountState {
  const DeleteAccountFailed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState.failed()';
}


}




// dart format on
