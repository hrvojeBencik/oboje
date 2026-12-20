// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'partner_activity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PartnerActivity {

 PartnerActivityKind get kind; String get targetId; DateTime get at; int get count; String? get listName; String? get itemText; int? get amount; String? get categoryName; Transaction? get transaction; String? get eventTitle; DateTime? get eventStartsAt; String? get itemId; String? get thanksLabel; bool get thanked;
/// Create a copy of PartnerActivity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerActivityCopyWith<PartnerActivity> get copyWith => _$PartnerActivityCopyWithImpl<PartnerActivity>(this as PartnerActivity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PartnerActivity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartnerActivity&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.targetId, _this.targetId) || other.targetId == _this.targetId)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.listName, _this.listName) || other.listName == _this.listName)&&(identical(other.itemText, _this.itemText) || other.itemText == _this.itemText)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.categoryName, _this.categoryName) || other.categoryName == _this.categoryName)&&(identical(other.transaction, _this.transaction) || other.transaction == _this.transaction)&&(identical(other.eventTitle, _this.eventTitle) || other.eventTitle == _this.eventTitle)&&(identical(other.eventStartsAt, _this.eventStartsAt) || other.eventStartsAt == _this.eventStartsAt)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.thanksLabel, _this.thanksLabel) || other.thanksLabel == _this.thanksLabel)&&(identical(other.thanked, _this.thanked) || other.thanked == _this.thanked));
}


@override
int get hashCode {
  final _this = this as PartnerActivity;
  return Object.hash(runtimeType,_this.kind,_this.targetId,_this.at,_this.count,_this.listName,_this.itemText,_this.amount,_this.categoryName,_this.transaction,_this.eventTitle,_this.eventStartsAt,_this.itemId,_this.thanksLabel,_this.thanked);
}

@override
String toString() {
  final _this = this as PartnerActivity;
  return 'PartnerActivity(kind: ${_this.kind}, targetId: ${_this.targetId}, at: ${_this.at}, count: ${_this.count}, listName: ${_this.listName}, itemText: ${_this.itemText}, amount: ${_this.amount}, categoryName: ${_this.categoryName}, transaction: ${_this.transaction}, eventTitle: ${_this.eventTitle}, eventStartsAt: ${_this.eventStartsAt}, itemId: ${_this.itemId}, thanksLabel: ${_this.thanksLabel}, thanked: ${_this.thanked})';
}


}

