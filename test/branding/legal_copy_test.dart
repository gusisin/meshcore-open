import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/branding/brand_config.dart';
import 'package:meshcore_open/branding/brand_presets.dart';
import 'package:meshcore_open/branding/legal_copy.dart';

void main() {
  test('legal lines match the Preptorum wording', () {
    expect(
      LegalCopy.trademark,
      'The Preptorum name and logos are not licensed under the MIT licence.',
    );
    expect(
      LegalCopy.basedOn,
      'based on MeshCore Open; not an official MeshCore release',
    );
    expect(
      LegalCopy.safety,
      "Mesh Client sends messages over your own radio. Delivery isn't guaranteed and it doesn't replace 999. Keep your radio on UK licence-exempt settings (868 MHz, within its power and duty-cycle limits).",
    );
  });

  test('a Preptorum brand restricts third-party network calls', () {
    BrandConfig.current = BrandConfig(
      appName: 'Mesh Client',
      theme: BrandPresets.preptorum,
      darkTheme: BrandPresets.preptorum,
      zeroInfrastructure: true,
    );
    expect(BrandConfig.current.restrictThirdPartyNetwork, isTrue);
    expect(BrandConfig.current.hideMeshCoreLogos, isTrue);
    BrandConfig.current = const BrandConfig();
  });
}
