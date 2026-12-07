#!/bin/sh
# Ekran turu: uygulamayı kurgusal örnek kasayla simülatörde gezer, her ekranın PNG'sini verilen
# klasöre yazar (Tests/KenetUITests/ScreenTourUITests.swift). Tasarım işinde önce / sonra
# karşılaştırması içindir; CI'da koşmaz.
# iOS ve iPad turu iki koşudur: açık görünümde bütün ekranlar, sonra simülatör koyuya alınıp
# 20-koyu-* görüntüleri. Koşu bitince simülatör açık görünüme döner.
#
#   sh .github/scripts/screen-tour.sh <çıktı klasörü> [simülatör kimliği]
#   sh .github/scripts/screen-tour.sh --pad <çıktı klasörü> [simülatör kimliği]
#   sh .github/scripts/screen-tour.sh --mac <çıktı klasörü>
#   sh .github/scripts/screen-tour.sh --store [--pad|--mac] <çıktı klasörü> [simülatör kimliği]
#
# --vault <ad> (ya da SCREEN_TOUR_VAULT) turu Fixtures/vaults/<ad> kasasıyla koşar; varsayılan
# sample. İngilizce mağaza görüntüsü: SCREEN_TOUR_LANG=en ve --vault sample-en. Seçenekler
# klasör adından önce verilir.
#
# --pad (ya da SCREEN_TOUR_PLATFORM=pad) aynı iPhone turunu iPad simülatöründe koşar: bölünmüş kabukta
# sekme yerine kenar çubuğu satırlarıyla gezer, dosya adları iPhone turuyla aynıdır (ayrı klasöre
# yaz). Aygıt record-screen-snapshots.sh --pad ile aynı kuralla seçilir (pick-simulator.sh). Tur
# yatay koşar (13 inçte 1376x1032, üç sütun); SCREEN_TOUR_ORIENTATION=portrait dik koşturur. Koşu
# bitince aygıt dik yöne döndürülür. --store ile yatay koşuda ham PNG dik pikselle ve EXIF döndürme
# etiketiyle yazılır; betik pikselleri döndürür, etiketi siler ve boyutu 2752x2064 diye denetler.
# --store --pad koşusunda betik iPad simülatörünü tam ekran uygulama kipine alır (durum çubuğundaki
# "Kenet Test" uygulama adını gizlemek için) ve durum çubuğu tarihini ScreenTourDriver.tourDay
# gününe sabitler; koşu bitince eski çoklu görev ayarlarını geri yazar.
#
# --mac (ya da SCREEN_TOUR_PLATFORM=mac) Mac uygulamasını gezer ve her ekranın pencere görüntüsünü
# yazar (Tests/KenetMacUITests/ScreenTourMacUITests.swift). Tur sürerken fare ve klavye testin
# elindedir; bitene kadar bilgisayara dokunma. SCREEN_TOUR_LANG=en turu İngilizce koşar (iOS ve Mac). Gerçek kasaya ve ayarlara dokunulmaz: uygulama ayrı
# bir bundle kimliğiyle (….screentour) derlenir, ev klasörü olarak geçici bir klasör görür ve
# koşu bitince o kimliğin ayarları silinir. Sistem görünümü değiştirilmez. Pencere ana ekranda
# 1280x800 açılır; SCREEN_TOUR_WINDOW=1000x700 başka bir boyut verir (dar ve geniş pencere
# denetimi). SCREEN_TOUR_ONLY=ayarlar,koyu turun yalnız adı verilen bölümlerini koşar
# (bölüm adları test dosyasında).
#
# --store (ya da SCREEN_TOUR_STORE=1) App Store boyutunda çeker. iPhone: 6,9 inç aygıt (iPhone 17
# Pro Max, yoksa 16 ya da 15 Pro Max; hiçbiri yoksa en yeni runtime'da geçici bir iPhone 17 Pro Max
# kurulur ve koşu bitince silinir). iPad: olağan 13 inç aygıt. Mac: pencere 1280x800 (Retina'da
# 2560x1600 piksel); SCREEN_TOUR_WINDOW yine geçerlidir. iOS (iPhone ve iPad) mağaza derlemesi
# INFOPLIST_KEY_CFBundleDisplayName=Kenet ile yapılır (DebugTest varsayılanı "Kenet Test" yerine).
# Kasa her zaman Fixtures/ altındaki kurgusal bir kasadır. Koşu sonunda mağazanın kabul etmediği piksel
# boyutundaki görüntüler listelenir (Mac'te Ayarlar penceresi ve hızlı giriş paneli bunlardandır;
# mağazaya yüklenmez).
#
# Tur uygulamanın saatini örnek kasanın son gününe (2026-09-27 09:41) sabitler
# (Tests/KenetUITests/ScreenTourDriver.swift, KENET_UITEST_CLOCK); gerçek tarih görüntüye girmez.
#
# Çıktı klasörü depo dışında olmalıdır: görüntüler depoya ve PR'a girmez (Kasa ayar sayfası
# makine yolunu gösterir). Simülatör kimliği ikinci argümanla ya da SCREEN_TOUR_SIMULATOR ile
# verilir; verilmezse görüntü kaydı betiğiyle aynı cihaz seçilir. SCREEN_TOUR_TREE=1 her
# görüntünün yanına erişilebilirlik ağacını da yazar (<çıktı>/agac/): atlanan adımı ayıklamak için.
set -eu

