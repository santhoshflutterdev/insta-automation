import 'dart:convert';
import 'dart:io';

/// Validates the AquaPure AI Automation project files, n8n workflow schemas,
/// product CSV integrity, duplicate-prevention & cycle-restart logic, and
/// optionally tests zero-cost AI image generation via Pollinations.ai.
Future<void> main(List<String> args) async {
  final rootDir = Directory('/Users/santhosh/automation_task/aquapure_ai_automation');
  if (!rootDir.existsSync()) {
    stderr.writeln('ERROR: Project directory not found at ${rootDir.path}');
    exit(1);
  }

  var failures = 0;

  void pass(String msg) => stdout.writeln('[PASS] $msg');
  void fail(String msg) {
    stderr.writeln('[FAIL] $msg');
    failures++;
  }

  stdout.writeln('=== AquaPure AI Automation Validation Suite ===\n');

  // 1. Validate products.csv
  final productsFile = File('${rootDir.path}/data/products.csv');
  final productsLines = productsFile.readAsLinesSync();
  final expectedProductHeaders = [
    'Product ID',
    'Product Name',
    'Category',
    'Brand',
    'Price',
    'Description',
    'Features',
    'Image Prompt',
    'Active Status',
    'Last Posted Date',
    'Posting Count',
    'Instagram Media ID',
    'Instagram Post URL',
    'Generated Image URL',
    'Generated Caption',
    'Posting Status',
  ];

  final headerCols = _parseCsvLine(productsLines.first);
  if (_listEquals(headerCols, expectedProductHeaders)) {
    pass('products.csv has all 16 required Google Sheets columns');
  } else {
    fail('products.csv headers mismatch: $headerCols');
  }

  final productRows = <Map<String, String>>[];
  final categories = <String>{};
  for (var i = 1; i < productsLines.length; i++) {
    if (productsLines[i].trim().isEmpty) continue;
    final cols = _parseCsvLine(productsLines[i]);
    if (cols.length != 16) {
      fail('Row ${i + 1} has ${cols.length} columns instead of 16');
      continue;
    }
    final row = <String, String>{};
    for (var c = 0; c < 16; c++) {
      row[headerCols[c]] = cols[c];
    }
    productRows.add(row);
    categories.add(row['Category']!);
  }

  if (productRows.length == 60) {
    pass('products.csv contains exactly 60 products');
  } else {
    fail('Expected 60 products, found ${productRows.length}');
  }

  if (categories.length == 10) {
    pass('products.csv covers all 10 water purifier categories');
  } else {
    fail('Expected 10 categories, found ${categories.length}: $categories');
  }

  // 2. Validate posting_history_template.csv
  final historyFile = File('${rootDir.path}/data/posting_history_template.csv');
  final historyCols = _parseCsvLine(historyFile.readAsLinesSync().first);
  if (historyCols.length == 13 &&
      historyCols.contains('Execution ID') &&
      historyCols.contains('Execution Status')) {
    pass('posting_history_template.csv has all 13 required columns');
  } else {
    fail('posting_history_template.csv header invalid: $historyCols');
  }

  // 3. Validate JSON files (3 n8n workflows + ComfyUI + credentials)
  final jsonFiles = [
    'workflows/instagram_daily_automation.json',
    'workflows/error_handler.json',
    'workflows/whatsapp_status_automation.json',
    'comfyui/product_image_workflow.json',
    'config/credentials.example.json',
  ];

  for (final relPath in jsonFiles) {
    final file = File('${rootDir.path}/$relPath');
    if (!file.existsSync()) {
      fail('Missing file: $relPath');
      continue;
    }
    try {
      final decoded = jsonDecode(file.readAsStringSync());
      if (relPath.startsWith('workflows/')) {
        _validateN8nWorkflow(relPath, decoded as Map<String, dynamic>, pass, fail);
      } else {
        pass('$relPath is valid JSON');
      }
    } catch (e) {
      fail('$relPath JSON parse error: $e');
    }
  }

  // 4. Simulate Product Selection, Duplicate Prevention & Cycle Restart
  final selectedDay1 = _selectProduct(productRows, [], '2026-12-16');
  if (selectedDay1 != null && selectedDay1['Product ID'] == 'AQ001') {
    pass('Product selection picks AQ001 on initial run');
  } else {
    fail('Expected AQ001 on initial run, got ${selectedDay1?['Product ID']}');
  }

  final duplicateCheck = _selectProduct(
    productRows,
    [
      {'Posting Date': '2026-12-16', 'Execution Status': 'Published'},
    ],
    '2026-12-16',
  );
  if (duplicateCheck == null) {
    pass('Duplicate prevention blocks second post on same calendar day');
  } else {
    fail('Duplicate prevention failed: allowed ${duplicateCheck['Product ID']}');
  }

  // Simulate all 60 products posted once -> cycle restart should pick AQ001 again
  final cycledRows = productRows.map((r) {
    final copy = Map<String, String>.from(r);
    copy['Posting Count'] = '1';
    copy['Last Posted Date'] = '2026-11-01';
    return copy;
  }).toList();
  final restarted = _selectProduct(cycledRows, [], '2026-12-17');
  if (restarted != null && restarted['Product ID'] == 'AQ001') {
    pass('Cycle restart correctly restarts from AQ001 after all 60 products');
  } else {
    fail('Cycle restart failed: got ${restarted?['Product ID']}');
  }

  // 5. Optional Live AI Image Generation Test (Pollinations.ai with POLLINATIONS_API_KEY)
  if (args.contains('--live-image-test')) {
    final apiKey = Platform.environment['POLLINATIONS_API_KEY'] ?? '';
    if (apiKey.isEmpty) {
      stdout.writeln('\n[SKIP] Live image test skipped (set POLLINATIONS_API_KEY to test Pollinations.ai live).');
    } else {
      stdout.writeln('\nRunning live AI image generation test (Pollinations.ai)...');
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 25);
      try {
        final prompt = Uri.encodeComponent(
          productRows.first['Image Prompt'] ?? 'AquaPure RO water purifier studio product photo',
        );
        final uri = Uri.parse(
          'https://gen.pollinations.ai/image/$prompt?width=1080&height=1080&nologo=true&model=flux',
        );
        final req = await client.getUrl(uri);
        req.headers.set('Authorization', 'Bearer $apiKey');
        final res = await req.close().timeout(const Duration(seconds: 45));
        final bytes = await res.fold<List<int>>(<int>[], (a, b) => a..addAll(b));
        final contentType = res.headers.contentType?.mimeType ?? '';
        if (res.statusCode == 200 && contentType.startsWith('image/') && bytes.length > 5000) {
          pass('Pollinations.ai generated valid $contentType (${bytes.length} bytes)');
        } else {
          fail('Pollinations.ai returned status ${res.statusCode}, type=$contentType, size=${bytes.length}');
        }
      } catch (e) {
        fail('Pollinations.ai live test error: $e');
      } finally {
        client.close();
      }
    }
  }

  stdout.writeln('\n=== Summary: $failures failure(s) ===');
  exit(failures == 0 ? 0 : 1);
}

