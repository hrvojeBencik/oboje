// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Transaction {

 String get id; int get amount; TransactionType get type; String? get categoryId; String? get fundId; Payer get paidBy; DateTime get occurredOn; int get user1ShareBps; String? get note; String? get recurringRuleId; String? get sourceItemId;/// Last day of the warranty (date-only), `null` for none (Oboje Plus).
 DateTime? get warrantyUntil; String get createdBy; DateTime get updatedAt;
/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionCopyWith<Transaction> get copyWith => _$TransactionCopyWithImpl<Transaction>(this as Transaction, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Transaction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Transaction&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.fundId, _this.fundId) || other.fundId == _this.fundId)&&(identical(other.paidBy, _this.paidBy) || other.paidBy == _this.paidBy)&&(identical(other.occurredOn, _this.occurredOn) || other.occurredOn == _this.occurredOn)&&(identical(other.user1ShareBps, _this.user1ShareBps) || other.user1ShareBps == _this.user1ShareBps)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.recurringRuleId, _this.recurringRuleId) || other.recurringRuleId == _this.recurringRuleId)&&(identical(other.sourceItemId, _this.sourceItemId) || other.sourceItemId == _this.sourceItemId)&&(identical(other.warrantyUntil, _this.warrantyUntil) || other.warrantyUntil == _this.warrantyUntil)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as Transaction;
  return Object.hash(runtimeType,_this.id,_this.amount,_this.type,_this.categoryId,_this.fundId,_this.paidBy,_this.occurredOn,_this.user1ShareBps,_this.note,_this.recurringRuleId,_this.sourceItemId,_this.warrantyUntil,_this.createdBy,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Transaction;
  return 'Transaction(id: ${_this.id}, amount: ${_this.amount}, type: ${_this.type}, categoryId: ${_this.categoryId}, fundId: ${_this.fundId}, paidBy: ${_this.paidBy}, occurredOn: ${_this.occurredOn}, user1ShareBps: ${_this.user1ShareBps}, note: ${_this.note}, recurringRuleId: ${_this.recurringRuleId}, sourceItemId: ${_this.sourceItemId}, warrantyUntil: ${_this.warrantyUntil}, createdBy: ${_this.createdBy}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $TransactionCopyWith<$Res>  {
  factory $TransactionCopyWith(Transaction value, $Res Function(Transaction) _then) = _$TransactionCopyWithImpl;
@useResult
$Res call({
 String id, int amount, TransactionType type, String? categoryId, String? fundId, Payer paidBy, DateTime occurredOn, int user1ShareBps, String? note, String? recurringRuleId, String? sourceItemId, DateTime? warrantyUntil, String createdBy, DateTime updatedAt
});




}
/// @nodoc
class _$TransactionCopyWithImpl<$Res>
    implements $TransactionCopyWith<$Res> {
  _$TransactionCopyWithImpl(this._self, this._then);

  final Transaction _self;
  final $Res Function(Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? amount = null,Object? type = null,Object? categoryId = freezed,Object? fundId = freezed,Object? paidBy = null,Object? occurredOn = null,Object? user1ShareBps = null,Object? note = freezed,Object? recurringRuleId = freezed,Object? sourceItemId = freezed,Object? warrantyUntil = freezed,Object? createdBy = null,Object? updatedAt = null,}) {
  return _then(Transaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,fundId: freezed == fundId ? _self.fundId : fundId // ignore: cast_nullable_to_non_nullable
as String?,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as Payer,occurredOn: null == occurredOn ? _self.occurredOn : occurredOn // ignore: cast_nullable_to_non_nullable
as DateTime,user1ShareBps: null == user1ShareBps ? _self.user1ShareBps : user1ShareBps // ignore: cast_nullable_to_non_nullable
as int,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,recurringRuleId: freezed == recurringRuleId ? _self.recurringRuleId : recurringRuleId // ignore: cast_nullable_to_non_nullable
as String?,sourceItemId: freezed == sourceItemId ? _self.sourceItemId : sourceItemId // ignore: cast_nullable_to_non_nullable
as String?,warrantyUntil: freezed == warrantyUntil ? _self.warrantyUntil : warrantyUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Transaction].
extension TransactionPatterns on Transaction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Transaction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Transaction value)  $default,){
final _that = this;
switch (_that) {
case _Transaction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Transaction value)?  $default,){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int amount,  TransactionType type,  String? categoryId,  String? fundId,  Payer paidBy,  DateTime occurredOn,  int user1ShareBps,  String? note,  String? recurringRuleId,  String? sourceItemId,  DateTime? warrantyUntil,  String createdBy,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.amount,_that.type,_that.categoryId,_that.fundId,_that.paidBy,_that.occurredOn,_that.user1ShareBps,_that.note,_that.recurringRuleId,_that.sourceItemId,_that.warrantyUntil,_that.createdBy,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int amount,  TransactionType type,  String? categoryId,  String? fundId,  Payer paidBy,  DateTime occurredOn,  int user1ShareBps,  String? note,  String? recurringRuleId,  String? sourceItemId,  DateTime? warrantyUntil,  String createdBy,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Transaction():
return $default(_that.id,_that.amount,_that.type,_that.categoryId,_that.fundId,_that.paidBy,_that.occurredOn,_that.user1ShareBps,_that.note,_that.recurringRuleId,_that.sourceItemId,_that.warrantyUntil,_that.createdBy,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int amount,  TransactionType type,  String? categoryId,  String? fundId,  Payer paidBy,  DateTime occurredOn,  int user1ShareBps,  String? note,  String? recurringRuleId,  String? sourceItemId,  DateTime? warrantyUntil,  String createdBy,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.amount,_that.type,_that.categoryId,_that.fundId,_that.paidBy,_that.occurredOn,_that.user1ShareBps,_that.note,_that.recurringRuleId,_that.sourceItemId,_that.warrantyUntil,_that.createdBy,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Transaction implements Transaction {
  const _Transaction({required this.id, required this.amount, required this.type, this.categoryId, this.fundId, required this.paidBy, required this.occurredOn, this.user1ShareBps = 5000, this.note, this.recurringRuleId, this.sourceItemId, this.warrantyUntil, required this.createdBy, required this.updatedAt});
  

@override final  String id;
@override final  int amount;
@override final  TransactionType type;
@override final  String? categoryId;
@override final  String? fundId;
@override final  Payer paidBy;
@override final  DateTime occurredOn;
@override@JsonKey() final  int user1ShareBps;
@override final  String? note;
@override final  String? recurringRuleId;
@override final  String? sourceItemId;
/// Last day of the warranty (date-only), `null` for none (Oboje Plus).
@override final  DateTime? warrantyUntil;
@override final  String createdBy;
@override final  DateTime updatedAt;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionCopyWith<_Transaction> get copyWith => __$TransactionCopyWithImpl<_Transaction>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Transaction&&(identical(other.id, id) || other.id == id)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.type, type) || other.type == type)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.fundId, fundId) || other.fundId == fundId)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&(identical(other.occurredOn, occurredOn) || other.occurredOn == occurredOn)&&(identical(other.user1ShareBps, user1ShareBps) || other.user1ShareBps == user1ShareBps)&&(identical(other.note, note) || other.note == note)&&(identical(other.recurringRuleId, recurringRuleId) || other.recurringRuleId == recurringRuleId)&&(identical(other.sourceItemId, sourceItemId) || other.sourceItemId == sourceItemId)&&(identical(other.warrantyUntil, warrantyUntil) || other.warrantyUntil == warrantyUntil)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,amount,type,categoryId,fundId,paidBy,occurredOn,user1ShareBps,note,recurringRuleId,sourceItemId,warrantyUntil,createdBy,updatedAt);
}

