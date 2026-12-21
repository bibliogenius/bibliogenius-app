// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'frb.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FrbAccountLanPulledEvent {

 String get peerDeviceId; BigInt get applied; BigInt get covers; BigInt get failed;
/// Create a copy of FrbAccountLanPulledEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbAccountLanPulledEventCopyWith<FrbAccountLanPulledEvent> get copyWith => _$FrbAccountLanPulledEventCopyWithImpl<FrbAccountLanPulledEvent>(this as FrbAccountLanPulledEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbAccountLanPulledEvent&&(identical(other.peerDeviceId, peerDeviceId) || other.peerDeviceId == peerDeviceId)&&(identical(other.applied, applied) || other.applied == applied)&&(identical(other.covers, covers) || other.covers == covers)&&(identical(other.failed, failed) || other.failed == failed));
}


@override
int get hashCode => Object.hash(runtimeType,peerDeviceId,applied,covers,failed);

@override
String toString() {
  return 'FrbAccountLanPulledEvent(peerDeviceId: $peerDeviceId, applied: $applied, covers: $covers, failed: $failed)';
}


}

/// @nodoc
abstract mixin class $FrbAccountLanPulledEventCopyWith<$Res>  {
  factory $FrbAccountLanPulledEventCopyWith(FrbAccountLanPulledEvent value, $Res Function(FrbAccountLanPulledEvent) _then) = _$FrbAccountLanPulledEventCopyWithImpl;
@useResult
$Res call({
 String peerDeviceId, BigInt applied, BigInt covers, BigInt failed
});




}
/// @nodoc
class _$FrbAccountLanPulledEventCopyWithImpl<$Res>
    implements $FrbAccountLanPulledEventCopyWith<$Res> {
  _$FrbAccountLanPulledEventCopyWithImpl(this._self, this._then);

  final FrbAccountLanPulledEvent _self;
  final $Res Function(FrbAccountLanPulledEvent) _then;

/// Create a copy of FrbAccountLanPulledEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? peerDeviceId = null,Object? applied = null,Object? covers = null,Object? failed = null,}) {
  return _then(_self.copyWith(
peerDeviceId: null == peerDeviceId ? _self.peerDeviceId : peerDeviceId // ignore: cast_nullable_to_non_nullable
as String,applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as BigInt,covers: null == covers ? _self.covers : covers // ignore: cast_nullable_to_non_nullable
as BigInt,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbAccountLanPulledEvent].
extension FrbAccountLanPulledEventPatterns on FrbAccountLanPulledEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbAccountLanPulledEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbAccountLanPulledEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbAccountLanPulledEvent value)  $default,){
final _that = this;
switch (_that) {
case _FrbAccountLanPulledEvent():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbAccountLanPulledEvent value)?  $default,){
final _that = this;
switch (_that) {
case _FrbAccountLanPulledEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String peerDeviceId,  BigInt applied,  BigInt covers,  BigInt failed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbAccountLanPulledEvent() when $default != null:
return $default(_that.peerDeviceId,_that.applied,_that.covers,_that.failed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String peerDeviceId,  BigInt applied,  BigInt covers,  BigInt failed)  $default,) {final _that = this;
switch (_that) {
case _FrbAccountLanPulledEvent():
return $default(_that.peerDeviceId,_that.applied,_that.covers,_that.failed);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String peerDeviceId,  BigInt applied,  BigInt covers,  BigInt failed)?  $default,) {final _that = this;
switch (_that) {
case _FrbAccountLanPulledEvent() when $default != null:
return $default(_that.peerDeviceId,_that.applied,_that.covers,_that.failed);case _:
  return null;

}
}

}

/// @nodoc


class _FrbAccountLanPulledEvent implements FrbAccountLanPulledEvent {
  const _FrbAccountLanPulledEvent({required this.peerDeviceId, required this.applied, required this.covers, required this.failed});
  

@override final  String peerDeviceId;
@override final  BigInt applied;
@override final  BigInt covers;
@override final  BigInt failed;

/// Create a copy of FrbAccountLanPulledEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbAccountLanPulledEventCopyWith<_FrbAccountLanPulledEvent> get copyWith => __$FrbAccountLanPulledEventCopyWithImpl<_FrbAccountLanPulledEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbAccountLanPulledEvent&&(identical(other.peerDeviceId, peerDeviceId) || other.peerDeviceId == peerDeviceId)&&(identical(other.applied, applied) || other.applied == applied)&&(identical(other.covers, covers) || other.covers == covers)&&(identical(other.failed, failed) || other.failed == failed));
}


@override
int get hashCode => Object.hash(runtimeType,peerDeviceId,applied,covers,failed);

@override
String toString() {
  return 'FrbAccountLanPulledEvent(peerDeviceId: $peerDeviceId, applied: $applied, covers: $covers, failed: $failed)';
}


}

/// @nodoc
abstract mixin class _$FrbAccountLanPulledEventCopyWith<$Res> implements $FrbAccountLanPulledEventCopyWith<$Res> {
  factory _$FrbAccountLanPulledEventCopyWith(_FrbAccountLanPulledEvent value, $Res Function(_FrbAccountLanPulledEvent) _then) = __$FrbAccountLanPulledEventCopyWithImpl;
@override @useResult
$Res call({
 String peerDeviceId, BigInt applied, BigInt covers, BigInt failed
});




}
/// @nodoc
class __$FrbAccountLanPulledEventCopyWithImpl<$Res>
    implements _$FrbAccountLanPulledEventCopyWith<$Res> {
  __$FrbAccountLanPulledEventCopyWithImpl(this._self, this._then);

  final _FrbAccountLanPulledEvent _self;
  final $Res Function(_FrbAccountLanPulledEvent) _then;

/// Create a copy of FrbAccountLanPulledEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? peerDeviceId = null,Object? applied = null,Object? covers = null,Object? failed = null,}) {
  return _then(_FrbAccountLanPulledEvent(
peerDeviceId: null == peerDeviceId ? _self.peerDeviceId : peerDeviceId // ignore: cast_nullable_to_non_nullable
as String,applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as BigInt,covers: null == covers ? _self.covers : covers // ignore: cast_nullable_to_non_nullable
as BigInt,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc
mixin _$FrbBackupManifestPreview {

 String get formatVersion; PlatformInt64 get schemaVersion; PlatformInt64 get currentSchemaVersion; String get exportedAt; String get libraryUuid; bool get identityIncluded; String get unlockKind; String get appVersion; PlatformInt64 get booksCount; PlatformInt64 get copiesCount; PlatformInt64 get loansCount; PlatformInt64 get contactsCount; PlatformInt64 get authorsCount; PlatformInt64 get tagsCount; PlatformInt64 get collectionsCount; PlatformInt64 get peersCount; PlatformInt64 get salesCount; PlatformInt64 get coversCount; String get dbSha256;
/// Create a copy of FrbBackupManifestPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbBackupManifestPreviewCopyWith<FrbBackupManifestPreview> get copyWith => _$FrbBackupManifestPreviewCopyWithImpl<FrbBackupManifestPreview>(this as FrbBackupManifestPreview, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbBackupManifestPreview&&(identical(other.formatVersion, formatVersion) || other.formatVersion == formatVersion)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.currentSchemaVersion, currentSchemaVersion) || other.currentSchemaVersion == currentSchemaVersion)&&(identical(other.exportedAt, exportedAt) || other.exportedAt == exportedAt)&&(identical(other.libraryUuid, libraryUuid) || other.libraryUuid == libraryUuid)&&(identical(other.identityIncluded, identityIncluded) || other.identityIncluded == identityIncluded)&&(identical(other.unlockKind, unlockKind) || other.unlockKind == unlockKind)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.booksCount, booksCount) || other.booksCount == booksCount)&&(identical(other.copiesCount, copiesCount) || other.copiesCount == copiesCount)&&(identical(other.loansCount, loansCount) || other.loansCount == loansCount)&&(identical(other.contactsCount, contactsCount) || other.contactsCount == contactsCount)&&(identical(other.authorsCount, authorsCount) || other.authorsCount == authorsCount)&&(identical(other.tagsCount, tagsCount) || other.tagsCount == tagsCount)&&(identical(other.collectionsCount, collectionsCount) || other.collectionsCount == collectionsCount)&&(identical(other.peersCount, peersCount) || other.peersCount == peersCount)&&(identical(other.salesCount, salesCount) || other.salesCount == salesCount)&&(identical(other.coversCount, coversCount) || other.coversCount == coversCount)&&(identical(other.dbSha256, dbSha256) || other.dbSha256 == dbSha256));
}


@override
int get hashCode => Object.hashAll([runtimeType,formatVersion,schemaVersion,currentSchemaVersion,exportedAt,libraryUuid,identityIncluded,unlockKind,appVersion,booksCount,copiesCount,loansCount,contactsCount,authorsCount,tagsCount,collectionsCount,peersCount,salesCount,coversCount,dbSha256]);

@override
String toString() {
  return 'FrbBackupManifestPreview(formatVersion: $formatVersion, schemaVersion: $schemaVersion, currentSchemaVersion: $currentSchemaVersion, exportedAt: $exportedAt, libraryUuid: $libraryUuid, identityIncluded: $identityIncluded, unlockKind: $unlockKind, appVersion: $appVersion, booksCount: $booksCount, copiesCount: $copiesCount, loansCount: $loansCount, contactsCount: $contactsCount, authorsCount: $authorsCount, tagsCount: $tagsCount, collectionsCount: $collectionsCount, peersCount: $peersCount, salesCount: $salesCount, coversCount: $coversCount, dbSha256: $dbSha256)';
}


}

/// @nodoc
abstract mixin class $FrbBackupManifestPreviewCopyWith<$Res>  {
  factory $FrbBackupManifestPreviewCopyWith(FrbBackupManifestPreview value, $Res Function(FrbBackupManifestPreview) _then) = _$FrbBackupManifestPreviewCopyWithImpl;
@useResult
$Res call({
 String formatVersion, PlatformInt64 schemaVersion, PlatformInt64 currentSchemaVersion, String exportedAt, String libraryUuid, bool identityIncluded, String unlockKind, String appVersion, PlatformInt64 booksCount, PlatformInt64 copiesCount, PlatformInt64 loansCount, PlatformInt64 contactsCount, PlatformInt64 authorsCount, PlatformInt64 tagsCount, PlatformInt64 collectionsCount, PlatformInt64 peersCount, PlatformInt64 salesCount, PlatformInt64 coversCount, String dbSha256
});




}
/// @nodoc
class _$FrbBackupManifestPreviewCopyWithImpl<$Res>
    implements $FrbBackupManifestPreviewCopyWith<$Res> {
  _$FrbBackupManifestPreviewCopyWithImpl(this._self, this._then);

  final FrbBackupManifestPreview _self;
  final $Res Function(FrbBackupManifestPreview) _then;

/// Create a copy of FrbBackupManifestPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? formatVersion = null,Object? schemaVersion = null,Object? currentSchemaVersion = null,Object? exportedAt = null,Object? libraryUuid = null,Object? identityIncluded = null,Object? unlockKind = null,Object? appVersion = null,Object? booksCount = null,Object? copiesCount = null,Object? loansCount = null,Object? contactsCount = null,Object? authorsCount = null,Object? tagsCount = null,Object? collectionsCount = null,Object? peersCount = null,Object? salesCount = null,Object? coversCount = null,Object? dbSha256 = null,}) {
  return _then(_self.copyWith(
formatVersion: null == formatVersion ? _self.formatVersion : formatVersion // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as PlatformInt64,currentSchemaVersion: null == currentSchemaVersion ? _self.currentSchemaVersion : currentSchemaVersion // ignore: cast_nullable_to_non_nullable
as PlatformInt64,exportedAt: null == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as String,libraryUuid: null == libraryUuid ? _self.libraryUuid : libraryUuid // ignore: cast_nullable_to_non_nullable
as String,identityIncluded: null == identityIncluded ? _self.identityIncluded : identityIncluded // ignore: cast_nullable_to_non_nullable
as bool,unlockKind: null == unlockKind ? _self.unlockKind : unlockKind // ignore: cast_nullable_to_non_nullable
as String,appVersion: null == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String,booksCount: null == booksCount ? _self.booksCount : booksCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,copiesCount: null == copiesCount ? _self.copiesCount : copiesCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,loansCount: null == loansCount ? _self.loansCount : loansCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,contactsCount: null == contactsCount ? _self.contactsCount : contactsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,authorsCount: null == authorsCount ? _self.authorsCount : authorsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,tagsCount: null == tagsCount ? _self.tagsCount : tagsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,collectionsCount: null == collectionsCount ? _self.collectionsCount : collectionsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,peersCount: null == peersCount ? _self.peersCount : peersCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,salesCount: null == salesCount ? _self.salesCount : salesCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,coversCount: null == coversCount ? _self.coversCount : coversCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,dbSha256: null == dbSha256 ? _self.dbSha256 : dbSha256 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbBackupManifestPreview].
extension FrbBackupManifestPreviewPatterns on FrbBackupManifestPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbBackupManifestPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbBackupManifestPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbBackupManifestPreview value)  $default,){
final _that = this;
switch (_that) {
case _FrbBackupManifestPreview():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbBackupManifestPreview value)?  $default,){
final _that = this;
switch (_that) {
case _FrbBackupManifestPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String formatVersion,  PlatformInt64 schemaVersion,  PlatformInt64 currentSchemaVersion,  String exportedAt,  String libraryUuid,  bool identityIncluded,  String unlockKind,  String appVersion,  PlatformInt64 booksCount,  PlatformInt64 copiesCount,  PlatformInt64 loansCount,  PlatformInt64 contactsCount,  PlatformInt64 authorsCount,  PlatformInt64 tagsCount,  PlatformInt64 collectionsCount,  PlatformInt64 peersCount,  PlatformInt64 salesCount,  PlatformInt64 coversCount,  String dbSha256)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbBackupManifestPreview() when $default != null:
return $default(_that.formatVersion,_that.schemaVersion,_that.currentSchemaVersion,_that.exportedAt,_that.libraryUuid,_that.identityIncluded,_that.unlockKind,_that.appVersion,_that.booksCount,_that.copiesCount,_that.loansCount,_that.contactsCount,_that.authorsCount,_that.tagsCount,_that.collectionsCount,_that.peersCount,_that.salesCount,_that.coversCount,_that.dbSha256);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String formatVersion,  PlatformInt64 schemaVersion,  PlatformInt64 currentSchemaVersion,  String exportedAt,  String libraryUuid,  bool identityIncluded,  String unlockKind,  String appVersion,  PlatformInt64 booksCount,  PlatformInt64 copiesCount,  PlatformInt64 loansCount,  PlatformInt64 contactsCount,  PlatformInt64 authorsCount,  PlatformInt64 tagsCount,  PlatformInt64 collectionsCount,  PlatformInt64 peersCount,  PlatformInt64 salesCount,  PlatformInt64 coversCount,  String dbSha256)  $default,) {final _that = this;
switch (_that) {
case _FrbBackupManifestPreview():
return $default(_that.formatVersion,_that.schemaVersion,_that.currentSchemaVersion,_that.exportedAt,_that.libraryUuid,_that.identityIncluded,_that.unlockKind,_that.appVersion,_that.booksCount,_that.copiesCount,_that.loansCount,_that.contactsCount,_that.authorsCount,_that.tagsCount,_that.collectionsCount,_that.peersCount,_that.salesCount,_that.coversCount,_that.dbSha256);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String formatVersion,  PlatformInt64 schemaVersion,  PlatformInt64 currentSchemaVersion,  String exportedAt,  String libraryUuid,  bool identityIncluded,  String unlockKind,  String appVersion,  PlatformInt64 booksCount,  PlatformInt64 copiesCount,  PlatformInt64 loansCount,  PlatformInt64 contactsCount,  PlatformInt64 authorsCount,  PlatformInt64 tagsCount,  PlatformInt64 collectionsCount,  PlatformInt64 peersCount,  PlatformInt64 salesCount,  PlatformInt64 coversCount,  String dbSha256)?  $default,) {final _that = this;
switch (_that) {
case _FrbBackupManifestPreview() when $default != null:
return $default(_that.formatVersion,_that.schemaVersion,_that.currentSchemaVersion,_that.exportedAt,_that.libraryUuid,_that.identityIncluded,_that.unlockKind,_that.appVersion,_that.booksCount,_that.copiesCount,_that.loansCount,_that.contactsCount,_that.authorsCount,_that.tagsCount,_that.collectionsCount,_that.peersCount,_that.salesCount,_that.coversCount,_that.dbSha256);case _:
  return null;

}
}

}

/// @nodoc


class _FrbBackupManifestPreview implements FrbBackupManifestPreview {
  const _FrbBackupManifestPreview({required this.formatVersion, required this.schemaVersion, required this.currentSchemaVersion, required this.exportedAt, required this.libraryUuid, required this.identityIncluded, required this.unlockKind, required this.appVersion, required this.booksCount, required this.copiesCount, required this.loansCount, required this.contactsCount, required this.authorsCount, required this.tagsCount, required this.collectionsCount, required this.peersCount, required this.salesCount, required this.coversCount, required this.dbSha256});
  

@override final  String formatVersion;
@override final  PlatformInt64 schemaVersion;
@override final  PlatformInt64 currentSchemaVersion;
@override final  String exportedAt;
@override final  String libraryUuid;
@override final  bool identityIncluded;
@override final  String unlockKind;
@override final  String appVersion;
@override final  PlatformInt64 booksCount;
@override final  PlatformInt64 copiesCount;
@override final  PlatformInt64 loansCount;
@override final  PlatformInt64 contactsCount;
@override final  PlatformInt64 authorsCount;
@override final  PlatformInt64 tagsCount;
@override final  PlatformInt64 collectionsCount;
@override final  PlatformInt64 peersCount;
@override final  PlatformInt64 salesCount;
@override final  PlatformInt64 coversCount;
@override final  String dbSha256;

/// Create a copy of FrbBackupManifestPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbBackupManifestPreviewCopyWith<_FrbBackupManifestPreview> get copyWith => __$FrbBackupManifestPreviewCopyWithImpl<_FrbBackupManifestPreview>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbBackupManifestPreview&&(identical(other.formatVersion, formatVersion) || other.formatVersion == formatVersion)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.currentSchemaVersion, currentSchemaVersion) || other.currentSchemaVersion == currentSchemaVersion)&&(identical(other.exportedAt, exportedAt) || other.exportedAt == exportedAt)&&(identical(other.libraryUuid, libraryUuid) || other.libraryUuid == libraryUuid)&&(identical(other.identityIncluded, identityIncluded) || other.identityIncluded == identityIncluded)&&(identical(other.unlockKind, unlockKind) || other.unlockKind == unlockKind)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.booksCount, booksCount) || other.booksCount == booksCount)&&(identical(other.copiesCount, copiesCount) || other.copiesCount == copiesCount)&&(identical(other.loansCount, loansCount) || other.loansCount == loansCount)&&(identical(other.contactsCount, contactsCount) || other.contactsCount == contactsCount)&&(identical(other.authorsCount, authorsCount) || other.authorsCount == authorsCount)&&(identical(other.tagsCount, tagsCount) || other.tagsCount == tagsCount)&&(identical(other.collectionsCount, collectionsCount) || other.collectionsCount == collectionsCount)&&(identical(other.peersCount, peersCount) || other.peersCount == peersCount)&&(identical(other.salesCount, salesCount) || other.salesCount == salesCount)&&(identical(other.coversCount, coversCount) || other.coversCount == coversCount)&&(identical(other.dbSha256, dbSha256) || other.dbSha256 == dbSha256));
}


@override
int get hashCode => Object.hashAll([runtimeType,formatVersion,schemaVersion,currentSchemaVersion,exportedAt,libraryUuid,identityIncluded,unlockKind,appVersion,booksCount,copiesCount,loansCount,contactsCount,authorsCount,tagsCount,collectionsCount,peersCount,salesCount,coversCount,dbSha256]);

@override
String toString() {
  return 'FrbBackupManifestPreview(formatVersion: $formatVersion, schemaVersion: $schemaVersion, currentSchemaVersion: $currentSchemaVersion, exportedAt: $exportedAt, libraryUuid: $libraryUuid, identityIncluded: $identityIncluded, unlockKind: $unlockKind, appVersion: $appVersion, booksCount: $booksCount, copiesCount: $copiesCount, loansCount: $loansCount, contactsCount: $contactsCount, authorsCount: $authorsCount, tagsCount: $tagsCount, collectionsCount: $collectionsCount, peersCount: $peersCount, salesCount: $salesCount, coversCount: $coversCount, dbSha256: $dbSha256)';
}


}

/// @nodoc
abstract mixin class _$FrbBackupManifestPreviewCopyWith<$Res> implements $FrbBackupManifestPreviewCopyWith<$Res> {
  factory _$FrbBackupManifestPreviewCopyWith(_FrbBackupManifestPreview value, $Res Function(_FrbBackupManifestPreview) _then) = __$FrbBackupManifestPreviewCopyWithImpl;
@override @useResult
$Res call({
 String formatVersion, PlatformInt64 schemaVersion, PlatformInt64 currentSchemaVersion, String exportedAt, String libraryUuid, bool identityIncluded, String unlockKind, String appVersion, PlatformInt64 booksCount, PlatformInt64 copiesCount, PlatformInt64 loansCount, PlatformInt64 contactsCount, PlatformInt64 authorsCount, PlatformInt64 tagsCount, PlatformInt64 collectionsCount, PlatformInt64 peersCount, PlatformInt64 salesCount, PlatformInt64 coversCount, String dbSha256
});




}
/// @nodoc
class __$FrbBackupManifestPreviewCopyWithImpl<$Res>
    implements _$FrbBackupManifestPreviewCopyWith<$Res> {
  __$FrbBackupManifestPreviewCopyWithImpl(this._self, this._then);

  final _FrbBackupManifestPreview _self;
  final $Res Function(_FrbBackupManifestPreview) _then;

/// Create a copy of FrbBackupManifestPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? formatVersion = null,Object? schemaVersion = null,Object? currentSchemaVersion = null,Object? exportedAt = null,Object? libraryUuid = null,Object? identityIncluded = null,Object? unlockKind = null,Object? appVersion = null,Object? booksCount = null,Object? copiesCount = null,Object? loansCount = null,Object? contactsCount = null,Object? authorsCount = null,Object? tagsCount = null,Object? collectionsCount = null,Object? peersCount = null,Object? salesCount = null,Object? coversCount = null,Object? dbSha256 = null,}) {
  return _then(_FrbBackupManifestPreview(
formatVersion: null == formatVersion ? _self.formatVersion : formatVersion // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as PlatformInt64,currentSchemaVersion: null == currentSchemaVersion ? _self.currentSchemaVersion : currentSchemaVersion // ignore: cast_nullable_to_non_nullable
as PlatformInt64,exportedAt: null == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as String,libraryUuid: null == libraryUuid ? _self.libraryUuid : libraryUuid // ignore: cast_nullable_to_non_nullable
as String,identityIncluded: null == identityIncluded ? _self.identityIncluded : identityIncluded // ignore: cast_nullable_to_non_nullable
as bool,unlockKind: null == unlockKind ? _self.unlockKind : unlockKind // ignore: cast_nullable_to_non_nullable
as String,appVersion: null == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String,booksCount: null == booksCount ? _self.booksCount : booksCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,copiesCount: null == copiesCount ? _self.copiesCount : copiesCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,loansCount: null == loansCount ? _self.loansCount : loansCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,contactsCount: null == contactsCount ? _self.contactsCount : contactsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,authorsCount: null == authorsCount ? _self.authorsCount : authorsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,tagsCount: null == tagsCount ? _self.tagsCount : tagsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,collectionsCount: null == collectionsCount ? _self.collectionsCount : collectionsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,peersCount: null == peersCount ? _self.peersCount : peersCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,salesCount: null == salesCount ? _self.salesCount : salesCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,coversCount: null == coversCount ? _self.coversCount : coversCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,dbSha256: null == dbSha256 ? _self.dbSha256 : dbSha256 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$FrbBackupSummary {

 String get archivePath; PlatformInt64 get archiveSizeBytes; bool get identityIncluded; String get exportedAt; String get libraryUuid; PlatformInt64 get schemaVersion; String get formatVersion; PlatformInt64 get booksCount; PlatformInt64 get copiesCount; PlatformInt64 get loansCount; PlatformInt64 get contactsCount; PlatformInt64 get authorsCount; PlatformInt64 get tagsCount; PlatformInt64 get collectionsCount; PlatformInt64 get peersCount; PlatformInt64 get salesCount; PlatformInt64 get coversCount; String get manifestJson;
/// Create a copy of FrbBackupSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbBackupSummaryCopyWith<FrbBackupSummary> get copyWith => _$FrbBackupSummaryCopyWithImpl<FrbBackupSummary>(this as FrbBackupSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbBackupSummary&&(identical(other.archivePath, archivePath) || other.archivePath == archivePath)&&(identical(other.archiveSizeBytes, archiveSizeBytes) || other.archiveSizeBytes == archiveSizeBytes)&&(identical(other.identityIncluded, identityIncluded) || other.identityIncluded == identityIncluded)&&(identical(other.exportedAt, exportedAt) || other.exportedAt == exportedAt)&&(identical(other.libraryUuid, libraryUuid) || other.libraryUuid == libraryUuid)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.formatVersion, formatVersion) || other.formatVersion == formatVersion)&&(identical(other.booksCount, booksCount) || other.booksCount == booksCount)&&(identical(other.copiesCount, copiesCount) || other.copiesCount == copiesCount)&&(identical(other.loansCount, loansCount) || other.loansCount == loansCount)&&(identical(other.contactsCount, contactsCount) || other.contactsCount == contactsCount)&&(identical(other.authorsCount, authorsCount) || other.authorsCount == authorsCount)&&(identical(other.tagsCount, tagsCount) || other.tagsCount == tagsCount)&&(identical(other.collectionsCount, collectionsCount) || other.collectionsCount == collectionsCount)&&(identical(other.peersCount, peersCount) || other.peersCount == peersCount)&&(identical(other.salesCount, salesCount) || other.salesCount == salesCount)&&(identical(other.coversCount, coversCount) || other.coversCount == coversCount)&&(identical(other.manifestJson, manifestJson) || other.manifestJson == manifestJson));
}


@override
int get hashCode => Object.hash(runtimeType,archivePath,archiveSizeBytes,identityIncluded,exportedAt,libraryUuid,schemaVersion,formatVersion,booksCount,copiesCount,loansCount,contactsCount,authorsCount,tagsCount,collectionsCount,peersCount,salesCount,coversCount,manifestJson);

@override
String toString() {
  return 'FrbBackupSummary(archivePath: $archivePath, archiveSizeBytes: $archiveSizeBytes, identityIncluded: $identityIncluded, exportedAt: $exportedAt, libraryUuid: $libraryUuid, schemaVersion: $schemaVersion, formatVersion: $formatVersion, booksCount: $booksCount, copiesCount: $copiesCount, loansCount: $loansCount, contactsCount: $contactsCount, authorsCount: $authorsCount, tagsCount: $tagsCount, collectionsCount: $collectionsCount, peersCount: $peersCount, salesCount: $salesCount, coversCount: $coversCount, manifestJson: $manifestJson)';
}


}

/// @nodoc
abstract mixin class $FrbBackupSummaryCopyWith<$Res>  {
  factory $FrbBackupSummaryCopyWith(FrbBackupSummary value, $Res Function(FrbBackupSummary) _then) = _$FrbBackupSummaryCopyWithImpl;
@useResult
$Res call({
 String archivePath, PlatformInt64 archiveSizeBytes, bool identityIncluded, String exportedAt, String libraryUuid, PlatformInt64 schemaVersion, String formatVersion, PlatformInt64 booksCount, PlatformInt64 copiesCount, PlatformInt64 loansCount, PlatformInt64 contactsCount, PlatformInt64 authorsCount, PlatformInt64 tagsCount, PlatformInt64 collectionsCount, PlatformInt64 peersCount, PlatformInt64 salesCount, PlatformInt64 coversCount, String manifestJson
});




}
/// @nodoc
class _$FrbBackupSummaryCopyWithImpl<$Res>
    implements $FrbBackupSummaryCopyWith<$Res> {
  _$FrbBackupSummaryCopyWithImpl(this._self, this._then);

  final FrbBackupSummary _self;
  final $Res Function(FrbBackupSummary) _then;

/// Create a copy of FrbBackupSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? archivePath = null,Object? archiveSizeBytes = null,Object? identityIncluded = null,Object? exportedAt = null,Object? libraryUuid = null,Object? schemaVersion = null,Object? formatVersion = null,Object? booksCount = null,Object? copiesCount = null,Object? loansCount = null,Object? contactsCount = null,Object? authorsCount = null,Object? tagsCount = null,Object? collectionsCount = null,Object? peersCount = null,Object? salesCount = null,Object? coversCount = null,Object? manifestJson = null,}) {
  return _then(_self.copyWith(
archivePath: null == archivePath ? _self.archivePath : archivePath // ignore: cast_nullable_to_non_nullable
as String,archiveSizeBytes: null == archiveSizeBytes ? _self.archiveSizeBytes : archiveSizeBytes // ignore: cast_nullable_to_non_nullable
as PlatformInt64,identityIncluded: null == identityIncluded ? _self.identityIncluded : identityIncluded // ignore: cast_nullable_to_non_nullable
as bool,exportedAt: null == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as String,libraryUuid: null == libraryUuid ? _self.libraryUuid : libraryUuid // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as PlatformInt64,formatVersion: null == formatVersion ? _self.formatVersion : formatVersion // ignore: cast_nullable_to_non_nullable
as String,booksCount: null == booksCount ? _self.booksCount : booksCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,copiesCount: null == copiesCount ? _self.copiesCount : copiesCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,loansCount: null == loansCount ? _self.loansCount : loansCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,contactsCount: null == contactsCount ? _self.contactsCount : contactsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,authorsCount: null == authorsCount ? _self.authorsCount : authorsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,tagsCount: null == tagsCount ? _self.tagsCount : tagsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,collectionsCount: null == collectionsCount ? _self.collectionsCount : collectionsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,peersCount: null == peersCount ? _self.peersCount : peersCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,salesCount: null == salesCount ? _self.salesCount : salesCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,coversCount: null == coversCount ? _self.coversCount : coversCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,manifestJson: null == manifestJson ? _self.manifestJson : manifestJson // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbBackupSummary].
extension FrbBackupSummaryPatterns on FrbBackupSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbBackupSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbBackupSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbBackupSummary value)  $default,){
final _that = this;
switch (_that) {
case _FrbBackupSummary():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbBackupSummary value)?  $default,){
final _that = this;
switch (_that) {
case _FrbBackupSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String archivePath,  PlatformInt64 archiveSizeBytes,  bool identityIncluded,  String exportedAt,  String libraryUuid,  PlatformInt64 schemaVersion,  String formatVersion,  PlatformInt64 booksCount,  PlatformInt64 copiesCount,  PlatformInt64 loansCount,  PlatformInt64 contactsCount,  PlatformInt64 authorsCount,  PlatformInt64 tagsCount,  PlatformInt64 collectionsCount,  PlatformInt64 peersCount,  PlatformInt64 salesCount,  PlatformInt64 coversCount,  String manifestJson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbBackupSummary() when $default != null:
return $default(_that.archivePath,_that.archiveSizeBytes,_that.identityIncluded,_that.exportedAt,_that.libraryUuid,_that.schemaVersion,_that.formatVersion,_that.booksCount,_that.copiesCount,_that.loansCount,_that.contactsCount,_that.authorsCount,_that.tagsCount,_that.collectionsCount,_that.peersCount,_that.salesCount,_that.coversCount,_that.manifestJson);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String archivePath,  PlatformInt64 archiveSizeBytes,  bool identityIncluded,  String exportedAt,  String libraryUuid,  PlatformInt64 schemaVersion,  String formatVersion,  PlatformInt64 booksCount,  PlatformInt64 copiesCount,  PlatformInt64 loansCount,  PlatformInt64 contactsCount,  PlatformInt64 authorsCount,  PlatformInt64 tagsCount,  PlatformInt64 collectionsCount,  PlatformInt64 peersCount,  PlatformInt64 salesCount,  PlatformInt64 coversCount,  String manifestJson)  $default,) {final _that = this;
switch (_that) {
case _FrbBackupSummary():
return $default(_that.archivePath,_that.archiveSizeBytes,_that.identityIncluded,_that.exportedAt,_that.libraryUuid,_that.schemaVersion,_that.formatVersion,_that.booksCount,_that.copiesCount,_that.loansCount,_that.contactsCount,_that.authorsCount,_that.tagsCount,_that.collectionsCount,_that.peersCount,_that.salesCount,_that.coversCount,_that.manifestJson);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String archivePath,  PlatformInt64 archiveSizeBytes,  bool identityIncluded,  String exportedAt,  String libraryUuid,  PlatformInt64 schemaVersion,  String formatVersion,  PlatformInt64 booksCount,  PlatformInt64 copiesCount,  PlatformInt64 loansCount,  PlatformInt64 contactsCount,  PlatformInt64 authorsCount,  PlatformInt64 tagsCount,  PlatformInt64 collectionsCount,  PlatformInt64 peersCount,  PlatformInt64 salesCount,  PlatformInt64 coversCount,  String manifestJson)?  $default,) {final _that = this;
switch (_that) {
case _FrbBackupSummary() when $default != null:
return $default(_that.archivePath,_that.archiveSizeBytes,_that.identityIncluded,_that.exportedAt,_that.libraryUuid,_that.schemaVersion,_that.formatVersion,_that.booksCount,_that.copiesCount,_that.loansCount,_that.contactsCount,_that.authorsCount,_that.tagsCount,_that.collectionsCount,_that.peersCount,_that.salesCount,_that.coversCount,_that.manifestJson);case _:
  return null;

}
}

}

/// @nodoc


class _FrbBackupSummary implements FrbBackupSummary {
  const _FrbBackupSummary({required this.archivePath, required this.archiveSizeBytes, required this.identityIncluded, required this.exportedAt, required this.libraryUuid, required this.schemaVersion, required this.formatVersion, required this.booksCount, required this.copiesCount, required this.loansCount, required this.contactsCount, required this.authorsCount, required this.tagsCount, required this.collectionsCount, required this.peersCount, required this.salesCount, required this.coversCount, required this.manifestJson});
  

@override final  String archivePath;
@override final  PlatformInt64 archiveSizeBytes;
@override final  bool identityIncluded;
@override final  String exportedAt;
@override final  String libraryUuid;
@override final  PlatformInt64 schemaVersion;
@override final  String formatVersion;
@override final  PlatformInt64 booksCount;
@override final  PlatformInt64 copiesCount;
@override final  PlatformInt64 loansCount;
@override final  PlatformInt64 contactsCount;
@override final  PlatformInt64 authorsCount;
@override final  PlatformInt64 tagsCount;
@override final  PlatformInt64 collectionsCount;
@override final  PlatformInt64 peersCount;
@override final  PlatformInt64 salesCount;
@override final  PlatformInt64 coversCount;
@override final  String manifestJson;

/// Create a copy of FrbBackupSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbBackupSummaryCopyWith<_FrbBackupSummary> get copyWith => __$FrbBackupSummaryCopyWithImpl<_FrbBackupSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbBackupSummary&&(identical(other.archivePath, archivePath) || other.archivePath == archivePath)&&(identical(other.archiveSizeBytes, archiveSizeBytes) || other.archiveSizeBytes == archiveSizeBytes)&&(identical(other.identityIncluded, identityIncluded) || other.identityIncluded == identityIncluded)&&(identical(other.exportedAt, exportedAt) || other.exportedAt == exportedAt)&&(identical(other.libraryUuid, libraryUuid) || other.libraryUuid == libraryUuid)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.formatVersion, formatVersion) || other.formatVersion == formatVersion)&&(identical(other.booksCount, booksCount) || other.booksCount == booksCount)&&(identical(other.copiesCount, copiesCount) || other.copiesCount == copiesCount)&&(identical(other.loansCount, loansCount) || other.loansCount == loansCount)&&(identical(other.contactsCount, contactsCount) || other.contactsCount == contactsCount)&&(identical(other.authorsCount, authorsCount) || other.authorsCount == authorsCount)&&(identical(other.tagsCount, tagsCount) || other.tagsCount == tagsCount)&&(identical(other.collectionsCount, collectionsCount) || other.collectionsCount == collectionsCount)&&(identical(other.peersCount, peersCount) || other.peersCount == peersCount)&&(identical(other.salesCount, salesCount) || other.salesCount == salesCount)&&(identical(other.coversCount, coversCount) || other.coversCount == coversCount)&&(identical(other.manifestJson, manifestJson) || other.manifestJson == manifestJson));
}


@override
int get hashCode => Object.hash(runtimeType,archivePath,archiveSizeBytes,identityIncluded,exportedAt,libraryUuid,schemaVersion,formatVersion,booksCount,copiesCount,loansCount,contactsCount,authorsCount,tagsCount,collectionsCount,peersCount,salesCount,coversCount,manifestJson);

@override
String toString() {
  return 'FrbBackupSummary(archivePath: $archivePath, archiveSizeBytes: $archiveSizeBytes, identityIncluded: $identityIncluded, exportedAt: $exportedAt, libraryUuid: $libraryUuid, schemaVersion: $schemaVersion, formatVersion: $formatVersion, booksCount: $booksCount, copiesCount: $copiesCount, loansCount: $loansCount, contactsCount: $contactsCount, authorsCount: $authorsCount, tagsCount: $tagsCount, collectionsCount: $collectionsCount, peersCount: $peersCount, salesCount: $salesCount, coversCount: $coversCount, manifestJson: $manifestJson)';
}


}

/// @nodoc
abstract mixin class _$FrbBackupSummaryCopyWith<$Res> implements $FrbBackupSummaryCopyWith<$Res> {
  factory _$FrbBackupSummaryCopyWith(_FrbBackupSummary value, $Res Function(_FrbBackupSummary) _then) = __$FrbBackupSummaryCopyWithImpl;
@override @useResult
$Res call({
 String archivePath, PlatformInt64 archiveSizeBytes, bool identityIncluded, String exportedAt, String libraryUuid, PlatformInt64 schemaVersion, String formatVersion, PlatformInt64 booksCount, PlatformInt64 copiesCount, PlatformInt64 loansCount, PlatformInt64 contactsCount, PlatformInt64 authorsCount, PlatformInt64 tagsCount, PlatformInt64 collectionsCount, PlatformInt64 peersCount, PlatformInt64 salesCount, PlatformInt64 coversCount, String manifestJson
});




}
/// @nodoc
class __$FrbBackupSummaryCopyWithImpl<$Res>
    implements _$FrbBackupSummaryCopyWith<$Res> {
  __$FrbBackupSummaryCopyWithImpl(this._self, this._then);

  final _FrbBackupSummary _self;
  final $Res Function(_FrbBackupSummary) _then;

/// Create a copy of FrbBackupSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? archivePath = null,Object? archiveSizeBytes = null,Object? identityIncluded = null,Object? exportedAt = null,Object? libraryUuid = null,Object? schemaVersion = null,Object? formatVersion = null,Object? booksCount = null,Object? copiesCount = null,Object? loansCount = null,Object? contactsCount = null,Object? authorsCount = null,Object? tagsCount = null,Object? collectionsCount = null,Object? peersCount = null,Object? salesCount = null,Object? coversCount = null,Object? manifestJson = null,}) {
  return _then(_FrbBackupSummary(
archivePath: null == archivePath ? _self.archivePath : archivePath // ignore: cast_nullable_to_non_nullable
as String,archiveSizeBytes: null == archiveSizeBytes ? _self.archiveSizeBytes : archiveSizeBytes // ignore: cast_nullable_to_non_nullable
as PlatformInt64,identityIncluded: null == identityIncluded ? _self.identityIncluded : identityIncluded // ignore: cast_nullable_to_non_nullable
as bool,exportedAt: null == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as String,libraryUuid: null == libraryUuid ? _self.libraryUuid : libraryUuid // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as PlatformInt64,formatVersion: null == formatVersion ? _self.formatVersion : formatVersion // ignore: cast_nullable_to_non_nullable
as String,booksCount: null == booksCount ? _self.booksCount : booksCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,copiesCount: null == copiesCount ? _self.copiesCount : copiesCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,loansCount: null == loansCount ? _self.loansCount : loansCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,contactsCount: null == contactsCount ? _self.contactsCount : contactsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,authorsCount: null == authorsCount ? _self.authorsCount : authorsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,tagsCount: null == tagsCount ? _self.tagsCount : tagsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,collectionsCount: null == collectionsCount ? _self.collectionsCount : collectionsCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,peersCount: null == peersCount ? _self.peersCount : peersCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,salesCount: null == salesCount ? _self.salesCount : salesCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,coversCount: null == coversCount ? _self.coversCount : coversCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,manifestJson: null == manifestJson ? _self.manifestJson : manifestJson // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$FrbBook {

 String? get id; String get title; String? get author; String? get isbn; String? get summary; String? get publisher; int? get publicationYear; String? get coverUrl; String? get largeCoverUrl; String? get readingStatus; int? get shelfPosition; int? get userRating; String? get subjects; String? get createdAt; String? get updatedAt; String? get finishedReadingAt; String? get startedReadingAt; bool get owned; double? get price; List<String>? get digitalFormats; bool get private; int? get pageCount; String? get addedAt; String? get hubCoverUploadFailedAt; bool? get isBorrowed; bool? get isLent; bool? get wanted; List<String>? get wishedBy;
/// Create a copy of FrbBook
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbBookCopyWith<FrbBook> get copyWith => _$FrbBookCopyWithImpl<FrbBook>(this as FrbBook, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbBook&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.publisher, publisher) || other.publisher == publisher)&&(identical(other.publicationYear, publicationYear) || other.publicationYear == publicationYear)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.largeCoverUrl, largeCoverUrl) || other.largeCoverUrl == largeCoverUrl)&&(identical(other.readingStatus, readingStatus) || other.readingStatus == readingStatus)&&(identical(other.shelfPosition, shelfPosition) || other.shelfPosition == shelfPosition)&&(identical(other.userRating, userRating) || other.userRating == userRating)&&(identical(other.subjects, subjects) || other.subjects == subjects)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.finishedReadingAt, finishedReadingAt) || other.finishedReadingAt == finishedReadingAt)&&(identical(other.startedReadingAt, startedReadingAt) || other.startedReadingAt == startedReadingAt)&&(identical(other.owned, owned) || other.owned == owned)&&(identical(other.price, price) || other.price == price)&&const DeepCollectionEquality().equals(other.digitalFormats, digitalFormats)&&(identical(other.private, private) || other.private == private)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt)&&(identical(other.hubCoverUploadFailedAt, hubCoverUploadFailedAt) || other.hubCoverUploadFailedAt == hubCoverUploadFailedAt)&&(identical(other.isBorrowed, isBorrowed) || other.isBorrowed == isBorrowed)&&(identical(other.isLent, isLent) || other.isLent == isLent)&&(identical(other.wanted, wanted) || other.wanted == wanted)&&const DeepCollectionEquality().equals(other.wishedBy, wishedBy));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,title,author,isbn,summary,publisher,publicationYear,coverUrl,largeCoverUrl,readingStatus,shelfPosition,userRating,subjects,createdAt,updatedAt,finishedReadingAt,startedReadingAt,owned,price,const DeepCollectionEquality().hash(digitalFormats),private,pageCount,addedAt,hubCoverUploadFailedAt,isBorrowed,isLent,wanted,const DeepCollectionEquality().hash(wishedBy)]);

