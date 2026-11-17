// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item_suggestions_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ItemSuggestionsState {

 List<String> get suggestions; String get query;
/// Create a copy of ItemSuggestionsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemSuggestionsStateCopyWith<ItemSuggestionsState> get copyWith => _$ItemSuggestionsStateCopyWithImpl<ItemSuggestionsState>(this as ItemSuggestionsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ItemSuggestionsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemSuggestionsState&&const DeepCollectionEquality().equals(other.suggestions, _this.suggestions)&&(identical(other.query, _this.query) || other.query == _this.query));
}


@override
int get hashCode {
  final _this = this as ItemSuggestionsState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.suggestions),_this.query);
}

@override
String toString() {
  final _this = this as ItemSuggestionsState;
  return 'ItemSuggestionsState(suggestions: ${_this.suggestions}, query: ${_this.query})';
}


}

/// @nodoc
abstract mixin class $ItemSuggestionsStateCopyWith<$Res>  {
  factory $ItemSuggestionsStateCopyWith(ItemSuggestionsState value, $Res Function(ItemSuggestionsState) _then) = _$ItemSuggestionsStateCopyWithImpl;
@useResult
$Res call({
 List<String> suggestions, String query
});




}
/// @nodoc
class _$ItemSuggestionsStateCopyWithImpl<$Res>
    implements $ItemSuggestionsStateCopyWith<$Res> {
  _$ItemSuggestionsStateCopyWithImpl(this._self, this._then);

  final ItemSuggestionsState _self;
  final $Res Function(ItemSuggestionsState) _then;

/// Create a copy of ItemSuggestionsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? suggestions = null,Object? query = null,}) {
  return _then(ItemSuggestionsState(
suggestions: null == suggestions ? _self.suggestions : suggestions // ignore: cast_nullable_to_non_nullable
as List<String>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ItemSuggestionsState].
extension ItemSuggestionsStatePatterns on ItemSuggestionsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemSuggestionsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemSuggestionsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemSuggestionsState value)  $default,){
final _that = this;
switch (_that) {
case _ItemSuggestionsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemSuggestionsState value)?  $default,){
final _that = this;
switch (_that) {
case _ItemSuggestionsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> suggestions,  String query)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemSuggestionsState() when $default != null:
return $default(_that.suggestions,_that.query);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> suggestions,  String query)  $default,) {final _that = this;
switch (_that) {
case _ItemSuggestionsState():
return $default(_that.suggestions,_that.query);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> suggestions,  String query)?  $default,) {final _that = this;
switch (_that) {
case _ItemSuggestionsState() when $default != null:
return $default(_that.suggestions,_that.query);case _:
  return null;

}
}

}

/// @nodoc


class _ItemSuggestionsState implements ItemSuggestionsState {
  const _ItemSuggestionsState({ List<String> suggestions = const <String>[], this.query = ''}): _suggestions = suggestions;
  

 final  List<String> _suggestions;
@override@JsonKey() List<String> get suggestions {
  if (_suggestions is EqualUnmodifiableListView) return _suggestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestions);
}

@override@JsonKey() final  String query;

/// Create a copy of ItemSuggestionsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemSuggestionsStateCopyWith<_ItemSuggestionsState> get copyWith => __$ItemSuggestionsStateCopyWithImpl<_ItemSuggestionsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemSuggestionsState&&const DeepCollectionEquality().equals(other.suggestions, _suggestions)&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_suggestions),query);
}

@override
String toString() {
    return 'ItemSuggestionsState(suggestions: $suggestions, query: $query)';
}


}

/// @nodoc
abstract mixin class _$ItemSuggestionsStateCopyWith<$Res> implements $ItemSuggestionsStateCopyWith<$Res> {
  factory _$ItemSuggestionsStateCopyWith(_ItemSuggestionsState value, $Res Function(_ItemSuggestionsState) _then) = __$ItemSuggestionsStateCopyWithImpl;
@override @useResult
$Res call({
 List<String> suggestions, String query
});




}
/// @nodoc
class __$ItemSuggestionsStateCopyWithImpl<$Res>
    implements _$ItemSuggestionsStateCopyWith<$Res> {
  __$ItemSuggestionsStateCopyWithImpl(this._self, this._then);

  final _ItemSuggestionsState _self;
  final $Res Function(_ItemSuggestionsState) _then;

/// Create a copy of ItemSuggestionsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? suggestions = null,Object? query = null,}) {
  return _then(_ItemSuggestionsState(
suggestions: null == suggestions ? _self._suggestions : suggestions // ignore: cast_nullable_to_non_nullable
as List<String>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
