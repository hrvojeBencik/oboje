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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AddTransactionEditing value)?  editing,TResult Function( AddTransactionSaved value)?  saved,TResult Function( AddTransactionDeleted value)?  deleted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AddTransactionEditing() when editing != null:
return editing(_that);case AddTransactionSaved() when saved != null:
return saved(_that);case AddTransactionDeleted() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AddTransactionEditing value)  editing,required TResult Function( AddTransactionSaved value)  saved,required TResult Function( AddTransactionDeleted value)  deleted,}){
final _that = this;
switch (_that) {
case AddTransactionEditing():
return editing(_that);case AddTransactionSaved():
return saved(_that);case AddTransactionDeleted():
return deleted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AddTransactionEditing value)?  editing,TResult? Function( AddTransactionSaved value)?  saved,TResult? Function( AddTransactionDeleted value)?  deleted,}){
final _that = this;
switch (_that) {
case AddTransactionEditing() when editing != null:
return editing(_that);case AddTransactionSaved() when saved != null:
return saved(_that);case AddTransactionDeleted() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( AddTransactionType type,  String amountInput,  String? categoryId,  String? fundId,  Payer payer,  DateTime date,  String note,  Frequency? repeat,  DateTime? warrantyUntil,  bool submitting,  List<Category> categories,  List<Fund> funds,  String? partnerName,  int? fundBalance,  String? errorCode,  List<Attachment> receipts,  MonthlyBudgetPreview? budgetPreview,  bool scanning,  ScanFill? scanFill)?  editing,TResult Function( Transaction transaction,  bool receiptAttachFailed)?  saved,TResult Function()?  deleted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AddTransactionEditing() when editing != null:
return editing(_that.type,_that.amountInput,_that.categoryId,_that.fundId,_that.payer,_that.date,_that.note,_that.repeat,_that.warrantyUntil,_that.submitting,_that.categories,_that.funds,_that.partnerName,_that.fundBalance,_that.errorCode,_that.receipts,_that.budgetPreview,_that.scanning,_that.scanFill);case AddTransactionSaved() when saved != null:
return saved(_that.transaction,_that.receiptAttachFailed);case AddTransactionDeleted() when deleted != null:
return deleted();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( AddTransactionType type,  String amountInput,  String? categoryId,  String? fundId,  Payer payer,  DateTime date,  String note,  Frequency? repeat,  DateTime? warrantyUntil,  bool submitting,  List<Category> categories,  List<Fund> funds,  String? partnerName,  int? fundBalance,  String? errorCode,  List<Attachment> receipts,  MonthlyBudgetPreview? budgetPreview,  bool scanning,  ScanFill? scanFill)  editing,required TResult Function( Transaction transaction,  bool receiptAttachFailed)  saved,required TResult Function()  deleted,}) {final _that = this;
switch (_that) {
case AddTransactionEditing():
return editing(_that.type,_that.amountInput,_that.categoryId,_that.fundId,_that.payer,_that.date,_that.note,_that.repeat,_that.warrantyUntil,_that.submitting,_that.categories,_that.funds,_that.partnerName,_that.fundBalance,_that.errorCode,_that.receipts,_that.budgetPreview,_that.scanning,_that.scanFill);case AddTransactionSaved():
return saved(_that.transaction,_that.receiptAttachFailed);case AddTransactionDeleted():
return deleted();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( AddTransactionType type,  String amountInput,  String? categoryId,  String? fundId,  Payer payer,  DateTime date,  String note,  Frequency? repeat,  DateTime? warrantyUntil,  bool submitting,  List<Category> categories,  List<Fund> funds,  String? partnerName,  int? fundBalance,  String? errorCode,  List<Attachment> receipts,  MonthlyBudgetPreview? budgetPreview,  bool scanning,  ScanFill? scanFill)?  editing,TResult? Function( Transaction transaction,  bool receiptAttachFailed)?  saved,TResult? Function()?  deleted,}) {final _that = this;
switch (_that) {
case AddTransactionEditing() when editing != null:
return editing(_that.type,_that.amountInput,_that.categoryId,_that.fundId,_that.payer,_that.date,_that.note,_that.repeat,_that.warrantyUntil,_that.submitting,_that.categories,_that.funds,_that.partnerName,_that.fundBalance,_that.errorCode,_that.receipts,_that.budgetPreview,_that.scanning,_that.scanFill);case AddTransactionSaved() when saved != null:
return saved(_that.transaction,_that.receiptAttachFailed);case AddTransactionDeleted() when deleted != null:
return deleted();case _:
  return null;

}
}

}