@override
String toString() {
  return 'FrbBook(id: $id, title: $title, author: $author, isbn: $isbn, summary: $summary, publisher: $publisher, publicationYear: $publicationYear, coverUrl: $coverUrl, largeCoverUrl: $largeCoverUrl, readingStatus: $readingStatus, shelfPosition: $shelfPosition, userRating: $userRating, subjects: $subjects, createdAt: $createdAt, updatedAt: $updatedAt, finishedReadingAt: $finishedReadingAt, startedReadingAt: $startedReadingAt, owned: $owned, price: $price, digitalFormats: $digitalFormats, private: $private, pageCount: $pageCount, addedAt: $addedAt, hubCoverUploadFailedAt: $hubCoverUploadFailedAt, isBorrowed: $isBorrowed, isLent: $isLent, wanted: $wanted, wishedBy: $wishedBy)';
}


}

/// @nodoc
abstract mixin class $FrbBookCopyWith<$Res>  {
  factory $FrbBookCopyWith(FrbBook value, $Res Function(FrbBook) _then) = _$FrbBookCopyWithImpl;
@useResult
$Res call({
 String? id, String title, String? author, String? isbn, String? summary, String? publisher, int? publicationYear, String? coverUrl, String? largeCoverUrl, String? readingStatus, int? shelfPosition, int? userRating, String? subjects, String? createdAt, String? updatedAt, String? finishedReadingAt, String? startedReadingAt, bool owned, double? price, List<String>? digitalFormats, bool private, int? pageCount, String? addedAt, String? hubCoverUploadFailedAt, bool? isBorrowed, bool? isLent, bool? wanted, List<String>? wishedBy
});




}
/// @nodoc
class _$FrbBookCopyWithImpl<$Res>
    implements $FrbBookCopyWith<$Res> {
  _$FrbBookCopyWithImpl(this._self, this._then);

  final FrbBook _self;
  final $Res Function(FrbBook) _then;

/// Create a copy of FrbBook
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? title = null,Object? author = freezed,Object? isbn = freezed,Object? summary = freezed,Object? publisher = freezed,Object? publicationYear = freezed,Object? coverUrl = freezed,Object? largeCoverUrl = freezed,Object? readingStatus = freezed,Object? shelfPosition = freezed,Object? userRating = freezed,Object? subjects = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? finishedReadingAt = freezed,Object? startedReadingAt = freezed,Object? owned = null,Object? price = freezed,Object? digitalFormats = freezed,Object? private = null,Object? pageCount = freezed,Object? addedAt = freezed,Object? hubCoverUploadFailedAt = freezed,Object? isBorrowed = freezed,Object? isLent = freezed,Object? wanted = freezed,Object? wishedBy = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,isbn: freezed == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,publisher: freezed == publisher ? _self.publisher : publisher // ignore: cast_nullable_to_non_nullable
as String?,publicationYear: freezed == publicationYear ? _self.publicationYear : publicationYear // ignore: cast_nullable_to_non_nullable
as int?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,largeCoverUrl: freezed == largeCoverUrl ? _self.largeCoverUrl : largeCoverUrl // ignore: cast_nullable_to_non_nullable
as String?,readingStatus: freezed == readingStatus ? _self.readingStatus : readingStatus // ignore: cast_nullable_to_non_nullable
as String?,shelfPosition: freezed == shelfPosition ? _self.shelfPosition : shelfPosition // ignore: cast_nullable_to_non_nullable
as int?,userRating: freezed == userRating ? _self.userRating : userRating // ignore: cast_nullable_to_non_nullable
as int?,subjects: freezed == subjects ? _self.subjects : subjects // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,finishedReadingAt: freezed == finishedReadingAt ? _self.finishedReadingAt : finishedReadingAt // ignore: cast_nullable_to_non_nullable
as String?,startedReadingAt: freezed == startedReadingAt ? _self.startedReadingAt : startedReadingAt // ignore: cast_nullable_to_non_nullable
as String?,owned: null == owned ? _self.owned : owned // ignore: cast_nullable_to_non_nullable
as bool,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double?,digitalFormats: freezed == digitalFormats ? _self.digitalFormats : digitalFormats // ignore: cast_nullable_to_non_nullable
as List<String>?,private: null == private ? _self.private : private // ignore: cast_nullable_to_non_nullable
as bool,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as String?,hubCoverUploadFailedAt: freezed == hubCoverUploadFailedAt ? _self.hubCoverUploadFailedAt : hubCoverUploadFailedAt // ignore: cast_nullable_to_non_nullable
as String?,isBorrowed: freezed == isBorrowed ? _self.isBorrowed : isBorrowed // ignore: cast_nullable_to_non_nullable
as bool?,isLent: freezed == isLent ? _self.isLent : isLent // ignore: cast_nullable_to_non_nullable
as bool?,wanted: freezed == wanted ? _self.wanted : wanted // ignore: cast_nullable_to_non_nullable
as bool?,wishedBy: freezed == wishedBy ? _self.wishedBy : wishedBy // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbBook].
extension FrbBookPatterns on FrbBook {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbBook value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbBook() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbBook value)  $default,){
final _that = this;
switch (_that) {
case _FrbBook():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbBook value)?  $default,){
final _that = this;
switch (_that) {
case _FrbBook() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String title,  String? author,  String? isbn,  String? summary,  String? publisher,  int? publicationYear,  String? coverUrl,  String? largeCoverUrl,  String? readingStatus,  int? shelfPosition,  int? userRating,  String? subjects,  String? createdAt,  String? updatedAt,  String? finishedReadingAt,  String? startedReadingAt,  bool owned,  double? price,  List<String>? digitalFormats,  bool private,  int? pageCount,  String? addedAt,  String? hubCoverUploadFailedAt,  bool? isBorrowed,  bool? isLent,  bool? wanted,  List<String>? wishedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbBook() when $default != null:
return $default(_that.id,_that.title,_that.author,_that.isbn,_that.summary,_that.publisher,_that.publicationYear,_that.coverUrl,_that.largeCoverUrl,_that.readingStatus,_that.shelfPosition,_that.userRating,_that.subjects,_that.createdAt,_that.updatedAt,_that.finishedReadingAt,_that.startedReadingAt,_that.owned,_that.price,_that.digitalFormats,_that.private,_that.pageCount,_that.addedAt,_that.hubCoverUploadFailedAt,_that.isBorrowed,_that.isLent,_that.wanted,_that.wishedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String title,  String? author,  String? isbn,  String? summary,  String? publisher,  int? publicationYear,  String? coverUrl,  String? largeCoverUrl,  String? readingStatus,  int? shelfPosition,  int? userRating,  String? subjects,  String? createdAt,  String? updatedAt,  String? finishedReadingAt,  String? startedReadingAt,  bool owned,  double? price,  List<String>? digitalFormats,  bool private,  int? pageCount,  String? addedAt,  String? hubCoverUploadFailedAt,  bool? isBorrowed,  bool? isLent,  bool? wanted,  List<String>? wishedBy)  $default,) {final _that = this;
switch (_that) {
case _FrbBook():
return $default(_that.id,_that.title,_that.author,_that.isbn,_that.summary,_that.publisher,_that.publicationYear,_that.coverUrl,_that.largeCoverUrl,_that.readingStatus,_that.shelfPosition,_that.userRating,_that.subjects,_that.createdAt,_that.updatedAt,_that.finishedReadingAt,_that.startedReadingAt,_that.owned,_that.price,_that.digitalFormats,_that.private,_that.pageCount,_that.addedAt,_that.hubCoverUploadFailedAt,_that.isBorrowed,_that.isLent,_that.wanted,_that.wishedBy);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String title,  String? author,  String? isbn,  String? summary,  String? publisher,  int? publicationYear,  String? coverUrl,  String? largeCoverUrl,  String? readingStatus,  int? shelfPosition,  int? userRating,  String? subjects,  String? createdAt,  String? updatedAt,  String? finishedReadingAt,  String? startedReadingAt,  bool owned,  double? price,  List<String>? digitalFormats,  bool private,  int? pageCount,  String? addedAt,  String? hubCoverUploadFailedAt,  bool? isBorrowed,  bool? isLent,  bool? wanted,  List<String>? wishedBy)?  $default,) {final _that = this;
switch (_that) {
case _FrbBook() when $default != null:
return $default(_that.id,_that.title,_that.author,_that.isbn,_that.summary,_that.publisher,_that.publicationYear,_that.coverUrl,_that.largeCoverUrl,_that.readingStatus,_that.shelfPosition,_that.userRating,_that.subjects,_that.createdAt,_that.updatedAt,_that.finishedReadingAt,_that.startedReadingAt,_that.owned,_that.price,_that.digitalFormats,_that.private,_that.pageCount,_that.addedAt,_that.hubCoverUploadFailedAt,_that.isBorrowed,_that.isLent,_that.wanted,_that.wishedBy);case _:
  return null;

}
}

}

/// @nodoc


class _FrbBook implements FrbBook {
  const _FrbBook({this.id, required this.title, this.author, this.isbn, this.summary, this.publisher, this.publicationYear, this.coverUrl, this.largeCoverUrl, this.readingStatus, this.shelfPosition, this.userRating, this.subjects, this.createdAt, this.updatedAt, this.finishedReadingAt, this.startedReadingAt, required this.owned, this.price, final  List<String>? digitalFormats, required this.private, this.pageCount, this.addedAt, this.hubCoverUploadFailedAt, this.isBorrowed, this.isLent, this.wanted, final  List<String>? wishedBy}): _digitalFormats = digitalFormats,_wishedBy = wishedBy;
  

@override final  String? id;
@override final  String title;
@override final  String? author;
@override final  String? isbn;
@override final  String? summary;
@override final  String? publisher;
@override final  int? publicationYear;
@override final  String? coverUrl;
@override final  String? largeCoverUrl;
@override final  String? readingStatus;
@override final  int? shelfPosition;
@override final  int? userRating;
@override final  String? subjects;
@override final  String? createdAt;
@override final  String? updatedAt;
@override final  String? finishedReadingAt;
@override final  String? startedReadingAt;
@override final  bool owned;
@override final  double? price;
 final  List<String>? _digitalFormats;
@override List<String>? get digitalFormats {
  final value = _digitalFormats;
  if (value == null) return null;
  if (_digitalFormats is EqualUnmodifiableListView) return _digitalFormats;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  bool private;
@override final  int? pageCount;
@override final  String? addedAt;
@override final  String? hubCoverUploadFailedAt;
@override final  bool? isBorrowed;
@override final  bool? isLent;
@override final  bool? wanted;
 final  List<String>? _wishedBy;
@override List<String>? get wishedBy {
  final value = _wishedBy;
  if (value == null) return null;
  if (_wishedBy is EqualUnmodifiableListView) return _wishedBy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of FrbBook
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbBookCopyWith<_FrbBook> get copyWith => __$FrbBookCopyWithImpl<_FrbBook>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbBook&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.publisher, publisher) || other.publisher == publisher)&&(identical(other.publicationYear, publicationYear) || other.publicationYear == publicationYear)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.largeCoverUrl, largeCoverUrl) || other.largeCoverUrl == largeCoverUrl)&&(identical(other.readingStatus, readingStatus) || other.readingStatus == readingStatus)&&(identical(other.shelfPosition, shelfPosition) || other.shelfPosition == shelfPosition)&&(identical(other.userRating, userRating) || other.userRating == userRating)&&(identical(other.subjects, subjects) || other.subjects == subjects)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.finishedReadingAt, finishedReadingAt) || other.finishedReadingAt == finishedReadingAt)&&(identical(other.startedReadingAt, startedReadingAt) || other.startedReadingAt == startedReadingAt)&&(identical(other.owned, owned) || other.owned == owned)&&(identical(other.price, price) || other.price == price)&&const DeepCollectionEquality().equals(other._digitalFormats, _digitalFormats)&&(identical(other.private, private) || other.private == private)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt)&&(identical(other.hubCoverUploadFailedAt, hubCoverUploadFailedAt) || other.hubCoverUploadFailedAt == hubCoverUploadFailedAt)&&(identical(other.isBorrowed, isBorrowed) || other.isBorrowed == isBorrowed)&&(identical(other.isLent, isLent) || other.isLent == isLent)&&(identical(other.wanted, wanted) || other.wanted == wanted)&&const DeepCollectionEquality().equals(other._wishedBy, _wishedBy));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,title,author,isbn,summary,publisher,publicationYear,coverUrl,largeCoverUrl,readingStatus,shelfPosition,userRating,subjects,createdAt,updatedAt,finishedReadingAt,startedReadingAt,owned,price,const DeepCollectionEquality().hash(_digitalFormats),private,pageCount,addedAt,hubCoverUploadFailedAt,isBorrowed,isLent,wanted,const DeepCollectionEquality().hash(_wishedBy)]);

@override
String toString() {
  return 'FrbBook(id: $id, title: $title, author: $author, isbn: $isbn, summary: $summary, publisher: $publisher, publicationYear: $publicationYear, coverUrl: $coverUrl, largeCoverUrl: $largeCoverUrl, readingStatus: $readingStatus, shelfPosition: $shelfPosition, userRating: $userRating, subjects: $subjects, createdAt: $createdAt, updatedAt: $updatedAt, finishedReadingAt: $finishedReadingAt, startedReadingAt: $startedReadingAt, owned: $owned, price: $price, digitalFormats: $digitalFormats, private: $private, pageCount: $pageCount, addedAt: $addedAt, hubCoverUploadFailedAt: $hubCoverUploadFailedAt, isBorrowed: $isBorrowed, isLent: $isLent, wanted: $wanted, wishedBy: $wishedBy)';
}


}

/// @nodoc
abstract mixin class _$FrbBookCopyWith<$Res> implements $FrbBookCopyWith<$Res> {
  factory _$FrbBookCopyWith(_FrbBook value, $Res Function(_FrbBook) _then) = __$FrbBookCopyWithImpl;
@override @useResult
$Res call({
 String? id, String title, String? author, String? isbn, String? summary, String? publisher, int? publicationYear, String? coverUrl, String? largeCoverUrl, String? readingStatus, int? shelfPosition, int? userRating, String? subjects, String? createdAt, String? updatedAt, String? finishedReadingAt, String? startedReadingAt, bool owned, double? price, List<String>? digitalFormats, bool private, int? pageCount, String? addedAt, String? hubCoverUploadFailedAt, bool? isBorrowed, bool? isLent, bool? wanted, List<String>? wishedBy
});




}
/// @nodoc
class __$FrbBookCopyWithImpl<$Res>
    implements _$FrbBookCopyWith<$Res> {
  __$FrbBookCopyWithImpl(this._self, this._then);

  final _FrbBook _self;
  final $Res Function(_FrbBook) _then;

/// Create a copy of FrbBook
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? title = null,Object? author = freezed,Object? isbn = freezed,Object? summary = freezed,Object? publisher = freezed,Object? publicationYear = freezed,Object? coverUrl = freezed,Object? largeCoverUrl = freezed,Object? readingStatus = freezed,Object? shelfPosition = freezed,Object? userRating = freezed,Object? subjects = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? finishedReadingAt = freezed,Object? startedReadingAt = freezed,Object? owned = null,Object? price = freezed,Object? digitalFormats = freezed,Object? private = null,Object? pageCount = freezed,Object? addedAt = freezed,Object? hubCoverUploadFailedAt = freezed,Object? isBorrowed = freezed,Object? isLent = freezed,Object? wanted = freezed,Object? wishedBy = freezed,}) {
  return _then(_FrbBook(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,isbn: freezed == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,publisher: freezed == publisher ? _self.publisher : publisher // ignore: cast_nullable_to_non_nullable
as String?,publicationYear: freezed == publicationYear ? _self.publicationYear : publicationYear // ignore: cast_nullable_to_non_nullable
as int?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,largeCoverUrl: freezed == largeCoverUrl ? _self.largeCoverUrl : largeCoverUrl // ignore: cast_nullable_to_non_nullable
as String?,readingStatus: freezed == readingStatus ? _self.readingStatus : readingStatus // ignore: cast_nullable_to_non_nullable
as String?,shelfPosition: freezed == shelfPosition ? _self.shelfPosition : shelfPosition // ignore: cast_nullable_to_non_nullable
as int?,userRating: freezed == userRating ? _self.userRating : userRating // ignore: cast_nullable_to_non_nullable
as int?,subjects: freezed == subjects ? _self.subjects : subjects // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,finishedReadingAt: freezed == finishedReadingAt ? _self.finishedReadingAt : finishedReadingAt // ignore: cast_nullable_to_non_nullable
as String?,startedReadingAt: freezed == startedReadingAt ? _self.startedReadingAt : startedReadingAt // ignore: cast_nullable_to_non_nullable
as String?,owned: null == owned ? _self.owned : owned // ignore: cast_nullable_to_non_nullable
as bool,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double?,digitalFormats: freezed == digitalFormats ? _self._digitalFormats : digitalFormats // ignore: cast_nullable_to_non_nullable
as List<String>?,private: null == private ? _self.private : private // ignore: cast_nullable_to_non_nullable
as bool,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as String?,hubCoverUploadFailedAt: freezed == hubCoverUploadFailedAt ? _self.hubCoverUploadFailedAt : hubCoverUploadFailedAt // ignore: cast_nullable_to_non_nullable
as String?,isBorrowed: freezed == isBorrowed ? _self.isBorrowed : isBorrowed // ignore: cast_nullable_to_non_nullable
as bool?,isLent: freezed == isLent ? _self.isLent : isLent // ignore: cast_nullable_to_non_nullable
as bool?,wanted: freezed == wanted ? _self.wanted : wanted // ignore: cast_nullable_to_non_nullable
as bool?,wishedBy: freezed == wishedBy ? _self._wishedBy : wishedBy // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}


}

/// @nodoc
mixin _$FrbBookFill {

 String get batchId; List<String> get fields;
/// Create a copy of FrbBookFill
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbBookFillCopyWith<FrbBookFill> get copyWith => _$FrbBookFillCopyWithImpl<FrbBookFill>(this as FrbBookFill, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbBookFill&&(identical(other.batchId, batchId) || other.batchId == batchId)&&const DeepCollectionEquality().equals(other.fields, fields));
}


@override
int get hashCode => Object.hash(runtimeType,batchId,const DeepCollectionEquality().hash(fields));

@override
String toString() {
  return 'FrbBookFill(batchId: $batchId, fields: $fields)';
}


}

/// @nodoc
abstract mixin class $FrbBookFillCopyWith<$Res>  {
  factory $FrbBookFillCopyWith(FrbBookFill value, $Res Function(FrbBookFill) _then) = _$FrbBookFillCopyWithImpl;
@useResult
$Res call({
 String batchId, List<String> fields
});




}
/// @nodoc
class _$FrbBookFillCopyWithImpl<$Res>
    implements $FrbBookFillCopyWith<$Res> {
  _$FrbBookFillCopyWithImpl(this._self, this._then);

  final FrbBookFill _self;
  final $Res Function(FrbBookFill) _then;

/// Create a copy of FrbBookFill
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? batchId = null,Object? fields = null,}) {
  return _then(_self.copyWith(
batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as String,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbBookFill].
extension FrbBookFillPatterns on FrbBookFill {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbBookFill value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbBookFill() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbBookFill value)  $default,){
final _that = this;
switch (_that) {
case _FrbBookFill():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbBookFill value)?  $default,){
final _that = this;
switch (_that) {
case _FrbBookFill() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String batchId,  List<String> fields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbBookFill() when $default != null:
return $default(_that.batchId,_that.fields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String batchId,  List<String> fields)  $default,) {final _that = this;
switch (_that) {
case _FrbBookFill():
return $default(_that.batchId,_that.fields);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String batchId,  List<String> fields)?  $default,) {final _that = this;
switch (_that) {
case _FrbBookFill() when $default != null:
return $default(_that.batchId,_that.fields);case _:
  return null;

}
}

}

/// @nodoc


class _FrbBookFill implements FrbBookFill {
  const _FrbBookFill({required this.batchId, required final  List<String> fields}): _fields = fields;
  

@override final  String batchId;
 final  List<String> _fields;
@override List<String> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}


/// Create a copy of FrbBookFill
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbBookFillCopyWith<_FrbBookFill> get copyWith => __$FrbBookFillCopyWithImpl<_FrbBookFill>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbBookFill&&(identical(other.batchId, batchId) || other.batchId == batchId)&&const DeepCollectionEquality().equals(other._fields, _fields));
}


@override
int get hashCode => Object.hash(runtimeType,batchId,const DeepCollectionEquality().hash(_fields));

@override
String toString() {
  return 'FrbBookFill(batchId: $batchId, fields: $fields)';
}


}

/// @nodoc
abstract mixin class _$FrbBookFillCopyWith<$Res> implements $FrbBookFillCopyWith<$Res> {
  factory _$FrbBookFillCopyWith(_FrbBookFill value, $Res Function(_FrbBookFill) _then) = __$FrbBookFillCopyWithImpl;
@override @useResult
$Res call({
 String batchId, List<String> fields
});




}
/// @nodoc
class __$FrbBookFillCopyWithImpl<$Res>
    implements _$FrbBookFillCopyWith<$Res> {
  __$FrbBookFillCopyWithImpl(this._self, this._then);

  final _FrbBookFill _self;
  final $Res Function(_FrbBookFill) _then;

/// Create a copy of FrbBookFill
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? batchId = null,Object? fields = null,}) {
  return _then(_FrbBookFill(
batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as String,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
mixin _$FrbBookMetadata {

 String? get title; String? get author; String? get publisher; String? get publicationYear; String? get coverUrl; String? get summary; int? get pageCount;
/// Create a copy of FrbBookMetadata
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbBookMetadataCopyWith<FrbBookMetadata> get copyWith => _$FrbBookMetadataCopyWithImpl<FrbBookMetadata>(this as FrbBookMetadata, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbBookMetadata&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.publisher, publisher) || other.publisher == publisher)&&(identical(other.publicationYear, publicationYear) || other.publicationYear == publicationYear)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount));
}


@override
int get hashCode => Object.hash(runtimeType,title,author,publisher,publicationYear,coverUrl,summary,pageCount);

@override
String toString() {
  return 'FrbBookMetadata(title: $title, author: $author, publisher: $publisher, publicationYear: $publicationYear, coverUrl: $coverUrl, summary: $summary, pageCount: $pageCount)';
}


}

/// @nodoc
abstract mixin class $FrbBookMetadataCopyWith<$Res>  {
  factory $FrbBookMetadataCopyWith(FrbBookMetadata value, $Res Function(FrbBookMetadata) _then) = _$FrbBookMetadataCopyWithImpl;
@useResult
$Res call({
 String? title, String? author, String? publisher, String? publicationYear, String? coverUrl, String? summary, int? pageCount
});




}
/// @nodoc
class _$FrbBookMetadataCopyWithImpl<$Res>
    implements $FrbBookMetadataCopyWith<$Res> {
  _$FrbBookMetadataCopyWithImpl(this._self, this._then);

  final FrbBookMetadata _self;
  final $Res Function(FrbBookMetadata) _then;

/// Create a copy of FrbBookMetadata
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? author = freezed,Object? publisher = freezed,Object? publicationYear = freezed,Object? coverUrl = freezed,Object? summary = freezed,Object? pageCount = freezed,}) {
  return _then(_self.copyWith(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,publisher: freezed == publisher ? _self.publisher : publisher // ignore: cast_nullable_to_non_nullable
as String?,publicationYear: freezed == publicationYear ? _self.publicationYear : publicationYear // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbBookMetadata].
extension FrbBookMetadataPatterns on FrbBookMetadata {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbBookMetadata value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbBookMetadata() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbBookMetadata value)  $default,){
final _that = this;
switch (_that) {
case _FrbBookMetadata():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbBookMetadata value)?  $default,){
final _that = this;
switch (_that) {
case _FrbBookMetadata() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? title,  String? author,  String? publisher,  String? publicationYear,  String? coverUrl,  String? summary,  int? pageCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbBookMetadata() when $default != null:
return $default(_that.title,_that.author,_that.publisher,_that.publicationYear,_that.coverUrl,_that.summary,_that.pageCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? title,  String? author,  String? publisher,  String? publicationYear,  String? coverUrl,  String? summary,  int? pageCount)  $default,) {final _that = this;
switch (_that) {
case _FrbBookMetadata():
return $default(_that.title,_that.author,_that.publisher,_that.publicationYear,_that.coverUrl,_that.summary,_that.pageCount);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? title,  String? author,  String? publisher,  String? publicationYear,  String? coverUrl,  String? summary,  int? pageCount)?  $default,) {final _that = this;
switch (_that) {
case _FrbBookMetadata() when $default != null:
return $default(_that.title,_that.author,_that.publisher,_that.publicationYear,_that.coverUrl,_that.summary,_that.pageCount);case _:
  return null;

}
}

}

/// @nodoc


class _FrbBookMetadata implements FrbBookMetadata {
  const _FrbBookMetadata({this.title, this.author, this.publisher, this.publicationYear, this.coverUrl, this.summary, this.pageCount});
  

@override final  String? title;
@override final  String? author;
@override final  String? publisher;
@override final  String? publicationYear;
@override final  String? coverUrl;
@override final  String? summary;
@override final  int? pageCount;

/// Create a copy of FrbBookMetadata
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbBookMetadataCopyWith<_FrbBookMetadata> get copyWith => __$FrbBookMetadataCopyWithImpl<_FrbBookMetadata>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbBookMetadata&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.publisher, publisher) || other.publisher == publisher)&&(identical(other.publicationYear, publicationYear) || other.publicationYear == publicationYear)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount));
}


@override
int get hashCode => Object.hash(runtimeType,title,author,publisher,publicationYear,coverUrl,summary,pageCount);

@override
String toString() {
  return 'FrbBookMetadata(title: $title, author: $author, publisher: $publisher, publicationYear: $publicationYear, coverUrl: $coverUrl, summary: $summary, pageCount: $pageCount)';
}


}

/// @nodoc
abstract mixin class _$FrbBookMetadataCopyWith<$Res> implements $FrbBookMetadataCopyWith<$Res> {
  factory _$FrbBookMetadataCopyWith(_FrbBookMetadata value, $Res Function(_FrbBookMetadata) _then) = __$FrbBookMetadataCopyWithImpl;
@override @useResult
$Res call({
 String? title, String? author, String? publisher, String? publicationYear, String? coverUrl, String? summary, int? pageCount
});




}
/// @nodoc
class __$FrbBookMetadataCopyWithImpl<$Res>
    implements _$FrbBookMetadataCopyWith<$Res> {
  __$FrbBookMetadataCopyWithImpl(this._self, this._then);

  final _FrbBookMetadata _self;
  final $Res Function(_FrbBookMetadata) _then;

/// Create a copy of FrbBookMetadata
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? author = freezed,Object? publisher = freezed,Object? publicationYear = freezed,Object? coverUrl = freezed,Object? summary = freezed,Object? pageCount = freezed,}) {
  return _then(_FrbBookMetadata(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,publisher: freezed == publisher ? _self.publisher : publisher // ignore: cast_nullable_to_non_nullable
as String?,publicationYear: freezed == publicationYear ? _self.publicationYear : publicationYear // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$FrbCatalogChangedEvent {

 String get peerLibraryUuid; int get peerId; bool get deltaApplied;
/// Create a copy of FrbCatalogChangedEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbCatalogChangedEventCopyWith<FrbCatalogChangedEvent> get copyWith => _$FrbCatalogChangedEventCopyWithImpl<FrbCatalogChangedEvent>(this as FrbCatalogChangedEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbCatalogChangedEvent&&(identical(other.peerLibraryUuid, peerLibraryUuid) || other.peerLibraryUuid == peerLibraryUuid)&&(identical(other.peerId, peerId) || other.peerId == peerId)&&(identical(other.deltaApplied, deltaApplied) || other.deltaApplied == deltaApplied));
}


@override
int get hashCode => Object.hash(runtimeType,peerLibraryUuid,peerId,deltaApplied);

@override
String toString() {
  return 'FrbCatalogChangedEvent(peerLibraryUuid: $peerLibraryUuid, peerId: $peerId, deltaApplied: $deltaApplied)';
}


}

/// @nodoc
abstract mixin class $FrbCatalogChangedEventCopyWith<$Res>  {
  factory $FrbCatalogChangedEventCopyWith(FrbCatalogChangedEvent value, $Res Function(FrbCatalogChangedEvent) _then) = _$FrbCatalogChangedEventCopyWithImpl;
@useResult
$Res call({
 String peerLibraryUuid, int peerId, bool deltaApplied
});




}
/// @nodoc
class _$FrbCatalogChangedEventCopyWithImpl<$Res>
    implements $FrbCatalogChangedEventCopyWith<$Res> {
  _$FrbCatalogChangedEventCopyWithImpl(this._self, this._then);

  final FrbCatalogChangedEvent _self;
  final $Res Function(FrbCatalogChangedEvent) _then;

/// Create a copy of FrbCatalogChangedEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? peerLibraryUuid = null,Object? peerId = null,Object? deltaApplied = null,}) {
  return _then(_self.copyWith(
peerLibraryUuid: null == peerLibraryUuid ? _self.peerLibraryUuid : peerLibraryUuid // ignore: cast_nullable_to_non_nullable
as String,peerId: null == peerId ? _self.peerId : peerId // ignore: cast_nullable_to_non_nullable
as int,deltaApplied: null == deltaApplied ? _self.deltaApplied : deltaApplied // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbCatalogChangedEvent].
extension FrbCatalogChangedEventPatterns on FrbCatalogChangedEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbCatalogChangedEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbCatalogChangedEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbCatalogChangedEvent value)  $default,){
final _that = this;
switch (_that) {
case _FrbCatalogChangedEvent():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbCatalogChangedEvent value)?  $default,){
final _that = this;
switch (_that) {
case _FrbCatalogChangedEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String peerLibraryUuid,  int peerId,  bool deltaApplied)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbCatalogChangedEvent() when $default != null:
return $default(_that.peerLibraryUuid,_that.peerId,_that.deltaApplied);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String peerLibraryUuid,  int peerId,  bool deltaApplied)  $default,) {final _that = this;
switch (_that) {
case _FrbCatalogChangedEvent():
return $default(_that.peerLibraryUuid,_that.peerId,_that.deltaApplied);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String peerLibraryUuid,  int peerId,  bool deltaApplied)?  $default,) {final _that = this;
switch (_that) {
case _FrbCatalogChangedEvent() when $default != null:
return $default(_that.peerLibraryUuid,_that.peerId,_that.deltaApplied);case _:
  return null;

}
}

}

/// @nodoc


class _FrbCatalogChangedEvent implements FrbCatalogChangedEvent {
  const _FrbCatalogChangedEvent({required this.peerLibraryUuid, required this.peerId, required this.deltaApplied});
  

@override final  String peerLibraryUuid;
@override final  int peerId;
@override final  bool deltaApplied;

/// Create a copy of FrbCatalogChangedEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbCatalogChangedEventCopyWith<_FrbCatalogChangedEvent> get copyWith => __$FrbCatalogChangedEventCopyWithImpl<_FrbCatalogChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbCatalogChangedEvent&&(identical(other.peerLibraryUuid, peerLibraryUuid) || other.peerLibraryUuid == peerLibraryUuid)&&(identical(other.peerId, peerId) || other.peerId == peerId)&&(identical(other.deltaApplied, deltaApplied) || other.deltaApplied == deltaApplied));
}


@override
int get hashCode => Object.hash(runtimeType,peerLibraryUuid,peerId,deltaApplied);

@override
String toString() {
  return 'FrbCatalogChangedEvent(peerLibraryUuid: $peerLibraryUuid, peerId: $peerId, deltaApplied: $deltaApplied)';
}


}

