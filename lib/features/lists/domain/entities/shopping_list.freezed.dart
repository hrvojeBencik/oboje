// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shopping_list.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShoppingList {

 String get id; String get name; String? get icon; ListType get type; int get position; String get createdBy; DateTime get updatedAt; int get openCount; int get totalCount; int? get estimatedTotal;/// Optional budget in minor units; [plannedTotal] and [spentTotal]
/// are the sums of item prices (all items / checked items).
 int? get budgetMinor; int get plannedTotal; int get spentTotal;
/// Create a copy of ShoppingList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShoppingListCopyWith<ShoppingList> get copyWith => _$ShoppingListCopyWithImpl<ShoppingList>(this as ShoppingList, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShoppingList;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShoppingList&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.openCount, _this.openCount) || other.openCount == _this.openCount)&&(identical(other.totalCount, _this.totalCount) || other.totalCount == _this.totalCount)&&(identical(other.estimatedTotal, _this.estimatedTotal) || other.estimatedTotal == _this.estimatedTotal)&&(identical(other.budgetMinor, _this.budgetMinor) || other.budgetMinor == _this.budgetMinor)&&(identical(other.plannedTotal, _this.plannedTotal) || other.plannedTotal == _this.plannedTotal)&&(identical(other.spentTotal, _this.spentTotal) || other.spentTotal == _this.spentTotal));
}


@override
int get hashCode {
  final _this = this as ShoppingList;
  return Object.hash(runtimeType,_this.id,_this.name,_this.icon,_this.type,_this.position,_this.createdBy,_this.updatedAt,_this.openCount,_this.totalCount,_this.estimatedTotal,_this.budgetMinor,_this.plannedTotal,_this.spentTotal);
}

@override
String toString() {
  final _this = this as ShoppingList;
  return 'ShoppingList(id: ${_this.id}, name: ${_this.name}, icon: ${_this.icon}, type: ${_this.type}, position: ${_this.position}, createdBy: ${_this.createdBy}, updatedAt: ${_this.updatedAt}, openCount: ${_this.openCount}, totalCount: ${_this.totalCount}, estimatedTotal: ${_this.estimatedTotal}, budgetMinor: ${_this.budgetMinor}, plannedTotal: ${_this.plannedTotal}, spentTotal: ${_this.spentTotal})';
}


}

/// @nodoc
abstract mixin class $ShoppingListCopyWith<$Res>  {
  factory $ShoppingListCopyWith(ShoppingList value, $Res Function(ShoppingList) _then) = _$ShoppingListCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? icon, ListType type, int position, String createdBy, DateTime updatedAt, int openCount, int totalCount, int? estimatedTotal, int? budgetMinor, int plannedTotal, int spentTotal
});




}
/// @nodoc
class _$ShoppingListCopyWithImpl<$Res>
    implements $ShoppingListCopyWith<$Res> {
  _$ShoppingListCopyWithImpl(this._self, this._then);

  final ShoppingList _self;
  final $Res Function(ShoppingList) _then;

/// Create a copy of ShoppingList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? icon = freezed,Object? type = null,Object? position = null,Object? createdBy = null,Object? updatedAt = null,Object? openCount = null,Object? totalCount = null,Object? estimatedTotal = freezed,Object? budgetMinor = freezed,Object? plannedTotal = null,Object? spentTotal = null,}) {
  return _then(ShoppingList(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ListType,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,openCount: null == openCount ? _self.openCount : openCount // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,estimatedTotal: freezed == estimatedTotal ? _self.estimatedTotal : estimatedTotal // ignore: cast_nullable_to_non_nullable
as int?,budgetMinor: freezed == budgetMinor ? _self.budgetMinor : budgetMinor // ignore: cast_nullable_to_non_nullable
as int?,plannedTotal: null == plannedTotal ? _self.plannedTotal : plannedTotal // ignore: cast_nullable_to_non_nullable
as int,spentTotal: null == spentTotal ? _self.spentTotal : spentTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ShoppingList].
extension ShoppingListPatterns on ShoppingList {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShoppingList value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShoppingList() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShoppingList value)  $default,){
final _that = this;
switch (_that) {
case _ShoppingList():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShoppingList value)?  $default,){
final _that = this;
switch (_that) {
case _ShoppingList() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? icon,  ListType type,  int position,  String createdBy,  DateTime updatedAt,  int openCount,  int totalCount,  int? estimatedTotal,  int? budgetMinor,  int plannedTotal,  int spentTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShoppingList() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.type,_that.position,_that.createdBy,_that.updatedAt,_that.openCount,_that.totalCount,_that.estimatedTotal,_that.budgetMinor,_that.plannedTotal,_that.spentTotal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? icon,  ListType type,  int position,  String createdBy,  DateTime updatedAt,  int openCount,  int totalCount,  int? estimatedTotal,  int? budgetMinor,  int plannedTotal,  int spentTotal)  $default,) {final _that = this;
switch (_that) {
case _ShoppingList():
return $default(_that.id,_that.name,_that.icon,_that.type,_that.position,_that.createdBy,_that.updatedAt,_that.openCount,_that.totalCount,_that.estimatedTotal,_that.budgetMinor,_that.plannedTotal,_that.spentTotal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? icon,  ListType type,  int position,  String createdBy,  DateTime updatedAt,  int openCount,  int totalCount,  int? estimatedTotal,  int? budgetMinor,  int plannedTotal,  int spentTotal)?  $default,) {final _that = this;
switch (_that) {
case _ShoppingList() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.type,_that.position,_that.createdBy,_that.updatedAt,_that.openCount,_that.totalCount,_that.estimatedTotal,_that.budgetMinor,_that.plannedTotal,_that.spentTotal);case _:
  return null;

}
}

}

