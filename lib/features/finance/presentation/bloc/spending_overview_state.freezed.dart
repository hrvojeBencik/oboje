// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'spending_overview_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SpendingOverviewState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SpendingOverviewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SpendingOverviewState()';
}


}

/// @nodoc
class $SpendingOverviewStateCopyWith<$Res>  {
$SpendingOverviewStateCopyWith(SpendingOverviewState _, $Res Function(SpendingOverviewState) __);
}


/// Adds pattern-matching-related methods to [SpendingOverviewState].
extension SpendingOverviewStatePatterns on SpendingOverviewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SpendingOverviewLoading value)?  loading,TResult Function( SpendingOverviewLoaded value)?  loaded,TResult Function( SpendingOverviewError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SpendingOverviewLoading() when loading != null:
return loading(_that);case SpendingOverviewLoaded() when loaded != null:
return loaded(_that);case SpendingOverviewError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SpendingOverviewLoading value)  loading,required TResult Function( SpendingOverviewLoaded value)  loaded,required TResult Function( SpendingOverviewError value)  error,}){
final _that = this;
switch (_that) {
case SpendingOverviewLoading():
return loading(_that);case SpendingOverviewLoaded():
return loaded(_that);case SpendingOverviewError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SpendingOverviewLoading value)?  loading,TResult? Function( SpendingOverviewLoaded value)?  loaded,TResult? Function( SpendingOverviewError value)?  error,}){
final _that = this;
switch (_that) {
case SpendingOverviewLoading() when loading != null:
return loading(_that);case SpendingOverviewLoaded() when loaded != null:
return loaded(_that);case SpendingOverviewError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( DateTime month,  bool canGoNext,  SpendingOverview overview,  SpendComparison comparison,  Map<String, Category> categoriesById,  int myPaid,  int partnerPaid,  int sharedPaid,  String? myName,  String? partnerName,  String? selectedCategoryId,  DateTime today)?  loaded,TResult Function()?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SpendingOverviewLoading() when loading != null:
return loading();case SpendingOverviewLoaded() when loaded != null:
return loaded(_that.month,_that.canGoNext,_that.overview,_that.comparison,_that.categoriesById,_that.myPaid,_that.partnerPaid,_that.sharedPaid,_that.myName,_that.partnerName,_that.selectedCategoryId,_that.today);case SpendingOverviewError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( DateTime month,  bool canGoNext,  SpendingOverview overview,  SpendComparison comparison,  Map<String, Category> categoriesById,  int myPaid,  int partnerPaid,  int sharedPaid,  String? myName,  String? partnerName,  String? selectedCategoryId,  DateTime today)  loaded,required TResult Function()  error,}) {final _that = this;
switch (_that) {
case SpendingOverviewLoading():
return loading();case SpendingOverviewLoaded():
return loaded(_that.month,_that.canGoNext,_that.overview,_that.comparison,_that.categoriesById,_that.myPaid,_that.partnerPaid,_that.sharedPaid,_that.myName,_that.partnerName,_that.selectedCategoryId,_that.today);case SpendingOverviewError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( DateTime month,  bool canGoNext,  SpendingOverview overview,  SpendComparison comparison,  Map<String, Category> categoriesById,  int myPaid,  int partnerPaid,  int sharedPaid,  String? myName,  String? partnerName,  String? selectedCategoryId,  DateTime today)?  loaded,TResult? Function()?  error,}) {final _that = this;
switch (_that) {
case SpendingOverviewLoading() when loading != null:
return loading();case SpendingOverviewLoaded() when loaded != null:
return loaded(_that.month,_that.canGoNext,_that.overview,_that.comparison,_that.categoriesById,_that.myPaid,_that.partnerPaid,_that.sharedPaid,_that.myName,_that.partnerName,_that.selectedCategoryId,_that.today);case SpendingOverviewError() when error != null:
return error();case _:
  return null;

}
}

}

/// @nodoc


class SpendingOverviewLoading implements SpendingOverviewState {
  const SpendingOverviewLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SpendingOverviewLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SpendingOverviewState.loading()';
}


}




/// @nodoc


class SpendingOverviewLoaded implements SpendingOverviewState {
  const SpendingOverviewLoaded({required this.month, required this.canGoNext, required this.overview, required this.comparison, required  Map<String, Category> categoriesById, required this.myPaid, required this.partnerPaid, required this.sharedPaid, this.myName, this.partnerName, this.selectedCategoryId, required this.today}): _categoriesById = categoriesById;
  

