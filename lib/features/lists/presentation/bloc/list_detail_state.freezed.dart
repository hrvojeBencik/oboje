// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'list_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ListDetailState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListDetailState()';
}


}

/// @nodoc
class $ListDetailStateCopyWith<$Res>  {
$ListDetailStateCopyWith(ListDetailState _, $Res Function(ListDetailState) __);
}


/// Adds pattern-matching-related methods to [ListDetailState].
extension ListDetailStatePatterns on ListDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ListDetailLoading value)?  loading,TResult Function( ListDetailLoaded value)?  loaded,TResult Function( ListDetailMissing value)?  missing,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ListDetailLoading() when loading != null:
return loading(_that);case ListDetailLoaded() when loaded != null:
return loaded(_that);case ListDetailMissing() when missing != null:
return missing(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ListDetailLoading value)  loading,required TResult Function( ListDetailLoaded value)  loaded,required TResult Function( ListDetailMissing value)  missing,}){
final _that = this;
switch (_that) {
case ListDetailLoading():
return loading(_that);case ListDetailLoaded():
return loaded(_that);case ListDetailMissing():
return missing(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ListDetailLoading value)?  loading,TResult? Function( ListDetailLoaded value)?  loaded,TResult? Function( ListDetailMissing value)?  missing,}){
final _that = this;
switch (_that) {
case ListDetailLoading() when loading != null:
return loading(_that);case ListDetailLoaded() when loaded != null:
return loaded(_that);case ListDetailMissing() when missing != null:
return missing(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( ShoppingList list,  List<ListItem> items,  ListItem? pendingDelete,  String? partnerName,  String? myName)?  loaded,TResult Function()?  missing,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ListDetailLoading() when loading != null:
return loading();case ListDetailLoaded() when loaded != null:
return loaded(_that.list,_that.items,_that.pendingDelete,_that.partnerName,_that.myName);case ListDetailMissing() when missing != null:
return missing();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( ShoppingList list,  List<ListItem> items,  ListItem? pendingDelete,  String? partnerName,  String? myName)  loaded,required TResult Function()  missing,}) {final _that = this;
switch (_that) {
case ListDetailLoading():
return loading();case ListDetailLoaded():
return loaded(_that.list,_that.items,_that.pendingDelete,_that.partnerName,_that.myName);case ListDetailMissing():
return missing();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( ShoppingList list,  List<ListItem> items,  ListItem? pendingDelete,  String? partnerName,  String? myName)?  loaded,TResult? Function()?  missing,}) {final _that = this;
switch (_that) {
case ListDetailLoading() when loading != null:
return loading();case ListDetailLoaded() when loaded != null:
return loaded(_that.list,_that.items,_that.pendingDelete,_that.partnerName,_that.myName);case ListDetailMissing() when missing != null:
return missing();case _:
  return null;

}
}

}

/// @nodoc


class ListDetailLoading implements ListDetailState {
  const ListDetailLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListDetailState.loading()';
}


}




/// @nodoc


class ListDetailLoaded implements ListDetailState {
  const ListDetailLoaded(this.list,  List<ListItem> items, {this.pendingDelete, this.partnerName, this.myName}): _items = items;
  

 final  ShoppingList list;
 final  List<ListItem> _items;
 List<ListItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  ListItem? pendingDelete;
 final  String? partnerName;
 final  String? myName;

/// Create a copy of ListDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListDetailLoadedCopyWith<ListDetailLoaded> get copyWith => _$ListDetailLoadedCopyWithImpl<ListDetailLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListDetailLoaded&&(identical(other.list, list) || other.list == list)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.pendingDelete, pendingDelete) || other.pendingDelete == pendingDelete)&&(identical(other.partnerName, partnerName) || other.partnerName == partnerName)&&(identical(other.myName, myName) || other.myName == myName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,list,const DeepCollectionEquality().hash(_items),pendingDelete,partnerName,myName);
}

@override
String toString() {
    return 'ListDetailState.loaded(list: $list, items: $items, pendingDelete: $pendingDelete, partnerName: $partnerName, myName: $myName)';
}


}

/// @nodoc
abstract mixin class $ListDetailLoadedCopyWith<$Res> implements $ListDetailStateCopyWith<$Res> {
  factory $ListDetailLoadedCopyWith(ListDetailLoaded value, $Res Function(ListDetailLoaded) _then) = _$ListDetailLoadedCopyWithImpl;
@useResult
$Res call({
 ShoppingList list, List<ListItem> items, ListItem? pendingDelete, String? partnerName, String? myName
});


$ShoppingListCopyWith<$Res> get list;$ListItemCopyWith<$Res>? get pendingDelete;

}
/// @nodoc
class _$ListDetailLoadedCopyWithImpl<$Res>
    implements $ListDetailLoadedCopyWith<$Res> {
  _$ListDetailLoadedCopyWithImpl(this._self, this._then);

  final ListDetailLoaded _self;
  final $Res Function(ListDetailLoaded) _then;

/// Create a copy of ListDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? list = null,Object? items = null,Object? pendingDelete = freezed,Object? partnerName = freezed,Object? myName = freezed,}) {
  return _then(ListDetailLoaded(
null == list ? _self.list : list // ignore: cast_nullable_to_non_nullable
as ShoppingList,null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ListItem>,pendingDelete: freezed == pendingDelete ? _self.pendingDelete : pendingDelete // ignore: cast_nullable_to_non_nullable
as ListItem?,partnerName: freezed == partnerName ? _self.partnerName : partnerName // ignore: cast_nullable_to_non_nullable
as String?,myName: freezed == myName ? _self.myName : myName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ListDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShoppingListCopyWith<$Res> get list {
  
  return $ShoppingListCopyWith<$Res>(_self.list, (value) {
    return _then(_self.copyWith(list: value));
  });
}/// Create a copy of ListDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListItemCopyWith<$Res>? get pendingDelete {
    if (_self.pendingDelete == null) {
    return null;
  }

  return $ListItemCopyWith<$Res>(_self.pendingDelete!, (value) {
    return _then(_self.copyWith(pendingDelete: value));
  });
}
}

/// @nodoc


class ListDetailMissing implements ListDetailState {
  const ListDetailMissing();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListDetailMissing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListDetailState.missing()';
}


}




// dart format on
