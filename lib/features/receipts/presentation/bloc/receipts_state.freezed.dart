// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'receipts_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReceiptsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReceiptsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReceiptsState()';
}


}

/// @nodoc
class $ReceiptsStateCopyWith<$Res>  {
$ReceiptsStateCopyWith(ReceiptsState _, $Res Function(ReceiptsState) __);
}


/// Adds pattern-matching-related methods to [ReceiptsState].
extension ReceiptsStatePatterns on ReceiptsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ReceiptsLoading value)?  loading,TResult Function( ReceiptsLoaded value)?  loaded,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ReceiptsLoading() when loading != null:
return loading(_that);case ReceiptsLoaded() when loaded != null:
return loaded(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ReceiptsLoading value)  loading,required TResult Function( ReceiptsLoaded value)  loaded,}){
final _that = this;
switch (_that) {
case ReceiptsLoading():
return loading(_that);case ReceiptsLoaded():
return loaded(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ReceiptsLoading value)?  loading,TResult? Function( ReceiptsLoaded value)?  loaded,}){
final _that = this;
switch (_that) {
case ReceiptsLoading() when loading != null:
return loading(_that);case ReceiptsLoaded() when loaded != null:
return loaded(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<ReceiptEntry> allPhotos,  List<ReceiptMonthGroup> groups,  List<Category> categories,  List<DateTime> months,  List<WarrantyEntry> allWarranties,  List<WarrantyEntry> expiringSoon,  List<WarrantyEntry> activeWarranties,  List<WarrantyEntry> expiredWarranties,  DateTime today,  String? selectedCategoryId,  DateTime? selectedMonth,  String query)?  loaded,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReceiptsLoading() when loading != null:
return loading();case ReceiptsLoaded() when loaded != null:
return loaded(_that.allPhotos,_that.groups,_that.categories,_that.months,_that.allWarranties,_that.expiringSoon,_that.activeWarranties,_that.expiredWarranties,_that.today,_that.selectedCategoryId,_that.selectedMonth,_that.query);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<ReceiptEntry> allPhotos,  List<ReceiptMonthGroup> groups,  List<Category> categories,  List<DateTime> months,  List<WarrantyEntry> allWarranties,  List<WarrantyEntry> expiringSoon,  List<WarrantyEntry> activeWarranties,  List<WarrantyEntry> expiredWarranties,  DateTime today,  String? selectedCategoryId,  DateTime? selectedMonth,  String query)  loaded,}) {final _that = this;
switch (_that) {
case ReceiptsLoading():
return loading();case ReceiptsLoaded():
return loaded(_that.allPhotos,_that.groups,_that.categories,_that.months,_that.allWarranties,_that.expiringSoon,_that.activeWarranties,_that.expiredWarranties,_that.today,_that.selectedCategoryId,_that.selectedMonth,_that.query);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<ReceiptEntry> allPhotos,  List<ReceiptMonthGroup> groups,  List<Category> categories,  List<DateTime> months,  List<WarrantyEntry> allWarranties,  List<WarrantyEntry> expiringSoon,  List<WarrantyEntry> activeWarranties,  List<WarrantyEntry> expiredWarranties,  DateTime today,  String? selectedCategoryId,  DateTime? selectedMonth,  String query)?  loaded,}) {final _that = this;
switch (_that) {
case ReceiptsLoading() when loading != null:
return loading();case ReceiptsLoaded() when loaded != null:
return loaded(_that.allPhotos,_that.groups,_that.categories,_that.months,_that.allWarranties,_that.expiringSoon,_that.activeWarranties,_that.expiredWarranties,_that.today,_that.selectedCategoryId,_that.selectedMonth,_that.query);case _:
  return null;

}
}

}

/// @nodoc


class ReceiptsLoading implements ReceiptsState {
  const ReceiptsLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReceiptsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReceiptsState.loading()';
}


}




/// @nodoc


class ReceiptsLoaded implements ReceiptsState {
  const ReceiptsLoaded({required  List<ReceiptEntry> allPhotos, required  List<ReceiptMonthGroup> groups, required  List<Category> categories, required  List<DateTime> months, required  List<WarrantyEntry> allWarranties, required  List<WarrantyEntry> expiringSoon, required  List<WarrantyEntry> activeWarranties, required  List<WarrantyEntry> expiredWarranties, required this.today, this.selectedCategoryId, this.selectedMonth, this.query = ''}): _allPhotos = allPhotos,_groups = groups,_categories = categories,_months = months,_allWarranties = allWarranties,_expiringSoon = expiringSoon,_activeWarranties = activeWarranties,_expiredWarranties = expiredWarranties;
  

