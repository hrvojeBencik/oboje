// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'finance_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FinanceState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FinanceState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FinanceState()';
}


}

/// @nodoc
class $FinanceStateCopyWith<$Res>  {
$FinanceStateCopyWith(FinanceState _, $Res Function(FinanceState) __);
}


/// Adds pattern-matching-related methods to [FinanceState].
extension FinanceStatePatterns on FinanceState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( FinanceLoading value)?  loading,TResult Function( FinanceLoaded value)?  loaded,TResult Function( FinanceError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case FinanceLoading() when loading != null:
return loading(_that);case FinanceLoaded() when loaded != null:
return loaded(_that);case FinanceError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( FinanceLoading value)  loading,required TResult Function( FinanceLoaded value)  loaded,required TResult Function( FinanceError value)  error,}){
final _that = this;
switch (_that) {
case FinanceLoading():
return loading(_that);case FinanceLoaded():
return loaded(_that);case FinanceError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( FinanceLoading value)?  loading,TResult? Function( FinanceLoaded value)?  loaded,TResult? Function( FinanceError value)?  error,}){
final _that = this;
switch (_that) {
case FinanceLoading() when loading != null:
return loading(_that);case FinanceLoaded() when loaded != null:
return loaded(_that);case FinanceError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( DateTime month,  MonthSummary summary,  RunningBalance balance,  FinanceSegment segment,  List<TransactionDayGroup> groups,  List<Category> categories,  String? categoryFilter,  Payer? payerFilter,  List<Fund> funds,  Transaction? pendingDelete,  String? myName,  String? partnerName,  DateTime today,  Set<String> receiptIds)?  loaded,TResult Function()?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FinanceLoading() when loading != null:
return loading();case FinanceLoaded() when loaded != null:
return loaded(_that.month,_that.summary,_that.balance,_that.segment,_that.groups,_that.categories,_that.categoryFilter,_that.payerFilter,_that.funds,_that.pendingDelete,_that.myName,_that.partnerName,_that.today,_that.receiptIds);case FinanceError() when error != null:
return error();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( DateTime month,  MonthSummary summary,  RunningBalance balance,  FinanceSegment segment,  List<TransactionDayGroup> groups,  List<Category> categories,  String? categoryFilter,  Payer? payerFilter,  List<Fund> funds,  Transaction? pendingDelete,  String? myName,  String? partnerName,  DateTime today,  Set<String> receiptIds)  loaded,required TResult Function()  error,}) {final _that = this;
switch (_that) {
case FinanceLoading():
return loading();case FinanceLoaded():
return loaded(_that.month,_that.summary,_that.balance,_that.segment,_that.groups,_that.categories,_that.categoryFilter,_that.payerFilter,_that.funds,_that.pendingDelete,_that.myName,_that.partnerName,_that.today,_that.receiptIds);case FinanceError():
return error();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( DateTime month,  MonthSummary summary,  RunningBalance balance,  FinanceSegment segment,  List<TransactionDayGroup> groups,  List<Category> categories,  String? categoryFilter,  Payer? payerFilter,  List<Fund> funds,  Transaction? pendingDelete,  String? myName,  String? partnerName,  DateTime today,  Set<String> receiptIds)?  loaded,TResult? Function()?  error,}) {final _that = this;
switch (_that) {
case FinanceLoading() when loading != null:
return loading();case FinanceLoaded() when loaded != null:
return loaded(_that.month,_that.summary,_that.balance,_that.segment,_that.groups,_that.categories,_that.categoryFilter,_that.payerFilter,_that.funds,_that.pendingDelete,_that.myName,_that.partnerName,_that.today,_that.receiptIds);case FinanceError() when error != null:
return error();case _:
  return null;

}
}

}

/// @nodoc


class FinanceLoading implements FinanceState {
  const FinanceLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FinanceLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FinanceState.loading()';
}


}




/// @nodoc


class FinanceLoaded implements FinanceState {
  const FinanceLoaded({required this.month, required this.summary, required this.balance, required this.segment, required  List<TransactionDayGroup> groups, required  List<Category> categories, this.categoryFilter, this.payerFilter, required  List<Fund> funds, this.pendingDelete, this.myName, this.partnerName, required this.today,  Set<String> receiptIds = const <String>{}}): _groups = groups,_categories = categories,_funds = funds,_receiptIds = receiptIds;
  

 final  DateTime month;
 final  MonthSummary summary;
 final  RunningBalance balance;
 final  FinanceSegment segment;
 final  List<TransactionDayGroup> _groups;
 List<TransactionDayGroup> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}

 final  List<Category> _categories;
 List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  String? categoryFilter;
 final  Payer? payerFilter;
 final  List<Fund> _funds;
 List<Fund> get funds {
  if (_funds is EqualUnmodifiableListView) return _funds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_funds);
}

 final  Transaction? pendingDelete;
 final  String? myName;
 final  String? partnerName;
 final  DateTime today;
 final  Set<String> _receiptIds;
