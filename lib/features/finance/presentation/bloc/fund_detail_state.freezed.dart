// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fund_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FundDetailState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FundDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FundDetailState()';
}


}

/// @nodoc
class $FundDetailStateCopyWith<$Res>  {
$FundDetailStateCopyWith(FundDetailState _, $Res Function(FundDetailState) __);
}


/// Adds pattern-matching-related methods to [FundDetailState].
extension FundDetailStatePatterns on FundDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( FundDetailLoading value)?  loading,TResult Function( FundDetailLoaded value)?  loaded,TResult Function( FundDetailMissing value)?  missing,required TResult orElse(),}){
final _that = this;
switch (_that) {
case FundDetailLoading() when loading != null:
return loading(_that);case FundDetailLoaded() when loaded != null:
return loaded(_that);case FundDetailMissing() when missing != null:
return missing(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( FundDetailLoading value)  loading,required TResult Function( FundDetailLoaded value)  loaded,required TResult Function( FundDetailMissing value)  missing,}){
final _that = this;
switch (_that) {
case FundDetailLoading():
return loading(_that);case FundDetailLoaded():
return loaded(_that);case FundDetailMissing():
return missing(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( FundDetailLoading value)?  loading,TResult? Function( FundDetailLoaded value)?  loaded,TResult? Function( FundDetailMissing value)?  missing,}){
final _that = this;
switch (_that) {
case FundDetailLoading() when loading != null:
return loading(_that);case FundDetailLoaded() when loaded != null:
return loaded(_that);case FundDetailMissing() when missing != null:
return missing(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( Fund fund,  List<Transaction> history,  String? myName,  String? partnerName)?  loaded,TResult Function()?  missing,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FundDetailLoading() when loading != null:
return loading();case FundDetailLoaded() when loaded != null:
return loaded(_that.fund,_that.history,_that.myName,_that.partnerName);case FundDetailMissing() when missing != null:
return missing();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( Fund fund,  List<Transaction> history,  String? myName,  String? partnerName)  loaded,required TResult Function()  missing,}) {final _that = this;
switch (_that) {
case FundDetailLoading():
return loading();case FundDetailLoaded():
return loaded(_that.fund,_that.history,_that.myName,_that.partnerName);case FundDetailMissing():
return missing();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( Fund fund,  List<Transaction> history,  String? myName,  String? partnerName)?  loaded,TResult? Function()?  missing,}) {final _that = this;
switch (_that) {
case FundDetailLoading() when loading != null:
return loading();case FundDetailLoaded() when loaded != null:
return loaded(_that.fund,_that.history,_that.myName,_that.partnerName);case FundDetailMissing() when missing != null:
return missing();case _:
  return null;

}
}

}

/// @nodoc


class FundDetailLoading implements FundDetailState {
  const FundDetailLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FundDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FundDetailState.loading()';
}


}




/// @nodoc


class FundDetailLoaded implements FundDetailState {
  const FundDetailLoaded(this.fund,  List<Transaction> history, {this.myName, this.partnerName}): _history = history;
  

 final  Fund fund;
 final  List<Transaction> _history;
 List<Transaction> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}

 final  String? myName;
 final  String? partnerName;

/// Create a copy of FundDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FundDetailLoadedCopyWith<FundDetailLoaded> get copyWith => _$FundDetailLoadedCopyWithImpl<FundDetailLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FundDetailLoaded&&(identical(other.fund, fund) || other.fund == fund)&&const DeepCollectionEquality().equals(other.history, _history)&&(identical(other.myName, myName) || other.myName == myName)&&(identical(other.partnerName, partnerName) || other.partnerName == partnerName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,fund,const DeepCollectionEquality().hash(_history),myName,partnerName);
}

@override
String toString() {
    return 'FundDetailState.loaded(fund: $fund, history: $history, myName: $myName, partnerName: $partnerName)';
}


}

/// @nodoc
abstract mixin class $FundDetailLoadedCopyWith<$Res> implements $FundDetailStateCopyWith<$Res> {
  factory $FundDetailLoadedCopyWith(FundDetailLoaded value, $Res Function(FundDetailLoaded) _then) = _$FundDetailLoadedCopyWithImpl;
@useResult
$Res call({
 Fund fund, List<Transaction> history, String? myName, String? partnerName
});


$FundCopyWith<$Res> get fund;

}
/// @nodoc
class _$FundDetailLoadedCopyWithImpl<$Res>
    implements $FundDetailLoadedCopyWith<$Res> {
  _$FundDetailLoadedCopyWithImpl(this._self, this._then);

  final FundDetailLoaded _self;
  final $Res Function(FundDetailLoaded) _then;

/// Create a copy of FundDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? fund = null,Object? history = null,Object? myName = freezed,Object? partnerName = freezed,}) {
  return _then(FundDetailLoaded(
null == fund ? _self.fund : fund // ignore: cast_nullable_to_non_nullable
as Fund,null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<Transaction>,myName: freezed == myName ? _self.myName : myName // ignore: cast_nullable_to_non_nullable
as String?,partnerName: freezed == partnerName ? _self.partnerName : partnerName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of FundDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FundCopyWith<$Res> get fund {
  
  return $FundCopyWith<$Res>(_self.fund, (value) {
    return _then(_self.copyWith(fund: value));
  });
}
}

/// @nodoc


class FundDetailMissing implements FundDetailState {
  const FundDetailMissing();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FundDetailMissing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FundDetailState.missing()';
}


}




// dart format on