/// @nodoc
abstract mixin class _$FrbCatalogChangedEventCopyWith<$Res> implements $FrbCatalogChangedEventCopyWith<$Res> {
  factory _$FrbCatalogChangedEventCopyWith(_FrbCatalogChangedEvent value, $Res Function(_FrbCatalogChangedEvent) _then) = __$FrbCatalogChangedEventCopyWithImpl;
@override @useResult
$Res call({
 String peerLibraryUuid, int peerId, bool deltaApplied
});




}
/// @nodoc
class __$FrbCatalogChangedEventCopyWithImpl<$Res>
    implements _$FrbCatalogChangedEventCopyWith<$Res> {
  __$FrbCatalogChangedEventCopyWithImpl(this._self, this._then);

  final _FrbCatalogChangedEvent _self;
  final $Res Function(_FrbCatalogChangedEvent) _then;

/// Create a copy of FrbCatalogChangedEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? peerLibraryUuid = null,Object? peerId = null,Object? deltaApplied = null,}) {
  return _then(_FrbCatalogChangedEvent(
peerLibraryUuid: null == peerLibraryUuid ? _self.peerLibraryUuid : peerLibraryUuid // ignore: cast_nullable_to_non_nullable
as String,peerId: null == peerId ? _self.peerId : peerId // ignore: cast_nullable_to_non_nullable
as int,deltaApplied: null == deltaApplied ? _self.deltaApplied : deltaApplied // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$FrbCatalogEntry {

 String get isbn; String get title; String? get author; String? get coverUrl; String? get addedAt;
/// Create a copy of FrbCatalogEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbCatalogEntryCopyWith<FrbCatalogEntry> get copyWith => _$FrbCatalogEntryCopyWithImpl<FrbCatalogEntry>(this as FrbCatalogEntry, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbCatalogEntry&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt));
}


@override
int get hashCode => Object.hash(runtimeType,isbn,title,author,coverUrl,addedAt);

@override
String toString() {
  return 'FrbCatalogEntry(isbn: $isbn, title: $title, author: $author, coverUrl: $coverUrl, addedAt: $addedAt)';
}


}

/// @nodoc
abstract mixin class $FrbCatalogEntryCopyWith<$Res>  {
  factory $FrbCatalogEntryCopyWith(FrbCatalogEntry value, $Res Function(FrbCatalogEntry) _then) = _$FrbCatalogEntryCopyWithImpl;
@useResult
$Res call({
 String isbn, String title, String? author, String? coverUrl, String? addedAt
});




}
/// @nodoc
class _$FrbCatalogEntryCopyWithImpl<$Res>
    implements $FrbCatalogEntryCopyWith<$Res> {
  _$FrbCatalogEntryCopyWithImpl(this._self, this._then);

  final FrbCatalogEntry _self;
  final $Res Function(FrbCatalogEntry) _then;

/// Create a copy of FrbCatalogEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isbn = null,Object? title = null,Object? author = freezed,Object? coverUrl = freezed,Object? addedAt = freezed,}) {
  return _then(_self.copyWith(
isbn: null == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbCatalogEntry].
extension FrbCatalogEntryPatterns on FrbCatalogEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbCatalogEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbCatalogEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbCatalogEntry value)  $default,){
final _that = this;
switch (_that) {
case _FrbCatalogEntry():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbCatalogEntry value)?  $default,){
final _that = this;
switch (_that) {
case _FrbCatalogEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String isbn,  String title,  String? author,  String? coverUrl,  String? addedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbCatalogEntry() when $default != null:
return $default(_that.isbn,_that.title,_that.author,_that.coverUrl,_that.addedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String isbn,  String title,  String? author,  String? coverUrl,  String? addedAt)  $default,) {final _that = this;
switch (_that) {
case _FrbCatalogEntry():
return $default(_that.isbn,_that.title,_that.author,_that.coverUrl,_that.addedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String isbn,  String title,  String? author,  String? coverUrl,  String? addedAt)?  $default,) {final _that = this;
switch (_that) {
case _FrbCatalogEntry() when $default != null:
return $default(_that.isbn,_that.title,_that.author,_that.coverUrl,_that.addedAt);case _:
  return null;

}
}

}

/// @nodoc


class _FrbCatalogEntry implements FrbCatalogEntry {
  const _FrbCatalogEntry({required this.isbn, required this.title, this.author, this.coverUrl, this.addedAt});
  

@override final  String isbn;
@override final  String title;
@override final  String? author;
@override final  String? coverUrl;
@override final  String? addedAt;

/// Create a copy of FrbCatalogEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbCatalogEntryCopyWith<_FrbCatalogEntry> get copyWith => __$FrbCatalogEntryCopyWithImpl<_FrbCatalogEntry>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbCatalogEntry&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt));
}


@override
int get hashCode => Object.hash(runtimeType,isbn,title,author,coverUrl,addedAt);

@override
String toString() {
  return 'FrbCatalogEntry(isbn: $isbn, title: $title, author: $author, coverUrl: $coverUrl, addedAt: $addedAt)';
}


}

/// @nodoc
abstract mixin class _$FrbCatalogEntryCopyWith<$Res> implements $FrbCatalogEntryCopyWith<$Res> {
  factory _$FrbCatalogEntryCopyWith(_FrbCatalogEntry value, $Res Function(_FrbCatalogEntry) _then) = __$FrbCatalogEntryCopyWithImpl;
@override @useResult
$Res call({
 String isbn, String title, String? author, String? coverUrl, String? addedAt
});




}
/// @nodoc
class __$FrbCatalogEntryCopyWithImpl<$Res>
    implements _$FrbCatalogEntryCopyWith<$Res> {
  __$FrbCatalogEntryCopyWithImpl(this._self, this._then);

  final _FrbCatalogEntry _self;
  final $Res Function(_FrbCatalogEntry) _then;

/// Create a copy of FrbCatalogEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isbn = null,Object? title = null,Object? author = freezed,Object? coverUrl = freezed,Object? addedAt = freezed,}) {
  return _then(_FrbCatalogEntry(
isbn: null == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$FrbCompletenessStats {

 PlatformInt64 get ownedTotal; PlatformInt64 get complete; PlatformInt64 get incomplete; PlatformInt64 get noIsbn; PlatformInt64 get emptyFields; List<FrbFieldGap> get gaps;
/// Create a copy of FrbCompletenessStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbCompletenessStatsCopyWith<FrbCompletenessStats> get copyWith => _$FrbCompletenessStatsCopyWithImpl<FrbCompletenessStats>(this as FrbCompletenessStats, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbCompletenessStats&&(identical(other.ownedTotal, ownedTotal) || other.ownedTotal == ownedTotal)&&(identical(other.complete, complete) || other.complete == complete)&&(identical(other.incomplete, incomplete) || other.incomplete == incomplete)&&(identical(other.noIsbn, noIsbn) || other.noIsbn == noIsbn)&&(identical(other.emptyFields, emptyFields) || other.emptyFields == emptyFields)&&const DeepCollectionEquality().equals(other.gaps, gaps));
}


@override
int get hashCode => Object.hash(runtimeType,ownedTotal,complete,incomplete,noIsbn,emptyFields,const DeepCollectionEquality().hash(gaps));

@override
String toString() {
  return 'FrbCompletenessStats(ownedTotal: $ownedTotal, complete: $complete, incomplete: $incomplete, noIsbn: $noIsbn, emptyFields: $emptyFields, gaps: $gaps)';
}


}

/// @nodoc
abstract mixin class $FrbCompletenessStatsCopyWith<$Res>  {
  factory $FrbCompletenessStatsCopyWith(FrbCompletenessStats value, $Res Function(FrbCompletenessStats) _then) = _$FrbCompletenessStatsCopyWithImpl;
@useResult
$Res call({
 PlatformInt64 ownedTotal, PlatformInt64 complete, PlatformInt64 incomplete, PlatformInt64 noIsbn, PlatformInt64 emptyFields, List<FrbFieldGap> gaps
});




}
/// @nodoc
class _$FrbCompletenessStatsCopyWithImpl<$Res>
    implements $FrbCompletenessStatsCopyWith<$Res> {
  _$FrbCompletenessStatsCopyWithImpl(this._self, this._then);

  final FrbCompletenessStats _self;
  final $Res Function(FrbCompletenessStats) _then;

/// Create a copy of FrbCompletenessStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ownedTotal = null,Object? complete = null,Object? incomplete = null,Object? noIsbn = null,Object? emptyFields = null,Object? gaps = null,}) {
  return _then(_self.copyWith(
ownedTotal: null == ownedTotal ? _self.ownedTotal : ownedTotal // ignore: cast_nullable_to_non_nullable
as PlatformInt64,complete: null == complete ? _self.complete : complete // ignore: cast_nullable_to_non_nullable
as PlatformInt64,incomplete: null == incomplete ? _self.incomplete : incomplete // ignore: cast_nullable_to_non_nullable
as PlatformInt64,noIsbn: null == noIsbn ? _self.noIsbn : noIsbn // ignore: cast_nullable_to_non_nullable
as PlatformInt64,emptyFields: null == emptyFields ? _self.emptyFields : emptyFields // ignore: cast_nullable_to_non_nullable
as PlatformInt64,gaps: null == gaps ? _self.gaps : gaps // ignore: cast_nullable_to_non_nullable
as List<FrbFieldGap>,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbCompletenessStats].
extension FrbCompletenessStatsPatterns on FrbCompletenessStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbCompletenessStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbCompletenessStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbCompletenessStats value)  $default,){
final _that = this;
switch (_that) {
case _FrbCompletenessStats():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbCompletenessStats value)?  $default,){
final _that = this;
switch (_that) {
case _FrbCompletenessStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PlatformInt64 ownedTotal,  PlatformInt64 complete,  PlatformInt64 incomplete,  PlatformInt64 noIsbn,  PlatformInt64 emptyFields,  List<FrbFieldGap> gaps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbCompletenessStats() when $default != null:
return $default(_that.ownedTotal,_that.complete,_that.incomplete,_that.noIsbn,_that.emptyFields,_that.gaps);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PlatformInt64 ownedTotal,  PlatformInt64 complete,  PlatformInt64 incomplete,  PlatformInt64 noIsbn,  PlatformInt64 emptyFields,  List<FrbFieldGap> gaps)  $default,) {final _that = this;
switch (_that) {
case _FrbCompletenessStats():
return $default(_that.ownedTotal,_that.complete,_that.incomplete,_that.noIsbn,_that.emptyFields,_that.gaps);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PlatformInt64 ownedTotal,  PlatformInt64 complete,  PlatformInt64 incomplete,  PlatformInt64 noIsbn,  PlatformInt64 emptyFields,  List<FrbFieldGap> gaps)?  $default,) {final _that = this;
switch (_that) {
case _FrbCompletenessStats() when $default != null:
return $default(_that.ownedTotal,_that.complete,_that.incomplete,_that.noIsbn,_that.emptyFields,_that.gaps);case _:
  return null;

}
}

}

/// @nodoc


class _FrbCompletenessStats implements FrbCompletenessStats {
  const _FrbCompletenessStats({required this.ownedTotal, required this.complete, required this.incomplete, required this.noIsbn, required this.emptyFields, required final  List<FrbFieldGap> gaps}): _gaps = gaps;
  

@override final  PlatformInt64 ownedTotal;
@override final  PlatformInt64 complete;
@override final  PlatformInt64 incomplete;
@override final  PlatformInt64 noIsbn;
@override final  PlatformInt64 emptyFields;
 final  List<FrbFieldGap> _gaps;
@override List<FrbFieldGap> get gaps {
  if (_gaps is EqualUnmodifiableListView) return _gaps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gaps);
}


/// Create a copy of FrbCompletenessStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbCompletenessStatsCopyWith<_FrbCompletenessStats> get copyWith => __$FrbCompletenessStatsCopyWithImpl<_FrbCompletenessStats>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbCompletenessStats&&(identical(other.ownedTotal, ownedTotal) || other.ownedTotal == ownedTotal)&&(identical(other.complete, complete) || other.complete == complete)&&(identical(other.incomplete, incomplete) || other.incomplete == incomplete)&&(identical(other.noIsbn, noIsbn) || other.noIsbn == noIsbn)&&(identical(other.emptyFields, emptyFields) || other.emptyFields == emptyFields)&&const DeepCollectionEquality().equals(other._gaps, _gaps));
}


@override
int get hashCode => Object.hash(runtimeType,ownedTotal,complete,incomplete,noIsbn,emptyFields,const DeepCollectionEquality().hash(_gaps));

@override
String toString() {
  return 'FrbCompletenessStats(ownedTotal: $ownedTotal, complete: $complete, incomplete: $incomplete, noIsbn: $noIsbn, emptyFields: $emptyFields, gaps: $gaps)';
}


}

/// @nodoc
abstract mixin class _$FrbCompletenessStatsCopyWith<$Res> implements $FrbCompletenessStatsCopyWith<$Res> {
  factory _$FrbCompletenessStatsCopyWith(_FrbCompletenessStats value, $Res Function(_FrbCompletenessStats) _then) = __$FrbCompletenessStatsCopyWithImpl;
@override @useResult
$Res call({
 PlatformInt64 ownedTotal, PlatformInt64 complete, PlatformInt64 incomplete, PlatformInt64 noIsbn, PlatformInt64 emptyFields, List<FrbFieldGap> gaps
});




}
/// @nodoc
class __$FrbCompletenessStatsCopyWithImpl<$Res>
    implements _$FrbCompletenessStatsCopyWith<$Res> {
  __$FrbCompletenessStatsCopyWithImpl(this._self, this._then);

  final _FrbCompletenessStats _self;
  final $Res Function(_FrbCompletenessStats) _then;

/// Create a copy of FrbCompletenessStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ownedTotal = null,Object? complete = null,Object? incomplete = null,Object? noIsbn = null,Object? emptyFields = null,Object? gaps = null,}) {
  return _then(_FrbCompletenessStats(
ownedTotal: null == ownedTotal ? _self.ownedTotal : ownedTotal // ignore: cast_nullable_to_non_nullable
as PlatformInt64,complete: null == complete ? _self.complete : complete // ignore: cast_nullable_to_non_nullable
as PlatformInt64,incomplete: null == incomplete ? _self.incomplete : incomplete // ignore: cast_nullable_to_non_nullable
as PlatformInt64,noIsbn: null == noIsbn ? _self.noIsbn : noIsbn // ignore: cast_nullable_to_non_nullable
as PlatformInt64,emptyFields: null == emptyFields ? _self.emptyFields : emptyFields // ignore: cast_nullable_to_non_nullable
as PlatformInt64,gaps: null == gaps ? _self._gaps : gaps // ignore: cast_nullable_to_non_nullable
as List<FrbFieldGap>,
  ));
}


}

/// @nodoc
mixin _$FrbContact {

 String? get id; String get contactType; String get name; String? get firstName; String? get email; String? get phone; String? get address; String? get streetAddress; String? get postalCode; String? get city; String? get country; double? get latitude; double? get longitude; String? get notes; int? get userId; int? get libraryOwnerId; bool get isActive;
/// Create a copy of FrbContact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbContactCopyWith<FrbContact> get copyWith => _$FrbContactCopyWithImpl<FrbContact>(this as FrbContact, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbContact&&(identical(other.id, id) || other.id == id)&&(identical(other.contactType, contactType) || other.contactType == contactType)&&(identical(other.name, name) || other.name == name)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&(identical(other.streetAddress, streetAddress) || other.streetAddress == streetAddress)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.city, city) || other.city == city)&&(identical(other.country, country) || other.country == country)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.libraryOwnerId, libraryOwnerId) || other.libraryOwnerId == libraryOwnerId)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}


@override
int get hashCode => Object.hash(runtimeType,id,contactType,name,firstName,email,phone,address,streetAddress,postalCode,city,country,latitude,longitude,notes,userId,libraryOwnerId,isActive);

@override
String toString() {
  return 'FrbContact(id: $id, contactType: $contactType, name: $name, firstName: $firstName, email: $email, phone: $phone, address: $address, streetAddress: $streetAddress, postalCode: $postalCode, city: $city, country: $country, latitude: $latitude, longitude: $longitude, notes: $notes, userId: $userId, libraryOwnerId: $libraryOwnerId, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $FrbContactCopyWith<$Res>  {
  factory $FrbContactCopyWith(FrbContact value, $Res Function(FrbContact) _then) = _$FrbContactCopyWithImpl;
@useResult
$Res call({
 String? id, String contactType, String name, String? firstName, String? email, String? phone, String? address, String? streetAddress, String? postalCode, String? city, String? country, double? latitude, double? longitude, String? notes, int? userId, int? libraryOwnerId, bool isActive
});




}
/// @nodoc
class _$FrbContactCopyWithImpl<$Res>
    implements $FrbContactCopyWith<$Res> {
  _$FrbContactCopyWithImpl(this._self, this._then);

  final FrbContact _self;
  final $Res Function(FrbContact) _then;

/// Create a copy of FrbContact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? contactType = null,Object? name = null,Object? firstName = freezed,Object? email = freezed,Object? phone = freezed,Object? address = freezed,Object? streetAddress = freezed,Object? postalCode = freezed,Object? city = freezed,Object? country = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? notes = freezed,Object? userId = freezed,Object? libraryOwnerId = freezed,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,contactType: null == contactType ? _self.contactType : contactType // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,streetAddress: freezed == streetAddress ? _self.streetAddress : streetAddress // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int?,libraryOwnerId: freezed == libraryOwnerId ? _self.libraryOwnerId : libraryOwnerId // ignore: cast_nullable_to_non_nullable
as int?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbContact].
extension FrbContactPatterns on FrbContact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbContact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbContact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbContact value)  $default,){
final _that = this;
switch (_that) {
case _FrbContact():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbContact value)?  $default,){
final _that = this;
switch (_that) {
case _FrbContact() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String contactType,  String name,  String? firstName,  String? email,  String? phone,  String? address,  String? streetAddress,  String? postalCode,  String? city,  String? country,  double? latitude,  double? longitude,  String? notes,  int? userId,  int? libraryOwnerId,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbContact() when $default != null:
return $default(_that.id,_that.contactType,_that.name,_that.firstName,_that.email,_that.phone,_that.address,_that.streetAddress,_that.postalCode,_that.city,_that.country,_that.latitude,_that.longitude,_that.notes,_that.userId,_that.libraryOwnerId,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String contactType,  String name,  String? firstName,  String? email,  String? phone,  String? address,  String? streetAddress,  String? postalCode,  String? city,  String? country,  double? latitude,  double? longitude,  String? notes,  int? userId,  int? libraryOwnerId,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _FrbContact():
return $default(_that.id,_that.contactType,_that.name,_that.firstName,_that.email,_that.phone,_that.address,_that.streetAddress,_that.postalCode,_that.city,_that.country,_that.latitude,_that.longitude,_that.notes,_that.userId,_that.libraryOwnerId,_that.isActive);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String contactType,  String name,  String? firstName,  String? email,  String? phone,  String? address,  String? streetAddress,  String? postalCode,  String? city,  String? country,  double? latitude,  double? longitude,  String? notes,  int? userId,  int? libraryOwnerId,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _FrbContact() when $default != null:
return $default(_that.id,_that.contactType,_that.name,_that.firstName,_that.email,_that.phone,_that.address,_that.streetAddress,_that.postalCode,_that.city,_that.country,_that.latitude,_that.longitude,_that.notes,_that.userId,_that.libraryOwnerId,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc


class _FrbContact implements FrbContact {
  const _FrbContact({this.id, required this.contactType, required this.name, this.firstName, this.email, this.phone, this.address, this.streetAddress, this.postalCode, this.city, this.country, this.latitude, this.longitude, this.notes, this.userId, this.libraryOwnerId, required this.isActive});
  

@override final  String? id;
@override final  String contactType;
@override final  String name;
@override final  String? firstName;
@override final  String? email;
@override final  String? phone;
@override final  String? address;
@override final  String? streetAddress;
@override final  String? postalCode;
@override final  String? city;
@override final  String? country;
@override final  double? latitude;
@override final  double? longitude;
@override final  String? notes;
@override final  int? userId;
@override final  int? libraryOwnerId;
@override final  bool isActive;

/// Create a copy of FrbContact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbContactCopyWith<_FrbContact> get copyWith => __$FrbContactCopyWithImpl<_FrbContact>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbContact&&(identical(other.id, id) || other.id == id)&&(identical(other.contactType, contactType) || other.contactType == contactType)&&(identical(other.name, name) || other.name == name)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&(identical(other.streetAddress, streetAddress) || other.streetAddress == streetAddress)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.city, city) || other.city == city)&&(identical(other.country, country) || other.country == country)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.libraryOwnerId, libraryOwnerId) || other.libraryOwnerId == libraryOwnerId)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}


@override
int get hashCode => Object.hash(runtimeType,id,contactType,name,firstName,email,phone,address,streetAddress,postalCode,city,country,latitude,longitude,notes,userId,libraryOwnerId,isActive);

@override
String toString() {
  return 'FrbContact(id: $id, contactType: $contactType, name: $name, firstName: $firstName, email: $email, phone: $phone, address: $address, streetAddress: $streetAddress, postalCode: $postalCode, city: $city, country: $country, latitude: $latitude, longitude: $longitude, notes: $notes, userId: $userId, libraryOwnerId: $libraryOwnerId, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$FrbContactCopyWith<$Res> implements $FrbContactCopyWith<$Res> {
  factory _$FrbContactCopyWith(_FrbContact value, $Res Function(_FrbContact) _then) = __$FrbContactCopyWithImpl;
@override @useResult
$Res call({
 String? id, String contactType, String name, String? firstName, String? email, String? phone, String? address, String? streetAddress, String? postalCode, String? city, String? country, double? latitude, double? longitude, String? notes, int? userId, int? libraryOwnerId, bool isActive
});




}
/// @nodoc
class __$FrbContactCopyWithImpl<$Res>
    implements _$FrbContactCopyWith<$Res> {
  __$FrbContactCopyWithImpl(this._self, this._then);

  final _FrbContact _self;
  final $Res Function(_FrbContact) _then;

/// Create a copy of FrbContact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? contactType = null,Object? name = null,Object? firstName = freezed,Object? email = freezed,Object? phone = freezed,Object? address = freezed,Object? streetAddress = freezed,Object? postalCode = freezed,Object? city = freezed,Object? country = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? notes = freezed,Object? userId = freezed,Object? libraryOwnerId = freezed,Object? isActive = null,}) {
  return _then(_FrbContact(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,contactType: null == contactType ? _self.contactType : contactType // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,streetAddress: freezed == streetAddress ? _self.streetAddress : streetAddress // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int?,libraryOwnerId: freezed == libraryOwnerId ? _self.libraryOwnerId : libraryOwnerId // ignore: cast_nullable_to_non_nullable
as int?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$FrbCoverCandidate {

 String get url; String get source; String? get language;
/// Create a copy of FrbCoverCandidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbCoverCandidateCopyWith<FrbCoverCandidate> get copyWith => _$FrbCoverCandidateCopyWithImpl<FrbCoverCandidate>(this as FrbCoverCandidate, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbCoverCandidate&&(identical(other.url, url) || other.url == url)&&(identical(other.source, source) || other.source == source)&&(identical(other.language, language) || other.language == language));
}


@override
int get hashCode => Object.hash(runtimeType,url,source,language);

@override
String toString() {
  return 'FrbCoverCandidate(url: $url, source: $source, language: $language)';
}


}

/// @nodoc
abstract mixin class $FrbCoverCandidateCopyWith<$Res>  {
  factory $FrbCoverCandidateCopyWith(FrbCoverCandidate value, $Res Function(FrbCoverCandidate) _then) = _$FrbCoverCandidateCopyWithImpl;
@useResult
$Res call({
 String url, String source, String? language
});




}
/// @nodoc
class _$FrbCoverCandidateCopyWithImpl<$Res>
    implements $FrbCoverCandidateCopyWith<$Res> {
  _$FrbCoverCandidateCopyWithImpl(this._self, this._then);

  final FrbCoverCandidate _self;
  final $Res Function(FrbCoverCandidate) _then;

/// Create a copy of FrbCoverCandidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? source = null,Object? language = freezed,}) {
  return _then(_self.copyWith(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbCoverCandidate].
extension FrbCoverCandidatePatterns on FrbCoverCandidate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbCoverCandidate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbCoverCandidate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbCoverCandidate value)  $default,){
final _that = this;
switch (_that) {
case _FrbCoverCandidate():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbCoverCandidate value)?  $default,){
final _that = this;
switch (_that) {
case _FrbCoverCandidate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  String source,  String? language)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbCoverCandidate() when $default != null:
return $default(_that.url,_that.source,_that.language);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  String source,  String? language)  $default,) {final _that = this;
switch (_that) {
case _FrbCoverCandidate():
return $default(_that.url,_that.source,_that.language);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  String source,  String? language)?  $default,) {final _that = this;
switch (_that) {
case _FrbCoverCandidate() when $default != null:
return $default(_that.url,_that.source,_that.language);case _:
  return null;

}
}

}

/// @nodoc


class _FrbCoverCandidate implements FrbCoverCandidate {
  const _FrbCoverCandidate({required this.url, required this.source, this.language});
  

@override final  String url;
@override final  String source;
@override final  String? language;

/// Create a copy of FrbCoverCandidate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbCoverCandidateCopyWith<_FrbCoverCandidate> get copyWith => __$FrbCoverCandidateCopyWithImpl<_FrbCoverCandidate>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbCoverCandidate&&(identical(other.url, url) || other.url == url)&&(identical(other.source, source) || other.source == source)&&(identical(other.language, language) || other.language == language));
}


@override
int get hashCode => Object.hash(runtimeType,url,source,language);

@override
String toString() {
  return 'FrbCoverCandidate(url: $url, source: $source, language: $language)';
}


}

/// @nodoc
abstract mixin class _$FrbCoverCandidateCopyWith<$Res> implements $FrbCoverCandidateCopyWith<$Res> {
  factory _$FrbCoverCandidateCopyWith(_FrbCoverCandidate value, $Res Function(_FrbCoverCandidate) _then) = __$FrbCoverCandidateCopyWithImpl;
@override @useResult
$Res call({
 String url, String source, String? language
});




}
/// @nodoc
class __$FrbCoverCandidateCopyWithImpl<$Res>
    implements _$FrbCoverCandidateCopyWith<$Res> {
  __$FrbCoverCandidateCopyWithImpl(this._self, this._then);

  final _FrbCoverCandidate _self;
  final $Res Function(_FrbCoverCandidate) _then;

/// Create a copy of FrbCoverCandidate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? source = null,Object? language = freezed,}) {
  return _then(_FrbCoverCandidate(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$FrbCoverSearchResult {

 List<FrbCoverCandidate> get candidates; List<FrbCoverSourceStatus> get sources;
/// Create a copy of FrbCoverSearchResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbCoverSearchResultCopyWith<FrbCoverSearchResult> get copyWith => _$FrbCoverSearchResultCopyWithImpl<FrbCoverSearchResult>(this as FrbCoverSearchResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbCoverSearchResult&&const DeepCollectionEquality().equals(other.candidates, candidates)&&const DeepCollectionEquality().equals(other.sources, sources));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(candidates),const DeepCollectionEquality().hash(sources));

@override
String toString() {
  return 'FrbCoverSearchResult(candidates: $candidates, sources: $sources)';
}


}

/// @nodoc
abstract mixin class $FrbCoverSearchResultCopyWith<$Res>  {
  factory $FrbCoverSearchResultCopyWith(FrbCoverSearchResult value, $Res Function(FrbCoverSearchResult) _then) = _$FrbCoverSearchResultCopyWithImpl;
@useResult
$Res call({
 List<FrbCoverCandidate> candidates, List<FrbCoverSourceStatus> sources
});




}
/// @nodoc
class _$FrbCoverSearchResultCopyWithImpl<$Res>
    implements $FrbCoverSearchResultCopyWith<$Res> {
  _$FrbCoverSearchResultCopyWithImpl(this._self, this._then);

  final FrbCoverSearchResult _self;
  final $Res Function(FrbCoverSearchResult) _then;

/// Create a copy of FrbCoverSearchResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? candidates = null,Object? sources = null,}) {
  return _then(_self.copyWith(
candidates: null == candidates ? _self.candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<FrbCoverCandidate>,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<FrbCoverSourceStatus>,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbCoverSearchResult].
extension FrbCoverSearchResultPatterns on FrbCoverSearchResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbCoverSearchResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbCoverSearchResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbCoverSearchResult value)  $default,){
final _that = this;
switch (_that) {
case _FrbCoverSearchResult():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbCoverSearchResult value)?  $default,){
final _that = this;
switch (_that) {
case _FrbCoverSearchResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<FrbCoverCandidate> candidates,  List<FrbCoverSourceStatus> sources)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbCoverSearchResult() when $default != null:
return $default(_that.candidates,_that.sources);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<FrbCoverCandidate> candidates,  List<FrbCoverSourceStatus> sources)  $default,) {final _that = this;
switch (_that) {
case _FrbCoverSearchResult():
return $default(_that.candidates,_that.sources);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<FrbCoverCandidate> candidates,  List<FrbCoverSourceStatus> sources)?  $default,) {final _that = this;
switch (_that) {
case _FrbCoverSearchResult() when $default != null:
return $default(_that.candidates,_that.sources);case _:
  return null;

}
}

}

/// @nodoc


class _FrbCoverSearchResult implements FrbCoverSearchResult {
  const _FrbCoverSearchResult({required final  List<FrbCoverCandidate> candidates, required final  List<FrbCoverSourceStatus> sources}): _candidates = candidates,_sources = sources;
  

 final  List<FrbCoverCandidate> _candidates;
@override List<FrbCoverCandidate> get candidates {
  if (_candidates is EqualUnmodifiableListView) return _candidates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_candidates);
}

 final  List<FrbCoverSourceStatus> _sources;
@override List<FrbCoverSourceStatus> get sources {
  if (_sources is EqualUnmodifiableListView) return _sources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sources);
}


/// Create a copy of FrbCoverSearchResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbCoverSearchResultCopyWith<_FrbCoverSearchResult> get copyWith => __$FrbCoverSearchResultCopyWithImpl<_FrbCoverSearchResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbCoverSearchResult&&const DeepCollectionEquality().equals(other._candidates, _candidates)&&const DeepCollectionEquality().equals(other._sources, _sources));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_candidates),const DeepCollectionEquality().hash(_sources));

@override
String toString() {
  return 'FrbCoverSearchResult(candidates: $candidates, sources: $sources)';
}


}

/// @nodoc
abstract mixin class _$FrbCoverSearchResultCopyWith<$Res> implements $FrbCoverSearchResultCopyWith<$Res> {
  factory _$FrbCoverSearchResultCopyWith(_FrbCoverSearchResult value, $Res Function(_FrbCoverSearchResult) _then) = __$FrbCoverSearchResultCopyWithImpl;
@override @useResult
$Res call({
 List<FrbCoverCandidate> candidates, List<FrbCoverSourceStatus> sources
});




}
/// @nodoc
class __$FrbCoverSearchResultCopyWithImpl<$Res>
    implements _$FrbCoverSearchResultCopyWith<$Res> {
  __$FrbCoverSearchResultCopyWithImpl(this._self, this._then);

  final _FrbCoverSearchResult _self;
  final $Res Function(_FrbCoverSearchResult) _then;

/// Create a copy of FrbCoverSearchResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? candidates = null,Object? sources = null,}) {
  return _then(_FrbCoverSearchResult(
candidates: null == candidates ? _self._candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<FrbCoverCandidate>,sources: null == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<FrbCoverSourceStatus>,
  ));
}


}

/// @nodoc
mixin _$FrbCoverSourceStatus {

 String get source; String get state; String? get detail;
/// Create a copy of FrbCoverSourceStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbCoverSourceStatusCopyWith<FrbCoverSourceStatus> get copyWith => _$FrbCoverSourceStatusCopyWithImpl<FrbCoverSourceStatus>(this as FrbCoverSourceStatus, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbCoverSourceStatus&&(identical(other.source, source) || other.source == source)&&(identical(other.state, state) || other.state == state)&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode => Object.hash(runtimeType,source,state,detail);

@override
String toString() {
  return 'FrbCoverSourceStatus(source: $source, state: $state, detail: $detail)';
}


}

/// @nodoc
abstract mixin class $FrbCoverSourceStatusCopyWith<$Res>  {
  factory $FrbCoverSourceStatusCopyWith(FrbCoverSourceStatus value, $Res Function(FrbCoverSourceStatus) _then) = _$FrbCoverSourceStatusCopyWithImpl;
@useResult
$Res call({
 String source, String state, String? detail
});




}
/// @nodoc
class _$FrbCoverSourceStatusCopyWithImpl<$Res>
    implements $FrbCoverSourceStatusCopyWith<$Res> {
  _$FrbCoverSourceStatusCopyWithImpl(this._self, this._then);

  final FrbCoverSourceStatus _self;
  final $Res Function(FrbCoverSourceStatus) _then;

/// Create a copy of FrbCoverSourceStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? source = null,Object? state = null,Object? detail = freezed,}) {
  return _then(_self.copyWith(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbCoverSourceStatus].
extension FrbCoverSourceStatusPatterns on FrbCoverSourceStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbCoverSourceStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbCoverSourceStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbCoverSourceStatus value)  $default,){
final _that = this;
switch (_that) {
case _FrbCoverSourceStatus():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbCoverSourceStatus value)?  $default,){
final _that = this;
switch (_that) {
case _FrbCoverSourceStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String source,  String state,  String? detail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbCoverSourceStatus() when $default != null:
return $default(_that.source,_that.state,_that.detail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String source,  String state,  String? detail)  $default,) {final _that = this;
switch (_that) {
case _FrbCoverSourceStatus():
return $default(_that.source,_that.state,_that.detail);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String source,  String state,  String? detail)?  $default,) {final _that = this;
switch (_that) {
case _FrbCoverSourceStatus() when $default != null:
return $default(_that.source,_that.state,_that.detail);case _:
  return null;

}
}

}

/// @nodoc


class _FrbCoverSourceStatus implements FrbCoverSourceStatus {
  const _FrbCoverSourceStatus({required this.source, required this.state, this.detail});
  

@override final  String source;
@override final  String state;
@override final  String? detail;

/// Create a copy of FrbCoverSourceStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbCoverSourceStatusCopyWith<_FrbCoverSourceStatus> get copyWith => __$FrbCoverSourceStatusCopyWithImpl<_FrbCoverSourceStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbCoverSourceStatus&&(identical(other.source, source) || other.source == source)&&(identical(other.state, state) || other.state == state)&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode => Object.hash(runtimeType,source,state,detail);

@override
String toString() {
  return 'FrbCoverSourceStatus(source: $source, state: $state, detail: $detail)';
}


}

/// @nodoc
abstract mixin class _$FrbCoverSourceStatusCopyWith<$Res> implements $FrbCoverSourceStatusCopyWith<$Res> {
  factory _$FrbCoverSourceStatusCopyWith(_FrbCoverSourceStatus value, $Res Function(_FrbCoverSourceStatus) _then) = __$FrbCoverSourceStatusCopyWithImpl;
@override @useResult
$Res call({
 String source, String state, String? detail
});




}
/// @nodoc
class __$FrbCoverSourceStatusCopyWithImpl<$Res>
    implements _$FrbCoverSourceStatusCopyWith<$Res> {
  __$FrbCoverSourceStatusCopyWithImpl(this._self, this._then);

  final _FrbCoverSourceStatus _self;
  final $Res Function(_FrbCoverSourceStatus) _then;

/// Create a copy of FrbCoverSourceStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = null,Object? state = null,Object? detail = freezed,}) {
  return _then(_FrbCoverSourceStatus(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$FrbDirectoryConfig {

 String get nodeId; bool get isListed; bool get requiresApproval; String get acceptFrom; bool get allowBorrowing;
/// Create a copy of FrbDirectoryConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbDirectoryConfigCopyWith<FrbDirectoryConfig> get copyWith => _$FrbDirectoryConfigCopyWithImpl<FrbDirectoryConfig>(this as FrbDirectoryConfig, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbDirectoryConfig&&(identical(other.nodeId, nodeId) || other.nodeId == nodeId)&&(identical(other.isListed, isListed) || other.isListed == isListed)&&(identical(other.requiresApproval, requiresApproval) || other.requiresApproval == requiresApproval)&&(identical(other.acceptFrom, acceptFrom) || other.acceptFrom == acceptFrom)&&(identical(other.allowBorrowing, allowBorrowing) || other.allowBorrowing == allowBorrowing));
}


@override
int get hashCode => Object.hash(runtimeType,nodeId,isListed,requiresApproval,acceptFrom,allowBorrowing);

@override
String toString() {
  return 'FrbDirectoryConfig(nodeId: $nodeId, isListed: $isListed, requiresApproval: $requiresApproval, acceptFrom: $acceptFrom, allowBorrowing: $allowBorrowing)';
}


}

/// @nodoc
abstract mixin class $FrbDirectoryConfigCopyWith<$Res>  {
  factory $FrbDirectoryConfigCopyWith(FrbDirectoryConfig value, $Res Function(FrbDirectoryConfig) _then) = _$FrbDirectoryConfigCopyWithImpl;
@useResult
$Res call({
 String nodeId, bool isListed, bool requiresApproval, String acceptFrom, bool allowBorrowing
});




}
/// @nodoc
class _$FrbDirectoryConfigCopyWithImpl<$Res>
    implements $FrbDirectoryConfigCopyWith<$Res> {
  _$FrbDirectoryConfigCopyWithImpl(this._self, this._then);

  final FrbDirectoryConfig _self;
  final $Res Function(FrbDirectoryConfig) _then;

/// Create a copy of FrbDirectoryConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nodeId = null,Object? isListed = null,Object? requiresApproval = null,Object? acceptFrom = null,Object? allowBorrowing = null,}) {
  return _then(_self.copyWith(
nodeId: null == nodeId ? _self.nodeId : nodeId // ignore: cast_nullable_to_non_nullable
as String,isListed: null == isListed ? _self.isListed : isListed // ignore: cast_nullable_to_non_nullable
as bool,requiresApproval: null == requiresApproval ? _self.requiresApproval : requiresApproval // ignore: cast_nullable_to_non_nullable
as bool,acceptFrom: null == acceptFrom ? _self.acceptFrom : acceptFrom // ignore: cast_nullable_to_non_nullable
as String,allowBorrowing: null == allowBorrowing ? _self.allowBorrowing : allowBorrowing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbDirectoryConfig].
extension FrbDirectoryConfigPatterns on FrbDirectoryConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbDirectoryConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbDirectoryConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbDirectoryConfig value)  $default,){
final _that = this;
switch (_that) {
case _FrbDirectoryConfig():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbDirectoryConfig value)?  $default,){
final _that = this;
switch (_that) {
case _FrbDirectoryConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nodeId,  bool isListed,  bool requiresApproval,  String acceptFrom,  bool allowBorrowing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbDirectoryConfig() when $default != null:
return $default(_that.nodeId,_that.isListed,_that.requiresApproval,_that.acceptFrom,_that.allowBorrowing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nodeId,  bool isListed,  bool requiresApproval,  String acceptFrom,  bool allowBorrowing)  $default,) {final _that = this;
switch (_that) {
case _FrbDirectoryConfig():
return $default(_that.nodeId,_that.isListed,_that.requiresApproval,_that.acceptFrom,_that.allowBorrowing);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nodeId,  bool isListed,  bool requiresApproval,  String acceptFrom,  bool allowBorrowing)?  $default,) {final _that = this;
switch (_that) {
case _FrbDirectoryConfig() when $default != null:
return $default(_that.nodeId,_that.isListed,_that.requiresApproval,_that.acceptFrom,_that.allowBorrowing);case _:
  return null;

}
}

}

/// @nodoc


class _FrbDirectoryConfig implements FrbDirectoryConfig {
  const _FrbDirectoryConfig({required this.nodeId, required this.isListed, required this.requiresApproval, required this.acceptFrom, required this.allowBorrowing});
  

@override final  String nodeId;
@override final  bool isListed;
@override final  bool requiresApproval;
@override final  String acceptFrom;
@override final  bool allowBorrowing;

/// Create a copy of FrbDirectoryConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbDirectoryConfigCopyWith<_FrbDirectoryConfig> get copyWith => __$FrbDirectoryConfigCopyWithImpl<_FrbDirectoryConfig>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbDirectoryConfig&&(identical(other.nodeId, nodeId) || other.nodeId == nodeId)&&(identical(other.isListed, isListed) || other.isListed == isListed)&&(identical(other.requiresApproval, requiresApproval) || other.requiresApproval == requiresApproval)&&(identical(other.acceptFrom, acceptFrom) || other.acceptFrom == acceptFrom)&&(identical(other.allowBorrowing, allowBorrowing) || other.allowBorrowing == allowBorrowing));
}


@override
int get hashCode => Object.hash(runtimeType,nodeId,isListed,requiresApproval,acceptFrom,allowBorrowing);

@override
String toString() {
  return 'FrbDirectoryConfig(nodeId: $nodeId, isListed: $isListed, requiresApproval: $requiresApproval, acceptFrom: $acceptFrom, allowBorrowing: $allowBorrowing)';
}


}

/// @nodoc
abstract mixin class _$FrbDirectoryConfigCopyWith<$Res> implements $FrbDirectoryConfigCopyWith<$Res> {
  factory _$FrbDirectoryConfigCopyWith(_FrbDirectoryConfig value, $Res Function(_FrbDirectoryConfig) _then) = __$FrbDirectoryConfigCopyWithImpl;
@override @useResult
$Res call({
 String nodeId, bool isListed, bool requiresApproval, String acceptFrom, bool allowBorrowing
});




}
/// @nodoc
class __$FrbDirectoryConfigCopyWithImpl<$Res>
    implements _$FrbDirectoryConfigCopyWith<$Res> {
  __$FrbDirectoryConfigCopyWithImpl(this._self, this._then);

  final _FrbDirectoryConfig _self;
  final $Res Function(_FrbDirectoryConfig) _then;

/// Create a copy of FrbDirectoryConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nodeId = null,Object? isListed = null,Object? requiresApproval = null,Object? acceptFrom = null,Object? allowBorrowing = null,}) {
  return _then(_FrbDirectoryConfig(
nodeId: null == nodeId ? _self.nodeId : nodeId // ignore: cast_nullable_to_non_nullable
as String,isListed: null == isListed ? _self.isListed : isListed // ignore: cast_nullable_to_non_nullable
as bool,requiresApproval: null == requiresApproval ? _self.requiresApproval : requiresApproval // ignore: cast_nullable_to_non_nullable
as bool,acceptFrom: null == acceptFrom ? _self.acceptFrom : acceptFrom // ignore: cast_nullable_to_non_nullable
as String,allowBorrowing: null == allowBorrowing ? _self.allowBorrowing : allowBorrowing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$FrbDiscoveredPeer {

 String get name; String get host; int get port; List<String> get addresses; String? get libraryId; String? get ed25519PublicKey; String? get x25519PublicKey; String get discoveredAt;
/// Create a copy of FrbDiscoveredPeer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbDiscoveredPeerCopyWith<FrbDiscoveredPeer> get copyWith => _$FrbDiscoveredPeerCopyWithImpl<FrbDiscoveredPeer>(this as FrbDiscoveredPeer, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbDiscoveredPeer&&(identical(other.name, name) || other.name == name)&&(identical(other.host, host) || other.host == host)&&(identical(other.port, port) || other.port == port)&&const DeepCollectionEquality().equals(other.addresses, addresses)&&(identical(other.libraryId, libraryId) || other.libraryId == libraryId)&&(identical(other.ed25519PublicKey, ed25519PublicKey) || other.ed25519PublicKey == ed25519PublicKey)&&(identical(other.x25519PublicKey, x25519PublicKey) || other.x25519PublicKey == x25519PublicKey)&&(identical(other.discoveredAt, discoveredAt) || other.discoveredAt == discoveredAt));
}


@override
int get hashCode => Object.hash(runtimeType,name,host,port,const DeepCollectionEquality().hash(addresses),libraryId,ed25519PublicKey,x25519PublicKey,discoveredAt);

@override
String toString() {
  return 'FrbDiscoveredPeer(name: $name, host: $host, port: $port, addresses: $addresses, libraryId: $libraryId, ed25519PublicKey: $ed25519PublicKey, x25519PublicKey: $x25519PublicKey, discoveredAt: $discoveredAt)';
}


}

/// @nodoc
abstract mixin class $FrbDiscoveredPeerCopyWith<$Res>  {
  factory $FrbDiscoveredPeerCopyWith(FrbDiscoveredPeer value, $Res Function(FrbDiscoveredPeer) _then) = _$FrbDiscoveredPeerCopyWithImpl;
@useResult
$Res call({
 String name, String host, int port, List<String> addresses, String? libraryId, String? ed25519PublicKey, String? x25519PublicKey, String discoveredAt
});




}
/// @nodoc
class _$FrbDiscoveredPeerCopyWithImpl<$Res>
    implements $FrbDiscoveredPeerCopyWith<$Res> {
  _$FrbDiscoveredPeerCopyWithImpl(this._self, this._then);

  final FrbDiscoveredPeer _self;
  final $Res Function(FrbDiscoveredPeer) _then;

/// Create a copy of FrbDiscoveredPeer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? host = null,Object? port = null,Object? addresses = null,Object? libraryId = freezed,Object? ed25519PublicKey = freezed,Object? x25519PublicKey = freezed,Object? discoveredAt = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,addresses: null == addresses ? _self.addresses : addresses // ignore: cast_nullable_to_non_nullable
as List<String>,libraryId: freezed == libraryId ? _self.libraryId : libraryId // ignore: cast_nullable_to_non_nullable
as String?,ed25519PublicKey: freezed == ed25519PublicKey ? _self.ed25519PublicKey : ed25519PublicKey // ignore: cast_nullable_to_non_nullable
as String?,x25519PublicKey: freezed == x25519PublicKey ? _self.x25519PublicKey : x25519PublicKey // ignore: cast_nullable_to_non_nullable
as String?,discoveredAt: null == discoveredAt ? _self.discoveredAt : discoveredAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbDiscoveredPeer].
extension FrbDiscoveredPeerPatterns on FrbDiscoveredPeer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbDiscoveredPeer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbDiscoveredPeer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbDiscoveredPeer value)  $default,){
final _that = this;
switch (_that) {
case _FrbDiscoveredPeer():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbDiscoveredPeer value)?  $default,){
final _that = this;
switch (_that) {
case _FrbDiscoveredPeer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String host,  int port,  List<String> addresses,  String? libraryId,  String? ed25519PublicKey,  String? x25519PublicKey,  String discoveredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbDiscoveredPeer() when $default != null:
return $default(_that.name,_that.host,_that.port,_that.addresses,_that.libraryId,_that.ed25519PublicKey,_that.x25519PublicKey,_that.discoveredAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String host,  int port,  List<String> addresses,  String? libraryId,  String? ed25519PublicKey,  String? x25519PublicKey,  String discoveredAt)  $default,) {final _that = this;
switch (_that) {
case _FrbDiscoveredPeer():
return $default(_that.name,_that.host,_that.port,_that.addresses,_that.libraryId,_that.ed25519PublicKey,_that.x25519PublicKey,_that.discoveredAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String host,  int port,  List<String> addresses,  String? libraryId,  String? ed25519PublicKey,  String? x25519PublicKey,  String discoveredAt)?  $default,) {final _that = this;
switch (_that) {
case _FrbDiscoveredPeer() when $default != null:
return $default(_that.name,_that.host,_that.port,_that.addresses,_that.libraryId,_that.ed25519PublicKey,_that.x25519PublicKey,_that.discoveredAt);case _:
  return null;

}
}

}

/// @nodoc


class _FrbDiscoveredPeer implements FrbDiscoveredPeer {
  const _FrbDiscoveredPeer({required this.name, required this.host, required this.port, required final  List<String> addresses, this.libraryId, this.ed25519PublicKey, this.x25519PublicKey, required this.discoveredAt}): _addresses = addresses;
  

@override final  String name;
@override final  String host;
@override final  int port;
 final  List<String> _addresses;
@override List<String> get addresses {
  if (_addresses is EqualUnmodifiableListView) return _addresses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addresses);
}

@override final  String? libraryId;
@override final  String? ed25519PublicKey;
@override final  String? x25519PublicKey;
@override final  String discoveredAt;

/// Create a copy of FrbDiscoveredPeer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbDiscoveredPeerCopyWith<_FrbDiscoveredPeer> get copyWith => __$FrbDiscoveredPeerCopyWithImpl<_FrbDiscoveredPeer>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbDiscoveredPeer&&(identical(other.name, name) || other.name == name)&&(identical(other.host, host) || other.host == host)&&(identical(other.port, port) || other.port == port)&&const DeepCollectionEquality().equals(other._addresses, _addresses)&&(identical(other.libraryId, libraryId) || other.libraryId == libraryId)&&(identical(other.ed25519PublicKey, ed25519PublicKey) || other.ed25519PublicKey == ed25519PublicKey)&&(identical(other.x25519PublicKey, x25519PublicKey) || other.x25519PublicKey == x25519PublicKey)&&(identical(other.discoveredAt, discoveredAt) || other.discoveredAt == discoveredAt));
}


@override
int get hashCode => Object.hash(runtimeType,name,host,port,const DeepCollectionEquality().hash(_addresses),libraryId,ed25519PublicKey,x25519PublicKey,discoveredAt);

@override
String toString() {
  return 'FrbDiscoveredPeer(name: $name, host: $host, port: $port, addresses: $addresses, libraryId: $libraryId, ed25519PublicKey: $ed25519PublicKey, x25519PublicKey: $x25519PublicKey, discoveredAt: $discoveredAt)';
}


}

/// @nodoc
abstract mixin class _$FrbDiscoveredPeerCopyWith<$Res> implements $FrbDiscoveredPeerCopyWith<$Res> {
  factory _$FrbDiscoveredPeerCopyWith(_FrbDiscoveredPeer value, $Res Function(_FrbDiscoveredPeer) _then) = __$FrbDiscoveredPeerCopyWithImpl;
@override @useResult
$Res call({
 String name, String host, int port, List<String> addresses, String? libraryId, String? ed25519PublicKey, String? x25519PublicKey, String discoveredAt
});




}
/// @nodoc
class __$FrbDiscoveredPeerCopyWithImpl<$Res>
    implements _$FrbDiscoveredPeerCopyWith<$Res> {
  __$FrbDiscoveredPeerCopyWithImpl(this._self, this._then);

  final _FrbDiscoveredPeer _self;
  final $Res Function(_FrbDiscoveredPeer) _then;

/// Create a copy of FrbDiscoveredPeer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? host = null,Object? port = null,Object? addresses = null,Object? libraryId = freezed,Object? ed25519PublicKey = freezed,Object? x25519PublicKey = freezed,Object? discoveredAt = null,}) {
  return _then(_FrbDiscoveredPeer(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,addresses: null == addresses ? _self._addresses : addresses // ignore: cast_nullable_to_non_nullable
as List<String>,libraryId: freezed == libraryId ? _self.libraryId : libraryId // ignore: cast_nullable_to_non_nullable
as String?,ed25519PublicKey: freezed == ed25519PublicKey ? _self.ed25519PublicKey : ed25519PublicKey // ignore: cast_nullable_to_non_nullable
as String?,x25519PublicKey: freezed == x25519PublicKey ? _self.x25519PublicKey : x25519PublicKey // ignore: cast_nullable_to_non_nullable
as String?,discoveredAt: null == discoveredAt ? _self.discoveredAt : discoveredAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$FrbFieldGap {

 String get field; PlatformInt64 get missing;
/// Create a copy of FrbFieldGap
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbFieldGapCopyWith<FrbFieldGap> get copyWith => _$FrbFieldGapCopyWithImpl<FrbFieldGap>(this as FrbFieldGap, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbFieldGap&&(identical(other.field, field) || other.field == field)&&(identical(other.missing, missing) || other.missing == missing));
}


@override
int get hashCode => Object.hash(runtimeType,field,missing);

@override
String toString() {
  return 'FrbFieldGap(field: $field, missing: $missing)';
}


}

/// @nodoc
abstract mixin class $FrbFieldGapCopyWith<$Res>  {
  factory $FrbFieldGapCopyWith(FrbFieldGap value, $Res Function(FrbFieldGap) _then) = _$FrbFieldGapCopyWithImpl;
@useResult
$Res call({
 String field, PlatformInt64 missing
});




}
/// @nodoc
class _$FrbFieldGapCopyWithImpl<$Res>
    implements $FrbFieldGapCopyWith<$Res> {
  _$FrbFieldGapCopyWithImpl(this._self, this._then);

  final FrbFieldGap _self;
  final $Res Function(FrbFieldGap) _then;

/// Create a copy of FrbFieldGap
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? field = null,Object? missing = null,}) {
  return _then(_self.copyWith(
field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,missing: null == missing ? _self.missing : missing // ignore: cast_nullable_to_non_nullable
as PlatformInt64,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbFieldGap].
extension FrbFieldGapPatterns on FrbFieldGap {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbFieldGap value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbFieldGap() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbFieldGap value)  $default,){
final _that = this;
switch (_that) {
case _FrbFieldGap():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbFieldGap value)?  $default,){
final _that = this;
switch (_that) {
case _FrbFieldGap() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String field,  PlatformInt64 missing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbFieldGap() when $default != null:
return $default(_that.field,_that.missing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String field,  PlatformInt64 missing)  $default,) {final _that = this;
switch (_that) {
case _FrbFieldGap():
return $default(_that.field,_that.missing);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String field,  PlatformInt64 missing)?  $default,) {final _that = this;
switch (_that) {
case _FrbFieldGap() when $default != null:
return $default(_that.field,_that.missing);case _:
  return null;

}
}

}

/// @nodoc


class _FrbFieldGap implements FrbFieldGap {
  const _FrbFieldGap({required this.field, required this.missing});
  

@override final  String field;
@override final  PlatformInt64 missing;

/// Create a copy of FrbFieldGap
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbFieldGapCopyWith<_FrbFieldGap> get copyWith => __$FrbFieldGapCopyWithImpl<_FrbFieldGap>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbFieldGap&&(identical(other.field, field) || other.field == field)&&(identical(other.missing, missing) || other.missing == missing));
}


@override
int get hashCode => Object.hash(runtimeType,field,missing);

@override
String toString() {
  return 'FrbFieldGap(field: $field, missing: $missing)';
}


}

/// @nodoc
abstract mixin class _$FrbFieldGapCopyWith<$Res> implements $FrbFieldGapCopyWith<$Res> {
  factory _$FrbFieldGapCopyWith(_FrbFieldGap value, $Res Function(_FrbFieldGap) _then) = __$FrbFieldGapCopyWithImpl;
@override @useResult
$Res call({
 String field, PlatformInt64 missing
});




}
/// @nodoc
class __$FrbFieldGapCopyWithImpl<$Res>
    implements _$FrbFieldGapCopyWith<$Res> {
  __$FrbFieldGapCopyWithImpl(this._self, this._then);

  final _FrbFieldGap _self;
  final $Res Function(_FrbFieldGap) _then;

/// Create a copy of FrbFieldGap
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? field = null,Object? missing = null,}) {
  return _then(_FrbFieldGap(
field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,missing: null == missing ? _self.missing : missing // ignore: cast_nullable_to_non_nullable
as PlatformInt64,
  ));
}


}

