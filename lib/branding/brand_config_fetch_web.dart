import 'dart:convert';

import 'package:http/http.dart' as http;

/// Reads a same-origin brand file. Missing files leave the stock look alone.
Future<Map<String, dynamic>?> fetchBrandJson() async {
  for (final name in const ['brand.json', 'config.json']) {
    try {
      final response = await http.get(Uri.base.resolve(name));
      if (response.statusCode != 200) continue;
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // A missing or blocked file is not an error: the stock theme stays.
    }
  }
  return null;
}
