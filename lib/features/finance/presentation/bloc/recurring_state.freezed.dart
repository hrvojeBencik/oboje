// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recurring_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecurringState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RecurringState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RecurringState()';
}


}

/// @nodoc
class $RecurringStateCopyWith<$Res>  {
$RecurringStateCopyWith(RecurringState _, $Res Function(RecurringState) __);
}


/// Adds pattern-matching-related methods to [RecurringState].
extension RecurringStatePatterns on RecurringState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RecurringLoading value)?  loading,TResult Function( RecurringLoaded value)?  loaded,TResult Function( RecurringError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RecurringLoading() when loading != null:
return loading(_that);case RecurringLoaded() when loaded != null:
return loaded(_that);case RecurringError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RecurringLoading value)  loading,required TResult Function( RecurringLoaded value)  loaded,required TResult Function( RecurringError value)  error,}){
final _that = this;
switch (_that) {
case RecurringLoading():
return loading(_that);case RecurringLoaded():
return loaded(_that);case RecurringError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RecurringLoading value)?  loading,TResult? Function( RecurringLoaded value)?  loaded,TResult? Function( RecurringError value)?  error,}){
final _that = this;
switch (_that) {
case RecurringLoading() when loading != null:
return loading(_that);case RecurringLoaded() when loaded != null:
return loaded(_that);case RecurringError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<RecurringRule> rules,  List<Category> categories,  List<Fund> funds,  RecurringRule? pendingDelete,  String? partnerName)?  loaded,TResult Function()?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RecurringLoading() when loading != null:
return loading();case RecurringLoaded() when loaded != null:
return loaded(_that.rules,_that.categories,_that.funds,_that.pendingDelete,_that.partnerName);case RecurringError() when error != null:
return error();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<RecurringRule> rules,  List<Category> categories,  List<Fund> funds,  RecurringRule? pendingDelete,  String? partnerName)  loaded,required TResult Function()  error,}) {final _that = this;
switch (_that) {
case RecurringLoading():
return loading();case RecurringLoaded():
return loaded(_that.rules,_that.categories,_that.funds,_that.pendingDelete,_that.partnerName);case RecurringError():
return error();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<RecurringRule> rules,  List<Category> categories,  List<Fund> funds,  RecurringRule? pendingDelete,  String? partnerName)?  loaded,TResult? Function()?  error,}) {final _that = this;
switch (_that) {
case RecurringLoading() when loading != null:
return loading();case RecurringLoaded() when loaded != null:
return loaded(_that.rules,_that.categories,_that.funds,_that.pendingDelete,_that.partnerName);case RecurringError() when error != null:
return error();case _:
  return null;

}
}

}

/// @nodoc


class RecurringLoading implements RecurringState {
  const RecurringLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RecurringLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RecurringState.loading()';
}


}




/// @nodoc


class RecurringLoaded implements RecurringState {
  const RecurringLoaded({required  List<RecurringRule> rules, required  List<Category> categories, required  List<Fund> funds, this.pendingDelete, this.partnerName}): _rules = rules,_categories = categories,_funds = funds;
  

 final  List<RecurringRule> _rules;
 List<RecurringRule> get rules {
  if (_rules is EqualUnmodifiableListView) return _rules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rules);
}

 final  List<Category> _categories;
 List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  List<Fund> _funds;
 List<Fund> get funds {
  if (_funds is EqualUnmodifiableListView) return _funds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_funds);
}

 final  RecurringRule? pendingDelete;
 final  String? partnerName;

/// Create a copy of RecurringState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecurringLoadedCopyWith<RecurringLoaded> get copyWith => _$RecurringLoadedCopyWithImpl<RecurringLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RecurringLoaded&&const DeepCollectionEquality().equals(other.rules, _rules)&&const DeepCollectionEquality().equals(other.categories, _categories)&&const DeepCollectionEquality().equals(other.funds, _funds)&&(identical(other.pendingDelete, pendingDelete) || other.pendingDelete == pendingDelete)&&(identical(other.partnerName, partnerName) || other.partnerName == partnerName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_rules),const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_funds),pendingDelete,partnerName);
}

@override
String toString() {
    return 'RecurringState.loaded(rules: $rules, categories: $categories, funds: $funds, pendingDelete: $pendingDelete, partnerName: $partnerName)';
}


}

/// @nodoc
abstract mixin class $RecurringLoadedCopyWith<$Res> implements $RecurringStateCopyWith<$Res> {
  factory $RecurringLoadedCopyWith(RecurringLoaded value, $Res Function(RecurringLoaded) _then) = _$RecurringLoadedCopyWithImpl;
@useResult
$Res call({
 List<RecurringRule> rules, List<Category> categories, List<Fund> funds, RecurringRule? pendingDelete, String? partnerName
});


$RecurringRuleCopyWith<$Res>? get pendingDelete;

}
/// @nodoc
class _$RecurringLoadedCopyWithImpl<$Res>
    implements $RecurringLoadedCopyWith<$Res> {
  _$RecurringLoadedCopyWithImpl(this._self, this._then);

  final RecurringLoaded _self;
  final $Res Function(RecurringLoaded) _then;

/// Create a copy of RecurringState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? rules = null,Object? categories = null,Object? funds = null,Object? pendingDelete = freezed,Object? partnerName = freezed,}) {
  return _then(RecurringLoaded(
rules: null == rules ? _self._rules : rules // ignore: cast_nullable_to_non_nullable
as List<RecurringRule>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,funds: null == funds ? _self._funds : funds // ignore: cast_nullable_to_non_nullable
as List<Fund>,pendingDelete: freezed == pendingDelete ? _self.pendingDelete : pendingDelete // ignore: cast_nullable_to_non_nullable
as RecurringRule?,partnerName: freezed == partnerName ? _self.partnerName : partnerName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of RecurringState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecurringRuleCopyWith<$Res>? get pendingDelete {
    if (_self.pendingDelete == null) {
    return null;
  }

  return $RecurringRuleCopyWith<$Res>(_self.pendingDelete!, (value) {
    return _then(_self.copyWith(pendingDelete: value));
  });
}
}

/// @nodoc


class RecurringError implements RecurringState {
  const RecurringError();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RecurringError);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RecurringState.error()';
}


}




// dart format on