/// @nodoc
abstract mixin class $PartnerActivityCopyWith<$Res>  {
  factory $PartnerActivityCopyWith(PartnerActivity value, $Res Function(PartnerActivity) _then) = _$PartnerActivityCopyWithImpl;
@useResult
$Res call({
 PartnerActivityKind kind, String targetId, DateTime at, int count, String? listName, String? itemText, int? amount, String? categoryName, Transaction? transaction, String? eventTitle, DateTime? eventStartsAt, String? itemId, String? thanksLabel, bool thanked
});


$TransactionCopyWith<$Res>? get transaction;

}
/// @nodoc
class _$PartnerActivityCopyWithImpl<$Res>
    implements $PartnerActivityCopyWith<$Res> {
  _$PartnerActivityCopyWithImpl(this._self, this._then);

  final PartnerActivity _self;
  final $Res Function(PartnerActivity) _then;

/// Create a copy of PartnerActivity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? targetId = null,Object? at = null,Object? count = null,Object? listName = freezed,Object? itemText = freezed,Object? amount = freezed,Object? categoryName = freezed,Object? transaction = freezed,Object? eventTitle = freezed,Object? eventStartsAt = freezed,Object? itemId = freezed,Object? thanksLabel = freezed,Object? thanked = null,}) {
  return _then(PartnerActivity(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PartnerActivityKind,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,listName: freezed == listName ? _self.listName : listName // ignore: cast_nullable_to_non_nullable
as String?,itemText: freezed == itemText ? _self.itemText : itemText // ignore: cast_nullable_to_non_nullable
as String?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,transaction: freezed == transaction ? _self.transaction : transaction // ignore: cast_nullable_to_non_nullable
as Transaction?,eventTitle: freezed == eventTitle ? _self.eventTitle : eventTitle // ignore: cast_nullable_to_non_nullable
as String?,eventStartsAt: freezed == eventStartsAt ? _self.eventStartsAt : eventStartsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String?,thanksLabel: freezed == thanksLabel ? _self.thanksLabel : thanksLabel // ignore: cast_nullable_to_non_nullable
as String?,thanked: null == thanked ? _self.thanked : thanked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of PartnerActivity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransactionCopyWith<$Res>? get transaction {
    if (_self.transaction == null) {
    return null;
  }

  return $TransactionCopyWith<$Res>(_self.transaction!, (value) {
    return _then(_self.copyWith(transaction: value));
  });
}
}


/// Adds pattern-matching-related methods to [PartnerActivity].
extension PartnerActivityPatterns on PartnerActivity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PartnerActivity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PartnerActivity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PartnerActivity value)  $default,){
final _that = this;
switch (_that) {
case _PartnerActivity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PartnerActivity value)?  $default,){
final _that = this;
switch (_that) {
case _PartnerActivity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PartnerActivityKind kind,  String targetId,  DateTime at,  int count,  String? listName,  String? itemText,  int? amount,  String? categoryName,  Transaction? transaction,  String? eventTitle,  DateTime? eventStartsAt,  String? itemId,  String? thanksLabel,  bool thanked)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PartnerActivity() when $default != null:
return $default(_that.kind,_that.targetId,_that.at,_that.count,_that.listName,_that.itemText,_that.amount,_that.categoryName,_that.transaction,_that.eventTitle,_that.eventStartsAt,_that.itemId,_that.thanksLabel,_that.thanked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PartnerActivityKind kind,  String targetId,  DateTime at,  int count,  String? listName,  String? itemText,  int? amount,  String? categoryName,  Transaction? transaction,  String? eventTitle,  DateTime? eventStartsAt,  String? itemId,  String? thanksLabel,  bool thanked)  $default,) {final _that = this;
switch (_that) {
case _PartnerActivity():
return $default(_that.kind,_that.targetId,_that.at,_that.count,_that.listName,_that.itemText,_that.amount,_that.categoryName,_that.transaction,_that.eventTitle,_that.eventStartsAt,_that.itemId,_that.thanksLabel,_that.thanked);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PartnerActivityKind kind,  String targetId,  DateTime at,  int count,  String? listName,  String? itemText,  int? amount,  String? categoryName,  Transaction? transaction,  String? eventTitle,  DateTime? eventStartsAt,  String? itemId,  String? thanksLabel,  bool thanked)?  $default,) {final _that = this;
switch (_that) {
case _PartnerActivity() when $default != null:
return $default(_that.kind,_that.targetId,_that.at,_that.count,_that.listName,_that.itemText,_that.amount,_that.categoryName,_that.transaction,_that.eventTitle,_that.eventStartsAt,_that.itemId,_that.thanksLabel,_that.thanked);case _:
  return null;

}
}

}

/// @nodoc