/// @nodoc
mixin _$FrbFillProgress {

 String get batchId; String get status; PlatformInt64 get total; PlatformInt64 get done; PlatformInt64 get filled; PlatformInt64 get skipped; PlatformInt64 get errored; String? get currentTitle; String? get missingField;
/// Create a copy of FrbFillProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbFillProgressCopyWith<FrbFillProgress> get copyWith => _$FrbFillProgressCopyWithImpl<FrbFillProgress>(this as FrbFillProgress, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbFillProgress&&(identical(other.batchId, batchId) || other.batchId == batchId)&&(identical(other.status, status) || other.status == status)&&(identical(other.total, total) || other.total == total)&&(identical(other.done, done) || other.done == done)&&(identical(other.filled, filled) || other.filled == filled)&&(identical(other.skipped, skipped) || other.skipped == skipped)&&(identical(other.errored, errored) || other.errored == errored)&&(identical(other.currentTitle, currentTitle) || other.currentTitle == currentTitle)&&(identical(other.missingField, missingField) || other.missingField == missingField));
}


@override
int get hashCode => Object.hash(runtimeType,batchId,status,total,done,filled,skipped,errored,currentTitle,missingField);

@override
String toString() {
  return 'FrbFillProgress(batchId: $batchId, status: $status, total: $total, done: $done, filled: $filled, skipped: $skipped, errored: $errored, currentTitle: $currentTitle, missingField: $missingField)';
}


}

/// @nodoc
abstract mixin class $FrbFillProgressCopyWith<$Res>  {
  factory $FrbFillProgressCopyWith(FrbFillProgress value, $Res Function(FrbFillProgress) _then) = _$FrbFillProgressCopyWithImpl;
@useResult
$Res call({
 String batchId, String status, PlatformInt64 total, PlatformInt64 done, PlatformInt64 filled, PlatformInt64 skipped, PlatformInt64 errored, String? currentTitle, String? missingField
});




}
/// @nodoc
class _$FrbFillProgressCopyWithImpl<$Res>
    implements $FrbFillProgressCopyWith<$Res> {
  _$FrbFillProgressCopyWithImpl(this._self, this._then);

  final FrbFillProgress _self;
  final $Res Function(FrbFillProgress) _then;

/// Create a copy of FrbFillProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? batchId = null,Object? status = null,Object? total = null,Object? done = null,Object? filled = null,Object? skipped = null,Object? errored = null,Object? currentTitle = freezed,Object? missingField = freezed,}) {
  return _then(_self.copyWith(
batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as PlatformInt64,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as PlatformInt64,filled: null == filled ? _self.filled : filled // ignore: cast_nullable_to_non_nullable
as PlatformInt64,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as PlatformInt64,errored: null == errored ? _self.errored : errored // ignore: cast_nullable_to_non_nullable
as PlatformInt64,currentTitle: freezed == currentTitle ? _self.currentTitle : currentTitle // ignore: cast_nullable_to_non_nullable
as String?,missingField: freezed == missingField ? _self.missingField : missingField // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbFillProgress].
extension FrbFillProgressPatterns on FrbFillProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbFillProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbFillProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbFillProgress value)  $default,){
final _that = this;
switch (_that) {
case _FrbFillProgress():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbFillProgress value)?  $default,){
final _that = this;
switch (_that) {
case _FrbFillProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String batchId,  String status,  PlatformInt64 total,  PlatformInt64 done,  PlatformInt64 filled,  PlatformInt64 skipped,  PlatformInt64 errored,  String? currentTitle,  String? missingField)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbFillProgress() when $default != null:
return $default(_that.batchId,_that.status,_that.total,_that.done,_that.filled,_that.skipped,_that.errored,_that.currentTitle,_that.missingField);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String batchId,  String status,  PlatformInt64 total,  PlatformInt64 done,  PlatformInt64 filled,  PlatformInt64 skipped,  PlatformInt64 errored,  String? currentTitle,  String? missingField)  $default,) {final _that = this;
switch (_that) {
case _FrbFillProgress():
return $default(_that.batchId,_that.status,_that.total,_that.done,_that.filled,_that.skipped,_that.errored,_that.currentTitle,_that.missingField);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String batchId,  String status,  PlatformInt64 total,  PlatformInt64 done,  PlatformInt64 filled,  PlatformInt64 skipped,  PlatformInt64 errored,  String? currentTitle,  String? missingField)?  $default,) {final _that = this;
switch (_that) {
case _FrbFillProgress() when $default != null:
return $default(_that.batchId,_that.status,_that.total,_that.done,_that.filled,_that.skipped,_that.errored,_that.currentTitle,_that.missingField);case _:
  return null;

}
}

}

/// @nodoc


class _FrbFillProgress implements FrbFillProgress {
  const _FrbFillProgress({required this.batchId, required this.status, required this.total, required this.done, required this.filled, required this.skipped, required this.errored, this.currentTitle, this.missingField});
  

@override final  String batchId;
@override final  String status;
@override final  PlatformInt64 total;
@override final  PlatformInt64 done;
@override final  PlatformInt64 filled;
@override final  PlatformInt64 skipped;
@override final  PlatformInt64 errored;
@override final  String? currentTitle;
@override final  String? missingField;

/// Create a copy of FrbFillProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbFillProgressCopyWith<_FrbFillProgress> get copyWith => __$FrbFillProgressCopyWithImpl<_FrbFillProgress>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbFillProgress&&(identical(other.batchId, batchId) || other.batchId == batchId)&&(identical(other.status, status) || other.status == status)&&(identical(other.total, total) || other.total == total)&&(identical(other.done, done) || other.done == done)&&(identical(other.filled, filled) || other.filled == filled)&&(identical(other.skipped, skipped) || other.skipped == skipped)&&(identical(other.errored, errored) || other.errored == errored)&&(identical(other.currentTitle, currentTitle) || other.currentTitle == currentTitle)&&(identical(other.missingField, missingField) || other.missingField == missingField));
}


@override
int get hashCode => Object.hash(runtimeType,batchId,status,total,done,filled,skipped,errored,currentTitle,missingField);

@override
String toString() {
  return 'FrbFillProgress(batchId: $batchId, status: $status, total: $total, done: $done, filled: $filled, skipped: $skipped, errored: $errored, currentTitle: $currentTitle, missingField: $missingField)';
}


}

/// @nodoc
abstract mixin class _$FrbFillProgressCopyWith<$Res> implements $FrbFillProgressCopyWith<$Res> {
  factory _$FrbFillProgressCopyWith(_FrbFillProgress value, $Res Function(_FrbFillProgress) _then) = __$FrbFillProgressCopyWithImpl;
@override @useResult
$Res call({
 String batchId, String status, PlatformInt64 total, PlatformInt64 done, PlatformInt64 filled, PlatformInt64 skipped, PlatformInt64 errored, String? currentTitle, String? missingField
});




}
/// @nodoc
class __$FrbFillProgressCopyWithImpl<$Res>
    implements _$FrbFillProgressCopyWith<$Res> {
  __$FrbFillProgressCopyWithImpl(this._self, this._then);

  final _FrbFillProgress _self;
  final $Res Function(_FrbFillProgress) _then;

/// Create a copy of FrbFillProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? batchId = null,Object? status = null,Object? total = null,Object? done = null,Object? filled = null,Object? skipped = null,Object? errored = null,Object? currentTitle = freezed,Object? missingField = freezed,}) {
  return _then(_FrbFillProgress(
batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as PlatformInt64,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as PlatformInt64,filled: null == filled ? _self.filled : filled // ignore: cast_nullable_to_non_nullable
as PlatformInt64,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as PlatformInt64,errored: null == errored ? _self.errored : errored // ignore: cast_nullable_to_non_nullable
as PlatformInt64,currentTitle: freezed == currentTitle ? _self.currentTitle : currentTitle // ignore: cast_nullable_to_non_nullable
as String?,missingField: freezed == missingField ? _self.missingField : missingField // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$FrbFilledBook {

 String get bookId; String get title; String? get coverUrl; List<FrbFilledField> get fields;
/// Create a copy of FrbFilledBook
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbFilledBookCopyWith<FrbFilledBook> get copyWith => _$FrbFilledBookCopyWithImpl<FrbFilledBook>(this as FrbFilledBook, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbFilledBook&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.title, title) || other.title == title)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&const DeepCollectionEquality().equals(other.fields, fields));
}


@override
int get hashCode => Object.hash(runtimeType,bookId,title,coverUrl,const DeepCollectionEquality().hash(fields));

@override
String toString() {
  return 'FrbFilledBook(bookId: $bookId, title: $title, coverUrl: $coverUrl, fields: $fields)';
}


}

/// @nodoc
abstract mixin class $FrbFilledBookCopyWith<$Res>  {
  factory $FrbFilledBookCopyWith(FrbFilledBook value, $Res Function(FrbFilledBook) _then) = _$FrbFilledBookCopyWithImpl;
@useResult
$Res call({
 String bookId, String title, String? coverUrl, List<FrbFilledField> fields
});




}
/// @nodoc
class _$FrbFilledBookCopyWithImpl<$Res>
    implements $FrbFilledBookCopyWith<$Res> {
  _$FrbFilledBookCopyWithImpl(this._self, this._then);

  final FrbFilledBook _self;
  final $Res Function(FrbFilledBook) _then;

/// Create a copy of FrbFilledBook
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookId = null,Object? title = null,Object? coverUrl = freezed,Object? fields = null,}) {
  return _then(_self.copyWith(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<FrbFilledField>,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbFilledBook].
extension FrbFilledBookPatterns on FrbFilledBook {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbFilledBook value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbFilledBook() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbFilledBook value)  $default,){
final _that = this;
switch (_that) {
case _FrbFilledBook():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbFilledBook value)?  $default,){
final _that = this;
switch (_that) {
case _FrbFilledBook() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bookId,  String title,  String? coverUrl,  List<FrbFilledField> fields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbFilledBook() when $default != null:
return $default(_that.bookId,_that.title,_that.coverUrl,_that.fields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bookId,  String title,  String? coverUrl,  List<FrbFilledField> fields)  $default,) {final _that = this;
switch (_that) {
case _FrbFilledBook():
return $default(_that.bookId,_that.title,_that.coverUrl,_that.fields);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bookId,  String title,  String? coverUrl,  List<FrbFilledField> fields)?  $default,) {final _that = this;
switch (_that) {
case _FrbFilledBook() when $default != null:
return $default(_that.bookId,_that.title,_that.coverUrl,_that.fields);case _:
  return null;

}
}

}

/// @nodoc


class _FrbFilledBook implements FrbFilledBook {
  const _FrbFilledBook({required this.bookId, required this.title, this.coverUrl, required final  List<FrbFilledField> fields}): _fields = fields;
  

@override final  String bookId;
@override final  String title;
@override final  String? coverUrl;
 final  List<FrbFilledField> _fields;
@override List<FrbFilledField> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}


/// Create a copy of FrbFilledBook
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbFilledBookCopyWith<_FrbFilledBook> get copyWith => __$FrbFilledBookCopyWithImpl<_FrbFilledBook>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbFilledBook&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.title, title) || other.title == title)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&const DeepCollectionEquality().equals(other._fields, _fields));
}


@override
int get hashCode => Object.hash(runtimeType,bookId,title,coverUrl,const DeepCollectionEquality().hash(_fields));

@override
String toString() {
  return 'FrbFilledBook(bookId: $bookId, title: $title, coverUrl: $coverUrl, fields: $fields)';
}


}

/// @nodoc
abstract mixin class _$FrbFilledBookCopyWith<$Res> implements $FrbFilledBookCopyWith<$Res> {
  factory _$FrbFilledBookCopyWith(_FrbFilledBook value, $Res Function(_FrbFilledBook) _then) = __$FrbFilledBookCopyWithImpl;
@override @useResult
$Res call({
 String bookId, String title, String? coverUrl, List<FrbFilledField> fields
});




}
/// @nodoc
class __$FrbFilledBookCopyWithImpl<$Res>
    implements _$FrbFilledBookCopyWith<$Res> {
  __$FrbFilledBookCopyWithImpl(this._self, this._then);

  final _FrbFilledBook _self;
  final $Res Function(_FrbFilledBook) _then;

/// Create a copy of FrbFilledBook
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookId = null,Object? title = null,Object? coverUrl = freezed,Object? fields = null,}) {
  return _then(_FrbFilledBook(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<FrbFilledField>,
  ));
}


}

/// @nodoc
mixin _$FrbFilledField {

 PlatformInt64 get journalId; String get batchId; String get field; String get value;
/// Create a copy of FrbFilledField
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbFilledFieldCopyWith<FrbFilledField> get copyWith => _$FrbFilledFieldCopyWithImpl<FrbFilledField>(this as FrbFilledField, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbFilledField&&(identical(other.journalId, journalId) || other.journalId == journalId)&&(identical(other.batchId, batchId) || other.batchId == batchId)&&(identical(other.field, field) || other.field == field)&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode => Object.hash(runtimeType,journalId,batchId,field,value);

@override
String toString() {
  return 'FrbFilledField(journalId: $journalId, batchId: $batchId, field: $field, value: $value)';
}


}

/// @nodoc
abstract mixin class $FrbFilledFieldCopyWith<$Res>  {
  factory $FrbFilledFieldCopyWith(FrbFilledField value, $Res Function(FrbFilledField) _then) = _$FrbFilledFieldCopyWithImpl;
@useResult
$Res call({
 PlatformInt64 journalId, String batchId, String field, String value
});




}
/// @nodoc
class _$FrbFilledFieldCopyWithImpl<$Res>
    implements $FrbFilledFieldCopyWith<$Res> {
  _$FrbFilledFieldCopyWithImpl(this._self, this._then);

  final FrbFilledField _self;
  final $Res Function(FrbFilledField) _then;

/// Create a copy of FrbFilledField
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? journalId = null,Object? batchId = null,Object? field = null,Object? value = null,}) {
  return _then(_self.copyWith(
journalId: null == journalId ? _self.journalId : journalId // ignore: cast_nullable_to_non_nullable
as PlatformInt64,batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as String,field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbFilledField].
extension FrbFilledFieldPatterns on FrbFilledField {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbFilledField value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbFilledField() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbFilledField value)  $default,){
final _that = this;
switch (_that) {
case _FrbFilledField():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbFilledField value)?  $default,){
final _that = this;
switch (_that) {
case _FrbFilledField() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PlatformInt64 journalId,  String batchId,  String field,  String value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbFilledField() when $default != null:
return $default(_that.journalId,_that.batchId,_that.field,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PlatformInt64 journalId,  String batchId,  String field,  String value)  $default,) {final _that = this;
switch (_that) {
case _FrbFilledField():
return $default(_that.journalId,_that.batchId,_that.field,_that.value);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PlatformInt64 journalId,  String batchId,  String field,  String value)?  $default,) {final _that = this;
switch (_that) {
case _FrbFilledField() when $default != null:
return $default(_that.journalId,_that.batchId,_that.field,_that.value);case _:
  return null;

}
}

}

/// @nodoc


class _FrbFilledField implements FrbFilledField {
  const _FrbFilledField({required this.journalId, required this.batchId, required this.field, required this.value});
  

@override final  PlatformInt64 journalId;
@override final  String batchId;
@override final  String field;
@override final  String value;

/// Create a copy of FrbFilledField
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbFilledFieldCopyWith<_FrbFilledField> get copyWith => __$FrbFilledFieldCopyWithImpl<_FrbFilledField>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbFilledField&&(identical(other.journalId, journalId) || other.journalId == journalId)&&(identical(other.batchId, batchId) || other.batchId == batchId)&&(identical(other.field, field) || other.field == field)&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode => Object.hash(runtimeType,journalId,batchId,field,value);

@override
String toString() {
  return 'FrbFilledField(journalId: $journalId, batchId: $batchId, field: $field, value: $value)';
}


}

/// @nodoc
abstract mixin class _$FrbFilledFieldCopyWith<$Res> implements $FrbFilledFieldCopyWith<$Res> {
  factory _$FrbFilledFieldCopyWith(_FrbFilledField value, $Res Function(_FrbFilledField) _then) = __$FrbFilledFieldCopyWithImpl;
@override @useResult
$Res call({
 PlatformInt64 journalId, String batchId, String field, String value
});




}
/// @nodoc
class __$FrbFilledFieldCopyWithImpl<$Res>
    implements _$FrbFilledFieldCopyWith<$Res> {
  __$FrbFilledFieldCopyWithImpl(this._self, this._then);

  final _FrbFilledField _self;
  final $Res Function(_FrbFilledField) _then;

/// Create a copy of FrbFilledField
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? journalId = null,Object? batchId = null,Object? field = null,Object? value = null,}) {
  return _then(_FrbFilledField(
journalId: null == journalId ? _self.journalId : journalId // ignore: cast_nullable_to_non_nullable
as PlatformInt64,batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as String,field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$FrbHubBorrowRequest {

 PlatformInt64 get id; String get requesterNodeId; String get lenderNodeId; String get isbn; String get bookTitle; String get status; String get createdAt; String? get resolvedAt; String? get requesterDisplayName; String? get lenderDisplayName; bool get sealed; bool get unreadable; bool get loanNotRecorded; bool get loanJustRecorded; String? get localBookTitle;
/// Create a copy of FrbHubBorrowRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbHubBorrowRequestCopyWith<FrbHubBorrowRequest> get copyWith => _$FrbHubBorrowRequestCopyWithImpl<FrbHubBorrowRequest>(this as FrbHubBorrowRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbHubBorrowRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.requesterNodeId, requesterNodeId) || other.requesterNodeId == requesterNodeId)&&(identical(other.lenderNodeId, lenderNodeId) || other.lenderNodeId == lenderNodeId)&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.bookTitle, bookTitle) || other.bookTitle == bookTitle)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.requesterDisplayName, requesterDisplayName) || other.requesterDisplayName == requesterDisplayName)&&(identical(other.lenderDisplayName, lenderDisplayName) || other.lenderDisplayName == lenderDisplayName)&&(identical(other.sealed, sealed) || other.sealed == sealed)&&(identical(other.unreadable, unreadable) || other.unreadable == unreadable)&&(identical(other.loanNotRecorded, loanNotRecorded) || other.loanNotRecorded == loanNotRecorded)&&(identical(other.loanJustRecorded, loanJustRecorded) || other.loanJustRecorded == loanJustRecorded)&&(identical(other.localBookTitle, localBookTitle) || other.localBookTitle == localBookTitle));
}


@override
int get hashCode => Object.hash(runtimeType,id,requesterNodeId,lenderNodeId,isbn,bookTitle,status,createdAt,resolvedAt,requesterDisplayName,lenderDisplayName,sealed,unreadable,loanNotRecorded,loanJustRecorded,localBookTitle);

@override
String toString() {
  return 'FrbHubBorrowRequest(id: $id, requesterNodeId: $requesterNodeId, lenderNodeId: $lenderNodeId, isbn: $isbn, bookTitle: $bookTitle, status: $status, createdAt: $createdAt, resolvedAt: $resolvedAt, requesterDisplayName: $requesterDisplayName, lenderDisplayName: $lenderDisplayName, sealed: $sealed, unreadable: $unreadable, loanNotRecorded: $loanNotRecorded, loanJustRecorded: $loanJustRecorded, localBookTitle: $localBookTitle)';
}


}

/// @nodoc
abstract mixin class $FrbHubBorrowRequestCopyWith<$Res>  {
  factory $FrbHubBorrowRequestCopyWith(FrbHubBorrowRequest value, $Res Function(FrbHubBorrowRequest) _then) = _$FrbHubBorrowRequestCopyWithImpl;
@useResult
$Res call({
 PlatformInt64 id, String requesterNodeId, String lenderNodeId, String isbn, String bookTitle, String status, String createdAt, String? resolvedAt, String? requesterDisplayName, String? lenderDisplayName, bool sealed, bool unreadable, bool loanNotRecorded, bool loanJustRecorded, String? localBookTitle
});




}
/// @nodoc
class _$FrbHubBorrowRequestCopyWithImpl<$Res>
    implements $FrbHubBorrowRequestCopyWith<$Res> {
  _$FrbHubBorrowRequestCopyWithImpl(this._self, this._then);

  final FrbHubBorrowRequest _self;
  final $Res Function(FrbHubBorrowRequest) _then;

/// Create a copy of FrbHubBorrowRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? requesterNodeId = null,Object? lenderNodeId = null,Object? isbn = null,Object? bookTitle = null,Object? status = null,Object? createdAt = null,Object? resolvedAt = freezed,Object? requesterDisplayName = freezed,Object? lenderDisplayName = freezed,Object? sealed = null,Object? unreadable = null,Object? loanNotRecorded = null,Object? loanJustRecorded = null,Object? localBookTitle = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as PlatformInt64,requesterNodeId: null == requesterNodeId ? _self.requesterNodeId : requesterNodeId // ignore: cast_nullable_to_non_nullable
as String,lenderNodeId: null == lenderNodeId ? _self.lenderNodeId : lenderNodeId // ignore: cast_nullable_to_non_nullable
as String,isbn: null == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String,bookTitle: null == bookTitle ? _self.bookTitle : bookTitle // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as String?,requesterDisplayName: freezed == requesterDisplayName ? _self.requesterDisplayName : requesterDisplayName // ignore: cast_nullable_to_non_nullable
as String?,lenderDisplayName: freezed == lenderDisplayName ? _self.lenderDisplayName : lenderDisplayName // ignore: cast_nullable_to_non_nullable
as String?,sealed: null == sealed ? _self.sealed : sealed // ignore: cast_nullable_to_non_nullable
as bool,unreadable: null == unreadable ? _self.unreadable : unreadable // ignore: cast_nullable_to_non_nullable
as bool,loanNotRecorded: null == loanNotRecorded ? _self.loanNotRecorded : loanNotRecorded // ignore: cast_nullable_to_non_nullable
as bool,loanJustRecorded: null == loanJustRecorded ? _self.loanJustRecorded : loanJustRecorded // ignore: cast_nullable_to_non_nullable
as bool,localBookTitle: freezed == localBookTitle ? _self.localBookTitle : localBookTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbHubBorrowRequest].
extension FrbHubBorrowRequestPatterns on FrbHubBorrowRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbHubBorrowRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbHubBorrowRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbHubBorrowRequest value)  $default,){
final _that = this;
switch (_that) {
case _FrbHubBorrowRequest():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbHubBorrowRequest value)?  $default,){
final _that = this;
switch (_that) {
case _FrbHubBorrowRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PlatformInt64 id,  String requesterNodeId,  String lenderNodeId,  String isbn,  String bookTitle,  String status,  String createdAt,  String? resolvedAt,  String? requesterDisplayName,  String? lenderDisplayName,  bool sealed,  bool unreadable,  bool loanNotRecorded,  bool loanJustRecorded,  String? localBookTitle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbHubBorrowRequest() when $default != null:
return $default(_that.id,_that.requesterNodeId,_that.lenderNodeId,_that.isbn,_that.bookTitle,_that.status,_that.createdAt,_that.resolvedAt,_that.requesterDisplayName,_that.lenderDisplayName,_that.sealed,_that.unreadable,_that.loanNotRecorded,_that.loanJustRecorded,_that.localBookTitle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PlatformInt64 id,  String requesterNodeId,  String lenderNodeId,  String isbn,  String bookTitle,  String status,  String createdAt,  String? resolvedAt,  String? requesterDisplayName,  String? lenderDisplayName,  bool sealed,  bool unreadable,  bool loanNotRecorded,  bool loanJustRecorded,  String? localBookTitle)  $default,) {final _that = this;
switch (_that) {
case _FrbHubBorrowRequest():
return $default(_that.id,_that.requesterNodeId,_that.lenderNodeId,_that.isbn,_that.bookTitle,_that.status,_that.createdAt,_that.resolvedAt,_that.requesterDisplayName,_that.lenderDisplayName,_that.sealed,_that.unreadable,_that.loanNotRecorded,_that.loanJustRecorded,_that.localBookTitle);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PlatformInt64 id,  String requesterNodeId,  String lenderNodeId,  String isbn,  String bookTitle,  String status,  String createdAt,  String? resolvedAt,  String? requesterDisplayName,  String? lenderDisplayName,  bool sealed,  bool unreadable,  bool loanNotRecorded,  bool loanJustRecorded,  String? localBookTitle)?  $default,) {final _that = this;
switch (_that) {
case _FrbHubBorrowRequest() when $default != null:
return $default(_that.id,_that.requesterNodeId,_that.lenderNodeId,_that.isbn,_that.bookTitle,_that.status,_that.createdAt,_that.resolvedAt,_that.requesterDisplayName,_that.lenderDisplayName,_that.sealed,_that.unreadable,_that.loanNotRecorded,_that.loanJustRecorded,_that.localBookTitle);case _:
  return null;

}
}

}

/// @nodoc


class _FrbHubBorrowRequest implements FrbHubBorrowRequest {
  const _FrbHubBorrowRequest({required this.id, required this.requesterNodeId, required this.lenderNodeId, required this.isbn, required this.bookTitle, required this.status, required this.createdAt, this.resolvedAt, this.requesterDisplayName, this.lenderDisplayName, required this.sealed, required this.unreadable, required this.loanNotRecorded, required this.loanJustRecorded, this.localBookTitle});
  

@override final  PlatformInt64 id;
@override final  String requesterNodeId;
@override final  String lenderNodeId;
@override final  String isbn;
@override final  String bookTitle;
@override final  String status;
@override final  String createdAt;
@override final  String? resolvedAt;
@override final  String? requesterDisplayName;
@override final  String? lenderDisplayName;
@override final  bool sealed;
@override final  bool unreadable;
@override final  bool loanNotRecorded;
@override final  bool loanJustRecorded;
@override final  String? localBookTitle;

/// Create a copy of FrbHubBorrowRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbHubBorrowRequestCopyWith<_FrbHubBorrowRequest> get copyWith => __$FrbHubBorrowRequestCopyWithImpl<_FrbHubBorrowRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbHubBorrowRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.requesterNodeId, requesterNodeId) || other.requesterNodeId == requesterNodeId)&&(identical(other.lenderNodeId, lenderNodeId) || other.lenderNodeId == lenderNodeId)&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.bookTitle, bookTitle) || other.bookTitle == bookTitle)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.requesterDisplayName, requesterDisplayName) || other.requesterDisplayName == requesterDisplayName)&&(identical(other.lenderDisplayName, lenderDisplayName) || other.lenderDisplayName == lenderDisplayName)&&(identical(other.sealed, sealed) || other.sealed == sealed)&&(identical(other.unreadable, unreadable) || other.unreadable == unreadable)&&(identical(other.loanNotRecorded, loanNotRecorded) || other.loanNotRecorded == loanNotRecorded)&&(identical(other.loanJustRecorded, loanJustRecorded) || other.loanJustRecorded == loanJustRecorded)&&(identical(other.localBookTitle, localBookTitle) || other.localBookTitle == localBookTitle));
}


