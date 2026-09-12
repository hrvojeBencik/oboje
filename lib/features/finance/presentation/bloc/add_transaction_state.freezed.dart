// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_transaction_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddTransactionState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AddTransactionState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AddTransactionState()';
}


}

/// @nodoc
class $AddTransactionStateCopyWith<$Res>  {
$AddTransactionStateCopyWith(AddTransactionState _, $Res Function(AddTransactionState) __);
}


/// Adds pattern-matching-related methods to [AddTransactionState].
extension AddTransactionStatePatterns on AddTransactionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AddTransactionEditing value)?  editing,TResult Function( AddTransactionSaved value)?  saved,TResult Function( AddTransactionFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AddTransactionEditing() when editing != null:
return editing(_that);case AddTransactionSaved() when saved != null:
return saved(_that);case AddTransactionFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AddTransactionEditing value)  editing,required TResult Function( AddTransactionSaved value)  saved,required TResult Function( AddTransactionFailure value)  failure,}){
final _that = this;
switch (_that) {
case AddTransactionEditing():
return editing(_that);case AddTransactionSaved():
return saved(_that);case AddTransactionFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AddTransactionEditing value)?  editing,TResult? Function( AddTransactionSaved value)?  saved,TResult? Function( AddTransactionFailure value)?  failure,}){
final _that = this;
switch (_that) {
case AddTransactionEditing() when editing != null:
return editing(_that);case AddTransactionSaved() when saved != null:
return saved(_that);case AddTransactionFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( AddTransactionType type,  String amountInput,  String? categoryId,  String? fundId,  Payer payer,  DateTime date,  String note,  bool submitting,  List<Category> categories,  List<Fund> funds,  String? partnerName)?  editing,TResult Function( Transaction transaction)?  saved,TResult Function( String code)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AddTransactionEditing() when editing != null:
return editing(_that.type,_that.amountInput,_that.categoryId,_that.fundId,_that.payer,_that.date,_that.note,_that.submitting,_that.categories,_that.funds,_that.partnerName);case AddTransactionSaved() when saved != null:
return saved(_that.transaction);case AddTransactionFailure() when failure != null:
return failure(_that.code);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( AddTransactionType type,  String amountInput,  String? categoryId,  String? fundId,  Payer payer,  DateTime date,  String note,  bool submitting,  List<Category> categories,  List<Fund> funds,  String? partnerName)  editing,required TResult Function( Transaction transaction)  saved,required TResult Function( String code)  failure,}) {final _that = this;
switch (_that) {
case AddTransactionEditing():
return editing(_that.type,_that.amountInput,_that.categoryId,_that.fundId,_that.payer,_that.date,_that.note,_that.submitting,_that.categories,_that.funds,_that.partnerName);case AddTransactionSaved():
return saved(_that.transaction);case AddTransactionFailure():
return failure(_that.code);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( AddTransactionType type,  String amountInput,  String? categoryId,  String? fundId,  Payer payer,  DateTime date,  String note,  bool submitting,  List<Category> categories,  List<Fund> funds,  String? partnerName)?  editing,TResult? Function( Transaction transaction)?  saved,TResult? Function( String code)?  failure,}) {final _that = this;
switch (_that) {
case AddTransactionEditing() when editing != null:
return editing(_that.type,_that.amountInput,_that.categoryId,_that.fundId,_that.payer,_that.date,_that.note,_that.submitting,_that.categories,_that.funds,_that.partnerName);case AddTransactionSaved() when saved != null:
return saved(_that.transaction);case AddTransactionFailure() when failure != null:
return failure(_that.code);case _:
  return null;

}
}

}

/// @nodoc


class AddTransactionEditing implements AddTransactionState {
  const AddTransactionEditing({required this.type, required this.amountInput, this.categoryId, this.fundId, required this.payer, required this.date, this.note = '', this.submitting = false,  List<Category> categories = const <Category>[],  List<Fund> funds = const <Fund>[], this.partnerName}): _categories = categories,_funds = funds;
  

 final  AddTransactionType type;
 final  String amountInput;
 final  String? categoryId;
 final  String? fundId;
 final  Payer payer;
 final  DateTime date;
@JsonKey() final  String note;
@JsonKey() final  bool submitting;
 final  List<Category> _categories;
@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  List<Fund> _funds;
@JsonKey() List<Fund> get funds {
  if (_funds is EqualUnmodifiableListView) return _funds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_funds);
}

 final  String? partnerName;

/// Create a copy of AddTransactionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddTransactionEditingCopyWith<AddTransactionEditing> get copyWith => _$AddTransactionEditingCopyWithImpl<AddTransactionEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AddTransactionEditing&&(identical(other.type, type) || other.type == type)&&(identical(other.amountInput, amountInput) || other.amountInput == amountInput)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.fundId, fundId) || other.fundId == fundId)&&(identical(other.payer, payer) || other.payer == payer)&&(identical(other.date, date) || other.date == date)&&(identical(other.note, note) || other.note == note)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&const DeepCollectionEquality().equals(other.categories, _categories)&&const DeepCollectionEquality().equals(other.funds, _funds)&&(identical(other.partnerName, partnerName) || other.partnerName == partnerName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,amountInput,categoryId,fundId,payer,date,note,submitting,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_funds),partnerName);
}

