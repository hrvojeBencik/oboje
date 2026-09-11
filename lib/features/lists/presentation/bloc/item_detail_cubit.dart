import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../attachments/domain/entities/attachment.dart';
import '../../../attachments/domain/repositories/attachments_repository.dart';
import '../../data/combine_latest.dart';
import '../../domain/entities/list_item.dart';
import '../../domain/usecases/mark_purchased_use_case.dart';
import '../../domain/usecases/update_item_use_case.dart';
import '../../domain/usecases/watch_item_use_case.dart';
import 'item_detail_state.dart';

/// Drives `ItemDetailSheet`: the live item + attachments streams, the
/// debounced text/description/url saves, due date/cost/assignee edits,
/// purchase toggling and photo add/remove. `itemId` is a `@factoryParam`,
/// so this is resolved with `getIt<ItemDetailCubit>(param1: itemId)`.
@injectable
class ItemDetailCubit extends Cubit<ItemDetailState> {
  ItemDetailCubit(
    @factoryParam this.itemId,
    this._watchItem,
    this._updateItem,
    this._markPurchased,
    this._attachments,
    this._db,
    this._current,
  ) : super(const ItemDetailState.loading());

  final String itemId;
  final WatchItemUseCase _watchItem;
  final UpdateItemUseCase _updateItem;
  final MarkPurchasedUseCase _markPurchased;
  final AttachmentsRepository _attachments;
  final AppDatabase _db;
  final CurrentPartnership _current;

  /// Delay before a debounced text/description/url save is actually sent
  /// to the repository; the last value wins. Mutable (rather than
  /// constructor-injected) so tests can shrink it, matching
  /// `ListDetailCubit.undoDelay`. Reset it in `tearDown`.
  static Duration saveDelay = const Duration(milliseconds: 500);

  StreamSubscription<({ListItem? item, List<Attachment> attachments})>?
  _subscription;
  final StreamController<ItemDetailEffect> _effects =
      StreamController<ItemDetailEffect>.broadcast();
  Timer? _textTimer;
  Timer? _descriptionTimer;
  Timer? _urlTimer;
  String? _pendingText;
  String? _pendingDescription;
  String? _pendingUrl;
  ListItem? _lastItem;
  List<Attachment> _lastAttachments = const <Attachment>[];
  String? _partnerName;
  String? _myName;

  /// Fires once per [ItemDetailEffect], e.g. to show a SnackBar.
  Stream<ItemDetailEffect> get effects => _effects.stream;

  /// Subscribes to the live item + attachments streams and kicks off a
  /// one-shot load of both display names. Safe to call again; the
  /// previous subscription is cancelled first.
  void start() {
    unawaited(_subscription?.cancel());
    _subscription =
        combineLatest(
          _watchItem(itemId),
          _attachments.watchForItem(itemId),
          (ListItem? item, List<Attachment> attachments) =>
              (item: item, attachments: attachments),
        ).listen(
          (({ListItem? item, List<Attachment> attachments}) data) {
            _lastItem = data.item;
            _lastAttachments = data.attachments;
            emit(_buildState());
          },
          onError: (Object _, StackTrace _) =>
              emit(const ItemDetailState.missing()),
        );
    unawaited(_loadNames());
  }

  void saveText(String value) {
    _pendingText = value;
    _textTimer?.cancel();
    _textTimer = Timer(saveDelay, () => unawaited(_flushText()));
  }

  void saveDescription(String value) {
    _pendingDescription = value;
    _descriptionTimer?.cancel();
    _descriptionTimer = Timer(saveDelay, () => unawaited(_flushDescription()));
  }

  void saveUrl(String value) {
    _pendingUrl = value;
    _urlTimer?.cancel();
    _urlTimer = Timer(saveDelay, () => unawaited(_flushUrl()));
  }

  Future<void> setDueDate(DateTime? date) => date == null
      ? _updateItem(itemId, clearDueDate: true)
      : _updateItem(itemId, dueDate: date);

  Future<void> setCost(int? cost) => cost == null
      ? _updateItem(itemId, clearEstimatedCost: true)
      : _updateItem(itemId, estimatedCost: cost);

  Future<void> setAssignee(String? userId) => userId == null
      ? _updateItem(itemId, clearAssignee: true)
      : _updateItem(itemId, assignedTo: userId);

  /// Flips `isPurchased` and, when the item is being marked purchased
  /// (not undone) and has a non-null estimated cost, emits
  /// [ItemDetailEffect.purchasedWithCost].
  Future<void> togglePurchased() async {
    final ListItem? item = _lastItem;
    if (item == null) return;
    final bool purchased = !item.isPurchased;
    await _markPurchased(itemId, purchased: purchased);
    if (purchased && item.estimatedCost != null) {
      _effects.add(ItemDetailEffect.purchasedWithCost);
    }
  }

  Future<void> addPhoto({required bool fromCamera}) async {
    await _attachments.addFromPicker(itemId, fromCamera: fromCamera);
  }

  Future<void> removePhoto(String id) => _attachments.remove(id);

  Future<File?> fileFor(Attachment attachment) =>
      _attachments.fileFor(attachment);

  Future<void> _loadNames() async {
    final String? myId = _current.userId;
    final String? partnerId = _current.partnerId;
    final ProfileRow? mine = myId == null
        ? null
        : await _db.partnershipDao.getProfile(myId);
    final ProfileRow? partner = partnerId == null
        ? null
        : await _db.partnershipDao.getProfile(partnerId);
    _myName = mine?.displayName;
    _partnerName = partner?.displayName;
    if (!isClosed && state is ItemDetailLoaded) emit(_buildState());
  }

  ItemDetailState _buildState() {
    final ListItem? item = _lastItem;
    if (item == null) return const ItemDetailState.missing();
    return ItemDetailState.loaded(
      item,
      _lastAttachments,
      partnerName: _partnerName,
      myName: _myName,
    );
  }

  Future<void> _flushText() async {
    _textTimer?.cancel();
    _textTimer = null;
    final String? text = _pendingText;
    _pendingText = null;
    if (text == null) return;
    await _updateItem(itemId, text: text);
  }

  Future<void> _flushDescription() async {
    _descriptionTimer?.cancel();
    _descriptionTimer = null;
    final String? description = _pendingDescription;
    _pendingDescription = null;
    if (description == null) return;
    await _updateItem(itemId, description: description);
  }

  Future<void> _flushUrl() async {
    _urlTimer?.cancel();
    _urlTimer = null;
    final String? url = _pendingUrl;
    _pendingUrl = null;
    if (url == null) return;
    await _updateItem(itemId, url: url);
  }

  @override
  Future<void> close() async {
    await _flushText();
    await _flushDescription();
    await _flushUrl();
    await _subscription?.cancel();
    await _effects.close();
    return super.close();
  }
}