void _validateN8nWorkflow(
  String name,
  Map<String, dynamic> wf,
  void Function(String) pass,
  void Function(String) fail,
) {
  final nodes = (wf['nodes'] as List<dynamic>?) ?? [];
  final connections = (wf['connections'] as Map<String, dynamic>?) ?? {};
  final nodeNames = nodes.map((n) => (n as Map<String, dynamic>)['name'] as String).toSet();

  if (nodes.isEmpty) {
    fail('$name has 0 nodes');
    return;
  }

  for (final entry in connections.entries) {
    if (!nodeNames.contains(entry.key)) {
      fail('$name connection references missing source node: ${entry.key}');
      return;
    }
    final mainList = (entry.value as Map<String, dynamic>)['main'] as List<dynamic>? ?? [];
    for (final branch in mainList) {
      for (final target in (branch as List<dynamic>)) {
        final targetName = (target as Map<String, dynamic>)['node'] as String;
        if (!nodeNames.contains(targetName)) {
          fail('$name connection references missing target node: $targetName');
          return;
        }
      }
    }
  }

  final tz = (wf['settings'] as Map<String, dynamic>?)?['timezone'];
  if (tz != 'Asia/Kolkata') {
    fail('$name timezone is $tz (expected Asia/Kolkata)');
    return;
  }

  pass('$name valid (${nodes.length} nodes, all connections verified, TZ=Asia/Kolkata)');
}

Map<String, String>? _selectProduct(
  List<Map<String, String>> products,
  List<Map<String, String>> history,
  String today,
) {
  final alreadyPosted = history.any((h) {
    return h['Posting Date'] == today &&
        (h['Execution Status'] == 'Published' || h['Execution Status'] == 'Dry-Run Published');
  });
  if (alreadyPosted) return null;

  final active = products
      .where((p) => (p['Active Status'] ?? '').toUpperCase() == 'TRUE')
      .toList();
  if (active.isEmpty) return null;

  active.sort((a, b) {
    final cA = int.tryParse(a['Posting Count'] ?? '0') ?? 0;
    final cB = int.tryParse(b['Posting Count'] ?? '0') ?? 0;
    if (cA != cB) return cA.compareTo(cB);
    final dA = a['Last Posted Date'] ?? '1970-01-01';
    final dB = b['Last Posted Date'] ?? '1970-01-01';
    if (dA != dB) return dA.compareTo(dB);
    return (a['Product ID'] ?? '').compareTo(b['Product ID'] ?? '');
  });

  return active.first;
}

List<String> _parseCsvLine(String line) {
  final result = <String>[];
  final buffer = StringBuffer();
  var inQuotes = false;

  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (ch == '"') {
      if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
        buffer.write('"');
        i++;
      } else {
        inQuotes = !inQuotes;
      }
    } else if (ch == ',' && !inQuotes) {
      result.add(buffer.toString());
      buffer.clear();
    } else {
      buffer.write(ch);
    }
  }
  result.add(buffer.toString());
  return result;
}

bool _listEquals(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
