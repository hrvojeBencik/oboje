// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ItemDetailState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ItemDetailState()';
}


}

/// @nodoc
class $ItemDetailStateCopyWith<$Res>  {
$ItemDetailStateCopyWith(ItemDetailState _, $Res Function(ItemDetailState) __);
}


/// Adds pattern-matching-related methods to [ItemDetailState].
extension ItemDetailStatePatterns on ItemDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ItemDetailLoading value)?  loading,TResult Function( ItemDetailLoaded value)?  loaded,TResult Function( ItemDetailMissing value)?  missing,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ItemDetailLoading() when loading != null:
return loading(_that);case ItemDetailLoaded() when loaded != null:
return loaded(_that);case ItemDetailMissing() when missing != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ItemDetailLoading value)  loading,required TResult Function( ItemDetailLoaded value)  loaded,required TResult Function( ItemDetailMissing value)  missing,}){
final _that = this;
switch (_that) {
case ItemDetailLoading():
return loading(_that);case ItemDetailLoaded():
return loaded(_that);case ItemDetailMissing():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ItemDetailLoading value)?  loading,TResult? Function( ItemDetailLoaded value)?  loaded,TResult? Function( ItemDetailMissing value)?  missing,}){
final _that = this;
switch (_that) {
case ItemDetailLoading() when loading != null:
return loading(_that);case ItemDetailLoaded() when loaded != null:
return loaded(_that);case ItemDetailMissing() when missing != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( ListItem item,  List<Attachment> attachments,  String? partnerName,  String? myName)?  loaded,TResult Function()?  missing,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ItemDetailLoading() when loading != null:
return loading();case ItemDetailLoaded() when loaded != null:
return loaded(_that.item,_that.attachments,_that.partnerName,_that.myName);case ItemDetailMissing() when missing != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( ListItem item,  List<Attachment> attachments,  String? partnerName,  String? myName)  loaded,required TResult Function()  missing,}) {final _that = this;
switch (_that) {
case ItemDetailLoading():
return loading();case ItemDetailLoaded():
return loaded(_that.item,_that.attachments,_that.partnerName,_that.myName);case ItemDetailMissing():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( ListItem item,  List<Attachment> attachments,  String? partnerName,  String? myName)?  loaded,TResult? Function()?  missing,}) {final _that = this;
switch (_that) {
case ItemDetailLoading() when loading != null:
return loading();case ItemDetailLoaded() when loaded != null:
return loaded(_that.item,_that.attachments,_that.partnerName,_that.myName);case ItemDetailMissing() when missing != null:
return missing();case _:
  return null;

}
}

}

/// @nodoc


class ItemDetailLoading implements ItemDetailState {
  const ItemDetailLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ItemDetailState.loading()';
}


}




/// @nodoc


class ItemDetailLoaded implements ItemDetailState {
  const ItemDetailLoaded(this.item,  List<Attachment> attachments, {this.partnerName, this.myName}): _attachments = attachments;
  

 final  ListItem item;
 final  List<Attachment> _attachments;
 List<Attachment> get attachments {
  if (_attachments is EqualUnmodifiableListView) return _attachments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attachments);
}

 final  String? partnerName;
 final  String? myName;

/// Create a copy of ItemDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemDetailLoadedCopyWith<ItemDetailLoaded> get copyWith => _$ItemDetailLoadedCopyWithImpl<ItemDetailLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemDetailLoaded&&(identical(other.item, item) || other.item == item)&&const DeepCollectionEquality().equals(other.attachments, _attachments)&&(identical(other.partnerName, partnerName) || other.partnerName == partnerName)&&(identical(other.myName, myName) || other.myName == myName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item,const DeepCollectionEquality().hash(_attachments),partnerName,myName);
}

@override
String toString() {
    return 'ItemDetailState.loaded(item: $item, attachments: $attachments, partnerName: $partnerName, myName: $myName)';
}


}

/// @nodoc
abstract mixin class $ItemDetailLoadedCopyWith<$Res> implements $ItemDetailStateCopyWith<$Res> {
  factory $ItemDetailLoadedCopyWith(ItemDetailLoaded value, $Res Function(ItemDetailLoaded) _then) = _$ItemDetailLoadedCopyWithImpl;
@useResult
$Res call({
 ListItem item, List<Attachment> attachments, String? partnerName, String? myName
});


$ListItemCopyWith<$Res> get item;

}
/// @nodoc
class _$ItemDetailLoadedCopyWithImpl<$Res>
    implements $ItemDetailLoadedCopyWith<$Res> {
  _$ItemDetailLoadedCopyWithImpl(this._self, this._then);

  final ItemDetailLoaded _self;
  final $Res Function(ItemDetailLoaded) _then;

/// Create a copy of ItemDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? item = null,Object? attachments = null,Object? partnerName = freezed,Object? myName = freezed,}) {
  return _then(ItemDetailLoaded(
null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as ListItem,null == attachments ? _self._attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<Attachment>,partnerName: freezed == partnerName ? _self.partnerName : partnerName // ignore: cast_nullable_to_non_nullable
as String?,myName: freezed == myName ? _self.myName : myName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ItemDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListItemCopyWith<$Res> get item {
  
  return $ListItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}

/// @nodoc


class ItemDetailMissing implements ItemDetailState {
  const ItemDetailMissing();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemDetailMissing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ItemDetailState.missing()';
}


}




// dart format on
