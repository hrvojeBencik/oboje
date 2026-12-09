// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'monthly_budget_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MonthlyBudgetState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyBudgetState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MonthlyBudgetState()';
}


}

/// @nodoc
class $MonthlyBudgetStateCopyWith<$Res>  {
$MonthlyBudgetStateCopyWith(MonthlyBudgetState _, $Res Function(MonthlyBudgetState) __);
}


/// Adds pattern-matching-related methods to [MonthlyBudgetState].
extension MonthlyBudgetStatePatterns on MonthlyBudgetState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MonthlyBudgetLoading value)?  loading,TResult Function( MonthlyBudgetEmpty value)?  empty,TResult Function( MonthlyBudgetActive value)?  active,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MonthlyBudgetLoading() when loading != null:
return loading(_that);case MonthlyBudgetEmpty() when empty != null:
return empty(_that);case MonthlyBudgetActive() when active != null:
return active(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MonthlyBudgetLoading value)  loading,required TResult Function( MonthlyBudgetEmpty value)  empty,required TResult Function( MonthlyBudgetActive value)  active,}){
final _that = this;
switch (_that) {
case MonthlyBudgetLoading():
return loading(_that);case MonthlyBudgetEmpty():
return empty(_that);case MonthlyBudgetActive():
return active(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MonthlyBudgetLoading value)?  loading,TResult? Function( MonthlyBudgetEmpty value)?  empty,TResult? Function( MonthlyBudgetActive value)?  active,}){
final _that = this;
switch (_that) {
case MonthlyBudgetLoading() when loading != null:
return loading(_that);case MonthlyBudgetEmpty() when empty != null:
return empty(_that);case MonthlyBudgetActive() when active != null:
return active(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function()?  empty,TResult Function( MonthlyBudget budget)?  active,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MonthlyBudgetLoading() when loading != null:
return loading();case MonthlyBudgetEmpty() when empty != null:
return empty();case MonthlyBudgetActive() when active != null:
return active(_that.budget);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function()  empty,required TResult Function( MonthlyBudget budget)  active,}) {final _that = this;
switch (_that) {
case MonthlyBudgetLoading():
return loading();case MonthlyBudgetEmpty():
return empty();case MonthlyBudgetActive():
return active(_that.budget);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function()?  empty,TResult? Function( MonthlyBudget budget)?  active,}) {final _that = this;
switch (_that) {
case MonthlyBudgetLoading() when loading != null:
return loading();case MonthlyBudgetEmpty() when empty != null:
return empty();case MonthlyBudgetActive() when active != null:
return active(_that.budget);case _:
  return null;

}
}

}

/// @nodoc


class MonthlyBudgetLoading implements MonthlyBudgetState {
  const MonthlyBudgetLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyBudgetLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MonthlyBudgetState.loading()';
}


}




/// @nodoc


class MonthlyBudgetEmpty implements MonthlyBudgetState {
  const MonthlyBudgetEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyBudgetEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MonthlyBudgetState.empty()';
}


}




/// @nodoc


class MonthlyBudgetActive implements MonthlyBudgetState {
  const MonthlyBudgetActive(this.budget);
  

 final  MonthlyBudget budget;

/// Create a copy of MonthlyBudgetState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyBudgetActiveCopyWith<MonthlyBudgetActive> get copyWith => _$MonthlyBudgetActiveCopyWithImpl<MonthlyBudgetActive>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyBudgetActive&&(identical(other.budget, budget) || other.budget == budget));
}


@override
int get hashCode {
    return Object.hash(runtimeType,budget);
}

@override
String toString() {
    return 'MonthlyBudgetState.active(budget: $budget)';
}


}

/// @nodoc
abstract mixin class $MonthlyBudgetActiveCopyWith<$Res> implements $MonthlyBudgetStateCopyWith<$Res> {
  factory $MonthlyBudgetActiveCopyWith(MonthlyBudgetActive value, $Res Function(MonthlyBudgetActive) _then) = _$MonthlyBudgetActiveCopyWithImpl;
@useResult
$Res call({
 MonthlyBudget budget
});




}
/// @nodoc
class _$MonthlyBudgetActiveCopyWithImpl<$Res>
    implements $MonthlyBudgetActiveCopyWith<$Res> {
  _$MonthlyBudgetActiveCopyWithImpl(this._self, this._then);

  final MonthlyBudgetActive _self;
  final $Res Function(MonthlyBudgetActive) _then;

/// Create a copy of MonthlyBudgetState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? budget = null,}) {
  return _then(MonthlyBudgetActive(
null == budget ? _self.budget : budget // ignore: cast_nullable_to_non_nullable
as MonthlyBudget,
  ));
}


}

// dart format on
