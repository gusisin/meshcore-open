#!/usr/bin/env python3
"""Write THIRD-PARTY-NOTICES from pubspec.lock, the SDKs, and vendored web code."""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCK = ROOT / "pubspec.lock"
OUT = ROOT / "THIRD-PARTY-NOTICES"
WEB_OUT = ROOT / "web" / "THIRD-PARTY-NOTICES"

APACHE = """
                                 Apache License
                           Version 2.0, January 2004
                        http://www.apache.org/licenses/

   TERMS AND CONDITIONS FOR USE, REPRODUCTION, AND DISTRIBUTION

   1. Definitions.

      "License" shall mean the terms and conditions for use, reproduction,
      and distribution as defined by Sections 1 through 9 of this document.

      "Licensor" shall mean the copyright owner or entity authorized by
      the copyright owner that is granting the License.

      "Legal Entity" shall mean the union of the acting entity and all
      other entities that control, are controlled by, or are under common
      control with that entity. For the purposes of this definition,
      "control" means (i) the power, direct or indirect, to cause the
      direction or management of such entity, whether by contract or
      otherwise, or (ii) ownership of fifty percent (50%) or more of the
      outstanding shares, or (iii) beneficial ownership of such entity.

      "You" (or "Your") shall mean an individual or Legal Entity
      exercising permissions granted by this License.

      "Source" form shall mean the preferred form for making modifications,
      including but not limited to software source code, documentation
      source, and configuration files.

      "Object" form shall mean any form resulting from mechanical
      transformation or translation of a Source form, including but
      not limited to compiled object code, generated documentation,
      and conversions to other media types.

      "Work" shall mean the work of authorship, whether in Source or
      Object form, made available under the License, as indicated by a
      copyright notice that is included in or attached to the work
      (an example is provided in the Appendix below).

      "Derivative Works" shall mean any work, whether in Source or Object
      form, that is based on (or derived from) the Work and for which the
      editorial revisions, annotations, elaborations, or other modifications
      represent, as a whole, an original work of authorship. For the purposes
      of this License, Derivative Works shall not include works that remain
      separable from, or merely link (or bind by name) to the interfaces of,
      the Work and Derivative Works thereof.

      "Contribution" shall mean any work of authorship, including
      the original version of the Work and any modifications or additions
      to that Work or Derivative Works thereof, that is intentionally
      submitted to Licensor for inclusion in the Work by the copyright owner
      or by an individual or Legal Entity authorized to submit on behalf of
      the copyright owner. For the purposes of this definition, "submitted"
      means any form of electronic, verbal, or written communication sent
      to the Licensor or its representatives, including but not limited to
      communication on electronic mailing lists, source code control systems,
      and issue tracking systems that are managed by, or on behalf of, the
      Licensor for the purpose of discussing and improving the Work, but
      excluding communication that is conspicuously marked or otherwise
      designated in writing by the copyright owner as "Not a Contribution."

      "Contributor" shall mean Licensor and any individual or Legal Entity
      on behalf of whom a Contribution has been received by Licensor and
      subsequently incorporated within the Work.

   2. Grant of Copyright License. Subject to the terms and conditions of
      this License, each Contributor hereby grants to You a perpetual,
      worldwide, non-exclusive, no-charge, royalty-free, irrevocable
      copyright license to reproduce, prepare Derivative Works of,
      publicly display, publicly perform, sublicense, and distribute the
      Work and such Derivative Works in Source or Object form.

   3. Grant of Patent License. Subject to the terms and conditions of
      this License, each Contributor hereby grants to You a perpetual,
      worldwide, non-exclusive, no-charge, royalty-free, irrevocable
      (except as stated in this section) patent license to make, have made,
      use, offer to sell, sell, import, and otherwise transfer the Work,
      where such license applies only to those patent claims licensable
      by such Contributor that are necessarily infringed by their
      Contribution(s) alone or by combination of their Contribution(s)
      with the Work to which such Contribution(s) was submitted. If You
      institute patent litigation against any entity (including a
      cross-claim or counterclaim in a lawsuit) alleging that the Work
      or a Contribution incorporated within the Work constitutes direct
      or contributory patent infringement, then any patent licenses
      granted to You under this License for that Work shall terminate
      as of the date such litigation is filed.

   4. Redistribution. You may reproduce and distribute copies of the
      Work or Derivative Works thereof in any medium, with or without
      modifications, and in Source or Object form, provided that You
      meet the following conditions:

      (a) You must give any other recipients of the Work or
          Derivative Works a copy of this License; and

      (b) You must cause any modified files to carry prominent notices
          stating that You changed the files; and

      (c) You must retain, in the Source form of any Derivative Works
          that You distribute, all copyright, patent, trademark, and
          attribution notices from the Source form of the Work,
          excluding those notices that do not pertain to any part of
          the Derivative Works; and

      (d) If the Work includes a "NOTICE" text file as part of its
          distribution, then any Derivative Works that You distribute must
          include a readable copy of the attribution notices contained
          within such NOTICE file, excluding those notices that do not
          pertain to any part of the Derivative Works, in at least one
          of the following places: within a NOTICE text file distributed
          as part of the Derivative Works; within the Source form or
          documentation, if provided along with the Derivative Works; or,
          within a display generated by the Derivative Works, if and
          wherever such third-party notices normally appear. The contents
          of the NOTICE file are for informational purposes only and
          do not modify the License. You may add Your own attribution
          notices within Derivative Works that You distribute, alongside
          or as an addendum to the NOTICE text from the Work, provided
          that such additional attribution notices cannot be construed
          as modifying the License.

      You may add Your own copyright statement to Your modifications and
      may provide additional or different license terms and conditions
      for use, reproduction, or distribution of Your modifications, or
      for any such Derivative Works as a whole, provided Your use,
      reproduction, and distribution of the Work otherwise complies with
      the conditions stated in this License.

   5. Submission of Contributions. Unless You explicitly state otherwise,
      any Contribution intentionally submitted for inclusion in the Work
      by You to the Licensor shall be under the terms and conditions of
      this License, without any additional terms or conditions.
      Notwithstanding the above, nothing herein shall supersede or modify
      the terms of any separate license agreement you may have executed
      with Licensor regarding such Contributions.

   6. Trademarks. This License does not grant permission to use the trade
      names, trademarks, service marks, or product names of the Licensor,
      except as required for reasonable and customary use in describing the
      origin of the Work and reproducing the content of the NOTICE file.

   7. Disclaimer of Warranty. Unless required by applicable law or
      agreed to in writing, Licensor provides the Work (and each
      Contributor provides its Contributions) on an "AS IS" BASIS,
      WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or
      implied, including, without limitation, any warranties or conditions
      of TITLE, NON-INFRINGEMENT, MERCHANTABILITY, or FITNESS FOR A
      PARTICULAR PURPOSE. You are solely responsible for determining the
      appropriateness of using or redistributing the Work and assume any
      risks associated with Your exercise of permissions under this License.

   8. Limitation of Liability. In no event and under no legal theory,
      whether in tort (including negligence), contract, or otherwise,
      unless required by applicable law (such as deliberate and grossly
      negligent acts) or agreed to in writing, shall any Contributor be
      liable to You for damages, including any direct, indirect, special,
      incidental, or consequential damages of any character arising as a
      result of this License or out of the use or inability to use the
      Work (including but not limited to damages for loss of goodwill,
      work stoppage, computer failure or malfunction, or any and all
      other commercial damages or losses), even if such Contributor
      has been advised of the possibility of such damages.

   9. Accepting Warranty or Additional Liability. While redistributing
      the Work or Derivative Works thereof, You may choose to offer,
      and charge a fee for, acceptance of support, warranty, indemnity,
      or other liability obligations and/or rights consistent with this
      License. However, in accepting such obligations, You may act only
      on Your own behalf and on Your sole responsibility, not on behalf
      of any other Contributor, and only if You agree to indemnify,
      defend, and hold each Contributor harmless for any liability
      incurred by, or claims asserted against, such Contributor by reason
      of your accepting any such warranty or additional liability.

   END OF TERMS AND CONDITIONS
""".strip()


