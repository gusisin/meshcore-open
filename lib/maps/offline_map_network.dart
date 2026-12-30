/// Records map requests and rejects any host outside the offline allow-list.
class OfflineMapNetwork {
  OfflineMapNetwork._();

  static final List<Uri> requested = [];
  static Set<String> allowedHosts = {};
  static bool enforce = false;

  static void begin({required Set<String> hosts}) {
    requested.clear();
    allowedHosts = {...hosts};
    enforce = true;
  }

  static void end() {
    enforce = false;
    allowedHosts = {};
  }

  /// Returns false when [url] must not be requested.
  static bool allow(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    requested.add(uri);
    if (!enforce) return true;
    if (uri.host.isEmpty) return true;
    return allowedHosts.contains(uri.host);
  }

  static List<Uri> foreignRequests() {
    return [
      for (final uri in requested)
        if (uri.host.isNotEmpty && !allowedHosts.contains(uri.host)) uri,
    ];
  }
}
