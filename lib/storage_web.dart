// Web build (used only for previewing the UI): keep everything in memory.
String? _memory;

Future<String?> readData() async => _memory;

Future<void> writeData(String data) async {
  _memory = data;
}

Future<String?> saveExportFile(String name, String content) async => null;
