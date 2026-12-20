// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scan_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScannedListItem {

 int get id; String get text; bool get selected;
/// Create a copy of ScannedListItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScannedListItemCopyWith<ScannedListItem> get copyWith => _$ScannedListItemCopyWithImpl<ScannedListItem>(this as ScannedListItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScannedListItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScannedListItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.selected, _this.selected) || other.selected == _this.selected));
}


@override
int get hashCode {
  final _this = this as ScannedListItem;
  return Object.hash(runtimeType,_this.id,_this.text,_this.selected);
}

@override
String toString() {
  final _this = this as ScannedListItem;
  return 'ScannedListItem(id: ${_this.id}, text: ${_this.text}, selected: ${_this.selected})';
}


}

/// @nodoc
abstract mixin class $ScannedListItemCopyWith<$Res>  {
  factory $ScannedListItemCopyWith(ScannedListItem value, $Res Function(ScannedListItem) _then) = _$ScannedListItemCopyWithImpl;
@useResult
$Res call({
 int id, String text, bool selected
});




}
/// @nodoc
class _$ScannedListItemCopyWithImpl<$Res>
    implements $ScannedListItemCopyWith<$Res> {
  _$ScannedListItemCopyWithImpl(this._self, this._then);

  final ScannedListItem _self;
  final $Res Function(ScannedListItem) _then;

/// Create a copy of ScannedListItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? text = null,Object? selected = null,}) {
  return _then(ScannedListItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ScannedListItem].
extension ScannedListItemPatterns on ScannedListItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScannedListItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScannedListItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScannedListItem value)  $default,){
final _that = this;
switch (_that) {
case _ScannedListItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScannedListItem value)?  $default,){
final _that = this;
switch (_that) {
case _ScannedListItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String text,  bool selected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScannedListItem() when $default != null:
return $default(_that.id,_that.text,_that.selected);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String text,  bool selected)  $default,) {final _that = this;
switch (_that) {
case _ScannedListItem():
return $default(_that.id,_that.text,_that.selected);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String text,  bool selected)?  $default,) {final _that = this;
switch (_that) {
case _ScannedListItem() when $default != null:
return $default(_that.id,_that.text,_that.selected);case _:
  return null;

}
}

}

/// @nodoc


class _ScannedListItem implements ScannedListItem {
  const _ScannedListItem({required this.id, required this.text, this.selected = true});
  

@override final  int id;
@override final  String text;
@override@JsonKey() final  bool selected;

/// Create a copy of ScannedListItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScannedListItemCopyWith<_ScannedListItem> get copyWith => __$ScannedListItemCopyWithImpl<_ScannedListItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScannedListItem&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text)&&(identical(other.selected, selected) || other.selected == selected));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,text,selected);
}

@override
String toString() {
    return 'ScannedListItem(id: $id, text: $text, selected: $selected)';
}


}

/// @nodoc
abstract mixin class _$ScannedListItemCopyWith<$Res> implements $ScannedListItemCopyWith<$Res> {
  factory _$ScannedListItemCopyWith(_ScannedListItem value, $Res Function(_ScannedListItem) _then) = __$ScannedListItemCopyWithImpl;
@override @useResult
$Res call({
 int id, String text, bool selected
});




}
/// @nodoc
class __$ScannedListItemCopyWithImpl<$Res>
    implements _$ScannedListItemCopyWith<$Res> {
  __$ScannedListItemCopyWithImpl(this._self, this._then);

  final _ScannedListItem _self;
  final $Res Function(_ScannedListItem) _then;

/// Create a copy of ScannedListItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? text = null,Object? selected = null,}) {
  return _then(_ScannedListItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ScanListState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanListState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ScanListState()';
}


}

/// @nodoc
class $ScanListStateCopyWith<$Res>  {
$ScanListStateCopyWith(ScanListState _, $Res Function(ScanListState) __);
}