@override
String toString() {
    return 'AddTransactionState.editing(type: $type, amountInput: $amountInput, categoryId: $categoryId, fundId: $fundId, payer: $payer, date: $date, note: $note, submitting: $submitting, categories: $categories, funds: $funds, partnerName: $partnerName)';
}


}

/// @nodoc
abstract mixin class $AddTransactionEditingCopyWith<$Res> implements $AddTransactionStateCopyWith<$Res> {
  factory $AddTransactionEditingCopyWith(AddTransactionEditing value, $Res Function(AddTransactionEditing) _then) = _$AddTransactionEditingCopyWithImpl;
@useResult
$Res call({
 AddTransactionType type, String amountInput, String? categoryId, String? fundId, Payer payer, DateTime date, String note, bool submitting, List<Category> categories, List<Fund> funds, String? partnerName
});




}
/// @nodoc
class _$AddTransactionEditingCopyWithImpl<$Res>
    implements $AddTransactionEditingCopyWith<$Res> {
  _$AddTransactionEditingCopyWithImpl(this._self, this._then);

  final AddTransactionEditing _self;
  final $Res Function(AddTransactionEditing) _then;

/// Create a copy of AddTransactionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? type = null,Object? amountInput = null,Object? categoryId = freezed,Object? fundId = freezed,Object? payer = null,Object? date = null,Object? note = null,Object? submitting = null,Object? categories = null,Object? funds = null,Object? partnerName = freezed,}) {
  return _then(AddTransactionEditing(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AddTransactionType,amountInput: null == amountInput ? _self.amountInput : amountInput // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,fundId: freezed == fundId ? _self.fundId : fundId // ignore: cast_nullable_to_non_nullable
as String?,payer: null == payer ? _self.payer : payer // ignore: cast_nullable_to_non_nullable
as Payer,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,funds: null == funds ? _self._funds : funds // ignore: cast_nullable_to_non_nullable
as List<Fund>,partnerName: freezed == partnerName ? _self.partnerName : partnerName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class AddTransactionSaved implements AddTransactionState {
  const AddTransactionSaved(this.transaction);
  

 final  Transaction transaction;

/// Create a copy of AddTransactionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddTransactionSavedCopyWith<AddTransactionSaved> get copyWith => _$AddTransactionSavedCopyWithImpl<AddTransactionSaved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AddTransactionSaved&&(identical(other.transaction, transaction) || other.transaction == transaction));
}


@override
int get hashCode {
    return Object.hash(runtimeType,transaction);
}

@override
String toString() {
    return 'AddTransactionState.saved(transaction: $transaction)';
}


}

/// @nodoc
abstract mixin class $AddTransactionSavedCopyWith<$Res> implements $AddTransactionStateCopyWith<$Res> {
  factory $AddTransactionSavedCopyWith(AddTransactionSaved value, $Res Function(AddTransactionSaved) _then) = _$AddTransactionSavedCopyWithImpl;
@useResult
$Res call({
 Transaction transaction
});


$TransactionCopyWith<$Res> get transaction;

}
/// @nodoc
class _$AddTransactionSavedCopyWithImpl<$Res>
    implements $AddTransactionSavedCopyWith<$Res> {
  _$AddTransactionSavedCopyWithImpl(this._self, this._then);

  final AddTransactionSaved _self;
  final $Res Function(AddTransactionSaved) _then;

/// Create a copy of AddTransactionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? transaction = null,}) {
  return _then(AddTransactionSaved(
null == transaction ? _self.transaction : transaction // ignore: cast_nullable_to_non_nullable
as Transaction,
  ));
}

/// Create a copy of AddTransactionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransactionCopyWith<$Res> get transaction {
  
  return $TransactionCopyWith<$Res>(_self.transaction, (value) {
    return _then(_self.copyWith(transaction: value));
  });
}
}

/// @nodoc


class AddTransactionFailure implements AddTransactionState {
  const AddTransactionFailure(this.code);
  

 final  String code;

/// Create a copy of AddTransactionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddTransactionFailureCopyWith<AddTransactionFailure> get copyWith => _$AddTransactionFailureCopyWithImpl<AddTransactionFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AddTransactionFailure&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code);
}

@override
String toString() {
    return 'AddTransactionState.failure(code: $code)';
}


}

/// @nodoc
abstract mixin class $AddTransactionFailureCopyWith<$Res> implements $AddTransactionStateCopyWith<$Res> {
  factory $AddTransactionFailureCopyWith(AddTransactionFailure value, $Res Function(AddTransactionFailure) _then) = _$AddTransactionFailureCopyWithImpl;
@useResult
$Res call({
 String code
});




}
/// @nodoc
class _$AddTransactionFailureCopyWithImpl<$Res>
    implements $AddTransactionFailureCopyWith<$Res> {
  _$AddTransactionFailureCopyWithImpl(this._self, this._then);

  final AddTransactionFailure _self;
  final $Res Function(AddTransactionFailure) _then;

/// Create a copy of AddTransactionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(AddTransactionFailure(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
