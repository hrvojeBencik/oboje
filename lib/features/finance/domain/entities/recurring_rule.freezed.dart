// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recurring_rule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecurringRule {

 String get id; int get amount; TransactionType get type; String? get categoryId; String? get fundId; Payer get paidBy; String? get note; Frequency get frequency; DateTime get nextRunOn; bool get isActive; bool get isSubscription;
/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecurringRuleCopyWith<RecurringRule> get copyWith => _$RecurringRuleCopyWithImpl<RecurringRule>(this as RecurringRule, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecurringRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecurringRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.fundId, _this.fundId) || other.fundId == _this.fundId)&&(identical(other.paidBy, _this.paidBy) || other.paidBy == _this.paidBy)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.frequency, _this.frequency) || other.frequency == _this.frequency)&&(identical(other.nextRunOn, _this.nextRunOn) || other.nextRunOn == _this.nextRunOn)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.isSubscription, _this.isSubscription) || other.isSubscription == _this.isSubscription));
}


@override
int get hashCode {
  final _this = this as RecurringRule;
  return Object.hash(runtimeType,_this.id,_this.amount,_this.type,_this.categoryId,_this.fundId,_this.paidBy,_this.note,_this.frequency,_this.nextRunOn,_this.isActive,_this.isSubscription);
}

@override
String toString() {
  final _this = this as RecurringRule;
  return 'RecurringRule(id: ${_this.id}, amount: ${_this.amount}, type: ${_this.type}, categoryId: ${_this.categoryId}, fundId: ${_this.fundId}, paidBy: ${_this.paidBy}, note: ${_this.note}, frequency: ${_this.frequency}, nextRunOn: ${_this.nextRunOn}, isActive: ${_this.isActive}, isSubscription: ${_this.isSubscription})';
}


}

/// @nodoc
abstract mixin class $RecurringRuleCopyWith<$Res>  {
  factory $RecurringRuleCopyWith(RecurringRule value, $Res Function(RecurringRule) _then) = _$RecurringRuleCopyWithImpl;
@useResult
$Res call({
 String id, int amount, TransactionType type, String? categoryId, String? fundId, Payer paidBy, String? note, Frequency frequency, DateTime nextRunOn, bool isActive, bool isSubscription
});




}
/// @nodoc
class _$RecurringRuleCopyWithImpl<$Res>
    implements $RecurringRuleCopyWith<$Res> {
  _$RecurringRuleCopyWithImpl(this._self, this._then);

  final RecurringRule _self;
  final $Res Function(RecurringRule) _then;

/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? amount = null,Object? type = null,Object? categoryId = freezed,Object? fundId = freezed,Object? paidBy = null,Object? note = freezed,Object? frequency = null,Object? nextRunOn = null,Object? isActive = null,Object? isSubscription = null,}) {
  return _then(RecurringRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,fundId: freezed == fundId ? _self.fundId : fundId // ignore: cast_nullable_to_non_nullable
as String?,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as Payer,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as Frequency,nextRunOn: null == nextRunOn ? _self.nextRunOn : nextRunOn // ignore: cast_nullable_to_non_nullable
as DateTime,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isSubscription: null == isSubscription ? _self.isSubscription : isSubscription // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [RecurringRule].
extension RecurringRulePatterns on RecurringRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecurringRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecurringRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecurringRule value)  $default,){
final _that = this;
switch (_that) {
case _RecurringRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecurringRule value)?  $default,){
final _that = this;
switch (_that) {
case _RecurringRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int amount,  TransactionType type,  String? categoryId,  String? fundId,  Payer paidBy,  String? note,  Frequency frequency,  DateTime nextRunOn,  bool isActive,  bool isSubscription)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecurringRule() when $default != null:
return $default(_that.id,_that.amount,_that.type,_that.categoryId,_that.fundId,_that.paidBy,_that.note,_that.frequency,_that.nextRunOn,_that.isActive,_that.isSubscription);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int amount,  TransactionType type,  String? categoryId,  String? fundId,  Payer paidBy,  String? note,  Frequency frequency,  DateTime nextRunOn,  bool isActive,  bool isSubscription)  $default,) {final _that = this;
switch (_that) {
case _RecurringRule():
return $default(_that.id,_that.amount,_that.type,_that.categoryId,_that.fundId,_that.paidBy,_that.note,_that.frequency,_that.nextRunOn,_that.isActive,_that.isSubscription);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int amount,  TransactionType type,  String? categoryId,  String? fundId,  Payer paidBy,  String? note,  Frequency frequency,  DateTime nextRunOn,  bool isActive,  bool isSubscription)?  $default,) {final _that = this;
switch (_that) {
case _RecurringRule() when $default != null:
return $default(_that.id,_that.amount,_that.type,_that.categoryId,_that.fundId,_that.paidBy,_that.note,_that.frequency,_that.nextRunOn,_that.isActive,_that.isSubscription);case _:
  return null;

}
}

}