@override
int get hashCode => Object.hash(runtimeType,id,requesterNodeId,lenderNodeId,isbn,bookTitle,status,createdAt,resolvedAt,requesterDisplayName,lenderDisplayName,sealed,unreadable,loanNotRecorded,loanJustRecorded,localBookTitle);

@override
String toString() {
  return 'FrbHubBorrowRequest(id: $id, requesterNodeId: $requesterNodeId, lenderNodeId: $lenderNodeId, isbn: $isbn, bookTitle: $bookTitle, status: $status, createdAt: $createdAt, resolvedAt: $resolvedAt, requesterDisplayName: $requesterDisplayName, lenderDisplayName: $lenderDisplayName, sealed: $sealed, unreadable: $unreadable, loanNotRecorded: $loanNotRecorded, loanJustRecorded: $loanJustRecorded, localBookTitle: $localBookTitle)';
}


}

/// @nodoc
abstract mixin class _$FrbHubBorrowRequestCopyWith<$Res> implements $FrbHubBorrowRequestCopyWith<$Res> {
  factory _$FrbHubBorrowRequestCopyWith(_FrbHubBorrowRequest value, $Res Function(_FrbHubBorrowRequest) _then) = __$FrbHubBorrowRequestCopyWithImpl;
@override @useResult
$Res call({
 PlatformInt64 id, String requesterNodeId, String lenderNodeId, String isbn, String bookTitle, String status, String createdAt, String? resolvedAt, String? requesterDisplayName, String? lenderDisplayName, bool sealed, bool unreadable, bool loanNotRecorded, bool loanJustRecorded, String? localBookTitle
});




}
/// @nodoc
class __$FrbHubBorrowRequestCopyWithImpl<$Res>
    implements _$FrbHubBorrowRequestCopyWith<$Res> {
  __$FrbHubBorrowRequestCopyWithImpl(this._self, this._then);

  final _FrbHubBorrowRequest _self;
  final $Res Function(_FrbHubBorrowRequest) _then;

/// Create a copy of FrbHubBorrowRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? requesterNodeId = null,Object? lenderNodeId = null,Object? isbn = null,Object? bookTitle = null,Object? status = null,Object? createdAt = null,Object? resolvedAt = freezed,Object? requesterDisplayName = freezed,Object? lenderDisplayName = freezed,Object? sealed = null,Object? unreadable = null,Object? loanNotRecorded = null,Object? loanJustRecorded = null,Object? localBookTitle = freezed,}) {
  return _then(_FrbHubBorrowRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as PlatformInt64,requesterNodeId: null == requesterNodeId ? _self.requesterNodeId : requesterNodeId // ignore: cast_nullable_to_non_nullable
as String,lenderNodeId: null == lenderNodeId ? _self.lenderNodeId : lenderNodeId // ignore: cast_nullable_to_non_nullable
as String,isbn: null == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String,bookTitle: null == bookTitle ? _self.bookTitle : bookTitle // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as String?,requesterDisplayName: freezed == requesterDisplayName ? _self.requesterDisplayName : requesterDisplayName // ignore: cast_nullable_to_non_nullable
as String?,lenderDisplayName: freezed == lenderDisplayName ? _self.lenderDisplayName : lenderDisplayName // ignore: cast_nullable_to_non_nullable
as String?,sealed: null == sealed ? _self.sealed : sealed // ignore: cast_nullable_to_non_nullable
as bool,unreadable: null == unreadable ? _self.unreadable : unreadable // ignore: cast_nullable_to_non_nullable
as bool,loanNotRecorded: null == loanNotRecorded ? _self.loanNotRecorded : loanNotRecorded // ignore: cast_nullable_to_non_nullable
as bool,loanJustRecorded: null == loanJustRecorded ? _self.loanJustRecorded : loanJustRecorded // ignore: cast_nullable_to_non_nullable
as bool,localBookTitle: freezed == localBookTitle ? _self.localBookTitle : localBookTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$FrbHubFollow {

 PlatformInt64 get id; String get followerNodeId; String get followedNodeId; String get status; String get createdAt; String? get resolvedAt; String? get followerDisplayName; String? get encryptedContact; String? get followerX25519PublicKey; String? get followerAppVersion; String? get encryptedCatalogKey; String? get catalogReaderStatus;
/// Create a copy of FrbHubFollow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbHubFollowCopyWith<FrbHubFollow> get copyWith => _$FrbHubFollowCopyWithImpl<FrbHubFollow>(this as FrbHubFollow, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbHubFollow&&(identical(other.id, id) || other.id == id)&&(identical(other.followerNodeId, followerNodeId) || other.followerNodeId == followerNodeId)&&(identical(other.followedNodeId, followedNodeId) || other.followedNodeId == followedNodeId)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.followerDisplayName, followerDisplayName) || other.followerDisplayName == followerDisplayName)&&(identical(other.encryptedContact, encryptedContact) || other.encryptedContact == encryptedContact)&&(identical(other.followerX25519PublicKey, followerX25519PublicKey) || other.followerX25519PublicKey == followerX25519PublicKey)&&(identical(other.followerAppVersion, followerAppVersion) || other.followerAppVersion == followerAppVersion)&&(identical(other.encryptedCatalogKey, encryptedCatalogKey) || other.encryptedCatalogKey == encryptedCatalogKey)&&(identical(other.catalogReaderStatus, catalogReaderStatus) || other.catalogReaderStatus == catalogReaderStatus));
}


@override
int get hashCode => Object.hash(runtimeType,id,followerNodeId,followedNodeId,status,createdAt,resolvedAt,followerDisplayName,encryptedContact,followerX25519PublicKey,followerAppVersion,encryptedCatalogKey,catalogReaderStatus);

@override
String toString() {
  return 'FrbHubFollow(id: $id, followerNodeId: $followerNodeId, followedNodeId: $followedNodeId, status: $status, createdAt: $createdAt, resolvedAt: $resolvedAt, followerDisplayName: $followerDisplayName, encryptedContact: $encryptedContact, followerX25519PublicKey: $followerX25519PublicKey, followerAppVersion: $followerAppVersion, encryptedCatalogKey: $encryptedCatalogKey, catalogReaderStatus: $catalogReaderStatus)';
}


}

/// @nodoc
abstract mixin class $FrbHubFollowCopyWith<$Res>  {
  factory $FrbHubFollowCopyWith(FrbHubFollow value, $Res Function(FrbHubFollow) _then) = _$FrbHubFollowCopyWithImpl;
@useResult
$Res call({
 PlatformInt64 id, String followerNodeId, String followedNodeId, String status, String createdAt, String? resolvedAt, String? followerDisplayName, String? encryptedContact, String? followerX25519PublicKey, String? followerAppVersion, String? encryptedCatalogKey, String? catalogReaderStatus
});




}
/// @nodoc
class _$FrbHubFollowCopyWithImpl<$Res>
    implements $FrbHubFollowCopyWith<$Res> {
  _$FrbHubFollowCopyWithImpl(this._self, this._then);

  final FrbHubFollow _self;
  final $Res Function(FrbHubFollow) _then;

/// Create a copy of FrbHubFollow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? followerNodeId = null,Object? followedNodeId = null,Object? status = null,Object? createdAt = null,Object? resolvedAt = freezed,Object? followerDisplayName = freezed,Object? encryptedContact = freezed,Object? followerX25519PublicKey = freezed,Object? followerAppVersion = freezed,Object? encryptedCatalogKey = freezed,Object? catalogReaderStatus = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as PlatformInt64,followerNodeId: null == followerNodeId ? _self.followerNodeId : followerNodeId // ignore: cast_nullable_to_non_nullable
as String,followedNodeId: null == followedNodeId ? _self.followedNodeId : followedNodeId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as String?,followerDisplayName: freezed == followerDisplayName ? _self.followerDisplayName : followerDisplayName // ignore: cast_nullable_to_non_nullable
as String?,encryptedContact: freezed == encryptedContact ? _self.encryptedContact : encryptedContact // ignore: cast_nullable_to_non_nullable
as String?,followerX25519PublicKey: freezed == followerX25519PublicKey ? _self.followerX25519PublicKey : followerX25519PublicKey // ignore: cast_nullable_to_non_nullable
as String?,followerAppVersion: freezed == followerAppVersion ? _self.followerAppVersion : followerAppVersion // ignore: cast_nullable_to_non_nullable
as String?,encryptedCatalogKey: freezed == encryptedCatalogKey ? _self.encryptedCatalogKey : encryptedCatalogKey // ignore: cast_nullable_to_non_nullable
as String?,catalogReaderStatus: freezed == catalogReaderStatus ? _self.catalogReaderStatus : catalogReaderStatus // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbHubFollow].
extension FrbHubFollowPatterns on FrbHubFollow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbHubFollow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbHubFollow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbHubFollow value)  $default,){
final _that = this;
switch (_that) {
case _FrbHubFollow():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbHubFollow value)?  $default,){
final _that = this;
switch (_that) {
case _FrbHubFollow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PlatformInt64 id,  String followerNodeId,  String followedNodeId,  String status,  String createdAt,  String? resolvedAt,  String? followerDisplayName,  String? encryptedContact,  String? followerX25519PublicKey,  String? followerAppVersion,  String? encryptedCatalogKey,  String? catalogReaderStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbHubFollow() when $default != null:
return $default(_that.id,_that.followerNodeId,_that.followedNodeId,_that.status,_that.createdAt,_that.resolvedAt,_that.followerDisplayName,_that.encryptedContact,_that.followerX25519PublicKey,_that.followerAppVersion,_that.encryptedCatalogKey,_that.catalogReaderStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PlatformInt64 id,  String followerNodeId,  String followedNodeId,  String status,  String createdAt,  String? resolvedAt,  String? followerDisplayName,  String? encryptedContact,  String? followerX25519PublicKey,  String? followerAppVersion,  String? encryptedCatalogKey,  String? catalogReaderStatus)  $default,) {final _that = this;
switch (_that) {
case _FrbHubFollow():
return $default(_that.id,_that.followerNodeId,_that.followedNodeId,_that.status,_that.createdAt,_that.resolvedAt,_that.followerDisplayName,_that.encryptedContact,_that.followerX25519PublicKey,_that.followerAppVersion,_that.encryptedCatalogKey,_that.catalogReaderStatus);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PlatformInt64 id,  String followerNodeId,  String followedNodeId,  String status,  String createdAt,  String? resolvedAt,  String? followerDisplayName,  String? encryptedContact,  String? followerX25519PublicKey,  String? followerAppVersion,  String? encryptedCatalogKey,  String? catalogReaderStatus)?  $default,) {final _that = this;
switch (_that) {
case _FrbHubFollow() when $default != null:
return $default(_that.id,_that.followerNodeId,_that.followedNodeId,_that.status,_that.createdAt,_that.resolvedAt,_that.followerDisplayName,_that.encryptedContact,_that.followerX25519PublicKey,_that.followerAppVersion,_that.encryptedCatalogKey,_that.catalogReaderStatus);case _:
  return null;

}
}

}

/// @nodoc


class _FrbHubFollow implements FrbHubFollow {
  const _FrbHubFollow({required this.id, required this.followerNodeId, required this.followedNodeId, required this.status, required this.createdAt, this.resolvedAt, this.followerDisplayName, this.encryptedContact, this.followerX25519PublicKey, this.followerAppVersion, this.encryptedCatalogKey, this.catalogReaderStatus});
  

@override final  PlatformInt64 id;
@override final  String followerNodeId;
@override final  String followedNodeId;
@override final  String status;
@override final  String createdAt;
@override final  String? resolvedAt;
@override final  String? followerDisplayName;
@override final  String? encryptedContact;
@override final  String? followerX25519PublicKey;
@override final  String? followerAppVersion;
@override final  String? encryptedCatalogKey;
@override final  String? catalogReaderStatus;

/// Create a copy of FrbHubFollow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbHubFollowCopyWith<_FrbHubFollow> get copyWith => __$FrbHubFollowCopyWithImpl<_FrbHubFollow>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbHubFollow&&(identical(other.id, id) || other.id == id)&&(identical(other.followerNodeId, followerNodeId) || other.followerNodeId == followerNodeId)&&(identical(other.followedNodeId, followedNodeId) || other.followedNodeId == followedNodeId)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.followerDisplayName, followerDisplayName) || other.followerDisplayName == followerDisplayName)&&(identical(other.encryptedContact, encryptedContact) || other.encryptedContact == encryptedContact)&&(identical(other.followerX25519PublicKey, followerX25519PublicKey) || other.followerX25519PublicKey == followerX25519PublicKey)&&(identical(other.followerAppVersion, followerAppVersion) || other.followerAppVersion == followerAppVersion)&&(identical(other.encryptedCatalogKey, encryptedCatalogKey) || other.encryptedCatalogKey == encryptedCatalogKey)&&(identical(other.catalogReaderStatus, catalogReaderStatus) || other.catalogReaderStatus == catalogReaderStatus));
}


@override
int get hashCode => Object.hash(runtimeType,id,followerNodeId,followedNodeId,status,createdAt,resolvedAt,followerDisplayName,encryptedContact,followerX25519PublicKey,followerAppVersion,encryptedCatalogKey,catalogReaderStatus);

@override
String toString() {
  return 'FrbHubFollow(id: $id, followerNodeId: $followerNodeId, followedNodeId: $followedNodeId, status: $status, createdAt: $createdAt, resolvedAt: $resolvedAt, followerDisplayName: $followerDisplayName, encryptedContact: $encryptedContact, followerX25519PublicKey: $followerX25519PublicKey, followerAppVersion: $followerAppVersion, encryptedCatalogKey: $encryptedCatalogKey, catalogReaderStatus: $catalogReaderStatus)';
}


}

/// @nodoc
abstract mixin class _$FrbHubFollowCopyWith<$Res> implements $FrbHubFollowCopyWith<$Res> {
  factory _$FrbHubFollowCopyWith(_FrbHubFollow value, $Res Function(_FrbHubFollow) _then) = __$FrbHubFollowCopyWithImpl;
@override @useResult
$Res call({
 PlatformInt64 id, String followerNodeId, String followedNodeId, String status, String createdAt, String? resolvedAt, String? followerDisplayName, String? encryptedContact, String? followerX25519PublicKey, String? followerAppVersion, String? encryptedCatalogKey, String? catalogReaderStatus
});




}
/// @nodoc
class __$FrbHubFollowCopyWithImpl<$Res>
    implements _$FrbHubFollowCopyWith<$Res> {
  __$FrbHubFollowCopyWithImpl(this._self, this._then);

  final _FrbHubFollow _self;
  final $Res Function(_FrbHubFollow) _then;

/// Create a copy of FrbHubFollow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? followerNodeId = null,Object? followedNodeId = null,Object? status = null,Object? createdAt = null,Object? resolvedAt = freezed,Object? followerDisplayName = freezed,Object? encryptedContact = freezed,Object? followerX25519PublicKey = freezed,Object? followerAppVersion = freezed,Object? encryptedCatalogKey = freezed,Object? catalogReaderStatus = freezed,}) {
  return _then(_FrbHubFollow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as PlatformInt64,followerNodeId: null == followerNodeId ? _self.followerNodeId : followerNodeId // ignore: cast_nullable_to_non_nullable
as String,followedNodeId: null == followedNodeId ? _self.followedNodeId : followedNodeId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as String?,followerDisplayName: freezed == followerDisplayName ? _self.followerDisplayName : followerDisplayName // ignore: cast_nullable_to_non_nullable
as String?,encryptedContact: freezed == encryptedContact ? _self.encryptedContact : encryptedContact // ignore: cast_nullable_to_non_nullable
as String?,followerX25519PublicKey: freezed == followerX25519PublicKey ? _self.followerX25519PublicKey : followerX25519PublicKey // ignore: cast_nullable_to_non_nullable
as String?,followerAppVersion: freezed == followerAppVersion ? _self.followerAppVersion : followerAppVersion // ignore: cast_nullable_to_non_nullable
as String?,encryptedCatalogKey: freezed == encryptedCatalogKey ? _self.encryptedCatalogKey : encryptedCatalogKey // ignore: cast_nullable_to_non_nullable
as String?,catalogReaderStatus: freezed == catalogReaderStatus ? _self.catalogReaderStatus : catalogReaderStatus // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$FrbHubProfile {

 String get nodeId; String get displayName; String? get description; int get bookCount; String? get locationCountry; PlatformInt64? get locationCityId; bool get requiresApproval; bool? get allowBorrowing; String? get lastSeenAt; String? get x25519PublicKey; String? get website; String? get deviceModel; String? get deviceFingerprint; String? get appVersion; String? get avatarConfig;
/// Create a copy of FrbHubProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbHubProfileCopyWith<FrbHubProfile> get copyWith => _$FrbHubProfileCopyWithImpl<FrbHubProfile>(this as FrbHubProfile, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbHubProfile&&(identical(other.nodeId, nodeId) || other.nodeId == nodeId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.description, description) || other.description == description)&&(identical(other.bookCount, bookCount) || other.bookCount == bookCount)&&(identical(other.locationCountry, locationCountry) || other.locationCountry == locationCountry)&&(identical(other.locationCityId, locationCityId) || other.locationCityId == locationCityId)&&(identical(other.requiresApproval, requiresApproval) || other.requiresApproval == requiresApproval)&&(identical(other.allowBorrowing, allowBorrowing) || other.allowBorrowing == allowBorrowing)&&(identical(other.lastSeenAt, lastSeenAt) || other.lastSeenAt == lastSeenAt)&&(identical(other.x25519PublicKey, x25519PublicKey) || other.x25519PublicKey == x25519PublicKey)&&(identical(other.website, website) || other.website == website)&&(identical(other.deviceModel, deviceModel) || other.deviceModel == deviceModel)&&(identical(other.deviceFingerprint, deviceFingerprint) || other.deviceFingerprint == deviceFingerprint)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.avatarConfig, avatarConfig) || other.avatarConfig == avatarConfig));
}


@override
int get hashCode => Object.hash(runtimeType,nodeId,displayName,description,bookCount,locationCountry,locationCityId,requiresApproval,allowBorrowing,lastSeenAt,x25519PublicKey,website,deviceModel,deviceFingerprint,appVersion,avatarConfig);

@override
String toString() {
  return 'FrbHubProfile(nodeId: $nodeId, displayName: $displayName, description: $description, bookCount: $bookCount, locationCountry: $locationCountry, locationCityId: $locationCityId, requiresApproval: $requiresApproval, allowBorrowing: $allowBorrowing, lastSeenAt: $lastSeenAt, x25519PublicKey: $x25519PublicKey, website: $website, deviceModel: $deviceModel, deviceFingerprint: $deviceFingerprint, appVersion: $appVersion, avatarConfig: $avatarConfig)';
}


}

/// @nodoc
abstract mixin class $FrbHubProfileCopyWith<$Res>  {
  factory $FrbHubProfileCopyWith(FrbHubProfile value, $Res Function(FrbHubProfile) _then) = _$FrbHubProfileCopyWithImpl;
@useResult
$Res call({
 String nodeId, String displayName, String? description, int bookCount, String? locationCountry, PlatformInt64? locationCityId, bool requiresApproval, bool? allowBorrowing, String? lastSeenAt, String? x25519PublicKey, String? website, String? deviceModel, String? deviceFingerprint, String? appVersion, String? avatarConfig
});




}
/// @nodoc
class _$FrbHubProfileCopyWithImpl<$Res>
    implements $FrbHubProfileCopyWith<$Res> {
  _$FrbHubProfileCopyWithImpl(this._self, this._then);

  final FrbHubProfile _self;
  final $Res Function(FrbHubProfile) _then;

/// Create a copy of FrbHubProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nodeId = null,Object? displayName = null,Object? description = freezed,Object? bookCount = null,Object? locationCountry = freezed,Object? locationCityId = freezed,Object? requiresApproval = null,Object? allowBorrowing = freezed,Object? lastSeenAt = freezed,Object? x25519PublicKey = freezed,Object? website = freezed,Object? deviceModel = freezed,Object? deviceFingerprint = freezed,Object? appVersion = freezed,Object? avatarConfig = freezed,}) {
  return _then(_self.copyWith(
nodeId: null == nodeId ? _self.nodeId : nodeId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,bookCount: null == bookCount ? _self.bookCount : bookCount // ignore: cast_nullable_to_non_nullable
as int,locationCountry: freezed == locationCountry ? _self.locationCountry : locationCountry // ignore: cast_nullable_to_non_nullable
as String?,locationCityId: freezed == locationCityId ? _self.locationCityId : locationCityId // ignore: cast_nullable_to_non_nullable
as PlatformInt64?,requiresApproval: null == requiresApproval ? _self.requiresApproval : requiresApproval // ignore: cast_nullable_to_non_nullable
as bool,allowBorrowing: freezed == allowBorrowing ? _self.allowBorrowing : allowBorrowing // ignore: cast_nullable_to_non_nullable
as bool?,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as String?,x25519PublicKey: freezed == x25519PublicKey ? _self.x25519PublicKey : x25519PublicKey // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as String?,deviceFingerprint: freezed == deviceFingerprint ? _self.deviceFingerprint : deviceFingerprint // ignore: cast_nullable_to_non_nullable
as String?,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,avatarConfig: freezed == avatarConfig ? _self.avatarConfig : avatarConfig // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbHubProfile].
extension FrbHubProfilePatterns on FrbHubProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbHubProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbHubProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbHubProfile value)  $default,){
final _that = this;
switch (_that) {
case _FrbHubProfile():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbHubProfile value)?  $default,){
final _that = this;
switch (_that) {
case _FrbHubProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nodeId,  String displayName,  String? description,  int bookCount,  String? locationCountry,  PlatformInt64? locationCityId,  bool requiresApproval,  bool? allowBorrowing,  String? lastSeenAt,  String? x25519PublicKey,  String? website,  String? deviceModel,  String? deviceFingerprint,  String? appVersion,  String? avatarConfig)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbHubProfile() when $default != null:
return $default(_that.nodeId,_that.displayName,_that.description,_that.bookCount,_that.locationCountry,_that.locationCityId,_that.requiresApproval,_that.allowBorrowing,_that.lastSeenAt,_that.x25519PublicKey,_that.website,_that.deviceModel,_that.deviceFingerprint,_that.appVersion,_that.avatarConfig);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nodeId,  String displayName,  String? description,  int bookCount,  String? locationCountry,  PlatformInt64? locationCityId,  bool requiresApproval,  bool? allowBorrowing,  String? lastSeenAt,  String? x25519PublicKey,  String? website,  String? deviceModel,  String? deviceFingerprint,  String? appVersion,  String? avatarConfig)  $default,) {final _that = this;
switch (_that) {
case _FrbHubProfile():
return $default(_that.nodeId,_that.displayName,_that.description,_that.bookCount,_that.locationCountry,_that.locationCityId,_that.requiresApproval,_that.allowBorrowing,_that.lastSeenAt,_that.x25519PublicKey,_that.website,_that.deviceModel,_that.deviceFingerprint,_that.appVersion,_that.avatarConfig);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nodeId,  String displayName,  String? description,  int bookCount,  String? locationCountry,  PlatformInt64? locationCityId,  bool requiresApproval,  bool? allowBorrowing,  String? lastSeenAt,  String? x25519PublicKey,  String? website,  String? deviceModel,  String? deviceFingerprint,  String? appVersion,  String? avatarConfig)?  $default,) {final _that = this;
switch (_that) {
case _FrbHubProfile() when $default != null:
return $default(_that.nodeId,_that.displayName,_that.description,_that.bookCount,_that.locationCountry,_that.locationCityId,_that.requiresApproval,_that.allowBorrowing,_that.lastSeenAt,_that.x25519PublicKey,_that.website,_that.deviceModel,_that.deviceFingerprint,_that.appVersion,_that.avatarConfig);case _:
  return null;

}
}

}

/// @nodoc


class _FrbHubProfile implements FrbHubProfile {
  const _FrbHubProfile({required this.nodeId, required this.displayName, this.description, required this.bookCount, this.locationCountry, this.locationCityId, required this.requiresApproval, this.allowBorrowing, this.lastSeenAt, this.x25519PublicKey, this.website, this.deviceModel, this.deviceFingerprint, this.appVersion, this.avatarConfig});
  

@override final  String nodeId;
@override final  String displayName;
@override final  String? description;
@override final  int bookCount;
@override final  String? locationCountry;
@override final  PlatformInt64? locationCityId;
@override final  bool requiresApproval;
@override final  bool? allowBorrowing;
@override final  String? lastSeenAt;
@override final  String? x25519PublicKey;
@override final  String? website;
@override final  String? deviceModel;
@override final  String? deviceFingerprint;
@override final  String? appVersion;
@override final  String? avatarConfig;

/// Create a copy of FrbHubProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbHubProfileCopyWith<_FrbHubProfile> get copyWith => __$FrbHubProfileCopyWithImpl<_FrbHubProfile>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbHubProfile&&(identical(other.nodeId, nodeId) || other.nodeId == nodeId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.description, description) || other.description == description)&&(identical(other.bookCount, bookCount) || other.bookCount == bookCount)&&(identical(other.locationCountry, locationCountry) || other.locationCountry == locationCountry)&&(identical(other.locationCityId, locationCityId) || other.locationCityId == locationCityId)&&(identical(other.requiresApproval, requiresApproval) || other.requiresApproval == requiresApproval)&&(identical(other.allowBorrowing, allowBorrowing) || other.allowBorrowing == allowBorrowing)&&(identical(other.lastSeenAt, lastSeenAt) || other.lastSeenAt == lastSeenAt)&&(identical(other.x25519PublicKey, x25519PublicKey) || other.x25519PublicKey == x25519PublicKey)&&(identical(other.website, website) || other.website == website)&&(identical(other.deviceModel, deviceModel) || other.deviceModel == deviceModel)&&(identical(other.deviceFingerprint, deviceFingerprint) || other.deviceFingerprint == deviceFingerprint)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.avatarConfig, avatarConfig) || other.avatarConfig == avatarConfig));
}


@override
int get hashCode => Object.hash(runtimeType,nodeId,displayName,description,bookCount,locationCountry,locationCityId,requiresApproval,allowBorrowing,lastSeenAt,x25519PublicKey,website,deviceModel,deviceFingerprint,appVersion,avatarConfig);

@override
String toString() {
  return 'FrbHubProfile(nodeId: $nodeId, displayName: $displayName, description: $description, bookCount: $bookCount, locationCountry: $locationCountry, locationCityId: $locationCityId, requiresApproval: $requiresApproval, allowBorrowing: $allowBorrowing, lastSeenAt: $lastSeenAt, x25519PublicKey: $x25519PublicKey, website: $website, deviceModel: $deviceModel, deviceFingerprint: $deviceFingerprint, appVersion: $appVersion, avatarConfig: $avatarConfig)';
}


}

/// @nodoc
abstract mixin class _$FrbHubProfileCopyWith<$Res> implements $FrbHubProfileCopyWith<$Res> {
  factory _$FrbHubProfileCopyWith(_FrbHubProfile value, $Res Function(_FrbHubProfile) _then) = __$FrbHubProfileCopyWithImpl;
@override @useResult
$Res call({
 String nodeId, String displayName, String? description, int bookCount, String? locationCountry, PlatformInt64? locationCityId, bool requiresApproval, bool? allowBorrowing, String? lastSeenAt, String? x25519PublicKey, String? website, String? deviceModel, String? deviceFingerprint, String? appVersion, String? avatarConfig
});




}
/// @nodoc
class __$FrbHubProfileCopyWithImpl<$Res>
    implements _$FrbHubProfileCopyWith<$Res> {
  __$FrbHubProfileCopyWithImpl(this._self, this._then);

  final _FrbHubProfile _self;
  final $Res Function(_FrbHubProfile) _then;

/// Create a copy of FrbHubProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nodeId = null,Object? displayName = null,Object? description = freezed,Object? bookCount = null,Object? locationCountry = freezed,Object? locationCityId = freezed,Object? requiresApproval = null,Object? allowBorrowing = freezed,Object? lastSeenAt = freezed,Object? x25519PublicKey = freezed,Object? website = freezed,Object? deviceModel = freezed,Object? deviceFingerprint = freezed,Object? appVersion = freezed,Object? avatarConfig = freezed,}) {
  return _then(_FrbHubProfile(
nodeId: null == nodeId ? _self.nodeId : nodeId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,bookCount: null == bookCount ? _self.bookCount : bookCount // ignore: cast_nullable_to_non_nullable
as int,locationCountry: freezed == locationCountry ? _self.locationCountry : locationCountry // ignore: cast_nullable_to_non_nullable
as String?,locationCityId: freezed == locationCityId ? _self.locationCityId : locationCityId // ignore: cast_nullable_to_non_nullable
as PlatformInt64?,requiresApproval: null == requiresApproval ? _self.requiresApproval : requiresApproval // ignore: cast_nullable_to_non_nullable
as bool,allowBorrowing: freezed == allowBorrowing ? _self.allowBorrowing : allowBorrowing // ignore: cast_nullable_to_non_nullable
as bool?,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as String?,x25519PublicKey: freezed == x25519PublicKey ? _self.x25519PublicKey : x25519PublicKey // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as String?,deviceFingerprint: freezed == deviceFingerprint ? _self.deviceFingerprint : deviceFingerprint // ignore: cast_nullable_to_non_nullable
as String?,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,avatarConfig: freezed == avatarConfig ? _self.avatarConfig : avatarConfig // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$FrbImportCompletionReport {

 String get batchId; PlatformInt64 get rowsRead; PlatformInt64 get completed; PlatformInt64 get fieldsWritten; PlatformInt64 get noMatch; PlatformInt64 get ambiguous; List<FrbSkippedImportRow> get skipped;
/// Create a copy of FrbImportCompletionReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbImportCompletionReportCopyWith<FrbImportCompletionReport> get copyWith => _$FrbImportCompletionReportCopyWithImpl<FrbImportCompletionReport>(this as FrbImportCompletionReport, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbImportCompletionReport&&(identical(other.batchId, batchId) || other.batchId == batchId)&&(identical(other.rowsRead, rowsRead) || other.rowsRead == rowsRead)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.fieldsWritten, fieldsWritten) || other.fieldsWritten == fieldsWritten)&&(identical(other.noMatch, noMatch) || other.noMatch == noMatch)&&(identical(other.ambiguous, ambiguous) || other.ambiguous == ambiguous)&&const DeepCollectionEquality().equals(other.skipped, skipped));
}


@override
int get hashCode => Object.hash(runtimeType,batchId,rowsRead,completed,fieldsWritten,noMatch,ambiguous,const DeepCollectionEquality().hash(skipped));

@override
String toString() {
  return 'FrbImportCompletionReport(batchId: $batchId, rowsRead: $rowsRead, completed: $completed, fieldsWritten: $fieldsWritten, noMatch: $noMatch, ambiguous: $ambiguous, skipped: $skipped)';
}


}

/// @nodoc
abstract mixin class $FrbImportCompletionReportCopyWith<$Res>  {
  factory $FrbImportCompletionReportCopyWith(FrbImportCompletionReport value, $Res Function(FrbImportCompletionReport) _then) = _$FrbImportCompletionReportCopyWithImpl;
@useResult
$Res call({
 String batchId, PlatformInt64 rowsRead, PlatformInt64 completed, PlatformInt64 fieldsWritten, PlatformInt64 noMatch, PlatformInt64 ambiguous, List<FrbSkippedImportRow> skipped
});




}
/// @nodoc
class _$FrbImportCompletionReportCopyWithImpl<$Res>
    implements $FrbImportCompletionReportCopyWith<$Res> {
  _$FrbImportCompletionReportCopyWithImpl(this._self, this._then);

  final FrbImportCompletionReport _self;
  final $Res Function(FrbImportCompletionReport) _then;

/// Create a copy of FrbImportCompletionReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? batchId = null,Object? rowsRead = null,Object? completed = null,Object? fieldsWritten = null,Object? noMatch = null,Object? ambiguous = null,Object? skipped = null,}) {
  return _then(_self.copyWith(
batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as String,rowsRead: null == rowsRead ? _self.rowsRead : rowsRead // ignore: cast_nullable_to_non_nullable
as PlatformInt64,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as PlatformInt64,fieldsWritten: null == fieldsWritten ? _self.fieldsWritten : fieldsWritten // ignore: cast_nullable_to_non_nullable
as PlatformInt64,noMatch: null == noMatch ? _self.noMatch : noMatch // ignore: cast_nullable_to_non_nullable
as PlatformInt64,ambiguous: null == ambiguous ? _self.ambiguous : ambiguous // ignore: cast_nullable_to_non_nullable
as PlatformInt64,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as List<FrbSkippedImportRow>,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbImportCompletionReport].
extension FrbImportCompletionReportPatterns on FrbImportCompletionReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbImportCompletionReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbImportCompletionReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbImportCompletionReport value)  $default,){
final _that = this;
switch (_that) {
case _FrbImportCompletionReport():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbImportCompletionReport value)?  $default,){
final _that = this;
switch (_that) {
case _FrbImportCompletionReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String batchId,  PlatformInt64 rowsRead,  PlatformInt64 completed,  PlatformInt64 fieldsWritten,  PlatformInt64 noMatch,  PlatformInt64 ambiguous,  List<FrbSkippedImportRow> skipped)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbImportCompletionReport() when $default != null:
return $default(_that.batchId,_that.rowsRead,_that.completed,_that.fieldsWritten,_that.noMatch,_that.ambiguous,_that.skipped);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String batchId,  PlatformInt64 rowsRead,  PlatformInt64 completed,  PlatformInt64 fieldsWritten,  PlatformInt64 noMatch,  PlatformInt64 ambiguous,  List<FrbSkippedImportRow> skipped)  $default,) {final _that = this;
switch (_that) {
case _FrbImportCompletionReport():
return $default(_that.batchId,_that.rowsRead,_that.completed,_that.fieldsWritten,_that.noMatch,_that.ambiguous,_that.skipped);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String batchId,  PlatformInt64 rowsRead,  PlatformInt64 completed,  PlatformInt64 fieldsWritten,  PlatformInt64 noMatch,  PlatformInt64 ambiguous,  List<FrbSkippedImportRow> skipped)?  $default,) {final _that = this;
switch (_that) {
case _FrbImportCompletionReport() when $default != null:
return $default(_that.batchId,_that.rowsRead,_that.completed,_that.fieldsWritten,_that.noMatch,_that.ambiguous,_that.skipped);case _:
  return null;

}
}

}

/// @nodoc


class _FrbImportCompletionReport implements FrbImportCompletionReport {
  const _FrbImportCompletionReport({required this.batchId, required this.rowsRead, required this.completed, required this.fieldsWritten, required this.noMatch, required this.ambiguous, required final  List<FrbSkippedImportRow> skipped}): _skipped = skipped;
  

@override final  String batchId;
@override final  PlatformInt64 rowsRead;
@override final  PlatformInt64 completed;
@override final  PlatformInt64 fieldsWritten;
@override final  PlatformInt64 noMatch;
@override final  PlatformInt64 ambiguous;
 final  List<FrbSkippedImportRow> _skipped;
@override List<FrbSkippedImportRow> get skipped {
  if (_skipped is EqualUnmodifiableListView) return _skipped;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skipped);
}


/// Create a copy of FrbImportCompletionReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbImportCompletionReportCopyWith<_FrbImportCompletionReport> get copyWith => __$FrbImportCompletionReportCopyWithImpl<_FrbImportCompletionReport>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbImportCompletionReport&&(identical(other.batchId, batchId) || other.batchId == batchId)&&(identical(other.rowsRead, rowsRead) || other.rowsRead == rowsRead)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.fieldsWritten, fieldsWritten) || other.fieldsWritten == fieldsWritten)&&(identical(other.noMatch, noMatch) || other.noMatch == noMatch)&&(identical(other.ambiguous, ambiguous) || other.ambiguous == ambiguous)&&const DeepCollectionEquality().equals(other._skipped, _skipped));
}


@override
int get hashCode => Object.hash(runtimeType,batchId,rowsRead,completed,fieldsWritten,noMatch,ambiguous,const DeepCollectionEquality().hash(_skipped));

@override
String toString() {
  return 'FrbImportCompletionReport(batchId: $batchId, rowsRead: $rowsRead, completed: $completed, fieldsWritten: $fieldsWritten, noMatch: $noMatch, ambiguous: $ambiguous, skipped: $skipped)';
}


}

/// @nodoc
abstract mixin class _$FrbImportCompletionReportCopyWith<$Res> implements $FrbImportCompletionReportCopyWith<$Res> {
  factory _$FrbImportCompletionReportCopyWith(_FrbImportCompletionReport value, $Res Function(_FrbImportCompletionReport) _then) = __$FrbImportCompletionReportCopyWithImpl;
@override @useResult
$Res call({
 String batchId, PlatformInt64 rowsRead, PlatformInt64 completed, PlatformInt64 fieldsWritten, PlatformInt64 noMatch, PlatformInt64 ambiguous, List<FrbSkippedImportRow> skipped
});




}
/// @nodoc
class __$FrbImportCompletionReportCopyWithImpl<$Res>
    implements _$FrbImportCompletionReportCopyWith<$Res> {
  __$FrbImportCompletionReportCopyWithImpl(this._self, this._then);

  final _FrbImportCompletionReport _self;
  final $Res Function(_FrbImportCompletionReport) _then;

/// Create a copy of FrbImportCompletionReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? batchId = null,Object? rowsRead = null,Object? completed = null,Object? fieldsWritten = null,Object? noMatch = null,Object? ambiguous = null,Object? skipped = null,}) {
  return _then(_FrbImportCompletionReport(
batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as String,rowsRead: null == rowsRead ? _self.rowsRead : rowsRead // ignore: cast_nullable_to_non_nullable
as PlatformInt64,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as PlatformInt64,fieldsWritten: null == fieldsWritten ? _self.fieldsWritten : fieldsWritten // ignore: cast_nullable_to_non_nullable
as PlatformInt64,noMatch: null == noMatch ? _self.noMatch : noMatch // ignore: cast_nullable_to_non_nullable
as PlatformInt64,ambiguous: null == ambiguous ? _self.ambiguous : ambiguous // ignore: cast_nullable_to_non_nullable
as PlatformInt64,skipped: null == skipped ? _self._skipped : skipped // ignore: cast_nullable_to_non_nullable
as List<FrbSkippedImportRow>,
  ));
}


}

/// @nodoc
mixin _$FrbImportRow {

 String get title; String? get author; String? get isbn; String? get publisher; int? get publicationYear;
/// Create a copy of FrbImportRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbImportRowCopyWith<FrbImportRow> get copyWith => _$FrbImportRowCopyWithImpl<FrbImportRow>(this as FrbImportRow, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbImportRow&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.publisher, publisher) || other.publisher == publisher)&&(identical(other.publicationYear, publicationYear) || other.publicationYear == publicationYear));
}


@override
int get hashCode => Object.hash(runtimeType,title,author,isbn,publisher,publicationYear);

@override
String toString() {
  return 'FrbImportRow(title: $title, author: $author, isbn: $isbn, publisher: $publisher, publicationYear: $publicationYear)';
}


}

