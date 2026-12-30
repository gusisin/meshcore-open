/// Browser-console BLE breadcrumbs. Uses [print] so a release web build still
/// shows them; [debugPrint] is silenced in release.
void bleLog(String step, [String detail = '']) {
  // Release web silences debugPrint; the browser console still needs these.
  if (detail.isEmpty) {
    // ignore: avoid_print
    print('[BLE] $step');
  } else {
    // ignore: avoid_print
    print('[BLE] $step: $detail');
  }
}