 final  DateTime month;
 final  bool canGoNext;
 final  SpendingOverview overview;
 final  SpendComparison comparison;
 final  Map<String, Category> _categoriesById;
 Map<String, Category> get categoriesById {
  if (_categoriesById is EqualUnmodifiableMapView) return _categoriesById;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_categoriesById);
}

 final  int myPaid;
 final  int partnerPaid;
 final  int sharedPaid;
 final  String? myName;
 final  String? partnerName;
 final  String? selectedCategoryId;
 final  DateTime today;

/// Create a copy of SpendingOverviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpendingOverviewLoadedCopyWith<SpendingOverviewLoaded> get copyWith => _$SpendingOverviewLoadedCopyWithImpl<SpendingOverviewLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SpendingOverviewLoaded&&(identical(other.month, month) || other.month == month)&&(identical(other.canGoNext, canGoNext) || other.canGoNext == canGoNext)&&(identical(other.overview, overview) || other.overview == overview)&&(identical(other.comparison, comparison) || other.comparison == comparison)&&const DeepCollectionEquality().equals(other.categoriesById, _categoriesById)&&(identical(other.myPaid, myPaid) || other.myPaid == myPaid)&&(identical(other.partnerPaid, partnerPaid) || other.partnerPaid == partnerPaid)&&(identical(other.sharedPaid, sharedPaid) || other.sharedPaid == sharedPaid)&&(identical(other.myName, myName) || other.myName == myName)&&(identical(other.partnerName, partnerName) || other.partnerName == partnerName)&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&(identical(other.today, today) || other.today == today));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,canGoNext,overview,comparison,const DeepCollectionEquality().hash(_categoriesById),myPaid,partnerPaid,sharedPaid,myName,partnerName,selectedCategoryId,today);
}

@override
String toString() {
    return 'SpendingOverviewState.loaded(month: $month, canGoNext: $canGoNext, overview: $overview, comparison: $comparison, categoriesById: $categoriesById, myPaid: $myPaid, partnerPaid: $partnerPaid, sharedPaid: $sharedPaid, myName: $myName, partnerName: $partnerName, selectedCategoryId: $selectedCategoryId, today: $today)';
}


}

/// @nodoc
abstract mixin class $SpendingOverviewLoadedCopyWith<$Res> implements $SpendingOverviewStateCopyWith<$Res> {
  factory $SpendingOverviewLoadedCopyWith(SpendingOverviewLoaded value, $Res Function(SpendingOverviewLoaded) _then) = _$SpendingOverviewLoadedCopyWithImpl;
@useResult
$Res call({
 DateTime month, bool canGoNext, SpendingOverview overview, SpendComparison comparison, Map<String, Category> categoriesById, int myPaid, int partnerPaid, int sharedPaid, String? myName, String? partnerName, String? selectedCategoryId, DateTime today
});




}
/// @nodoc
class _$SpendingOverviewLoadedCopyWithImpl<$Res>
    implements $SpendingOverviewLoadedCopyWith<$Res> {
  _$SpendingOverviewLoadedCopyWithImpl(this._self, this._then);

  final SpendingOverviewLoaded _self;
  final $Res Function(SpendingOverviewLoaded) _then;

/// Create a copy of SpendingOverviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? month = null,Object? canGoNext = null,Object? overview = null,Object? comparison = null,Object? categoriesById = null,Object? myPaid = null,Object? partnerPaid = null,Object? sharedPaid = null,Object? myName = freezed,Object? partnerName = freezed,Object? selectedCategoryId = freezed,Object? today = null,}) {
  return _then(SpendingOverviewLoaded(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as DateTime,canGoNext: null == canGoNext ? _self.canGoNext : canGoNext // ignore: cast_nullable_to_non_nullable
as bool,overview: null == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as SpendingOverview,comparison: null == comparison ? _self.comparison : comparison // ignore: cast_nullable_to_non_nullable
as SpendComparison,categoriesById: null == categoriesById ? _self._categoriesById : categoriesById // ignore: cast_nullable_to_non_nullable
as Map<String, Category>,myPaid: null == myPaid ? _self.myPaid : myPaid // ignore: cast_nullable_to_non_nullable
as int,partnerPaid: null == partnerPaid ? _self.partnerPaid : partnerPaid // ignore: cast_nullable_to_non_nullable
as int,sharedPaid: null == sharedPaid ? _self.sharedPaid : sharedPaid // ignore: cast_nullable_to_non_nullable
as int,myName: freezed == myName ? _self.myName : myName // ignore: cast_nullable_to_non_nullable
as String?,partnerName: freezed == partnerName ? _self.partnerName : partnerName // ignore: cast_nullable_to_non_nullable
as String?,selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as String?,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class SpendingOverviewError implements SpendingOverviewState {
  const SpendingOverviewError();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SpendingOverviewError);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SpendingOverviewState.error()';
}


}




// dart format on