def lock_packages() -> list[tuple[str, str]]:
    text = LOCK.read_text(encoding="utf-8")
    found: list[tuple[str, str]] = []
    name = None
    version = None
    for line in text.splitlines():
        m = re.match(r"^  ([A-Za-z0-9_]+):$", line)
        if m:
            if name and version:
                found.append((name, version))
            name = m.group(1)
            version = None
            continue
        m = re.match(r'^    version: "([^"]+)"$', line)
        if m and name:
            version = m.group(1)
    if name and version:
        found.append((name, version))
    return found


def pub_cache() -> Path:
    env = os.environ.get("PUB_CACHE")
    if env:
        return Path(env)
    return Path.home() / ".pub-cache"


def package_dir(name: str, version: str) -> Path | None:
    hosted = pub_cache() / "hosted" / "pub.dev" / f"{name}-{version}"
    if hosted.is_dir():
        return hosted
    vendored = ROOT / "third_party" / name
    if vendored.is_dir():
        return vendored
    # git or path packages
    for candidate in (pub_cache() / "git").glob(f"{name}-*"):
        if candidate.is_dir():
            return candidate
    return None


def sdk_package_license(name: str) -> str | None:
    flutter_root = Path(os.environ.get("FLUTTER_ROOT", Path.home() / "sdks" / "flutter"))
    if name in {"flutter", "flutter_localizations", "flutter_test", "flutter_web_plugins", "sky_engine", "flutter_driver"}:
        path = flutter_root / "LICENSE"
        if path.is_file():
            return path.read_text(encoding="utf-8", errors="replace").strip()
    return None


