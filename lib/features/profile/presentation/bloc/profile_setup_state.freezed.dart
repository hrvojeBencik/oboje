// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_setup_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfileSetupPhoto {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileSetupPhoto);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfileSetupPhoto()';
}


}

/// @nodoc
class $ProfileSetupPhotoCopyWith<$Res>  {
$ProfileSetupPhotoCopyWith(ProfileSetupPhoto _, $Res Function(ProfileSetupPhoto) __);
}


/// Adds pattern-matching-related methods to [ProfileSetupPhoto].
extension ProfileSetupPhotoPatterns on ProfileSetupPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PickedPhoto value)?  picked,TResult Function( ProviderPhoto value)?  provider,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PickedPhoto() when picked != null:
return picked(_that);case ProviderPhoto() when provider != null:
return provider(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PickedPhoto value)  picked,required TResult Function( ProviderPhoto value)  provider,}){
final _that = this;
switch (_that) {
case PickedPhoto():
return picked(_that);case ProviderPhoto():
return provider(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PickedPhoto value)?  picked,TResult? Function( ProviderPhoto value)?  provider,}){
final _that = this;
switch (_that) {
case PickedPhoto() when picked != null:
return picked(_that);case ProviderPhoto() when provider != null:
return provider(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Uint8List jpeg)?  picked,TResult Function( String url)?  provider,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PickedPhoto() when picked != null:
return picked(_that.jpeg);case ProviderPhoto() when provider != null:
return provider(_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Uint8List jpeg)  picked,required TResult Function( String url)  provider,}) {final _that = this;
switch (_that) {
case PickedPhoto():
return picked(_that.jpeg);case ProviderPhoto():
return provider(_that.url);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Uint8List jpeg)?  picked,TResult? Function( String url)?  provider,}) {final _that = this;
switch (_that) {
case PickedPhoto() when picked != null:
return picked(_that.jpeg);case ProviderPhoto() when provider != null:
return provider(_that.url);case _:
  return null;

}
}

}

/// @nodoc


class PickedPhoto implements ProfileSetupPhoto {
  const PickedPhoto(this.jpeg);
  

 final  Uint8List jpeg;

/// Create a copy of ProfileSetupPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PickedPhotoCopyWith<PickedPhoto> get copyWith => _$PickedPhotoCopyWithImpl<PickedPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PickedPhoto&&const DeepCollectionEquality().equals(other.jpeg, jpeg));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(jpeg));
}

@override
String toString() {
    return 'ProfileSetupPhoto.picked(jpeg: $jpeg)';
}


}

/// @nodoc
abstract mixin class $PickedPhotoCopyWith<$Res> implements $ProfileSetupPhotoCopyWith<$Res> {
  factory $PickedPhotoCopyWith(PickedPhoto value, $Res Function(PickedPhoto) _then) = _$PickedPhotoCopyWithImpl;
@useResult
$Res call({
 Uint8List jpeg
});




}
/// @nodoc
class _$PickedPhotoCopyWithImpl<$Res>
    implements $PickedPhotoCopyWith<$Res> {
  _$PickedPhotoCopyWithImpl(this._self, this._then);

  final PickedPhoto _self;
  final $Res Function(PickedPhoto) _then;

/// Create a copy of ProfileSetupPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? jpeg = null,}) {
  return _then(PickedPhoto(
null == jpeg ? _self.jpeg : jpeg // ignore: cast_nullable_to_non_nullable
as Uint8List,
  ));
}


}

/// @nodoc


class ProviderPhoto implements ProfileSetupPhoto {
  const ProviderPhoto(this.url);
  

 final  String url;

/// Create a copy of ProfileSetupPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProviderPhotoCopyWith<ProviderPhoto> get copyWith => _$ProviderPhotoCopyWithImpl<ProviderPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProviderPhoto&&(identical(other.url, url) || other.url == url));
}


@override
int get hashCode {
    return Object.hash(runtimeType,url);
}

@override
String toString() {
    return 'ProfileSetupPhoto.provider(url: $url)';
}


}

