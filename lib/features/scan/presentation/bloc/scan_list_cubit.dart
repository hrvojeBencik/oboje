import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/session/last_used_list.dart';
import '../../../lists/domain/usecases/add_item_use_case.dart';
import '../../domain/list_recognition.dart';
import '../../domain/list_text_parser.dart';
import '../../domain/list_word_fixer.dart';
import '../../domain/recognized_line.dart';
import '../../domain/text_recognizer.dart';
import 'scan_list_state.dart';

/// Deletes a temporary scan photo file best-effort; list photos are never
/// uploaded or stored.
Future<void> deleteTempScanPhoto(String path) async {
  try {
    final File file = File(path);
    if (await file.exists()) await file.delete();
  } catch (_) {
    // Best-effort cleanup of the temporary image file.
  }
}

/// Drives `ScanListReviewSheet`: runs on-device text recognition on a picked
/// photo of a paper list, deletes the temporary image immediately after, lets
/// the user edit or untick detected items, and adds the checked ones in order
/// through [AddItemUseCase].
@injectable
class ScanListCubit extends Cubit<ScanListState> {
  ScanListCubit(
    @factoryParam this.listId,
    @factoryParam this.listName,
    this._recognizer,
    this._addItem,
    this._lastUsedList,
  ) : super(const ScanListState.reading());

  final String listId;
  final String? listName;
  final TextRecognizer _recognizer;
  final AddItemUseCase _addItem;
  final LastUsedList _lastUsedList;

  bool _scanning = false;
  List<String> _scannedItems = const <String>[];
  int _scanSerial = 0;

  /// Changes with every photo read, so the review sheet can ask for a new
  /// rating after a retry.
  int get scanSerial => _scanSerial;

  /// How many items the last photo gave (before any edits).
  int get scannedCount => _scannedItems.length;

  /// Buckets an item count into a coarse non-personal label for analytics.
  static String itemCountBucket(int count) {
    if (count <= 1) return '1';
    if (count <= 5) return '2-5';
    if (count <= 15) return '6-15';
    return '16+';
  }

  /// Reads [picked] on the device in the handwriting mode, keeps the best
  /// reading of each line ([ListRecognition]), parses items with
  /// [ListTextParser], repairs misread grocery words ([ListWordFixer]), and
  /// always deletes the temporary file afterwards (even if recognition fails
  /// or this cubit is closed mid-scan). Ignores concurrent calls while a scan
  /// is already running.
  Future<void> scanFile(XFile picked, {bool fromCamera = false}) async {
    if (_scanning || isClosed) {
      await deleteTempScanPhoto(picked.path);
      return;
    }
    _scanning = true;
    try {
      if (!isClosed) emit(const ScanListState.reading());
      Analytics.track(
        AnalyticsEvent.scanStarted,
        props: <String, Object?>{
          'kind': 'list',
          'source': fromCamera ? 'camera' : 'gallery',
        },
      );
      List<String> parsed = const <String>[];
      bool failed = false;
      try {
        final List<RecognizedLine> lines = ListRecognition.resolve(
          await _recognizer.recognizeList(picked.path),
        );
        parsed = <String>[
          for (final String item in ListTextParser.parse(
            lines,
            listName: listName,
          ))
            ListWordFixer.fix(item),
        ];
      } catch (_) {
        failed = true;
        parsed = const <String>[];
      } finally {
        await deleteTempScanPhoto(picked.path);
      }
      Analytics.track(
        AnalyticsEvent.scanFinished,
        props: <String, Object?>{
          'kind': 'list',
          'outcome': failed ? 'failed' : (parsed.isEmpty ? 'none' : 'found'),
          if (!failed && parsed.isNotEmpty)
            'items': itemCountBucket(parsed.length),
        },
      );
      if (isClosed) return;
      _scanSerial++;
      _scannedItems = List<String>.unmodifiable(parsed);
      if (parsed.isEmpty) {
        emit(const ScanListState.empty());
        return;
      }
      emit(
        ScanListState.review(
          items: <ScannedListItem>[
            for (int i = 0; i < parsed.length; i++)
              ScannedListItem(id: i, text: parsed[i]),
          ],
        ),
      );
    } finally {
      _scanning = false;
    }
  }

  /// Toggles whether item [id] will be added.
  void toggleItem(int id) {
    final ScanListState current = state;
    if (current is! ScanListReview || current.adding) return;
    emit(
      current.copyWith(
        items: <ScannedListItem>[
          for (final ScannedListItem item in current.items)
            if (item.id == id)
              item.copyWith(selected: !item.selected)
            else
              item,
        ],
      ),
    );
  }

  /// Updates the text of item [id].
  void editItem(int id, String text) {
    final ScanListState current = state;
    if (current is! ScanListReview || current.adding) return;
    emit(
      current.copyWith(
        items: <ScannedListItem>[
          for (final ScannedListItem item in current.items)
            if (item.id == id) item.copyWith(text: text) else item,
        ],
      ),
    );
  }

  /// Clears a surfaced add failure once the UI has shown it.
  void clearError() {
    final ScanListState current = state;
    if (current is! ScanListReview || !current.addFailed) return;
    emit(current.copyWith(addFailed: false));
  }

  /// Adds every checked non-empty item to [listId], in order, via
  /// [AddItemUseCase] so sync, suggestions and partner notifications all work.
  Future<void> addSelected() async {
    final ScanListState current = state;
    if (current is! ScanListReview || current.adding) return;
    final List<String> texts = current.selectedTexts;
    if (texts.isEmpty) return;

    emit(current.copyWith(adding: true, addFailed: false));
    try {
      for (final String text in texts) {
        await _addItem(listId, text);
      }
      _lastUsedList.set(listId);
      Analytics.track(
        AnalyticsEvent.scanApplied,
        props: <String, Object?>{
          'kind': 'list',
          'items': itemCountBucket(texts.length),
          'edited': _wereItemsEdited(texts),
        },
      );
      if (!isClosed) emit(ScanListState.added(count: texts.length));
    } catch (_) {
      if (!isClosed) emit(current.copyWith(adding: false, addFailed: true));
    }
  }

  bool _wereItemsEdited(List<String> texts) {
    if (texts.length != _scannedItems.length) return true;
    for (int i = 0; i < texts.length; i++) {
      if (texts[i] != _scannedItems[i]) return true;
    }
    return false;
  }
}