/// Adds pattern-matching-related methods to [ScanListState].
extension ScanListStatePatterns on ScanListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ScanListReading value)?  reading,TResult Function( ScanListEmpty value)?  empty,TResult Function( ScanListReview value)?  review,TResult Function( ScanListAdded value)?  added,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ScanListReading() when reading != null:
return reading(_that);case ScanListEmpty() when empty != null:
return empty(_that);case ScanListReview() when review != null:
return review(_that);case ScanListAdded() when added != null:
return added(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ScanListReading value)  reading,required TResult Function( ScanListEmpty value)  empty,required TResult Function( ScanListReview value)  review,required TResult Function( ScanListAdded value)  added,}){
final _that = this;
switch (_that) {
case ScanListReading():
return reading(_that);case ScanListEmpty():
return empty(_that);case ScanListReview():
return review(_that);case ScanListAdded():
return added(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ScanListReading value)?  reading,TResult? Function( ScanListEmpty value)?  empty,TResult? Function( ScanListReview value)?  review,TResult? Function( ScanListAdded value)?  added,}){
final _that = this;
switch (_that) {
case ScanListReading() when reading != null:
return reading(_that);case ScanListEmpty() when empty != null:
return empty(_that);case ScanListReview() when review != null:
return review(_that);case ScanListAdded() when added != null:
return added(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  reading,TResult Function()?  empty,TResult Function( List<ScannedListItem> items,  bool adding,  bool addFailed)?  review,TResult Function( int count)?  added,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ScanListReading() when reading != null:
return reading();case ScanListEmpty() when empty != null:
return empty();case ScanListReview() when review != null:
return review(_that.items,_that.adding,_that.addFailed);case ScanListAdded() when added != null:
return added(_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  reading,required TResult Function()  empty,required TResult Function( List<ScannedListItem> items,  bool adding,  bool addFailed)  review,required TResult Function( int count)  added,}) {final _that = this;
switch (_that) {
case ScanListReading():
return reading();case ScanListEmpty():
return empty();case ScanListReview():
return review(_that.items,_that.adding,_that.addFailed);case ScanListAdded():
return added(_that.count);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  reading,TResult? Function()?  empty,TResult? Function( List<ScannedListItem> items,  bool adding,  bool addFailed)?  review,TResult? Function( int count)?  added,}) {final _that = this;
switch (_that) {
case ScanListReading() when reading != null:
return reading();case ScanListEmpty() when empty != null:
return empty();case ScanListReview() when review != null:
return review(_that.items,_that.adding,_that.addFailed);case ScanListAdded() when added != null:
return added(_that.count);case _:
  return null;

}
}

}

/// @nodoc


class ScanListReading implements ScanListState {
  const ScanListReading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanListReading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ScanListState.reading()';
}


}




/// @nodoc


class ScanListEmpty implements ScanListState {
  const ScanListEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanListEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ScanListState.empty()';
}


}




/// @nodoc


class ScanListReview implements ScanListState {
  const ScanListReview({required  List<ScannedListItem> items, this.adding = false, this.addFailed = false}): _items = items;
  

 final  List<ScannedListItem> _items;
 List<ScannedListItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@JsonKey() final  bool adding;
@JsonKey() final  bool addFailed;

/// Create a copy of ScanListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanListReviewCopyWith<ScanListReview> get copyWith => _$ScanListReviewCopyWithImpl<ScanListReview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanListReview&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.adding, adding) || other.adding == adding)&&(identical(other.addFailed, addFailed) || other.addFailed == addFailed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),adding,addFailed);
}

@override
String toString() {
    return 'ScanListState.review(items: $items, adding: $adding, addFailed: $addFailed)';
}


}

/// @nodoc
abstract mixin class $ScanListReviewCopyWith<$Res> implements $ScanListStateCopyWith<$Res> {
  factory $ScanListReviewCopyWith(ScanListReview value, $Res Function(ScanListReview) _then) = _$ScanListReviewCopyWithImpl;
@useResult
$Res call({
 List<ScannedListItem> items, bool adding, bool addFailed
});




}
/// @nodoc
class _$ScanListReviewCopyWithImpl<$Res>
    implements $ScanListReviewCopyWith<$Res> {
  _$ScanListReviewCopyWithImpl(this._self, this._then);

  final ScanListReview _self;
  final $Res Function(ScanListReview) _then;

/// Create a copy of ScanListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? adding = null,Object? addFailed = null,}) {
  return _then(ScanListReview(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ScannedListItem>,adding: null == adding ? _self.adding : adding // ignore: cast_nullable_to_non_nullable
as bool,addFailed: null == addFailed ? _self.addFailed : addFailed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class ScanListAdded implements ScanListState {
  const ScanListAdded({required this.count});
  

 final  int count;

/// Create a copy of ScanListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanListAddedCopyWith<ScanListAdded> get copyWith => _$ScanListAddedCopyWithImpl<ScanListAdded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanListAdded&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,count);
}

@override
String toString() {
    return 'ScanListState.added(count: $count)';
}


}

/// @nodoc
abstract mixin class $ScanListAddedCopyWith<$Res> implements $ScanListStateCopyWith<$Res> {
  factory $ScanListAddedCopyWith(ScanListAdded value, $Res Function(ScanListAdded) _then) = _$ScanListAddedCopyWithImpl;
@useResult
$Res call({
 int count
});




}
/// @nodoc
class _$ScanListAddedCopyWithImpl<$Res>
    implements $ScanListAddedCopyWith<$Res> {
  _$ScanListAddedCopyWithImpl(this._self, this._then);

  final ScanListAdded _self;
  final $Res Function(ScanListAdded) _then;

/// Create a copy of ScanListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? count = null,}) {
  return _then(ScanListAdded(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
