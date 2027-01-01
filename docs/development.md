# Geliştirme

**Amaç:** Bu belge yapının nasıl kurulduğunu, sınandığını ve dağıtıldığını adım adım anlatır.

**Kapsam:**

- Araçlar, şemalar ve kurulum adımları.
- Test katmanları, ekran görüntüsü testleri ve ekran turu.
- CI (sürekli bütünleştirme) işleri ve kuralları.
- Cihaza kurulum, TestFlight, CD, yapı numarası, dal ve sürüm akışı.
- `.github/scripts/` altındaki her betiğin envanteri.

## Araçlar

**Tablo, gereken araçları ve sürümleri verir.**

| Araç | Sürüm | Kullanım |
|---|---|---|
| Xcode | 26 ya da üstü | Uygulama derlemesi ve testleri |
| CI, macOS | `.github/actions/xcode` seçer; sürüm [CI kuralları](#ci-kuralları) tablosunun Xcode satırında | Core ve uygulama testleri; iPhone ve iPad ayrı işlerde |
| CI, Linux | Swift 6.4 | Core derlemesi, biçim ve belge denetimi |
| XcodeGen | Homebrew | `project.yml` dosyasından Xcode projesi üretimi |
| python3 | Sistem sürümü | `check-docs.sh`, `check-catalog-keys.py` ve Python betik testleri |
| `gh` | Homebrew | [CI'dan TestFlight (CD)](#cidan-testflight-cd) kurulum komutları ve `record-snapshots` iş akışını başlatma |
| Ruby | Sistem sürümü | `check-frontmatter-yaml.rb`; isteğe bağlı, CI koşmaz |

**DİKKAT:** `xcodebuild` ve `swift` komutlarından önce `DEVELOPER_DIR` değişkenini ayarla.

**Tablo, Xcode projesindeki şemaları verir.**

| Şema | İçerik |
|---|---|
| `Kenet_iOS` | iPhone ve iPad uygulaması; test eylemi `KenetTests_iOS` ve `KenetUITests` hedeflerini koşar |
| `Kenet_macOS` | Mac uygulaması; test eylemi `KenetTests_macOS` hedefini koşar |
| `Kenet_macOS_ScreenTour` | Mac ekran turu; yalnız `screen-tour.sh --mac` kullanır |
| `VaultFormat` | Core testleri |
| Core paketinin öteki ürün şemaları | Xcode yerel paketten üretir; modül adları [Modül düzeni](architecture.md#modül-düzeni) şemasındadır |

Core testlerinin tamamı için `swift test` komutunu kullan. Komut aşağıdaki adımlarda yazılıdır.

## Kurulum adımları

**Şema, ilk kurulumdan ilk test koşusuna kadar olan sırayı gösterir.**

```mermaid
flowchart LR
  A[XcodeGen kur] --> B[Projeyi üret]
  B --> C[DEVELOPER_DIR ayarla]
  C --> D[Core testleri]
  D --> E[Mac testleri]
  E --> F[iOS testleri]
  F --> G[Biçim ve belge denetimi]
```

1. Xcode projesini üret. XcodeGen, projeyi `project.yml` dosyasından üretir. `Kenet.xcodeproj` repoya girmez.

```sh
brew install xcodegen
xcodegen generate
open Kenet.xcodeproj
```

2. Komut satırı için Xcode'u seç.

```sh
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
```

3. Core testlerini koş: `swift test --package-path Packages/Core -Xswiftc -warnings-as-errors`
4. Mac uygulama testlerini koş: `xcodebuild test -project Kenet.xcodeproj -scheme Kenet_macOS -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO`
5. iOS birim testlerini koş. Komut, CI gibi ekran görüntüsü kümelerini atlar. `pick-simulator.sh` CI ile aynı aygıtı kimliğiyle seçer.

```sh
xcodebuild test -project Kenet.xcodeproj -scheme Kenet_iOS \
  -destination "platform=iOS Simulator,id=$(sh .github/scripts/pick-simulator.sh iPhone | cut -d' ' -f1)" \
  -only-testing:KenetTests_iOS \
  $(sh .github/scripts/snapshot-suites.sh | sed 's#^#-skip-testing:KenetTests_iOS/#' | tr '\n' ' ') \
  CODE_SIGNING_ALLOWED=NO
```

6. iOS arayüz testlerini koş: `Kenet_iOS` şemasına `-only-testing:KenetUITests` ekle.
7. Biçimi denetle: `swift format lint --strict --recursive Packages App Tests Widgets ShareExtension Shared`
8. Belgeleri denetle: `sh .github/scripts/check-docs.sh`

**NOT:** CI ve yerel testler `CODE_SIGNING_ALLOWED=NO` ile imzasız koşar; takım kimliği gerekmez.

## Test katmanları

**Tablo test katmanlarını ve beklentilerini gösterir.**

| Katman | Beklenti |
|---|---|
| Ayrıştırıcı ve yazıcı | Örnek dosya tabanlı testler |
| Gidiş dönüş | Oku ve değiştirmeden yaz; çıktı birebir aynı kalsın |
| İndeks | Örnek kasadan üretilen indeks beklenen sorgu sonuçlarını versin |
| Birleştirme | Sonuç sürümlerin sırasından bağımsız kalsın, tekrarda değişmesin, hiçbir satırı kaybetmesin |
| Dayanıklılık | Bozuk frontmatter, tanınmayan sözdizimi ve boş dosya hata üretmesin |
| Biçim | `swift format lint`; komut "Kurulum adımları" 7. adımdadır |
| Belge biçimi | `check-docs.sh`; kapsamı [Denetim betikleri](#denetim-betikleri) tablosu verir. `check-catalog-keys.py` `verbatim:`, değişken ve enterpolasyonlu metni saymaz |
| Sunum dili | `check-catalog-keys.py`: `locale:` alıp `bundle:` almayan `String(localized:)` çağrısı düşer; yerine `PresentationLocalization.string(localized:locale:)` |
| Uygulama testleri | `KenetTests`, `Kenet_macOS` ve `Kenet_iOS` şemalarında koşar |
| Ekran görüntüsü testleri | `Tests/KenetTests/Snapshots` altındaki `*SnapshotTests` kümeleri; iOS birim katmanı |
| XCUITest dumanı ve erişilebilirlik | `KenetUITests`, `bundle.ui-testing`; `Kenet_iOS` şemasında |
| Mac ekran turu | `KenetMacUITests`; Debug yapılandırmasında, kendi `….screentour` kimliğiyle |

Test verisinin yerini ve sözleşmesini [Örnek dosyalar](fixtures.md) belgesi anlatır.

### Test kimliği

**Tablo, yapılandırmaya göre paket kimliğini ve görünen adı verir.**

| Yapılandırma | Paket kimliği | Görünen ad | Kullanan |
|---|---|---|---|
| `DebugTest` | `$(APP_BUNDLE_IDENTIFIER).testhost` | "Kenet Test" | Birim ve arayüz testleri |
| Debug, Mac ekran turu şeması | `….screentour` | Belge yazmaz | Mac ekran turu |
| Debug ve Release | `com.dogancanyildiz.kenet` | "Kenet" | Geliştirme ve dağıtım |

Ayrı kimliğin gerekçesi [Kararlar](decisions.md) belgesinin 2026-10-08 test kimliği satırındadır.

### Tasarım doğrulaması

**Tablo tasarım dilini koruyan doğrulama adımlarını gösterir.**

| Adım | Kapsam |
|---|---|
| Palet testi | `PaletteContrastTests` palet değerlerini, 4 varyantı ve parıltı karışım noktalarını denetler. |
| Kaynak denetimi | `DesignTokenUsageTests`: hex yalnız `App/Design` içinde, sistem rengi izin listesi yalnız küçülür; `.inkGlow()` yalnız kök ekran görünümlerinde. <!-- sır değil --> |
| Kalıp denetimi | `ControlPatternUsageTests` yasaklar: stilsiz `Picker`, `.pickerStyle(.segmented)`, `.textFieldStyle(.roundedBorder)`, iPhone araç çubuğunda arama. Mac'te arama yalnız kenar çubuğundaki alandır. Sheet araç çubuğunu yalnız ortak bileşen kurar; "Bitti" düğmesi yoktur. |
| Ekran görüntüsü | Her kök ekranın ve her sheet türünün referansı vardır. Referansların kaydı ve tavanı [Ekran görüntüsü testleri](#ekran-görüntüsü-testleri) bölümündedir. |
| Gerçek cihaz | Koyu ve açık, KA, AX3, Hareketi Azalt; iPhone, iPad ve Mac. |

Ajanlar ekranı göremez; bu yüzden ekran görüntüsü testleri bu projede zorunludur. Kuralların kendisi [Tasarım dili](design.md) belgesindedir.

## Ekran görüntüsü testleri

Ekran görüntüsü testleri SwiftUI görünümünü sabit ortamda çizer ve `SnapshotTesting` ile karşılaştırır. CI kapısı iOS'tur.

**Tablo, görüntü referanslarıyla yapılan işleri ve komutlarını verir.**

| İş | Komut |
|---|---|
| iPhone referanslarını yerelde doğrula | `SNAPSHOT_TESTING_RECORD=never sh .github/scripts/record-screen-snapshots.sh` |
| iPad referanslarını yerelde doğrula | `SNAPSHOT_TESTING_RECORD=never sh .github/scripts/record-screen-snapshots.sh --pad` |
| Farkı yerelde incele | `sh .github/scripts/record-screen-snapshots.sh`; yalnız eşleşmeyen ya da eksik referansları yazar |
| iPhone, iPad ve Duo referanslarını yenile | CI `record-snapshots` iş akışı, `target=ios` |
| Mac referanslarını yenile | CI `record-snapshots` iş akışı, `target=mac` |
| iOS ve Mac referanslarını birlikte yenile | CI `record-snapshots` iş akışı, `target=both` |
| Yalnız Duo referanslarını yenile | CI `record-snapshots` iş akışı, `target=duo` |

**DİKKAT:** Referansları yalnız CI kaydeder; yerel koşu incelemedir. Yerel PNG'leri commit etme. Yerel simülatörün çalışma zamanı CI'dakinden farklıysa yerel görüntü farklı çıkar.

**Tablo, görüntü testlerini ayarlayan ortam değişkenlerini verir.**

| Değişken | Etki |
|---|---|
| `SNAPSHOT_TESTING_RECORD` | Kayıt kipi. Betiğin varsayılanı `failed`: yalnız eşleşmeyen ya da eksik referansı yazar. `never` yalnız doğrular. `all` hepsini yeniden yazar |
| `SNAPSHOT_SUITES` | Boşlukla ayrılmış küme adları; doluysa betik yalnız o kümeleri koşar. Boşsa bütün iOS kümeleri koşar |
| `SNAPSHOT_DERIVED_DATA` | Kayıt betiğinin derleme klasörü; varsayılan `.dd/snapshots` |
| `SNAPSHOT_MAC_LOCAL=1` | Mac kümelerini yerelde açar; varsayılan atlanır |
| `SNAPSHOT_MAX_COUNT`, `SNAPSHOT_MAX_MB` | `check-snapshot-budget.sh` tavanlarını geçersiz kılar |

### Küme kuralları

| Konu | Kural |
|---|---|
| Varyantlar | Açık görüntü her kümede durur. Koyu, AX3 ve Kontrastı Artır yalnız temsilci kümelerde ve varyanta özgü yerleşimi koruyan istisna vakalarda kalır. Liste: [Kararlar](decisions.md), 2026-10-18 satırı. |
| Referans yeri | `Tests/KenetTests/Snapshots/__Snapshots__/` |
| Referans tavanı | Değer `check-snapshot-budget.sh` içindeki `MAX_COUNT` ve `MAX_MB` sabitleridir; gerekçe [Kararlar](decisions.md), 2026-11-14 satırı. Betik CI "Biçim ve kurallar" işinde koşar ve aşımda dosya listesiyle düşer. |
| Tavan zorlanırsa | Önce temsilci dışı kümelerdeki koyu ve AX3 vakalarını buda. |
| Kayıt | CI `record-snapshots` iş akışı kaydeder. Yerel `record-screen-snapshots.sh` koşusu incelemedir. Betik yalnız verilen kümeleri (`SNAPSHOT_SUITES`) ve yalnız eşleşmeyen referansı yazar. |
| Mac kümeleri | Adı `MacSnapshotTests` ile biter; yalnız macOS hedefindedir ve görünümü `NSHostingView` ile çizer. `ci` bu kümeleri atlar; haftalık `mac-snapshots` iş akışı kapı olmadan koşturur. |

### Mac referansları

Mac referanslarının tek yetkili ortamı CI'dır; Xcode sürümü [CI kuralları](#ci-kuralları) tablosunun Xcode satırındadır.

| Konu | Kural |
|---|---|
| Kayıt | `record-snapshots` iş akışında `target=mac` bütün Mac referanslarını `SNAPSHOT_TESTING_RECORD=all` ile baştan çizer; `both` da seçilebilir |
| `failed` kipi | Kullanılmaz: eski ortamdan tolerans içinde kalan PNG'leri koruyabilir |
| Doğrulama ve çıktı | İş ardından `never` ile doğrular ve yalnız Mac referanslarını `mac-snapshot-references` artifact'ına yükler |
| `open_pr` girdisi | Varsayılan `false`. `true` ise ayrı, yazma yetkili iş çıktıyı `dev` üzerine uygular ve `chore/mac-referanslar-<run>` dalından koşu bağlantısıyla PR açar |
| Yetki | Kayıt işleri yalnız okuma yetkilidir |
| Koşma koşulu | `MacSnapshotEnvironment.shouldRun(environment:)` yalnız `CI=true` ya da `SNAPSHOT_MAC_LOCAL=1` için izin verir; Mac şeması iki değişkeni test konağına aktarır. Öteki durumda küme gerekçeli atlama bildirir |
| Sabit ortam | `MacSnapshotWindow` ekran bulunmasa da 2× ölçeği ve Display P3 renk uzayını sabitler; şema overlay kaydırma çubuklarını seçer |
| Sabit içerik | Kümeler görünümü, takvimi ve saati gerektiği yerde sabitler |

### iOS tuvalleri

**Tablo, iOS görüntü testlerinin tuvallerini gösterir: `SnapshotSupport.swift` içindeki `ShellCanvas`.**

| Tuval | Boyut, pt | Boyut sınıfı | Güvenli alan, pt | Kullanım |
|---|---|---|---|---|
| `.phone` | 390×844 | sıkışık × düzenli | Üst 47, alt 34 | Bütün iOS kümeleri. Varsayılan. |
| `.duoOuter` | 466×678 | sıkışık × düzenli | Üst 47, alt 34 | iPhone Duo dış ekranı, dikey |
| `.duoInner` | 890×626 | düzenli × düzenli | Üst 24, alt 20; sol ve sağ parametre, varsayılan 0 | iPhone Duo iç ekranı, açık |
| `.pad13Landscape` | 1376×1032 | düzenli × düzenli | Üst 24, alt 20 | iPad Pro 13 inç, yatay |
| `.pad13Portrait` | 1032×1376 | düzenli × düzenli | Üst 24, alt 20 | iPad Pro 13 inç, dikey |
| `.pad11Portrait` | 834×1210 | düzenli × düzenli | Üst 24, alt 20 | iPad Pro 11 inç, dikey |
| `.padCompact` | 440×1032 | sıkışık × düzenli | Üst 24, alt 20 | 13 inçte Split View dar yuvası, yatay |

**Varsayım:** Duo ölçüleri ve güvenli alanları tahmindir: piksel ölçüsü 3× ölçekle bölünür. Tuval iPhone simülatöründe çizer ve boyut sınıfını trait geçersiz kılmayla verir. Tuval Duo simülatörünün yerine geçmez.

**Duo kümeleri.** Adı `DuoSnapshotTests` ile biten kümeler Duo tuvallerini çizer. Liste: `sh .github/scripts/snapshot-suites.sh --duo`.

- Bu kümeler CI kapısıdır; "iPhone ekran görüntüsü" adımı koşar, iOS birim işi atlar.
- `record-snapshots` `target=ios` Duo'yu da kaydeder. `target=duo` yalnız Duo referanslarını `all` kipinde yeniden yazar, sonra doğrular ve `duo-snapshot-references` olarak yükler.
- `ChromeSheetsDuoSnapshotTests` pencereyi 8 bit sRGB çizer: `preferredRange = .standard`.

**iPad kümeleri.** Adı `Pad` ile başlayan kümeler iPad tuvallerini çizer. Liste: `sh .github/scripts/snapshot-suites.sh --pad`.

- Bu kümeler yalnız iPad simülatöründe koşar; iPhone'da kendini atlar.
- Kümeler içeriği tuval boyutunda bir pencerede çizer. Boyut sınıfı ve Dynamic Type pencerenin trait geçersiz kılmasından gelir.
- Kabuk vakaları gerçek `AdaptiveNavigation`'ı çizer.
- Kayıt ve doğrulama: `sh .github/scripts/record-screen-snapshots.sh --pad`. Simülatör sırası `pick-simulator.sh` içindedir: önce iPad Pro 13 inç (M5).

**NOT:** Kabuğun kendi görev modeli ve hedef sayfası duvar saatinin gününü alır; donmuş günü almaz. Bu yüzden Kanban, zaman çizelgesi ve hedef ayrıntısı kabuksuz sayfa olarak, donmuş günle çizilir. Kabuktaki Hedefler vakası hedef seçmez.

**NOT:** iPad referansları dik duran simülatörde çizilir.

- Bölünmüş görünüm sütunlarını pencereden değil sahnenin yönünden de seçer; birim testi aygıtı döndüremez.
- Döndürülmüş simülatörde kümeler piksel karşılaştırmak yerine açık bir hatayla düşer.
- Kayıt betiği iPad simülatörünü yeniden başlatır; yeniden başlayan simülatör dik açılır.
- iOS 26'nın cam denetimleri her koşuda piksel farkı verir: kenar çubuğu düğmesi ve sekme çubuğu. Fark ölçülmedi.
- Yakalama onların karesini gri boyar.
- Ara sheet'i barındırılır ama çizilmez: alanı odak alır ve klavye sheet'i kaydırır.

### Arayüz duman testi

Tam uygulama akışı için XCUITest dumanı kalır. CI dumanı `-only-testing:KenetUITests` ile koşturur.

| Değişken | Etki |
|---|---|
| `KENET_UITEST_VAULT` | DEBUG derlemede verilen klasörü kasa olarak açar; otomatik gerçek kasa, bildirim ya da kilit başlamaz |
| `KENET_UITEST_CLOCK=HH:mm` | Aynı koşulda uygulamanın `clockNow` saatini bugünün o saatine sabitler |

Üretim derlemesi bu değişkenleri okumaz. Erişilebilirlik denetimi (`AccessibilityAuditUITests`) iPad'de de koşar. Denetim bölünmüş kabukta aygıtı yatay döndürür ve bitince dik bırakır.

## Ekran turu

**Tablo, iPhone, iPad ve Mac ekran turlarını karşılaştırır.**

| Konu | iPhone | iPad | Mac |
|---|---|---|---|
| Komut | `sh .github/scripts/screen-tour.sh <çıktı klasörü> [simülatör kimliği]` | `sh .github/scripts/screen-tour.sh --pad <çıktı klasörü> [simülatör kimliği]` | `sh .github/scripts/screen-tour.sh --mac <çıktı klasörü>` |
| Test | `ScreenTourUITests` | `ScreenTourUITests`; sekme yerine kenar çubuğu satırları (`sidebar.<key>`) | `ScreenTourMacUITests` |
| Şema | `Kenet_iOS` | `Kenet_iOS` | `Kenet_macOS_ScreenTour` |
| Aygıt | En eski iOS runtime'ındaki iPhone 17 | `record-screen-snapshots.sh --pad` ile aynı: iPad Pro 13 inç (M5) önce; yatay | Ana ekranda 1280x800 pencere |
| Çıktı | Her ekran için `NN-ekran-durum.png` | iPhone ile aynı adlar; ayrı klasöre yaz | Aynı adlarla pencere görüntüleri; yalnız Mac'te olan ekranlar 30'dan başlar |
| Ulaşılamayan adım | `atlananlar.txt` dosyasına düşer; test düşmez | Aynı | Aynı |
| Koşu | Yalnız betikle; olağan arayüz testi koşusu ve CI turu atlar | Aynı; koşu bitince aygıt dik yöne döner | Yalnız betikle; tur sürerken fare ve klavye testin elindedir |

**Tablo, turu ayarlayan ortam değişkenlerini verir.**

| Değişken | Etki |
|---|---|
| `SCREEN_TOUR_SIMULATOR` | Simülatör kimliği; ikinci bağımsız değişkenin yerine geçer |
| `SCREEN_TOUR_PLATFORM=mac`, `=pad` | `--mac`, `--pad` ile aynı |
| `--store`, `SCREEN_TOUR_STORE=1` | Mağaza boyutu: iPhone 6,9 inç Pro Max, iPad 13 inç (yatay kare betikte döner), Mac 1280x800 pencere (2560x1600); iOS derlemesinde görünen ad `Kenet` olur; uymayan görüntüleri listeler |
| `SCREEN_TOUR_ORIENTATION=portrait` | iPad turunu dik koşturur; varsayılan yatay |
| `SCREEN_TOUR_DERIVED_DATA` | iPhone ve iPad turunun derleme klasörü; varsayılan `.dd/screen-tour` |
| `SCREEN_TOUR_WINDOW=1000x700` | Mac penceresinin boyutu; varsayılan 1280x800 |
| `SCREEN_TOUR_ONLY=ayarlar,koyu` | Mac turunda yalnız adı verilen bölümleri koşar |
| `SCREEN_TOUR_LANG=en` | Turu İngilizce koşar (iPhone, iPad, Mac); katalog yolunu betik iletir. Boşsa Türkçe |
| `--vault <ad>`, `SCREEN_TOUR_VAULT` | `Fixtures/vaults/<ad>` kasası; varsayılan `sample`. İngilizce içerik: `sample-en` |
| `SCREEN_TOUR_TREE=1` | Her görüntünün yanına erişilebilirlik ağacını `<çıktı>/agac/` altına yazar |

**Tablo, turun davranışını verir.**

| Konu | Davranış |
|---|---|
| Amaç | Tasarım işinde önce ve sonra karşılaştırması |
| Saat | Tur uygulama saatini örnek kasanın son gününe, `2026-09-27T09:41`, kendisi sabitler (`KENET_UITEST_CLOCK`, `HH:mm` ya da `YYYY-MM-DDTHH:mm`). Tarih tek yerde durur: `ScreenTourDriver.tourDay`. Yalnız DEBUG ve UI test kasasıyla çalışır; `LocalDay` varsayılanları da bu saati kullanır |
| iPad mağaza kipi | `--store --pad` yatay koşuda ham PNG dik tamponla yazılır; betik `sips` ile döndürür, boyut denetimi 2752x2064 ölçer. Durum çubuğu tarihi `ScreenTourDriver.tourDay` gününe sabitlenir; "Kenet Test" uygulama adını gizlemek için simülatör koşu süresince tam ekran uygulama kipine alınır ve çıkışta geri çevrilir |
| iPhone | Tur uygulamayı örnek kasayla simülatörde gezer |
| iPad | Bölünmüş kabukta sekme yoktur. `UITestSupport` her sekme kimliğini kenar çubuğu satırına eşler: `tab.entities` → `sidebar.people` |
| iPad satırları | Kanban, zaman çizelgesi, proje, Konumlar, Özetler, Graph ve harita kendi satırından açılır |
| Açık ve koyu | iPhone ve iPad turu iki koşudur: önce açık görünüm, sonra `20-koyu-*` görüntüleri |
| Koyuya geçiş | Betik ikinci koşudan önce simülatörü `simctl ui appearance dark` ile koyuya alır. Neden: `XCUIDevice.appearance` simülatörü koyuya çevirmedi |
| Mac | Uygulama ayrı bir bundle kimliği ve geçici bir ev klasörü kullanır. Tur gerçek kasaya ve ayarlara dokunmaz |

**NOT:** Çıktı klasörünü depo dışında seç; Kasa ayar sayfası görüntüsü makine yolunu gösterebilir, görüntüleri depoya ve PR'a ekleme.

## CI

**Tablo CI işlerini, adımlarını ve tetiklerini gösterir. İş sınırları iş akışı dosyalarındaki `timeout-minutes` değerleridir.**

| İş | Runner | Adımlar | Ne zaman |
|---|---|---|---|
| Değişen dosyalar | Linux | Yalnız belge mi: `.github/scripts/ci-changes.py`. Ağaç daha önce sınandı mı: `.github/scripts/ci-tree-tested.py` | Her zaman |
| Biçim ve kurallar | Linux kabı, Swift 6.4 | `swift format lint`, dört denetim betiği (`check-docs.sh` kaynak–katalog denetimini de çalıştırır), görüntü tavanı denetimi (`check-snapshot-budget.sh`), CI betiklerinin testleri (`test-record-snapshots.py` hariç; CI onu koşmaz) | Her zaman; belge PR'ında da |
| Core (Linux) | Linux kabı, Swift 6.4 | `swift test` | Belge dışı her koşu; sınanmış ağaçta atlanır |
| Uygulama (macOS ve Core) | macOS | Core `swift test` yalnız Darwin dalı olan kümeler (tamamı Linux'ta), ölçek bütçesi, Mac testleri `TZ=UTC`, Mac testleri `TZ=Pacific/Auckland` (PR'da yalnız `timezone-suites.sh` kümeleri, `dev`'e itmede tam) | Belge dışı her koşu; sınanmış ağaçta atlanır. Ölçek bütçesi yalnız `dev` itmesinde koşar ve düşse de iş geçer. Tam Auckland kümesi ve ölçek bütçesi her gece `mac-nightly.yml` ile de koşar; gecelik iş aynı bütçeyi iPhone simülatöründe de ölçer (`SCALE_BUDGET` günlük satırı) |
| Uygulama (iPhone) | macOS | Derle, iPhone simülatörünü aç, birim testleri, iPhone görüntü kümeleri | Belge dışı her koşu; sınanmış ağaçta atlanır |
| Uygulama (iPhone arayüz) | macOS | Derle, iPhone simülatörünü aç, arayüz akışı (`KenetUITests`, `ui-audit-suites.sh` kümeleri hariç) | Belge dışı her koşu; sınanmış ağaçta atlanır |
| Uygulama (iPhone arayüz denetimi) | macOS | Derle, iPhone simülatörünü aç, iPhone'a özgü erişilebilirlik denetimi kümeleri (`.github/scripts/ui-audit-suites.sh --iphone`: adı `AccessibilityUITests` ya da `AuditUITests` ile biten sınıflar, iPad'in koştuğu ortak küme hariç); süre dengesi için `CloseDayUITests` ve `SettingsHubUITests` | Belge dışı her koşu; sınanmış ağaçta atlanır |
| Uygulama (iPad) | macOS | Derle, iPad simülatörünü aç, iPad görüntü kümeleri (`--pad`), iPad arayüz testleri (`ui-audit-suites.sh --shared`): ortak erişilebilirlik denetimi (`AccessibilityAuditUITests`, `PadPagesAuditUITests`, yatay) ve iPhone'da da koşan 6 vaka | Belge dışı her koşu; sınanmış ağaçta atlanır |
| ci | Linux | Bütün işlerin sonucu: `.github/scripts/ci-gate.py`. Hiçbir işi atlanmamış yeşil koşu `ci-tree-<ağaç>` işaretini yükler (5 gün) | PR'da her zaman; `dev`'e itmede koşu iptal edilmediyse |
| `testflight-check` (ayrı iş akışı, iki iş) | macOS | İmzasız arşiv ve paket denetimi: iOS işi `sh .github/scripts/testflight.sh --check`, Mac işi `--check --mac`. Yükleme yapmaz. Arşiv düşerse günlüğü yükler | `dev`'e her itmede; `KENET_CD_ON_PUSH` açıksa atlanır |
| `testflight` (ayrı iş akışı, CD) | macOS | İmzalı arşiv, aynı paket denetimi ve TestFlight yüklemesi: `testflight.sh --ci`. Platform girdisi `ios` (varsayılan) ya da `mac`. Ayrıntı: [CI'dan TestFlight (CD)](#cidan-testflight-cd) | Elle; `dev`'e itmede yalnız depo değişkeni `KENET_CD_ON_PUSH=true` ise |
| `mac-snapshots` (ayrı iş akışı) | macOS | Yalnız Mac görüntü kümeleri (`snapshot-suites.sh --mac`; adında `Duo` geçen küme hariç), `SNAPSHOT_TESTING_RECORD=never`. Kapı değildir; düşerse farkları `mac-snapshot-diffs` olarak yükler. Referanslar CI'da kaydedilir (`record-snapshots target=mac`) | Haftada bir (pazartesi 05:00 UTC) ve elle |
| `record-snapshots` (ayrı iş akışı) | macOS | `target` girdisi (`ios`, `mac`, `both`, `duo`) kayıt işlerini seçer: `record`, `pad`, `duo`, `mac`. Ayrıntı: aşağıdaki "Kayıt iş akışı" satırı | Elle |
| `release` (ayrı iş akışı) | Linux | `release.sh`: `VERSION` numarasıyla etiketi ve GitHub Release'i oluşturur. Akış [Dal ve sürüm akışı](#dal-ve-sürüm-akışı) bölümündedir | `main`'e itme; elle koşu her zaman kuru koşudur |
| `codeql` (ayrı iş akışı) | Linux ve macOS | CodeQL çözümlemesi: `actions` Linux'ta, `swift` macOS'ta | `main` PR'ı, `main` itmesi, pazartesi 04:17 UTC |

**Vaka süreleri.** Her iOS ve iPad test adımının ardından "Vaka süreleri" adımı koşar. Mac test adımlarında bu adım yoktur.

- `case-durations.py` xcresult paketindeki vaka sürelerini en uzun önce günlüğe ve iş özetine yazar.
- Adım ölçüm içindir; eşik koymaz ve test adımının sonucunu değiştirmez.
- Girdi tanınan şemada değilse (`testNodes` ya da "Test Case" düğümü yok) `::warning::` basar.
- Bu sayılar test kısaltma kararlarına girdi olur.

**Erişilebilirlik bulguları.** Arayüz testi adımı düşerse `a11y-issues.py` düşen vakaların "A11Y issue" satırlarını ve hata iletilerini günlüğe yazar. Kanıt, artifact yüklemesi düşse de günlükte kalır.

**macOS iş sayısı.** İş sınırı beklenen sürenin 1,3–1,7 katıdır; değer `ci.yml` içindedir.

| Koşu | macOS işi |
|---|---|
| `dev`'e açılan PR | 5 |
| `main` PR'ı | 6: CodeQL `swift` işiyle; ağaç sınandıysa 1 (yalnız CodeQL) |
| `dev` itmesi | 7: iki TestFlight denetimiyle (iOS ve Mac arşivi); ağaç PR'da sınandıysa 2 (iki denetim); yalnız belge değiştiyse 2 (iki denetim) |

**Varsayım:** GitHub aynı anda en çok beş macOS işi koşturur; fazlası sıra bekler.

### CI kuralları

| Konu | Kural |
|---|---|
| Action sürümü ve izin | İş akışı dış action'ı commit SHA'sıyla çağırır; satır sonundaki yorum sürümü yazar. Dependabot ikisini haftada bir günceller. İş akışları varsayılan olarak yalnız okur; yazma isteyen iş akışı `permissions` yazar. |
| Xcode | macOS işleri, `ios-build`, `testflight-check` ve `testflight` Xcode'u `.github/actions/xcode` eylemiyle seçer. Sürümü yalnız bu eylem seçer: Xcode 26.6, macOS 26 imajı. `record-snapshots.yml` PR gövdesi ve `mac-snapshots.yml` yorumu aynı sürümü sabit metinle yineler. Eylem sürümü günlüğe yazar; sürüm imajdan kalkarsa iş açık bir hatayla düşer. |
| İş bölme | Her `xcodebuild test-without-building` çağrısının kurulum ve ilk açılış için ~3–4 dk sabit maliyeti vardır. Bu yüzden bölme yalnız uzun test adımında kazandırır. iPhone arayüz testleri iki işe bölünür. Bölme ad kuralıyla yapılır (alt klasörler dahil); bölme süre dengesidir, anlam ayrımı değildir. Akış işi uzarsa küme `ui-audit-suites.sh` içindeki `balanced` listesine eklenir; üçüncü iş açılmaz, çünkü PR beş macOS işinin tamamını tutar. |
| Ortak denetim kümesi | `AccessibilityAuditUITests` ve `PadPagesAuditUITests` ekranları iPad'de bölünmüş kabukta denetler ve yalnız orada koşar. İkincisi Kanban, Zaman çizelgesi, Hedefler, Özetler, Graph, Harita ve Ara sayfalarını açar. Bölünmüş kabukta farklı davranan 5 vaka ile haftalık inceleme denetimi iki aygıtta da koşar: `ui-audit-suites.sh` içindeki `both` listesi. Adı kurala uymayan ve `balanced` listesinde olmayan kümeler akış işinde koşar. |
| Seçim testi | `test-ui-audit-suites.sh` üç adımın `run` bloğunu sahte depoda çalıştırır ve `xcodebuild`'e giden seçimi ölçer. iPhone denetimi: ortak küme dışındaki liste (`--iphone`, `-only-testing`). iPad: `--shared` listesi (ortak kümeler ve `both` vakaları). Akış: `KenetUITests` eksi tam liste (`-skip-testing`). Kendi listesi boşsa adım düşer. |
| Cihaz ailesi | Her iOS işi tek simülatör kullanır. Her iş kendi derlemesini yapar, simülatörü derlemeden sonra açar ve testleri derlemesiz koşar. Ortak başlangıç `.github/actions/ios-build` içindedir; `family` girdisi `iphone` ya da `ipad` alır. |
| Sıra | Arayüz testleri yeni açılmış simülatörde 2 kattan fazla yavaş koşar. İki arayüz işi de bu bedeli öder ve yine de kısadır. iPhone görüntü adımı önce uygulamayı simülatörden kaldırır: birim testlerinin bıraktığı durum görüntüleri kaydırır. Birim ve görüntü adımları bu yüzden tek `xcodebuild` çağrısında birleşmez. Süreç dili de farklıdır: görüntüler Türkçe çizilir, birim testleri simülatörün dilinde koşar. iPad işinde görüntüler erişilebilirlik denetiminden önce koşar: denetim aygıtı döndürür. Bir test adımı düşse de aynı simülatördeki sonraki adımlar koşar; Core düşse de Mac testleri koşar. |
| Yeniden deneme | iOS test adımları iki simülatör altyapı hatasında bir kez yeniden dener: "Unable to find a device matching the provided destination specifier" ve "hung before establishing connection". Betik aygıtın hazır olmasını bekler ve testi bir kez daha koşar: `.github/scripts/xcodebuild-retry.sh`. Bu hatalar test beklentilerinden kaynaklanmaz. Öteki her hata adımı düşürür. |
| Zaman aşımı | Adım sınırları `ci.yml` içindeki `timeout-minutes` değerleridir. Birim ve arayüz adımlarında test başına sınır 300 sn'dir (`-test-timeouts-enabled YES`). Sessiz asılma adımı öldürmek yerine test adıyla düşer. Mac testleri (UTC) adımı derleme dahil 25 dk sınırı taşır: yüklü runner'da 20 dk aşıldı (2026-12-15). |
| Önbellek | CI SwiftPM paket indirmelerini önbelleğe alır. iOS ve macOS işleri tek anahtarı paylaşır; anahtar `Packages/Core/Package.resolved` ve `project.yml` dosyalarından türer. Uygulama paketlerinin kilit dosyası repoya girmez: proje üretilir. Bu yüzden `project.yml` SnapshotTesting'i tam sürümle sabitler. |
| Simülatör seçimi | iPhone kapısı (`.github/actions/ios-build`), kayıt betiği ve ekran turu aynı seçiciyi çağırır: `.github/scripts/pick-simulator.sh`. Seçici en eski kurulu iOS runtime'ındaki aygıtı kimliğiyle alır. iPad'de yalnız 13 inçlik tercih listesi sayılır. İmaj runtime değiştirirse seçici en eskiyi kendisi alır; kapı ve kayıt aynı runtime'ı kullanır. **Varsayım:** `macos-26` imajı iOS 26.2 ve 26.5 runtime'ı taşır (`pick-simulator.sh` ve `.github/actions/ios-build` açıklamaları); seçici bugün 26.2'yi alır. Sayıyı güncel koşu günlüğünden doğrula. |
| Referansların yetkili ortamı | iOS ve iPad referansları CI'da, Xcode satırındaki ortamda ve seçicinin aldığı runtime ile kaydedilir. Yerel simülatörün runtime'ı farklıysa yerel görüntü testi farklı çıkar; yerel kayıt commit edilmez. |
| Kayıt iş akışı | `record-snapshots` iş akışında `target=ios` iki iş açar. `record` işi iPhone kümelerini kaydeder: `record-screen-snapshots.sh`. `pad` işi iPad kümelerini kaydeder: `record-screen-snapshots.sh --pad`. Artifact'lar `screen-snapshot-references` ve `pad-snapshot-references` adını taşır. `target=mac` Mac işini açar; `both` üçünü de açar. |
| Erişilebilirlik muafiyeti | Denetimin kabul edilen bulgusu `AccessibilityAuditExemption.all` tablosunda tek satırdır: denetim türü, öğe (kimlik ya da katalog anahtarı) ve gerekçe. Aynı bileşen için var olan kalıp kullanılır; düzeltilmemiş gerçek bulgu `open: true` taşır. |
| Sonuç paketleri | Test adımı düşünce CI sonuç paketini yükler: `mac-test-results`, `ios-test-results`, `screen-snapshot-diffs`, `ui-flow-results`, `ui-audit-results`, `pad-snapshot-diffs`, `pad-a11y-results`. Haftalık iş akışı `mac-snapshot-diffs` yükler. İptal edilen koşu paket yüklemez. |

**Belge değişikliği.** Yalnız belge değiştiren PR'da ve `dev` itmesinde CI Core ve uygulama işlerini atlar. Belge yolları: `docs/**`, kökteki `*.md`, `LICENSE`.

- Kararı `.github/scripts/ci-changes.py` verir; bilinmeyen her yol koddur.
- `dev` itmesinde belge atlaması için önceki `dev` commit'inin itme koşusu yeşil olmalıdır. Koşu düştüyse, iptal edildiyse ya da okunamadıysa her iş koşar.
- Zorunlu `ci` denetimi atlanan işi yalnız bu durumda ya da sınanmış ağaçta başarı sayar.
- Düşen ya da iptal olan işi hiçbir zaman başarı saymaz: `.github/scripts/ci-gate.py`.

**Sınanmış ağaç.** Aynı ağaç daha önce tam ve yeşil sınandıysa CI ağır işleri atlar.

| Durum | Koşan işler |
|---|---|
| Squash sonrası `dev` itmesi, PR güncelken | Değişen dosyalar, Biçim ve kurallar |
| `dev`'den `main`'e sürüm PR'ı, `main` `dev`'in atasıyken | Değişen dosyalar, Biçim ve kurallar |
| İşaret yok ya da okunamadı | Hepsi |

- İşareti `ci` işi kapıdan sonra yükler; yalnız hiçbir işi atlanmamış yeşil koşu yükler.
- Yalnız bu deponun dalından gelen `ci.yml` koşusunun, süresi dolmamış (5 gün) işareti sayılır.
- Ağaç kimliği kaynağı, testleri ve iş akışını kapsar; runner imajındaki kayma kapsanmaz.
- Tam koşu zorlamak için işareti sil: `gh api -X DELETE repos/<sahip>/<depo>/actions/artifacts/<kimlik>`.
- Geri alma: bu değişikliğin `dev` commit'ini `git revert` ile geri al.

**İptal kuralı:** Art arda birleştirmede `concurrency` önceki `dev` koşusunu iptal eder.

- `ci` işi iptal edilen `dev` koşusunda koşmaz; commit kırmızı yerine gri görünür.
- Ruleset `dev` itmesini denetlemez; son koşu ağacın tamamını sınar ya da ağacın sınandığını işaretten okur.
- Belge itmesi önceki yeşil koşuya dayanır.
- PR'da `ci` her zaman koşar: iptal edilen PR koşusu kırmızı kalır ve birleşme kapısı kapanır.

### iOS test asılması

**Tablo iOS birim testleri asılınca toplanan teşhis verisini gösterir.**

| Veri | Yer |
|---|---|
| Başlayıp bitmeyen test | `ios-test-diagnostics/xcodebuild.log`, günlüğün sonu |
| Süreç yığın örnekleri | CI örnekleri 12. dakikada alır: `.github/scripts/ios-test-diagnostics.sh` |
| Sonuç paketi | `IOSTests.xcresult` |

CI'da iOS birim testleri adımı asılı kalabilir. **Varsayım:** kök neden belli değildir. Adımın kendi zaman aşımı 20 dk'dır.

- Adım düşünce ya da süre dolunca CI `ios-test-results` paketini yükler.
- Simülatör derlemeden sonra açılır ve ayrı adım hazır olmasını bekler.
- Adım süreleri asılmanın açılışta mı testte mi olduğunu gösterir.

## Cihaza kurulum ve TestFlight

**Şema, imza hazırlığından üç kurulum yoluna kadar olan akışı gösterir.**

```mermaid
flowchart TD
  A[Local.xcconfig oluştur] --> B[xcodegen generate]
  B --> C{Hedef}
  C -->|iPhone, geliştirme| D[Xcode: Kenet_iOS, Çalıştır]
  C -->|iPhone, TestFlight| E[testflight.sh]
  C -->|Mac| F[install-mac.sh]
  E --> G[App Store Connect dahili test]
  F --> H["Applications klasöründe Kenet.app"]
```

1. Yerel imza dosyasını oluştur: `cp Config/Local.xcconfig.example Config/Local.xcconfig`. Dosyada `XXXXXXXXXX` yerine kendi takım kimliğini yaz. Takım kimliği repoya girmez; dosya `.gitignore`'dadır.
2. Projeyi üret: `xcodegen generate`. Bundle kimliği `project.yml` içindeki `APP_BUNDLE_IDENTIFIER` değeridir. Xcode takımı yerel dosyadan okur. XcodeGen projeyi yeniden üretince takım seçimi kaybolmaz.

   **DİKKAT:** Xcode'da takımı elle seçme; Xcode seçimi `Kenet.xcodeproj` içine yazar ve XcodeGen seçimi siler.

3. Cihaza kur. `Kenet_iOS` şemasını seç. Hedef olarak iPhone'u seç. Çalıştır'a bas. Xcode imzalamayı otomatik yapar.
4. TestFlight'a yükle: `dev` dalında `sh .github/scripts/testflight.sh` komutunu çalıştır.

   | Seçenek | Ne yapar |
   |---|---|
   | Seçeneksiz | Arşivler, özeti gösterir, onay gelince yükler |
   | `--yes` | Onay sormadan yükler |
   | `--check` | İmzasız arşivler ve yalnız denetler; yükleme yok |
   | `--mac` | Mac uygulamasını (`Kenet_macOS`) arşivler ve yükler; `--check` ya da `--ci` ile birleşir |
   | `--store` | Mağaza yapısı: `main`'den arşivler, "yalnız dahili test" işareti olmadan yükler; `--mac` ve `--yes` ile birleşir, `--check` ve `--ci` ile birleşmez |
   | `--ci` | CI'da API anahtarıyla onaysız yükler; `--keychain`, `--api-key`, `--api-key-id`, `--api-issuer` ister; `--check` ile birleşmez; "CI'dan TestFlight (CD)" bölümü |

   | Konu | Bilgi |
   |---|---|
   | Temiz kopya | Betik HEAD'i geçici bir kopyaya çıkarır ve arşivi oradan alır. Xcode'un çalışma klasöründe yeniden yazdığı dosyalar yapıya girmez |
   | Paket denetimi | Kimlik, sürüm, yapı numarası ve belge paylaşımı anahtarları |
   | Koşullar | Yerel `dev`, `origin/dev` ile aynıdır; Xcode'da aynı Apple hesabıyla oturum açıktır |
   | `dev` itmesi | `.github/workflows/testflight-check.yml` aynı `--check` denetimini koşar ve yükleme yapmaz |
   | Mağaza arşivi | `main` dalında `sh .github/scripts/testflight.sh --store`, Mac için `--store --mac`. TestFlight yapısı dahili test işaretlidir ve App Store sürümüne bağlanamaz. Arşivi yereldeki güncel Xcode (27.x) alır; CI kendi Xcode'uyla yalnız `--check` koşar |
   | Yayın biçimi | İki platformun sürümünde App Store Connect'te "Manually release this version" seçilir (`releaseType: MANUAL`). İkisi de onaylanınca iOS ve Mac birlikte yayına alınır |
   | Aynı commit | Yapı numarası commit zamanıdır; aynı commit'ten ikinci yükleme reddedilir. Sürüm birleşmesinin commit'i yenidir: mağaza yapısını ondan bir kez al |
   | Elle yol | `Kenet_iOS` şeması, hedef "Any iOS Device", Product → Archive, Organizer'da Distribute App → TestFlight Internal Only |

   **DİKKAT:** Elle yolda Xcode'un değiştirdiği dosyalar arşive girer; önce `git status` çıktısının temiz olduğunu denetle.

5. Mac'i TestFlight'a yükle: `dev` dalında `sh .github/scripts/testflight.sh --mac`.

   | Konu | Bilgi |
   |---|---|
   | Betiğin işi | `Kenet_macOS` şemasını Mac App Store paketi olarak arşivler ve aynı hesapla yükler |
   | Paket denetimi | İmzalı pakette App Sandbox ve iCloud kapsayıcı yetkisi |
   | Hazırlık | Bir kez yapıldı: uygulama kaydında macOS platformu ve takımda en az bir kayıtlı Mac. Kayıtlı Mac yoksa arşiv "Your team has no devices" hatasıyla durur |
   | Sertifika | Xcode "Mac Installer Distribution" sertifikasını otomatik imzada kendisi oluşturur |
   | `dev` itmesi | `testflight-check.yml` Mac arşivini de imzasız denetler |

6. Mac'e doğrudan kur (geliştirme makinesi): `sh .github/scripts/install-mac.sh`.

   | Konu | Bilgi |
   |---|---|
   | Derleme | Betik HEAD'i geçici bir kopyaya çıkarır ve Release derler |
   | Denetim | Kimlik, sürüm ve imza |
   | Kurulum | Betik uygulamayı `/Applications/Kenet.app` olarak kopyalar |
   | Durma koşulları | Kenet açıksa betik durur. `/Applications/Kenet.app` başka bir uygulamaysa da betik durur |
   | Sınır | Kurulum geliştirici imzalıdır ve yalnız derlendiği Mac'te çalışır; başka Mac'e TestFlight yolu kullanılır |

## CI'dan TestFlight (CD)

**Şema, gizli değerlerden TestFlight yüklemesine kadar olan CI yolunu gösterir.**

```mermaid
flowchart LR
  A[GitHub ortam sırları] --> B[Geçici anahtar zinciri ve .p8]
  B --> C["testflight.sh --ci"]
  C --> D[İmzalı arşiv ve paket denetimi]
  D --> E[App Store Connect dahili test]
```

`.github/workflows/testflight.yml` yerel yolu CI'da koşar: `testflight.sh --ci`.

- Betik aynı denetimleri yapar ve aynı dışa aktarma ayarıyla yükler.
- Betik Xcode hesabının yerine App Store Connect API anahtarını kullanır.
- Betik takım kimliğini anahtar zincirindeki Apple Distribution kimliğinden okur.
- Repoya ve günlüğe kimlik yazılmaz.

**Tablo, iş akışının beklediği Secrets değerlerini ve kaynaklarını verir.** <!-- sır değil -->

| Secret | İçerik | Kaynak <!-- sır değil --> |
|---|---|---|
| `ASC_KEY_ID` | API anahtarının kimliği, 10 karakter | App Store Connect, anahtar satırı |
| `ASC_ISSUER_ID` | Yayıncı kimliği, UUID | App Store Connect, anahtar tablosunun üstü |
| `ASC_KEY_P8` | `AuthKey_<kimlik>.p8` dosyası, base64 | Anahtar oluşunca bir kez indirilir |
| `DIST_CERT_P12` | Apple Distribution ve Apple Development kimlikleri, tek `.p12`, base64 | Anahtar Zinciri Erişimi, dışa aktarma |
| `DIST_CERT_PASSWORD` | `.p12` parolası | Dışa aktarırken sen seçersin <!-- sır değil --> |

**Yeniden kurulum.** Kurulum bir kez yapıldı; sırlar `testflight` ortamındadır ve ortam yalnız `dev` dalına açıktır. Yeniden kurmak gerekirse: <!-- sır değil -->

1. App Store Connect → Users and Access → Integrations → Team Keys altında anahtar oluştur. Erişim App Manager olsun; `.p8` dosyasını indir.
2. Anahtar Zinciri Erişimi'nde "Apple Distribution" ve "Apple Development" kimliklerini birlikte tek `.p12` olarak dışa aktar.
3. Değerleri yaz: `gh secret set <ad> --env testflight`; `.p8` ve `.p12` için girdiyi `base64 -i <dosya>` ile ver. <!-- sır değil -->
4. `.p8` ve `.p12` dosyalarını parola yöneticisine taşı ve diskten sil.
5. Koşuyu başlat: `gh workflow run testflight.yml --ref dev -f notes='<not>'`. Mac için `-f platform=mac` ekle.
6. İtmede yükleme isteğe bağlıdır: `gh variable set KENET_CD_ON_PUSH --body true`. Açıkken `testflight-check` atlanır.

**NOT:** `.p12` içinde Apple Development yoksa Xcode her koşuda yeni bir geliştirme sertifikası oluşturabilir. Betik bu durumda uyarı yazar.

**Tablo, CD'nin sınırlarını ve bakımını verir.**

| Konu | Bilgi |
|---|---|
| Dal | Yalnız `dev`. Betik başka dalı ve `origin/dev` geçmişinde olmayan commit'i reddeder |
| Platform | Girdi `ios` (varsayılan) ya da `mac`. `mac`, `--mac` ile `Kenet_macOS` arşivini Mac App Store paketi olarak yükler |
| Kimlik bilgisi | İş akışı geçici anahtar zinciri ve API anahtarı kurar |
| Kuyruk | Aynı anda tek yükleme. Yükleme yarıda kesilmez; bekleyen koşu yenisi gelince iptal olur |
| Yapı numarası | Commit'in UTC işlenme zamanı. Aynı commit'ten ikinci yükleme reddedilir |
| Sertifika süresi | Apple Distribution bir yıl geçerlidir. Yenileyince `DIST_CERT_P12` ve `DIST_CERT_PASSWORD` değerlerini güncelle <!-- sır değil --> |
| API anahtarı | Süresi dolmaz. Sızarsa App Store Connect'te iptal et ve yenisini yaz. İki adımlı doğrulama istemez |
| Düşen koşu | `testflight-logs` artifact'ı arşiv ve yükleme günlüğünü taşır. Takım, anahtar ve yayıncı kimliği günlükte yer tutucuyla değişir |

## Yapı numarası

**Şema, sürüm ve yapı numarasının kaynağını gösterir.**

```mermaid
flowchart LR
  A[VERSION dosyası] --> C[Sürümü yaz adımı]
  B["HEAD commit zamanı, UTC"] --> D[build-number.sh] --> C
  C --> E[Info.plist: CFBundleShortVersionString]
  C --> F[Info.plist: CFBundleVersion]
```

**Tablo, yapı numarasının durumlara göre değerini verir.**

| Durum | Sonuç |
|---|---|
| Biçim | `YYAAGG.SSDDss`: HEAD commit'inin UTC işlenme zamanı. Örnek `261111.153012` = 2026-11-11 15:30:12 UTC |
| Baştaki sıfır | İkinci parçanın baştaki sıfırları atılır: `000501` → `501` |
| Git var, sığ kopya dahil | Derleme numarayı üretir; iOS, Mac, widget ve paylaşım uzantısı aynı numarayı alır |
| Git yok | Numara `1` kalır ve derleme uyarı verir; o yapıyı yükleme |
| Aynı sürümde aynı numara | App Store Connect ikinci yüklemeyi kabul etmez; yeni yükleme için en az bir yeni commit gerekir |
| `main` ve `dev` | Sürüm birleşmesi kendi zamanını alır; sonraki `dev` commit'leri daha büyük numara alır |
| İş dalı | Squash commit'i yeni zaman alır; arşivi `dev` ya da `main` üzerinden al |

`CFBundleVersion` yapı numarasını elle yazma. Sürüm numarası kökteki `VERSION` dosyasından gelir. Gerekçe [Kararlar](decisions.md) belgesinin 2026-11-11 satırındadır.

## Dal ve sürüm akışı

Dal ve sürüm kurallarını [Ajan kuralları](../AGENTS.md#git-kuralları) verir; bu bölüm akışı ve geçmişi gösterir.

**Şema, her dalın kaynağını ve birleşme yolunu gösterir.**

```mermaid
gitGraph
  commit id: "sürüm"
  branch dev
  checkout dev
  commit id: "dev"
  branch feat/ornek
  checkout feat/ornek
  commit id: "iş"
  commit id: "düzeltme"
  checkout dev
  commit id: "squash: feat/ornek"
  checkout main
  merge dev id: "sürüm PR'ı" tag: "vX.Y.Z"
  branch hotfix/ornek
  checkout hotfix/ornek
  commit id: "acil düzeltme"
  checkout main
  merge hotfix/ornek id: "hotfix PR'ı"
  checkout dev
  merge main id: "geri birleştirme"
```

**Şema, sürüm PR'ından GitHub Release'e kadar olan yolu gösterir.**

```mermaid
flowchart TD
  A["dev'e PR ile VERSION'ı yükselt"] --> B["dev'den main'e sürüm PR'ı aç"]
  B --> C["PR'ı merge commit ile birleştir"]
  C --> D["release.yml çalışır"]
  D --> E["release.sh VERSION numarasını okur"]
  E --> F{"vX.Y.Z etiketi var mı?"}
  F -- Hayır --> G["Etiketi ve GitHub Release'i oluştur"]
  F -- "Evet, aynı commit" --> H["Atla"]
  F -- "Evet, başka commit" --> I["Uyar: VERSION yükselmedi"]
```

**Tablo, `v1.0.0` ve öncesinin numaralarını verir.** Sonraki sürümlerin tarihi [Yol haritası](roadmap.md) durum tablosundadır.

| Durum | Numara | Örnek |
|---|---|---|
| İlk sürüm | `v0.9.0` | 2026-10-07'de `main`'e çıktı |
| `v0.9.0` ile `v1.0.0` arası | `0.9.<yama>` | Aşama numarası sürüme girmez; `main`'e çıkan düzeltme `v0.9.1` olur |
| İlk mağaza yayını | `v1.0.0` | `main`'e çıktı 2026-12-07; iOS'ta yayımlandı |

## Betik envanteri

**Tablo, `.github/scripts/` altındaki betikleri, işini ve koştuğu yeri verir.**

| Betik | Ne yapar | Nerede koşar |
|---|---|---|
| `a11y-issues.py` | Düşen arayüz vakalarının "A11Y issue" satırlarını xcresult paketinden günlüğe yazar | CI: iPhone arayüz, iPhone arayüz denetimi ve iPad işleri, test adımı düşünce |
| `build-number.sh` | Yapı numarasını HEAD commit zamanından üretir | Derleme: `project.yml` "Sürümü yaz" adımı; `testflight.sh` |
| `case-durations.py` | xcresult paketindeki vaka sürelerini en uzun önce yazar | CI: her iOS ve iPad test adımının ardından |
| `check-catalog-keys.py` | Koddaki sabit arayüz metninin String Catalog'da olduğunu denetler | `check-docs.sh` çağırır; CI "Biçim ve kurallar" |
| `check-core-imports.sh` | `Core` içindeki yasak import'ları arar | CI "Biçim ve kurallar"; elle |
| `check-doc-locations.sh` | `.md` dosyalarının yerini denetler | CI "Biçim ve kurallar"; elle |
| `check-docs.sh` | Belge biçimini denetler; kapsam [Denetim betikleri](#denetim-betikleri) tablosundadır | CI "Biçim ve kurallar"; elle |
| `check-frontmatter-yaml.rb` | Frontmatter fixture'larını bağımsız YAML okuyucularıyla karşılaştırır | Elle; CI koşmaz |
| `check-snapshot-budget.sh` | Görüntü referansı tavanını denetler: dosya sayısı ve toplam boyut | CI "Biçim ve kurallar"; elle |
| `check-team-id.sh` | Belgelerde gerçek takım kimliği arar | CI "Biçim ve kurallar"; elle |
| `ci-changes.py` | Değişen dosyaların tamamı belge mi, onu söyler | CI "Değişen dosyalar" |
| `ci-gate.py` | Zorunlu `ci` denetiminin kararını verir | CI `ci` işi |
| `ci-tree-tested.py` | Ağaç daha önce tam ve yeşil sınandı mı, işaret artifact'ından söyler | CI "Değişen dosyalar" |
| `install-mac.sh` | Mac uygulamasını temiz kopyadan Release derler ve `/Applications` altına kurar | Elle |
| `ios-test-diagnostics.sh` | Asılan iOS test adımının süreç ve yığın örneklerini toplar | CI: iPhone işi, birim testleri adımı |
| `pick-simulator.sh` | En eski kurulu iOS runtime'ındaki aygıtı kimliğiyle seçer | `.github/actions/ios-build`, `record-screen-snapshots.sh`, `screen-tour.sh`; elle |
| `record-screen-snapshots.sh` | iOS görüntü kümelerini koşar; eşleşmeyen referansı yazar ya da doğrular | CI `record-snapshots` iş akışı; elle (inceleme) |
| `release.sh` | `VERSION` numarasıyla etiketi ve GitHub Release'i oluşturur | CI `release` iş akışı |
| `render-app-icon.swift` | Uygulama simgesinin SVG ve PNG dosyalarını koddan üretir | Elle |
| `screen-tour.sh` | Uygulamayı örnek kasayla gezer ve her ekranın PNG'sini yazar | Elle; CI koşmaz |
| `snapshot-suites.sh` | Görüntü test kümelerini listeler: iOS, `--mac`, `--duo`, `--pad` | CI: iPhone, iPad ve macOS işleri, `mac-snapshots`, `record-snapshots`; kayıt betiği |
| `test-<betik>.py`, `test-<betik>.sh` | Aynı adlı betiğin testi. `test-ci-gate.py` iş akışının betiğe bağlanışını, `test-ui-audit-suites.sh` `ci.yml` denetim adımlarını da sınar | CI "Biçim ve kurallar" |
| `test-record-snapshots.py` | Mac kayıt iş akışını sahte `xcodebuild` ile sınar | Elle; CI koşmaz |
| `testflight.sh` | Temiz kopyadan arşivler, paketi denetler ve TestFlight'a ya da (`--store`) mağazaya yükler | CI `testflight-check` ve `testflight` iş akışları; elle |
| `timezone-suites.sh` | Saat dilimine duyarlı test kümelerini listeler | CI: macOS işi, PR'daki `TZ=Pacific/Auckland` koşusu |
| `ui-audit-suites.sh` | Erişilebilirlik denetimi kümelerini ve süre dengesiyle taşınan kümeleri listeler: kipsiz, `--iphone`, `--shared` | CI: iPhone arayüz, iPhone arayüz denetimi ve iPad işleri |
| `xcodebuild-retry.sh` | iOS test adımını bilinen simülatör altyapı hatasında bir kez yeniden dener | CI: iPhone, iPhone arayüz, iPhone arayüz denetimi ve iPad işleri |

`test-` öneki yalnız betik testlerine ayrılmıştır; `test-*.py` ve `test-*.sh` yalnız testleri seçer. Yeni betik eklersen bu tabloya satır ekle.

### Denetim betikleri

**Tablo, denetim betiklerinin kapsamını verir.**

| Denetim betiği | Ne denetler |
|---|---|
| `.github/scripts/check-docs.sh` | Karar tablosu, README belge tablosu, roadmap kutu sayıları; çeviri tamlığı ve katalog biçimi (`App/Resources/*.xcstrings`); koddaki sabit metinlerin katalogda olması (`check-catalog-keys.py`); uzun cümle tavanı; sır kalıpları |
| `.github/scripts/check-doc-locations.sh` | `.md` yeri: yalnız `docs/`, `Fixtures/` ve kökteki `README.md`, `AGENTS.md`, `CLAUDE.md` |
| `.github/scripts/check-core-imports.sh` | `Core` içindeki yasak import'lar |
| `.github/scripts/check-team-id.sh` | Belgelerdeki gerçek takım kimliği |
| `.github/scripts/check-snapshot-budget.sh` | Görüntü referansı tavanı: `__Snapshots__` altındaki PNG sayısı ve toplam boyutu |
| `.github/scripts/check-frontmatter-yaml.rb` | Frontmatter fixture'larını bağımsız YAML okuyucularıyla karşılaştırır; CI koşmaz, elle çalışır |

CI ilk beş betiği "Biçim ve kurallar" işinde çalıştırır.

## İlgili belgeler

- [Mimari](architecture.md): katmanlar, veri yolları ve proje ayarları.
- [Örnek dosyalar](fixtures.md): test verisi.
- [Kararlar](decisions.md): gerekçeler.
- [Ajan kuralları](../AGENTS.md): dal, sürüm ve commit kuralları.