PLATFORM="${SCREEN_TOUR_PLATFORM:-ios}"
STORE="${SCREEN_TOUR_STORE:-0}"
VAULT="${SCREEN_TOUR_VAULT:-sample}"
while [ $# -gt 0 ]; do
  case "$1" in
    --mac | --pad) PLATFORM=${1#--} ;;
    --store) STORE=1 ;;
    --vault)
      [ $# -ge 2 ] || { echo "--vault bir kasa adı ister" >&2; exit 2; }
      VAULT=$2
      shift
      ;;
    *) break ;;
  esac
  shift
done
[ "$STORE" = 1 ] || STORE=0
[ $# -ge 1 ] || { echo "Kullanım: sh .github/scripts/screen-tour.sh [--store] [--mac|--pad] [--vault <ad>] <çıktı klasörü> [simülatör kimliği]" >&2; exit 2; }
mkdir -p "$1"
OUT=$(cd "$1" && pwd -P)
ID="${2:-${SCREEN_TOUR_SIMULATOR:-}}"

cd "$(dirname "$0")/../.."
ROOT=$(pwd -P)
[ -d "Fixtures/vaults/$VAULT/diary" ] || { echo "Kasa yok: Fixtures/vaults/$VAULT" >&2; exit 2; }
case "$OUT/" in
  "$ROOT"/*) echo "Çıktı klasörü depo dışında olmalı: $OUT" >&2; exit 2 ;;
esac

DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
export DEVELOPER_DIR

command -v xcodegen >/dev/null || { echo "xcodegen gerekli: brew install xcodegen" >&2; exit 1; }
xcodegen generate

# Kimlik tek yerde durur: project.yml içindeki APP_BUNDLE_IDENTIFIER.
APP=$(sed -n 's/^ *APP_BUNDLE_IDENTIFIER: *//p' project.yml)
[ -n "$APP" ] || { echo "project.yml içinde APP_BUNDLE_IDENTIFIER bulunamadı" >&2; exit 1; }
WORK=$(mktemp -d)
RESULT="$WORK/tour.xcresult"
# iOS turunun koyu koşusu (aşağıda); Mac turu tek koşudur.
RESULT_DARK="$WORK/tour-dark.xcresult"
trap 'rm -rf "$WORK"' EXIT
echo "Çıktı: $OUT"

# Önceki koşunun görüntüleri yeni koşunun atladığı adımı gizlemesin.
clear_output() {
  find "$OUT" -maxdepth 1 -type f \( -name '[0-9][0-9]-*.png' -o -name 'atlananlar*.txt' \) -delete
  rm -rf "$OUT/agac"
}

if [ "$PLATFORM" = "mac" ]; then
  # Ayrı kimlik: UserDefaults (pencere konumu, kısayol, kasa yer imi) gerçek uygulamanınkine karışmaz.
  TOUR_APP="$APP.screentour"
  # Ayrı derleme klasörü: olağan derlemenin ürünü tur kimliğiyle ezilmez.
  DERIVED="$HOME/Library/Developer/Xcode/DerivedData/Kenet-mac-screen-tour"
  WATCH=""
  WINDOW="${SCREEN_TOUR_WINDOW:-}"
  # Mağaza Mac görüntüsü 16:10 ister: 1280x800 pencere Retina'da 2560x1600 piksel verir. 1440x900
  # menü çubuğu ve Dock olan 14 inç ekrana sığmaz; AppKit pencereyi kısar (2880x1728 çıkar).
  [ "$STORE" -eq 0 ] || [ -n "$WINDOW" ] || WINDOW=1280x800
  cleanup() {
    if [ -n "$WATCH" ]; then
      kill "$WATCH" >/dev/null 2>&1 || true
      wait "$WATCH" 2>/dev/null || true
    fi
    defaults delete "$TOUR_APP" >/dev/null 2>&1 || true
    rm -f "$HOME/Library/Preferences/$TOUR_APP.plist"
    # Test koşucusunun kum havuzu (geçici ev klasörü ve kasa kopyası burada durur).
    rm -rf "$HOME/Library/Containers/$TOUR_APP.uitests.xctrunner" >/dev/null 2>&1 || true
    rm -rf "$WORK"
  }
  trap cleanup EXIT
  # Pencere boyutu başlatma argümanıyla verilir (1280x800), ama uygulama kendi kaydettiği pencere
  # durumunu bulursa onu kullanır ve en küçük boyutta açılır. Tur sürerken tur kimliğinin ayarları
  # sürekli silinir: her açılış ilk açılış gibi olur.
  ( while :; do defaults delete "$TOUR_APP" >/dev/null 2>&1 || true; sleep 0.3; done ) &
  WATCH=$!
  clear_output
  # İmza: takımsız (ad hoc) ve yetkisiz. İmzasız koşucu açılmaz; kum havuzlu uygulama ise koşucunun
  # hazırladığı kasa kopyasını okuyamaz. Koşucu kum havuzludur ve çıktı klasörüne yazamaz;
  # görüntüler sonuç paketinden çıkarılır (aşağıda).
  set +e
  TEST_RUNNER_KENET_SCREEN_TOUR_DIR="$OUT" \
  TEST_RUNNER_KENET_SCREEN_TOUR_TREE="${SCREEN_TOUR_TREE:-}" \
  TEST_RUNNER_KENET_SCREEN_TOUR_ONLY="${SCREEN_TOUR_ONLY:-}" \
  TEST_RUNNER_KENET_SCREEN_TOUR_WINDOW="$WINDOW" \
  TEST_RUNNER_KENET_SCREEN_TOUR_LANG="${SCREEN_TOUR_LANG:-}" \
  TEST_RUNNER_KENET_SCREEN_TOUR_VAULT="$VAULT" \
  TEST_RUNNER_KENET_SCREEN_TOUR_CATALOG="$ROOT/App/Resources/Localizable.xcstrings" \
  xcodebuild test \
    -project Kenet.xcodeproj \
    -scheme Kenet_macOS_ScreenTour \
    -destination "platform=macOS,arch=$(uname -m)" \
    -derivedDataPath "$DERIVED" \
    -resultBundlePath "$RESULT" \
    APP_BUNDLE_IDENTIFIER="$TOUR_APP" \
    CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- CODE_SIGN_ENTITLEMENTS= \
    -quiet
  status=$?
  set -e
else

# Cihaz seçimi record-screen-snapshots.sh ile aynıdır (pick-simulator.sh): en eski kurulu iOS
# runtime'ındaki iPhone 17; --pad ile 13 inçlik iPad.
FAMILY=iPhone
[ "$PLATFORM" = "pad" ] && FAMILY=iPad
# --store ile kurulan geçici aygıt; koşu bitince silinir.
CREATED=""
if [ -z "$ID" ] && [ "$STORE" -eq 1 ] && [ "$FAMILY" = iPhone ]; then
  # Mağazanın 6,9 inç ekranı (1320x2868, 1290x2796): kurulu Pro Max aygıtlarından biri.
  ID=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
names = ["iPhone 17 Pro Max", "iPhone 16 Pro Max", "iPhone 15 Pro Max"]
found = {}
for runtime, devices in json.load(sys.stdin).get("devices", {}).items():
    if "iOS" not in runtime:
        continue
    for d in devices:
        if d.get("isAvailable") and d.get("name") in names:
            found.setdefault(d["name"], d["udid"])
print(next((found[n] for n in names if n in found), ""))
')
  if [ -z "$ID" ]; then
    RUNTIME=$(xcrun simctl list runtimes available -j | python3 -c '
import json, sys
ios = [r for r in json.load(sys.stdin).get("runtimes", []) if r.get("platform") == "iOS"]
ios.sort(key=lambda r: [int(p) for p in r["version"].split(".")])
print(ios[-1]["identifier"] if ios else "")
')
    [ -n "$RUNTIME" ] || { echo "Kurulu iOS runtime'ı yok" >&2; exit 1; }
    ID=$(xcrun simctl create "Kenet mağaza iPhone 17 Pro Max" com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro-Max "$RUNTIME")
    CREATED=$ID
  fi
fi
if [ -z "$ID" ]; then
  DEVICE=$(sh .github/scripts/pick-simulator.sh "$FAMILY")
  ID=${DEVICE%% *}
fi
echo "Simülatör: $ID"

uninstall() {
  xcrun simctl uninstall "$ID" "$APP" >/dev/null 2>&1 || true
  xcrun simctl uninstall "$ID" "$APP.testhost" >/dev/null 2>&1 || true
  xcrun simctl uninstall "$ID" "$APP.uitests.xctrunner" >/dev/null 2>&1 || true
}
PAD_FULLSCREEN_CHANGED=0
PREV_MEDUSA=""
PREV_CHAMOIS=""
restore_sb_pref() {
  if [ "$2" = "__unset__" ]; then
    xcrun simctl spawn "$ID" defaults delete com.apple.springboard "$1" >/dev/null 2>&1 || true
  elif [ "$2" = "0" ]; then
    xcrun simctl spawn "$ID" defaults write com.apple.springboard "$1" -bool false >/dev/null 2>&1 || true
  elif [ "$2" = "1" ]; then
    xcrun simctl spawn "$ID" defaults write com.apple.springboard "$1" -bool true >/dev/null 2>&1 || true
  elif [ -n "$2" ]; then
    xcrun simctl spawn "$ID" defaults write com.apple.springboard "$1" -int "$2" >/dev/null 2>&1 || true
  fi
}
# Ne olursa olsun simülatör bulunduğu gibi bırakılır: açık görünüm, gerçek saat, uygulama kaldırılmış.
cleanup() {
  xcrun simctl ui "$ID" appearance light >/dev/null 2>&1 || true
  xcrun simctl status_bar "$ID" clear >/dev/null 2>&1 || true
  uninstall
  if [ "$PAD_FULLSCREEN_CHANGED" -eq 1 ]; then
    restore_sb_pref SBMedusaMultitaskingEnabled "$PREV_MEDUSA"
    restore_sb_pref SBChamoisWindowingEnabled "$PREV_CHAMOIS"
    xcrun simctl shutdown "$ID" >/dev/null 2>&1 || true
    xcrun simctl bootstatus "$ID" -b >/dev/null 2>&1 || true
  fi
  if [ -n "$CREATED" ]; then
    xcrun simctl shutdown "$CREATED" >/dev/null 2>&1 || true
    xcrun simctl delete "$CREATED" >/dev/null 2>&1 || true
  fi
  rm -rf "$WORK"
}
trap cleanup EXIT

xcrun simctl bootstatus "$ID" -b >/dev/null
# Mağaza iPad koşusu: pencereli uygulama kipi (iPadOS 27 varsayılanı) durum çubuğunda etkin
# uygulamanın adını ("Kenet Test") ve pencere tutamacını gösterir. Tam ekran kipine geçip
# yeniden başlatınca yalnız saat ve tarih kalır; koşu bitince eski ayarlar geri yazılır.
if [ "$STORE" -eq 1 ] && [ "$PLATFORM" = "pad" ]; then
  PREV_MEDUSA=$(xcrun simctl spawn "$ID" defaults read com.apple.springboard SBMedusaMultitaskingEnabled 2>/dev/null || printf '__unset__')
  PREV_CHAMOIS=$(xcrun simctl spawn "$ID" defaults read com.apple.springboard SBChamoisWindowingEnabled 2>/dev/null || printf '__unset__')
  if [ "$PREV_MEDUSA" != "0" ] || [ "$PREV_CHAMOIS" != "0" ]; then
    xcrun simctl spawn "$ID" defaults write com.apple.springboard SBMedusaMultitaskingEnabled -bool false >/dev/null 2>&1 || true
    xcrun simctl spawn "$ID" defaults write com.apple.springboard SBChamoisWindowingEnabled -bool false >/dev/null 2>&1 || true
    PAD_FULLSCREEN_CHANGED=1
    xcrun simctl shutdown "$ID" >/dev/null 2>&1 || true
    xcrun simctl bootstatus "$ID" -b >/dev/null
  fi
fi
# Kurulu kalan uygulamanın kayıtlı durumu (son Görevler görünümü, arama geçmişi) görüntüleri kaydırır.
uninstall
xcrun simctl ui "$ID" appearance light
# Saat ve pil koşudan koşuya aynı görünsün. Mağaza iPad koşusunda durum çubuğu tarihi de
# ScreenTourDriver.tourDay gününe sabitlenir: simctl yalnız milisaniyeli ISO dizgesini kabul
# eder ve --time öteki bayraklarla aynı çağrıda verilirse haftanın gününü kaydırır (iki çağrı).
if [ "$STORE" -eq 1 ] && [ "$PLATFORM" = "pad" ]; then
  # ScreenTourDriver.tourDay ile aynı kural: kasanın son gün dosyası.
  TOUR_DAY=$(ls "Fixtures/vaults/$VAULT/diary" | sed -n 's/^\([0-9-]\{10\}\)\.md$/\1/p' | sort | tail -1)
  [ -n "$TOUR_DAY" ] || { echo "Kasada gün dosyası yok: $VAULT" >&2; exit 1; }
  STATUS_TIME=$(date -j -f "%Y-%m-%d %H:%M:%S" "$TOUR_DAY 09:41:00" "+%Y-%m-%dT%H:%M:%S.000%z")
  xcrun simctl status_bar "$ID" override --batteryState charged --batteryLevel 100 \
    --wifiBars 3 --cellularBars 4 >/dev/null 2>&1 || true
  xcrun simctl status_bar "$ID" override --time "$STATUS_TIME" >/dev/null 2>&1 || true
else
  xcrun simctl status_bar "$ID" override --time "9:41" --batteryState charged --batteryLevel 100 \
    --wifiBars 3 --cellularBars 4 >/dev/null 2>&1 || true
fi

clear_output

# Derleme ve koşu ayrıdır (record-screen-snapshots.sh gibi): DerivedData SCREEN_TOUR_DERIVED_DATA
# (varsayılan .dd/screen-tour). Ürün önceden derlenmişse derleme adımı bir şey derlemez.
DERIVED="${SCREEN_TOUR_DERIVED_DATA:-.dd/screen-tour}"
# iPad yatay koşar; iPhone dik (boş: aygıt olduğu gibi).
ORIENTATION="${SCREEN_TOUR_ORIENTATION:-}"
[ -n "$ORIENTATION" ] || [ "$PLATFORM" != "pad" ] || ORIENTATION=landscape
# TEST_RUNNER_ önekli değişkenler test koşucusuna öneksiz iletilir; şemaya eklemek gerekmez.
# Mağaza kipinde (iPhone ve iPad) görünen ad "Kenet" olur; DebugTest varsayılanı "Kenet Test"
# yalnız olağan turda ve CI'da kalır.
BUILD_DISPLAY_NAME=""
[ "$STORE" -eq 1 ] && BUILD_DISPLAY_NAME="INFOPLIST_KEY_CFBundleDisplayName=Kenet"
set +e
xcodebuild build-for-testing \
  -project Kenet.xcodeproj \
  -scheme Kenet_iOS \
  -destination "platform=iOS Simulator,id=$ID" \
  -derivedDataPath "$DERIVED" \
  CODE_SIGNING_ALLOWED=NO \
  ${BUILD_DISPLAY_NAME:+"$BUILD_DISPLAY_NAME"} \
  -quiet
status=$?
# İki koşu: önce açık görünümde bütün ekranlar, sonra koyu görünümde 20-koyu-* görüntüleri.
# Görünümü betik değiştirir: XCUIDevice.appearance simülatörü koyuya çevirmedi (koyu görüntüler
# açık çıktı). Koyu koşu kendi atlananlar listesini yazar; liste aşağıda birleştirilir.
run_pass() {
  TEST_RUNNER_KENET_SCREEN_TOUR_DIR="$OUT" \
  TEST_RUNNER_KENET_SCREEN_TOUR_TREE="${SCREEN_TOUR_TREE:-}" \
  TEST_RUNNER_KENET_SCREEN_TOUR_ORIENTATION="$ORIENTATION" \
  TEST_RUNNER_KENET_SCREEN_TOUR_LANG="${SCREEN_TOUR_LANG:-}" \
  TEST_RUNNER_KENET_SCREEN_TOUR_CATALOG="$ROOT/App/Resources/Localizable.xcstrings" \
  TEST_RUNNER_KENET_SCREEN_TOUR_PASS="$1" \
  TEST_RUNNER_KENET_SCREEN_TOUR_VAULT="$VAULT" \
  xcodebuild test-without-building \
    -project Kenet.xcodeproj \
    -scheme Kenet_iOS \
    -destination "platform=iOS Simulator,id=$ID" \
    -derivedDataPath "$DERIVED" \
    -only-testing:KenetUITests/ScreenTourUITests \
    -resultBundlePath "$2" \
    CODE_SIGNING_ALLOWED=NO \
    -quiet
}
if [ "$status" -eq 0 ]; then
  run_pass light "$RESULT"
  status=$?
  xcrun simctl ui "$ID" appearance dark
  run_pass dark "$RESULT_DARK"
  dark_status=$?
  xcrun simctl ui "$ID" appearance light
  [ "$status" -ne 0 ] || status=$dark_status
fi
set -e

fi

# Tur bir ekrana ulaşamayınca düşmez; düştüyse neden (uygulama açılmadı, simülatör yanıt vermedi) buradadır.
for result in "$RESULT" "$RESULT_DARK"; do
  [ "$status" -ne 0 ] && [ -d "$result" ] || continue
  xcrun xcresulttool get test-results summary --path "$result" 2>/dev/null | python3 -c '
import json, sys
for failure in json.load(sys.stdin).get("testFailures", []):
    print("Hata:", failure.get("testName", ""), "-", failure.get("failureText", ""))
' >&2 || true
done

# Koşucu ana makine yoluna yazamadıysa görüntüler sonuç paketine eklenmiştir: oradan çıkar.
if ! ls "$OUT"/[0-9][0-9]-*.png >/dev/null 2>&1; then
  for result in "$RESULT" "$RESULT_DARK"; do
    [ -d "$result" ] || continue
    rm -rf "$WORK/ekler"
    xcrun xcresulttool export attachments --path "$result" --output-path "$WORK/ekler" >/dev/null 2>&1 || continue
    python3 - "$WORK/ekler" "$OUT" <<'PY'
import json, os, re, shutil, sys
source, target = sys.argv[1], sys.argv[2]
with open(os.path.join(source, "manifest.json")) as handle:
    manifest = json.load(handle)
for test in manifest:
    for item in test.get("attachments", []):
        # "06-gorevler-kanban_0_<UUID>.png" -> "06-gorevler-kanban.png"
        name = re.sub(r"_\d+_[0-9A-Fa-f-]{36}(\.\w+)$", r"\1", item.get("suggestedHumanReadableName", ""))
        if re.match(r"\d\d-.*\.png$", name) or name in ("atlananlar.txt", "atlananlar-koyu.txt"):
            shutil.copyfile(os.path.join(source, item["exportedFileName"]), os.path.join(target, name))
        elif name.startswith("agac-") and name.endswith(".txt"):
            os.makedirs(os.path.join(target, "agac"), exist_ok=True)
            shutil.copyfile(os.path.join(source, item["exportedFileName"]), os.path.join(target, "agac", name[5:]))
PY
  done
fi

# Koyu koşunun atlananları ana listeye eklenir.
if [ -f "$OUT/atlananlar-koyu.txt" ]; then
  [ -f "$OUT/atlananlar.txt" ] && cat "$OUT/atlananlar-koyu.txt" >> "$OUT/atlananlar.txt"
  rm -f "$OUT/atlananlar-koyu.txt"
fi

count=$(find "$OUT" -maxdepth 1 -type f -name '[0-9][0-9]-*.png' | wc -l | tr -d ' ')
echo "Görüntü: $count"
if [ -s "$OUT/atlananlar.txt" ]; then
  echo "Atlanan: $(wc -l < "$OUT/atlananlar.txt" | tr -d ' ')"
  sed 's/^/  /' "$OUT/atlananlar.txt"
elif [ -f "$OUT/atlananlar.txt" ]; then
  echo "Atlanan: 0"
else
  echo "Tur tamamlanmadı: atlananlar.txt yazılmadı (xcodebuild çıkış kodu $status)" >&2
  [ "$status" -ne 0 ] || status=1
fi
[ "$count" -gt 0 ] || { echo "Hiç görüntü alınamadı" >&2; [ "$status" -ne 0 ] || status=1; }
# Mağaza kipi, yatay iPad: ham PNG dik tamponla yazılır ve içerik 90° yan durur; görüntü burada
# döndürülür (2064x2752 -> 2752x2064). Olağan tur ve CI bu adımı görmez.
if [ "$STORE" -eq 1 ] && [ "$PLATFORM" = pad ] && [ "$ORIENTATION" = landscape ]; then
  for png in "$OUT"/[0-9][0-9]-*.png; do
    [ -f "$png" ] || continue
    w=$(sips -g pixelWidth "$png" | awk '/pixelWidth/ {print $2}')
    h=$(sips -g pixelHeight "$png" | awk '/pixelHeight/ {print $2}')
    [ "$h" -le "$w" ] || sips -r "${SCREEN_TOUR_ROTATE:-270}" "$png" >/dev/null
  done
  # sips EXIF döndürme etiketini korur; görüntüleyici ve App Store Connect ikinci kez döndürür.
  python3 - "$OUT" <<'PY2'
import glob, os, struct, sys
for path in glob.glob(os.path.join(sys.argv[1], "[0-9][0-9]-*.png")):
    with open(path, "rb") as handle:
        data = handle.read()
    kept, at = [data[:8]], 8
    while at < len(data):
        end = at + 12 + struct.unpack(">I", data[at : at + 4])[0]
        if data[at + 4 : at + 8] not in (b"eXIf", b"iTXt"):  # iTXt: XMP de yönü taşır
            kept.append(data[at:end])
        at = end
    with open(path, "wb") as handle:
        handle.write(b"".join(kept))
PY2
fi
# Mağaza kipi: App Store Connect'in kabul ettiği piksel boyutları (dik ve yatay). Yalnız uyarır.
if [ "$STORE" -eq 1 ] && [ "$count" -gt 0 ]; then
  python3 - "$OUT" "$PLATFORM" <<'PY'
import glob, os, struct, sys
out, platform = sys.argv[1], sys.argv[2]
sizes = {
    "ios": [(1320, 2868), (1290, 2796), (1260, 2736), (1284, 2778), (1242, 2688)],
    "pad": [(2064, 2752), (2048, 2732)],
    "mac": [(1280, 800), (1440, 900), (2560, 1600), (2880, 1800)],
}[platform]
accepted = set(sizes) | {(h, w) for w, h in sizes}
bad = []
for path in sorted(glob.glob(os.path.join(out, "[0-9][0-9]-*.png"))):
    with open(path, "rb") as handle:
        header = handle.read(24)
    size = struct.unpack(">II", header[16:24])
    if size not in accepted:
        bad.append("%s %dx%d" % (os.path.basename(path), size[0], size[1]))
print("Mağaza boyutunda olmayan: %d" % len(bad))
for line in bad:
    print("  " + line)
PY
fi
exit "$status"
