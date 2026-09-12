// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fund.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Fund {

 String get id; String get name; String get icon; int? get targetAmount; DateTime? get deadline; int get balance;
/// Create a copy of Fund
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FundCopyWith<Fund> get copyWith => _$FundCopyWithImpl<Fund>(this as Fund, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Fund;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Fund&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.targetAmount, _this.targetAmount) || other.targetAmount == _this.targetAmount)&&(identical(other.deadline, _this.deadline) || other.deadline == _this.deadline)&&(identical(other.balance, _this.balance) || other.balance == _this.balance));
}


@override
int get hashCode {
  final _this = this as Fund;
  return Object.hash(runtimeType,_this.id,_this.name,_this.icon,_this.targetAmount,_this.deadline,_this.balance);
}

@override
String toString() {
  final _this = this as Fund;
  return 'Fund(id: ${_this.id}, name: ${_this.name}, icon: ${_this.icon}, targetAmount: ${_this.targetAmount}, deadline: ${_this.deadline}, balance: ${_this.balance})';
}


}

/// @nodoc
abstract mixin class $FundCopyWith<$Res>  {
  factory $FundCopyWith(Fund value, $Res Function(Fund) _then) = _$FundCopyWithImpl;
@useResult
$Res call({
 String id, String name, String icon, int? targetAmount, DateTime? deadline, int balance
});




}
/// @nodoc
class _$FundCopyWithImpl<$Res>
    implements $FundCopyWith<$Res> {
  _$FundCopyWithImpl(this._self, this._then);

  final Fund _self;
  final $Res Function(Fund) _then;

/// Create a copy of Fund
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? targetAmount = freezed,Object? deadline = freezed,Object? balance = null,}) {
  return _then(Fund(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,targetAmount: freezed == targetAmount ? _self.targetAmount : targetAmount // ignore: cast_nullable_to_non_nullable
as int?,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as DateTime?,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Fund].
extension FundPatterns on Fund {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Fund value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Fund() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Fund value)  $default,){
final _that = this;
switch (_that) {
case _Fund():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Fund value)?  $default,){
final _that = this;
switch (_that) {
case _Fund() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String icon,  int? targetAmount,  DateTime? deadline,  int balance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Fund() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.targetAmount,_that.deadline,_that.balance);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String icon,  int? targetAmount,  DateTime? deadline,  int balance)  $default,) {final _that = this;
switch (_that) {
case _Fund():
return $default(_that.id,_that.name,_that.icon,_that.targetAmount,_that.deadline,_that.balance);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String icon,  int? targetAmount,  DateTime? deadline,  int balance)?  $default,) {final _that = this;
switch (_that) {
case _Fund() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.targetAmount,_that.deadline,_that.balance);case _:
  return null;

}
}

}

/// @nodoc


class _Fund implements Fund {
  const _Fund({required this.id, required this.name, required this.icon, this.targetAmount, this.deadline, this.balance = 0});
  

@override final  String id;
@override final  String name;
@override final  String icon;
@override final  int? targetAmount;
@override final  DateTime? deadline;
@override@JsonKey() final  int balance;

/// Create a copy of Fund
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FundCopyWith<_Fund> get copyWith => __$FundCopyWithImpl<_Fund>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Fund&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.targetAmount, targetAmount) || other.targetAmount == targetAmount)&&(identical(other.deadline, deadline) || other.deadline == deadline)&&(identical(other.balance, balance) || other.balance == balance));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,icon,targetAmount,deadline,balance);
}

@override
String toString() {
    return 'Fund(id: $id, name: $name, icon: $icon, targetAmount: $targetAmount, deadline: $deadline, balance: $balance)';
}


}

/// @nodoc
abstract mixin class _$FundCopyWith<$Res> implements $FundCopyWith<$Res> {
  factory _$FundCopyWith(_Fund value, $Res Function(_Fund) _then) = __$FundCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String icon, int? targetAmount, DateTime? deadline, int balance
});




}
/// @nodoc
class __$FundCopyWithImpl<$Res>
    implements _$FundCopyWith<$Res> {
  __$FundCopyWithImpl(this._self, this._then);

  final _Fund _self;
  final $Res Function(_Fund) _then;

/// Create a copy of Fund
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? targetAmount = freezed,Object? deadline = freezed,Object? balance = null,}) {
  return _then(_Fund(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,targetAmount: freezed == targetAmount ? _self.targetAmount : targetAmount // ignore: cast_nullable_to_non_nullable
as int?,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as DateTime?,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