/// @nodoc


class _RecurringRule implements RecurringRule {
  const _RecurringRule({required this.id, required this.amount, required this.type, this.categoryId, this.fundId, required this.paidBy, this.note, required this.frequency, required this.nextRunOn, required this.isActive, this.isSubscription = false});
  

@override final  String id;
@override final  int amount;
@override final  TransactionType type;
@override final  String? categoryId;
@override final  String? fundId;
@override final  Payer paidBy;
@override final  String? note;
@override final  Frequency frequency;
@override final  DateTime nextRunOn;
@override final  bool isActive;
@override@JsonKey() final  bool isSubscription;

/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecurringRuleCopyWith<_RecurringRule> get copyWith => __$RecurringRuleCopyWithImpl<_RecurringRule>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecurringRule&&(identical(other.id, id) || other.id == id)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.type, type) || other.type == type)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.fundId, fundId) || other.fundId == fundId)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&(identical(other.note, note) || other.note == note)&&(identical(other.frequency, frequency) || other.frequency == frequency)&&(identical(other.nextRunOn, nextRunOn) || other.nextRunOn == nextRunOn)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.isSubscription, isSubscription) || other.isSubscription == isSubscription));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,amount,type,categoryId,fundId,paidBy,note,frequency,nextRunOn,isActive,isSubscription);
}

@override
String toString() {
    return 'RecurringRule(id: $id, amount: $amount, type: $type, categoryId: $categoryId, fundId: $fundId, paidBy: $paidBy, note: $note, frequency: $frequency, nextRunOn: $nextRunOn, isActive: $isActive, isSubscription: $isSubscription)';
}


}

/// @nodoc
abstract mixin class _$RecurringRuleCopyWith<$Res> implements $RecurringRuleCopyWith<$Res> {
  factory _$RecurringRuleCopyWith(_RecurringRule value, $Res Function(_RecurringRule) _then) = __$RecurringRuleCopyWithImpl;
@override @useResult
$Res call({
 String id, int amount, TransactionType type, String? categoryId, String? fundId, Payer paidBy, String? note, Frequency frequency, DateTime nextRunOn, bool isActive, bool isSubscription
});




}
/// @nodoc
class __$RecurringRuleCopyWithImpl<$Res>
    implements _$RecurringRuleCopyWith<$Res> {
  __$RecurringRuleCopyWithImpl(this._self, this._then);

  final _RecurringRule _self;
  final $Res Function(_RecurringRule) _then;

/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? amount = null,Object? type = null,Object? categoryId = freezed,Object? fundId = freezed,Object? paidBy = null,Object? note = freezed,Object? frequency = null,Object? nextRunOn = null,Object? isActive = null,Object? isSubscription = null,}) {
  return _then(_RecurringRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,fundId: freezed == fundId ? _self.fundId : fundId // ignore: cast_nullable_to_non_nullable
as String?,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as Payer,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as Frequency,nextRunOn: null == nextRunOn ? _self.nextRunOn : nextRunOn // ignore: cast_nullable_to_non_nullable
as DateTime,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isSubscription: null == isSubscription ? _self.isSubscription : isSubscription // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