/// @nodoc


class AddTransactionEditing implements AddTransactionState {
  const AddTransactionEditing({required this.type, required this.amountInput, this.categoryId, this.fundId, required this.payer, required this.date, this.note = '', this.repeat, this.warrantyUntil, this.submitting = false,  List<Category> categories = const <Category>[],  List<Fund> funds = const <Fund>[], this.partnerName, this.fundBalance, this.errorCode,  List<Attachment> receipts = const <Attachment>[], this.budgetPreview, this.scanning = false, this.scanFill}): _categories = categories,_funds = funds,_receipts = receipts;
  

 final  AddTransactionType type;
 final  String amountInput;
 final  String? categoryId;
 final  String? fundId;
 final  Payer payer;
 final  DateTime date;
@JsonKey() final  String note;
 final  Frequency? repeat;
 final  DateTime? warrantyUntil;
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
 final  int? fundBalance;
 final  String? errorCode;
 final  List<Attachment> _receipts;
@JsonKey() List<Attachment> get receipts {
  if (_receipts is EqualUnmodifiableListView) return _receipts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_receipts);
}

 final  MonthlyBudgetPreview? budgetPreview;
@JsonKey() final  bool scanning;
 final  ScanFill? scanFill;

/// Create a copy of AddTransactionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddTransactionEditingCopyWith<AddTransactionEditing> get copyWith => _$AddTransactionEditingCopyWithImpl<AddTransactionEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AddTransactionEditing&&(identical(other.type, type) || other.type == type)&&(identical(other.amountInput, amountInput) || other.amountInput == amountInput)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.fundId, fundId) || other.fundId == fundId)&&(identical(other.payer, payer) || other.payer == payer)&&(identical(other.date, date) || other.date == date)&&(identical(other.note, note) || other.note == note)&&(identical(other.repeat, repeat) || other.repeat == repeat)&&(identical(other.warrantyUntil, warrantyUntil) || other.warrantyUntil == warrantyUntil)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&const DeepCollectionEquality().equals(other.categories, _categories)&&const DeepCollectionEquality().equals(other.funds, _funds)&&(identical(other.partnerName, partnerName) || other.partnerName == partnerName)&&(identical(other.fundBalance, fundBalance) || other.fundBalance == fundBalance)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&const DeepCollectionEquality().equals(other.receipts, _receipts)&&(identical(other.budgetPreview, budgetPreview) || other.budgetPreview == budgetPreview)&&(identical(other.scanning, scanning) || other.scanning == scanning)&&(identical(other.scanFill, scanFill) || other.scanFill == scanFill));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,type,amountInput,categoryId,fundId,payer,date,note,repeat,warrantyUntil,submitting,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_funds),partnerName,fundBalance,errorCode,const DeepCollectionEquality().hash(_receipts),budgetPreview,scanning,scanFill]);
}

@override
String toString() {
    return 'AddTransactionState.editing(type: $type, amountInput: $amountInput, categoryId: $categoryId, fundId: $fundId, payer: $payer, date: $date, note: $note, repeat: $repeat, warrantyUntil: $warrantyUntil, submitting: $submitting, categories: $categories, funds: $funds, partnerName: $partnerName, fundBalance: $fundBalance, errorCode: $errorCode, receipts: $receipts, budgetPreview: $budgetPreview, scanning: $scanning, scanFill: $scanFill)';
}


}

