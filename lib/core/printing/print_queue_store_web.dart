import 'print_queue.dart';

/// A browser tab has no printer to retry on, so nothing is kept there.
class FilePrintQueueStore extends PrintQueueStore {
  const FilePrintQueueStore(this.path);

  final String path;

  @override
  Future<List<Map<String, dynamic>>> load() async => const [];

  @override
  Future<void> save(List<Map<String, dynamic>> jobs) async {}
}