@JsonKey() Set<String> get receiptIds {
  if (_receiptIds is EqualUnmodifiableSetView) return _receiptIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_receiptIds);
}


/// Create a copy of FinanceState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FinanceLoadedCopyWith<FinanceLoaded> get copyWith => _$FinanceLoadedCopyWithImpl<FinanceLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FinanceLoaded&&(identical(other.month, month) || other.month == month)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.segment, segment) || other.segment == segment)&&const DeepCollectionEquality().equals(other.groups, _groups)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.categoryFilter, categoryFilter) || other.categoryFilter == categoryFilter)&&(identical(other.payerFilter, payerFilter) || other.payerFilter == payerFilter)&&const DeepCollectionEquality().equals(other.funds, _funds)&&(identical(other.pendingDelete, pendingDelete) || other.pendingDelete == pendingDelete)&&(identical(other.myName, myName) || other.myName == myName)&&(identical(other.partnerName, partnerName) || other.partnerName == partnerName)&&(identical(other.today, today) || other.today == today)&&const DeepCollectionEquality().equals(other.receiptIds, _receiptIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,summary,balance,segment,const DeepCollectionEquality().hash(_groups),const DeepCollectionEquality().hash(_categories),categoryFilter,payerFilter,const DeepCollectionEquality().hash(_funds),pendingDelete,myName,partnerName,today,const DeepCollectionEquality().hash(_receiptIds));
}

@override
String toString() {
    return 'FinanceState.loaded(month: $month, summary: $summary, balance: $balance, segment: $segment, groups: $groups, categories: $categories, categoryFilter: $categoryFilter, payerFilter: $payerFilter, funds: $funds, pendingDelete: $pendingDelete, myName: $myName, partnerName: $partnerName, today: $today, receiptIds: $receiptIds)';
}


}

/// @nodoc
abstract mixin class $FinanceLoadedCopyWith<$Res> implements $FinanceStateCopyWith<$Res> {
  factory $FinanceLoadedCopyWith(FinanceLoaded value, $Res Function(FinanceLoaded) _then) = _$FinanceLoadedCopyWithImpl;
@useResult
$Res call({
 DateTime month, MonthSummary summary, RunningBalance balance, FinanceSegment segment, List<TransactionDayGroup> groups, List<Category> categories, String? categoryFilter, Payer? payerFilter, List<Fund> funds, Transaction? pendingDelete, String? myName, String? partnerName, DateTime today, Set<String> receiptIds
});


$MonthSummaryCopyWith<$Res> get summary;$TransactionCopyWith<$Res>? get pendingDelete;

}
/// @nodoc
class _$FinanceLoadedCopyWithImpl<$Res>
    implements $FinanceLoadedCopyWith<$Res> {
  _$FinanceLoadedCopyWithImpl(this._self, this._then);

  final FinanceLoaded _self;
  final $Res Function(FinanceLoaded) _then;

/// Create a copy of FinanceState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? month = null,Object? summary = null,Object? balance = null,Object? segment = null,Object? groups = null,Object? categories = null,Object? categoryFilter = freezed,Object? payerFilter = freezed,Object? funds = null,Object? pendingDelete = freezed,Object? myName = freezed,Object? partnerName = freezed,Object? today = null,Object? receiptIds = null,}) {
  return _then(FinanceLoaded(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as DateTime,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as MonthSummary,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as RunningBalance,segment: null == segment ? _self.segment : segment // ignore: cast_nullable_to_non_nullable
as FinanceSegment,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<TransactionDayGroup>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,categoryFilter: freezed == categoryFilter ? _self.categoryFilter : categoryFilter // ignore: cast_nullable_to_non_nullable
as String?,payerFilter: freezed == payerFilter ? _self.payerFilter : payerFilter // ignore: cast_nullable_to_non_nullable
as Payer?,funds: null == funds ? _self._funds : funds // ignore: cast_nullable_to_non_nullable
as List<Fund>,pendingDelete: freezed == pendingDelete ? _self.pendingDelete : pendingDelete // ignore: cast_nullable_to_non_nullable
as Transaction?,myName: freezed == myName ? _self.myName : myName // ignore: cast_nullable_to_non_nullable
as String?,partnerName: freezed == partnerName ? _self.partnerName : partnerName // ignore: cast_nullable_to_non_nullable
as String?,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,receiptIds: null == receiptIds ? _self._receiptIds : receiptIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

/// Create a copy of FinanceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthSummaryCopyWith<$Res> get summary {
  
  return $MonthSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of FinanceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransactionCopyWith<$Res>? get pendingDelete {
    if (_self.pendingDelete == null) {
    return null;
  }

  return $TransactionCopyWith<$Res>(_self.pendingDelete!, (value) {
    return _then(_self.copyWith(pendingDelete: value));
  });
}
}

/// @nodoc


class FinanceError implements FinanceState {
  const FinanceError();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FinanceError);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FinanceState.error()';
}


}




// dart format on