/// @nodoc


class _ShoppingList implements ShoppingList {
  const _ShoppingList({required this.id, required this.name, this.icon, required this.type, required this.position, required this.createdBy, required this.updatedAt, this.openCount = 0, this.totalCount = 0, this.estimatedTotal, this.budgetMinor, this.plannedTotal = 0, this.spentTotal = 0});
  

@override final  String id;
@override final  String name;
@override final  String? icon;
@override final  ListType type;
@override final  int position;
@override final  String createdBy;
@override final  DateTime updatedAt;
@override@JsonKey() final  int openCount;
@override@JsonKey() final  int totalCount;
@override final  int? estimatedTotal;
/// Optional budget in minor units; [plannedTotal] and [spentTotal]
/// are the sums of item prices (all items / checked items).
@override final  int? budgetMinor;
@override@JsonKey() final  int plannedTotal;
@override@JsonKey() final  int spentTotal;

/// Create a copy of ShoppingList
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShoppingListCopyWith<_ShoppingList> get copyWith => __$ShoppingListCopyWithImpl<_ShoppingList>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShoppingList&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.type, type) || other.type == type)&&(identical(other.position, position) || other.position == position)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.openCount, openCount) || other.openCount == openCount)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.estimatedTotal, estimatedTotal) || other.estimatedTotal == estimatedTotal)&&(identical(other.budgetMinor, budgetMinor) || other.budgetMinor == budgetMinor)&&(identical(other.plannedTotal, plannedTotal) || other.plannedTotal == plannedTotal)&&(identical(other.spentTotal, spentTotal) || other.spentTotal == spentTotal));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,icon,type,position,createdBy,updatedAt,openCount,totalCount,estimatedTotal,budgetMinor,plannedTotal,spentTotal);
}

@override
String toString() {
    return 'ShoppingList(id: $id, name: $name, icon: $icon, type: $type, position: $position, createdBy: $createdBy, updatedAt: $updatedAt, openCount: $openCount, totalCount: $totalCount, estimatedTotal: $estimatedTotal, budgetMinor: $budgetMinor, plannedTotal: $plannedTotal, spentTotal: $spentTotal)';
}


}

/// @nodoc
abstract mixin class _$ShoppingListCopyWith<$Res> implements $ShoppingListCopyWith<$Res> {
  factory _$ShoppingListCopyWith(_ShoppingList value, $Res Function(_ShoppingList) _then) = __$ShoppingListCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? icon, ListType type, int position, String createdBy, DateTime updatedAt, int openCount, int totalCount, int? estimatedTotal, int? budgetMinor, int plannedTotal, int spentTotal
});




}
/// @nodoc
class __$ShoppingListCopyWithImpl<$Res>
    implements _$ShoppingListCopyWith<$Res> {
  __$ShoppingListCopyWithImpl(this._self, this._then);

  final _ShoppingList _self;
  final $Res Function(_ShoppingList) _then;

/// Create a copy of ShoppingList
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? icon = freezed,Object? type = null,Object? position = null,Object? createdBy = null,Object? updatedAt = null,Object? openCount = null,Object? totalCount = null,Object? estimatedTotal = freezed,Object? budgetMinor = freezed,Object? plannedTotal = null,Object? spentTotal = null,}) {
  return _then(_ShoppingList(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ListType,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,openCount: null == openCount ? _self.openCount : openCount // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,estimatedTotal: freezed == estimatedTotal ? _self.estimatedTotal : estimatedTotal // ignore: cast_nullable_to_non_nullable
as int?,budgetMinor: freezed == budgetMinor ? _self.budgetMinor : budgetMinor // ignore: cast_nullable_to_non_nullable
as int?,plannedTotal: null == plannedTotal ? _self.plannedTotal : plannedTotal // ignore: cast_nullable_to_non_nullable
as int,spentTotal: null == spentTotal ? _self.spentTotal : spentTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
