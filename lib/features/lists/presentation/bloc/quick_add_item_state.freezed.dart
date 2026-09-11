// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quick_add_item_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$QuickAddItemState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuickAddItemState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'QuickAddItemState()';
}


}

/// @nodoc
class $QuickAddItemStateCopyWith<$Res>  {
$QuickAddItemStateCopyWith(QuickAddItemState _, $Res Function(QuickAddItemState) __);
}


/// Adds pattern-matching-related methods to [QuickAddItemState].
extension QuickAddItemStatePatterns on QuickAddItemState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( QuickAddItemLoading value)?  loading,TResult Function( QuickAddItemLoaded value)?  loaded,required TResult orElse(),}){
final _that = this;
switch (_that) {
case QuickAddItemLoading() when loading != null:
return loading(_that);case QuickAddItemLoaded() when loaded != null:
return loaded(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( QuickAddItemLoading value)  loading,required TResult Function( QuickAddItemLoaded value)  loaded,}){
final _that = this;
switch (_that) {
case QuickAddItemLoading():
return loading(_that);case QuickAddItemLoaded():
return loaded(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( QuickAddItemLoading value)?  loading,TResult? Function( QuickAddItemLoaded value)?  loaded,}){
final _that = this;
switch (_that) {
case QuickAddItemLoading() when loading != null:
return loading(_that);case QuickAddItemLoaded() when loaded != null:
return loaded(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<ShoppingList> lists,  String? selectedId)?  loaded,required TResult orElse(),}) {final _that = this;
switch (_that) {
case QuickAddItemLoading() when loading != null:
return loading();case QuickAddItemLoaded() when loaded != null:
return loaded(_that.lists,_that.selectedId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<ShoppingList> lists,  String? selectedId)  loaded,}) {final _that = this;
switch (_that) {
case QuickAddItemLoading():
return loading();case QuickAddItemLoaded():
return loaded(_that.lists,_that.selectedId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<ShoppingList> lists,  String? selectedId)?  loaded,}) {final _that = this;
switch (_that) {
case QuickAddItemLoading() when loading != null:
return loading();case QuickAddItemLoaded() when loaded != null:
return loaded(_that.lists,_that.selectedId);case _:
  return null;

}
}

}

/// @nodoc


class QuickAddItemLoading implements QuickAddItemState {
  const QuickAddItemLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuickAddItemLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'QuickAddItemState.loading()';
}


}




/// @nodoc


class QuickAddItemLoaded implements QuickAddItemState {
  const QuickAddItemLoaded( List<ShoppingList> lists, this.selectedId): _lists = lists;
  

 final  List<ShoppingList> _lists;
 List<ShoppingList> get lists {
  if (_lists is EqualUnmodifiableListView) return _lists;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lists);
}

 final  String? selectedId;

/// Create a copy of QuickAddItemState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuickAddItemLoadedCopyWith<QuickAddItemLoaded> get copyWith => _$QuickAddItemLoadedCopyWithImpl<QuickAddItemLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuickAddItemLoaded&&const DeepCollectionEquality().equals(other.lists, _lists)&&(identical(other.selectedId, selectedId) || other.selectedId == selectedId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_lists),selectedId);
}

@override
String toString() {
    return 'QuickAddItemState.loaded(lists: $lists, selectedId: $selectedId)';
}


}

/// @nodoc
abstract mixin class $QuickAddItemLoadedCopyWith<$Res> implements $QuickAddItemStateCopyWith<$Res> {
  factory $QuickAddItemLoadedCopyWith(QuickAddItemLoaded value, $Res Function(QuickAddItemLoaded) _then) = _$QuickAddItemLoadedCopyWithImpl;
@useResult
$Res call({
 List<ShoppingList> lists, String? selectedId
});




}
/// @nodoc
class _$QuickAddItemLoadedCopyWithImpl<$Res>
    implements $QuickAddItemLoadedCopyWith<$Res> {
  _$QuickAddItemLoadedCopyWithImpl(this._self, this._then);

  final QuickAddItemLoaded _self;
  final $Res Function(QuickAddItemLoaded) _then;

/// Create a copy of QuickAddItemState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? lists = null,Object? selectedId = freezed,}) {
  return _then(QuickAddItemLoaded(
null == lists ? _self._lists : lists // ignore: cast_nullable_to_non_nullable
as List<ShoppingList>,freezed == selectedId ? _self.selectedId : selectedId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
