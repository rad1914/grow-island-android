#!/bin/sh
# Verificación estructural del APK de grow-island-android — sin dispositivo.
# Espera: artifacts/grow_island.apk con el SWF REAL, byte-idéntico al oficial.
#
#   sh scripts/verify-webview-apk.sh
#
# Salida: PASS/FAIL por comprobación; exit 0 solo si todo pasa.
set -u
PROJ=$(cd "$(dirname "$0")/.." && pwd)
APK=${1:-$PROJ/artifacts/grow_island.apk}
BT=$PROJ/env/android-sdk/build-tools/34.0.0
PY=python3

# --- datos esperados (fuente de verdad: la descarga oficial) ---
EXP_PKG=com.rad.growisland
EXP_LABEL='Grow Island'
EXP_VCODE=1010
EXP_VNAME=1.0.10
EXP_SWF=grow_island.swf
EXP_SWF_SHA=35e2c029623f335c772a07f419fc599bd034488600fe583dd37092f70d7a8bd7

fail=0
ok()   { echo "  PASS  $1"; }
bad()  { echo "  FAIL  $1"; fail=1; }

[ -f "$APK" ] || { echo "FAIL  no existe el APK: $APK"; exit 1; }

echo "== 0. integridad zip"
if $PY - "$APK" <<'EOF'
import sys, zipfile
z = zipfile.ZipFile(sys.argv[1])
bad = z.testzip()
sys.exit(1 if bad else 0)
EOF
then ok "zip integrity"; else bad "zip integrity"; fi

echo "== 1. manifiesto"
B=$("$BT/aapt2" dump badging "$APK" 2>/dev/null)
echo "$B" | grep -q "package: name='$EXP_PKG'" && ok "package $EXP_PKG" || bad "package (esperado $EXP_PKG)"
echo "$B" | grep -q "versionCode='$EXP_VCODE'" && ok "versionCode $EXP_VCODE" || bad "versionCode"
echo "$B" | grep -q "versionName='$EXP_VNAME'" && ok "versionName $EXP_VNAME" || bad "versionName"
echo "$B" | grep -q "launchable-activity: name='$EXP_PKG.MainActivity'" && ok "launcher $EXP_PKG.MainActivity" || bad "launcher"
echo "$B" | grep -q "label='$EXP_LABEL'" && ok "label '$EXP_LABEL'" || bad "label"

echo "== 2. el SWF viaja intacto"
$PY - "$APK" "$EXP_SWF" "$EXP_SWF_SHA" <<'EOF' && ok "SWF $EXP_SWF sha256 == oficial" || bad "SWF hash"
import sys, zipfile, hashlib
z = zipfile.ZipFile(sys.argv[1])
try:
    blob = z.read("assets/www/" + sys.argv[2])
except KeyError:
    sys.exit(1)
sys.exit(0 if hashlib.sha256(blob).hexdigest() == sys.argv[3] else 1)
EOF

echo "== 3. assets www/ completos y sin basura de prueba"
$PY - "$APK" <<'EOF' && ok "8 entradas www/, sin páginas de test" || bad "assets www/"
import sys, zipfile
names = [n for n in zipfile.ZipFile(sys.argv[1]).namelist() if n.startswith("assets/www/")]
need = ["index.html", "grow_island.swf", "ruffle/ruffle.js",
        "ruffle/ruffle_web_bg.QDRSAAAZ.wasm", "ruffle/ruffle_web-wasm_mvp_bg.UMWKJ7EM.wasm"]
for n in need:
    if "assets/www/" + n not in names:
        sys.exit(1)
if len(names) != 8 or any("test" in n for n in names):
    sys.exit(1)
sys.exit(0)
EOF

echo "== 4. página sin pad ajeno (no quedó nada de Mario 63)"
$PY - "$APK" <<'EOF' && ok "index.html sin pad de teclado" || bad "index.html con restos"
import sys, zipfile
h = zipfile.ZipFile(sys.argv[1]).read("assets/www/index.html").decode("utf-8", "replace")
sys.exit(0 if ("data-key" not in h and "stickzone" not in h and "Grow Island" in h) else 1)
EOF

echo "== 5. firmas + alineación"
"$BT/apksigner" verify "$APK" >/dev/null 2>&1 && ok "apksigner v1+v2+v3" || bad "apksigner"
"$BT/zipalign" -c 4 "$APK" >/dev/null 2>&1 && ok "zipalign 4" || bad "zipalign"

echo
[ $fail -eq 0 ] && echo "W5 done (exit 0)" || { echo "W5 done (exit 1)"; exit 1; }