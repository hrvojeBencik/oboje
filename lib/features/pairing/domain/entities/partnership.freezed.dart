// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'partnership.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Partnership {

 String get id; String get user1Id; String? get user2Id; String get inviteCode; DateTime get inviteExpiresAt; PartnershipStatus get status; String get currency; DateTime? get connectedAt; DateTime? get archivedAt; DateTime? get plusUntil; int? get monthlyBudgetCents;
/// Create a copy of Partnership
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnershipCopyWith<Partnership> get copyWith => _$PartnershipCopyWithImpl<Partnership>(this as Partnership, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Partnership;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Partnership&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.user1Id, _this.user1Id) || other.user1Id == _this.user1Id)&&(identical(other.user2Id, _this.user2Id) || other.user2Id == _this.user2Id)&&(identical(other.inviteCode, _this.inviteCode) || other.inviteCode == _this.inviteCode)&&(identical(other.inviteExpiresAt, _this.inviteExpiresAt) || other.inviteExpiresAt == _this.inviteExpiresAt)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.connectedAt, _this.connectedAt) || other.connectedAt == _this.connectedAt)&&(identical(other.archivedAt, _this.archivedAt) || other.archivedAt == _this.archivedAt)&&(identical(other.plusUntil, _this.plusUntil) || other.plusUntil == _this.plusUntil)&&(identical(other.monthlyBudgetCents, _this.monthlyBudgetCents) || other.monthlyBudgetCents == _this.monthlyBudgetCents));
}


@override
int get hashCode {
  final _this = this as Partnership;
  return Object.hash(runtimeType,_this.id,_this.user1Id,_this.user2Id,_this.inviteCode,_this.inviteExpiresAt,_this.status,_this.currency,_this.connectedAt,_this.archivedAt,_this.plusUntil,_this.monthlyBudgetCents);
}

@override
String toString() {
  final _this = this as Partnership;
  return 'Partnership(id: ${_this.id}, user1Id: ${_this.user1Id}, user2Id: ${_this.user2Id}, inviteCode: ${_this.inviteCode}, inviteExpiresAt: ${_this.inviteExpiresAt}, status: ${_this.status}, currency: ${_this.currency}, connectedAt: ${_this.connectedAt}, archivedAt: ${_this.archivedAt}, plusUntil: ${_this.plusUntil}, monthlyBudgetCents: ${_this.monthlyBudgetCents})';
}


}

