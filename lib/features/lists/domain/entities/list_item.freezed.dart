// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'list_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ListItem {

 String get id; String get listId; String get text; bool get isChecked; DateTime? get checkedAt; String? get checkedBy; int get position; String get createdBy; DateTime get updatedAt; String? get description; String? get url; DateTime? get dueDate; int? get estimatedCost; String? get assignedTo; bool get isPurchased; String? get linkedTransactionId;
/// Create a copy of ListItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListItemCopyWith<ListItem> get copyWith => _$ListItemCopyWithImpl<ListItem>(this as ListItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ListItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.listId, _this.listId) || other.listId == _this.listId)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.isChecked, _this.isChecked) || other.isChecked == _this.isChecked)&&(identical(other.checkedAt, _this.checkedAt) || other.checkedAt == _this.checkedAt)&&(identical(other.checkedBy, _this.checkedBy) || other.checkedBy == _this.checkedBy)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.estimatedCost, _this.estimatedCost) || other.estimatedCost == _this.estimatedCost)&&(identical(other.assignedTo, _this.assignedTo) || other.assignedTo == _this.assignedTo)&&(identical(other.isPurchased, _this.isPurchased) || other.isPurchased == _this.isPurchased)&&(identical(other.linkedTransactionId, _this.linkedTransactionId) || other.linkedTransactionId == _this.linkedTransactionId));
}


@override
int get hashCode {
  final _this = this as ListItem;
  return Object.hash(runtimeType,_this.id,_this.listId,_this.text,_this.isChecked,_this.checkedAt,_this.checkedBy,_this.position,_this.createdBy,_this.updatedAt,_this.description,_this.url,_this.dueDate,_this.estimatedCost,_this.assignedTo,_this.isPurchased,_this.linkedTransactionId);
}

@override
String toString() {
  final _this = this as ListItem;
  return 'ListItem(id: ${_this.id}, listId: ${_this.listId}, text: ${_this.text}, isChecked: ${_this.isChecked}, checkedAt: ${_this.checkedAt}, checkedBy: ${_this.checkedBy}, position: ${_this.position}, createdBy: ${_this.createdBy}, updatedAt: ${_this.updatedAt}, description: ${_this.description}, url: ${_this.url}, dueDate: ${_this.dueDate}, estimatedCost: ${_this.estimatedCost}, assignedTo: ${_this.assignedTo}, isPurchased: ${_this.isPurchased}, linkedTransactionId: ${_this.linkedTransactionId})';
}


}

/// @nodoc
abstract mixin class $ListItemCopyWith<$Res>  {
  factory $ListItemCopyWith(ListItem value, $Res Function(ListItem) _then) = _$ListItemCopyWithImpl;
@useResult
$Res call({
 String id, String listId, String text, bool isChecked, DateTime? checkedAt, String? checkedBy, int position, String createdBy, DateTime updatedAt, String? description, String? url, DateTime? dueDate, int? estimatedCost, String? assignedTo, bool isPurchased, String? linkedTransactionId
});




}
/// @nodoc
class _$ListItemCopyWithImpl<$Res>
    implements $ListItemCopyWith<$Res> {
  _$ListItemCopyWithImpl(this._self, this._then);

  final ListItem _self;
  final $Res Function(ListItem) _then;

/// Create a copy of ListItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? listId = null,Object? text = null,Object? isChecked = null,Object? checkedAt = freezed,Object? checkedBy = freezed,Object? position = null,Object? createdBy = null,Object? updatedAt = null,Object? description = freezed,Object? url = freezed,Object? dueDate = freezed,Object? estimatedCost = freezed,Object? assignedTo = freezed,Object? isPurchased = null,Object? linkedTransactionId = freezed,}) {
  return _then(ListItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,listId: null == listId ? _self.listId : listId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,isChecked: null == isChecked ? _self.isChecked : isChecked // ignore: cast_nullable_to_non_nullable
as bool,checkedAt: freezed == checkedAt ? _self.checkedAt : checkedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,checkedBy: freezed == checkedBy ? _self.checkedBy : checkedBy // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,estimatedCost: freezed == estimatedCost ? _self.estimatedCost : estimatedCost // ignore: cast_nullable_to_non_nullable
as int?,assignedTo: freezed == assignedTo ? _self.assignedTo : assignedTo // ignore: cast_nullable_to_non_nullable
as String?,isPurchased: null == isPurchased ? _self.isPurchased : isPurchased // ignore: cast_nullable_to_non_nullable
as bool,linkedTransactionId: freezed == linkedTransactionId ? _self.linkedTransactionId : linkedTransactionId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ListItem].
extension ListItemPatterns on ListItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListItem() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListItem value)  $default,){
final _that = this;
switch (_that) {
case _ListItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListItem value)?  $default,){
final _that = this;
switch (_that) {
case _ListItem() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String listId,  String text,  bool isChecked,  DateTime? checkedAt,  String? checkedBy,  int position,  String createdBy,  DateTime updatedAt,  String? description,  String? url,  DateTime? dueDate,  int? estimatedCost,  String? assignedTo,  bool isPurchased,  String? linkedTransactionId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListItem() when $default != null:
return $default(_that.id,_that.listId,_that.text,_that.isChecked,_that.checkedAt,_that.checkedBy,_that.position,_that.createdBy,_that.updatedAt,_that.description,_that.url,_that.dueDate,_that.estimatedCost,_that.assignedTo,_that.isPurchased,_that.linkedTransactionId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String listId,  String text,  bool isChecked,  DateTime? checkedAt,  String? checkedBy,  int position,  String createdBy,  DateTime updatedAt,  String? description,  String? url,  DateTime? dueDate,  int? estimatedCost,  String? assignedTo,  bool isPurchased,  String? linkedTransactionId)  $default,) {final _that = this;
switch (_that) {
case _ListItem():
return $default(_that.id,_that.listId,_that.text,_that.isChecked,_that.checkedAt,_that.checkedBy,_that.position,_that.createdBy,_that.updatedAt,_that.description,_that.url,_that.dueDate,_that.estimatedCost,_that.assignedTo,_that.isPurchased,_that.linkedTransactionId);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String listId,  String text,  bool isChecked,  DateTime? checkedAt,  String? checkedBy,  int position,  String createdBy,  DateTime updatedAt,  String? description,  String? url,  DateTime? dueDate,  int? estimatedCost,  String? assignedTo,  bool isPurchased,  String? linkedTransactionId)?  $default,) {final _that = this;
switch (_that) {
case _ListItem() when $default != null:
return $default(_that.id,_that.listId,_that.text,_that.isChecked,_that.checkedAt,_that.checkedBy,_that.position,_that.createdBy,_that.updatedAt,_that.description,_that.url,_that.dueDate,_that.estimatedCost,_that.assignedTo,_that.isPurchased,_that.linkedTransactionId);case _:
  return null;

}
}

}