def read_license_files(folder: Path) -> str:
    chunks: list[str] = []
    names = []
    for path in sorted(folder.iterdir()):
        low = path.name.lower()
        if path.is_file() and (
            low.startswith("license")
            or low.startswith("licence")
            or low.startswith("copying")
            or low == "notice"
            or low.startswith("notice.")
        ):
            names.append(path)
    for extra in folder.rglob("NOTICE"):
        if extra.is_file() and extra not in names:
            names.append(extra)
    for path in names:
        chunks.append(f"--- {path.relative_to(folder)} ---\n{path.read_text(encoding='utf-8', errors='replace').strip()}")
    return "\n\n".join(chunks)


def sdk_section(title: str, license_path: Path) -> str:
    body = license_path.read_text(encoding="utf-8", errors="replace").strip() if license_path.is_file() else "Licence file was not found on this machine."
    return f"## {title}\n\n{body}\n"


def vendored_section(title: str, folder: Path) -> str:
    if not folder.exists():
        return f"## {title}\n\nVendored files are added at web-build time. See the package licence named above.\n"
    return f"## {title}\n\n{read_license_files(folder)}\n"


def main() -> int:
    if not LOCK.is_file():
        print("pubspec.lock is missing. Run flutter pub get first.", file=sys.stderr)
        return 1
    flutter_root = Path(os.environ.get("FLUTTER_ROOT", Path.home() / "sdks" / "flutter"))
    parts = [
        "THIRD-PARTY NOTICES",
        "",
        "Mesh Client, based on MeshCore Open; not an official MeshCore release.",
        "The Preptorum name and logos are not licensed under the MIT licence.",
        "",
        "## MeshCore Open",
        "",
        "MIT License",
        "Copyright (c) 2025 zjs81",
        "",
        (ROOT / "LICENSE").read_text(encoding="utf-8").strip(),
        "",
        sdk_section("Flutter SDK (BSD-3-Clause)", flutter_root / "LICENSE"),
        sdk_section("Dart SDK (BSD-3-Clause)", flutter_root / "bin" / "cache" / "dart-sdk" / "LICENSE"),
        "## universal_ble",
        "",
        "BSD-3-Clause",
        "Copyright (c) 2024 Navideck Labs OÜ",
        "",
    ]
    missing: list[str] = []
    for name, version in lock_packages():
        folder = package_dir(name, version)
        parts.append(f"## {name} {version}")
        parts.append("")
        sdk_text = sdk_package_license(name)
        if folder is None and sdk_text:
            parts.append(sdk_text)
            parts.append("")
            continue
        if folder is None:
            missing.append(f"{name} {version}")
            parts.append("Package sources were not in the pub cache when this file was written.")
            parts.append("")
            continue
        text = read_license_files(folder)
        if not text and sdk_text:
            text = sdk_text
        if not text:
            missing.append(f"{name} {version}")
            parts.append("No licence file was found in the package.")
        else:
            parts.append(text)
        if name in {"cryptography", "latlong2", "gpx", "image_picker"} and "Apache License" not in text:
            parts.append("")
            parts.append(APACHE)
        parts.append("")

    parts.append(vendored_section("zxing-wasm (MIT), vendored in web/zxing-wasm", ROOT / "web" / "zxing-wasm"))
    zxing_cpp = ROOT / "web" / "zxing-wasm" / "LICENSE-zxing-cpp"
    parts.append("## zxing-cpp (Apache-2.0)")
    parts.append("")
    parts.append(zxing_cpp.read_text(encoding="utf-8").strip() if zxing_cpp.is_file() else APACHE)
    parts.append("")
    mln = ROOT / "web" / "mln"
    parts.append(vendored_section("MapLibre web runtime mln/ (@maplibre/native-ffi and native-ffi-runtime-webgl)", mln))
    if mln.is_dir():
        for license_dir in sorted(mln.rglob("licenses")):
            if license_dir.is_dir():
                parts.append(f"## MapLibre runtime notices in {license_dir.relative_to(ROOT)}")
                parts.append("")
                for path in sorted(license_dir.rglob("*")):
                    if path.is_file():
                        parts.append(f"--- {path.relative_to(ROOT)} ---")
                        parts.append(path.read_text(encoding="utf-8", errors="replace").strip())
                        parts.append("")

    # Material Symbols fonts ship with the Flutter app assets / SDK.
    parts.append("## Material Symbols")
    parts.append("")
    parts.append("Apache-2.0. The icon fonts used by the Flutter build are covered by the Apache License 2.0.")
    parts.append("")
    parts.append(APACHE)
    parts.append("")

    text = "\n".join(parts).rstrip() + "\n"
    OUT.write_text(text, encoding="utf-8")
    WEB_OUT.write_text(text, encoding="utf-8")
    print(f"Wrote {OUT} and {WEB_OUT}")
    if missing:
        print("Missing licence text for:", file=sys.stderr)
        for item in missing:
            print(f"  {item}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