/// @nodoc
abstract mixin class $PartnershipCopyWith<$Res>  {
  factory $PartnershipCopyWith(Partnership value, $Res Function(Partnership) _then) = _$PartnershipCopyWithImpl;
@useResult
$Res call({
 String id, String user1Id, String? user2Id, String inviteCode, DateTime inviteExpiresAt, PartnershipStatus status, String currency, DateTime? connectedAt, DateTime? archivedAt, DateTime? plusUntil, int? monthlyBudgetCents
});




}
/// @nodoc
class _$PartnershipCopyWithImpl<$Res>
    implements $PartnershipCopyWith<$Res> {
  _$PartnershipCopyWithImpl(this._self, this._then);

  final Partnership _self;
  final $Res Function(Partnership) _then;

/// Create a copy of Partnership
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? user1Id = null,Object? user2Id = freezed,Object? inviteCode = null,Object? inviteExpiresAt = null,Object? status = null,Object? currency = null,Object? connectedAt = freezed,Object? archivedAt = freezed,Object? plusUntil = freezed,Object? monthlyBudgetCents = freezed,}) {
  return _then(Partnership(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,user1Id: null == user1Id ? _self.user1Id : user1Id // ignore: cast_nullable_to_non_nullable
as String,user2Id: freezed == user2Id ? _self.user2Id : user2Id // ignore: cast_nullable_to_non_nullable
as String?,inviteCode: null == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String,inviteExpiresAt: null == inviteExpiresAt ? _self.inviteExpiresAt : inviteExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PartnershipStatus,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,connectedAt: freezed == connectedAt ? _self.connectedAt : connectedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,plusUntil: freezed == plusUntil ? _self.plusUntil : plusUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,monthlyBudgetCents: freezed == monthlyBudgetCents ? _self.monthlyBudgetCents : monthlyBudgetCents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Partnership].
extension PartnershipPatterns on Partnership {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Partnership value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Partnership() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Partnership value)  $default,){
final _that = this;
switch (_that) {
case _Partnership():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Partnership value)?  $default,){
final _that = this;
switch (_that) {
case _Partnership() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String user1Id,  String? user2Id,  String inviteCode,  DateTime inviteExpiresAt,  PartnershipStatus status,  String currency,  DateTime? connectedAt,  DateTime? archivedAt,  DateTime? plusUntil,  int? monthlyBudgetCents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Partnership() when $default != null:
return $default(_that.id,_that.user1Id,_that.user2Id,_that.inviteCode,_that.inviteExpiresAt,_that.status,_that.currency,_that.connectedAt,_that.archivedAt,_that.plusUntil,_that.monthlyBudgetCents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String user1Id,  String? user2Id,  String inviteCode,  DateTime inviteExpiresAt,  PartnershipStatus status,  String currency,  DateTime? connectedAt,  DateTime? archivedAt,  DateTime? plusUntil,  int? monthlyBudgetCents)  $default,) {final _that = this;
switch (_that) {
case _Partnership():
return $default(_that.id,_that.user1Id,_that.user2Id,_that.inviteCode,_that.inviteExpiresAt,_that.status,_that.currency,_that.connectedAt,_that.archivedAt,_that.plusUntil,_that.monthlyBudgetCents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String user1Id,  String? user2Id,  String inviteCode,  DateTime inviteExpiresAt,  PartnershipStatus status,  String currency,  DateTime? connectedAt,  DateTime? archivedAt,  DateTime? plusUntil,  int? monthlyBudgetCents)?  $default,) {final _that = this;
switch (_that) {
case _Partnership() when $default != null:
return $default(_that.id,_that.user1Id,_that.user2Id,_that.inviteCode,_that.inviteExpiresAt,_that.status,_that.currency,_that.connectedAt,_that.archivedAt,_that.plusUntil,_that.monthlyBudgetCents);case _:
  return null;

}
}

}

/// @nodoc


class _Partnership extends Partnership {
  const _Partnership({required this.id, required this.user1Id, this.user2Id, required this.inviteCode, required this.inviteExpiresAt, required this.status, required this.currency, this.connectedAt, this.archivedAt, this.plusUntil, this.monthlyBudgetCents}): super._();
  

@override final  String id;
@override final  String user1Id;
@override final  String? user2Id;
@override final  String inviteCode;
@override final  DateTime inviteExpiresAt;
@override final  PartnershipStatus status;
@override final  String currency;
@override final  DateTime? connectedAt;
@override final  DateTime? archivedAt;
@override final  DateTime? plusUntil;
@override final  int? monthlyBudgetCents;

/// Create a copy of Partnership
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartnershipCopyWith<_Partnership> get copyWith => __$PartnershipCopyWithImpl<_Partnership>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Partnership&&(identical(other.id, id) || other.id == id)&&(identical(other.user1Id, user1Id) || other.user1Id == user1Id)&&(identical(other.user2Id, user2Id) || other.user2Id == user2Id)&&(identical(other.inviteCode, inviteCode) || other.inviteCode == inviteCode)&&(identical(other.inviteExpiresAt, inviteExpiresAt) || other.inviteExpiresAt == inviteExpiresAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.connectedAt, connectedAt) || other.connectedAt == connectedAt)&&(identical(other.archivedAt, archivedAt) || other.archivedAt == archivedAt)&&(identical(other.plusUntil, plusUntil) || other.plusUntil == plusUntil)&&(identical(other.monthlyBudgetCents, monthlyBudgetCents) || other.monthlyBudgetCents == monthlyBudgetCents));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,user1Id,user2Id,inviteCode,inviteExpiresAt,status,currency,connectedAt,archivedAt,plusUntil,monthlyBudgetCents);
}

@override
String toString() {
    return 'Partnership(id: $id, user1Id: $user1Id, user2Id: $user2Id, inviteCode: $inviteCode, inviteExpiresAt: $inviteExpiresAt, status: $status, currency: $currency, connectedAt: $connectedAt, archivedAt: $archivedAt, plusUntil: $plusUntil, monthlyBudgetCents: $monthlyBudgetCents)';
}


}

/// @nodoc
abstract mixin class _$PartnershipCopyWith<$Res> implements $PartnershipCopyWith<$Res> {
  factory _$PartnershipCopyWith(_Partnership value, $Res Function(_Partnership) _then) = __$PartnershipCopyWithImpl;
@override @useResult
$Res call({
 String id, String user1Id, String? user2Id, String inviteCode, DateTime inviteExpiresAt, PartnershipStatus status, String currency, DateTime? connectedAt, DateTime? archivedAt, DateTime? plusUntil, int? monthlyBudgetCents
});




}
/// @nodoc
class __$PartnershipCopyWithImpl<$Res>
    implements _$PartnershipCopyWith<$Res> {
  __$PartnershipCopyWithImpl(this._self, this._then);

  final _Partnership _self;
  final $Res Function(_Partnership) _then;

/// Create a copy of Partnership
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? user1Id = null,Object? user2Id = freezed,Object? inviteCode = null,Object? inviteExpiresAt = null,Object? status = null,Object? currency = null,Object? connectedAt = freezed,Object? archivedAt = freezed,Object? plusUntil = freezed,Object? monthlyBudgetCents = freezed,}) {
  return _then(_Partnership(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,user1Id: null == user1Id ? _self.user1Id : user1Id // ignore: cast_nullable_to_non_nullable
as String,user2Id: freezed == user2Id ? _self.user2Id : user2Id // ignore: cast_nullable_to_non_nullable
as String?,inviteCode: null == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String,inviteExpiresAt: null == inviteExpiresAt ? _self.inviteExpiresAt : inviteExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PartnershipStatus,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,connectedAt: freezed == connectedAt ? _self.connectedAt : connectedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,plusUntil: freezed == plusUntil ? _self.plusUntil : plusUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,monthlyBudgetCents: freezed == monthlyBudgetCents ? _self.monthlyBudgetCents : monthlyBudgetCents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