/// @nodoc
abstract mixin class $FrbImportRowCopyWith<$Res>  {
  factory $FrbImportRowCopyWith(FrbImportRow value, $Res Function(FrbImportRow) _then) = _$FrbImportRowCopyWithImpl;
@useResult
$Res call({
 String title, String? author, String? isbn, String? publisher, int? publicationYear
});




}
/// @nodoc
class _$FrbImportRowCopyWithImpl<$Res>
    implements $FrbImportRowCopyWith<$Res> {
  _$FrbImportRowCopyWithImpl(this._self, this._then);

  final FrbImportRow _self;
  final $Res Function(FrbImportRow) _then;

/// Create a copy of FrbImportRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? author = freezed,Object? isbn = freezed,Object? publisher = freezed,Object? publicationYear = freezed,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,isbn: freezed == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String?,publisher: freezed == publisher ? _self.publisher : publisher // ignore: cast_nullable_to_non_nullable
as String?,publicationYear: freezed == publicationYear ? _self.publicationYear : publicationYear // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbImportRow].
extension FrbImportRowPatterns on FrbImportRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbImportRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbImportRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbImportRow value)  $default,){
final _that = this;
switch (_that) {
case _FrbImportRow():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbImportRow value)?  $default,){
final _that = this;
switch (_that) {
case _FrbImportRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String? author,  String? isbn,  String? publisher,  int? publicationYear)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbImportRow() when $default != null:
return $default(_that.title,_that.author,_that.isbn,_that.publisher,_that.publicationYear);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String? author,  String? isbn,  String? publisher,  int? publicationYear)  $default,) {final _that = this;
switch (_that) {
case _FrbImportRow():
return $default(_that.title,_that.author,_that.isbn,_that.publisher,_that.publicationYear);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String? author,  String? isbn,  String? publisher,  int? publicationYear)?  $default,) {final _that = this;
switch (_that) {
case _FrbImportRow() when $default != null:
return $default(_that.title,_that.author,_that.isbn,_that.publisher,_that.publicationYear);case _:
  return null;

}
}

}

/// @nodoc


class _FrbImportRow implements FrbImportRow {
  const _FrbImportRow({required this.title, this.author, this.isbn, this.publisher, this.publicationYear});
  

@override final  String title;
@override final  String? author;
@override final  String? isbn;
@override final  String? publisher;
@override final  int? publicationYear;

/// Create a copy of FrbImportRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbImportRowCopyWith<_FrbImportRow> get copyWith => __$FrbImportRowCopyWithImpl<_FrbImportRow>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbImportRow&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.publisher, publisher) || other.publisher == publisher)&&(identical(other.publicationYear, publicationYear) || other.publicationYear == publicationYear));
}


@override
int get hashCode => Object.hash(runtimeType,title,author,isbn,publisher,publicationYear);

@override
String toString() {
  return 'FrbImportRow(title: $title, author: $author, isbn: $isbn, publisher: $publisher, publicationYear: $publicationYear)';
}


}

/// @nodoc
abstract mixin class _$FrbImportRowCopyWith<$Res> implements $FrbImportRowCopyWith<$Res> {
  factory _$FrbImportRowCopyWith(_FrbImportRow value, $Res Function(_FrbImportRow) _then) = __$FrbImportRowCopyWithImpl;
@override @useResult
$Res call({
 String title, String? author, String? isbn, String? publisher, int? publicationYear
});




}
/// @nodoc
class __$FrbImportRowCopyWithImpl<$Res>
    implements _$FrbImportRowCopyWith<$Res> {
  __$FrbImportRowCopyWithImpl(this._self, this._then);

  final _FrbImportRow _self;
  final $Res Function(_FrbImportRow) _then;

/// Create a copy of FrbImportRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? author = freezed,Object? isbn = freezed,Object? publisher = freezed,Object? publicationYear = freezed,}) {
  return _then(_FrbImportRow(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,isbn: freezed == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String?,publisher: freezed == publisher ? _self.publisher : publisher // ignore: cast_nullable_to_non_nullable
as String?,publicationYear: freezed == publicationYear ? _self.publicationYear : publicationYear // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$FrbIncompleteBook {

 String get id; String get title; String? get isbn;
/// Create a copy of FrbIncompleteBook
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbIncompleteBookCopyWith<FrbIncompleteBook> get copyWith => _$FrbIncompleteBookCopyWithImpl<FrbIncompleteBook>(this as FrbIncompleteBook, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbIncompleteBook&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.isbn, isbn) || other.isbn == isbn));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,isbn);

@override
String toString() {
  return 'FrbIncompleteBook(id: $id, title: $title, isbn: $isbn)';
}


}

/// @nodoc
abstract mixin class $FrbIncompleteBookCopyWith<$Res>  {
  factory $FrbIncompleteBookCopyWith(FrbIncompleteBook value, $Res Function(FrbIncompleteBook) _then) = _$FrbIncompleteBookCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? isbn
});




}
/// @nodoc
class _$FrbIncompleteBookCopyWithImpl<$Res>
    implements $FrbIncompleteBookCopyWith<$Res> {
  _$FrbIncompleteBookCopyWithImpl(this._self, this._then);

  final FrbIncompleteBook _self;
  final $Res Function(FrbIncompleteBook) _then;

/// Create a copy of FrbIncompleteBook
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? isbn = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,isbn: freezed == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbIncompleteBook].
extension FrbIncompleteBookPatterns on FrbIncompleteBook {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbIncompleteBook value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbIncompleteBook() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbIncompleteBook value)  $default,){
final _that = this;
switch (_that) {
case _FrbIncompleteBook():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbIncompleteBook value)?  $default,){
final _that = this;
switch (_that) {
case _FrbIncompleteBook() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? isbn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbIncompleteBook() when $default != null:
return $default(_that.id,_that.title,_that.isbn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? isbn)  $default,) {final _that = this;
switch (_that) {
case _FrbIncompleteBook():
return $default(_that.id,_that.title,_that.isbn);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? isbn)?  $default,) {final _that = this;
switch (_that) {
case _FrbIncompleteBook() when $default != null:
return $default(_that.id,_that.title,_that.isbn);case _:
  return null;

}
}

}

/// @nodoc


class _FrbIncompleteBook implements FrbIncompleteBook {
  const _FrbIncompleteBook({required this.id, required this.title, this.isbn});
  

@override final  String id;
@override final  String title;
@override final  String? isbn;

/// Create a copy of FrbIncompleteBook
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbIncompleteBookCopyWith<_FrbIncompleteBook> get copyWith => __$FrbIncompleteBookCopyWithImpl<_FrbIncompleteBook>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbIncompleteBook&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.isbn, isbn) || other.isbn == isbn));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,isbn);

@override
String toString() {
  return 'FrbIncompleteBook(id: $id, title: $title, isbn: $isbn)';
}


}

/// @nodoc
abstract mixin class _$FrbIncompleteBookCopyWith<$Res> implements $FrbIncompleteBookCopyWith<$Res> {
  factory _$FrbIncompleteBookCopyWith(_FrbIncompleteBook value, $Res Function(_FrbIncompleteBook) _then) = __$FrbIncompleteBookCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? isbn
});




}
/// @nodoc
class __$FrbIncompleteBookCopyWithImpl<$Res>
    implements _$FrbIncompleteBookCopyWith<$Res> {
  __$FrbIncompleteBookCopyWithImpl(this._self, this._then);

  final _FrbIncompleteBook _self;
  final $Res Function(_FrbIncompleteBook) _then;

/// Create a copy of FrbIncompleteBook
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? isbn = freezed,}) {
  return _then(_FrbIncompleteBook(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,isbn: freezed == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$FrbIncompleteBookDetail {

 String get id; String get title; String? get isbn; String? get coverUrl; List<String> get missing;
/// Create a copy of FrbIncompleteBookDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbIncompleteBookDetailCopyWith<FrbIncompleteBookDetail> get copyWith => _$FrbIncompleteBookDetailCopyWithImpl<FrbIncompleteBookDetail>(this as FrbIncompleteBookDetail, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbIncompleteBookDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&const DeepCollectionEquality().equals(other.missing, missing));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,isbn,coverUrl,const DeepCollectionEquality().hash(missing));

@override
String toString() {
  return 'FrbIncompleteBookDetail(id: $id, title: $title, isbn: $isbn, coverUrl: $coverUrl, missing: $missing)';
}


}

/// @nodoc
abstract mixin class $FrbIncompleteBookDetailCopyWith<$Res>  {
  factory $FrbIncompleteBookDetailCopyWith(FrbIncompleteBookDetail value, $Res Function(FrbIncompleteBookDetail) _then) = _$FrbIncompleteBookDetailCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? isbn, String? coverUrl, List<String> missing
});




}
/// @nodoc
class _$FrbIncompleteBookDetailCopyWithImpl<$Res>
    implements $FrbIncompleteBookDetailCopyWith<$Res> {
  _$FrbIncompleteBookDetailCopyWithImpl(this._self, this._then);

  final FrbIncompleteBookDetail _self;
  final $Res Function(FrbIncompleteBookDetail) _then;

/// Create a copy of FrbIncompleteBookDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? isbn = freezed,Object? coverUrl = freezed,Object? missing = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,isbn: freezed == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,missing: null == missing ? _self.missing : missing // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbIncompleteBookDetail].
extension FrbIncompleteBookDetailPatterns on FrbIncompleteBookDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbIncompleteBookDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbIncompleteBookDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbIncompleteBookDetail value)  $default,){
final _that = this;
switch (_that) {
case _FrbIncompleteBookDetail():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbIncompleteBookDetail value)?  $default,){
final _that = this;
switch (_that) {
case _FrbIncompleteBookDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? isbn,  String? coverUrl,  List<String> missing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbIncompleteBookDetail() when $default != null:
return $default(_that.id,_that.title,_that.isbn,_that.coverUrl,_that.missing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? isbn,  String? coverUrl,  List<String> missing)  $default,) {final _that = this;
switch (_that) {
case _FrbIncompleteBookDetail():
return $default(_that.id,_that.title,_that.isbn,_that.coverUrl,_that.missing);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? isbn,  String? coverUrl,  List<String> missing)?  $default,) {final _that = this;
switch (_that) {
case _FrbIncompleteBookDetail() when $default != null:
return $default(_that.id,_that.title,_that.isbn,_that.coverUrl,_that.missing);case _:
  return null;

}
}

}

/// @nodoc


class _FrbIncompleteBookDetail implements FrbIncompleteBookDetail {
  const _FrbIncompleteBookDetail({required this.id, required this.title, this.isbn, this.coverUrl, required final  List<String> missing}): _missing = missing;
  

@override final  String id;
@override final  String title;
@override final  String? isbn;
@override final  String? coverUrl;
 final  List<String> _missing;
@override List<String> get missing {
  if (_missing is EqualUnmodifiableListView) return _missing;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missing);
}


/// Create a copy of FrbIncompleteBookDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbIncompleteBookDetailCopyWith<_FrbIncompleteBookDetail> get copyWith => __$FrbIncompleteBookDetailCopyWithImpl<_FrbIncompleteBookDetail>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbIncompleteBookDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&const DeepCollectionEquality().equals(other._missing, _missing));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,isbn,coverUrl,const DeepCollectionEquality().hash(_missing));

@override
String toString() {
  return 'FrbIncompleteBookDetail(id: $id, title: $title, isbn: $isbn, coverUrl: $coverUrl, missing: $missing)';
}


}