class _PartnerActivity implements PartnerActivity {
  const _PartnerActivity({required this.kind, required this.targetId, required this.at, this.count = 1, this.listName, this.itemText, this.amount, this.categoryName, this.transaction, this.eventTitle, this.eventStartsAt, this.itemId, this.thanksLabel, this.thanked = false});
  

@override final  PartnerActivityKind kind;
@override final  String targetId;
@override final  DateTime at;
@override@JsonKey() final  int count;
@override final  String? listName;
@override final  String? itemText;
@override final  int? amount;
@override final  String? categoryName;
@override final  Transaction? transaction;
@override final  String? eventTitle;
@override final  DateTime? eventStartsAt;
@override final  String? itemId;
@override final  String? thanksLabel;
@override@JsonKey() final  bool thanked;

/// Create a copy of PartnerActivity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartnerActivityCopyWith<_PartnerActivity> get copyWith => __$PartnerActivityCopyWithImpl<_PartnerActivity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PartnerActivity&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.at, at) || other.at == at)&&(identical(other.count, count) || other.count == count)&&(identical(other.listName, listName) || other.listName == listName)&&(identical(other.itemText, itemText) || other.itemText == itemText)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.transaction, transaction) || other.transaction == transaction)&&(identical(other.eventTitle, eventTitle) || other.eventTitle == eventTitle)&&(identical(other.eventStartsAt, eventStartsAt) || other.eventStartsAt == eventStartsAt)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.thanksLabel, thanksLabel) || other.thanksLabel == thanksLabel)&&(identical(other.thanked, thanked) || other.thanked == thanked));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,targetId,at,count,listName,itemText,amount,categoryName,transaction,eventTitle,eventStartsAt,itemId,thanksLabel,thanked);
}

@override
String toString() {
    return 'PartnerActivity(kind: $kind, targetId: $targetId, at: $at, count: $count, listName: $listName, itemText: $itemText, amount: $amount, categoryName: $categoryName, transaction: $transaction, eventTitle: $eventTitle, eventStartsAt: $eventStartsAt, itemId: $itemId, thanksLabel: $thanksLabel, thanked: $thanked)';
}


}

/// @nodoc
abstract mixin class _$PartnerActivityCopyWith<$Res> implements $PartnerActivityCopyWith<$Res> {
  factory _$PartnerActivityCopyWith(_PartnerActivity value, $Res Function(_PartnerActivity) _then) = __$PartnerActivityCopyWithImpl;
@override @useResult
$Res call({
 PartnerActivityKind kind, String targetId, DateTime at, int count, String? listName, String? itemText, int? amount, String? categoryName, Transaction? transaction, String? eventTitle, DateTime? eventStartsAt, String? itemId, String? thanksLabel, bool thanked
});


@override $TransactionCopyWith<$Res>? get transaction;

}
/// @nodoc
class __$PartnerActivityCopyWithImpl<$Res>
    implements _$PartnerActivityCopyWith<$Res> {
  __$PartnerActivityCopyWithImpl(this._self, this._then);

  final _PartnerActivity _self;
  final $Res Function(_PartnerActivity) _then;

/// Create a copy of PartnerActivity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? targetId = null,Object? at = null,Object? count = null,Object? listName = freezed,Object? itemText = freezed,Object? amount = freezed,Object? categoryName = freezed,Object? transaction = freezed,Object? eventTitle = freezed,Object? eventStartsAt = freezed,Object? itemId = freezed,Object? thanksLabel = freezed,Object? thanked = null,}) {
  return _then(_PartnerActivity(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PartnerActivityKind,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,listName: freezed == listName ? _self.listName : listName // ignore: cast_nullable_to_non_nullable
as String?,itemText: freezed == itemText ? _self.itemText : itemText // ignore: cast_nullable_to_non_nullable
as String?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,transaction: freezed == transaction ? _self.transaction : transaction // ignore: cast_nullable_to_non_nullable
as Transaction?,eventTitle: freezed == eventTitle ? _self.eventTitle : eventTitle // ignore: cast_nullable_to_non_nullable
as String?,eventStartsAt: freezed == eventStartsAt ? _self.eventStartsAt : eventStartsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String?,thanksLabel: freezed == thanksLabel ? _self.thanksLabel : thanksLabel // ignore: cast_nullable_to_non_nullable
as String?,thanked: null == thanked ? _self.thanked : thanked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PartnerActivity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransactionCopyWith<$Res>? get transaction {
    if (_self.transaction == null) {
    return null;
  }

  return $TransactionCopyWith<$Res>(_self.transaction!, (value) {
    return _then(_self.copyWith(transaction: value));
  });
}
}

// dart format on