 final  List<ReceiptEntry> _allPhotos;
 List<ReceiptEntry> get allPhotos {
  if (_allPhotos is EqualUnmodifiableListView) return _allPhotos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_allPhotos);
}

 final  List<ReceiptMonthGroup> _groups;
 List<ReceiptMonthGroup> get groups {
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

 final  List<DateTime> _months;
 List<DateTime> get months {
  if (_months is EqualUnmodifiableListView) return _months;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_months);
}

 final  List<WarrantyEntry> _allWarranties;
 List<WarrantyEntry> get allWarranties {
  if (_allWarranties is EqualUnmodifiableListView) return _allWarranties;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_allWarranties);
}

 final  List<WarrantyEntry> _expiringSoon;
 List<WarrantyEntry> get expiringSoon {
  if (_expiringSoon is EqualUnmodifiableListView) return _expiringSoon;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_expiringSoon);
}

 final  List<WarrantyEntry> _activeWarranties;
 List<WarrantyEntry> get activeWarranties {
  if (_activeWarranties is EqualUnmodifiableListView) return _activeWarranties;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activeWarranties);
}

 final  List<WarrantyEntry> _expiredWarranties;
 List<WarrantyEntry> get expiredWarranties {
  if (_expiredWarranties is EqualUnmodifiableListView) return _expiredWarranties;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_expiredWarranties);
}

 final  DateTime today;
 final  String? selectedCategoryId;
 final  DateTime? selectedMonth;
@JsonKey() final  String query;

/// Create a copy of ReceiptsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReceiptsLoadedCopyWith<ReceiptsLoaded> get copyWith => _$ReceiptsLoadedCopyWithImpl<ReceiptsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReceiptsLoaded&&const DeepCollectionEquality().equals(other.allPhotos, _allPhotos)&&const DeepCollectionEquality().equals(other.groups, _groups)&&const DeepCollectionEquality().equals(other.categories, _categories)&&const DeepCollectionEquality().equals(other.months, _months)&&const DeepCollectionEquality().equals(other.allWarranties, _allWarranties)&&const DeepCollectionEquality().equals(other.expiringSoon, _expiringSoon)&&const DeepCollectionEquality().equals(other.activeWarranties, _activeWarranties)&&const DeepCollectionEquality().equals(other.expiredWarranties, _expiredWarranties)&&(identical(other.today, today) || other.today == today)&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&(identical(other.selectedMonth, selectedMonth) || other.selectedMonth == selectedMonth)&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_allPhotos),const DeepCollectionEquality().hash(_groups),const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_months),const DeepCollectionEquality().hash(_allWarranties),const DeepCollectionEquality().hash(_expiringSoon),const DeepCollectionEquality().hash(_activeWarranties),const DeepCollectionEquality().hash(_expiredWarranties),today,selectedCategoryId,selectedMonth,query);
}

@override
String toString() {
    return 'ReceiptsState.loaded(allPhotos: $allPhotos, groups: $groups, categories: $categories, months: $months, allWarranties: $allWarranties, expiringSoon: $expiringSoon, activeWarranties: $activeWarranties, expiredWarranties: $expiredWarranties, today: $today, selectedCategoryId: $selectedCategoryId, selectedMonth: $selectedMonth, query: $query)';
}


}

/// @nodoc
abstract mixin class $ReceiptsLoadedCopyWith<$Res> implements $ReceiptsStateCopyWith<$Res> {
  factory $ReceiptsLoadedCopyWith(ReceiptsLoaded value, $Res Function(ReceiptsLoaded) _then) = _$ReceiptsLoadedCopyWithImpl;
@useResult
$Res call({
 List<ReceiptEntry> allPhotos, List<ReceiptMonthGroup> groups, List<Category> categories, List<DateTime> months, List<WarrantyEntry> allWarranties, List<WarrantyEntry> expiringSoon, List<WarrantyEntry> activeWarranties, List<WarrantyEntry> expiredWarranties, DateTime today, String? selectedCategoryId, DateTime? selectedMonth, String query
});




}
/// @nodoc
class _$ReceiptsLoadedCopyWithImpl<$Res>
    implements $ReceiptsLoadedCopyWith<$Res> {
  _$ReceiptsLoadedCopyWithImpl(this._self, this._then);

  final ReceiptsLoaded _self;
  final $Res Function(ReceiptsLoaded) _then;

/// Create a copy of ReceiptsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? allPhotos = null,Object? groups = null,Object? categories = null,Object? months = null,Object? allWarranties = null,Object? expiringSoon = null,Object? activeWarranties = null,Object? expiredWarranties = null,Object? today = null,Object? selectedCategoryId = freezed,Object? selectedMonth = freezed,Object? query = null,}) {
  return _then(ReceiptsLoaded(
allPhotos: null == allPhotos ? _self._allPhotos : allPhotos // ignore: cast_nullable_to_non_nullable
as List<ReceiptEntry>,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<ReceiptMonthGroup>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,months: null == months ? _self._months : months // ignore: cast_nullable_to_non_nullable
as List<DateTime>,allWarranties: null == allWarranties ? _self._allWarranties : allWarranties // ignore: cast_nullable_to_non_nullable
as List<WarrantyEntry>,expiringSoon: null == expiringSoon ? _self._expiringSoon : expiringSoon // ignore: cast_nullable_to_non_nullable
as List<WarrantyEntry>,activeWarranties: null == activeWarranties ? _self._activeWarranties : activeWarranties // ignore: cast_nullable_to_non_nullable
as List<WarrantyEntry>,expiredWarranties: null == expiredWarranties ? _self._expiredWarranties : expiredWarranties // ignore: cast_nullable_to_non_nullable
as List<WarrantyEntry>,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as String?,selectedMonth: freezed == selectedMonth ? _self.selectedMonth : selectedMonth // ignore: cast_nullable_to_non_nullable
as DateTime?,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
