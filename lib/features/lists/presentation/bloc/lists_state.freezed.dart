// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lists_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ListsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListsState()';
}


}

/// @nodoc
class $ListsStateCopyWith<$Res>  {
$ListsStateCopyWith(ListsState _, $Res Function(ListsState) __);
}


/// Adds pattern-matching-related methods to [ListsState].
extension ListsStatePatterns on ListsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ListsLoading value)?  loading,TResult Function( ListsLoaded value)?  loaded,TResult Function( ListsError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ListsLoading() when loading != null:
return loading(_that);case ListsLoaded() when loaded != null:
return loaded(_that);case ListsError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ListsLoading value)  loading,required TResult Function( ListsLoaded value)  loaded,required TResult Function( ListsError value)  error,}){
final _that = this;
switch (_that) {
case ListsLoading():
return loading(_that);case ListsLoaded():
return loaded(_that);case ListsError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ListsLoading value)?  loading,TResult? Function( ListsLoaded value)?  loaded,TResult? Function( ListsError value)?  error,}){
final _that = this;
switch (_that) {
case ListsLoading() when loading != null:
return loading(_that);case ListsLoaded() when loaded != null:
return loaded(_that);case ListsError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<ShoppingList> lists,  ShoppingList? pendingDelete)?  loaded,TResult Function()?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ListsLoading() when loading != null:
return loading();case ListsLoaded() when loaded != null:
return loaded(_that.lists,_that.pendingDelete);case ListsError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<ShoppingList> lists,  ShoppingList? pendingDelete)  loaded,required TResult Function()  error,}) {final _that = this;
switch (_that) {
case ListsLoading():
return loading();case ListsLoaded():
return loaded(_that.lists,_that.pendingDelete);case ListsError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<ShoppingList> lists,  ShoppingList? pendingDelete)?  loaded,TResult? Function()?  error,}) {final _that = this;
switch (_that) {
case ListsLoading() when loading != null:
return loading();case ListsLoaded() when loaded != null:
return loaded(_that.lists,_that.pendingDelete);case ListsError() when error != null:
return error();case _:
  return null;

}
}

}

/// @nodoc


class ListsLoading implements ListsState {
  const ListsLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListsState.loading()';
}


}




/// @nodoc


class ListsLoaded implements ListsState {
  const ListsLoaded( List<ShoppingList> lists, {this.pendingDelete}): _lists = lists;
  

 final  List<ShoppingList> _lists;
 List<ShoppingList> get lists {
  if (_lists is EqualUnmodifiableListView) return _lists;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lists);
}

 final  ShoppingList? pendingDelete;

/// Create a copy of ListsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListsLoadedCopyWith<ListsLoaded> get copyWith => _$ListsLoadedCopyWithImpl<ListsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListsLoaded&&const DeepCollectionEquality().equals(other.lists, _lists)&&(identical(other.pendingDelete, pendingDelete) || other.pendingDelete == pendingDelete));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_lists),pendingDelete);
}

@override
String toString() {
    return 'ListsState.loaded(lists: $lists, pendingDelete: $pendingDelete)';
}


}

/// @nodoc
abstract mixin class $ListsLoadedCopyWith<$Res> implements $ListsStateCopyWith<$Res> {
  factory $ListsLoadedCopyWith(ListsLoaded value, $Res Function(ListsLoaded) _then) = _$ListsLoadedCopyWithImpl;
@useResult
$Res call({
 List<ShoppingList> lists, ShoppingList? pendingDelete
});


$ShoppingListCopyWith<$Res>? get pendingDelete;

}
/// @nodoc
class _$ListsLoadedCopyWithImpl<$Res>
    implements $ListsLoadedCopyWith<$Res> {
  _$ListsLoadedCopyWithImpl(this._self, this._then);

  final ListsLoaded _self;
  final $Res Function(ListsLoaded) _then;

/// Create a copy of ListsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? lists = null,Object? pendingDelete = freezed,}) {
  return _then(ListsLoaded(
null == lists ? _self._lists : lists // ignore: cast_nullable_to_non_nullable
as List<ShoppingList>,pendingDelete: freezed == pendingDelete ? _self.pendingDelete : pendingDelete // ignore: cast_nullable_to_non_nullable
as ShoppingList?,
  ));
}

/// Create a copy of ListsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShoppingListCopyWith<$Res>? get pendingDelete {
    if (_self.pendingDelete == null) {
    return null;
  }

  return $ShoppingListCopyWith<$Res>(_self.pendingDelete!, (value) {
    return _then(_self.copyWith(pendingDelete: value));
  });
}
}

/// @nodoc


class ListsError implements ListsState {
  const ListsError();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListsError);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListsState.error()';
}


}




// dart format on