/// @nodoc
abstract mixin class _$FrbIncompleteBookDetailCopyWith<$Res> implements $FrbIncompleteBookDetailCopyWith<$Res> {
  factory _$FrbIncompleteBookDetailCopyWith(_FrbIncompleteBookDetail value, $Res Function(_FrbIncompleteBookDetail) _then) = __$FrbIncompleteBookDetailCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? isbn, String? coverUrl, List<String> missing
});




}
/// @nodoc
class __$FrbIncompleteBookDetailCopyWithImpl<$Res>
    implements _$FrbIncompleteBookDetailCopyWith<$Res> {
  __$FrbIncompleteBookDetailCopyWithImpl(this._self, this._then);

  final _FrbIncompleteBookDetail _self;
  final $Res Function(_FrbIncompleteBookDetail) _then;

/// Create a copy of FrbIncompleteBookDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? isbn = freezed,Object? coverUrl = freezed,Object? missing = null,}) {
  return _then(_FrbIncompleteBookDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,isbn: freezed == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,missing: null == missing ? _self._missing : missing // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
mixin _$FrbLeaderboardChangedEvent {

 int get peerId;
/// Create a copy of FrbLeaderboardChangedEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbLeaderboardChangedEventCopyWith<FrbLeaderboardChangedEvent> get copyWith => _$FrbLeaderboardChangedEventCopyWithImpl<FrbLeaderboardChangedEvent>(this as FrbLeaderboardChangedEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbLeaderboardChangedEvent&&(identical(other.peerId, peerId) || other.peerId == peerId));
}


@override
int get hashCode => Object.hash(runtimeType,peerId);

@override
String toString() {
  return 'FrbLeaderboardChangedEvent(peerId: $peerId)';
}


}

/// @nodoc
abstract mixin class $FrbLeaderboardChangedEventCopyWith<$Res>  {
  factory $FrbLeaderboardChangedEventCopyWith(FrbLeaderboardChangedEvent value, $Res Function(FrbLeaderboardChangedEvent) _then) = _$FrbLeaderboardChangedEventCopyWithImpl;
@useResult
$Res call({
 int peerId
});




}
/// @nodoc
class _$FrbLeaderboardChangedEventCopyWithImpl<$Res>
    implements $FrbLeaderboardChangedEventCopyWith<$Res> {
  _$FrbLeaderboardChangedEventCopyWithImpl(this._self, this._then);

  final FrbLeaderboardChangedEvent _self;
  final $Res Function(FrbLeaderboardChangedEvent) _then;

/// Create a copy of FrbLeaderboardChangedEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? peerId = null,}) {
  return _then(_self.copyWith(
peerId: null == peerId ? _self.peerId : peerId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbLeaderboardChangedEvent].
extension FrbLeaderboardChangedEventPatterns on FrbLeaderboardChangedEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbLeaderboardChangedEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbLeaderboardChangedEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbLeaderboardChangedEvent value)  $default,){
final _that = this;
switch (_that) {
case _FrbLeaderboardChangedEvent():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbLeaderboardChangedEvent value)?  $default,){
final _that = this;
switch (_that) {
case _FrbLeaderboardChangedEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int peerId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbLeaderboardChangedEvent() when $default != null:
return $default(_that.peerId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int peerId)  $default,) {final _that = this;
switch (_that) {
case _FrbLeaderboardChangedEvent():
return $default(_that.peerId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int peerId)?  $default,) {final _that = this;
switch (_that) {
case _FrbLeaderboardChangedEvent() when $default != null:
return $default(_that.peerId);case _:
  return null;

}
}

}

/// @nodoc


class _FrbLeaderboardChangedEvent implements FrbLeaderboardChangedEvent {
  const _FrbLeaderboardChangedEvent({required this.peerId});
  

@override final  int peerId;

/// Create a copy of FrbLeaderboardChangedEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbLeaderboardChangedEventCopyWith<_FrbLeaderboardChangedEvent> get copyWith => __$FrbLeaderboardChangedEventCopyWithImpl<_FrbLeaderboardChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbLeaderboardChangedEvent&&(identical(other.peerId, peerId) || other.peerId == peerId));
}


@override
int get hashCode => Object.hash(runtimeType,peerId);

@override
String toString() {
  return 'FrbLeaderboardChangedEvent(peerId: $peerId)';
}


}

/// @nodoc
abstract mixin class _$FrbLeaderboardChangedEventCopyWith<$Res> implements $FrbLeaderboardChangedEventCopyWith<$Res> {
  factory _$FrbLeaderboardChangedEventCopyWith(_FrbLeaderboardChangedEvent value, $Res Function(_FrbLeaderboardChangedEvent) _then) = __$FrbLeaderboardChangedEventCopyWithImpl;
@override @useResult
$Res call({
 int peerId
});




}
/// @nodoc
class __$FrbLeaderboardChangedEventCopyWithImpl<$Res>
    implements _$FrbLeaderboardChangedEventCopyWith<$Res> {
  __$FrbLeaderboardChangedEventCopyWithImpl(this._self, this._then);

  final _FrbLeaderboardChangedEvent _self;
  final $Res Function(_FrbLeaderboardChangedEvent) _then;

/// Create a copy of FrbLeaderboardChangedEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? peerId = null,}) {
  return _then(_FrbLeaderboardChangedEvent(
peerId: null == peerId ? _self.peerId : peerId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$FrbLibraryIsbnStatus {

 String get isbn; bool get owned; String get readingStatus;
/// Create a copy of FrbLibraryIsbnStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbLibraryIsbnStatusCopyWith<FrbLibraryIsbnStatus> get copyWith => _$FrbLibraryIsbnStatusCopyWithImpl<FrbLibraryIsbnStatus>(this as FrbLibraryIsbnStatus, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbLibraryIsbnStatus&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.owned, owned) || other.owned == owned)&&(identical(other.readingStatus, readingStatus) || other.readingStatus == readingStatus));
}


@override
int get hashCode => Object.hash(runtimeType,isbn,owned,readingStatus);

@override
String toString() {
  return 'FrbLibraryIsbnStatus(isbn: $isbn, owned: $owned, readingStatus: $readingStatus)';
}


}

/// @nodoc
abstract mixin class $FrbLibraryIsbnStatusCopyWith<$Res>  {
  factory $FrbLibraryIsbnStatusCopyWith(FrbLibraryIsbnStatus value, $Res Function(FrbLibraryIsbnStatus) _then) = _$FrbLibraryIsbnStatusCopyWithImpl;
@useResult
$Res call({
 String isbn, bool owned, String readingStatus
});




}
/// @nodoc
class _$FrbLibraryIsbnStatusCopyWithImpl<$Res>
    implements $FrbLibraryIsbnStatusCopyWith<$Res> {
  _$FrbLibraryIsbnStatusCopyWithImpl(this._self, this._then);

  final FrbLibraryIsbnStatus _self;
  final $Res Function(FrbLibraryIsbnStatus) _then;

/// Create a copy of FrbLibraryIsbnStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isbn = null,Object? owned = null,Object? readingStatus = null,}) {
  return _then(_self.copyWith(
isbn: null == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String,owned: null == owned ? _self.owned : owned // ignore: cast_nullable_to_non_nullable
as bool,readingStatus: null == readingStatus ? _self.readingStatus : readingStatus // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbLibraryIsbnStatus].
extension FrbLibraryIsbnStatusPatterns on FrbLibraryIsbnStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbLibraryIsbnStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbLibraryIsbnStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbLibraryIsbnStatus value)  $default,){
final _that = this;
switch (_that) {
case _FrbLibraryIsbnStatus():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbLibraryIsbnStatus value)?  $default,){
final _that = this;
switch (_that) {
case _FrbLibraryIsbnStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String isbn,  bool owned,  String readingStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbLibraryIsbnStatus() when $default != null:
return $default(_that.isbn,_that.owned,_that.readingStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String isbn,  bool owned,  String readingStatus)  $default,) {final _that = this;
switch (_that) {
case _FrbLibraryIsbnStatus():
return $default(_that.isbn,_that.owned,_that.readingStatus);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String isbn,  bool owned,  String readingStatus)?  $default,) {final _that = this;
switch (_that) {
case _FrbLibraryIsbnStatus() when $default != null:
return $default(_that.isbn,_that.owned,_that.readingStatus);case _:
  return null;

}
}

}

/// @nodoc


class _FrbLibraryIsbnStatus implements FrbLibraryIsbnStatus {
  const _FrbLibraryIsbnStatus({required this.isbn, required this.owned, required this.readingStatus});
  

@override final  String isbn;
@override final  bool owned;
@override final  String readingStatus;

/// Create a copy of FrbLibraryIsbnStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbLibraryIsbnStatusCopyWith<_FrbLibraryIsbnStatus> get copyWith => __$FrbLibraryIsbnStatusCopyWithImpl<_FrbLibraryIsbnStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbLibraryIsbnStatus&&(identical(other.isbn, isbn) || other.isbn == isbn)&&(identical(other.owned, owned) || other.owned == owned)&&(identical(other.readingStatus, readingStatus) || other.readingStatus == readingStatus));
}


@override
int get hashCode => Object.hash(runtimeType,isbn,owned,readingStatus);

@override
String toString() {
  return 'FrbLibraryIsbnStatus(isbn: $isbn, owned: $owned, readingStatus: $readingStatus)';
}


}

/// @nodoc
abstract mixin class _$FrbLibraryIsbnStatusCopyWith<$Res> implements $FrbLibraryIsbnStatusCopyWith<$Res> {
  factory _$FrbLibraryIsbnStatusCopyWith(_FrbLibraryIsbnStatus value, $Res Function(_FrbLibraryIsbnStatus) _then) = __$FrbLibraryIsbnStatusCopyWithImpl;
@override @useResult
$Res call({
 String isbn, bool owned, String readingStatus
});




}
/// @nodoc
class __$FrbLibraryIsbnStatusCopyWithImpl<$Res>
    implements _$FrbLibraryIsbnStatusCopyWith<$Res> {
  __$FrbLibraryIsbnStatusCopyWithImpl(this._self, this._then);

  final _FrbLibraryIsbnStatus _self;
  final $Res Function(_FrbLibraryIsbnStatus) _then;

/// Create a copy of FrbLibraryIsbnStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isbn = null,Object? owned = null,Object? readingStatus = null,}) {
  return _then(_FrbLibraryIsbnStatus(
isbn: null == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String,owned: null == owned ? _self.owned : owned // ignore: cast_nullable_to_non_nullable
as bool,readingStatus: null == readingStatus ? _self.readingStatus : readingStatus // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$FrbLoan {

 String get id; String get copyId; String get contactId; int get libraryId; String get loanDate; String get dueDate; String? get returnDate; String get status; String? get notes; String get contactName; String get bookTitle; String? get bookId; String? get coverUrl; String? get isbn;
/// Create a copy of FrbLoan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbLoanCopyWith<FrbLoan> get copyWith => _$FrbLoanCopyWithImpl<FrbLoan>(this as FrbLoan, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbLoan&&(identical(other.id, id) || other.id == id)&&(identical(other.copyId, copyId) || other.copyId == copyId)&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.libraryId, libraryId) || other.libraryId == libraryId)&&(identical(other.loanDate, loanDate) || other.loanDate == loanDate)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.returnDate, returnDate) || other.returnDate == returnDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.contactName, contactName) || other.contactName == contactName)&&(identical(other.bookTitle, bookTitle) || other.bookTitle == bookTitle)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.isbn, isbn) || other.isbn == isbn));
}


@override
int get hashCode => Object.hash(runtimeType,id,copyId,contactId,libraryId,loanDate,dueDate,returnDate,status,notes,contactName,bookTitle,bookId,coverUrl,isbn);

@override
String toString() {
  return 'FrbLoan(id: $id, copyId: $copyId, contactId: $contactId, libraryId: $libraryId, loanDate: $loanDate, dueDate: $dueDate, returnDate: $returnDate, status: $status, notes: $notes, contactName: $contactName, bookTitle: $bookTitle, bookId: $bookId, coverUrl: $coverUrl, isbn: $isbn)';
}


}

/// @nodoc
abstract mixin class $FrbLoanCopyWith<$Res>  {
  factory $FrbLoanCopyWith(FrbLoan value, $Res Function(FrbLoan) _then) = _$FrbLoanCopyWithImpl;
@useResult
$Res call({
 String id, String copyId, String contactId, int libraryId, String loanDate, String dueDate, String? returnDate, String status, String? notes, String contactName, String bookTitle, String? bookId, String? coverUrl, String? isbn
});




}
/// @nodoc
class _$FrbLoanCopyWithImpl<$Res>
    implements $FrbLoanCopyWith<$Res> {
  _$FrbLoanCopyWithImpl(this._self, this._then);

  final FrbLoan _self;
  final $Res Function(FrbLoan) _then;

/// Create a copy of FrbLoan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? copyId = null,Object? contactId = null,Object? libraryId = null,Object? loanDate = null,Object? dueDate = null,Object? returnDate = freezed,Object? status = null,Object? notes = freezed,Object? contactName = null,Object? bookTitle = null,Object? bookId = freezed,Object? coverUrl = freezed,Object? isbn = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,copyId: null == copyId ? _self.copyId : copyId // ignore: cast_nullable_to_non_nullable
as String,contactId: null == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String,libraryId: null == libraryId ? _self.libraryId : libraryId // ignore: cast_nullable_to_non_nullable
as int,loanDate: null == loanDate ? _self.loanDate : loanDate // ignore: cast_nullable_to_non_nullable
as String,dueDate: null == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String,returnDate: freezed == returnDate ? _self.returnDate : returnDate // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,contactName: null == contactName ? _self.contactName : contactName // ignore: cast_nullable_to_non_nullable
as String,bookTitle: null == bookTitle ? _self.bookTitle : bookTitle // ignore: cast_nullable_to_non_nullable
as String,bookId: freezed == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,isbn: freezed == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbLoan].
extension FrbLoanPatterns on FrbLoan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbLoan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbLoan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbLoan value)  $default,){
final _that = this;
switch (_that) {
case _FrbLoan():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbLoan value)?  $default,){
final _that = this;
switch (_that) {
case _FrbLoan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String copyId,  String contactId,  int libraryId,  String loanDate,  String dueDate,  String? returnDate,  String status,  String? notes,  String contactName,  String bookTitle,  String? bookId,  String? coverUrl,  String? isbn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbLoan() when $default != null:
return $default(_that.id,_that.copyId,_that.contactId,_that.libraryId,_that.loanDate,_that.dueDate,_that.returnDate,_that.status,_that.notes,_that.contactName,_that.bookTitle,_that.bookId,_that.coverUrl,_that.isbn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String copyId,  String contactId,  int libraryId,  String loanDate,  String dueDate,  String? returnDate,  String status,  String? notes,  String contactName,  String bookTitle,  String? bookId,  String? coverUrl,  String? isbn)  $default,) {final _that = this;
switch (_that) {
case _FrbLoan():
return $default(_that.id,_that.copyId,_that.contactId,_that.libraryId,_that.loanDate,_that.dueDate,_that.returnDate,_that.status,_that.notes,_that.contactName,_that.bookTitle,_that.bookId,_that.coverUrl,_that.isbn);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String copyId,  String contactId,  int libraryId,  String loanDate,  String dueDate,  String? returnDate,  String status,  String? notes,  String contactName,  String bookTitle,  String? bookId,  String? coverUrl,  String? isbn)?  $default,) {final _that = this;
switch (_that) {
case _FrbLoan() when $default != null:
return $default(_that.id,_that.copyId,_that.contactId,_that.libraryId,_that.loanDate,_that.dueDate,_that.returnDate,_that.status,_that.notes,_that.contactName,_that.bookTitle,_that.bookId,_that.coverUrl,_that.isbn);case _:
  return null;

}
}

}

/// @nodoc


class _FrbLoan implements FrbLoan {
  const _FrbLoan({required this.id, required this.copyId, required this.contactId, required this.libraryId, required this.loanDate, required this.dueDate, this.returnDate, required this.status, this.notes, required this.contactName, required this.bookTitle, this.bookId, this.coverUrl, this.isbn});
  

@override final  String id;
@override final  String copyId;
@override final  String contactId;
@override final  int libraryId;
@override final  String loanDate;
@override final  String dueDate;
@override final  String? returnDate;
@override final  String status;
@override final  String? notes;
@override final  String contactName;
@override final  String bookTitle;
@override final  String? bookId;
@override final  String? coverUrl;
@override final  String? isbn;

/// Create a copy of FrbLoan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbLoanCopyWith<_FrbLoan> get copyWith => __$FrbLoanCopyWithImpl<_FrbLoan>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbLoan&&(identical(other.id, id) || other.id == id)&&(identical(other.copyId, copyId) || other.copyId == copyId)&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.libraryId, libraryId) || other.libraryId == libraryId)&&(identical(other.loanDate, loanDate) || other.loanDate == loanDate)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.returnDate, returnDate) || other.returnDate == returnDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.contactName, contactName) || other.contactName == contactName)&&(identical(other.bookTitle, bookTitle) || other.bookTitle == bookTitle)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.isbn, isbn) || other.isbn == isbn));
}


@override
int get hashCode => Object.hash(runtimeType,id,copyId,contactId,libraryId,loanDate,dueDate,returnDate,status,notes,contactName,bookTitle,bookId,coverUrl,isbn);

@override
String toString() {
  return 'FrbLoan(id: $id, copyId: $copyId, contactId: $contactId, libraryId: $libraryId, loanDate: $loanDate, dueDate: $dueDate, returnDate: $returnDate, status: $status, notes: $notes, contactName: $contactName, bookTitle: $bookTitle, bookId: $bookId, coverUrl: $coverUrl, isbn: $isbn)';
}


}

/// @nodoc
abstract mixin class _$FrbLoanCopyWith<$Res> implements $FrbLoanCopyWith<$Res> {
  factory _$FrbLoanCopyWith(_FrbLoan value, $Res Function(_FrbLoan) _then) = __$FrbLoanCopyWithImpl;
@override @useResult
$Res call({
 String id, String copyId, String contactId, int libraryId, String loanDate, String dueDate, String? returnDate, String status, String? notes, String contactName, String bookTitle, String? bookId, String? coverUrl, String? isbn
});




}
/// @nodoc
class __$FrbLoanCopyWithImpl<$Res>
    implements _$FrbLoanCopyWith<$Res> {
  __$FrbLoanCopyWithImpl(this._self, this._then);

  final _FrbLoan _self;
  final $Res Function(_FrbLoan) _then;

/// Create a copy of FrbLoan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? copyId = null,Object? contactId = null,Object? libraryId = null,Object? loanDate = null,Object? dueDate = null,Object? returnDate = freezed,Object? status = null,Object? notes = freezed,Object? contactName = null,Object? bookTitle = null,Object? bookId = freezed,Object? coverUrl = freezed,Object? isbn = freezed,}) {
  return _then(_FrbLoan(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,copyId: null == copyId ? _self.copyId : copyId // ignore: cast_nullable_to_non_nullable
as String,contactId: null == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String,libraryId: null == libraryId ? _self.libraryId : libraryId // ignore: cast_nullable_to_non_nullable
as int,loanDate: null == loanDate ? _self.loanDate : loanDate // ignore: cast_nullable_to_non_nullable
as String,dueDate: null == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String,returnDate: freezed == returnDate ? _self.returnDate : returnDate // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,contactName: null == contactName ? _self.contactName : contactName // ignore: cast_nullable_to_non_nullable
as String,bookTitle: null == bookTitle ? _self.bookTitle : bookTitle // ignore: cast_nullable_to_non_nullable
as String,bookId: freezed == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,isbn: freezed == isbn ? _self.isbn : isbn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$FrbLoanSettings {

 int get defaultLoanDurationDays; bool get perBookDurationEnabled; int get reminderDaysBeforeDue;
/// Create a copy of FrbLoanSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbLoanSettingsCopyWith<FrbLoanSettings> get copyWith => _$FrbLoanSettingsCopyWithImpl<FrbLoanSettings>(this as FrbLoanSettings, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbLoanSettings&&(identical(other.defaultLoanDurationDays, defaultLoanDurationDays) || other.defaultLoanDurationDays == defaultLoanDurationDays)&&(identical(other.perBookDurationEnabled, perBookDurationEnabled) || other.perBookDurationEnabled == perBookDurationEnabled)&&(identical(other.reminderDaysBeforeDue, reminderDaysBeforeDue) || other.reminderDaysBeforeDue == reminderDaysBeforeDue));
}


@override
int get hashCode => Object.hash(runtimeType,defaultLoanDurationDays,perBookDurationEnabled,reminderDaysBeforeDue);

@override
String toString() {
  return 'FrbLoanSettings(defaultLoanDurationDays: $defaultLoanDurationDays, perBookDurationEnabled: $perBookDurationEnabled, reminderDaysBeforeDue: $reminderDaysBeforeDue)';
}


}

/// @nodoc
abstract mixin class $FrbLoanSettingsCopyWith<$Res>  {
  factory $FrbLoanSettingsCopyWith(FrbLoanSettings value, $Res Function(FrbLoanSettings) _then) = _$FrbLoanSettingsCopyWithImpl;
@useResult
$Res call({
 int defaultLoanDurationDays, bool perBookDurationEnabled, int reminderDaysBeforeDue
});




}
/// @nodoc
class _$FrbLoanSettingsCopyWithImpl<$Res>
    implements $FrbLoanSettingsCopyWith<$Res> {
  _$FrbLoanSettingsCopyWithImpl(this._self, this._then);

  final FrbLoanSettings _self;
  final $Res Function(FrbLoanSettings) _then;

/// Create a copy of FrbLoanSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? defaultLoanDurationDays = null,Object? perBookDurationEnabled = null,Object? reminderDaysBeforeDue = null,}) {
  return _then(_self.copyWith(
defaultLoanDurationDays: null == defaultLoanDurationDays ? _self.defaultLoanDurationDays : defaultLoanDurationDays // ignore: cast_nullable_to_non_nullable
as int,perBookDurationEnabled: null == perBookDurationEnabled ? _self.perBookDurationEnabled : perBookDurationEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderDaysBeforeDue: null == reminderDaysBeforeDue ? _self.reminderDaysBeforeDue : reminderDaysBeforeDue // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbLoanSettings].
extension FrbLoanSettingsPatterns on FrbLoanSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbLoanSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbLoanSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbLoanSettings value)  $default,){
final _that = this;
switch (_that) {
case _FrbLoanSettings():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbLoanSettings value)?  $default,){
final _that = this;
switch (_that) {
case _FrbLoanSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int defaultLoanDurationDays,  bool perBookDurationEnabled,  int reminderDaysBeforeDue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbLoanSettings() when $default != null:
return $default(_that.defaultLoanDurationDays,_that.perBookDurationEnabled,_that.reminderDaysBeforeDue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int defaultLoanDurationDays,  bool perBookDurationEnabled,  int reminderDaysBeforeDue)  $default,) {final _that = this;
switch (_that) {
case _FrbLoanSettings():
return $default(_that.defaultLoanDurationDays,_that.perBookDurationEnabled,_that.reminderDaysBeforeDue);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int defaultLoanDurationDays,  bool perBookDurationEnabled,  int reminderDaysBeforeDue)?  $default,) {final _that = this;
switch (_that) {
case _FrbLoanSettings() when $default != null:
return $default(_that.defaultLoanDurationDays,_that.perBookDurationEnabled,_that.reminderDaysBeforeDue);case _:
  return null;

}
}

}

/// @nodoc


class _FrbLoanSettings implements FrbLoanSettings {
  const _FrbLoanSettings({required this.defaultLoanDurationDays, required this.perBookDurationEnabled, required this.reminderDaysBeforeDue});
  

@override final  int defaultLoanDurationDays;
@override final  bool perBookDurationEnabled;
@override final  int reminderDaysBeforeDue;

/// Create a copy of FrbLoanSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbLoanSettingsCopyWith<_FrbLoanSettings> get copyWith => __$FrbLoanSettingsCopyWithImpl<_FrbLoanSettings>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbLoanSettings&&(identical(other.defaultLoanDurationDays, defaultLoanDurationDays) || other.defaultLoanDurationDays == defaultLoanDurationDays)&&(identical(other.perBookDurationEnabled, perBookDurationEnabled) || other.perBookDurationEnabled == perBookDurationEnabled)&&(identical(other.reminderDaysBeforeDue, reminderDaysBeforeDue) || other.reminderDaysBeforeDue == reminderDaysBeforeDue));
}


@override
int get hashCode => Object.hash(runtimeType,defaultLoanDurationDays,perBookDurationEnabled,reminderDaysBeforeDue);

@override
String toString() {
  return 'FrbLoanSettings(defaultLoanDurationDays: $defaultLoanDurationDays, perBookDurationEnabled: $perBookDurationEnabled, reminderDaysBeforeDue: $reminderDaysBeforeDue)';
}


}

/// @nodoc
abstract mixin class _$FrbLoanSettingsCopyWith<$Res> implements $FrbLoanSettingsCopyWith<$Res> {
  factory _$FrbLoanSettingsCopyWith(_FrbLoanSettings value, $Res Function(_FrbLoanSettings) _then) = __$FrbLoanSettingsCopyWithImpl;
@override @useResult
$Res call({
 int defaultLoanDurationDays, bool perBookDurationEnabled, int reminderDaysBeforeDue
});




}
/// @nodoc
class __$FrbLoanSettingsCopyWithImpl<$Res>
    implements _$FrbLoanSettingsCopyWith<$Res> {
  __$FrbLoanSettingsCopyWithImpl(this._self, this._then);

  final _FrbLoanSettings _self;
  final $Res Function(_FrbLoanSettings) _then;

/// Create a copy of FrbLoanSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? defaultLoanDurationDays = null,Object? perBookDurationEnabled = null,Object? reminderDaysBeforeDue = null,}) {
  return _then(_FrbLoanSettings(
defaultLoanDurationDays: null == defaultLoanDurationDays ? _self.defaultLoanDurationDays : defaultLoanDurationDays // ignore: cast_nullable_to_non_nullable
as int,perBookDurationEnabled: null == perBookDurationEnabled ? _self.perBookDurationEnabled : perBookDurationEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderDaysBeforeDue: null == reminderDaysBeforeDue ? _self.reminderDaysBeforeDue : reminderDaysBeforeDue // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$FrbNoIsbnCluster {

 String get day; PlatformInt64 get count;
/// Create a copy of FrbNoIsbnCluster
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbNoIsbnClusterCopyWith<FrbNoIsbnCluster> get copyWith => _$FrbNoIsbnClusterCopyWithImpl<FrbNoIsbnCluster>(this as FrbNoIsbnCluster, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbNoIsbnCluster&&(identical(other.day, day) || other.day == day)&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode => Object.hash(runtimeType,day,count);

@override
String toString() {
  return 'FrbNoIsbnCluster(day: $day, count: $count)';
}


}

/// @nodoc
abstract mixin class $FrbNoIsbnClusterCopyWith<$Res>  {
  factory $FrbNoIsbnClusterCopyWith(FrbNoIsbnCluster value, $Res Function(FrbNoIsbnCluster) _then) = _$FrbNoIsbnClusterCopyWithImpl;
@useResult
$Res call({
 String day, PlatformInt64 count
});




}
/// @nodoc
class _$FrbNoIsbnClusterCopyWithImpl<$Res>
    implements $FrbNoIsbnClusterCopyWith<$Res> {
  _$FrbNoIsbnClusterCopyWithImpl(this._self, this._then);

  final FrbNoIsbnCluster _self;
  final $Res Function(FrbNoIsbnCluster) _then;

/// Create a copy of FrbNoIsbnCluster
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? count = null,}) {
  return _then(_self.copyWith(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as PlatformInt64,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbNoIsbnCluster].
extension FrbNoIsbnClusterPatterns on FrbNoIsbnCluster {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbNoIsbnCluster value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbNoIsbnCluster() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbNoIsbnCluster value)  $default,){
final _that = this;
switch (_that) {
case _FrbNoIsbnCluster():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbNoIsbnCluster value)?  $default,){
final _that = this;
switch (_that) {
case _FrbNoIsbnCluster() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String day,  PlatformInt64 count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbNoIsbnCluster() when $default != null:
return $default(_that.day,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String day,  PlatformInt64 count)  $default,) {final _that = this;
switch (_that) {
case _FrbNoIsbnCluster():
return $default(_that.day,_that.count);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String day,  PlatformInt64 count)?  $default,) {final _that = this;
switch (_that) {
case _FrbNoIsbnCluster() when $default != null:
return $default(_that.day,_that.count);case _:
  return null;

}
}

}

/// @nodoc


class _FrbNoIsbnCluster implements FrbNoIsbnCluster {
  const _FrbNoIsbnCluster({required this.day, required this.count});
  

@override final  String day;
@override final  PlatformInt64 count;

/// Create a copy of FrbNoIsbnCluster
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbNoIsbnClusterCopyWith<_FrbNoIsbnCluster> get copyWith => __$FrbNoIsbnClusterCopyWithImpl<_FrbNoIsbnCluster>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbNoIsbnCluster&&(identical(other.day, day) || other.day == day)&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode => Object.hash(runtimeType,day,count);

@override
String toString() {
  return 'FrbNoIsbnCluster(day: $day, count: $count)';
}


}

/// @nodoc
abstract mixin class _$FrbNoIsbnClusterCopyWith<$Res> implements $FrbNoIsbnClusterCopyWith<$Res> {
  factory _$FrbNoIsbnClusterCopyWith(_FrbNoIsbnCluster value, $Res Function(_FrbNoIsbnCluster) _then) = __$FrbNoIsbnClusterCopyWithImpl;
@override @useResult
$Res call({
 String day, PlatformInt64 count
});




}
/// @nodoc
class __$FrbNoIsbnClusterCopyWithImpl<$Res>
    implements _$FrbNoIsbnClusterCopyWith<$Res> {
  __$FrbNoIsbnClusterCopyWithImpl(this._self, this._then);

  final _FrbNoIsbnCluster _self;
  final $Res Function(_FrbNoIsbnCluster) _then;

/// Create a copy of FrbNoIsbnCluster
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? count = null,}) {
  return _then(_FrbNoIsbnCluster(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as PlatformInt64,
  ));
}


}

/// @nodoc
mixin _$FrbNudgeEvent {

 String get mailboxId; String get source;
/// Create a copy of FrbNudgeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbNudgeEventCopyWith<FrbNudgeEvent> get copyWith => _$FrbNudgeEventCopyWithImpl<FrbNudgeEvent>(this as FrbNudgeEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbNudgeEvent&&(identical(other.mailboxId, mailboxId) || other.mailboxId == mailboxId)&&(identical(other.source, source) || other.source == source));
}


@override
int get hashCode => Object.hash(runtimeType,mailboxId,source);

@override
String toString() {
  return 'FrbNudgeEvent(mailboxId: $mailboxId, source: $source)';
}


}

/// @nodoc
abstract mixin class $FrbNudgeEventCopyWith<$Res>  {
  factory $FrbNudgeEventCopyWith(FrbNudgeEvent value, $Res Function(FrbNudgeEvent) _then) = _$FrbNudgeEventCopyWithImpl;
@useResult
$Res call({
 String mailboxId, String source
});




}
/// @nodoc
class _$FrbNudgeEventCopyWithImpl<$Res>
    implements $FrbNudgeEventCopyWith<$Res> {
  _$FrbNudgeEventCopyWithImpl(this._self, this._then);

  final FrbNudgeEvent _self;
  final $Res Function(FrbNudgeEvent) _then;

/// Create a copy of FrbNudgeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mailboxId = null,Object? source = null,}) {
  return _then(_self.copyWith(
mailboxId: null == mailboxId ? _self.mailboxId : mailboxId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbNudgeEvent].
extension FrbNudgeEventPatterns on FrbNudgeEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbNudgeEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbNudgeEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbNudgeEvent value)  $default,){
final _that = this;
switch (_that) {
case _FrbNudgeEvent():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbNudgeEvent value)?  $default,){
final _that = this;
switch (_that) {
case _FrbNudgeEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mailboxId,  String source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbNudgeEvent() when $default != null:
return $default(_that.mailboxId,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mailboxId,  String source)  $default,) {final _that = this;
switch (_that) {
case _FrbNudgeEvent():
return $default(_that.mailboxId,_that.source);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mailboxId,  String source)?  $default,) {final _that = this;
switch (_that) {
case _FrbNudgeEvent() when $default != null:
return $default(_that.mailboxId,_that.source);case _:
  return null;

}
}

}

/// @nodoc


class _FrbNudgeEvent implements FrbNudgeEvent {
  const _FrbNudgeEvent({required this.mailboxId, required this.source});
  

@override final  String mailboxId;
@override final  String source;

/// Create a copy of FrbNudgeEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbNudgeEventCopyWith<_FrbNudgeEvent> get copyWith => __$FrbNudgeEventCopyWithImpl<_FrbNudgeEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbNudgeEvent&&(identical(other.mailboxId, mailboxId) || other.mailboxId == mailboxId)&&(identical(other.source, source) || other.source == source));
}


@override
int get hashCode => Object.hash(runtimeType,mailboxId,source);

@override
String toString() {
  return 'FrbNudgeEvent(mailboxId: $mailboxId, source: $source)';
}


}

/// @nodoc
abstract mixin class _$FrbNudgeEventCopyWith<$Res> implements $FrbNudgeEventCopyWith<$Res> {
  factory _$FrbNudgeEventCopyWith(_FrbNudgeEvent value, $Res Function(_FrbNudgeEvent) _then) = __$FrbNudgeEventCopyWithImpl;
@override @useResult
$Res call({
 String mailboxId, String source
});




}
/// @nodoc
class __$FrbNudgeEventCopyWithImpl<$Res>
    implements _$FrbNudgeEventCopyWith<$Res> {
  __$FrbNudgeEventCopyWithImpl(this._self, this._then);

  final _FrbNudgeEvent _self;
  final $Res Function(_FrbNudgeEvent) _then;

/// Create a copy of FrbNudgeEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mailboxId = null,Object? source = null,}) {
  return _then(_FrbNudgeEvent(
mailboxId: null == mailboxId ? _self.mailboxId : mailboxId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$FrbOperationLogEntry {

 int get id; String get entityType; String get entityId; String get operation; String? get payload; String get status; String? get errorMessage; bool get pinned; String get createdAt;
/// Create a copy of FrbOperationLogEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbOperationLogEntryCopyWith<FrbOperationLogEntry> get copyWith => _$FrbOperationLogEntryCopyWithImpl<FrbOperationLogEntry>(this as FrbOperationLogEntry, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbOperationLogEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.entityType, entityType) || other.entityType == entityType)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&(identical(other.operation, operation) || other.operation == operation)&&(identical(other.payload, payload) || other.payload == payload)&&(identical(other.status, status) || other.status == status)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.pinned, pinned) || other.pinned == pinned)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,entityType,entityId,operation,payload,status,errorMessage,pinned,createdAt);

@override
String toString() {
  return 'FrbOperationLogEntry(id: $id, entityType: $entityType, entityId: $entityId, operation: $operation, payload: $payload, status: $status, errorMessage: $errorMessage, pinned: $pinned, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $FrbOperationLogEntryCopyWith<$Res>  {
  factory $FrbOperationLogEntryCopyWith(FrbOperationLogEntry value, $Res Function(FrbOperationLogEntry) _then) = _$FrbOperationLogEntryCopyWithImpl;
@useResult
$Res call({
 int id, String entityType, String entityId, String operation, String? payload, String status, String? errorMessage, bool pinned, String createdAt
});




}
/// @nodoc
class _$FrbOperationLogEntryCopyWithImpl<$Res>
    implements $FrbOperationLogEntryCopyWith<$Res> {
  _$FrbOperationLogEntryCopyWithImpl(this._self, this._then);

  final FrbOperationLogEntry _self;
  final $Res Function(FrbOperationLogEntry) _then;

/// Create a copy of FrbOperationLogEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? entityType = null,Object? entityId = null,Object? operation = null,Object? payload = freezed,Object? status = null,Object? errorMessage = freezed,Object? pinned = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as String,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,operation: null == operation ? _self.operation : operation // ignore: cast_nullable_to_non_nullable
as String,payload: freezed == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbOperationLogEntry].
extension FrbOperationLogEntryPatterns on FrbOperationLogEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbOperationLogEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbOperationLogEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbOperationLogEntry value)  $default,){
final _that = this;
switch (_that) {
case _FrbOperationLogEntry():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbOperationLogEntry value)?  $default,){
final _that = this;
switch (_that) {
case _FrbOperationLogEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String entityType,  String entityId,  String operation,  String? payload,  String status,  String? errorMessage,  bool pinned,  String createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbOperationLogEntry() when $default != null:
return $default(_that.id,_that.entityType,_that.entityId,_that.operation,_that.payload,_that.status,_that.errorMessage,_that.pinned,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String entityType,  String entityId,  String operation,  String? payload,  String status,  String? errorMessage,  bool pinned,  String createdAt)  $default,) {final _that = this;
switch (_that) {
case _FrbOperationLogEntry():
return $default(_that.id,_that.entityType,_that.entityId,_that.operation,_that.payload,_that.status,_that.errorMessage,_that.pinned,_that.createdAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String entityType,  String entityId,  String operation,  String? payload,  String status,  String? errorMessage,  bool pinned,  String createdAt)?  $default,) {final _that = this;
switch (_that) {
case _FrbOperationLogEntry() when $default != null:
return $default(_that.id,_that.entityType,_that.entityId,_that.operation,_that.payload,_that.status,_that.errorMessage,_that.pinned,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _FrbOperationLogEntry implements FrbOperationLogEntry {
  const _FrbOperationLogEntry({required this.id, required this.entityType, required this.entityId, required this.operation, this.payload, required this.status, this.errorMessage, required this.pinned, required this.createdAt});
  

@override final  int id;
@override final  String entityType;
@override final  String entityId;
@override final  String operation;
@override final  String? payload;
@override final  String status;
@override final  String? errorMessage;
@override final  bool pinned;
@override final  String createdAt;

/// Create a copy of FrbOperationLogEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbOperationLogEntryCopyWith<_FrbOperationLogEntry> get copyWith => __$FrbOperationLogEntryCopyWithImpl<_FrbOperationLogEntry>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbOperationLogEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.entityType, entityType) || other.entityType == entityType)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&(identical(other.operation, operation) || other.operation == operation)&&(identical(other.payload, payload) || other.payload == payload)&&(identical(other.status, status) || other.status == status)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.pinned, pinned) || other.pinned == pinned)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,entityType,entityId,operation,payload,status,errorMessage,pinned,createdAt);

@override
String toString() {
  return 'FrbOperationLogEntry(id: $id, entityType: $entityType, entityId: $entityId, operation: $operation, payload: $payload, status: $status, errorMessage: $errorMessage, pinned: $pinned, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$FrbOperationLogEntryCopyWith<$Res> implements $FrbOperationLogEntryCopyWith<$Res> {
  factory _$FrbOperationLogEntryCopyWith(_FrbOperationLogEntry value, $Res Function(_FrbOperationLogEntry) _then) = __$FrbOperationLogEntryCopyWithImpl;
@override @useResult
$Res call({
 int id, String entityType, String entityId, String operation, String? payload, String status, String? errorMessage, bool pinned, String createdAt
});




}
/// @nodoc
class __$FrbOperationLogEntryCopyWithImpl<$Res>
    implements _$FrbOperationLogEntryCopyWith<$Res> {
  __$FrbOperationLogEntryCopyWithImpl(this._self, this._then);

  final _FrbOperationLogEntry _self;
  final $Res Function(_FrbOperationLogEntry) _then;

/// Create a copy of FrbOperationLogEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? entityType = null,Object? entityId = null,Object? operation = null,Object? payload = freezed,Object? status = null,Object? errorMessage = freezed,Object? pinned = null,Object? createdAt = null,}) {
  return _then(_FrbOperationLogEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as String,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,operation: null == operation ? _self.operation : operation // ignore: cast_nullable_to_non_nullable
as String,payload: freezed == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$FrbOperationLogStats {

 BigInt get total; BigInt get today; BigInt get pending; BigInt get failed;
/// Create a copy of FrbOperationLogStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbOperationLogStatsCopyWith<FrbOperationLogStats> get copyWith => _$FrbOperationLogStatsCopyWithImpl<FrbOperationLogStats>(this as FrbOperationLogStats, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbOperationLogStats&&(identical(other.total, total) || other.total == total)&&(identical(other.today, today) || other.today == today)&&(identical(other.pending, pending) || other.pending == pending)&&(identical(other.failed, failed) || other.failed == failed));
}


@override
int get hashCode => Object.hash(runtimeType,total,today,pending,failed);

@override
String toString() {
  return 'FrbOperationLogStats(total: $total, today: $today, pending: $pending, failed: $failed)';
}


}

/// @nodoc
abstract mixin class $FrbOperationLogStatsCopyWith<$Res>  {
  factory $FrbOperationLogStatsCopyWith(FrbOperationLogStats value, $Res Function(FrbOperationLogStats) _then) = _$FrbOperationLogStatsCopyWithImpl;
@useResult
$Res call({
 BigInt total, BigInt today, BigInt pending, BigInt failed
});




}
/// @nodoc
class _$FrbOperationLogStatsCopyWithImpl<$Res>
    implements $FrbOperationLogStatsCopyWith<$Res> {
  _$FrbOperationLogStatsCopyWithImpl(this._self, this._then);

  final FrbOperationLogStats _self;
  final $Res Function(FrbOperationLogStats) _then;

/// Create a copy of FrbOperationLogStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? today = null,Object? pending = null,Object? failed = null,}) {
  return _then(_self.copyWith(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as BigInt,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as BigInt,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as BigInt,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbOperationLogStats].
extension FrbOperationLogStatsPatterns on FrbOperationLogStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbOperationLogStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbOperationLogStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbOperationLogStats value)  $default,){
final _that = this;
switch (_that) {
case _FrbOperationLogStats():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbOperationLogStats value)?  $default,){
final _that = this;
switch (_that) {
case _FrbOperationLogStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BigInt total,  BigInt today,  BigInt pending,  BigInt failed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbOperationLogStats() when $default != null:
return $default(_that.total,_that.today,_that.pending,_that.failed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BigInt total,  BigInt today,  BigInt pending,  BigInt failed)  $default,) {final _that = this;
switch (_that) {
case _FrbOperationLogStats():
return $default(_that.total,_that.today,_that.pending,_that.failed);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BigInt total,  BigInt today,  BigInt pending,  BigInt failed)?  $default,) {final _that = this;
switch (_that) {
case _FrbOperationLogStats() when $default != null:
return $default(_that.total,_that.today,_that.pending,_that.failed);case _:
  return null;

}
}

}

/// @nodoc


class _FrbOperationLogStats implements FrbOperationLogStats {
  const _FrbOperationLogStats({required this.total, required this.today, required this.pending, required this.failed});
  

@override final  BigInt total;
@override final  BigInt today;
@override final  BigInt pending;
@override final  BigInt failed;

/// Create a copy of FrbOperationLogStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbOperationLogStatsCopyWith<_FrbOperationLogStats> get copyWith => __$FrbOperationLogStatsCopyWithImpl<_FrbOperationLogStats>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbOperationLogStats&&(identical(other.total, total) || other.total == total)&&(identical(other.today, today) || other.today == today)&&(identical(other.pending, pending) || other.pending == pending)&&(identical(other.failed, failed) || other.failed == failed));
}


@override
int get hashCode => Object.hash(runtimeType,total,today,pending,failed);

@override
String toString() {
  return 'FrbOperationLogStats(total: $total, today: $today, pending: $pending, failed: $failed)';
}


}

/// @nodoc
abstract mixin class _$FrbOperationLogStatsCopyWith<$Res> implements $FrbOperationLogStatsCopyWith<$Res> {
  factory _$FrbOperationLogStatsCopyWith(_FrbOperationLogStats value, $Res Function(_FrbOperationLogStats) _then) = __$FrbOperationLogStatsCopyWithImpl;
@override @useResult
$Res call({
 BigInt total, BigInt today, BigInt pending, BigInt failed
});




}
/// @nodoc
class __$FrbOperationLogStatsCopyWithImpl<$Res>
    implements _$FrbOperationLogStatsCopyWith<$Res> {
  __$FrbOperationLogStatsCopyWithImpl(this._self, this._then);

  final _FrbOperationLogStats _self;
  final $Res Function(_FrbOperationLogStats) _then;

/// Create a copy of FrbOperationLogStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? today = null,Object? pending = null,Object? failed = null,}) {
  return _then(_FrbOperationLogStats(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as BigInt,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as BigInt,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as BigInt,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc
mixin _$FrbProfileChangedEvent {

 int get peerId; List<String> get changed;
/// Create a copy of FrbProfileChangedEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbProfileChangedEventCopyWith<FrbProfileChangedEvent> get copyWith => _$FrbProfileChangedEventCopyWithImpl<FrbProfileChangedEvent>(this as FrbProfileChangedEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbProfileChangedEvent&&(identical(other.peerId, peerId) || other.peerId == peerId)&&const DeepCollectionEquality().equals(other.changed, changed));
}


@override
int get hashCode => Object.hash(runtimeType,peerId,const DeepCollectionEquality().hash(changed));

@override
String toString() {
  return 'FrbProfileChangedEvent(peerId: $peerId, changed: $changed)';
}


}

/// @nodoc
abstract mixin class $FrbProfileChangedEventCopyWith<$Res>  {
  factory $FrbProfileChangedEventCopyWith(FrbProfileChangedEvent value, $Res Function(FrbProfileChangedEvent) _then) = _$FrbProfileChangedEventCopyWithImpl;
@useResult
$Res call({
 int peerId, List<String> changed
});




}
/// @nodoc
class _$FrbProfileChangedEventCopyWithImpl<$Res>
    implements $FrbProfileChangedEventCopyWith<$Res> {
  _$FrbProfileChangedEventCopyWithImpl(this._self, this._then);

  final FrbProfileChangedEvent _self;
  final $Res Function(FrbProfileChangedEvent) _then;

/// Create a copy of FrbProfileChangedEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? peerId = null,Object? changed = null,}) {
  return _then(_self.copyWith(
peerId: null == peerId ? _self.peerId : peerId // ignore: cast_nullable_to_non_nullable
as int,changed: null == changed ? _self.changed : changed // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbProfileChangedEvent].
extension FrbProfileChangedEventPatterns on FrbProfileChangedEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbProfileChangedEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbProfileChangedEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbProfileChangedEvent value)  $default,){
final _that = this;
switch (_that) {
case _FrbProfileChangedEvent():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbProfileChangedEvent value)?  $default,){
final _that = this;
switch (_that) {
case _FrbProfileChangedEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int peerId,  List<String> changed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbProfileChangedEvent() when $default != null:
return $default(_that.peerId,_that.changed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int peerId,  List<String> changed)  $default,) {final _that = this;
switch (_that) {
case _FrbProfileChangedEvent():
return $default(_that.peerId,_that.changed);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int peerId,  List<String> changed)?  $default,) {final _that = this;
switch (_that) {
case _FrbProfileChangedEvent() when $default != null:
return $default(_that.peerId,_that.changed);case _:
  return null;

}
}

}

/// @nodoc


class _FrbProfileChangedEvent implements FrbProfileChangedEvent {
  const _FrbProfileChangedEvent({required this.peerId, required final  List<String> changed}): _changed = changed;
  

@override final  int peerId;
 final  List<String> _changed;
@override List<String> get changed {
  if (_changed is EqualUnmodifiableListView) return _changed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_changed);
}


/// Create a copy of FrbProfileChangedEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbProfileChangedEventCopyWith<_FrbProfileChangedEvent> get copyWith => __$FrbProfileChangedEventCopyWithImpl<_FrbProfileChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbProfileChangedEvent&&(identical(other.peerId, peerId) || other.peerId == peerId)&&const DeepCollectionEquality().equals(other._changed, _changed));
}


@override
int get hashCode => Object.hash(runtimeType,peerId,const DeepCollectionEquality().hash(_changed));

@override
String toString() {
  return 'FrbProfileChangedEvent(peerId: $peerId, changed: $changed)';
}


}

/// @nodoc
abstract mixin class _$FrbProfileChangedEventCopyWith<$Res> implements $FrbProfileChangedEventCopyWith<$Res> {
  factory _$FrbProfileChangedEventCopyWith(_FrbProfileChangedEvent value, $Res Function(_FrbProfileChangedEvent) _then) = __$FrbProfileChangedEventCopyWithImpl;
@override @useResult
$Res call({
 int peerId, List<String> changed
});




}
/// @nodoc
class __$FrbProfileChangedEventCopyWithImpl<$Res>
    implements _$FrbProfileChangedEventCopyWith<$Res> {
  __$FrbProfileChangedEventCopyWithImpl(this._self, this._then);

  final _FrbProfileChangedEvent _self;
  final $Res Function(_FrbProfileChangedEvent) _then;

/// Create a copy of FrbProfileChangedEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? peerId = null,Object? changed = null,}) {
  return _then(_FrbProfileChangedEvent(
peerId: null == peerId ? _self.peerId : peerId // ignore: cast_nullable_to_non_nullable
as int,changed: null == changed ? _self._changed : changed // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
mixin _$FrbReadRecord {

 FrbBook get book; bool get created; bool get wasAlreadyRead;
/// Create a copy of FrbReadRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbReadRecordCopyWith<FrbReadRecord> get copyWith => _$FrbReadRecordCopyWithImpl<FrbReadRecord>(this as FrbReadRecord, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbReadRecord&&(identical(other.book, book) || other.book == book)&&(identical(other.created, created) || other.created == created)&&(identical(other.wasAlreadyRead, wasAlreadyRead) || other.wasAlreadyRead == wasAlreadyRead));
}


@override
int get hashCode => Object.hash(runtimeType,book,created,wasAlreadyRead);

@override
String toString() {
  return 'FrbReadRecord(book: $book, created: $created, wasAlreadyRead: $wasAlreadyRead)';
}


}

/// @nodoc
abstract mixin class $FrbReadRecordCopyWith<$Res>  {
  factory $FrbReadRecordCopyWith(FrbReadRecord value, $Res Function(FrbReadRecord) _then) = _$FrbReadRecordCopyWithImpl;
@useResult
$Res call({
 FrbBook book, bool created, bool wasAlreadyRead
});


$FrbBookCopyWith<$Res> get book;

}
/// @nodoc
class _$FrbReadRecordCopyWithImpl<$Res>
    implements $FrbReadRecordCopyWith<$Res> {
  _$FrbReadRecordCopyWithImpl(this._self, this._then);

  final FrbReadRecord _self;
  final $Res Function(FrbReadRecord) _then;

/// Create a copy of FrbReadRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? book = null,Object? created = null,Object? wasAlreadyRead = null,}) {
  return _then(_self.copyWith(
book: null == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as FrbBook,created: null == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as bool,wasAlreadyRead: null == wasAlreadyRead ? _self.wasAlreadyRead : wasAlreadyRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of FrbReadRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FrbBookCopyWith<$Res> get book {
  
  return $FrbBookCopyWith<$Res>(_self.book, (value) {
    return _then(_self.copyWith(book: value));
  });
}
}


/// Adds pattern-matching-related methods to [FrbReadRecord].
extension FrbReadRecordPatterns on FrbReadRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbReadRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbReadRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbReadRecord value)  $default,){
final _that = this;
switch (_that) {
case _FrbReadRecord():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbReadRecord value)?  $default,){
final _that = this;
switch (_that) {
case _FrbReadRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( FrbBook book,  bool created,  bool wasAlreadyRead)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbReadRecord() when $default != null:
return $default(_that.book,_that.created,_that.wasAlreadyRead);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( FrbBook book,  bool created,  bool wasAlreadyRead)  $default,) {final _that = this;
switch (_that) {
case _FrbReadRecord():
return $default(_that.book,_that.created,_that.wasAlreadyRead);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( FrbBook book,  bool created,  bool wasAlreadyRead)?  $default,) {final _that = this;
switch (_that) {
case _FrbReadRecord() when $default != null:
return $default(_that.book,_that.created,_that.wasAlreadyRead);case _:
  return null;

}
}

}

/// @nodoc


class _FrbReadRecord implements FrbReadRecord {
  const _FrbReadRecord({required this.book, required this.created, required this.wasAlreadyRead});
  

@override final  FrbBook book;
@override final  bool created;
@override final  bool wasAlreadyRead;

/// Create a copy of FrbReadRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbReadRecordCopyWith<_FrbReadRecord> get copyWith => __$FrbReadRecordCopyWithImpl<_FrbReadRecord>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbReadRecord&&(identical(other.book, book) || other.book == book)&&(identical(other.created, created) || other.created == created)&&(identical(other.wasAlreadyRead, wasAlreadyRead) || other.wasAlreadyRead == wasAlreadyRead));
}


@override
int get hashCode => Object.hash(runtimeType,book,created,wasAlreadyRead);

@override
String toString() {
  return 'FrbReadRecord(book: $book, created: $created, wasAlreadyRead: $wasAlreadyRead)';
}


}

/// @nodoc
abstract mixin class _$FrbReadRecordCopyWith<$Res> implements $FrbReadRecordCopyWith<$Res> {
  factory _$FrbReadRecordCopyWith(_FrbReadRecord value, $Res Function(_FrbReadRecord) _then) = __$FrbReadRecordCopyWithImpl;
@override @useResult
$Res call({
 FrbBook book, bool created, bool wasAlreadyRead
});


@override $FrbBookCopyWith<$Res> get book;

}
/// @nodoc
class __$FrbReadRecordCopyWithImpl<$Res>
    implements _$FrbReadRecordCopyWith<$Res> {
  __$FrbReadRecordCopyWithImpl(this._self, this._then);

  final _FrbReadRecord _self;
  final $Res Function(_FrbReadRecord) _then;

/// Create a copy of FrbReadRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? book = null,Object? created = null,Object? wasAlreadyRead = null,}) {
  return _then(_FrbReadRecord(
book: null == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as FrbBook,created: null == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as bool,wasAlreadyRead: null == wasAlreadyRead ? _self.wasAlreadyRead : wasAlreadyRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of FrbReadRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FrbBookCopyWith<$Res> get book {
  
  return $FrbBookCopyWith<$Res>(_self.book, (value) {
    return _then(_self.copyWith(book: value));
  });
}
}

/// @nodoc
mixin _$FrbRegisterParams {

 String get nodeId; String get displayName; int get bookCount; bool? get isListed; bool? get requiresApproval; String get acceptFrom; String? get description; String? get locationCountry; PlatformInt64? get locationCityId; bool? get allowBorrowing; String? get x25519PublicKey; String? get website; String? get deviceModel; String? get deviceFingerprint; String? get appVersion; String? get relayUrl; String? get relayMailboxId; String? get relayWriteToken; String? get avatarConfig; bool get adoptHubVisibility;
/// Create a copy of FrbRegisterParams
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbRegisterParamsCopyWith<FrbRegisterParams> get copyWith => _$FrbRegisterParamsCopyWithImpl<FrbRegisterParams>(this as FrbRegisterParams, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbRegisterParams&&(identical(other.nodeId, nodeId) || other.nodeId == nodeId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.bookCount, bookCount) || other.bookCount == bookCount)&&(identical(other.isListed, isListed) || other.isListed == isListed)&&(identical(other.requiresApproval, requiresApproval) || other.requiresApproval == requiresApproval)&&(identical(other.acceptFrom, acceptFrom) || other.acceptFrom == acceptFrom)&&(identical(other.description, description) || other.description == description)&&(identical(other.locationCountry, locationCountry) || other.locationCountry == locationCountry)&&(identical(other.locationCityId, locationCityId) || other.locationCityId == locationCityId)&&(identical(other.allowBorrowing, allowBorrowing) || other.allowBorrowing == allowBorrowing)&&(identical(other.x25519PublicKey, x25519PublicKey) || other.x25519PublicKey == x25519PublicKey)&&(identical(other.website, website) || other.website == website)&&(identical(other.deviceModel, deviceModel) || other.deviceModel == deviceModel)&&(identical(other.deviceFingerprint, deviceFingerprint) || other.deviceFingerprint == deviceFingerprint)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.relayUrl, relayUrl) || other.relayUrl == relayUrl)&&(identical(other.relayMailboxId, relayMailboxId) || other.relayMailboxId == relayMailboxId)&&(identical(other.relayWriteToken, relayWriteToken) || other.relayWriteToken == relayWriteToken)&&(identical(other.avatarConfig, avatarConfig) || other.avatarConfig == avatarConfig)&&(identical(other.adoptHubVisibility, adoptHubVisibility) || other.adoptHubVisibility == adoptHubVisibility));
}


@override
int get hashCode => Object.hashAll([runtimeType,nodeId,displayName,bookCount,isListed,requiresApproval,acceptFrom,description,locationCountry,locationCityId,allowBorrowing,x25519PublicKey,website,deviceModel,deviceFingerprint,appVersion,relayUrl,relayMailboxId,relayWriteToken,avatarConfig,adoptHubVisibility]);

@override
String toString() {
  return 'FrbRegisterParams(nodeId: $nodeId, displayName: $displayName, bookCount: $bookCount, isListed: $isListed, requiresApproval: $requiresApproval, acceptFrom: $acceptFrom, description: $description, locationCountry: $locationCountry, locationCityId: $locationCityId, allowBorrowing: $allowBorrowing, x25519PublicKey: $x25519PublicKey, website: $website, deviceModel: $deviceModel, deviceFingerprint: $deviceFingerprint, appVersion: $appVersion, relayUrl: $relayUrl, relayMailboxId: $relayMailboxId, relayWriteToken: $relayWriteToken, avatarConfig: $avatarConfig, adoptHubVisibility: $adoptHubVisibility)';
}


}

/// @nodoc
abstract mixin class $FrbRegisterParamsCopyWith<$Res>  {
  factory $FrbRegisterParamsCopyWith(FrbRegisterParams value, $Res Function(FrbRegisterParams) _then) = _$FrbRegisterParamsCopyWithImpl;
@useResult
$Res call({
 String nodeId, String displayName, int bookCount, bool? isListed, bool? requiresApproval, String acceptFrom, String? description, String? locationCountry, PlatformInt64? locationCityId, bool? allowBorrowing, String? x25519PublicKey, String? website, String? deviceModel, String? deviceFingerprint, String? appVersion, String? relayUrl, String? relayMailboxId, String? relayWriteToken, String? avatarConfig, bool adoptHubVisibility
});




}
/// @nodoc
class _$FrbRegisterParamsCopyWithImpl<$Res>
    implements $FrbRegisterParamsCopyWith<$Res> {
  _$FrbRegisterParamsCopyWithImpl(this._self, this._then);

  final FrbRegisterParams _self;
  final $Res Function(FrbRegisterParams) _then;

/// Create a copy of FrbRegisterParams
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nodeId = null,Object? displayName = null,Object? bookCount = null,Object? isListed = freezed,Object? requiresApproval = freezed,Object? acceptFrom = null,Object? description = freezed,Object? locationCountry = freezed,Object? locationCityId = freezed,Object? allowBorrowing = freezed,Object? x25519PublicKey = freezed,Object? website = freezed,Object? deviceModel = freezed,Object? deviceFingerprint = freezed,Object? appVersion = freezed,Object? relayUrl = freezed,Object? relayMailboxId = freezed,Object? relayWriteToken = freezed,Object? avatarConfig = freezed,Object? adoptHubVisibility = null,}) {
  return _then(_self.copyWith(
nodeId: null == nodeId ? _self.nodeId : nodeId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,bookCount: null == bookCount ? _self.bookCount : bookCount // ignore: cast_nullable_to_non_nullable
as int,isListed: freezed == isListed ? _self.isListed : isListed // ignore: cast_nullable_to_non_nullable
as bool?,requiresApproval: freezed == requiresApproval ? _self.requiresApproval : requiresApproval // ignore: cast_nullable_to_non_nullable
as bool?,acceptFrom: null == acceptFrom ? _self.acceptFrom : acceptFrom // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,locationCountry: freezed == locationCountry ? _self.locationCountry : locationCountry // ignore: cast_nullable_to_non_nullable
as String?,locationCityId: freezed == locationCityId ? _self.locationCityId : locationCityId // ignore: cast_nullable_to_non_nullable
as PlatformInt64?,allowBorrowing: freezed == allowBorrowing ? _self.allowBorrowing : allowBorrowing // ignore: cast_nullable_to_non_nullable
as bool?,x25519PublicKey: freezed == x25519PublicKey ? _self.x25519PublicKey : x25519PublicKey // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as String?,deviceFingerprint: freezed == deviceFingerprint ? _self.deviceFingerprint : deviceFingerprint // ignore: cast_nullable_to_non_nullable
as String?,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,relayUrl: freezed == relayUrl ? _self.relayUrl : relayUrl // ignore: cast_nullable_to_non_nullable
as String?,relayMailboxId: freezed == relayMailboxId ? _self.relayMailboxId : relayMailboxId // ignore: cast_nullable_to_non_nullable
as String?,relayWriteToken: freezed == relayWriteToken ? _self.relayWriteToken : relayWriteToken // ignore: cast_nullable_to_non_nullable
as String?,avatarConfig: freezed == avatarConfig ? _self.avatarConfig : avatarConfig // ignore: cast_nullable_to_non_nullable
as String?,adoptHubVisibility: null == adoptHubVisibility ? _self.adoptHubVisibility : adoptHubVisibility // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbRegisterParams].
extension FrbRegisterParamsPatterns on FrbRegisterParams {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbRegisterParams value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbRegisterParams() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbRegisterParams value)  $default,){
final _that = this;
switch (_that) {
case _FrbRegisterParams():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbRegisterParams value)?  $default,){
final _that = this;
switch (_that) {
case _FrbRegisterParams() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nodeId,  String displayName,  int bookCount,  bool? isListed,  bool? requiresApproval,  String acceptFrom,  String? description,  String? locationCountry,  PlatformInt64? locationCityId,  bool? allowBorrowing,  String? x25519PublicKey,  String? website,  String? deviceModel,  String? deviceFingerprint,  String? appVersion,  String? relayUrl,  String? relayMailboxId,  String? relayWriteToken,  String? avatarConfig,  bool adoptHubVisibility)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbRegisterParams() when $default != null:
return $default(_that.nodeId,_that.displayName,_that.bookCount,_that.isListed,_that.requiresApproval,_that.acceptFrom,_that.description,_that.locationCountry,_that.locationCityId,_that.allowBorrowing,_that.x25519PublicKey,_that.website,_that.deviceModel,_that.deviceFingerprint,_that.appVersion,_that.relayUrl,_that.relayMailboxId,_that.relayWriteToken,_that.avatarConfig,_that.adoptHubVisibility);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nodeId,  String displayName,  int bookCount,  bool? isListed,  bool? requiresApproval,  String acceptFrom,  String? description,  String? locationCountry,  PlatformInt64? locationCityId,  bool? allowBorrowing,  String? x25519PublicKey,  String? website,  String? deviceModel,  String? deviceFingerprint,  String? appVersion,  String? relayUrl,  String? relayMailboxId,  String? relayWriteToken,  String? avatarConfig,  bool adoptHubVisibility)  $default,) {final _that = this;
switch (_that) {
case _FrbRegisterParams():
return $default(_that.nodeId,_that.displayName,_that.bookCount,_that.isListed,_that.requiresApproval,_that.acceptFrom,_that.description,_that.locationCountry,_that.locationCityId,_that.allowBorrowing,_that.x25519PublicKey,_that.website,_that.deviceModel,_that.deviceFingerprint,_that.appVersion,_that.relayUrl,_that.relayMailboxId,_that.relayWriteToken,_that.avatarConfig,_that.adoptHubVisibility);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nodeId,  String displayName,  int bookCount,  bool? isListed,  bool? requiresApproval,  String acceptFrom,  String? description,  String? locationCountry,  PlatformInt64? locationCityId,  bool? allowBorrowing,  String? x25519PublicKey,  String? website,  String? deviceModel,  String? deviceFingerprint,  String? appVersion,  String? relayUrl,  String? relayMailboxId,  String? relayWriteToken,  String? avatarConfig,  bool adoptHubVisibility)?  $default,) {final _that = this;
switch (_that) {
case _FrbRegisterParams() when $default != null:
return $default(_that.nodeId,_that.displayName,_that.bookCount,_that.isListed,_that.requiresApproval,_that.acceptFrom,_that.description,_that.locationCountry,_that.locationCityId,_that.allowBorrowing,_that.x25519PublicKey,_that.website,_that.deviceModel,_that.deviceFingerprint,_that.appVersion,_that.relayUrl,_that.relayMailboxId,_that.relayWriteToken,_that.avatarConfig,_that.adoptHubVisibility);case _:
  return null;

}
}

}

/// @nodoc


class _FrbRegisterParams implements FrbRegisterParams {
  const _FrbRegisterParams({required this.nodeId, required this.displayName, required this.bookCount, this.isListed, this.requiresApproval, required this.acceptFrom, this.description, this.locationCountry, this.locationCityId, this.allowBorrowing, this.x25519PublicKey, this.website, this.deviceModel, this.deviceFingerprint, this.appVersion, this.relayUrl, this.relayMailboxId, this.relayWriteToken, this.avatarConfig, required this.adoptHubVisibility});
  

@override final  String nodeId;
@override final  String displayName;
@override final  int bookCount;
@override final  bool? isListed;
@override final  bool? requiresApproval;
@override final  String acceptFrom;
@override final  String? description;
@override final  String? locationCountry;
@override final  PlatformInt64? locationCityId;
@override final  bool? allowBorrowing;
@override final  String? x25519PublicKey;
@override final  String? website;
@override final  String? deviceModel;
@override final  String? deviceFingerprint;
@override final  String? appVersion;
@override final  String? relayUrl;
@override final  String? relayMailboxId;
@override final  String? relayWriteToken;
@override final  String? avatarConfig;
@override final  bool adoptHubVisibility;

/// Create a copy of FrbRegisterParams
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbRegisterParamsCopyWith<_FrbRegisterParams> get copyWith => __$FrbRegisterParamsCopyWithImpl<_FrbRegisterParams>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbRegisterParams&&(identical(other.nodeId, nodeId) || other.nodeId == nodeId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.bookCount, bookCount) || other.bookCount == bookCount)&&(identical(other.isListed, isListed) || other.isListed == isListed)&&(identical(other.requiresApproval, requiresApproval) || other.requiresApproval == requiresApproval)&&(identical(other.acceptFrom, acceptFrom) || other.acceptFrom == acceptFrom)&&(identical(other.description, description) || other.description == description)&&(identical(other.locationCountry, locationCountry) || other.locationCountry == locationCountry)&&(identical(other.locationCityId, locationCityId) || other.locationCityId == locationCityId)&&(identical(other.allowBorrowing, allowBorrowing) || other.allowBorrowing == allowBorrowing)&&(identical(other.x25519PublicKey, x25519PublicKey) || other.x25519PublicKey == x25519PublicKey)&&(identical(other.website, website) || other.website == website)&&(identical(other.deviceModel, deviceModel) || other.deviceModel == deviceModel)&&(identical(other.deviceFingerprint, deviceFingerprint) || other.deviceFingerprint == deviceFingerprint)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.relayUrl, relayUrl) || other.relayUrl == relayUrl)&&(identical(other.relayMailboxId, relayMailboxId) || other.relayMailboxId == relayMailboxId)&&(identical(other.relayWriteToken, relayWriteToken) || other.relayWriteToken == relayWriteToken)&&(identical(other.avatarConfig, avatarConfig) || other.avatarConfig == avatarConfig)&&(identical(other.adoptHubVisibility, adoptHubVisibility) || other.adoptHubVisibility == adoptHubVisibility));
}


@override
int get hashCode => Object.hashAll([runtimeType,nodeId,displayName,bookCount,isListed,requiresApproval,acceptFrom,description,locationCountry,locationCityId,allowBorrowing,x25519PublicKey,website,deviceModel,deviceFingerprint,appVersion,relayUrl,relayMailboxId,relayWriteToken,avatarConfig,adoptHubVisibility]);

@override
String toString() {
  return 'FrbRegisterParams(nodeId: $nodeId, displayName: $displayName, bookCount: $bookCount, isListed: $isListed, requiresApproval: $requiresApproval, acceptFrom: $acceptFrom, description: $description, locationCountry: $locationCountry, locationCityId: $locationCityId, allowBorrowing: $allowBorrowing, x25519PublicKey: $x25519PublicKey, website: $website, deviceModel: $deviceModel, deviceFingerprint: $deviceFingerprint, appVersion: $appVersion, relayUrl: $relayUrl, relayMailboxId: $relayMailboxId, relayWriteToken: $relayWriteToken, avatarConfig: $avatarConfig, adoptHubVisibility: $adoptHubVisibility)';
}


}

/// @nodoc
abstract mixin class _$FrbRegisterParamsCopyWith<$Res> implements $FrbRegisterParamsCopyWith<$Res> {
  factory _$FrbRegisterParamsCopyWith(_FrbRegisterParams value, $Res Function(_FrbRegisterParams) _then) = __$FrbRegisterParamsCopyWithImpl;
@override @useResult
$Res call({
 String nodeId, String displayName, int bookCount, bool? isListed, bool? requiresApproval, String acceptFrom, String? description, String? locationCountry, PlatformInt64? locationCityId, bool? allowBorrowing, String? x25519PublicKey, String? website, String? deviceModel, String? deviceFingerprint, String? appVersion, String? relayUrl, String? relayMailboxId, String? relayWriteToken, String? avatarConfig, bool adoptHubVisibility
});




}
/// @nodoc
class __$FrbRegisterParamsCopyWithImpl<$Res>
    implements _$FrbRegisterParamsCopyWith<$Res> {
  __$FrbRegisterParamsCopyWithImpl(this._self, this._then);

  final _FrbRegisterParams _self;
  final $Res Function(_FrbRegisterParams) _then;

/// Create a copy of FrbRegisterParams
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nodeId = null,Object? displayName = null,Object? bookCount = null,Object? isListed = freezed,Object? requiresApproval = freezed,Object? acceptFrom = null,Object? description = freezed,Object? locationCountry = freezed,Object? locationCityId = freezed,Object? allowBorrowing = freezed,Object? x25519PublicKey = freezed,Object? website = freezed,Object? deviceModel = freezed,Object? deviceFingerprint = freezed,Object? appVersion = freezed,Object? relayUrl = freezed,Object? relayMailboxId = freezed,Object? relayWriteToken = freezed,Object? avatarConfig = freezed,Object? adoptHubVisibility = null,}) {
  return _then(_FrbRegisterParams(
nodeId: null == nodeId ? _self.nodeId : nodeId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,bookCount: null == bookCount ? _self.bookCount : bookCount // ignore: cast_nullable_to_non_nullable
as int,isListed: freezed == isListed ? _self.isListed : isListed // ignore: cast_nullable_to_non_nullable
as bool?,requiresApproval: freezed == requiresApproval ? _self.requiresApproval : requiresApproval // ignore: cast_nullable_to_non_nullable
as bool?,acceptFrom: null == acceptFrom ? _self.acceptFrom : acceptFrom // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,locationCountry: freezed == locationCountry ? _self.locationCountry : locationCountry // ignore: cast_nullable_to_non_nullable
as String?,locationCityId: freezed == locationCityId ? _self.locationCityId : locationCityId // ignore: cast_nullable_to_non_nullable
as PlatformInt64?,allowBorrowing: freezed == allowBorrowing ? _self.allowBorrowing : allowBorrowing // ignore: cast_nullable_to_non_nullable
as bool?,x25519PublicKey: freezed == x25519PublicKey ? _self.x25519PublicKey : x25519PublicKey // ignore: cast_nullable_to_non_nullable
as String?,website: freezed == website ? _self.website : website // ignore: cast_nullable_to_non_nullable
as String?,deviceModel: freezed == deviceModel ? _self.deviceModel : deviceModel // ignore: cast_nullable_to_non_nullable
as String?,deviceFingerprint: freezed == deviceFingerprint ? _self.deviceFingerprint : deviceFingerprint // ignore: cast_nullable_to_non_nullable
as String?,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,relayUrl: freezed == relayUrl ? _self.relayUrl : relayUrl // ignore: cast_nullable_to_non_nullable
as String?,relayMailboxId: freezed == relayMailboxId ? _self.relayMailboxId : relayMailboxId // ignore: cast_nullable_to_non_nullable
as String?,relayWriteToken: freezed == relayWriteToken ? _self.relayWriteToken : relayWriteToken // ignore: cast_nullable_to_non_nullable
as String?,avatarConfig: freezed == avatarConfig ? _self.avatarConfig : avatarConfig // ignore: cast_nullable_to_non_nullable
as String?,adoptHubVisibility: null == adoptHubVisibility ? _self.adoptHubVisibility : adoptHubVisibility // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$FrbRelayConfig {

 String get relayUrl; String get mailboxUuid; String get writeToken;
/// Create a copy of FrbRelayConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbRelayConfigCopyWith<FrbRelayConfig> get copyWith => _$FrbRelayConfigCopyWithImpl<FrbRelayConfig>(this as FrbRelayConfig, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbRelayConfig&&(identical(other.relayUrl, relayUrl) || other.relayUrl == relayUrl)&&(identical(other.mailboxUuid, mailboxUuid) || other.mailboxUuid == mailboxUuid)&&(identical(other.writeToken, writeToken) || other.writeToken == writeToken));
}


@override
int get hashCode => Object.hash(runtimeType,relayUrl,mailboxUuid,writeToken);

@override
String toString() {
  return 'FrbRelayConfig(relayUrl: $relayUrl, mailboxUuid: $mailboxUuid, writeToken: $writeToken)';
}


}

/// @nodoc
abstract mixin class $FrbRelayConfigCopyWith<$Res>  {
  factory $FrbRelayConfigCopyWith(FrbRelayConfig value, $Res Function(FrbRelayConfig) _then) = _$FrbRelayConfigCopyWithImpl;
@useResult
$Res call({
 String relayUrl, String mailboxUuid, String writeToken
});




}
/// @nodoc
class _$FrbRelayConfigCopyWithImpl<$Res>
    implements $FrbRelayConfigCopyWith<$Res> {
  _$FrbRelayConfigCopyWithImpl(this._self, this._then);

  final FrbRelayConfig _self;
  final $Res Function(FrbRelayConfig) _then;

/// Create a copy of FrbRelayConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? relayUrl = null,Object? mailboxUuid = null,Object? writeToken = null,}) {
  return _then(_self.copyWith(
relayUrl: null == relayUrl ? _self.relayUrl : relayUrl // ignore: cast_nullable_to_non_nullable
as String,mailboxUuid: null == mailboxUuid ? _self.mailboxUuid : mailboxUuid // ignore: cast_nullable_to_non_nullable
as String,writeToken: null == writeToken ? _self.writeToken : writeToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbRelayConfig].
extension FrbRelayConfigPatterns on FrbRelayConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbRelayConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbRelayConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbRelayConfig value)  $default,){
final _that = this;
switch (_that) {
case _FrbRelayConfig():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbRelayConfig value)?  $default,){
final _that = this;
switch (_that) {
case _FrbRelayConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String relayUrl,  String mailboxUuid,  String writeToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbRelayConfig() when $default != null:
return $default(_that.relayUrl,_that.mailboxUuid,_that.writeToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String relayUrl,  String mailboxUuid,  String writeToken)  $default,) {final _that = this;
switch (_that) {
case _FrbRelayConfig():
return $default(_that.relayUrl,_that.mailboxUuid,_that.writeToken);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String relayUrl,  String mailboxUuid,  String writeToken)?  $default,) {final _that = this;
switch (_that) {
case _FrbRelayConfig() when $default != null:
return $default(_that.relayUrl,_that.mailboxUuid,_that.writeToken);case _:
  return null;

}
}

}

/// @nodoc


class _FrbRelayConfig implements FrbRelayConfig {
  const _FrbRelayConfig({required this.relayUrl, required this.mailboxUuid, required this.writeToken});
  

@override final  String relayUrl;
@override final  String mailboxUuid;
@override final  String writeToken;

/// Create a copy of FrbRelayConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbRelayConfigCopyWith<_FrbRelayConfig> get copyWith => __$FrbRelayConfigCopyWithImpl<_FrbRelayConfig>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbRelayConfig&&(identical(other.relayUrl, relayUrl) || other.relayUrl == relayUrl)&&(identical(other.mailboxUuid, mailboxUuid) || other.mailboxUuid == mailboxUuid)&&(identical(other.writeToken, writeToken) || other.writeToken == writeToken));
}


@override
int get hashCode => Object.hash(runtimeType,relayUrl,mailboxUuid,writeToken);

@override
String toString() {
  return 'FrbRelayConfig(relayUrl: $relayUrl, mailboxUuid: $mailboxUuid, writeToken: $writeToken)';
}


}

/// @nodoc
abstract mixin class _$FrbRelayConfigCopyWith<$Res> implements $FrbRelayConfigCopyWith<$Res> {
  factory _$FrbRelayConfigCopyWith(_FrbRelayConfig value, $Res Function(_FrbRelayConfig) _then) = __$FrbRelayConfigCopyWithImpl;
@override @useResult
$Res call({
 String relayUrl, String mailboxUuid, String writeToken
});




}
/// @nodoc
class __$FrbRelayConfigCopyWithImpl<$Res>
    implements _$FrbRelayConfigCopyWith<$Res> {
  __$FrbRelayConfigCopyWithImpl(this._self, this._then);

  final _FrbRelayConfig _self;
  final $Res Function(_FrbRelayConfig) _then;

/// Create a copy of FrbRelayConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? relayUrl = null,Object? mailboxUuid = null,Object? writeToken = null,}) {
  return _then(_FrbRelayConfig(
relayUrl: null == relayUrl ? _self.relayUrl : relayUrl // ignore: cast_nullable_to_non_nullable
as String,mailboxUuid: null == mailboxUuid ? _self.mailboxUuid : mailboxUuid // ignore: cast_nullable_to_non_nullable
as String,writeToken: null == writeToken ? _self.writeToken : writeToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$FrbRestoreSummary {

 String get mode; bool get identityRestored; bool get sameDevice; String? get restoredLibraryUuid; String get libraryUuidAction; String get prefsJson; String? get rollbackPath; PlatformInt64 get booksAfter; PlatformInt64 get copiesAfter; PlatformInt64 get contactsAfter; PlatformInt64 get coversRestored;
/// Create a copy of FrbRestoreSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbRestoreSummaryCopyWith<FrbRestoreSummary> get copyWith => _$FrbRestoreSummaryCopyWithImpl<FrbRestoreSummary>(this as FrbRestoreSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbRestoreSummary&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.identityRestored, identityRestored) || other.identityRestored == identityRestored)&&(identical(other.sameDevice, sameDevice) || other.sameDevice == sameDevice)&&(identical(other.restoredLibraryUuid, restoredLibraryUuid) || other.restoredLibraryUuid == restoredLibraryUuid)&&(identical(other.libraryUuidAction, libraryUuidAction) || other.libraryUuidAction == libraryUuidAction)&&(identical(other.prefsJson, prefsJson) || other.prefsJson == prefsJson)&&(identical(other.rollbackPath, rollbackPath) || other.rollbackPath == rollbackPath)&&(identical(other.booksAfter, booksAfter) || other.booksAfter == booksAfter)&&(identical(other.copiesAfter, copiesAfter) || other.copiesAfter == copiesAfter)&&(identical(other.contactsAfter, contactsAfter) || other.contactsAfter == contactsAfter)&&(identical(other.coversRestored, coversRestored) || other.coversRestored == coversRestored));
}


@override
int get hashCode => Object.hash(runtimeType,mode,identityRestored,sameDevice,restoredLibraryUuid,libraryUuidAction,prefsJson,rollbackPath,booksAfter,copiesAfter,contactsAfter,coversRestored);

@override
String toString() {
  return 'FrbRestoreSummary(mode: $mode, identityRestored: $identityRestored, sameDevice: $sameDevice, restoredLibraryUuid: $restoredLibraryUuid, libraryUuidAction: $libraryUuidAction, prefsJson: $prefsJson, rollbackPath: $rollbackPath, booksAfter: $booksAfter, copiesAfter: $copiesAfter, contactsAfter: $contactsAfter, coversRestored: $coversRestored)';
}


}

/// @nodoc
abstract mixin class $FrbRestoreSummaryCopyWith<$Res>  {
  factory $FrbRestoreSummaryCopyWith(FrbRestoreSummary value, $Res Function(FrbRestoreSummary) _then) = _$FrbRestoreSummaryCopyWithImpl;
@useResult
$Res call({
 String mode, bool identityRestored, bool sameDevice, String? restoredLibraryUuid, String libraryUuidAction, String prefsJson, String? rollbackPath, PlatformInt64 booksAfter, PlatformInt64 copiesAfter, PlatformInt64 contactsAfter, PlatformInt64 coversRestored
});




}
/// @nodoc
class _$FrbRestoreSummaryCopyWithImpl<$Res>
    implements $FrbRestoreSummaryCopyWith<$Res> {
  _$FrbRestoreSummaryCopyWithImpl(this._self, this._then);

  final FrbRestoreSummary _self;
  final $Res Function(FrbRestoreSummary) _then;

/// Create a copy of FrbRestoreSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? identityRestored = null,Object? sameDevice = null,Object? restoredLibraryUuid = freezed,Object? libraryUuidAction = null,Object? prefsJson = null,Object? rollbackPath = freezed,Object? booksAfter = null,Object? copiesAfter = null,Object? contactsAfter = null,Object? coversRestored = null,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,identityRestored: null == identityRestored ? _self.identityRestored : identityRestored // ignore: cast_nullable_to_non_nullable
as bool,sameDevice: null == sameDevice ? _self.sameDevice : sameDevice // ignore: cast_nullable_to_non_nullable
as bool,restoredLibraryUuid: freezed == restoredLibraryUuid ? _self.restoredLibraryUuid : restoredLibraryUuid // ignore: cast_nullable_to_non_nullable
as String?,libraryUuidAction: null == libraryUuidAction ? _self.libraryUuidAction : libraryUuidAction // ignore: cast_nullable_to_non_nullable
as String,prefsJson: null == prefsJson ? _self.prefsJson : prefsJson // ignore: cast_nullable_to_non_nullable
as String,rollbackPath: freezed == rollbackPath ? _self.rollbackPath : rollbackPath // ignore: cast_nullable_to_non_nullable
as String?,booksAfter: null == booksAfter ? _self.booksAfter : booksAfter // ignore: cast_nullable_to_non_nullable
as PlatformInt64,copiesAfter: null == copiesAfter ? _self.copiesAfter : copiesAfter // ignore: cast_nullable_to_non_nullable
as PlatformInt64,contactsAfter: null == contactsAfter ? _self.contactsAfter : contactsAfter // ignore: cast_nullable_to_non_nullable
as PlatformInt64,coversRestored: null == coversRestored ? _self.coversRestored : coversRestored // ignore: cast_nullable_to_non_nullable
as PlatformInt64,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbRestoreSummary].
extension FrbRestoreSummaryPatterns on FrbRestoreSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbRestoreSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbRestoreSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbRestoreSummary value)  $default,){
final _that = this;
switch (_that) {
case _FrbRestoreSummary():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbRestoreSummary value)?  $default,){
final _that = this;
switch (_that) {
case _FrbRestoreSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mode,  bool identityRestored,  bool sameDevice,  String? restoredLibraryUuid,  String libraryUuidAction,  String prefsJson,  String? rollbackPath,  PlatformInt64 booksAfter,  PlatformInt64 copiesAfter,  PlatformInt64 contactsAfter,  PlatformInt64 coversRestored)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbRestoreSummary() when $default != null:
return $default(_that.mode,_that.identityRestored,_that.sameDevice,_that.restoredLibraryUuid,_that.libraryUuidAction,_that.prefsJson,_that.rollbackPath,_that.booksAfter,_that.copiesAfter,_that.contactsAfter,_that.coversRestored);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mode,  bool identityRestored,  bool sameDevice,  String? restoredLibraryUuid,  String libraryUuidAction,  String prefsJson,  String? rollbackPath,  PlatformInt64 booksAfter,  PlatformInt64 copiesAfter,  PlatformInt64 contactsAfter,  PlatformInt64 coversRestored)  $default,) {final _that = this;
switch (_that) {
case _FrbRestoreSummary():
return $default(_that.mode,_that.identityRestored,_that.sameDevice,_that.restoredLibraryUuid,_that.libraryUuidAction,_that.prefsJson,_that.rollbackPath,_that.booksAfter,_that.copiesAfter,_that.contactsAfter,_that.coversRestored);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mode,  bool identityRestored,  bool sameDevice,  String? restoredLibraryUuid,  String libraryUuidAction,  String prefsJson,  String? rollbackPath,  PlatformInt64 booksAfter,  PlatformInt64 copiesAfter,  PlatformInt64 contactsAfter,  PlatformInt64 coversRestored)?  $default,) {final _that = this;
switch (_that) {
case _FrbRestoreSummary() when $default != null:
return $default(_that.mode,_that.identityRestored,_that.sameDevice,_that.restoredLibraryUuid,_that.libraryUuidAction,_that.prefsJson,_that.rollbackPath,_that.booksAfter,_that.copiesAfter,_that.contactsAfter,_that.coversRestored);case _:
  return null;

}
}

}

/// @nodoc


class _FrbRestoreSummary implements FrbRestoreSummary {
  const _FrbRestoreSummary({required this.mode, required this.identityRestored, required this.sameDevice, this.restoredLibraryUuid, required this.libraryUuidAction, required this.prefsJson, this.rollbackPath, required this.booksAfter, required this.copiesAfter, required this.contactsAfter, required this.coversRestored});
  

@override final  String mode;
@override final  bool identityRestored;
@override final  bool sameDevice;
@override final  String? restoredLibraryUuid;
@override final  String libraryUuidAction;
@override final  String prefsJson;
@override final  String? rollbackPath;
@override final  PlatformInt64 booksAfter;
@override final  PlatformInt64 copiesAfter;
@override final  PlatformInt64 contactsAfter;
@override final  PlatformInt64 coversRestored;

/// Create a copy of FrbRestoreSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbRestoreSummaryCopyWith<_FrbRestoreSummary> get copyWith => __$FrbRestoreSummaryCopyWithImpl<_FrbRestoreSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbRestoreSummary&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.identityRestored, identityRestored) || other.identityRestored == identityRestored)&&(identical(other.sameDevice, sameDevice) || other.sameDevice == sameDevice)&&(identical(other.restoredLibraryUuid, restoredLibraryUuid) || other.restoredLibraryUuid == restoredLibraryUuid)&&(identical(other.libraryUuidAction, libraryUuidAction) || other.libraryUuidAction == libraryUuidAction)&&(identical(other.prefsJson, prefsJson) || other.prefsJson == prefsJson)&&(identical(other.rollbackPath, rollbackPath) || other.rollbackPath == rollbackPath)&&(identical(other.booksAfter, booksAfter) || other.booksAfter == booksAfter)&&(identical(other.copiesAfter, copiesAfter) || other.copiesAfter == copiesAfter)&&(identical(other.contactsAfter, contactsAfter) || other.contactsAfter == contactsAfter)&&(identical(other.coversRestored, coversRestored) || other.coversRestored == coversRestored));
}


@override
int get hashCode => Object.hash(runtimeType,mode,identityRestored,sameDevice,restoredLibraryUuid,libraryUuidAction,prefsJson,rollbackPath,booksAfter,copiesAfter,contactsAfter,coversRestored);

@override
String toString() {
  return 'FrbRestoreSummary(mode: $mode, identityRestored: $identityRestored, sameDevice: $sameDevice, restoredLibraryUuid: $restoredLibraryUuid, libraryUuidAction: $libraryUuidAction, prefsJson: $prefsJson, rollbackPath: $rollbackPath, booksAfter: $booksAfter, copiesAfter: $copiesAfter, contactsAfter: $contactsAfter, coversRestored: $coversRestored)';
}


}

/// @nodoc
abstract mixin class _$FrbRestoreSummaryCopyWith<$Res> implements $FrbRestoreSummaryCopyWith<$Res> {
  factory _$FrbRestoreSummaryCopyWith(_FrbRestoreSummary value, $Res Function(_FrbRestoreSummary) _then) = __$FrbRestoreSummaryCopyWithImpl;
@override @useResult
$Res call({
 String mode, bool identityRestored, bool sameDevice, String? restoredLibraryUuid, String libraryUuidAction, String prefsJson, String? rollbackPath, PlatformInt64 booksAfter, PlatformInt64 copiesAfter, PlatformInt64 contactsAfter, PlatformInt64 coversRestored
});




}
/// @nodoc
class __$FrbRestoreSummaryCopyWithImpl<$Res>
    implements _$FrbRestoreSummaryCopyWith<$Res> {
  __$FrbRestoreSummaryCopyWithImpl(this._self, this._then);

  final _FrbRestoreSummary _self;
  final $Res Function(_FrbRestoreSummary) _then;

/// Create a copy of FrbRestoreSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? identityRestored = null,Object? sameDevice = null,Object? restoredLibraryUuid = freezed,Object? libraryUuidAction = null,Object? prefsJson = null,Object? rollbackPath = freezed,Object? booksAfter = null,Object? copiesAfter = null,Object? contactsAfter = null,Object? coversRestored = null,}) {
  return _then(_FrbRestoreSummary(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,identityRestored: null == identityRestored ? _self.identityRestored : identityRestored // ignore: cast_nullable_to_non_nullable
as bool,sameDevice: null == sameDevice ? _self.sameDevice : sameDevice // ignore: cast_nullable_to_non_nullable
as bool,restoredLibraryUuid: freezed == restoredLibraryUuid ? _self.restoredLibraryUuid : restoredLibraryUuid // ignore: cast_nullable_to_non_nullable
as String?,libraryUuidAction: null == libraryUuidAction ? _self.libraryUuidAction : libraryUuidAction // ignore: cast_nullable_to_non_nullable
as String,prefsJson: null == prefsJson ? _self.prefsJson : prefsJson // ignore: cast_nullable_to_non_nullable
as String,rollbackPath: freezed == rollbackPath ? _self.rollbackPath : rollbackPath // ignore: cast_nullable_to_non_nullable
as String?,booksAfter: null == booksAfter ? _self.booksAfter : booksAfter // ignore: cast_nullable_to_non_nullable
as PlatformInt64,copiesAfter: null == copiesAfter ? _self.copiesAfter : copiesAfter // ignore: cast_nullable_to_non_nullable
as PlatformInt64,contactsAfter: null == contactsAfter ? _self.contactsAfter : contactsAfter // ignore: cast_nullable_to_non_nullable
as PlatformInt64,coversRestored: null == coversRestored ? _self.coversRestored : coversRestored // ignore: cast_nullable_to_non_nullable
as PlatformInt64,
  ));
}


}