/// @nodoc


class _ListItem implements ListItem {
  const _ListItem({required this.id, required this.listId, required this.text, required this.isChecked, this.checkedAt, this.checkedBy, required this.position, required this.createdBy, required this.updatedAt, this.description, this.url, this.dueDate, this.estimatedCost, this.assignedTo, this.isPurchased = false, this.linkedTransactionId});
  

@override final  String id;
@override final  String listId;
@override final  String text;
@override final  bool isChecked;
@override final  DateTime? checkedAt;
@override final  String? checkedBy;
@override final  int position;
@override final  String createdBy;
@override final  DateTime updatedAt;
@override final  String? description;
@override final  String? url;
@override final  DateTime? dueDate;
@override final  int? estimatedCost;
@override final  String? assignedTo;
@override@JsonKey() final  bool isPurchased;
@override final  String? linkedTransactionId;

/// Create a copy of ListItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListItemCopyWith<_ListItem> get copyWith => __$ListItemCopyWithImpl<_ListItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListItem&&(identical(other.id, id) || other.id == id)&&(identical(other.listId, listId) || other.listId == listId)&&(identical(other.text, text) || other.text == text)&&(identical(other.isChecked, isChecked) || other.isChecked == isChecked)&&(identical(other.checkedAt, checkedAt) || other.checkedAt == checkedAt)&&(identical(other.checkedBy, checkedBy) || other.checkedBy == checkedBy)&&(identical(other.position, position) || other.position == position)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.url, url) || other.url == url)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.estimatedCost, estimatedCost) || other.estimatedCost == estimatedCost)&&(identical(other.assignedTo, assignedTo) || other.assignedTo == assignedTo)&&(identical(other.isPurchased, isPurchased) || other.isPurchased == isPurchased)&&(identical(other.linkedTransactionId, linkedTransactionId) || other.linkedTransactionId == linkedTransactionId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,listId,text,isChecked,checkedAt,checkedBy,position,createdBy,updatedAt,description,url,dueDate,estimatedCost,assignedTo,isPurchased,linkedTransactionId);
}

@override
String toString() {
    return 'ListItem(id: $id, listId: $listId, text: $text, isChecked: $isChecked, checkedAt: $checkedAt, checkedBy: $checkedBy, position: $position, createdBy: $createdBy, updatedAt: $updatedAt, description: $description, url: $url, dueDate: $dueDate, estimatedCost: $estimatedCost, assignedTo: $assignedTo, isPurchased: $isPurchased, linkedTransactionId: $linkedTransactionId)';
}


}

/// @nodoc
abstract mixin class _$ListItemCopyWith<$Res> implements $ListItemCopyWith<$Res> {
  factory _$ListItemCopyWith(_ListItem value, $Res Function(_ListItem) _then) = __$ListItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String listId, String text, bool isChecked, DateTime? checkedAt, String? checkedBy, int position, String createdBy, DateTime updatedAt, String? description, String? url, DateTime? dueDate, int? estimatedCost, String? assignedTo, bool isPurchased, String? linkedTransactionId
});




}
/// @nodoc
class __$ListItemCopyWithImpl<$Res>
    implements _$ListItemCopyWith<$Res> {
  __$ListItemCopyWithImpl(this._self, this._then);

  final _ListItem _self;
  final $Res Function(_ListItem) _then;

/// Create a copy of ListItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? listId = null,Object? text = null,Object? isChecked = null,Object? checkedAt = freezed,Object? checkedBy = freezed,Object? position = null,Object? createdBy = null,Object? updatedAt = null,Object? description = freezed,Object? url = freezed,Object? dueDate = freezed,Object? estimatedCost = freezed,Object? assignedTo = freezed,Object? isPurchased = null,Object? linkedTransactionId = freezed,}) {
  return _then(_ListItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,listId: null == listId ? _self.listId : listId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,isChecked: null == isChecked ? _self.isChecked : isChecked // ignore: cast_nullable_to_non_nullable
as bool,checkedAt: freezed == checkedAt ? _self.checkedAt : checkedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,checkedBy: freezed == checkedBy ? _self.checkedBy : checkedBy // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,estimatedCost: freezed == estimatedCost ? _self.estimatedCost : estimatedCost // ignore: cast_nullable_to_non_nullable
as int?,assignedTo: freezed == assignedTo ? _self.assignedTo : assignedTo // ignore: cast_nullable_to_non_nullable
as String?,isPurchased: null == isPurchased ? _self.isPurchased : isPurchased // ignore: cast_nullable_to_non_nullable
as bool,linkedTransactionId: freezed == linkedTransactionId ? _self.linkedTransactionId : linkedTransactionId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
