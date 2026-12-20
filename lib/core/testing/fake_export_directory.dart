import 'dart:io';

import 'package:injectable/injectable.dart';

import '../../features/finance/data/export_transactions_service.dart';

/// In-memory-safe temp directory for [ExportTransactionsService] under
/// [Environment.test], avoiding `path_provider` platform channels.
@LazySingleton(as: ExportDirectory, env: [Environment.test])
class FakeExportDirectory implements ExportDirectory {
  Directory? _dir;

  @override
  Future<Directory> dir() async {
    return _dir ??= await Directory.systemTemp.createTemp('oboje_exports_');
  }
}