/// @nodoc
abstract mixin class $AddTransactionEditingCopyWith<$Res> implements $AddTransactionStateCopyWith<$Res> {
  factory $AddTransactionEditingCopyWith(AddTransactionEditing value, $Res Function(AddTransactionEditing) _then) = _$AddTransactionEditingCopyWithImpl;
@useResult
$Res call({
 AddTransactionType type, String amountInput, String? categoryId, String? fundId, Payer payer, DateTime date, String note, Frequency? repeat, DateTime? warrantyUntil, bool submitting, List<Category> categories, List<Fund> funds, String? partnerName, int? fundBalance, String? errorCode, List<Attachment> receipts, MonthlyBudgetPreview? budgetPreview, bool scanning, ScanFill? scanFill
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
@pragma('vm:prefer-inline') $Res call({Object? type = null,Object? amountInput = null,Object? categoryId = freezed,Object? fundId = freezed,Object? payer = null,Object? date = null,Object? note = null,Object? repeat = freezed,Object? warrantyUntil = freezed,Object? submitting = null,Object? categories = null,Object? funds = null,Object? partnerName = freezed,Object? fundBalance = freezed,Object? errorCode = freezed,Object? receipts = null,Object? budgetPreview = freezed,Object? scanning = null,Object? scanFill = freezed,}) {
  return _then(AddTransactionEditing(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AddTransactionType,amountInput: null == amountInput ? _self.amountInput : amountInput // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,fundId: freezed == fundId ? _self.fundId : fundId // ignore: cast_nullable_to_non_nullable
as String?,payer: null == payer ? _self.payer : payer // ignore: cast_nullable_to_non_nullable
as Payer,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,repeat: freezed == repeat ? _self.repeat : repeat // ignore: cast_nullable_to_non_nullable
as Frequency?,warrantyUntil: freezed == warrantyUntil ? _self.warrantyUntil : warrantyUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,funds: null == funds ? _self._funds : funds // ignore: cast_nullable_to_non_nullable
as List<Fund>,partnerName: freezed == partnerName ? _self.partnerName : partnerName // ignore: cast_nullable_to_non_nullable
as String?,fundBalance: freezed == fundBalance ? _self.fundBalance : fundBalance // ignore: cast_nullable_to_non_nullable
as int?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,receipts: null == receipts ? _self._receipts : receipts // ignore: cast_nullable_to_non_nullable
as List<Attachment>,budgetPreview: freezed == budgetPreview ? _self.budgetPreview : budgetPreview // ignore: cast_nullable_to_non_nullable
as MonthlyBudgetPreview?,scanning: null == scanning ? _self.scanning : scanning // ignore: cast_nullable_to_non_nullable
as bool,scanFill: freezed == scanFill ? _self.scanFill : scanFill // ignore: cast_nullable_to_non_nullable
as ScanFill?,
  ));
}


}

/// @nodoc


class AddTransactionSaved implements AddTransactionState {
  const AddTransactionSaved(this.transaction, {this.receiptAttachFailed = false});
  

 final  Transaction transaction;
@JsonKey() final  bool receiptAttachFailed;

/// Create a copy of AddTransactionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddTransactionSavedCopyWith<AddTransactionSaved> get copyWith => _$AddTransactionSavedCopyWithImpl<AddTransactionSaved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AddTransactionSaved&&(identical(other.transaction, transaction) || other.transaction == transaction)&&(identical(other.receiptAttachFailed, receiptAttachFailed) || other.receiptAttachFailed == receiptAttachFailed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,transaction,receiptAttachFailed);
}

@override
String toString() {
    return 'AddTransactionState.saved(transaction: $transaction, receiptAttachFailed: $receiptAttachFailed)';
}


}

/// @nodoc
abstract mixin class $AddTransactionSavedCopyWith<$Res> implements $AddTransactionStateCopyWith<$Res> {
  factory $AddTransactionSavedCopyWith(AddTransactionSaved value, $Res Function(AddTransactionSaved) _then) = _$AddTransactionSavedCopyWithImpl;
@useResult
$Res call({
 Transaction transaction, bool receiptAttachFailed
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
@pragma('vm:prefer-inline') $Res call({Object? transaction = null,Object? receiptAttachFailed = null,}) {
  return _then(AddTransactionSaved(
null == transaction ? _self.transaction : transaction // ignore: cast_nullable_to_non_nullable
as Transaction,receiptAttachFailed: null == receiptAttachFailed ? _self.receiptAttachFailed : receiptAttachFailed // ignore: cast_nullable_to_non_nullable
as bool,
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


class AddTransactionDeleted implements AddTransactionState {
  const AddTransactionDeleted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AddTransactionDeleted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AddTransactionState.deleted()';
}


}




// dart format on