/// @nodoc
abstract mixin class $ProviderPhotoCopyWith<$Res> implements $ProfileSetupPhotoCopyWith<$Res> {
  factory $ProviderPhotoCopyWith(ProviderPhoto value, $Res Function(ProviderPhoto) _then) = _$ProviderPhotoCopyWithImpl;
@useResult
$Res call({
 String url
});




}
/// @nodoc
class _$ProviderPhotoCopyWithImpl<$Res>
    implements $ProviderPhotoCopyWith<$Res> {
  _$ProviderPhotoCopyWithImpl(this._self, this._then);

  final ProviderPhoto _self;
  final $Res Function(ProviderPhoto) _then;

/// Create a copy of ProfileSetupPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? url = null,}) {
  return _then(ProviderPhoto(
null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ProfileSetupState {

 ProfileSetupStatus get status; ProfileSetupError? get error; ProfileSetupPhoto? get photo;
/// Create a copy of ProfileSetupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileSetupStateCopyWith<ProfileSetupState> get copyWith => _$ProfileSetupStateCopyWithImpl<ProfileSetupState>(this as ProfileSetupState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileSetupState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileSetupState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.photo, _this.photo) || other.photo == _this.photo));
}


@override
int get hashCode {
  final _this = this as ProfileSetupState;
  return Object.hash(runtimeType,_this.status,_this.error,_this.photo);
}

@override
String toString() {
  final _this = this as ProfileSetupState;
  return 'ProfileSetupState(status: ${_this.status}, error: ${_this.error}, photo: ${_this.photo})';
}


}

/// @nodoc
abstract mixin class $ProfileSetupStateCopyWith<$Res>  {
  factory $ProfileSetupStateCopyWith(ProfileSetupState value, $Res Function(ProfileSetupState) _then) = _$ProfileSetupStateCopyWithImpl;
@useResult
$Res call({
 ProfileSetupStatus status, ProfileSetupError? error, ProfileSetupPhoto? photo
});


$ProfileSetupPhotoCopyWith<$Res>? get photo;

}
/// @nodoc
class _$ProfileSetupStateCopyWithImpl<$Res>
    implements $ProfileSetupStateCopyWith<$Res> {
  _$ProfileSetupStateCopyWithImpl(this._self, this._then);

  final ProfileSetupState _self;
  final $Res Function(ProfileSetupState) _then;

/// Create a copy of ProfileSetupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? error = freezed,Object? photo = freezed,}) {
  return _then(ProfileSetupState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProfileSetupStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ProfileSetupError?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as ProfileSetupPhoto?,
  ));
}
/// Create a copy of ProfileSetupState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSetupPhotoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $ProfileSetupPhotoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProfileSetupState].
extension ProfileSetupStatePatterns on ProfileSetupState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileSetupState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileSetupState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileSetupState value)  $default,){
final _that = this;
switch (_that) {
case _ProfileSetupState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileSetupState value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileSetupState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ProfileSetupStatus status,  ProfileSetupError? error,  ProfileSetupPhoto? photo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileSetupState() when $default != null:
return $default(_that.status,_that.error,_that.photo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ProfileSetupStatus status,  ProfileSetupError? error,  ProfileSetupPhoto? photo)  $default,) {final _that = this;
switch (_that) {
case _ProfileSetupState():
return $default(_that.status,_that.error,_that.photo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ProfileSetupStatus status,  ProfileSetupError? error,  ProfileSetupPhoto? photo)?  $default,) {final _that = this;
switch (_that) {
case _ProfileSetupState() when $default != null:
return $default(_that.status,_that.error,_that.photo);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileSetupState implements ProfileSetupState {
  const _ProfileSetupState({this.status = ProfileSetupStatus.idle, this.error, this.photo});
  

@override@JsonKey() final  ProfileSetupStatus status;
@override final  ProfileSetupError? error;
@override final  ProfileSetupPhoto? photo;

/// Create a copy of ProfileSetupState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileSetupStateCopyWith<_ProfileSetupState> get copyWith => __$ProfileSetupStateCopyWithImpl<_ProfileSetupState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileSetupState&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.photo, photo) || other.photo == photo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,error,photo);
}

@override
String toString() {
    return 'ProfileSetupState(status: $status, error: $error, photo: $photo)';
}


}

/// @nodoc
abstract mixin class _$ProfileSetupStateCopyWith<$Res> implements $ProfileSetupStateCopyWith<$Res> {
  factory _$ProfileSetupStateCopyWith(_ProfileSetupState value, $Res Function(_ProfileSetupState) _then) = __$ProfileSetupStateCopyWithImpl;
@override @useResult
$Res call({
 ProfileSetupStatus status, ProfileSetupError? error, ProfileSetupPhoto? photo
});


@override $ProfileSetupPhotoCopyWith<$Res>? get photo;

}
/// @nodoc
class __$ProfileSetupStateCopyWithImpl<$Res>
    implements _$ProfileSetupStateCopyWith<$Res> {
  __$ProfileSetupStateCopyWithImpl(this._self, this._then);

  final _ProfileSetupState _self;
  final $Res Function(_ProfileSetupState) _then;

/// Create a copy of ProfileSetupState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? error = freezed,Object? photo = freezed,}) {
  return _then(_ProfileSetupState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProfileSetupStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ProfileSetupError?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as ProfileSetupPhoto?,
  ));
}

/// Create a copy of ProfileSetupState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSetupPhotoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $ProfileSetupPhotoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}

// dart format on