@override
String toString() {
    return 'Transaction(id: $id, amount: $amount, type: $type, categoryId: $categoryId, fundId: $fundId, paidBy: $paidBy, occurredOn: $occurredOn, user1ShareBps: $user1ShareBps, note: $note, recurringRuleId: $recurringRuleId, sourceItemId: $sourceItemId, warrantyUntil: $warrantyUntil, createdBy: $createdBy, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$TransactionCopyWith<$Res> implements $TransactionCopyWith<$Res> {
  factory _$TransactionCopyWith(_Transaction value, $Res Function(_Transaction) _then) = __$TransactionCopyWithImpl;
@override @useResult
$Res call({
 String id, int amount, TransactionType type, String? categoryId, String? fundId, Payer paidBy, DateTime occurredOn, int user1ShareBps, String? note, String? recurringRuleId, String? sourceItemId, DateTime? warrantyUntil, String createdBy, DateTime updatedAt
});




}
/// @nodoc
class __$TransactionCopyWithImpl<$Res>
    implements _$TransactionCopyWith<$Res> {
  __$TransactionCopyWithImpl(this._self, this._then);

  final _Transaction _self;
  final $Res Function(_Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? amount = null,Object? type = null,Object? categoryId = freezed,Object? fundId = freezed,Object? paidBy = null,Object? occurredOn = null,Object? user1ShareBps = null,Object? note = freezed,Object? recurringRuleId = freezed,Object? sourceItemId = freezed,Object? warrantyUntil = freezed,Object? createdBy = null,Object? updatedAt = null,}) {
  return _then(_Transaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,fundId: freezed == fundId ? _self.fundId : fundId // ignore: cast_nullable_to_non_nullable
as String?,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as Payer,occurredOn: null == occurredOn ? _self.occurredOn : occurredOn // ignore: cast_nullable_to_non_nullable
as DateTime,user1ShareBps: null == user1ShareBps ? _self.user1ShareBps : user1ShareBps // ignore: cast_nullable_to_non_nullable
as int,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,recurringRuleId: freezed == recurringRuleId ? _self.recurringRuleId : recurringRuleId // ignore: cast_nullable_to_non_nullable
as String?,sourceItemId: freezed == sourceItemId ? _self.sourceItemId : sourceItemId // ignore: cast_nullable_to_non_nullable
as String?,warrantyUntil: freezed == warrantyUntil ? _self.warrantyUntil : warrantyUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