/// @nodoc
mixin _$FrbRollbackInfo {

 String get path; String get createdAt; PlatformInt64 get ageSeconds; PlatformInt64 get sizeBytes;
/// Create a copy of FrbRollbackInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbRollbackInfoCopyWith<FrbRollbackInfo> get copyWith => _$FrbRollbackInfoCopyWithImpl<FrbRollbackInfo>(this as FrbRollbackInfo, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbRollbackInfo&&(identical(other.path, path) || other.path == path)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.ageSeconds, ageSeconds) || other.ageSeconds == ageSeconds)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes));
}


@override
int get hashCode => Object.hash(runtimeType,path,createdAt,ageSeconds,sizeBytes);

@override
String toString() {
  return 'FrbRollbackInfo(path: $path, createdAt: $createdAt, ageSeconds: $ageSeconds, sizeBytes: $sizeBytes)';
}


}

/// @nodoc
abstract mixin class $FrbRollbackInfoCopyWith<$Res>  {
  factory $FrbRollbackInfoCopyWith(FrbRollbackInfo value, $Res Function(FrbRollbackInfo) _then) = _$FrbRollbackInfoCopyWithImpl;
@useResult
$Res call({
 String path, String createdAt, PlatformInt64 ageSeconds, PlatformInt64 sizeBytes
});




}
/// @nodoc
class _$FrbRollbackInfoCopyWithImpl<$Res>
    implements $FrbRollbackInfoCopyWith<$Res> {
  _$FrbRollbackInfoCopyWithImpl(this._self, this._then);

  final FrbRollbackInfo _self;
  final $Res Function(FrbRollbackInfo) _then;

/// Create a copy of FrbRollbackInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? createdAt = null,Object? ageSeconds = null,Object? sizeBytes = null,}) {
  return _then(_self.copyWith(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,ageSeconds: null == ageSeconds ? _self.ageSeconds : ageSeconds // ignore: cast_nullable_to_non_nullable
as PlatformInt64,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as PlatformInt64,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbRollbackInfo].
extension FrbRollbackInfoPatterns on FrbRollbackInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbRollbackInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbRollbackInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbRollbackInfo value)  $default,){
final _that = this;
switch (_that) {
case _FrbRollbackInfo():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbRollbackInfo value)?  $default,){
final _that = this;
switch (_that) {
case _FrbRollbackInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String path,  String createdAt,  PlatformInt64 ageSeconds,  PlatformInt64 sizeBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbRollbackInfo() when $default != null:
return $default(_that.path,_that.createdAt,_that.ageSeconds,_that.sizeBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String path,  String createdAt,  PlatformInt64 ageSeconds,  PlatformInt64 sizeBytes)  $default,) {final _that = this;
switch (_that) {
case _FrbRollbackInfo():
return $default(_that.path,_that.createdAt,_that.ageSeconds,_that.sizeBytes);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String path,  String createdAt,  PlatformInt64 ageSeconds,  PlatformInt64 sizeBytes)?  $default,) {final _that = this;
switch (_that) {
case _FrbRollbackInfo() when $default != null:
return $default(_that.path,_that.createdAt,_that.ageSeconds,_that.sizeBytes);case _:
  return null;

}
}

}

/// @nodoc


class _FrbRollbackInfo implements FrbRollbackInfo {
  const _FrbRollbackInfo({required this.path, required this.createdAt, required this.ageSeconds, required this.sizeBytes});
  

@override final  String path;
@override final  String createdAt;
@override final  PlatformInt64 ageSeconds;
@override final  PlatformInt64 sizeBytes;

/// Create a copy of FrbRollbackInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbRollbackInfoCopyWith<_FrbRollbackInfo> get copyWith => __$FrbRollbackInfoCopyWithImpl<_FrbRollbackInfo>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbRollbackInfo&&(identical(other.path, path) || other.path == path)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.ageSeconds, ageSeconds) || other.ageSeconds == ageSeconds)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes));
}


@override
int get hashCode => Object.hash(runtimeType,path,createdAt,ageSeconds,sizeBytes);

@override
String toString() {
  return 'FrbRollbackInfo(path: $path, createdAt: $createdAt, ageSeconds: $ageSeconds, sizeBytes: $sizeBytes)';
}


}

/// @nodoc
abstract mixin class _$FrbRollbackInfoCopyWith<$Res> implements $FrbRollbackInfoCopyWith<$Res> {
  factory _$FrbRollbackInfoCopyWith(_FrbRollbackInfo value, $Res Function(_FrbRollbackInfo) _then) = __$FrbRollbackInfoCopyWithImpl;
@override @useResult
$Res call({
 String path, String createdAt, PlatformInt64 ageSeconds, PlatformInt64 sizeBytes
});




}
/// @nodoc
class __$FrbRollbackInfoCopyWithImpl<$Res>
    implements _$FrbRollbackInfoCopyWith<$Res> {
  __$FrbRollbackInfoCopyWithImpl(this._self, this._then);

  final _FrbRollbackInfo _self;
  final $Res Function(_FrbRollbackInfo) _then;

/// Create a copy of FrbRollbackInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? createdAt = null,Object? ageSeconds = null,Object? sizeBytes = null,}) {
  return _then(_FrbRollbackInfo(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,ageSeconds: null == ageSeconds ? _self.ageSeconds : ageSeconds // ignore: cast_nullable_to_non_nullable
as PlatformInt64,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as PlatformInt64,
  ));
}


}

/// @nodoc
mixin _$FrbSkippedImportRow {

 String get title; String? get author; String get reason;
/// Create a copy of FrbSkippedImportRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbSkippedImportRowCopyWith<FrbSkippedImportRow> get copyWith => _$FrbSkippedImportRowCopyWithImpl<FrbSkippedImportRow>(this as FrbSkippedImportRow, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbSkippedImportRow&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode => Object.hash(runtimeType,title,author,reason);

@override
String toString() {
  return 'FrbSkippedImportRow(title: $title, author: $author, reason: $reason)';
}


}

/// @nodoc
abstract mixin class $FrbSkippedImportRowCopyWith<$Res>  {
  factory $FrbSkippedImportRowCopyWith(FrbSkippedImportRow value, $Res Function(FrbSkippedImportRow) _then) = _$FrbSkippedImportRowCopyWithImpl;
@useResult
$Res call({
 String title, String? author, String reason
});




}
/// @nodoc
class _$FrbSkippedImportRowCopyWithImpl<$Res>
    implements $FrbSkippedImportRowCopyWith<$Res> {
  _$FrbSkippedImportRowCopyWithImpl(this._self, this._then);

  final FrbSkippedImportRow _self;
  final $Res Function(FrbSkippedImportRow) _then;

/// Create a copy of FrbSkippedImportRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? author = freezed,Object? reason = null,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbSkippedImportRow].
extension FrbSkippedImportRowPatterns on FrbSkippedImportRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbSkippedImportRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbSkippedImportRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbSkippedImportRow value)  $default,){
final _that = this;
switch (_that) {
case _FrbSkippedImportRow():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbSkippedImportRow value)?  $default,){
final _that = this;
switch (_that) {
case _FrbSkippedImportRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String? author,  String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbSkippedImportRow() when $default != null:
return $default(_that.title,_that.author,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String? author,  String reason)  $default,) {final _that = this;
switch (_that) {
case _FrbSkippedImportRow():
return $default(_that.title,_that.author,_that.reason);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String? author,  String reason)?  $default,) {final _that = this;
switch (_that) {
case _FrbSkippedImportRow() when $default != null:
return $default(_that.title,_that.author,_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _FrbSkippedImportRow implements FrbSkippedImportRow {
  const _FrbSkippedImportRow({required this.title, this.author, required this.reason});
  

@override final  String title;
@override final  String? author;
@override final  String reason;

/// Create a copy of FrbSkippedImportRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbSkippedImportRowCopyWith<_FrbSkippedImportRow> get copyWith => __$FrbSkippedImportRowCopyWithImpl<_FrbSkippedImportRow>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbSkippedImportRow&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode => Object.hash(runtimeType,title,author,reason);

@override
String toString() {
  return 'FrbSkippedImportRow(title: $title, author: $author, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$FrbSkippedImportRowCopyWith<$Res> implements $FrbSkippedImportRowCopyWith<$Res> {
  factory _$FrbSkippedImportRowCopyWith(_FrbSkippedImportRow value, $Res Function(_FrbSkippedImportRow) _then) = __$FrbSkippedImportRowCopyWithImpl;
@override @useResult
$Res call({
 String title, String? author, String reason
});




}
/// @nodoc
class __$FrbSkippedImportRowCopyWithImpl<$Res>
    implements _$FrbSkippedImportRowCopyWith<$Res> {
  __$FrbSkippedImportRowCopyWithImpl(this._self, this._then);

  final _FrbSkippedImportRow _self;
  final $Res Function(_FrbSkippedImportRow) _then;

/// Create a copy of FrbSkippedImportRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? author = freezed,Object? reason = null,}) {
  return _then(_FrbSkippedImportRow(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$FrbTag {

 String get id; String get name; String? get parentId; PlatformInt64 get count; PlatformInt64 get totalCount; List<String> get coverPaths; PlatformInt64 get subtreeCount; PlatformInt64 get subtreeTotalCount;
/// Create a copy of FrbTag
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FrbTagCopyWith<FrbTag> get copyWith => _$FrbTagCopyWithImpl<FrbTag>(this as FrbTag, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FrbTag&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.count, count) || other.count == count)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&const DeepCollectionEquality().equals(other.coverPaths, coverPaths)&&(identical(other.subtreeCount, subtreeCount) || other.subtreeCount == subtreeCount)&&(identical(other.subtreeTotalCount, subtreeTotalCount) || other.subtreeTotalCount == subtreeTotalCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,parentId,count,totalCount,const DeepCollectionEquality().hash(coverPaths),subtreeCount,subtreeTotalCount);

@override
String toString() {
  return 'FrbTag(id: $id, name: $name, parentId: $parentId, count: $count, totalCount: $totalCount, coverPaths: $coverPaths, subtreeCount: $subtreeCount, subtreeTotalCount: $subtreeTotalCount)';
}


}

/// @nodoc
abstract mixin class $FrbTagCopyWith<$Res>  {
  factory $FrbTagCopyWith(FrbTag value, $Res Function(FrbTag) _then) = _$FrbTagCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? parentId, PlatformInt64 count, PlatformInt64 totalCount, List<String> coverPaths, PlatformInt64 subtreeCount, PlatformInt64 subtreeTotalCount
});




}
/// @nodoc
class _$FrbTagCopyWithImpl<$Res>
    implements $FrbTagCopyWith<$Res> {
  _$FrbTagCopyWithImpl(this._self, this._then);

  final FrbTag _self;
  final $Res Function(FrbTag) _then;

/// Create a copy of FrbTag
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? parentId = freezed,Object? count = null,Object? totalCount = null,Object? coverPaths = null,Object? subtreeCount = null,Object? subtreeTotalCount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as PlatformInt64,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,coverPaths: null == coverPaths ? _self.coverPaths : coverPaths // ignore: cast_nullable_to_non_nullable
as List<String>,subtreeCount: null == subtreeCount ? _self.subtreeCount : subtreeCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,subtreeTotalCount: null == subtreeTotalCount ? _self.subtreeTotalCount : subtreeTotalCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,
  ));
}

}


/// Adds pattern-matching-related methods to [FrbTag].
extension FrbTagPatterns on FrbTag {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FrbTag value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FrbTag() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FrbTag value)  $default,){
final _that = this;
switch (_that) {
case _FrbTag():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FrbTag value)?  $default,){
final _that = this;
switch (_that) {
case _FrbTag() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? parentId,  PlatformInt64 count,  PlatformInt64 totalCount,  List<String> coverPaths,  PlatformInt64 subtreeCount,  PlatformInt64 subtreeTotalCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FrbTag() when $default != null:
return $default(_that.id,_that.name,_that.parentId,_that.count,_that.totalCount,_that.coverPaths,_that.subtreeCount,_that.subtreeTotalCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? parentId,  PlatformInt64 count,  PlatformInt64 totalCount,  List<String> coverPaths,  PlatformInt64 subtreeCount,  PlatformInt64 subtreeTotalCount)  $default,) {final _that = this;
switch (_that) {
case _FrbTag():
return $default(_that.id,_that.name,_that.parentId,_that.count,_that.totalCount,_that.coverPaths,_that.subtreeCount,_that.subtreeTotalCount);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? parentId,  PlatformInt64 count,  PlatformInt64 totalCount,  List<String> coverPaths,  PlatformInt64 subtreeCount,  PlatformInt64 subtreeTotalCount)?  $default,) {final _that = this;
switch (_that) {
case _FrbTag() when $default != null:
return $default(_that.id,_that.name,_that.parentId,_that.count,_that.totalCount,_that.coverPaths,_that.subtreeCount,_that.subtreeTotalCount);case _:
  return null;

}
}

}

/// @nodoc


class _FrbTag implements FrbTag {
  const _FrbTag({required this.id, required this.name, this.parentId, required this.count, required this.totalCount, required final  List<String> coverPaths, required this.subtreeCount, required this.subtreeTotalCount}): _coverPaths = coverPaths;
  

@override final  String id;
@override final  String name;
@override final  String? parentId;
@override final  PlatformInt64 count;
@override final  PlatformInt64 totalCount;
 final  List<String> _coverPaths;
@override List<String> get coverPaths {
  if (_coverPaths is EqualUnmodifiableListView) return _coverPaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_coverPaths);
}

@override final  PlatformInt64 subtreeCount;
@override final  PlatformInt64 subtreeTotalCount;

/// Create a copy of FrbTag
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FrbTagCopyWith<_FrbTag> get copyWith => __$FrbTagCopyWithImpl<_FrbTag>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FrbTag&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.count, count) || other.count == count)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&const DeepCollectionEquality().equals(other._coverPaths, _coverPaths)&&(identical(other.subtreeCount, subtreeCount) || other.subtreeCount == subtreeCount)&&(identical(other.subtreeTotalCount, subtreeTotalCount) || other.subtreeTotalCount == subtreeTotalCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,parentId,count,totalCount,const DeepCollectionEquality().hash(_coverPaths),subtreeCount,subtreeTotalCount);

@override
String toString() {
  return 'FrbTag(id: $id, name: $name, parentId: $parentId, count: $count, totalCount: $totalCount, coverPaths: $coverPaths, subtreeCount: $subtreeCount, subtreeTotalCount: $subtreeTotalCount)';
}


}

/// @nodoc
abstract mixin class _$FrbTagCopyWith<$Res> implements $FrbTagCopyWith<$Res> {
  factory _$FrbTagCopyWith(_FrbTag value, $Res Function(_FrbTag) _then) = __$FrbTagCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? parentId, PlatformInt64 count, PlatformInt64 totalCount, List<String> coverPaths, PlatformInt64 subtreeCount, PlatformInt64 subtreeTotalCount
});




}
/// @nodoc
class __$FrbTagCopyWithImpl<$Res>
    implements _$FrbTagCopyWith<$Res> {
  __$FrbTagCopyWithImpl(this._self, this._then);

  final _FrbTag _self;
  final $Res Function(_FrbTag) _then;

/// Create a copy of FrbTag
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? parentId = freezed,Object? count = null,Object? totalCount = null,Object? coverPaths = null,Object? subtreeCount = null,Object? subtreeTotalCount = null,}) {
  return _then(_FrbTag(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as PlatformInt64,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,coverPaths: null == coverPaths ? _self._coverPaths : coverPaths // ignore: cast_nullable_to_non_nullable
as List<String>,subtreeCount: null == subtreeCount ? _self.subtreeCount : subtreeCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,subtreeTotalCount: null == subtreeTotalCount ? _self.subtreeTotalCount : subtreeTotalCount // ignore: cast_nullable_to_non_nullable
as PlatformInt64,
  ));
}


}

// dart format on
