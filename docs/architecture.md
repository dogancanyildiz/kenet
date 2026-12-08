# Mimari

**Amaç:** Bu belge uygulamanın katmanlarını, veri yollarını ve teknik kurallarını tanımlar.

**Kapsam:**

- Katmanlar, modüller ve proje ayarları.
- Yazma, okuma, dosya koordinasyonu ve indeks.
- Eşitleme, widget, platform düzeni ve taşınabilirlik.

## Teknoloji yığını

**Tablo her katman için seçilen teknolojiyi gösterir.**

| Katman | Seçim |
|---|---|
| Arayüz | SwiftUI, tek projeden iOS ve macOS |
| Çekirdek | `Core` Swift paketi; Apple arayüz ve sistem çerçevelerine bağımsız |
| Veri | Markdown dosyaları; gerçek kaynak |
| İndeks | SQLite, GRDB, FTS5 |
| Eşitleme | iCloud Drive, uygulamanın kendi kapsayıcısı (`Documents/Kenet`): [Kasa konumu](#kasa-konumu). İki cihaz denemesi 2026-12-08'de geçti. Çakışan sürüm çözümleme açıktır: `roadmap.md` Y30 |
| Widget | WidgetKit, yalnız iOS: `KenetWidgets` hedefi. Zincir, kilit ekranı ve hızlı giriş widget'ı ile Denetim Merkezi kontrolü. Veriyi App Group'taki anlık görüntüden okur. iCloud kasasında açık evet/hayır hedefini kendi sürecinde işaretler |
| Paylaşım uzantısı | Share extension, yalnız iOS: `KenetShare` hedefi. Paylaşılan metni ya da sayfa bağlantısını olay olarak ekler |
| Sistem girişleri | App Intents: Kısayollar ve Siri |
| Takvim | EventKit: okuma; kullanıcı isteğiyle etkinlik ekleme, düzenleme ve silme |
| Konum | CoreLocation; harita için MapKit |
| Bildirim ve kilit | UserNotifications, LocalAuthentication |
| Rehber | ContactsUI kişi seçicisi, yalnız iOS. Uygulama rehber izni istemez |
| Günlük önerileri | JournalingSuggestions seçicisi, yalnız iPhone; kapıyı çalışma anındaki cihaz türü tutar. Simülatör ve Mac derlemesi kodu `canImport` ile dışarıda bırakır. Seçici ayrı süreçtir; uygulama yalnız seçilen öneriyi alır (`DiarySuggestionsService`) |
| Yerelleştirme | String Catalog: tr, en |

## Modül düzeni

**Şema depo klasörlerini ve aralarındaki bağımlılığı gösterir.**

```mermaid
flowchart TD
  subgraph AppKatmani["App: iOS ve macOS uygulaması"]
    Screens["Screens: ekranlar"]
    Model["Model: ekran modelleri, IndexStore, okuma modeli"]
    Services["Services: sistem servisleri, SystemFileCoordination"]
    Intents["Intents: Kısayollar"]
    Navigation["Navigation: platform gezinmesi"]
    Mac["Mac: Mac'e özgü parçalar"]
    Design["Design: ortak bileşenler"]
  end
  subgraph CoreKatmani["Packages/Core: Apple'a bağımsız Swift paketi"]
    VaultStore["VaultStore: yazma kapısı"]
    VaultIndex["VaultIndex: SQLite indeksi ve sorgular"]
    VaultFormat["VaultFormat: ayrıştırıcı, yazıcı, modeller"]
    Saf["Saf hedefler: EntityRecognition, DateParsing, GoalTracking, Summaries, ForceLayout"]
  end
  Fixtures["Fixtures: örnek kasalar ve beklenen çıktılar"]
  subgraph TestKatmani["Tests"]
    KenetTests["KenetTests: uygulama birim ve ekran görüntüsü testleri"]
    KenetUITests["KenetUITests: iOS duman testi ve erişilebilirlik"]
    KenetMacUITests["KenetMacUITests: Mac ekran turu"]
  end
  Widgets["Widgets: WidgetKit uzantısı, yalnız iOS"]
  Shared["Widgets/Shared: anlık görüntü biçimi ve widget görünümleri"]
  ShareExt["ShareExtension: paylaşım uzantısı, yalnız iOS"]
  EntryWriting["Shared: olay yazıcısı ve paylaşım kuyruğu"]
  AppKatmani --> CoreKatmani
  AppKatmani -- derler --> Shared
  Widgets -- derler --> Shared
  AppKatmani -- derler --> EntryWriting
  ShareExt -- derler --> EntryWriting
  EntryWriting --> CoreKatmani
  TestKatmani --> AppKatmani
  CoreKatmani -. paket testleri okur .-> Fixtures
  TestKatmani -. okur .-> Fixtures
```

Klasör ağacının tek kaynağı [Ajan kuralları](../AGENTS.md#dizin-yapısı) belgesindeki "Dizin yapısı" bölümüdür.

## Proje ayarları

**Tablo proje ve paket ayarlarının kurallarını gösterir.**

| Konu | Kural |
|---|---|
| Proje üretimi | `project.yml` projeyi tanımlar. XcodeGen `Kenet.xcodeproj` dosyasını üretir. Git `Kenet.xcodeproj` dosyasını izlemez |
| Hedef ve şema | Tek `Kenet` hedefi iOS ve macOS için iki şema üretir. Hedef kaynakları `App/`, `Widgets/Shared`, `Shared` ve `ShareExtension/Form` klasörlerinden alır. Proje `Core` paketini yerel yoldan bağlar. iOS uygulaması `KenetWidgets` ve `KenetShare` uzantılarını gömer; Mac uygulaması gömmez |
| Kimlikler | Değerler [Ajan kuralları](../AGENTS.md#proje-özeti) tablosundadır; üçü kalıcıdır ve iOS ile Mac'te ortaktır. `project.yml` her değeri tek ayarda tutar: `APP_BUNDLE_IDENTIFIER`, `KENET_ICLOUD_CONTAINER`, `KENET_APP_GROUP`. Yetki dosyaları ve betikler bu ayarları okur |
| Kimliklerin eşitliği | Swift karşılığı `App/Support/AppIdentifiers.swift`. `ReleaseConfigurationTests` plist, yapı ayarı ve Swift tanımını eşit tutar. İstisna: `NSUbiquitousContainers` anahtarı kapsayıcı kimliğini düz metinle yineler, çünkü Xcode sözlük anahtarında ayar genişletmez <!-- sır değil --> |
| Kimlik sonekleri | Test hedefleri ve uzantılar sonek ekler: `.tests`, `.uitests`, `.widgets`, `.share`; test konağı `.testhost.widgets` ve `.testhost.share`. Kapsayıcı kimlikleri bundle kimliğinden türemez; betik bundle kimliğini değiştirse de kapsayıcı aynı kalır |
| Kimliklerin kullanımı | iCloud kimliğini kasa konumu ve iOS widget'ının işaretlemesi kullanır. App Group'u iOS'ta widget anlık görüntüsü ve paylaşım kuyruğu kullanır; Mac kullanmaz |
| Görünen ad | Kullanıcı Kenet adını görür: `CFBundleDisplayName`, `CFBundleName`. Hedef, modül ve iki platformun paketi de `Kenet` adını taşır: `Kenet.app` |
| Cihaz | iOS hedefi iPhone ve iPad içindir: `TARGETED_DEVICE_FAMILY: "1,2"`. iPhone dikey kilitlidir; iPad dört yöne döner; `testflight.sh` ikisini de denetler. iPad uygulaması Mac'te listelenmez (`SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD: NO`); Mac hedefi ayrıdır |
| Kabuk seçimi | `AdaptiveNavigation` iki boyut sınıfı da düzenliyse `MacNavigation`, öteki durumda `PhoneNavigation` seçer. Kapı cihaz türüne ve ekran boyuna bakmaz. Kabuk durumu tek `ShellNavigationState` nesnesidir; seçim, sheet'ler ve taslaklar kabuk değişiminde korunur. Duo dış ekranı yalnız dikeydir |
| İmza | Takım kimliği repoya girmez. `Config/Signing.xcconfig`, varsa izlenmeyen `Config/Local.xcconfig` dosyasını içerir. Örnek dosya: `Config/Local.xcconfig.example`. Dosya yoksa Xcode projeyi `CODE_SIGNING_ALLOWED=NO` ile imzasız derler |
| Yetki dosyaları | Her platformun kendi dosyası vardır; hepsi iCloud Documents ve App Group taşır. Mac dosyası ek olarak sandbox, seçilen dosyalar, uygulama kapsamlı yer imi (`.withSecurityScope`), takvim, konum ve giden bağlantı taşır. Giden bağlantıyı Harita'nın MapKit döşemeleri kullanır. Günlük önerileri yetkisi yalnız `Kenet-iOS.entitlements` içindedir |
| Ad hoc imza | Mac Debug ve DebugTest ad hoc imzalanır ve `Kenet-macOS-AdHoc.entitlements` kullanır: yalnız sandbox ve giden bağlantı. Ad hoc imza iCloud ve App Group taşıyamaz. Release, arşiv ve `install-mac.sh` tam dosyayla geliştirme imzası ister |
| Uzantı yetkileri | `KenetWidgets.entitlements` ve `KenetShare.entitlements` iOS uygulamasının dört iCloud ve App Group anahtarını taşır. Uygulamanın ve iki uzantının App ID'sinde iki yetenek de açık olmalıdır |
| Sürüm numarası | Derleme numarayı kök dizindeki `VERSION` dosyasından okur ve Info.plist'e yazar |
| Yapı numarası | Derleme `CFBundleVersion` değerini `.github/scripts/build-number.sh` ile üretir. Biçim ve durumlar: [Geliştirme](development.md#yapı-numarası) |
| Lisanslar | Uygulamaya bağlanan her uzak paketin LICENSE dosyası `App/Resources` altına olduğu gibi girer. Kullanıcı metni Ayarlar → Tanılama içinde okur. Test hedefinin paketleri bildirime girmez: `ThirdPartyLicenseTests` |
| Gizlilik bildirimi | `App/Resources/PrivacyInfo.xcprivacy` iki platformun paketine girer; izleme ve toplanan veri yoktur. Neden kodları: UserDefaults `CA92.1`; dosya zaman damgası `C617.1` (kapsayıcıdaki kasa) ve `3B52.1` (seçilen klasör). Widget ve paylaşım uzantısının kendi bildirimi yalnız `C617.1` taşır |
| Gizlilik: bildirim istemeyenler | StoreKit ve günlük önerileri seçicisi neden bildirimi istemez. Uygulama satın alma verisi saklamaz. Seçilen öneriden yalnız metni okur; fotoğraf ve video açmaz, hiçbir veri cihazdan çıkmaz |
| Gizlilik bildiriminin bakımı | Yeni bir API kümesi kullanan PR bildirimi aynı PR'da günceller. `ReleaseConfigurationTests` iki yönü de denetler |
| Şifreleme | Uygulama şifreleme kullanmaz, yalnız SHA-256 özeti alır. `ITSAppUsesNonExemptEncryption` değeri `NO` |
| Arayüz metinleri | `App/Resources/Localizable.xcstrings`. Kaynak dil Türkçe, çeviri İngilizce |

## Veri akışı

**Şema iki girişin dosyadan indekse, indeksten ekrana yolunu gösterir.**

```mermaid
flowchart LR
  Giris["Kullanıcı girişi"] --> Yaz["Core: satırı üretir, dosyaya yazar"]
  Yaz --> Guncelle["Core: değişen dosyayı ayrıştırır, indeksi günceller"]
  Dis["Dış değişiklik: iCloud, Obsidian"] --> Izleyici["Dosya izleyici"]
  Izleyici --> Yeniden["Core: değişen dosyayı yeniden indeksler"]
  Guncelle --> Ekran["Arayüz: indeksten okur, gösterir"]
  Yeniden --> Ekran
```

Yazma yönü her zaman dosyadan indekse doğrudur.

## Kasa konumu

**Şema kayıtlı kasa türünün açılışta nasıl çözüldüğünü gösterir.**

```mermaid
stateDiagram-v2
  state "Kayıtlı kasa türü" as Denetim
  state "Yerel: Documents/Vault" as Yerel
  state "iCloud: kapsayıcı/Documents/Kenet" as Bulut
  state "Seçilen klasör: güvenlik kapsamlı yer imi" as Secilen
  state "Erişim yok: yeniden dene veya kullanıcı seçimi" as Erisimsiz
  [*] --> Denetim
  Denetim --> Yerel: local veya eski varsayılan
  Denetim --> Bulut: icloud, hesap ve kapsayıcı var
  Denetim --> Secilen: selected veya eski yer imi
  Denetim --> Erisimsiz: kayıtlı konum açılamıyor
  Erisimsiz --> Denetim: yeniden dene
  Erisimsiz --> Yerel: bu cihazda devam et
```

| Tür | Kalıcı kayıt | Çözüm |
|---|---|---|
| Yerel | UserDefaults `vaultKind = local`; eski kayıtsız kasa da yereldir | Uygulamanın `Documents/Vault` klasörü |
| iCloud | UserDefaults `vaultKind = icloud`; yer imi tutulmaz | `UbiquityContainerProviding` her açılışta hesap ve kapsayıcıyı yeniden çözer. Gerçek sağlayıcı `ubiquityIdentityToken` ve `url(forUbiquityContainerIdentifier:)` çağrılarını ana aktör dışında yapar. Kök `<kapsayıcı>/Documents/Kenet` olur. <!-- sır değil --> |
| Seçilen klasör | `vaultKind = selected` ve güvenlik kapsamlı yer imi | Bayat yer imi yenilenir; erişilemeyen kasa yerine başka kasa açılmaz. Bozuk yer imi temizlendiğinde kayıp bayrağı sonraki açılışta yerel kasaya geçişi engeller. |

Uygulama var olan yerel ya da seçilen kasayı önce açar ve indeksler. Taşıma sorusunu ancak sonra değerlendirir; soru ana ekranın üstünde sheet olarak görünür. Test süreçlerinde varsayılan kapsayıcı sağlayıcısı `nil` döner; iCloud testleri sahte sağlayıcı verir.

**Tablo iCloud kasasının açılış durumlarını gösterir.**

| Durum | Davranış |
|---|---|
| İlk açılış, iCloud var | İlk seçenek iCloud'dur; yerel kasa ve klasör seçimi de vardır |
| Kapsayıcıda `.app/vault.json` ya da `.app/.vault.json.icloud` var | Mevcut kasadır (`CloudVaultMarker`). Uygulama indirme ister ve `vault.json` için en çok 20 sn bekler |
| 20 sn doldu | "Kasa iCloud’dan iniyor" hatası görünür. Uygulama hiçbir şey oluşturmaz, taşımaz ya da kaydetmez |
| iCloud yok | iCloud seçeneği görünmez. Kayıtlı tür iCloud ise erişim ekranı görünür; tür ve dosyalar korunur |
| iCloud var, `Kenet` klasörü açılmıyor | Ekran "iCloud’daki kasaya erişilemiyor" der. Yerel kasa yalnız kullanıcı açıkça seçince açılır |
| Mac ad hoc imza | Kapsayıcı yetkisi yoktur; yerel akış çalışır |

`NSUbiquitousContainers` tanımı `project.yml` info özelliklerindedir. Dosyalar'daki yol iCloud Drive → Kenet → Kenet'tir.

**Şema yerel kasanın kullanıcı onayıyla taşınmasını gösterir.**

```mermaid
flowchart TD
  Ac["Yerel kasayı aç ve indeksle"] --> Soru["Sonra iCloud varsa bir kez sor; Ayarlar'dan da başlat"] --> Karar{Kullanıcı seçimi}
  Karar -->|Bu cihazda kal| Yerel["Yerel kasayı aç; tekrar sorma"]
  Karar -->|Taşı| Sira["Uygulama yazma sırasını bekle; kaynak ve hedefi koordine et"]
  Sira --> Kopya["Documents/.Kenet-tasima-UUID klasörüne kopyala"]
  Kopya --> Dogrula["Yollar, dosya sayısı, baytlar ve içerik özetlerini doğrula"]
  Dogrula --> Var{Kenet var mı}
  Var -->|Hayır| Ad["Geçici klasörü Kenet olarak yeniden adlandır"]
  Var -->|Evet| Yan["Kenet-cihaz adı; çakışırsa -2; mevcut Kenet açılır"]
  Ad --> Kayit["Türü iCloud yap; yeni yolun indeksini kur"]
  Yan --> Kayit
  Kopya -->|Uygulama kapanırsa| Temizle["Sonraki açılışta yalnız kaydedilmiş geçici klasörü temizle; yeniden sor"]
```

**Tablo taşımanın güvenlik kurallarını gösterir.**

| Kural | Ayrıntı |
|---|---|
| Kaynak | Taşıma kaynak dosyaları silmez ve kasaları birleştirmez |
| Doğrulama | Gizli dosyalar, Markdown dışı içerik ve boş klasörler de denetlenir; kaynak yeniden ölçülür |
| Ret | Sembolik bağlantı ya da `.icloud` yer tutucusu varsa taşıma durur. Taşıma var olan hedefin üzerine yazmaz; tanınmayan `Kenet` klasörü hata verir |
| Var olan kasa | Yer tutucu taşıyan `Kenet` de kasadır: uygulama önce indirir, sonra yerel kopyayı yanına koyar |
| Cihaz adı | iOS genel adı verir: "iPhone", "iPad". İkinci iPhone'un kopyası `Kenet-iPhone-2` olur |
| Geçici klasör | Uygulama yalnız kendi geçici klasörünü siler. Hatadan sonra "Vazgeç" ya da "Bu cihazda devam et" seçilince hemen siler |
| Bildirim | Kopyalanan ve açılan kasa farklıysa uygulama iki yolu bildirir; Ayarlar korunan yerel kasayı da gösterir |
| Seçilen klasör | Yer imiyle seçilen kasaya taşıma sorusu sorulmaz |

## Dosya izleyici

İzleyicinin kaynağı platforma göre değişir. Mac'te kasa kökü için tek bir FSEvents akışı dosya düzeyinde olay verir. iPhone'da FSEvents yoktur; her dizin bir Dispatch dizin kaynağı alır. Mac'te akış başlamazsa izleyici dizin kaynaklarına döner. İki kaynak da aynı bildirimi üretir: değişen dizinlerin listesi ya da tam istek.

**Şema yenilemeyi başlatan tetikleri ve her tetiğin tarama kapsamını gösterir.**

```mermaid
flowchart LR
  Akis["Mac: FSEvents dosya olayı"] -->|"dosyanın dizini"| Birlestir["300 ms birleştirme"]
  Dizin["iPhone: Dispatch dizin kaynağı"] -->|"dizin yolu"| Birlestir
  Kok["Kökteki olay"] -->|"tam"| Birlestir
  Zamanlayici["Dizin kaynakları: ön plan sigortası, 10 saniye"] -->|"tam"| Birlestir
  OnPlan["Dizin kaynakları: ön plana dönüş"] -->|"tam"| Birlestir
  Birlestir --> Esik{"200'den çok dizin ya da tam istek var mı?"}
  Esik -- Hayır --> Kapsamli["Arka planda update(paths:vaultRoot:): dizinler ve alt ağaçları"]
  Esik -- Evet --> Tam["Arka planda refresh(vaultRoot:): bütün kasa"]
```

**Tablo her tetiğin ne bildirdiğini gösterir.**

| Tetik | Bildirim | `IndexStore` çağrısı |
|---|---|---|
| Mac: bir alt dizindeki dosya eklendi, silindi, yeniden adlandırıldı ya da yerinde yazıldı | Dosyanın bulunduğu dizin | `refresh(directories:)`; Core `update(paths:)` o dizini alt ağacıyla tarar |
| Mac: bir dizin eklendi, silindi ya da yeniden adlandırıldı | Üst dizin | `refresh(directories:)` |
| iPhone: alt dizin olayı, yani dosya ya da dizin eklendi, silindi, yeniden adlandırıldı | Kasa içi göreli dizin yolu | `refresh(directories:)` |
| Kökteki olay, kökün kendisi | Tam | `refresh()` |
| Mac: FSEvents olay kaybı bildirdi (`MustScanSubDirs`, çekirdek ya da kullanıcı kaybı) | Tam | `refresh()` |
| Dizin kaynakları ya da ağ birimindeki akış: ön plan sigortası ve ön plana dönüş | Tam | `refresh()` |
| Son yenileme hata verdi: ön plana dönüş | Tam | `refresh()` |
| iPhone: kaynak sayısı sınırdayken bir kaynak kapandı | Tam | `refresh()` |

İzleyici 300 ms içindeki bildirimleri birleştirir: dizin listeleri birleşir, tam istek listeyi yutar, 200'den çok dizin tam isteğe döner. `IndexStore` bekleyen istekleri aynı kuralla birleştirir; hiçbir istek kaybolmaz. Yenileme hata verirse sonraki istek bütün kasayı tarar.

**Tablo platforma göre izleyici davranışını gösterir.**

| Konu | Mac: FSEvents akışı | iPhone: dizin kaynakları |
|---|---|---|
| Dışlamalar | Nokta ile başlayan dizinler, kökteki `templates/` ve `conflicts/`, kökteki `.DS_Store` | Aynı dizinler |
| Yerinde düzenleme | Akış görür: yerinde ekleme, `touch`, atomik olmayan yazma | Görmez; ön plan sigortası en geç 10 sn içinde yakalar. Atomik kaydetme dizin olayıdır ve 1 sn içinde görünür |
| Ön plan sigortası | Yerel birimde yok; akış kaybı kendisi tam istek olarak bildirir | 10 sn; ön plana dönüş de tam tarama ister |
| Akış öncesi yazma | Akış kasa dışına işaret dosyası yazar ve işaretten önceki olayları atar; açılış taraması o yazmaları görür | Yok |
| Gecikme | FSEvents 0,3 sn; bu süredeki olaylar tek geri çağrıda gelir | Yok |
| Dizin kapsamı | Tek akış bütün alt ağacı izler; dosya tanıtıcısı tutmaz | Olay yalnız o dizinin alt ağacını dolaşır. 256 kaynaktan sonraki dizinleri ve kaynak açılamayanları yalnız sigorta denetler; arayüz sayılarını gösterir |

Başka nokta ile başlayan dosya dışlanmaz; Core `.hidden.md` dosyasını okur. Akış başlamazsa Mac de dizin kaynaklarına ve sigortaya döner (`VaultWatcher.setForeground`). Arka planda da olaylar yenileme başlatır.

İki durumda ön plana dönüş akışta da tam tarama ister:

| Durum | Neden | Davranış |
|---|---|---|
| Kasa ağ biriminde (SMB, NFS; `volumeIsLocal` yanlış) | FSEvents ağ biriminde yalnız bu Mac'in yazdığını bildirir; başka makinenin yazdığını bildirmez | Akış çalışır; sigorta ve dönüş taraması da dizin kaynaklarındaki gibi kurulur |
| Son yenileme hata verdi (`needsFullRefresh`) | Hata kendiliğinden kalkmaz; akışta sonraki dosya olayı gelmeyebilir. Örnek: çevrimdışı okunamayan iCloud dosyası, ağ dönünce olay üretmez | `IndexStore.setForeground(true)` izleyiciden tek bir tam tarama ister |

Mac'in hızlı giriş paneli indeksi yalnız ön plana alır (`MacQuickEntryController.present`); kendi taramasını istemez.

Kapsamlı yenilemede Core `skippedPaths` değerini yalnız taranan dizinler için bildirir. `IndexUpdate` öteki kayıtları korur; liste değişmezse yayım olmaz. Core okunamayan dosyayı atlar ve `unreadable` gerekçesiyle bildirir.

**Tablo izleyicinin ana aktörle ilişkisini gösterir.**

| İş | Nerede çalışır |
|---|---|
| Mac'te akışın başlaması; iPhone'da ilk dolaşma ve kaynak kurulumu | İzleyici kuyruğu. `IndexStore.open` yalnız `waitUntilReady()` ile bekler; ana aktör serbesttir |
| `setForeground` ve `stop` | İzleyici kuyruğuna iş bırakır; ana aktör beklemez |
| Olayların dizine çevrilmesi, dizin dolaşması ve birleştirme | İzleyici kuyruğu |
| İndeks taraması ve okuma modeli | `Task.detached` |

Kasa bir oturumda bir kez açılır. `IndexStore.start()` süren çağrı varken yenisini onun bitişine bağlar. Mac'te pencere ve hızlı giriş paneli ayrı çağırsa da açılış taraması bir kez koşar.

`IndexStore.open` açılış yenilemesinden önce izleyicinin hazır olmasını bekler. Böylece ikisi arasındaki düzenleme kaybolmaz; gelen istekler açılış yenilemesinin arkasında birleşir. Kasa bu sırada değişirse `generation` denetimi eski açılışı ve eski izleyicinin bildirimlerini düşürür.

## Yazma sırası

**Şema bir yazmanın ekrandan dosyaya, dosyadan indekse ve okuma modeline yolunu gösterir.**

```mermaid
sequenceDiagram
  participant E as Ekran
  participant S as IndexStore
  participant V as VaultStore
  participant K as Yazma kuyruğu
  participant C as Dosya koordinasyonu
  participant D as Kasa dosyası
  participant I as VaultIndex
  E->>S: yazma isteği
  S->>S: yazma sırasını ve kasayı denetle
  S->>V: düzenleme
  V->>K: işlemi kasanın seri kuyruğuna koy
  K->>C: değiştirme koordinasyonu başlat
  C->>D: diskten yeniden oku
  C->>D: VaultFormat ile düzenle, atomik yaz
  C->>I: yalnız değişen yolu güncelle
  C-->>V: sınır biter
  V-->>S: yazılan belge ya da indexUpdateFailed
  S->>S: değişen parçaları yenile, yayımla
  S-->>E: yeni okuma modeli
```

`VaultStore` uygulamanın kasa belgelerini düzenleyen tek kapıdır. `VaultStore` aynı kasa kökündeki yazmaları ortak seri bir Foundation işlem kuyruğunda sıralar. Her işlem belgeyi diskten yeniden okur, `VaultFormat` ile düzenler ve dosyaya yazar. Sonra `VaultStore` yalnız değişen yolu `VaultIndex` ile günceller. İndeks hatası yazılmış dosyayı geri almaz; `indexUpdateFailed(path:underlying:)` dosyanın yazıldığını açıkça bildirir.

`VaultStore` yeni baytları önce hedefin klasöründe geçici bir dosyaya yazar. `VaultStore` geçici dosyayı yayımlamadan önce diske eşitler (`FileHandle.synchronize()`). Eşitleme hata verirse `VaultStore` hiçbir şey yayımlamaz ve geçici dosyayı siler. Eşitleme `fsync` düzeyindedir. Apple aygıtlarında sürücü önbelleğini de boşaltan `F_FULLFSYNC` kullanılmaz.

**Tablo atomik yazmanın yollarını ve tek istisnayı gösterir.**

| Durum | Yazma yolu | Kesintide kalan |
|---|---|---|
| Dosya var | `VaultStore` var olan dosyayı eşitlenmiş geçici dosyayla atomik değiştirir. | Eski ya da yeni baytların tamamı |
| Dosya yok | `VaultStore` geçici dosyayı dışlayıcı sabit bağlantıyla yayımlar. Başka sürecin dosyasının üzerine yazmaz. | Dosya yok ya da yeni baytların tamamı |
| Birim sabit bağlantıyı desteklemiyor | `VaultStore` geçici dosyayı dışlayıcı adlandırmayla yayımlar (`renamex_np`, `RENAME_EXCL`). Hedef varsa adlandırma reddedilir. | Dosya yok ya da yeni baytların tamamı |
| Birim dışlayıcı adlandırmayı da desteklemiyor | `VaultStore` yeni dosyayı doğrudan dışlayıcı oluşturur. Bu ilk yazma atomik değildir. Linux'ta `Core` dışlayıcı adlandırma kullanmaz ve bu yolu izler. | Yarım dosya kalabilir |

**Tablo her yazmadan önceki format sürümü denetiminin önbelleğini gösterir.**

| Durum | Davranış |
|---|---|
| `.app/vault.json` değişiklik zamanı (mtime) önbellektekiyle aynı | `VaultStore` dosyayı yeniden okumaz; önbellekteki sürüme bakar |
| mtime değişti ya da dosya ilk kez soruluyor | `VaultStore` dosyayı yeniden okur ve önbelleği yeniler |
| Kapsam | Denetim yalnız bu dosyaya bakar; kasayı taramaz. Önbellek yazma kuyruğunda sıralıdır |

Sürüm kuralı ve `readOnlyVault` hatası [Kasa biçimi](vault-format.md#ayarlar) belgesindedir.

## Okuma modeli

**Şema okuma modelinin parçalardan nasıl kurulduğunu gösterir.**

```mermaid
flowchart LR
  Indeks["İndeks"] -->|"ilk kurulum: snapshot()"| Harita["Parça haritası: yol → VaultFileFragment"]
  Sonuc["Yazma ya da yenileme: RebuildResult yolları"] --> DosyaOkuma["contents(ofFile:)"]
  DosyaOkuma -->|"değişen parçalar ve onlara bağlananlar"| Harita
  Harita --> Alanlar["Ekran alanları"]
```

Okuma modeli dosya başına parça tutar: `[yol: VaultFileFragment]`. İlk kurulumda `snapshot()` parça haritasını doldurur. Yazma ve yenileme `RebuildResult` yollarının parçalarını yeniler. Bağlantısı bu yollara çözülen dosyaların parçalarını da yeniler. Ekran alanları parçalardan türer.

**Tablo bir parçanın taşıdığı veriyi ve bu veriyi kullanan alanı gösterir.**

| Parça verisi | Kullanan |
|---|---|
| Dosya satırı | `counts.filesByKind` |
| Varlık ve takma adlar | `entities`, `counts.entities` |
| Bağlantılar | Gelen bağlantı sayısı, `counts.links`, silinen dosyaya çözülen kaynaklar, varlık kullanımı (`entityUsage`) |
| Olay ve görev blok sayısı | `counts.events`, `counts.tasks` |

`IndexStore` varlık kullanımını indeksten değil parçalardan sayar (`EntityUsageCalculator`); satırlar `VaultIndex.entityUsage()` ile aynıdır. Bağlantı hedefleri değişmeyen yayım eski satırları korur. Parça indeksle uyumsuz olabilirse sayım indeksten okunur.

Parça blok metnini taşımaz: paragraf, başlık, görev ve olay metni indekste kalır. Ekranlar blok metnini sorgudan okur. Blok kimliği sahipliği de parçaya ulaşmaz. Bu yüzden artımlı yol kimlik başına bütün parçaları taramaz. Hedef değerleri de parçaya ulaşmaz; hedef ekranları ve servisler onları sorgudan okur. Hiçbir alan güne bağlı değildir: yeni gün de öteki yayımlar gibi yamayla işler.

## Ekran sorguları

**Tablo ekranların istek üzerine çalıştırdığı 14 Core sorgusunu gösterir.**

| Konu | Core sorgusu | `IndexStore` yöntemi | Ekran |
|---|---|---|---|
| Graph | `graphMentions(kinds:)`, `explicitRelations(kinds:)` | `computeGraphInput`, `computeExplicitRelations` | Graph |
| Varlık zaman akışı | `entityTimeline(for:)` | `computeEntityTimeline(for:)` | Varlık sayfası, içgörü kartı |
| Son görüşme | `lastEncounters(asOf:)` | `computeLastEncounters(asOf:)` | "Bir süredir görüşmediklerin", haftalık inceleme, görüşme ritmi hatırlatması |
| Gün listesi | `daySummaries(from:to:)` | `computeDaySummaries(from:to:)` | Günlük listesi, takvim |
| Tek gün | `day(on:)` | `computeDay(on:)` | Gün ekranı, içgörü kartının "o gün geçenler" bölümü |
| Görevler | Görev sorguları tablosu | `IndexStore.compute…Tasks` | Görevler, kanban, zaman çizelgesi, proje, gün ekranı, haftalık inceleme |
| Hedef durumu | `goalStatuses(today:)` | `computeGoalStatuses(today:)` | Hedefler listesi, gün ekranı |
| Proje adları | `taskProjects()` | `computeProjects()` | Mac kenar çubuğu, kanban ve zaman çizelgesi proje sütunları, süzgeç menüsü, hızlı giriş proje önerisi |
| Varlığın açık işleri | `taskGroups(today:scope:)`, varlığa bağlı kapsam | `computeTaskGroups(today:scope:)` | Varlık sayfası |
| Bildirim haftası | `taskGroups(today:)`, `daySummaries(from:to:)` | `computeNotificationDays(from:through:)` | Bildirim planlayıcı |
| Hedef tanımları | `goalDefinitionsByName()` | `computeGoalDefinitions()` | `GoalDayModel` (gün ekranı şeridi, "Günü kapat", hedef ayrıntısı, liste düzenlemesi), Mac hedef sütunu, tanım formunun ad denetimi, App Intents, konum izleme |
| Ayrılmış hedef anahtarları | `reservedGoalKeys()` | `computeReservedGoalKeys()` | Yeni hedef formunun anahtar önizlemesi |
| Hedef kayıtları aralığı | `goalLogsByKey(from:through:keys:)` | `computeGoalLogs(from:through:keys:)` | Konum izleme: o günün kaydı |
| Günlük hedef hatırlatması | `notificationGoals(from:through:)` | `computeNotificationGoals(from:through:)` | Bildirim planlayıcı |

Aynı kalıp `IndexStore`'un öteki istek üzerine okumaları için de geçerlidir:

- Özet ve bağlam: `computeSummary`, `computeOnThisDay`, `computeImportantDates`, `computeDayBacklinks`, `computeUnlinkedMentions`, `computeYearWritingCalendar`.
- Arama, hedef ve inceleme: `search`, `goalHistory`, `personCadences`, `weeklyReviewInput`, `summaryTasks`.
- Kopya ve eşleme: `computeCopyFiles`, `computeConflictCopies`, `computeConflictedFiles`.
- Diskten belge: `document(at:)`, `dayDocument(for:)`.

### Sorgu kalıbı

**Şema bir ekran sorgusunun kuşak ve iptal denetimini gösterir.**

```mermaid
sequenceDiagram
  participant E as Ekran görevi .task(id:)
  participant S as IndexStore
  participant A as Arka plan görevi
  participant I as VaultIndex
  E->>S: IndexStore.compute… çağrısı
  S->>S: kasa kuşağını sakla
  S->>A: Task.detached
  A->>I: sorgu
  I-->>A: satırlar
  A-->>S: sonuç
  alt başka kasa açıldı
    S-->>E: staleTarget hatası
  else ekran görevi iptal oldu
    S-->>E: CancellationError
  else kuşak aynı, iptal yok
    S-->>E: yanıt
  end
```

Her istek üzerine okuma tek bir yardımcıdan geçer: `IndexStore.answer(seam:_:)`. İndeks sorguları `indexQuery` ile arka plan görevinde çalışır. Belge okumaları dosyayı `VaultStore` üzerinden diskten okur. Okuma başlarken kasa kuşağını saklar. Yanıt gelince önce okumanın test kancası çalışır. Sonra okuma kuşağı denetler: başka kasa açıldıysa `staleTarget` atar. Sonra okuma iptali denetler: çağıranın görevi iptal olduysa `CancellationError` atar. Arka plan görevi iptalde durmaz. Bu denetim yalnız eski yanıtın yenisinin üstüne yazmasını önler.

İndeks açık değilse sorgu iki yoldan birini izler:

- Liste ve sayı sorguları boş sonuç döner. Bu sorgular: görev, gün, Graph, zaman akışı, son görüşme, hedef durumu, yıl takvimi, arama.
- Boş yanıtı olmayan sorgular `staleTarget` atar. Bu sorgular: özet, "Geçen yıl bugün", önemli tarihler, gün geri bağlantıları, bağlanmamış anmalar. Hedef geçmişi, görüşme ritmi, haftalık inceleme girdisi ve görev akışı da bu gruptadır.

Ekran tarafında `QueryOutcome` okumanın nasıl bittiğini ayırır: yanıt, iptal, bayat yanıt ya da hata. `QueryState` bir sorgunun son yanıtını ve son hatasını tutar. İptal ve bayat yanıt ekranı değiştirmez ve hata göstermez. Hata ekranın son yanıtını tutar ve "Kasa okunamadı" bandını gösterir. Sonraki yanıt bandı kaldırır. Bu ayrımı Görevler listesi, "Bir süredir görüşmediklerin" bölümü ve varlık sayfasının görüşme ritmi satırları kullanır. App Intents de aynı ayrımı kullanır: sistemin iptal ettiği kısayol iptal olarak biter, "kasaya erişilemiyor" hatası vermez.

**Tablo ekranların yanıt beklerken ne çizdiğini gösterir.**

| Durum | Ekran davranışı |
|---|---|
| İlk yanıt gelmedi | Ekran kendi bölümlerini ve boş durumu çizmez. Hedefler listesi ve gün ekranının takvim günleri de buna uyar |
| Yeniden yükleme sürüyor | Ekran eski yanıtı tutar; gece yarısı yeniden kurulumda da |
| Eski görev ya da eski kasa | `.task(id:)` iptali ve kasa kuşağı eski yanıtı attırır |
| Okuma hata verdi | Ekran son yanıtı tutar ve hata bandı gösterir; bant sonraki yanıtta kalkar |
| Gün ekranı ve "Günü kapat" | Gün ekranı bölümleri gün ve görev yanıtı gelince çizer. Akşam hatırlatması akışı görev yanıtı gelmeden açmaz |

### Graph

Okuma modeli Graph alanı tutmaz. Ekran açıkken her yayımda `.task(id:)` sorguyu yeniden çalıştırır. Sorgu yalnız `links`, `entities` ve `files` tablolarını okur; bloklara bakmaz. Sorgu çözülmüş bağlantı toplamlarını ve gün dosyalarından gün başına anmaları getirir. Başlık ve frontmatter bağlantıları da anmadır.

Graph gün merkezlidir: birlikte geçme kenarı yoktur. Gün düğümleri her zaman çizilir; varlıklar arasındaki tek kenar açık bağdır. App dönem ve tür süzgeçlerini uygular. `computeGraphInput(customTypes:)` kişi ve konuma yalnız süzgeçte açılan özel tipleri ekler (`GraphNode.Kind.custom`).

Günün grafiği (`GraphFilter.scope == .day`) ucuz bir sorgu kullanır: `VaultIndex.dayGraphMentions(on:kinds:)`. Sorgu yalnız o tarihin gün dosyalarını okur (`file_dates` indeksi). İki sorgu tek satır yürüyüşünü paylaşır (`graphRows(kinds:date:)`). Gün ekranı Graph simgesini yalnız grafikte gün dışında düğüm varken gösterir (`DayGraphEntry`). `DayGraphMentionsTests` iki sorgunun aynı günü verdiğini denetler.

### Varlık zaman akışı ve son görüşme

Okuma modeli zaman akışı tutmaz. Varlık sayfası açıkken ve her indeks yayımında sayfa o varlığa bağlanan gün dosyası olaylarını ve Diary paragraflarını sorgular. İçgörü kartı aynı sonucu kullanır. `lastEncounters(asOf:)` kişi başına son görüşme gününü verir ve zaman akışıyla aynı kayıtları sayar. Bu sorgu görevleri ve frontmatter'ı saymaz; `entityUsage().lastDate` ise ikisini de sayar.

**Tablo içgörü kartındaki sıklık ve ortalama aralık hesabını gösterir.**

| Değer | Hesap |
|---|---|
| Pencere | Bugün dahil son 90 takvim günü: `bugün -89` … bugün |
| Sıklık | Pencerede geçilen farklı gün sayısı. Aynı gündeki tekrarlar tek gündür |
| Ortalama aralık | Penceredeki son ve ilk gün farkı bölü `gün sayısı -1` |
| 2 günden az geçiş | Ortalama aralık yoktur |

### Günler

Okuma modeli gün listesi tutmaz. Günlük listesi bütün günleri sorgular: iPhone'da `DaysView`, Mac'te gün sütunu. Takvim yalnız gösterdiği ayı sorgular. Yanıt gün başına olay sayısını, Diary paragraf ve başlık sayısını, ilk Diary paragrafını ve hedef kaydını taşır. İlk paragraf önizleme olarak görünür.

### Görevler

**Tablo her görev ekranının sorgusunu ve getirdiği satırları gösterir.**

| Ekran | Sorgu | Getirdiği satırlar |
|---|---|---|
| Görevler listesi | `taskGroups(today:scope:)` | Bugüne göre gruplanmış açık görevler |
| Görevler listesi | `completedTasks(limit:scope:)` | Son 50 tamamlanan görev |
| Görevler listesi | `openTaskCounts()` | Proje başına açık görev sayısı |
| Kanban | `boardTasks` | Açık görevler, son 30 günde tamamlananlar ve iptaller. "İptal edilenleri göster" yeni sorgu açmadan süzer |
| Zaman çizelgesi | `timelineTasks` | Bugünün ±365 günüyle kesişen görevler ve tarihsiz görevler. Görünen pencere bu satırlar içinde kayar |
| Proje sayfası | `tasks(inProject:)` | Projenin bütün görevleri |
| Gün ekranı, günü kapatma akışı | `dayTasks(on:)` | O günün adayları: önceki açıklar, o güne düşenler, o gün dosyasına yazılan açıklar (bitişi ileride olsa da) ve tarihsizler, o gün tamamlananlar. Günü kapatma akışı bitişi ileride olanları kendisi süzer |
| Haftalık inceleme | `openTasks(dueBy:orWrittenFrom:)` | İki haftanın açık işleri |
| Görev ayrıntısı | `task(id:)` | Seçilen görev; sorgu görevi kimliğiyle yeniden okur |

Kişi ve proje süzgeci sorguya gider: `TaskScope`. Sorgu projeyi anahtarla karşılaştırır. Bütün görev sorguları `IndexStore.compute…Tasks` ile arka planda çalışır. Her yazmadan sonra `.task(id:)` sorguları yeniden çalıştırır. Gruplamayı ve sıralamayı ekran modelleri yapar. Okuma modeli görev tutmaz. Kanban sütunları önbelleklidir: `KanbanModel` sütunları satırlar, gruplama, iptal anahtarı, gün, proje adları ya da kişi listesi değişince bir kez kurar. Pano, kartların taşı menüsü ve VoiceOver eylemleri aynı sütunları okur; kart satırları gezmez, yalnız sütun adını ve hedefini (`moveTargets`) okur.

**Tablo proje adlarının ve varlığın açık işlerinin kaynağını gösterir.**

| Yer | Kaynak | Yükleme davranışı |
|---|---|---|
| Mac kenar çubuğu | `computeProjects()` | Kenar çubuğu yeni yanıt gelene kadar eski listeyi tutar |
| Kanban ve zaman çizelgesi proje sütunları | `computeProjects()` | Model adları satırlarla birlikte atar. Bir sütun görevlerinden önce görünmez |
| Süzgeç menüsü, Görevler › Projeler | `computeProjects()` | Liste yüklemesi adları da getirir |
| Hızlı giriş `#project/` önerileri | `computeProjects()` | Giriş çubuğu her yayımda adları yeniden okur |
| Varlık sayfasının açık işleri | `computeTaskGroups(today:scope:)`, varlığa bağlı kapsam | Sayfa açık işleri zaman akışıyla aynı görevde sorgular |

`taskProjects()` her proje anahtarı için bir yazılış verir. Sorgu açık, tamamlanmış ve iptal görevlerin hepsini sayar. Eşit iki yazılıştan dosya ve satır sırasında önce gelen kazanır.

**Tablo Görevler ekranının iki türetilmiş değerini gösterir.**

| Değer | Hesap |
|---|---|
| Haftalık özet kartı: hafta | Bugünü içeren 7 gün; hafta başı cihaz takviminden gelir (`TasksWeeklySummary.week`) |
| Haftalık özet kartı: pay | Tamamlanma günü bu haftada olan görevlerin sayısı |
| Haftalık özet kartı: payda | Pay ile bitişi bu haftada olan açık görevlerin toplamı |
| Haftalık özet kartı: kapsam | Listenin süzgeçleri uygulanmaz; sayıya tavan yoktur (`computePeriodTaskCount(from:through:)`) |
| Proje rengi: türetme | `ProjectColor` proje adının UTF-8 baytlarından 64 bit FNV-1a özeti alır; 4'e bölümünden kalan dizideki belirteci seçer. `String.hashValue` süreç başına rastgele olduğu için kullanılmaz. Boş proje `control` alır |
| Proje rengi: kullanan yerler | Kanban kartı, zaman kartı, zaman çizelgesi çubuğu, proje grubu başlığı ve proje kartı noktası |

Dizideki belirteçleri ve rengin anlamını [Tasarım dili](design.md#zaman-kartı) söyler.

### Hedef durumu

Okuma modeli hedef alanı tutmaz: tanımlar, durumlar, ayrılmış anahtarlar ve kayıtlar sorgudan gelir. Hedefler listesi ve gün ekranı durumları ve tanımları `goalStatuses(today:)` sorgusundan alır. Gün ekranı o günün durumunu günle aynı görevde, o güne kadarki kayıtlarla sorgular. Sorgu durumu hedefin o güne kadarki bütün kayıtlarından hesaplar; bir yıldan eski zincir ve en uzun seri de kesintisiz kalır. Sorgu kayıtlardan yalnız anahtar, gün, tür ve değer sütunlarını okur.

**Şema hedef işaretlemede iyimser çizimi gösterir.**

```mermaid
sequenceDiagram
  actor K as Kullanıcı
  participant E as Ekran
  participant M as GoalDayModel
  participant S as IndexStore
  K->>E: hedefi işaretler
  E->>M: değeri değiştirir
  M-->>E: işareti hemen çizer
  M->>S: yazma: önce dosya, sonra indeks, sonra yayım
  S-->>E: yazmadan önce istenmiş yanıt
  Note over E: Eski yanıt düzenlenen hedefi ezmez
  S-->>E: yayımdan sonra istenmiş yanıt
  Note over E: Ekran sorgunun değerini çizer
```

Kullanıcı hedefi işaretleyince ekran işareti düzenleme modelinden hemen çizer: `GoalDayModel`. İkinci dokunuş ekranda görünen duruma göre işler. Yazma hiçbir şey kaydetmezse ekran işareti geri alır.

`GoalDayModel` gün ekranının hedef şeridini, hedef sayacını, "Günü kapat" akışını ve hedef ayrıntısını sürer. İlk yükleme tanımları ve bütün geçmişi birlikte okur: `computeGoalDefinitions()` ve `goalHistory`. Aynı kasada başka güne geçince önceki modelin verisi kalır; şerit hemen çizilir. İlk açılışta ve kasa değişince model boştur ve düzenleme almaz. Kopya anahtarlı tanımda adı önce gelen kazanır.

**Tablo hedef tanımlarını okuyan öteki yerleri gösterir.**

| Yer | Kaynak | Yükleme davranışı |
|---|---|---|
| Mac hedef sütunu | `computeGoalDefinitions()` | İlk yanıta kadar boş. Listede olmayan kimlik "Bir hedef seç" gösterir |
| Hedef tanım formu | `computeGoalDefinitions()`, `computeReservedGoalKeys()` | Adlar gelmeden "Kaydet" kapalıdır; kaydetme ve oluşturma diskteki adları ve anahtarları yeniden okur |
| App Intents | `computeGoalDefinitions()` | Okuma hatası kasayı açılamamış sayar |
| Konum izleme | `computeGoalDefinitions()`, o günün `computeGoalLogs(from:through:keys:)` | Her yayımda yeniden okur; arka plan girişi okumayı bekler. Hata günlüğe ve Tanılama'ya düşer |
| Widget anlık görüntüsü | `computeGoalStatuses(today:)`, bugün ve yarın | Uygulama sorar ve App Group'a yazar; ayrıntı [Widget'lar](#widgetlar) |

### Okuma modelinin alanları

**Tablo okuma modelinin alanlarını ve onları kullananları gösterir.**

| Alan | Kullanan |
|---|---|
| `entities` | Graph düğümleri, bağlantılı metin ve bağlantı hedefleri, varlık listesi ve sayfası, arama, görev süzgeci ve görev ayrıntısı, kanban ve zaman çizelgesi kişi sütunları, proje sayfası, haftalık inceleme, harita, gün bağlamı ve geri bağlantılar, görüşme ritmi hatırlatması |
| `counts` | Ayarlar → Tanılama sayıları |
| Varlık kullanımı (`entityUsage`) | Varlık listesi sıralaması, Graph, arama ve harita |

## Bayat yanıt ve kasa değişimi

**Tablo kasa değişince uygulamanın davranışını gösterir. Ekran sorgularının kuralı [Sorgu kalıbı](#sorgu-kalıbı) bölümündedir.**

| Durum | Davranış |
|---|---|
| Yazma sırasını ya da yenilemeyi beklerken başka kasa seçildi | `IndexStore` yazmayı `staleTarget` ile reddeder; hiçbir dosya değişmez |
| Tanıma yenilemesi sürerken başka kasa açıldı | Yenileme hiçbir alana atama yapmaz: tipler, varlıklar, kullanım, yakın yerler, harita yerleri |
| Yazma sonrası yayım sürerken başka kasa açıldı | Yayım içeriği atamaz ve hatayı göstermez |
| Yenileme sürerken başka kasa açıldı | Yenileme yeni kasanın `lastUpdated`, `errorText` ve `isProcessing` değerlerine dokunmaz |
| Eski kasaya varlık kaydedildi | Yeni kasanın varlık listesi o varlığı göstermez |
| Yayımda tanıma yenilemesi hata verdi | Yazmada ve yenilemede `lastUpdated` yine ilerler; ekranlar yeni içeriği çizer. Sonraki yayım okuma modelini baştan kurar. Kasanın ilk yüklemesi yayımlanmamış sayılır: `lastUpdated` boş kalır |
| Ayarlar ekranının görevi plan sürerken iptal oldu | Bildirim planı son görüşme sorgusunu iptalden ayırır; plan yarıda kalmaz |

`IndexStore` üzerinden yapılan her yazma çağrıldığı anda seçili olan kasaya aittir. Bu kural olay eklemeyi, `performEdit` düzenlemelerini, varlık oluşturmayı ve yeniden adlandırmayı kapsar. Olay eklemede taslak hızlı girişte kalır ve ekran var olan `staleTarget` iletisini gösterir. Öteki yollar hatayı çağırana atar. Bağlanmamış anma bağlama, satırı okuduğu kasayı bu denetime verir.

## Bildirimler ve App Intents

**Tablo bildirim ve sistem girişi parçalarını gösterir.**

| Parça | Görev |
|---|---|
| `NotificationPlanner` | Planı bildirim haftasından, günlük hedeflerden, cihaz tercihlerinden ve yerel saatten üretir. Yalnız App katmanında çalışır |
| `NotificationService` | Yeniden planlamayı sırayla uygular ve izin durumunu yönetir. `UserNotifications` merkezine bir protokol üzerinden erişir |
| `CadenceReminderPlan` | Bugünün kişi, ritim ve son görüşme verisinden pencere içindeki görüşme ritmi günlerini hesaplar |
| `IntentActions` | Yer imi kapsamını ve indeksi açar; `IndexStore` üzerinden olay, görev ve hedef kaydı yazar |
| `KenetShortcuts` (`AppShortcutsProvider`) | tr ve en Siri cümlelerini sunar |
| `IntentNavigation` | Kullanıcıyı Bugün ekranına götürür; `openTodayForWriting` hızlı giriş odağı ister, kilitliyken `pendingFocus` kilit açılmasını bekler |
| `OpenQuickEntryIntent` | Uygulamayı öne getirir; uygulama hedefindeki `perform` aynı odak isteğini bırakır. Widget hedefindeki `perform` yalnız sonuç döndürür; hedefe özgü uzantılar gezinmeyi widget sürecinden ayırır |
| `QuickEntryControl` | Denetim Merkezi ve destekleyen iPhone’da Eylem düğmesi için `ControlWidgetButton` ile `OpenQuickEntryIntent` çalıştırır |

**Tablo planlayıcının her hatırlatma için okuduğu kaynağı gösterir.**

| Hatırlatma | Kaynak |
|---|---|
| Görev sabahı | Bildirim haftası: son güne kadar vade günü başına açık görev sayısı ve haftaya düşen açık görevler |
| Günlük hatırlatması | Bildirim haftası: olayı ya da Diary paragrafı veya başlığı olan günler |
| Hedef hatırlatması | Günlük hedefler: `computeNotificationGoals(from:through:)`. Günlük tanımlar ve planlanan günlerin kayıtları |
| Görüşme ritmi hatırlatması | `cadenceReminderPeople(today:)` |

Görüşme ritmi hatırlatmasının kuralları [Görüşme ritmi hatırlatması](#görüşme-ritmi-hatırlatması) bölümündedir.

`NotificationService` bugünden 6 gün sonrasına kadar iki bağımsız okuma yapar: bildirim haftası ve günlük hedefler. Hatırlatması kapalı olan okuma yapılmaz. Okunamayan kaynağın hatırlatması planlanmaz; öteki etkilenmez. Servis okumaları iptale karşı korur.

**Tablo planın uygulanma kurallarını gösterir.**

| Konu | Kural |
|---|---|
| Birleştirme | Servis indeks yayımlarını 2 sn birleştirir |
| Kasa yüklenirken | Servis eski planı değiştirmez: soğuk açılış, arka plan açılışı, aynı kasanın yeniden açılması. Açılış yenilemesi hata verirse de eski plan kalır |
| Hemen kaldırma | Yalnız başka kasa açılınca ya da kasaya erişim kaybolunca |
| Sıra | Servis önce yeni planı ekler; aynı kimlik eskinin yerine geçer, aynı kalan istek yeniden eklenmez. Sonra yalnız yeni planda olmayan kendi isteklerini kaldırır. Askıya alınan süreç hatırlatma kaybetmez |
| Metin | Planlayıcı katalog anahtarını ve argümanları taşır (`NotificationText`); sistem metni teslim anındaki dilde çözer. Kullanıcının yazdığı ad olduğu gibi gider |

## Core paketi

**Şema `Core` paketinin hedeflerini ve bağımlılıklarını gösterir.**

```mermaid
flowchart LR
  VaultStore --> VaultIndex
  VaultStore --> GoalTracking
  VaultStore --> VaultFormat
  VaultIndex --> EntityRecognition
  VaultIndex --> Summaries
  VaultIndex --> GoalTracking
  VaultIndex --> VaultFormat
  VaultIndex --> GRDB["GRDB: dış paket"]
  Summaries --> GoalTracking
  Summaries --> VaultFormat
  GoalTracking --> VaultFormat
  DateParsing --> VaultFormat
  EntityRecognition --> VaultFormat
  ForceLayout["ForceLayout: bağımlılık yok"]
```

**Tablo `Core` sorumluluklarını ve onları taşıyan hedefi gösterir.**

| Sorumluluk | Hedef | İçerik |
|---|---|---|
| Ayrıştırıcı | `VaultFormat` | Frontmatter, bölümler, olay ve görev satırları, bağlantılar, blok kimlikleri |
| Yazıcı | `VaultFormat` | Yalnız hedef satırı değiştiren, dosyanın geri kalanını birebir koruyan düzenleme |
| Birleştirme | `VaultFormat` | Çakışan iki sürümü tek içerikte birleştiren saf işlev. Kurallar: `vault-format.md` |
| Modeller | `VaultFormat` | Gün, olay, görev, varlık, hedef, varlık tipi tanımı. Yerleşik tipler kişi ve konum; özel tipler `.app/types.json` ile gelir |
| Yeniden adlandırma | `VaultStore` | Varlık dosyasını yeniden adlandırma ve kasadaki tüm bağlantıları güncelleme |
| Varlık tanıma | `EntityRecognition` | Metinde bilinen adları ve takma adları bulma. Birden fazla aday varsa bağlama göre sıralama: konum, yakınlık, sıklık. Emin olmadığı durumu arayüze bildirme |
| İndeksleyici | `VaultIndex` | Tam ve artımlı indeksleme |
| Sorgular | `VaultIndex` | Bugün, gün listesi ve tek gün, güne bağlananlar, varlık zaman akışı ve son görüşme, Graph anmaları, zincir hesabı, hedef durumu, görev görünümleri, özet girdisi, bu gün geçmişte, varlık alanları, bağlanmamış anmalar, arama |
| Tarih ayrıştırma | `DateParsing` | Doğal dil tarih ifadeleri; hızlı girişte tekrar ve öncelik |
| Hedef hesapları | `GoalTracking` | Dönem ve yıl ilerlemesi, zincir, en uzun seri, ısı haritası. Günlük hedefte tek kaçırma affı ve kısmi af işareti |
| Özetler | `Summaries` | Haftalık, aylık ve yıllık sayılar, ritim birimleri, ilk beş kişi ve konum, ilk kez geçenler, hedef ve görev durumu, önceki dönem farkları. Süren dönemin karşılaştırması aynı tarihe kadardır. Aynı hedefte bu gün geçmişte, önemli tarihler, görüşme ritmi ve haftalık inceleme metni |
| Kuvvet yerleşimi | `ForceLayout` | Graph'ın canlı kuvvet benzetimi: Barnes-Hut itmesi, yay, merkez çekimi, çarpışma, sönümleme. Sabit tohumlu ve belirlenimci |
| Yazma kapısı | `VaultStore` | Kasa yazmalarını sıralama, dosya koordinasyonu, indeks güncellemesi |

Kısıt: `Core` yalnız Foundation ve SQLite katmanını kullanır. Bu sayede aynı kod uygulamada, widget'ta ve testlerde çalışır. Kodu ileride başka dile çevirmek de kolay olur. `VaultFormat` hedefinin paket bağımlılığı yoktur. Hedef Foundation ve tek dosyada CoreFoundation (`VaultFormatVersion.swift`) dışında çerçeve kullanmaz. `VaultIndex` dosyalara yazmaz; tam yeniden üretim ve küçük bir sorgu API'si sunar.

### Açık bağlar

**Tablo iki varlık arasındaki açık bağın katmanlarını gösterir.**

| Katman | İş |
|---|---|
| Okuma | `VaultIndex.relations(of:)` yönlü giden ve gelen listeleri, `explicitRelations(kinds:)` Graph için yönsüz tekil çiftleri verir. Ayrı tablo yoktur: frontmatter bağlantılarının `links` satırları kullanılır |
| Yazma | `VaultStore.addRelation` ve `removeRelation` yalnız ilgili frontmatter alanını düzenler, sonra indeksi günceller. Gelen bağ dosyaya yazılmaz |
| App | `EntityRelationsModel` satırları ve yazma hatalarını sunar. `EntityDetailModel.reservedKeys` yalnız temiz wikilinkten oluşan şema dışı alanı serbest alanlardan ayırır |
| Graph | `GraphModel` gün kenarlarından sonra görünür varlık çiftlerine sabit ağırlıklı yönsüz bağ ekler. Bağ dönemle süzülmez. Gün kipinde yalnız günün varlıkları arasındaki bağlar çizilir |

### Bağlanmamış anmalar

`VaultIndex.unlinkedMentions` önce arama indeksiyle aday gün dosyalarını daraltır. Arama belirteci yalnız `I` harfini `i` yapar; `İ`, `ı` ve birleşik noktayı korur. Bu yüzden sorgu yazımları `OR` ile arar. Ad anahtarındaki her `ı` için `ı` ve `i` aranır. Her `i` için `i`, `İ` ve `i` + U+0307 aranır. Bir sözcüğün 81'den çok yazımı varsa sorgu bütün gün dosyalarını okur. Sonra sorgu dosyaları diskten okur ve olay ile görev ilk satırlarını var olan tanıyıcıyla tarar. Sorgu yalnız gün dosyalarını tarar; görev alt satırları, Diary paragrafı ve notlar listeye girmez. Taranmayan yazımlar tanımayla aynıdır: [Otomatik tanıma ve belirsizlik](#otomatik-tanıma-ve-belirsizlik). `VaultStore.linkingMention` onaylanan tek anmayı yazma kuyruğunda bağlar. Yazıcı dosyayı yeniden okur ve bayat hedefi denetler. Önce dosyaya yazar, sonra indeksi günceller.

### Diary sonuna ekleme ve ilk kullanım

Diary sonuna ekleme, `VaultStore`'un dosya-önce atomik yazma yolunu ve `RawDocument` bölüm ekleme altyapısını kullanır. `Summaries` içindeki saf `WeeklyReviewText`, çağıranın yerelleştirdiği özet cümlelerini ve cevapları güvenli düz satırlara birleştirir.

İlk kullanımda ve kasa hazırlamada App katmanındaki `VaultImportBootstrap` yalnız eksik klasörü, şablonu ve `.app/vault.json` dosyasını oluşturur. `VaultImportBootstrap` var olan dosyaları değiştirmez. `Core`'un genel belge yazıcısı bu yapısal yolları kabul etmez. Bu yüzden `VaultImportBootstrap` yeni dosyaları geçici dosya ve dışlayıcı sabit bağlantıyla yayımlar. Birim sabit bağlantıyı desteklemiyorsa `VaultImportBootstrap` dışlayıcı oluşturmayı kullanır. Eksik `type` eklemelerini `VaultStore` yapar.

### Hedef hesapları

`GoalTracking` yalnız `VaultFormat` importu olan saf hedef katmanıdır. Katman tanımı, gün kaydını, dönem ve yıl ilerlemesini, zinciri, en uzun seriyi ve ısı haritasını taşır. İndeks tipleri kaynak alanlarından kurar. `VaultStore.settingGoalValue` kaydı dosya-önce yazar. Takvim aritmetiği `CalendarDate` üzerinde ortaktır; `DateParsing` de aynı aritmetiği kullanır.

Zincir, af, zincir günü, skor ve ısı haritası kuralları [Zincir](#zincir) bölümündedir.

**Tablo hedef değer grafiğinin hesabını gösterir: `GoalValueSeries`.**

| Konu | Kural |
|---|---|
| Ortalama | Görünür aralıkta kaydı olan günlerin değer ortalaması. Kayıtsız gün sıfır değildir |
| Hedefin üstünde | Hedefe eşit ya da üstünde kaydı olan günlerin sayısı |
| Günün değeri | Günün son kaydı geçerlidir. Türü uymayan ya da geçersiz (negatif, sonsuz) son kayıt o günü 0 yapar. Kural ilerleme ve ısı haritasıyla aynıdır |
| Tepe | Eşit tepelerde en yeni gün seçilir |
| 7 günlük ortalama çizgisi | Her günün ve önceki 6 günün kayıt ortalaması. En az 3 kayıt gerekir (`windowMinimum`); yoksa çizgi kırılır |
| İlk günün penceresi | Görünür aralıktan önceye uzanır |
| Hafta ve ay toplamı | Haftalar pazartesi başlar. Son hafta ve son ay yalnız bugüne kadarki kayıtları toplar |
| Hız çizgisi | Aylık çizgi yıllık hedefin on ikide biridir. Haftalık çizgi haftalık hedeftir |
| Gelecek kayıtları | Hesaba girmez |

**Tablo hedef ayrıntısındaki miktar çiplerinin hesabını gösterir: App, `GoalAmountPanel`.**

| Konu | Kural |
|---|---|
| Paylar | Hedefin 1/15, 2/15 ve 1/3'ü |
| Yuvarlama | Her pay aşağı doğru 1, 2, 2,5 ya da 5 × 10ⁿ değerine iner. 2,5 yalnız sonuç tam sayıysa kullanılır |
| Sınır | Değer tam sayıdır, en az 1'dir ve tekrar etmez |
| Örnek | `7500` → +500 +1000 +2500; `20` → +1 +2 +5; `8` → +1 +2 |

### Özetler

**Tablo özet hesabının parçalarını gösterir.**

| Konu | Kural |
|---|---|
| Bağımlılık | `Summaries` yalnız `VaultFormat` ve `GoalTracking` paket bağımlılığı olan saf değer hesaplarıdır; iki dosya Foundation kullanır. Saat, dosya ya da indeks erişimi yok |
| Girdi | `VaultIndex.summaryInput(from:to:)` tek okuma işleminde dönem günlerini ve bağlantılarını, görevleri, hedef tanımlarını ve dönem sonuna kadarki hedef geçmişini toplar |
| Hesaplama | App seçilen ve önceki dönemi arka planda hesaplatır. Süren dönemde `PeriodSummary` sayıları bugünde, önceki dönemi aynı tarihte bitirir |
| Kasa değişimi | App özeti yeniden yükler ve eski isteklerin sonuçlarını eler |
| Depolama | Özet için ayrı dosya ya da indeks şeması yok |

Bu bölüm sayıların nasıl sayıldığını tanımlar. Hangi sayının ekranda nerede durduğunu [Ekranlar](screens.md#özetler) söyler. Sabit beklentiler [Fixture'lar](fixtures.md) belgesindedir.

**Şema süren dönemin aynı tarihe kadar karşılaştırıldığını gösterir.**

```mermaid
flowchart LR
    A{Dönem süren dönem mi} -->|Evet| B[Sayılar: dönem başı ile bugün arası]
    B --> C[Önceki dönem: başı ile aynı tarih arası]
    A -->|Hayır| D[Sayılar: bütün dönem]
    D --> E[Önceki dönem: bütün dönem]
```

**Tablo ölçülen günlerin kurallarını gösterir.**

| Kural | Tanım |
|---|---|
| Süren dönem | Dönem bugünü içerir ve son günü bugünden sonradır. Bugün dönemin son günüyse dönem süren dönem değildir. |
| Aynı tarih | Önceki haftanın aynı günü, önceki ayın aynı tarihi, önceki yılın aynı tarihi. Önceki ayda o tarih yoksa ayın son günü geçerlidir: 31 Mart'ın karşılığı 28 Şubat'tır. |
| Ölçülen günler | Süren dönemde sayılar, ilk 5, ilk kez geçenler, ritim ve açık envanter bugünde biter. Bugünden sonraki gün dosyaları sayıya girmez. |
| Artık gün | 29 Şubat'ın önceki yıldaki karşılığı 28 Şubat'tır. 1 Mart 2029'da süren yıl 60 günü 2028'in 61 günüyle karşılaştırır, çünkü 2028 yılı 29 Şubat'ı içerir. 30 Mart'ta süren ay 30 günü Şubat'ın bütün günleriyle karşılaştırır. |
| Ritimde önceki dönem | Arkadaki soluk çubuklar önceki dönemin bütün birimlerini gösterir. |
| Başlamamış dönem | Bugünden sonraki dönemi Core bütün olarak sayar. Ekran bu döneme geçmez. |

**Tablo Özetler ve Haftalık inceleme sayılarının tanımını gösterir.**

| Sayı | Tanım |
|---|---|
| Olay sayısı | Olay bloklarının sayısı. |
| Yazılan gün | En az bir olay ya da boş olmayan `Diary` paragrafı veya başlığı olan farklı gün tarihleri. Yalnız görev ya da hedef kaydı olan gün bu sayıya girmez. |
| Kişi ve konum geçişi | Gün dosyalarının gövdesindeki her çözülen bağlantı. Her tekrar ayrı bir geçiştir. Frontmatter bağlantıları bu sayıya girmez. Bölüm toplamı ilk beşin dışındakileri de içerir. |
| İlk kez geçenler | Bütün günlük geçmişinde ilk gövde bağlantısı bu döneme düşen varlıklar. Kasada oluşturma tarihi yoktur. Bu sayı dosya oluşturma sayısı değildir. Liste önce güne, sonra ada göre sıralıdır. |
| Görev oluşturma günü | Kaynak gün dosyasının tarihi. Tekrarlayan görevin de oluşturma günü kaynak günüdür. |
| Tamamlanan görev | Durumu tamamlanmış ve `✅` tarihi dönemde olan görev. |
| Dönem sonu açık envanteri | Ölçülen son güne kadar kaynak gün dosyasında olan ve tamamlanmamış görevler. Tamamlanma tarihi o günden sonraysa görev o dönemde açıktır. Süren dönemde ölçülen son gün bugündür. Kaynak günü olmayan görev bugünden itibaren envanterdedir. |
| Birim sonu açık | Dönem sonu açık envanteri kuralının her ritim biriminin ölçülen son gününe uygulanmasıdır. Hafta birimi gün, ay birimi 1'inden başlayan 7 günlük dilim, yıl birimi aydır. Süren birim bugünde biter; başlamamış birimin noktası yoktur. Bitiş tarihi gelecekte olan açık görevler de dahildir. Önceki çizgi önceki dönemin bütün birim sonlarını gösterir. |
| Devreden ve tarihsiz | Bitiş tarihi ölçülen son günden önceyse görev devredendir. Bitiş tarihi yoksa görev tarihsiz açıktır. |
| Envanter dışı | İptaller ve tamamlanma tarihi olmayan tamamlanmış görevler. |
| Kaynak günü olmayan görev | Proje ya da not dosyasındaki görevdir. Oluşturma sayısına girmez. Bugün ve sonrasında açık sayılır; bugünden önceki günlere girmez ve geçmiş seri değişmez. |
| Kaynak günü olmayan görev: biten dönem | Biten dönemin sayısı bakılan güne bağlıdır. Örnek: Ekim'e 31 Ekim'de bakılırsa görev sayılır, 1 Kasım'da sayılmaz. Önceki dönem bugün açık olan bu görevleri aynen taşır; fark onları saymaz. |
| Kaynak günü olmayan görev: Görevler listesiyle fark | Bu görevlerde tarihsiz sayısı Görevler listesiyle aynıdır. İki fark kalır: gelecek tarihli gün dosyasındaki görev bugün sayılmaz; tamamlanma tarihi gelecekte olan görev Özetler'de açık sayılır. Geçerli tamamlanma tarihi varsa görev tamamlanan sayısına girer. |
| Geri kurulamayan bilgi | Dosyalar durum ve değişiklik geçmişi tutmaz. Yeniden açma, iptal tarihi ve eski bitiş tarihi geri kurulamaz. |

### Kuvvet yerleşimi

**Tablo Graph yerleşiminin parçalarını gösterir.**

| Parça | Görev |
|---|---|
| `ForceSimulation` | Gövde yarıçapları ve yaylar girer, adım adım konumlar çıkar. Saat, rastgelelik ya da arayüz bilgisi yok |
| `GraphScene` | Uygulama graph'ı kimlik sırasına dizer ve benzetime çevirir |
| `GraphMotion` | Ekran benzetimi kare başına sabit adımla ilerletir. Benzetim durunca ekran kareleri keser |

`ForceLayout` başka hiçbir modüle bağlı olmayan saf değer tipidir. Aynı girdi ve tohum her zaman aynı düzeni verir. Bu yüzden canlı düzen, arka planda oturtulan düzenle aynı resimde biter. Kamera da baştan oturmuş düzene göre çerçeveler.

### Varlık tipleri

**Tablo varlık tipi parçalarının yerini gösterir.**

| Parça | Yer |
|---|---|
| Değer modeli | `VaultFormat`, importsuz |
| Ek tanımlar | İsteğe bağlı `.app/types.json` dosyası yerleşik kişi ve konum tanımlarına yeni tanımlar ekler. Dosya sözleşmesi `vault-format.md` içindedir |
| JSON okuma | `VaultIndex.EntityTypeReader`, Foundation ile |
| Yazma | `VaultStore`; atomik, hedef dışı baytları korur |

İndeks yalnız geçerli tanımlı tipleri varlık olarak sınıflandırır. Tanımlı id kümesi değişince dosyadan türeyen tip imzası bütün Markdown dosyalarını yeniden sınıflandırır. Tanıyıcı özel tipleri kişi ağırlığıyla tanır. Şirket şema paketi kapsam dışıdır.

## Yorumlama kuralları

**Tablo, dosyada durmayan kuralları gösterir: uygulama sonucu girişten ya da kayıtlardan hesaplar.**

| Kural | Girdi | Sonuç |
|---|---|---|
| [Tarih ayrıştırma](#tarih-ayrıştırma), [Tarih ifadesindeki ekler](#tarih-ifadesindeki-ekler) | Hızlı giriş metni | Bitiş tarihi, güven ve kalan metin |
| [Hızlı girişte öncelik ve tekrar](#hızlı-girişte-öncelik-ve-tekrar) | Hızlı giriş metni | Görev alanları |
| [Varlık tanıma](#varlık-tanıma), [Otomatik tanıma ve belirsizlik](#otomatik-tanıma-ve-belirsizlik) | Yazılan metin, `name` ve `aliases` | Kesin, öneri, belirsiz ya da bilinmeyen anma; aday sırası |
| [Görüşme ritmi hatırlatması](#görüşme-ritmi-hatırlatması) | `cadence_days`, son görüşme | Hatırlatılan kişiler ve günler |
| [Tarihsiz görevler](#tarihsiz-görevler) | Bitiş tarihi olmayan görev | Görevin göründüğü liste |
| [Yıl dönümleri](#yıl-dönümleri) | Tarih türündeki alan | Yıl dönümü satırı |
| [Zincir](#zincir), [Zincir günü](#zincir-günü) | Gün dosyalarındaki `goals` kayıtları | Zincir, bakiye ve harcanan günler |
| [İlerleme skoru](#i̇lerleme-skoru), [Isı haritası](#isı-haritası) | Gün dosyalarındaki `goals` kayıtları | Skor ve gün işaretleri |

Bu kurallar dosyaya yeni alan ya da sözdizimi eklemez. Dosyada ne yazıldığını [Kasa biçimi](vault-format.md) tanımlar.

### Tarih ayrıştırma

**Tablo `DateParsing` hedefinin iki giriş noktasını gösterir.**

| Parça | Girdi | Çıktı |
|---|---|---|
| `QuickEntryAnalysis.analyze` | Hızlı giriş metni | Tekrar, öncelik ve tarih zincirini sırayla çalıştırır ve sonucu özgün UTF-8 baytlarına eşler. Tür, değer ve güven taşıyan çakışmasız simgeler ve kalan metin |
| `DateExpressionParser` | Çağıranın yerel günü ve sıralı dil tercihleri | Tek tarih, UTF-8 ifade aralığı, kalan metin ve güven. Foundation, saat ya da dosya erişimi yok |

`DateParsing` yalnız `VaultFormat` importu olan saf metin hedefidir. Ayrıştırıcı özgün aralıklarla bastırılan ifadeleri taramaz. Önceki çıkarma bir ifadeyi birleştirmişse özgün parçalar aynı değerle ayrı simgeler olur. `PriorityParse.byteRanges` baştaki ve sondaki işaretleri ayrı gösterir.

**Tablo tarih ayrıştırma kurallarını gösterir.**

| Konu | Kural |
|---|---|
| Çıplak hafta günü | Bugünden sonraki ilk gün. Gün bugünse yedi gün sonrası |
| `gelecek/next` | Çıplak hafta gününün sonraki haftası |
| `bu/this` | Mevcut haftadaki gün. Gün geçtiyse sonraki hafta |
| Hafta başı | Varsayılan pazartesi. `weekStartsOnMonday=false` haftayı ve `next week` sonucunu pazardan başlatır |
| Hafta sonu | Cumartesi. Geçtiyse gelecek cumartesi |
| Yılsız mutlak tarih | Bugün dahil en yakın geçerli tarih. 29 Şubat için ayrıştırıcı sonraki artık yıla kadar arar |
| Noktalı yazım | Gün/ay |
| Eğik çizgi | Dil sırasına göre: Türkçe gün/ay, İngilizce ay/gün |
| Yılsız noktalı, ay tek haneli, gün 13–31 dışında | Ondalık sayıyla karışır; aday yok: `2.5`, `5.3`, `12.3` |
| Yılsız noktalı, gün 13–31 ya da ay iki haneli | Geçerli gün/ay yazımı varsayımlı adaydır: `15.3`, `2.05`, `5.10` |
| Yılsız eğik çizgi, iki parça tek haneli | Kesirle karışır; aday yok: `1/2`, `2/3` |
| Yılsız eğik çizgi, en az bir parça iki haneli | Varsayımlı aday: `5/10`, `10/5`, `2/03` |
| Miktar birimi | Birimli yılsız sayı aday değildir. Örnek birimler: kg, km, cup, litre, su bardağı |
| Yüzde, oran, sürüm | Bitişik önde ya da sonda yüzde işareti aday değildir: `%15.10`, `15.10%`. Oran ya da sürüm bağlamı da aday değildir |
| Saat eki | İlk parça 0–23, ikinci parça 0–59 ise bitişik Türkçe saat eki adayı engeller: `1.10'da`, `23.10'da`. Bu aralık dışındaki tarihler varsayımlı adaydır: `25.10'da`, `31.12'de` |
| Önceki sözcük `saat` | Noktalı sayının hemen önceki sözcüğü `saat` ise aday yok |
| Bağlam elemelerinin kapsamı | Ayrıştırıcı yukarıdaki bağlam elemelerini tek haneli ayı olan 13–31 gün yazımlarına da uygular |
| Açık yıllı tarih | Yılsız sayı elemesine girmez |
| Hafta ve hafta günü | `haftaya`, `gelecek hafta` ve `next week` ardından hafta günü gelirse ayrıştırıcı ifadeyi bütünüyle seçer. Gün, sonraki haftanın içinden gelir: pazartesi 2026-10-05 → `haftaya salı` 2026-10-13 |
| Kesme işaretli ek | [Tarih ifadesindeki ekler](#tarih-ifadesindeki-ekler) |
| Güven | Göreli ifadeler ve açık yıl kesin: `exact`. Çıplak gün, çıplak hafta sonu ve yılsız mutlak tarih varsayım: `assumed`. İki yönde de geçerli eğik çizgi yazımı da varsayımdır |
| Seçim | İlk konumdaki en uzun geçerli ifade. Eşit uzunlukta dil sırası |
| Taranmayan yerler | Sözcük içi, `@` anması, kod ve bağlantı içi |
| Kalan metin | İfade çıkınca bitişik boşluklar tek birleşme boşluğuna iner. Kalan metnin diğer baytları değişmez |

Birimsiz `5/10` gibi yazımların tarih mi miktar mı olduğu metinden kesinleşmez. Çağıran, varsayımlı adayın tarihini ve kalan metnini yalnız kullanıcı onayıyla uygular.

### Tarih ifadesindeki ekler

| Girdi | Bitiş | Kalan metin |
|---|---|---|
| `Cuma'ya kadar raporu bitir` | Cuma | `kadar raporu bitir` |
| `5 Ekim'e` | 5 Ekim | Ek ifadeyle birlikte çıkar. |
| `15 Mart'tan sonra` | 15 Mart | Ek ifadeyle birlikte çıkar. |
| `Cuma'da`, `Cuma'yı`, `Cuma'nın` | Cuma | Ek metinde kalır. |
| `yarın'a` | Yarın | Ek metinde kalır. |
| `25.10'a` | `25.10` | Ek metinde kalır. |
| `Friday's` | Cuma | Ek metinde kalır. |

| Konu | Kural |
|---|---|
| İfadenin parçası olan ek | Türkçe gün ya da ay adına kesme işaretiyle bitişik yönelme ya da çıkma eki. Uygulama eki ifadeyle birlikte çıkarır. |
| Kesme işareti | `'` ya da `’` |
| Tanınan ekler | `'a`, `'e`, `'ya`, `'ye`, `'dan`, `'den`, `'tan`, `'ten` |
| `kadar` | Ayrı bir ifade değildir ve metinde kalır. |
| Başka ekler, göreli sözcükler, sayısal tarihler, İngilizce adlar | Uygulama ifadeyi eksiz çıkarır. Ek metinde kalır. |

### Hızlı girişte öncelik ve tekrar

| Yazım | Sonuç |
|---|---|
| Metnin başında ya da sonunda bağımsız `!` | Orta: `🔼` |
| Metnin başında ya da sonunda bağımsız `!!` | Yüksek: `⏫` |
| `!!!`, sözcük içi işaretler, kod ve bağlantı içindekiler | Metinde kalır. |
| Baş ve son işaret birlikte | Uygulama yüksek olanı seçer. |
| Açık emoji önceliği | Kalır. |
| Düşük öncelik | Yalnız öncelik seçicisinden gelir. |
| `her gün/hafta/ay/yıl`, `her N gün/hafta/ay/yıl`, `her pazartesi/.../pazar`, İngilizce eşdeğerleri | Tekrar alanı. |
| `tamamlanınca`/`when done` | Tekrar alanının `when done` soneki. |

- Kurallar yalnız hızlı girişin görev modunda geçerlidir.
- Uygulama tekrar sözcüklerini tarih ayrıştırmasından önce tüketir.
- Uygulama bilinen ve korunan bağlantıya, koda, etikete ve `🔁` alanına dokunmaz.

### Varlık tanıma

`EntityRecognition` yalnız `VaultFormat` bağımlılığı ve importu olan saf metin işleme hedefidir. Çağıran bilinen kişileri, konumları ve kullanım verilerini değer olarak verir. Hedef dosya okumaz ve dosyaya yazmaz. Hedef, tanıma sonucundan ve kullanıcı seçimlerinden bağlantılı metin üretir. Çağıran bu metni `VaultStore` üzerinden kaydeder.

Eşleşme, taranmayan yazım ve kesinlik kuralları [Otomatik tanıma ve belirsizlik](#otomatik-tanıma-ve-belirsizlik) bölümündedir.

**Tablo tanıma ve sıralama kurallarını gösterir.**

| Konu | Kural |
|---|---|
| Kullanıcı metni | Satırın hangi baytlarının kullanıcı metni olduğunu `VaultFormat` içindeki tek tanım söyler: `LineTextRegion`. Kullanıcı metni liste işareti, kutu, görev alanları, olay saati ve kimlik dışında kalan kısımdır. Bağlanmamış anmalar sorgusu da aynı tanımı kullanır |
| Takvim katılımcıları | Aynı hedefteki `AttendeeMatching` katılımcı adlarını kesin, belirsiz ve bilinmeyen diye ayırır. Uygulama adları EventKit'ten okur ve değer olarak verir. `AttendeeMatching` tanıyıcının karşılaştırma anahtarlarını kullanır ve takvim çerçevesini görmez |
| Takvim katılımcıları: karşılaştırma | Eşleme adın ya da takma adın tamamını ad karşılaştırma anahtarıyla karşılaştırır. NFD yazım ve harf boyu farkı eşleşir. Baştaki ve sondaki boşluk atılır |
| Takvim katılımcıları: sonuç | Tek varlık kesin, birden çok varlık belirsiz, hiç varlık yoksa bilinmeyen. Aynı dosya bir katılımcıya iki kez aday olmaz |
| Takvim katılımcıları: aday olmayan | Boş ya da yalnız boşluk olan ad, `@` içeren ad ve takvimin cihaz sahibi diye işaretlediği katılımcı hiçbir diziye girmez |
| Takvim katılımcıları: yinelenen ad | Anahtarı aynı olan ad ikinci kez listelenmez |
| Harf boyu | Tanıyıcı öneri yazımını açık `@` dışında kesin bağlam varlığı saymaz |
| Puan saklama | Sıralama her çağrıda farklı adayın puanını bir kez hesaplar ve saklar. Sıralama aynı adayın puanını başka anmalarda ya da karşılaştırmalarda yeniden hesaplamaz |
| Bağlam puanı | Belirsiz aday ile aynı metinde kesin tanınan ve çağıranın bağlama eklediği farklı varlıkların birlikte geçtiği gün sayılarının toplamı. Ağırlık: konum 4, kişi 1. Puan adayın kendisini saymaz |
| Sıralama | Önce bağlam puanı, sonra son geçiş günü: yeni önce. Sonra toplam bağlantı sayısı: çok önce. Son olarak dosya yolunun Unicode kod noktası sırası |
| Eksik veri | Sıralama eksik kullanımı sıfır sayar ve eksik tarihi bilinmeyen kabul eder. Belirsiz eşleşme puanla kesinleşmez |
| Veri kaynağı | `VaultIndex` bütün kişileri ve konumları takma adlarıyla tek sorguda getirir |
| Kullanım | Kullanım toplamı bütün çözülen bağlantıları sayar. Son gün, kaynak gün dosyasının tarihidir |
| Birlikte geçiş | Puan birlikte geçişi yalnız gün dosyalarında, aynı gün ve varlık çifti için bir kez sayar. Tekrar bağlantılar bu puanı artırmaz |
| Şema | Bu veriler dosyalardan üretilen sorgu sonuçlarıdır; şema değişmez |
| Unicode | Tanıyıcı her karakteri `VaultFormat` içindeki `nameComparisonFold` ile karşılaştırır: Türkçe büyük harf eşlemesi (`İ` → `i`, `I` → `ı`), sonra yerelden bağımsız küçük harf; `i` sonrası U+0307 atılır. Bu katlama Foundation kullanmaz. Foundation kullanmayan tanıma katmanında `String` anahtarların kanonik Unicode eşitliği ve hash davranışı NFC karşılaştırmasını sağlar. Anahtarın saklanan baytları normalleşmez. İndeksin fiziksel anahtarları NFC kuralıyla kalır |

### Otomatik tanıma ve belirsizlik

**Bir eşleşmenin sonucu: kesin, öneri, belirsiz ya da bilinmeyen.**

```mermaid
flowchart TD
  A["Metindeki eşleşme: name ya da aliases"] --> N{"Ad tamamı rakam ve önünde @ yok mu?"}
  N -- Evet --> N1["Anma değil; metin aynı kalır"]
  N -- Hayır --> B{"Aday sayısı"}
  B -- "0, açık @ anması" --> U["Bilinmeyen anma: bildirir, bağlamaz"]
  B -- "2 ya da daha çok" --> M["Belirsiz: adayları sıralar; kullanıcı seçmeden bağlamaz"]
  B -- "1" --> C{"Açık @ anması mı?"}
  C -- Evet --> K["Kesin: bağlar"]
  C -- Hayır --> D{"Kaynak yazımın ilk harfi ad ya da takma adın ilk harfiyle aynı büyüklükte mi?"}
  D -- Evet --> K
  D -- Hayır --> S["Öneri: isCaseMismatch; kullanıcı seçmeden bağlamaz"]
```

**Eşleşme kuralları.**

| Konu | Kural |
|---|---|
| Kaynak | Uygulama `name` ve `aliases` üzerinden tanır. |
| Sınır | Eşleşme Unicode harf ve rakam sınırlarındadır. Sözcük içindeki ad eşleşmez. |
| Karşılaştırma | [Ad karşılaştırma anahtarı](vault-format.md#adlar-ve-karşılaştırma). Örnek çiftler o bölümdeki tablodadır. |
| Çok sözcüklü ad | Sözcükler arasında 1 ya da daha çok Unicode boşluk olabilir. Satır sonu olamaz. U+2028 ve U+0085 satır sonudur ve boşluğun yerine geçmez. |
| Örtüşme | Uygulama en uzun eşleşmeyi seçer. Eşit uzunlukta ad takma addan önce gelir. Sonra metinde önce başlayan eşleşme gelir. |
| Adaylar | Aynı yazıma uyan bütün farklı varlıklar aday kalır. |
| Ek | Adın hemen ardından gelen ve `'` ya da `’` ile başlayan ek bağlantının dışında kalır. |

**Taranmayan yazımlar.**

| Yazım | Neden |
|---|---|
| Var olan wikilinkler ve `[metin](hedef)` Markdown bağlantılarının tamamı | Zaten bağlantı. |
| Satır içi kod, kod çiti satırları | Kod. |
| Belge düzeyindeki çağrıda frontmatter satırları | Yapı. |
| `://` içeren boşluksuz parça | Adres. |
| İçinde `@` geçen boşluksuz parça, örneğin e-posta | Adres. Sözcük başındaki açık anmanın `@` işareti bu dışlamanın istisnasıdır. |
| Harf.harf biçiminde noktayla birleşen boşluksuz parça | Alan adı benzeri. |
| `#` ya da `^` ile başlayan boşluksuz parça | Etiket ya da kimlik. |
| Önünde boşluk olmadan `[`, `!`, `\`, `#`, `^` ya da `\|` bulunan anma | Kaçırılmış ya da kapanmamış bağlantı yazımı. Düz metin kalır. |
| Hemen arkasında `]` bulunan anma | Kapanmamış bağlantı yazımı. Düz metin kalır. |

**Uygulama tamamı rakam olan adı yalnız `@` ile bağlar.**

| Yazım | Sonuç |
|---|---|
| `12 kişi`, `12 Ekim 2026`, `(12)`, `12'de`, `1. Elma`, `Tel: 0212 555 12 12`, `12:30`, `12.10.2026`, `12+5`, `34 plakalı araç` | Anma değil. Metin olduğu gibi kalır. |
| `@12` | `[[12]]` |
| `@12'de` | `[[12]]'de` |
| `@12:30` | `[[12]]:30`. Uygulama yalnız adı bağlar; ardındaki `30` çıplak yazımdır. |
| `Daire 12` | `[[Daire 12]]` |
| `Daire 12:30` | `[[Daire 12]]:30` |
| `[[12]]`, `[[Hedef\|12]]` | Var olan bağlantı. Uygulama okur ve değiştirmez. |
| `[[12]]:30`, `[[Deniz]]:12` | Yeniden taramada yeni anma çıkmaz. |

- Kural, tamamı rakam olan ad ya da takma ad içindir: `12`, `2026`, `34`. Böyle bir ad çıplak yazıldığında anma değildir. Yazma yolu ve çevredeki karakterler fark etmez.
- Açık anma birden çok varlığa uyuyorsa öteki adlardaki gibi belirsizdir. Uygulama kullanıcı seçmeden bağlamaz.
- Rakam, hangi yazıda olursa olsun Unicode ondalık rakamıdır: ASCII `12`, Arap-Hint `١٢`, tam genişlik `１２`.
- Kesir, üst simge, Roma rakamı ve tuş emojisi rakam değildir: `½`, `²`, `Ⅻ`, `1️⃣`. Bunlardan oluşan ad bu kurala girmez.
- Kural varlığa değil yazıma bakar. Örnek: adı `Otoyol`, takma adı `34` olan varlıkta yalnız `34` yazımı `@` ister. `Otoyol` yazımı `@` istemeden eşleşir.
- İçinde rakamdan başka karakter bulunan adlar kurala girmez ve öteki adlar gibi eşleşir: `Daire 12`, `3. Kat`, `7/24`, `12 5`.
- Bağlanmamış anmalar sorgusu da çıplak rakam yazımlarını listelemez. Sorgu, `@` ile yazılıp bağlanmamış olanı listeler.

**Uygulama satırın yapısını taramaz.**

| Satır | Taranan | Taranmayan |
|---|---|---|
| Görev satırı: hangi dosyada ya da bölümde olursa olsun, Diary bölümü dahil | Yalnız görevin metni | Liste işareti, kutu, tanınan alanlar, uygulamanın okumadığı `⏳` ve `➕` tarihleri, sondaki `^kimlik` |
| Events bölümündeki olay satırı | Olay metni | Liste işareti, baştaki saat, kimlik |

- Tanınan alanlar: `📅`, `🛫`, `✅` ile tarihleri, öncelik işaretleri, `#project/...`, `🔁` ile kuralı.
- Uygulamanın okuyamadığı `🔁` kuralı da bittiği yere kadar alandır: sonraki alan, bağlantı, satır içi kod ya da satır sonu.
  - Uygulama kuraldaki adı ve açık `@` anmasını tanımaz. Örnek: `🔁 her hafta Deniz ile` olduğu gibi kalır.
- Obsidian Tasks'ın `⏳` ve `➕` tarihleri: işaret, tek boşluk, geçerli ISO tarih.
- Alan gibi görünen ama alan olmayan yazım metindir. Uygulama o yazımı öteki kurallarla tarar. Örnekler: ardından geçerli tarih gelmeyen `📅`; görev olmayan satırdaki `📅 2026-10-12`.
- Bu tanım tektir. Yazarken tanıma da bağlanmamış anmalar sorgusu da aynı tanımı kullanır.

**Açık anma ve kesinlik.**

| Konu | Kural |
|---|---|
| Açık anma | `@` yalnız önünde harf ya da rakam yokken açık anmadır. |
| Bilinen adda `@` | Uygulama `@` işaretini kaldırır ve yalnız adı bağlar. |
| Bilinmeyen açık anma | Uygulama `@` sonrasındaki, büyük harfle başlayan en çok 4 sözcüğü bildirir. Satır sonu, noktalama ya da küçük harfle başlayan sözcük diziyi bitirir. Kesmeyle başlayan ek dışarıda kalır. Uygulama bilinmeyen açık anmayı bağlamaz. |
| Kesin eşleşme | Tek aday var ve kaynak yazımın ilk harfi adın ya da eşleşen takma adın ilk harfiyle aynı büyüklükte. Uygulama kesin eşleşmeyi kendiliğinden bağlar. |
| Harf büyüklüğü farkı | Uygulama eşleşmeyi `isCaseMismatch` ile öneri olarak bildirir. Kullanıcı seçmeden bağlamaz. Açık `@` anmasında bu fark kesinliği bozmaz. |
| Birden çok aday | Puan ne olursa olsun belirsizdir. Uygulama kullanıcı seçmeden bağlamaz. |
| Aday sıralaması | Uygulama en olası adayı üstte önerir. Puan ve sıra: [Varlık tanıma](#varlık-tanıma), "Bağlam puanı" ve "Sıralama" satırları. |
| Sıralama ölçütleri | Dosyada durmaz. Uygulama ölçütleri indeksten hesaplar. |
| Bağlanmış anma | Uygulama yeniden tanımaz. |
| Bekleyen anmalar | Öneri, belirsiz ve bilinmeyen anmalar metinde kalır. Uygulama onları yeniden bildirir. |

### Görüşme ritmi hatırlatması

**Tablo görüşme ritmi hatırlatmasına kimin hangi gün girdiğini gösterir: `CadenceReminderPlan`.**

| Konu | Kural |
|---|---|
| Sıklık | 7 günlük pencerede günde en çok 1 bildirim. |
| Kimler | Yalnız `cadence_days` değeri olan ve o gün vadesi gelen kişiler. Vade: son görüşmeden bu yana geçen gün ritme eşit ya da büyük. |
| Dışarıda kalan | Ritmi olmayanlar, hiç görüşülmemişler, duraklatılanlar ve erteleme günü (o gün dahil). Erteleme pencere içinde biterse kişi ertesi gün hesaba yeniden girer. |
| Yineleme | Bildirilen kişi, o günden sonra görüşülmediyse en erken ritminin dörtte biri kadar gün sonra yeniden girer. Tam bölme, en az 3 gün. |
| Son bildirim günü | Cihazda, kasa yoluna göre durur. Uygulama planlanan her bildirimin çalma anını tutar. Uygulama anı geçmiş bildirimi çalmış kabul eder. Neden: uygulama kapalıyken teslimatı göremez. |
| Geri çekilen | Plan yenilemesinde geri çekilen ve çalmamış bildirim sayıma girmez. Saat tercihi ya da kasa değişse de kural aynıdır. |
| Kayıt düşmesi | Ritmi kalmayan, silinen ya da yeniden adlandırılan kişinin kaydı düşer. |
| Yenileme | Yeni görüşme ya da ritim, erteleme veya duraklatma değişikliği planı öteki hatırlatmalarla aynı yenilemede kurar. Tercih kapanınca uygulama planlı `people-` bildirimlerini siler. |

### Tarihsiz görevler

Tarihsiz görev oluşturulduğu günün dosyasında kalır. Görevin hangi ekranda göründüğünü [Ekranlar](screens.md#tarihsiz-görevler) söyler.

### Yıl dönümleri

| Durum | Yıl dönümü |
|---|---|
| Kişi dosyasında tarih türündeki alan | Evet. Değer `YYYY-MM-DD` yazımıyla tarih okunmalıdır. |
| Kayıtlı özel tip dosyasında tarih türündeki alan | Evet. Kişi dosyasıyla aynı yorum. |
| Konum dosyasındaki tarih alanı | Hayır. |
| `cadence_days`, `cadence_snoozed_until`, `cadence_paused` | Hayır, hangi dosyada olursa olsun. `cadence_snoozed_until` tarih türündedir ama yıl dönümü değildir. |
| Kaynak yılı bu yıldan büyük | Satır yok. |
| İlk yıl dönümü henüz gelmedi | Satır yok. |
| Karşılaşılan gün kaynak tarihin kendisi: 0. yıl | Satır yok. |
| 29 Şubat, artık olmayan yıl | Uygulama 28 Şubat'ta anar. |

Yıl dönümünün etiketi alanın kendi adıdır. Yıl dönümü hesabı anahtar adına göre dallanmaz. Tek istisna [doğum günü alanıdır](vault-format.md#doğum-günü-alanı). Yıl dönümü bir yorum kuralıdır; yeni alan ya da sözdizimi eklemez.

### Zincir

**Günlük hedefte kaçırma affı: zincir günü kazanılmamış geçmiş örnekleri.**

| Günler | Sonuç |
|---|---|
| Pzt yapıldı, Sal yapıldı, Çar kaçtı, Per yapıldı, Cum yapıldı | Uygulama Çar'ı affeder. Zincir 4. |
| Yapıldı, yapıldı, kaçtı, yapıldı | Uygulama kaçırmayı affeder. Affedilen gün zinciri korur ama zincire eklenmez. Zincir 3. |
| Yapıldı, kaçtı, yapıldı | Af yok: kaçırmanın önünde iki yapılmış gün yok. Zincir 1. |
| Yapıldı, kaçtı, kaçtı, yapıldı | Art arda 2 kaçırma. Af yok. Kaçırmalar zinciri keser. |
| Yapıldı, kaçtı, yapıldı, kaçtı, yapıldı | Af yok: hiçbir kaçırmanın önünde iki yapılmış gün yok. Zincir 1. En uzun zincir 1. |
| Yapıldı, yapıldı, kaçtı, yapıldı, kaçtı, yapıldı | Uygulama ilk kaçırmayı affeder. İkinci kaçırmanın önündeki iki günden biri affedilmiş gündür ve yapılmış sayılmaz: af yok. Zincir 1. En uzun zincir 3. |
| Kaçtı, yapıldı, yapıldı, kaçtı, yapıldı | Uygulama ikinci kaçırmayı affeder. Zincir 3. |
| Pzt–Cum yapıldı, Cmt kaçtı, Pazar sabahı, bugün henüz yapılmadı | Zincir 5. `isPendingToday` döner. |
| Aynı hafta, Pazar yapıldı | Uygulama Cmt'yi affeder. Zincir 6. |
| Aynı hafta, Pazar da yapılmadı, ertesi gün | Art arda 2 kaçırma. Zincir 0. |
| Dün ve önceki gün birlikte kaçtı, bugün henüz yapılmadı | Bekleme zinciri korumaz. Zincir 0. |

| Konu | Kural |
|---|---|
| Zincir tanımı | Verilen günün döneminden geriye ardışık başarılı dönem sayısı. |
| Bekleyen güncel dönem | Güncel dönem henüz başarılı değilse sayım önceki dönemden başlar. `isPendingToday` bayrağı döner. Haftalık ve yıllık hedefte bayrak, güncel dönemin henüz başarılı olmadığını söyler. |
| Haftalık ve yıllık hedef | Başarısız ya da kayıtsız dönem zinciri keser. Af yoktur. |
| En uzun zincir | Verilen güne kadarki en uzun ardışık başarılı dönem dizisi. |
| Günlük hedefte başlangıç | Aynı kural: bugün henüz başarılı değilse sayım dünden başlar ve `isPendingToday` döner. |
| Yapılmış gün | Gün katkısı ≥ `target`. Dönem kuralıyla aynı eşik. |
| Kaçırma | Gün yapılmamış: `false`, eşik altı, `0`, kayıt yok ya da tür uyuşmazlığı. |
| Kaçırma affı | Bir takvim günü yapılmamışsa ve önceki iki takvim günü ile sonraki takvim günü yapılmışsa uygulama o günü affeder. Affedilen gün yapılmış gün sayılmaz: başka bir kaçırmanın önceki iki gününden biri olamaz. Uygulama affedilen günü zincir sayısına eklemez. |
| Art arda kaçırmalar | Af yoktur. Bakiye varsa her kaçırma 1 [zincir günü](#zincir-günü) harcar; bakiye yetmeyen ilk kaçırma zinciri kırar. |
| Af zamanı | Af yalnız bugünden önceki günlere geçerlidir. |
| Dün kaçtı, önceki iki gün yapıldı, bugün henüz yok | Dün henüz affedilmiş değildir ama zinciri de düşürmez. Bugün dünü hâlâ affettirebilir. Bu nedenle uygulama zinciri dünden önceki günden sayar ve `isPendingToday` döner. |
| Dün kaçtı, önceki iki günden biri yapılmadı ya da affedildi, bugün henüz yok | Zincir günü varsa dünün harcaması bekler ve zincir korunur. Yoksa zincir 0. `isPendingToday` döner. |
| Beklemenin etkisi | Bekleme yalnız güncel zinciri etkiler. En uzun zincir ve ısı haritası yalnız kesinleşmiş affı sayar. Dün haritada `none` ya da kısmi kalır. |
| Affedilmeyen kaçırmalar | Hedefin ilk ve ikinci günü, önünde iki yapılmış gün olmayan kaçırma, baştaki kaçırma ve arkası yapılmamış sondaki kaçırma. |
| Günlük hedefte en uzun zincir | Aynı af ve zincir günü kuralıyla (harcanan günler zinciri köprüler), ilk kayıttan verilen güne kadar. |
| Gün tanımı | Gün `CalendarDate` değeridir. Saat dilimi bir takvim gününü bölmez ya da birleştirmez. Yaz saati geçişi de tek gündür. |
| Dinlenme günü | Yoktur. Af kuralı her zaman açıktır ve ayar değildir. |

### Zincir günü

Günlük hedefte aşağıdaki kural kaçırma affından sonra uygulanır. Yukarıdaki af örnekleri zincir günü kazanılmamış geçmiş içindir.

| Konu | Kural |
|---|---|
| Kazanım | Mevcut zincirdeki her 7 yapılmış gün 1 zincir günü kazandırır: 7., 14., 21. … yapılmış gün. Affedilen ve zincir günüyle kapatılan günler sayacı artırmaz. |
| Tavan | Bakiye en çok 3'tür. Sayaç devam eder; tavan doluyken kazanım eşiğine gelen ödül düşer, sonraya saklanmaz. |
| Öncelik | Önce önceki iki gün ve sonraki gün yapılmışsa ücretsiz af uygulanır. Af yoksa 1 zincir günü harcanır. |
| Harcama | Kapatılan gün yapılmış sayılmaz; zincir ve en uzun zincir sayısını, katkıyı ve skoru artırmaz. Art arda kaçırmalar ayrı ayrı harcanır. |
| Kırılma | Af ve bakiye yoksa zincir kırılır; bakiye ve 7'lik kazanım sayacı sıfırlanır. En uzun zincir korunur. |
| Bekleme | Bugün yapılmamışsa bugün için harcama yoktur. Dün kaçmışsa ve af ihtimali ya da bakiye varsa dünün kararı bugün bitene kadar bekler; dün için henüz harcama kaydedilmez. Önceki kaçırmalar kesinleşir; zinciri kırmışlarsa bekleme onu geri getirmez. |
| Türetme | Bakiye (`graceDaysAvailable`) ve kesinleşmiş harcama tarihleri (`graceSpentDays`) kayıtlardan hesaplanır. Harcama listesi eski zincirlerdeki tarihleri de içerir; kırılınca yalnız bakiye sıfırlanır. Dosyaya ya da indekse yeni alan yazılmaz. |
| Kapsam | Haftalık, yıllık ve kilometre taşı hedeflerinde bakiye 0, harcama listesi boştur. Dönem özeti aynı hesabı dönem sonu itibarıyla kullanır; son gün bu tablonun "Bekleme" satırındaki gibi bekleyen gündür. |

`✓` yapılmış, `✗` kaçırılmış, `○` bugün henüz yapılmamış; diziler soldan sağa ilerler ve son simge bugündür.

| Dizi | Sonuç |
|---|---|
| `✓×7 ✗ ✓` | Kaçırma önce ücretsiz affedilir. Zincir 8, bakiye 1, harcama yok. |
| `✓×14 ✗ ✗ ✓` | İki kaçırmaya 2 zincir günü harcanır. Zincir 15, bakiye 0, en uzun 15. |
| `✓×28` | Zincir 28, bakiye 3; 28. günün ödülü düşer. |
| `✓×28 ✗ ✗ ✓×6` | İki harcama sonrası zincir 34, bakiye 1; düşen ödül geri gelmez. |
| `✓ ✗ ✓` | Bakiye ve af yok; zincir 1, en uzun 1. |
| `✓×7 ✗ ○` | Zincir 7, bakiye 1; dün henüz affedilmiş ya da harcanmış değildir, `isPendingToday = true`. |
| `✓×7 ✗ ✗ ○` | İlk kaçırma 1 hak harcar; ikinci kaçırma için bakiye ve af yoktur. Zincir 0, bakiye 0, en uzun 7. |

### İlerleme skoru

| Konu | Kural |
|---|---|
| Kapsam | Yalnız günlük hedef. Haftalık ve yıllık hedeflerde skor yoktur. |
| Değer | Son 30 takvim gününün başarı yüzdesi: 0–100 tam sayı, `(başarılı gün × 100) / gün sayısı`. Uygulama kesri atar. |
| Pencere sonu | Bugün başarılıysa bugün, değilse dün. Bugün henüz yapılmadıysa paydaya girmez. |
| Pencere başı | İlk kaydın günü. Daha önceki günler paydaya girmez. Geçmiş 30 günden kısaysa payda penceredeki gün sayısıdır. |
| Affedilen ve kısmi gün | Affedilen gün başarılı değildir ve paydaya girer. Eşik altı gün de başarılı değildir. |
| Ölçülen gün yok | Hiç kayıt yoksa ya da ilk kayıt henüz yapılmamış bugünse skor yoktur. Arayüz skoru göstermez ve 0 yazmaz. |
| Dönem özeti: bitmiş dönem | Pencere dönemin son günüyle biter. O gün kaçırılmış olsa da paydaya girer. Uygulama zinciri dönemin son günü itibarıyla hesaplar. |
| Dönem özeti: süren ya da başlamamış dönem | Bugünkü skor görünür. Henüz gelmemiş günler kaçırma değildir. Uygulama zinciri bugün itibarıyla hesaplar. |
| Zincir farkı | Bu 2 zincir sayısının farkı. |

### Isı haritası

| Gün katkısı | İşaret |
|---|---|
| Boolean `true` | Tam |
| `false`, eksik kayıt, sayısal `0` | Yok |
| Pozitif sayı, `target` altında | Kısmi |
| Pozitif sayı, `target` ya da üstü | Tam |
| Günlük hedef, bugünden önceki affedilen gün, katkı yok | `forgiven` |
| Günlük hedef, bugünden önceki affedilen gün, katkı sıfırdan büyük ama hedefin altında | `forgivenPartial`: kısmi emek görünür kalır. |

- Harita iki ucu dahil aralıktaki her gün için işaret verir.
- Haftalık ve yıllık haritada af işareti yoktur. Başarı ayrı dönem toplamıdır; harita günlük katkıyı gösterir.
- Açık harita aralığı gelecek kayıtlarını da gösterebilir.
- Yıl toplamı, güncel yılın verilen güne kadarki katkılarıdır. Yıllık ilerleme bu toplamı hedef miktarla karşılaştırır.

Zincir, en uzun zincir, zincir günü bakiyesi, harcanan günler ve ilerleme dosyada durmaz. Uygulama hepsini gün dosyalarındaki kayıtlardan hesaplar.

## Dosya koordinasyonu

**Şema `Core` arayüzünün App katmanında `NSFileCoordinator`'a bağlanmasını gösterir.**

```mermaid
flowchart LR
  subgraph CoreTarafi["Core: VaultStore"]
    Arayuz["FileCoordination arayüzü, Sendable"]
    Dogrudan["DirectFileCoordination: varsayılan, gövdeyi doğrudan çalıştırır"]
  end
  subgraph AppTarafi["App"]
    Sistem["SystemFileCoordination"]
    Koordinator["NSFileCoordinator"]
  end
  Arayuz --> Dogrudan
  Arayuz --> Sistem
  Sistem --> Koordinator
  IndexStore["IndexStore"] -->|"her VaultStore'a verir"| Sistem
  Ice["İçe aktarma"] -->|"her VaultStore'a verir"| Sistem
```

`Core`'daki `FileCoordination` arayüzü okuma, değiştirme, iki URL'li taşıma, iki URL'li birleştirme ve silme niyetlerini host katmanına iletir. Varsayılan `DirectFileCoordination` gövdeyi doğrudan çalıştırır. App arayüzü `SystemFileCoordination` ile `NSFileCoordinator` üzerinde uygular. `IndexStore` ve içe aktarma, açtıkları her `VaultStore`'a bu uygulamayı verir.

**Tablo her niyetin `NSFileCoordinator` seçeneğini gösterir.**

| Niyet | `NSFileCoordinator` çağrısı | Neden |
|---|---|---|
| Okuma | Seçeneksiz okuma koordinasyonu | Dosyayı sunan uygulama güncel baytları verir |
| Değiştirme | `.forMerging` yazması | Dosyayı sunan uygulamalar önce kaydeder; gövde güncel baytları okur |
| Taşıma | İki URL'li tek yazma: kaynak `.forMerging`, hedef `.forReplacing` | Kaynak düz dosyadır ve taşımadan önce gövde içeriği yeniden yazar. `.forMoving` düz dosyada etkisizdir ve iki seçenek birbirini dışlar |
| Taşıma, hedef kaynağın kendisi | Hedef seçeneksiz | Büyük ve küçük harf duyarsız birimde yalnız harf boyu değişen ad. `.forReplacing` dosyayı sunan uygulamaya silinme bildirirdi |
| Birleştirme | İki URL'li tek yazma: kaynak `.forDeleting`, hedef `.forMerging` | Gövde kaynağı okur ve en son siler; kaynağı sunan uygulama silinmeye yol verir. Gövde hedefi güncel baytlarından yeniden yazar; hedefi sunan uygulama önce kaydeder |
| Silme | `.forDeleting` yazması | Tek URL'li silme niyeti |

**Tablo hangi zincirin hangi koordinasyon sınırında çalıştığını gösterir.**

| Zincir | Sınır |
|---|---|
| Oku → dönüştür → atomik yaz → indeks güncellemesi | Tek değiştirme koordinasyonu |
| Yeniden adlandırmanın kaynak ve hedef yazması ve geri alması | Tek taşıma koordinasyonu |
| Yeniden adlandırmanın bağlantı güncellemeleri | Dosya başına değiştirme koordinasyonu |
| Taşıma bildirimi | Sınırın içinden: taşımadan hemen önce `item(at:willMoveTo:)`, yalnız başarılı taşımadan sonra `item(at:didMoveTo:)` |
| Gün kopyası birleştirme | Gün dosyası varsa tek `.merge(kopya → gün)` sınırı. Gün dosyası yoksa tek `.move(kopya → gün)` sınırı. Gün dosyası `.merge` içinde yok olursa taşıma aynı sınırda yapılır |

Taşıma bildirimi sınırın içinden gider, çünkü `NSFileCoordinator` dosya sunucularına bu bildirimi aynı koordineli bloktan ister. İndeks güncellemesi yazmayla aynı sınırdadır. Bu yüzden `VaultIndex` ve `VaultStore`'a verilen dosya okuyucuları koordinasyon başlatmaz.

### Yeniden adlandırmanın koordinasyon kapsamı

**Tablo bağlantı güncellemesinin hangi dosyaları koordine ettiğini gösterir.**

| Dosya grubu | Bulan | Ne olur |
|---|---|---|
| İndeksin, yeniden adlandırılan dosyaya bağlantı satırı tuttuğu dosyalar | İndeks | Dosya başına değiştirme koordinasyonu; güncelleme yazar |
| Ham frontmatter alanında eski adı anan dosyalar | Koordinasyonsuz okuma | Güncelleme dosyayı yazmaz. Yalnız `rawField` olarak bildirir. Bildirimi koordineli okumanın baytlarından üretir |

Ham alanlar bağlantı satırı değildir; bu yüzden tarama onları koordinasyonsuz okur. Kök dizinin okuma koordinasyonu içindeki dosyaların sunucularına ulaşmaz. Ne kaydetme ne okuma bildirimi gider. Bu yüzden tarama kök koordinasyonunu kullanmaz. Bedeli: başka bir düzenleyicide kaydedilmemiş ham alan değişikliği bildirimde görünmeyebilir.

### Çağrı kuralları

**Tablo `SystemFileCoordination` çağrılarının kurallarını gösterir.**

| Kural | Neden |
|---|---|
| Çağrılar eşzamanlıdır ve gövdeyi çağıran iş parçacığında bir kez çalıştırır | Gövde yazma kuyruğunda ya da okuma kuyruğunda kalır |
| Zaman uyumsuz `coordinate(with:queue:byAccessor:)` kullanma | Kuyrukta beklemek kilitlenmeye yol açar |
| Bir `NSFilePresenter` eklenirse `presentedItemOperationQueue` değeri asla kasa yazma kuyruğu olmasın | Sunucu yazma kuyruğunu beklerse kilitlenme olur |
| `VaultIndex`'e koordine eden okuyucu verme | İndeks güncellemesi yazmanın sınırı içindedir; iç içe koordinasyon kilitlenmeye yol açar |
| Koordinatörün verdiği yeni URL'yi kullanma | `Core` istediği URL'leri kullanmaya devam eder |
| Sunucu kaydedemezse ya da host erişimi reddederse gövde çalışmasın | Çağrı koordinatörün hatasını atar. `VaultStore` indeksi hiçbir zaman dosyadan önce güncellemez |
| `persist` ve `atomicWrite` içinde iç içe koordinasyon başlatma | Bu ikisi zaten açık sınırın içinde çalışır |
| İndeks veritabanını koordine etme | Veritabanı kasa dışında, uygulamaya özel konumdadır |

Uygulamanın kendi dosya sunucusu yoktur; yol haritasında da planlı iş yoktur. İndeks taraması ve yenileme dosyaları koordinasyonsuz okur.

### Okuma kuyruğu

**Şema kasa başına iki kuyruğu gösterir.**

```mermaid
flowchart LR
  subgraph Kasa["Kasa kökü başına"]
    YazmaKuyrugu["Yazma kuyruğu: seri, 1 işlem"]
    OkumaKuyrugu["Okuma kuyruğu: en çok 4 okuma birlikte"]
  end
  Yazmalar["Yazmalar"] --> YazmaKuyrugu
  Belge["document(at:): koordineli okuma"] --> OkumaKuyrugu
  OkumaKuyrugu -->|"indirilmemiş iCloud dosyası"| Bekle["Yalnız o okuma bekler"]
```

Yazmalar kasanın yazma kuyruğunda, `document(at:)` okuması kasanın okuma kuyruğunda bekler. Okuma kuyruğu bir Foundation işlem kuyruğudur; aktör, Swift eşzamanlılık havuzu ya da yazma kuyruğu değildir. İndirilmemiş bir iCloud dosyasının okuma koordinasyonu indirme bitene kadar sürer. Bu sürede yalnız o okuma bekler; aynı kasanın yazmaları, öteki okumaları ve ana iş parçacığı çalışmaya devam eder. Okumaların birbirine göre sırası yoktur. 4 okumalık sınır, art arda bekleyen indirmelerin her birinin bir iş parçacığı tutmasını önler.

**NOT:** Dört okuma indirme beklerken beşinci okuma sıra bekler, örneğin günün sayfası.

### Konum dosyası önbelleği

**Şema yer dosyasının ne zaman yeniden okunduğunu gösterir.**

```mermaid
flowchart TD
  Basla["Yazma ya da yenileme sonrası tanıma yenilemesi"] --> Imza["Okumadan önce imzayı al"]
  Imza --> Degisti{"İmza bellektekiyle aynı mı"}
  Degisti -->|"evet"| Bellek["Bellekteki baytları kullan"]
  Degisti -->|"hayır, ya da imza alınamadı"| Oku["Koordineli okuma"]
  Oku --> Basarili{"Okuma başarılı mı"}
  Basarili -->|"evet"| Sakla["Baytları imzayla sakla"]
  Basarili -->|"hayır"| Atla["Saklama; sonraki yenileme yeniden okur"]
```

`IndexStore` her yazma ve yenilemeden sonra konum dosyalarını koordinatlar için okur. İmza şunları içerir: aygıt, inode, boyut, içerik değişiklik zamanı, öznitelik değişiklik zamanı. Dışarıdan değişen, yeniden adlandırmayla yola gelen ya da imzası alınamayan dosyayı `IndexStore` yeniden okur. Değişmeyen dosyanın okuması koordinasyondan geçmez. Bu yüzden dosyayı sunan bir uygulamanın kaydedilmemiş değişikliği, o uygulama kaydedip imza değişince görünür. İmza ve okuma aynı kasaya aittir: yenileme sürerken başka kasa açılırsa `IndexStore` dosyayı yenilemenin başladığı kasadan okur.

## İndeks

**Şema indeks tablolarını ve aralarındaki ilişkiyi gösterir. Şema yalnız anahtar ve ilişki sütunlarını çizer; tam sütun listesi aşağıdaki tablodadır. `search` FTS5 tablosudur ve yabancı anahtar taşımaz.**

```mermaid
erDiagram
  files ||--o| entities : "varlık dosyası"
  entities ||--o{ aliases : "takma ad"
  entities ||--o{ entity_fields : "alan"
  files ||--o{ blocks : "blok"
  files ||--o{ links : "kaynak dosya"
  blocks |o--o{ links : "kaynak blok"
  files |o--o{ links : "çözülen dosya"
  files ||--o{ goal_logs : "hedef kaydı"
  files ||--o{ search : "arama metni"
  files {
    TEXT path PK
    TEXT kind
    TEXT date
    REAL modified
    INTEGER size
    TEXT digest
    BOOLEAN readable
    REAL changed
    INTEGER inode
    REAL verified
  }
  entities {
    TEXT file PK
    TEXT kind
    TEXT name
    TEXT qualifier
    TEXT comparisonKey
    TEXT goalKey
  }
  aliases {
    TEXT file PK
    INTEGER ordinal PK
    TEXT name
    TEXT comparisonKey
  }
  entity_fields {
    TEXT file PK
    TEXT key PK
    TEXT kind
    TEXT value
  }
  blocks {
    TEXT file PK
    INTEGER ordinal PK
    TEXT kind
    TEXT text
    TEXT identifier
    BOOLEAN ownsIdentifier
  }
  links {
    TEXT file PK
    INTEGER ordinal PK
    INTEGER block
    TEXT targetKey
    TEXT resolvedFile
  }
  goal_logs {
    TEXT file PK
    TEXT key PK
    TEXT date
    TEXT kind
    TEXT value
  }
  search {
    TEXT file
    INTEGER block
    TEXT text
  }
  entity_type_state {
    TEXT signature
  }
```

**Tablo indeksin genel kurallarını gösterir.**

| Konu | Kural |
|---|---|
| Konum | Her cihazda yerel, kasanın dışında. Eşitleme indeksi taşımaz |
| Yeniden üretim | Uygulama indeksi dosyalardan eksiksiz yeniden üretebilir. İndeks bozulursa uygulama indeksi siler ve yeniden kurar |
| Dosya adı | İndeks kasa yolunun SHA-256 özetiyle adlandırılmış ayrı bir Application Support veritabanındadır |
| Şema sürümü | Veritabanı sürümü tutar: `PRAGMA user_version = 10`. Uygulamanın beklediği sürümle uyuşmazsa uygulama bütün tabloları siler ve güncel boş şemayı kurar. Şema göçü yok |
| Doldurma | Çağıran indeksi `rebuild(vaultRoot:)` ile ya da boş indekste tam kurulum yolunu kullanan `refresh(vaultRoot:)` ya da `update(paths:vaultRoot:)` ile dosyalardan doldurur |
| Bozuk veritabanı | Açılışta SQLite NOTADB ya da CORRUPT hatası gelirse uygulama dosyayı ve `-wal`/`-shm`/`-journal` yardımcılarını siler ve boş şemayı kurar. Diğer hataları fırlatır |

**Tablo her indeks tablosunun içeriğini gösterir.**

| Tablo | Anahtar | İçerik |
|---|---|---|
| `files` | NFC yol birincil anahtarı; tarih indeksi | Tür, gün tarihi, değişiklik zamanı (`mtime`), bayt boyutu, SHA-256, UTF-8 okunabilirliği, durum değişikliği zamanı (`ctime`), inode, son doğrulama anı |
| `entities` | Dosya; karşılaştırma anahtarı indeksi `entity_names` | Tip, görünen ad, ayırt edici, karşılaştırma anahtarı, hedef alanları: `goalKey`, `period`, `goalKind`, `target`, `unit` |
| `aliases` | Dosya + sıra; karşılaştırma anahtarı indeksi `alias_names` | Takma ad ve karşılaştırma anahtarı |
| `entity_fields` | Varlık dosyası + üst düzey anahtar, bayt karşılaştırmalı; tür indeksi `entity_field_kinds` | Kişi, konum ve kayıtlı özel tip dosyalarının yalnız tarih `date`, sayı `number` ve evet/hayır `boolean` alanları |
| `blocks` | Dosya + sıfır tabanlı sıra | Tür, bir tabanlı dahil satır aralığı, metin, bölüm, saat, görev durumu ve ham durum, isteğe bağlı kimlik, başlık düzeyi, sahiplik |
| `links` | Kaynak dosya + sıra; indeksler `link_targets` (`targetKey`) ve `incoming_links` (`resolvedFile`) | Kaynak blok ya da frontmatter anahtarı ve kaydı, fiziksel satır ve bayt aralığı, hedef, indeksli `targetKey` karşılaştırma anahtarı, çapa türü ve metni, görünen metin, gömme, çözülen dosya |
| `goal_logs` | Dosya + hedef anahtarı; hedef anahtarı indeksi | Gün, değer türü, kaynak değer yazımı |
| `search` | FTS5 | Blok metinleri, varlık adları, takma adlar |
| `entity_type_state` | Tek satır | Dosyadan türeyen tip id imzası |

**Tablo tablo ayrıntılarını gösterir.**

| Tablo | Ayrıntı |
|---|---|
| `entity_fields` | Tür, `vault-format.md` tür kurallarıyla değerin yazımından gelir; indeks tip tanımındaki alan türüne bakmaz. Kaynak değer yazımı aynen kalır: `29.0290`, `TRUE`, `+5` |
| `entity_fields` | Dışarıda kalanlar: metin, tırnaklı her değer, boş, liste, eşlem, ham alanlar ve `type/name/qualifier/aliases`. Hedef, gün ve not dosyaları ile çözülemeyen frontmatter satır üretmez |
| `entity_fields` | İndeksleyici satırları öteki tablolar gibi açık silme listesiyle temizler: tam kurulumda ve artımlı güncellemede. Satırlar `snapshot()` sonucunun `entityFields` dizisinde yer alır |
| `entity_fields` | `entityFields(kinds:)` türleri süzer: nil tümünü, boş küme hiçbirini verir. Sonuç dosya ve anahtar bayt sırasındadır |
| `blocks` | Benzersiz kısmi indeks sahip kimlikleri korur. Tüm kimlikleri kapsayan `block_identifiers` indeksi artımlı sahiplik sorgusunu hızlandırır |
| `blocks` | Görev blokları geçerli bitiş, başlangıç ve tamamlanma tarihlerini, öncelik belirtecini, projeyi ve tekrarı taşır. Bitiş ve tamamlanma tarihleri indekslidir. Görev metni tanınan alanlardan arınmıştır |
| `links` | Çözülemeyen hedefin çözülen dosyası `NULL` kalır |
| `goal_logs` | Boolean değerler `true`/`false`, sayılar kaynak yazımı, diğer türler ham yazım taşır |
| `search` | NFC metin üzerinde `unicode61 remove_diacritics 0`. Arama kullanıcı sorgusunu boşluklarda böler; her parça çift tırnaklı deyimdir, son parça önek eşleşmesidir. Arama dosya ve blok sütunlarına bakmaz |

### Bağlantı çözümü

`VaultIndex` bağlantı çözümünü kendisi yapar. Karşılaştırma anahtarı `VaultFormat` içindeki tek `nameComparisonKey` işlevidir. İşlevin 4 adımı `vault-format.md`, "Adlar ve karşılaştırma" tablosundadır. `VaultStore` aynı anahtarla yeniden adlandırma hedeflerini bulur. Ad çakışması denetimleri `NameCollision` kullanır: `filenameIsTaken`, yer tutucu kardeşi, hedef adı. Anahtar ya da yalnız varsayılan küçük harf eşlemesi aynıysa ad doludur. Uygulamada üç yer aynı `NameCollision` kuralını kullanır. Bunlar rehberden içe aktarma planı (`ContactImportPlan`), ayırt edici sorusu (`MentionComposer`, `UnresolvedEntityModel`) ve hedef adı denetimidir (`GoalDefinitionModel`). Dizin bildirimi kapsamı (`IndexUpdate`) indeks gibi `nameComparisonKey` ile karşılaştırır. Arama varlık adı önekini eşler. `@` önerisi (`MentionComposer`) ve varlık listesi süzgeci (`EntityListQuery`) ad içindeki parçayı eşler. Üçü de `NameCollision`'ın iki okumasını kullanır: arama önekle (`hasPrefix`), öteki ikisi `occurs(in:)` ile.

**Tablo bağlantı hedefinin nasıl çözüldüğünü gösterir.**

| Hedef | Çözüm |
|---|---|
| Boş hedef | Kaynak dosya |
| `/` içeren hedef | Köke göre uzantısız yol. Baştaki `/` ve `./` düşer |
| Diğer hedefler | Uzantısız dosya adı |
| Çakışma | Kod noktası sırasındaki ilk yol |
| `name` ve `aliases` | Yalnız varlık aramasında |

### Tam yeniden üretim

**Şema `rebuild` adımlarını gösterir.**

```mermaid
flowchart TD
  Islem["Tek GRDB işlemi başlar"] --> Tara["Kasayı tara"]
  Tara --> Sembolik{"Sembolik bağlantı mı"}
  Sembolik -->|"evet"| Atla["İzlemeden atla"]
  Sembolik -->|"hayır"| UTF8{"Geçerli UTF-8 mi"}
  UTF8 -->|"hayır"| Okunamaz["Yalnız files satırı: okunamaz note"]
  UTF8 -->|"evet"| Yaz["Dosyayı bir kez oku; içerik ve bağlantı satırlarını yaz"]
  Yaz --> Coz["Dosyalar bitince bağlantıları yol ve anahtar tablolarıyla çöz"]
  Okunamaz --> Coz
  Coz --> Sonuc["RebuildResult: atlanan fiziksel yollar ve nedenleri"]
```

Tam yeniden üretim tek GRDB işlemi içinde tarar ve doldurur; hata eski içeriği korur. İndeksleyici okuma, tarama ve veritabanı hatalarını fırlatır. Aynı NFC yola dönüşen iki dosyadan fiziksel yolu bayt sırasında önce gelen girer. İndeksleyici belgeyi bellekte tutmaz.

**Tablo blok ayrıştırma kurallarını gösterir.**

| Konu | Kural |
|---|---|
| Paragraf | Olay ve görev aralıkları ve başlıklar dışındaki ardışık boş olmayan gövde satırları. Kod çitleri metin olarak dahildir |
| Başlık | Başlık paragrafı böler. Tanınan bölüm başlıkları blok üretmez. Diğer başlıklar `heading` bloğu olarak işaretsiz metin ve düzey taşır |
| Tanınmayan içerik | Tanınmayan bölüm ve ön içerik `other` taşır |
| İç içe görev | İndeks bağlantıyı en içteki bloğa bağlar |

### Artımlı güncelleme

**Şema `refresh` ve `update` yollarını gösterir.**

```mermaid
flowchart TD
  Cagri["refresh(vaultRoot:) ya da update(paths:vaultRoot:)"] --> Bos{"İndeks boş mu ya da tip id imzası değişti mi"}
  Bos -->|"evet"| Tam["Aynı işlem içinde tam kurulum; bütün yollar addedPaths içinde"]
  Bos -->|"hayır"| Kapsam["Kapsamı tara"]
  Kapsam --> Zaman{"mtime, ctime, inode ya da boyut değişti mi; damga yarışlı mı"}
  Zaman -->|"hayır"| Dokunma["Dosyaya dokunma"]
  Zaman -->|"evet"| Ozet{"SHA-256 aynı mı"}
  Ozet -->|"evet"| Meta["Yalnız gözlenen damgayı ve doğrulama anını güncelle"]
  Ozet -->|"hayır"| Icerik["Dosyanın tüm içerik satırlarını tek işlemde yenile"]
  Kapsam --> Eksik["Kapsamda eksik dosyaları sil"]
```

**Tablo, dosyayı yeniden okutan değişiklik işaretlerini gösterir.**

| İşaret | Yakaladığı durum |
|---|---|
| `mtime` ve boyut | Olağan düzenleme |
| `ctime` | Aynı boyutlu yerinde yazma. Kaba birimli diskte (FAT ve exFAT 2 sn, SMB ve NFS 1 sn) ya da geri alınmış `mtime` ile değişmeyen zaman |
| inode | Editörün yeni dosyayı eski dosyanın yerine taşıması |
| Yarışlı damga | Dosya son doğrulamadan önceki 2 sn içinde değişti. Aynı zaman adımındaki sonraki düzenleme hiçbir işareti değiştirmeyebilir. Bu yüzden indeks dosyayı damga aynı olsa da okur |

İndeks doğrulama anını ilk damgadan önce bir kez kaydeder. Her dosyanın damgasını dosyayı okumadan önce alır. Okuma sırasında gelen düzenleme bu yüzden eski bir damga bırakır ve sonraki tarama dosyayı yeniden okur. Yarışlı dosyanın özeti aynıysa indeks yalnız damgayı ve doğrulama anını yeniler. Dosya `mtime` değerinden 2 sn sonra doğrulanınca oturur ve yeniden okunmaz. Damga `stat` çağrısından gelir; Linux'ta da aynı alanlar okunur.

**Tablo tarama kapsamını gösterir.**

| Çağrı ya da bildirilen yol | Taranan kapsam |
|---|---|
| `refresh(vaultRoot:)` | Bütün kasa |
| `update(paths:vaultRoot:)`, dizin | Alt ağaç |
| `update(paths:vaultRoot:)`, dosya ya da silinmiş yol | Üst dizinin tek düzeyi |
| `update(paths:vaultRoot:)`, kök `""` | Bütün kasa |
| Harfe duyarsız ya da NFC eşleşen indeksli yol | Diskteki üst dizini ve aynı karşılaştırma anahtarındaki kardeş üst dizinleri, tek düzey |

`refresh(vaultRoot:)` ve `update(paths:vaultRoot:)` boş indekste tam kurulum yolunu kullanır. Boş indeks ilk açılışta, şema sürümü değişince ya da bozuk veritabanı silinince oluşur. Bu durumda bildirilen yol kasanın kalanını eksik bırakmaz. `refresh` ve `update` tip id imzası değişince aynı yolu kullanır; sonuç `rebuild` ile aynıdır. `update(paths:vaultRoot:)` bildirilen NFC kasa içi dosyalarla ve dizinlerle hem taramayı hem içeriği sınırlar. Silinen yollar gerçekten dolaşılan kapsamın alt kümesidir. Ayrıştırma ve indeks yazımı artımlıdır. Güncelleme kapsam dışı `files` satırlarına dokunmaz; `skippedPaths` tarama atlamalarını ve okunamayan dosyaları bildirir.

Birleşmiş gün dosyası belirlenimci zaman taşır; yazma `ctime` değerini değiştirdiği için artımlı tarama aynı boyutlu farklı içeriği de okur. App bağlantısı birleşen günü yazma kuyruğunda yayımlar (`IndexStore+DayCopyMerge`); Core aynı sınırda indeksi günceller. Core sonucu `dayFileChanged` alanıyla gün dosyasının yazıldığını ya da taşındığını bildirir.

Güncelleme değişen yolların dosya adı ve yol anahtarlarına sahip bağlantıları yeniden çözer. Çözülmüş yinelenen adlar ve yeni içerikteki bağlantılar da bu kümeye girer; `name` ve `aliases` varlık araması içindir. Güncelleme eski ve yeni blok kimliklerinin sahipliğini yol ve dosya içi sıra üzerinden yeniden hesaplar. Hata tüm değişiklikleri geri alır. Ortak `RebuildResult` eklenen, güncellenen ve silinen NFC yolları ve kapsamda atlanan fiziksel yolları bildirir.

### Dosya başına okuma ve bildirim kapsamı

`blocks(inFile:)` ve `links(inFile:)` bir dosyanın blok ve bağlantı satırlarını kaynak sırasıyla döner. `contents(ofFile:)` aynı dosyanın bütün tablo dilimlerini tek okuma işleminde verir. Tablolar: `files`, `entities`, `aliases`, `blocks`, `links`, `goal_logs`, `entity_fields`. Dosya yoksa sonuç `nil` olur.

`update` bildirim kapsamını kasa köküne göre ad karşılaştırma anahtarıyla (`nameComparisonKey`) karşılaştırır. Yol bildiren bir izleyici yeniden adlandırmada eski ve yeni yolu bildirir. Eksik bildirimleri sonraki `refresh` düzeltir. İndeks kökü bir kez gerçek yola çözer. Silinmiş bildirimlerde indeks en yakın mevcut üst dizinin gerçek yoluna kayıp kuyruğu ekler. Böylece `/private` yol yazımları aynı kasa kimliğinde birleşir.

## Eşitleme

**Tablo eşitleme parçalarını gösterir.**

| Parça | Durum |
|---|---|
| Kasa konumu | iCloud kapsayıcısında `Documents/Kenet`, uygulamanın yerel `Documents/Vault` klasörü ya da kullanıcının seçtiği klasör |
| `VaultStore` yazmaları ve belge okumaları | `NSFileCoordinator` ile koordineli: `SystemFileCoordination` |
| İndeks taraması | Koordinasyonsuz |
| İçe aktarmanın klasör, şablon ve ayar dosyası oluşturması | Koordinasyonsuz |
| Dosya sunucusu `NSFilePresenter` | Yok |
| İndirilmemiş dosya için açık indirme isteği `startDownloadingUbiquitousItem` | Uygulama yalnız iCloud kasasında, yer tutucu başına bir kez ister: `CloudDownloading`. Tanılama reddedilen istekleri sayar |
| Çakışma birleştirme işlevi | `VaultFormat` içinde (`ConflictMerge`); gün kopyası birleştirmesi çağırır. Çakışan sürümlere (`NSFileVersion`) uygulanmaz |
| Yer tutucu tanıma | `Core` içinde hazır; App listeyi `IndexUpdate.pendingDownloads` ile alır |
| Gün kopyası birleştirme | `Core` içinde hazır; App bağlantısı `IndexStore+DayCopyMerge`. Bayrak `SyncPolicy.mergesDayCopies` varsayılan açık; Ayarlar'da anahtar yok |
| Arayüz | Eşitleme göstergesi `SyncStatusIndicator` ana pencerenin üstünde, yalnız iCloud kasasında. Birleştirme sonucu bandı aynı yerde |
| Eşitlenen klasör tespiti | `SyncedFolderKind`: yol kalıpları ve `isUbiquitousItemKey`. Sağlayıcılar: iCloud Drive, Dropbox, OneDrive, Google Drive, File Provider |
| Çakışan sürüm `NSFileVersion` | Var: tespit ve listeleme; çözümleme yok. Yalnız iCloud Drive kasasında. `ConflictVersionSource` |
| Çakışma kopyası listesi | `VaultIndex.conflictCopies(vaultRoot:)`; her kasada. Ad kuralı `ConflictCopyName` |

**NOT:** Uygulama her kasada koordineli yazar. İndirme isteği ve gün kopyası birleştirmesi yalnız iCloud kapsayıcısındaki kasada çalışır. Öteki eşitlenen klasörde uygulama gün kopyasını birleştirmez; kopyayı Tanılama'da listeler.

### Eşitleme güvenliği

**Şema tarama sonucunun eşitleme dosyalarını nasıl ayırdığını gösterir.**

```mermaid
flowchart TD
  Tarama["Kasa taraması"] --> Tur{"Dosya türü"}
  Tur -->|"yer tutucu .X.icloud"| Ozgun{"Özgün dosya var mı"}
  Ozgun -->|"evet"| Kullan["Özgün dosyayı indeksle"]
  Ozgun -->|"hayır"| Bekleyen["pendingDownloads listesine ekle"]
  Tur -->|"gün kopyası: diary/2026-10-02 2.md"| Kopya["dayCopies listesine birleştirme sırasıyla ekle"]
  Tur -->|"normal dosya"| Indeksle["İndeksle"]
  Bekleyen --> Ret["Oluşturma ve yeniden adlandırma hedefi: awaitingDownload(path:)"]
  Kopya --> Birlestir["VaultStore.mergingDayCopy(_:)"]
```

`Core` `.X.icloud` yer tutucularını indekslemez; tarama sonucunun `pendingDownloads` alanında bildirir. Özgün dosya varsa `Core` özgün dosyayı kullanır. Özgün dosya yoksa `Core` oluşturma ve yeniden adlandırma hedeflerini koordinasyon sınırında `awaitingDownload(path:)` ile reddeder. İndirilmemiş dosyaları okuma kuyruğu karşılar: indirme bekleyen okuma yalnız kendini bekletir.

**Tablo indirme isteğinin kurallarını gösterir: `IndexStore`, yalnız iCloud kasası.**

| Konu | Kural |
|---|---|
| Liste | App her yenilemede listeyi `IndexUpdate.pendingDownloads` ile alır; klasör yenilemesi yalnız kendi satırlarını değiştirir. `IndexUpdate` listeye `.app/types.json` yer tutucusunu da ekler |
| İstek | Her yeni yer tutucu için bir kez `startDownloadingUbiquitousItem`. İstek arka planda gider; yenileme ve yazmalar yanıtı beklemez |
| Yineleme | Gelen dosya istenenler kümesinden çıkar. Ön plana her dönüşte bekleyen bütün dosyalar yeniden istenir; düşen istek göstergeyi takılı bırakmaz |
| Sıfırlama | Kasa yeniden açılınca listeler, istekler, sayılar ve birleştirme bandı sıfırlanır |
| Kapsam dışı | Yerel kasa ve seçilen klasör, iCloud Drive içinde olsa da istek göndermez |
| Ret | Reddedilen istek sessizdir; Tanılama sayısını gösterir |

`Core` gün kopyalarını indekslemez. Örnek ad: `diary/2026-10-02 2.md`; ad kuralı `DayCopyName`. Tarama sonucu kopyaları `dayCopies` alanında birleştirme sırasıyla bildirir. Tanılama gün kopyalarını ve varlık kopyalarını `VaultIndex.dayCopies(vaultRoot:)` ve `entityCopies()` ile listeler; kopya kuralı `EntityCopyName`. Tanılama listeden hiçbir dosyayı birleştirmez, taşımaz ya da silmez.

**Şema bir gün kopyasının tek koordinasyon sınırında birleşmesini gösterir.**

```mermaid
sequenceDiagram
  participant A as Çağıran
  participant V as VaultStore
  participant C as Koordinasyon: gün varsa merge, yoksa move
  participant D as Disk
  participant I as VaultIndex
  A->>V: mergingDayCopy(_:)
  V->>C: tek sınır başlat
  alt kopya ya da gün dosyası yer tutucu
    C-->>A: awaitingDownload
  else gün dosyası yok ya da merge sınırında yok oldu
    C->>D: kopyayı gün adına taşı, taşıma bildirimiyle
    C->>I: indeksi güncelle
  else gün dosyası var
    C->>D: iki dosyayı ve değişiklik zamanlarını oku
    C->>C: ConflictMerge
    C->>D: saklanacak sürümleri conflicts/ altına dışlayıcı yaz
    C->>D: gün dosyasını atomik değiştir
    C->>D: gün dosyasına büyük zamanı artı 1 saniyeyi ver
    C->>D: kopyayı en son sil
    C->>I: indeksi güncelle
  end
  C-->>V: sınır biter
  V-->>A: DayCopyMergeOutcome
```

`VaultStore.mergingDayCopy(_:)` gün dosyası varsa kopyayı tek `.merge(kopya → gün)` sınırında birleştirir. Gün dosyası yoksa kopyayı tek `.move(kopya → gün)` sınırında gün adına taşır. `VaultStore` taşıma sınırını seçtikten sonra gün dosyası oluşursa `VaultStore` taşıma sınırını değişiklik yapmadan bitirir. Sonra kopyayı yeni bir `.merge` sınırında birleştirir. Gün dosyası `.merge` sınırı içinde yok olursa kopyayı aynı sınırda gün adına taşır.

Gün dosyası değişmeden önceki her hata, o çağrının yazdığı çakışma kopyalarını geri alır. Yalnız zaman verme ya da silme başarısızsa gün dosyası birleşmiş kalır. Sonraki çağrı aynı içeriğe varır ve kopyayı siler.

**Tablo gün kopyası birleştirmesinin uygulamadaki kurallarını gösterir: `IndexStore+DayCopyMerge`.**

| Konu | Kural |
|---|---|
| Sıra | Yenileme bitince `IndexStore` `dayCopies` listesini sırayla birleştirir; her kopya yazma kuyruğunda tek yazmadır |
| Koşul | `SyncPolicy.mergesDayCopies` açık, iCloud kasası, yazılabilir kasa. Bayrak varsayılan açıktır; Ayarlar'da anahtarı yoktur, testler kapatır |
| Hata | Bir kopyanın hatası ötekileri durdurmaz. Başarısız kopya o oturumda yeniden denenmez ve Tanılama'da kalır |
| Yeniden deneme | `awaitingDownload` ve `staleTarget` (başka cihaz birleştirip sildi) hata sayılmaz; sonraki yenileme yeniden dener |
| Gün editörü | Editör Diary bölümünü yazmadan hemen önce yeniden okur. Araya giren yazma bölümü değiştirdiyse yazmayı `staleTarget` ile reddeder ve taslağı tutar |
| Sonuç | Ana pencerenin üstündeki bant: "N gün kopyası birleştirildi." |

### Eski gün klasörünün geçişi

**Tablo 2026-11-13 öncesi kasanın `diary/` düzenine geçişini gösterir.**

| Parça | Yer | İş |
|---|---|---|
| Ad kuralları ve okuma | Core: `LegacyVaultNames`, `VaultLayout.day(ofDayPath:)`, `VaultStore.dayFilePath(for:)`, `VaultIndex.countsForItsDate` | Okuyucular iki klasörü ve iki başlığı kabul eder. `diary/` dosyası yoksa yazma eski dosyaya gider; tarih sorguları eski kopyayı atlar |
| Taşıma | Core: `VaultStore.migratingLegacyDayFolder()`, `RawDocument.migratingLegacyDayNames()` | Dosya başına tek `.move` ya da `.merge` sınırı; başlık ve `type` adını çevirir. Kural: [Kasa biçimi](vault-format.md#eski-adlar-ve-geçiş) |
| Öneri ve tetik | App: `IndexStore+DayFolderMigration`, `moveLegacyDayFolder()` | Ana ekran bandı onay ister. Taşıma en çok 50 dosyalık partilerle çalışır; yarım kalan geçiş yeni onayla sürer. Sonucu `DayCopyMergeReport` gösterir |
| Cihaz ayarları | App: `LegacyDefaults` | `journal.*` değerlerini bir kez `kenet.*` anahtarlarına taşır; eski bildirim, bölge ve indeks dizinini siler |

### Çakışan sürümler

**Şema çakışan sürümlerin Tanılama'ya hangi yoldan geldiğini gösterir.**

```mermaid
flowchart LR
  subgraph CoreTarafi["Core: VaultIndex"]
    Model["ConflictedFile ve ConflictVersion: değer modeli, sıralama"]
  end
  subgraph AppTarafi["App"]
    Arayuz["ConflictVersionSource arayüzü, Sendable"]
    Sistem["SystemConflictVersionSource"]
    Bayrak["ubiquitousItemHasUnresolvedConflictsKey"]
    Surum["NSFileVersion.unresolvedConflictVersionsOfItem"]
    Store["IndexStore.computeConflictedFiles"]
  end
  Store -->|"her dosya için sorar"| Arayuz
  Arayuz --> Sistem
  Sistem -->|"1. ucuz ön süzgeç"| Bayrak
  Sistem -->|"2. yalnız bayraklı dosya, koordineli okuma"| Surum
  Store --> Model
  Model --> Tanilama["DiagnosticsView: Çakışan sürümler"]
```

`Core` Apple çerçevesi kullanmaz; bu yüzden `NSFileVersion` yalnız `App/Services` altındaki `SystemConflictVersionSource` içindedir. `IndexStore` kaynağı `conflictVersions` başlatma parametresiyle alır; varsayılan sistem kaynağıdır, testler sahte kaynak verir. `computeConflictedFiles` yalnız `syncedFolder == .iCloudDrive` iken çalışır; öteki kasada hiçbir dosyaya sormadan boş döner. Aday yollar indeksteki dosyalar ve `VaultIndex.dayCopies(vaultRoot:)` listesidir. Sorgu `taskQuery` deseniyle ayrık görevde koşar ve kasa kuşağına bağlıdır. Sistem kaynağı sürümleri `SystemFileCoordination` okuma koordinasyonu içinde okur. Uygulama hiçbir sürümü birleştirmez, seçmez ya da silmez: `NSFileVersion.removeOtherVersionsOfItem`, `replaceItem` ve `isResolved` kullanılmaz.

Tanılama listeyi `store.lastUpdated` değişince ve sahne ön plana her dönünce yeniden okur. Bir iCloud çakışması kasa klasöründe izleyicinin göreceği bir olay üretmeyebilir.

### Eşitleme davranışı

**Tablo eşitlemenin davranışını gösterir.**

| Konu | Davranış |
|---|---|
| Kasa konumu | iCloud kapsayıcısı, yerel kasa ve seçilen klasör. İki cihaz denemesi 2026-12-08'de Dosyalar görünürlüğünü ve çakışma kopyasının gösterimini doğruladı. |
| Sunucu | Sunucu, hesap ya da özel eşitleme servisi yoktur |
| iCloud kapalı | Kayıtlı iCloud kasası erişilemez ekranında kalır; tür değiştirilmez ve dosyalar silinmez. Kullanıcı yerel kasayla devam etmeyi açıkça seçebilir. |
| İlk açılış | Uygulama kasa konumunu ilk açılışta belirler ve cihazda kaydeder: iCloud açıksa kapsayıcı, değilse yerel |
| iCloud durumu değişti | Uygulama kendiliğinden diğer konuma geçmez. Kayıtlı konuma erişim yoksa yeni kasa açmaz, durumu bildirir |
| Konumlar arası taşıma | Yerel varsayılan kasadan iCloud’a doğrulanmış kopya; kullanıcı onayı gerekir ve yerel kaynak korunur. Aynı anda taşıyan iki cihaz aynı `Kenet` klasörüne yazabilir; aynı yoldaki dosyalar çakışan sürüm olur. Veri kaybolmaz; çakışma kuralları geçerlidir. |
| Çakışma | Birleştirme satırları blok kimliğine göre birleştirir. Birleşmeyen içerik kopya olarak kalır. iCloud'un aynı gün için ayırdığı kopya dosyalar da aynı işlevle birleşir. Kurallar: `vault-format.md` |
| İndirme | Kasadaki tüm dosyalar cihazda durur. Uygulama iCloud kasasında indirilmemiş dosya için indirme ister ve dosya geldikçe indeksler |
| Arayüz | Arayüz eldeki içeriği gösterir; ana pencerenin üstündeki küçük gösterge indirmenin ya da birleştirmenin sürdüğünü belirtir |

## Widget'lar

Widget hedefi yalnız iOS'tur. Ana ekran zincir widget'ı küçük ve orta boydur. Orta boy widget iCloud kasasının açık evet/hayır hedefini kendi sürecinde işaretler. Kilit ekranı widget'ı sıradaki etkinlik ve görev sayısını üç accessory ailesinde gösterir. Durumsuz hızlı giriş widget’ı ana ekranda ve kilit ekranında, kontrolü Denetim Merkezi’nde vardır. Mac widget'ı yoktur.

**Şema widget'ın veri yolunu ve iki yazma yolunu gösterir.**

```mermaid
flowchart LR
  Yayim["IndexStore yayımı"] -->|"onWidgetSnapshotChange"| Yazici["WidgetSnapshotWriter"]
  Yazici -->|"goalStatuses: bugün ve yarın"| Indeks["İndeks"]
  Yazici -->|"atomik yazma: widget/today.json"| Grup["App Group kapsayıcısı"]
  Yazici -->|"reloadTimelines"| WK["WidgetKit"]
  WK --> Widget["Widget süreci"]
  Widget -->|"okur"| Grup
  Widget -->|"yerel ya da seçili kasa: kenet-widget bağlantısı"| Uygulama["Uygulama: WidgetLinkHandler"]
  Uygulama -->|"IntentActions.markGoal"| Yazma["Önce dosya, sonra indeks"]
  Yazma --> Yayim
  Widget -->|"iCloud kasası: MarkGoalInWidgetIntent"| Isaret["WidgetGoalMarker"]
  Isaret -->|"NSFileCoordinator: gün dosyasının goals alanı"| Kasa["iCloud kasası"]
  Isaret -->|"iyimser anlık görüntü, markedAt"| Grup
  Kasa -.->|"uygulamanın sonraki yazması: önce diary taraması"| Yazici
```

**Tablo widget'ın kurallarını gösterir.**

| Konu | Kural |
|---|---|
| Hedef | `KenetWidgets`: WidgetKit uzantısı, yalnız iOS, `Widgets/` klasörü. Uygulama uzantıyı gömer; sürüm ve yapı numarası ortaktır |
| Kasa erişimi | Widget uygulamanın indeksini, yer imini ve `UserDefaults.standard` deposunu göremez. **Varsayım:** süreç belleği yaklaşık 30 MB'dir. Widget gösterdiğini App Group'taki anlık görüntüden okur. Kasaya yalnız iCloud kasasında, işaretleme için erişir |
| Ortak kaynak | `Widgets/Shared` iki hedefte derlenir: `WidgetSnapshot`, `WidgetLink`, `WidgetGoalMarker`, görünümler ve `WidgetTheme`. Renkler uygulamanın varlık kataloğundandır. Testler işaretlemeyi ve görünümleri uygulama konağında koşar |
| Anlık görüntü | `<grup>/widget/today.json`, biçim sürümü 1. Kök: yazılma zamanı, kasa kimliği (kasa yolunun SHA-256 özeti), `vaultKind`, `cloudRelativePath`, `markedAt`, `hideContent`. Gün başına, bugün ve yarın: günlük hedefler, en çok 5 `events`, `openTaskCount`. Yeni alanlar isteğe bağlıdır |
| Anlık görüntü: hedef | Anahtar, ad, tür, hedef miktar, birim, günün değeri, bekliyor mu, zincir, zincir günü bakiyesi. Yalnız günlük hedefler girer; bekleyenler önce, sonra ada göre sıralanır |
| Anlık görüntü: gizlilik | Görev metni saklanmaz. İçerik gizliyken etkinlik başlığı boştur; `hideContent` varsayılan olarak `true` yazılır. Takvim izni yoksa `events` yazılmaz |
| Yazma | `WidgetSnapshotWriter` her yayımda, sahne öne gelince ve kilit açılınca çalışır. Hedefleri `goalStatuses(today:)`, görev sayısını bildirim haftasından alır. Etkinlikleri uygulama sürecinde `CalendarEventSource` okur. Yazıcı dosyayı atomik yazar ve `reloadTimelines` çağırır. İçerik değişmediyse yazmaz; üst üste yayımlar birleşir |
| Silme | Kasa erişilemezken yazıcı dosyayı siler; widget "Kenet'i aç" gösterir. Kasa açılırken yazıcı dosyaya yalnız başka kasanınsa dokunur |
| Kilit | Uygulama kilitliyken yazıcı dosyaya dokunmaz. Arka plana geçişte kilidin devreye gireceği anı yazar (`lockedAfter`); "Hemen" kipinde dosyayı siler. An geçince widget işaretlemez ve "Kenet'i aç" gösterir. Kilit açılınca yazıcı anı siler |
| Kilit: sahne evreleri | Uygulama anı `.inactive` evresinde de yazar. Widget'ı yalnız arka plan evresi yeniler, çünkü her yenileme WidgetKit bütçesinden düşer. Bilinen sınır: süreç `.inactive` evresini görmeden sonlanırsa an yazılmaz |
| Gün değişimi | Zaman çizelgesi bugünün girişini hemen, yarının girişini gece yarısından gösterir. Yarının girişi Core'un yarın için hesapladığı durumdur. Yarından sonra "Kenet'i aç" gelir |
| Dokunma | Hızlı giriş widget'ı `kenet-widget://write` ile Bugün'ü ve hızlı giriş odağını açar. Küçük zincir widget'ı Bugün'ü açar. Orta widget'ın evet/hayır satırı iCloud kasasında widget içinde işaretler. Öteki kasada `kenet-widget://mark?goal=<kimlik>` uygulamayı açar ve `IntentActions.markGoal` çağırır |
| URL şeması | Uygulama URL şeması kaydetmez; bağlantıyı yalnız kendi widget'ı açar (`ReleaseConfigurationTests`). Şema kaydedilirse `WidgetLinkHandler` önce kaynağı denetlemelidir |
| Widget içinden yazma | Yalnız iCloud kasasında: `MarkGoalInWidgetIntent` widget sürecinde çalışır. `WidgetGoalMarker` şu durumda yazmaz: anlık görüntü yok, `lockedAfter` geçti, hedef bekleyen evet/hayır hedefi değil. Kapsayıcı ya da `.app/vault.json` yoksa, `cloudVaultIdentity` dosya numaraları tutmuyorsa da yazmaz |
| Widget içinden yazma: sonuç | Core `VaultStore.settingGoalValue` gün dosyasını koordineli yazar; inmemiş dosyaya yazmaz (`awaitingDownload`). Widget anlık görüntüde zinciri bir uzatır, 7'nin katında zincir günü ekler (en çok 3). Sonra `markedAt` yazar ve zaman çizelgesini yeniler |
| Widget'ın indeksi | Widget bellekte atılacak indeks kurar (`Shared/ThrowawayIndex.swift`): tek boş not ve `.app/types.json` taşıyan geçici kasa. Güncelleme yalnız yazılan günü okur. Geçici kasa kurulamazsa widget yazmaz. Yazma sonrası indeks hatası işaretlemeyi durdurmaz |
| Uzlaşma | Anlık görüntüde `markedAt` varsa yazıcı sorgudan önce `diary` klasörünü tarar ve bekler; eski yanıt widget'ın işaretini ezmez. İndeks ve widget aynıysa yazıcı yalnız `markedAt` alanını siler. Dosyada işaret yoksa indeks kazanır |
| Aynı dosyaya iki süreç | Uygulama ve widget aynı koordinasyonla yazar; biri bekler ve güncel baytları okur. Core yalnız hedef satırı değiştirir; iki değişiklik de kalır |
| App Group deposu | `AppGroupStore` kapsayıcıyı verir. Kapsayıcı yoksa (imzasız derleme, test) yazıcı sessizce kapalıdır. Mac grubu kullanmaz: imzasız Mac derlemesinde kapsayıcıya dokunmak izin sorar |
| Gizlilik | Widget içeriği `privacySensitive` taşır: kilitli cihazda (StandBy, iPad kilit ekranı) sistem içeriği gizler |
| Yerelleştirme | Widget uygulamanın String Catalog'unu derler; `check-catalog-keys.py` `Widgets/` klasörünü de tarar |

Yerel ve seçili kasada dokunma App Intent düğmesi yerine bağlantı kullanır. `MarkGoalIntent` uygulamanın `IndexStore` nesnesine bağlıdır ve widget hedefinde derlenemez. `openAppWhenRun` açılsaydı Kısayollar'daki işaretleme de uygulamayı açardı. iCloud kasasının niyeti `MarkGoalInWidgetIntent` yalnız widget hedefinde derlenir.

## Paylaşım uzantısı

iOS paylaşım sayfasındaki "Kenet" eylemi düz metin ve tek web bağlantısı (Safari sayfası) alır. Mac paylaşım uzantısı yok.

**Şema paylaşılan metnin iki yazma yolunu gösterir.**

```mermaid
flowchart TD
  Form["Form: Ekle"] --> Hedef{"share/target.json: iCloud kasası ve uygulama kilidi kapalı mı?"}
  Hedef -- Evet --> Kap{"Kapsayıcı ve Documents/Kenet/.app/vault.json var mı?"}
  Kap -- Evet --> Yaz["Core VaultStore.addingEvent: NSFileCoordinator, geçici indeks"]
  Yaz -- "baytlar kaydedildi" --> Isaret["share/written.json: işaret"]
  Yaz -- "kaydedilmedi" --> Kuyruk["share/pending.json: kuyruk"]
  Kap -- Hayır --> Kuyruk
  Hedef -- Hayır --> Kuyruk
  Isaret --> Uyg["Uygulama açılır, kasa açık, kilit açık"]
  Kuyruk --> Uyg
  Uyg -->|"işaret"| Yenile["IndexStore.refresh: diary klasörü; çakışan kimliğe yeni kimlik"]
  Uyg -->|"kuyruk"| Ekle["IndexStore.addEvent: önce dosya, sonra indeks; ad tanıma"]
  Ekle --> Sil["Kayıt kuyruktan çıkar"]
```

**Tablo paylaşım uzantısının kurallarını gösterir.**

| Konu | Kural |
|---|---|
| Hedef | `KenetShare`: share extension, yalnız iOS, `ShareExtension/` klasörü. Uygulama uzantıyı gömer; sürüm ve yapı numarası ortaktır. Uzantı düz metin ve en çok bir web bağlantısı alır |
| Giriş noktası | `ShareViewController` (`NSExtensionPrincipalClass`) yalnız SwiftUI formunu barındırır ve isteği bitirir. Apple uzantıyı görünüm denetleyicisiyle başlatır; uzantının tek UIKit tipi budur |
| Form | `ShareFormView`: tek, önceden dolu alan (`ShareInput`, `EntryWriting.prefill`). Safari bağlantısı `<başlık> <bağlantı>` olur; başlık işaretleri düz sözcüğe döner. Satır sonları tek boşluk olur. Gün bugün, saat şimdiki dakikadır |
| Form: işaretler | `[[` tek köşeli ayraç olur; sözcük başındaki `@` ve `#` tam genişlikli biçime döner. Günlük önerileri başlıkları da aynı kuralı izler |
| Form: görünüm | Uzantı uygulamanın bileşenlerini derlemez; sheet'i tasarım belirteçleriyle kurar: `InkColors`, `InkFonts`, `InkMetrics`, `InkButtonChrome` |
| Uygulamanın notu | Uygulama `<grup>/share/target.json` dosyasına kasa türünü ve kilit durumunu yazar (`ShareTarget`). Not kasa yayımında, sahne değişiminde ve kilit ayarı değişince yazılır. Not okunamazsa uzantı kuyruğa yazar |
| Yol (a): iCloud | Not `icloud` ve kilit kapalıysa uzantı `Documents/Kenet` kasasına kendisi yazar: `VaultStore.addingEvent`, `SystemFileCoordination`, `ThrowawayIndex`. Yazıcı gün dosyasına yalnız yeni satırı ekler. Sonra `share/written.json` listesine `writtenLineID` taşıyan işaret ekler |
| Yol (a): yedek liste | `written.json` değiştirilemiyorsa işaret `share/written-<UUID>.json` dosyasına gider. Uygulama iki biçimi de okur |
| Yol (a): vazgeçme | Kapsayıcı, ayar dosyası ya da inmiş gün dosyası yoksa ya da kasa salt okunursa uzantı bayt yazmaz ve yol (b)'ye geçer. Geçici indeks kurulamazsa da yol (b) geçerlidir |
| Yol (b): kuyruk | Yerel ve seçili kasa uzantıdan erişilemez; kilit açıkken iCloud kasasına da yazılmaz. Uzantı metni `<grup>/share/pending.json` kuyruğuna ekler |
| Liste biçimi | `pending.json` ve `written.json`: `{"format":1,"entries":[…]}`. Kayıt: `id` (UUID), `text` (tek satır), `day` (`YYYY-MM-DD`), `time` (`HH:MM`), `sharedAt` (ISO 8601), isteğe bağlı `writing`. Her değişiklik koordineli ve atomiktir; kayıtlar birbirini ezmez. Son kayıt çıkınca dosya silinir |
| Uygulamanın işlemesi | `ShareQueueProcessor` kasa açık, yazılabilir ve yayımlanmışken, kilit kapalıyken çalışır. Önce işaretler: `refresh(directories: ["diary"])`, çakışan kimliğe `renewClashingIdentifier`, sonra silme. Sonra kuyruk: her kayıt `IndexStore.addEvent` ile kendi gününe ve saatine yazılır |
| Kuyruk güvenliği | Uygulama yazmadan önce kayda `writing` alanını yazar; yazamazsa kayıt bekler. Kayıt, satır kaydedilince kuyruktan çıkar. Yarıda kalan koşudan sonra uygulama `writing` metnini günde arar ve bulursa yazmadan çıkarır |
| Okunamayan liste | Liste yerinde kalır. Tanılama onu "Paylaşım listeleri" bölümünde gösterir (`IndexStore.shareListProblems`) |
| Ad tanıma | Uzantıda tanıma yoktur. Kuyruktaki metin App Intent'teki gibi kesin adlarla bağlanır (`IntentText.linking`). Yol (a)'nın satırı yazıldığı gibi kalır; bağlanmamış anmalar önerilir |
| Bozuk kayıt | Okunamayan kayıt kuyruktan çıkar; baytları `share/damaged-<UUID>.json` dosyasında kalır. Liste olmayan dosya da bu ada taşınır. Uygulama kaydı silmez ve üzerine yazmaz. Geçici okuma hatasında dosya yerinde kalır |
| Yazılamayan kayıt | `addEvent` satırı kaydedemezse kayıt kuyrukta kalır; sonraki koşu yeniden dener |
| Bildirim bandı | Koşu bir şey yaptıysa ana ekranın üstünde bant: "N paylaşım eklendi.", "N paylaşım okunamadı.", "N paylaşım eklenemedi; sonra yeniden denenecek." Bant kapatılabilir |
| Kimlik | Uzantının yazıcısı yeni kimliği yalnız gün dosyasındaki kimliklere karşı denetler. Uygulama işaretteki kimliği kendi indeksinde arar. Başka dosyada varsa yalnız `^kimlik` baytlarını değiştirir (`VaultStore.givingUniqueIdentifier`) |
| Yerelleştirme | Uzantı uygulamanın String Catalog'unu derler. `check-catalog-keys.py` `ShareExtension/` ve `Shared/` klasörlerini de tarar |

Uzantı `AddEventIntent` çağırmaz: intent uygulamanın `IndexStore` nesnesine bağlıdır ve uzantı ayrı süreçtir. İki yol aynı Core yazıcısını kullanır: `VaultStore.addingEvent`.

## Gönüllü destek

**Tablo destek katmanının parçalarını gösterir.**

| Parça | İş |
|---|---|
| `SupportTier` | Üç kalıcı ürün kimliği: `com.dogancanyildiz.kenet.support.small`, `.medium`, `.large`. Sıra küçükten büyüğedir |
| `SupportStorefront` | Mağaza protokolü: ürünleri yükler, satın alır, satın alma dışı işlemleri akıtır. Birim testleri sahte mağaza kullanır |
| `StoreKitSupportStorefront` | StoreKit 2 uygulaması: `Product.products(for:)`, `Product.purchase()`, `Transaction.updates` |
| `SupportService` | Durum makinesi. Ürün durumu: yükleniyor, yüklü, yüklenemedi. Satın alma durumu: boşta, sürüyor, teşekkür, iptal, onay bekliyor, doğrulanamadı, hata, sonucu belirsiz |
| `SupporterLevel` | Destekçi rozetinin seviyesi: geçmişteki doğrulanmış, iade edilmemiş en yüksek katman. Saf işlev |
| `TesterBadgePolicy` | Test ekibi rozetinin koşulu: mağaza ortamı `sandbox`, yapı yerel imzalı değil, simülatör değil, sürüm `1.0.0` öncesi. Saf işlev |
| `SupportSigningProfile` | Gömülü profilden yapının yerel imzalı olup olmadığını söyler. Saf işlev; kuralı aşağıdaki tablo verir |
| `SystemTesterProbe` | Koşulun girdilerini okur: `AppTransaction.shared` sonucu ve gömülü profil. DEBUG yapı ve simülatör mağazaya sormaz |
| `SupportSettingsView` | Ayarlar → Hakkında → Kenet'i destekle alt ekranı |
| `SupportBadgeView`, `SupportBadgesCard` | Rozet çizimi (SwiftUI şekilleri) ve Hakkında'nın üstündeki rozet kartı |
| `Config/Support.storekit` | Yerel StoreKit yapılandırması: üç tüketilebilir ürün, Türkiye mağazası, `49`, `99`, `249` TL |

```mermaid
stateDiagram-v2
    [*] --> Bosta
    Bosta --> Suruyor: satıra dokunma
    Bosta --> Tesekkur: önceki açılıştan kalan işlem, finish
    Suruyor --> Tesekkur: doğrulanmış işlem, finish
    Suruyor --> Iptal: kullanıcı vazgeçti
    Suruyor --> OnayBekliyor: mağaza onay bekliyor
    Suruyor --> Dogrulanamadi: doğrulanmamış işlem, finish
    Suruyor --> Hata: mağaza satın almayı reddetti
    Suruyor --> Belirsiz: öteki her hata
    Belirsiz --> Tesekkur: Transaction.updates, finish
    Hata --> Tesekkur: Transaction.updates, finish
    OnayBekliyor --> Tesekkur: Transaction.updates, finish
    OnayBekliyor --> Bosta: sayfa yeniden açıldı
    Iptal --> Bosta: sayfa yeniden açıldı
    Hata --> Bosta: sayfa yeniden açıldı
    Iptal --> Suruyor: satıra dokunma
    Hata --> Suruyor: satıra dokunma
    Dogrulanamadi --> Suruyor: satıra dokunma
    Belirsiz --> Suruyor: satıra dokunma
    Tesekkur --> Suruyor: satıra dokunma
    Suruyor --> Tesekkur: iptal, onay bekliyor, hata ya da sonucu belirsiz; o sırada gelen onay bekliyordu
```

Uygulama satın almayı hiçbir yere yazmaz: dosyaya, indekse ve UserDefaults'a dokunmaz. Destekçi seviyesi her okumada App Store geçmişinden gelir: `Transaction.all`. Info.plist anahtarı `SKIncludeConsumableInAppPurchaseHistory` bitmiş tüketilebilirleri geçmişe katar; anahtar iOS 18 ve macOS 15 ister, dağıtım hedefi `26.0`. Geçmiş okuması seviyeyi yalnız yükseltir; seviyeyi yalnız iade düşürür. Satın almadan bağımsız tek kayıt test ekibi rozetidir: UserDefaults `support.testerBadge`; uygulama anahtarı bir kez yazar ve silmez. `SupportService` destek ürünlerinin her işlemini `finish()` ile kapatır; kapanmayan işlemi mağaza her açılışta yeniden yollar. Dinleme uygulama açılışında başlar (`KenetApp`); kapalıyken onaylanan satın alma böyle kapanır.

**Tablo test ekibi rozetinin şartlarını gösterir. Bir şart tutmazsa rozet yoktur.**

| Şart | Kaynak | Elediği yapı |
|---|---|---|
| `AppTransaction.shared` hata atmaz | StoreKit | Mağazanın vermediği kopya, hesapsız cihaz. Sonraki açılış yeniden sorar |
| Ortam `sandbox`; sonuç `.verified` ya da `.unverified` | `AppTransaction.environment` | Mağaza (`production`), Xcode yerel mağazası (`xcode`), bilinmeyen ortam |
| iOS: `embedded.mobileprovision` yok | Uygulama paketi | Geliştirme ve ad hoc yapısı |
| Mac: `Contents/embedded.provisionprofile` var ve okunur | Uygulama paketi | Profilsiz ya da okunamayan yapı |
| Mac: profilde `ProvisionedDevices` yok | Profil | Geliştirme imzalı yapı: `install-mac.sh` |
| Mac: profilde `ProvisionsAllDevices` doğru değil | Profil | Developer ID yapısı |
| Mac: profilde `get-task-allow` doğru değil | Profil | Hata ayıklamaya açık yapı |
| Sürüm `1.0.0` öncesi | `CFBundleShortVersionString` | `1.0.0` ve sonraki her yapı |

Geliştirme imzalı yapı da `sandbox` ortamında çalışır; yerel yapıyı profil şartları eler. Doğrulanmamış `sandbox` yanıtı ayrı değerdir (`SupportDistribution.sandboxUnverified`) ve rozeti engellemez. Gerekçe: [Kararlar](decisions.md), 2026-11-16 satırları.

`v1.0.0` 2026-12-08'de `main`'dedir: yeni yapılar rozet almaz. Rozet yalnız `1.0.0` öncesi TestFlight yapısını çalıştıranlarda kalır (`support.testerBadge`). TestFlight'ın `.verified` sonucu ve Mac profil yükü hiç ölçülmedi; rozet kapandığı için ölçüm artık gerekmez.

**Tablo satın alma çağrısının attığı hatanın hangi duruma gittiğini gösterir.**

| Hata | Durum | Bant |
|---|---|---|
| `StoreKitError.userCancelled` | İptal | Yok |
| `StoreKitError.notAvailableInStorefront`, `StoreKitError.notEntitled` | Hata | "Yeniden deneyebilirsin" |
| `Product.PurchaseError.productUnavailable`, `Product.PurchaseError.purchaseNotAllowed` | Hata | "Yeniden deneyebilirsin" |
| `SupportStoreError.productNotLoaded` | Hata | "Yeniden deneyebilirsin" |
| `StoreKitError.networkError`, `StoreKitError.systemError`, `StoreKitError.unknown` | Sonucu belirsiz | "Yeniden satın alman gerekmez" |
| Adı geçmeyen her hata; eski API'nin `SKErrorDomain` hataları da | Sonucu belirsiz | "Yeniden satın alman gerekmez" |

Sınıflandırma `SupportStoreTranslation.rulesOutPayment` saf işlevindedir. Ödemeyi dışladığı bilinen hata `SupportStoreError.refused` olur; `SupportService` yalnız `SupportStoreError` için Hata durumuna geçer. Sonucu belirsiz durum sayfa yeniden açılınca kalkmaz; doğrulanmış işlem gelince teşekkür olur. **Varsayım:** Hata satırlarındaki dört StoreKit hatasında mağaza ödeme almaz; Apple belgesi hataları tanımlar ama ödemeyi açıkça anmaz.

Satın alma sürerken ikinci dokunuş mağazaya gitmez. Doğrulanmamış satın almada ödeme alınmıştır; ekran hata demez ve yeniden satın almaya çağırmaz. İade edilmiş işlem kapanır ve teşekkür göstermez. Satın alma sürerken gelen onay bekler; satın alma bitince teşekkür olur.

`SupportStoreTranslation` StoreKit yanıtlarını uygulamanın değerlerine çevirir; saf işlevdir ve birim testlidir. Mac'te mağaza `purchase(confirmIn:)` ile ödeme penceresini Ayarlar penceresine bağlar. `InMemorySupportStorefront` görüntü testlerinin mağazasıdır; DEBUG yapıda `KENET_UITEST_SUPPORT` ile UI testine de girer. `project.yml` yapılandırma dosyasını yalnız şemaların run eylemine bağlar; dosya hiçbir hedefin kaynağı değildir ve arşive girmez.

## Platform düzeni

**Tablo iki platformun düzenini gösterir.**

| Platform | Düzen |
|---|---|
| iPhone | Alt sekmeler. Öncelik hızlı giriş ve hızlı bakış |
| Mac | Kenar çubuğu ve çok sütunlu düzen. Kanban, zaman çizelgesi ve not düzenleme burada |
| iPad | Boyut sınıfına göre: düzenli × düzenli sahnede Mac'in bölünmüş kabuğu (1000 pt ve üstünde üç sütun, altında iki), sıkışık sahnede (Split View, Slide Over) iPhone sekmeleri. Kanban ve zaman çizelgesi bölünmüş kabukta Mac biçimindedir; dokunarak sürükle bırak |
| iPhone Duo iç ekranı | iPad ile aynı bölünmüş kabuk, iki sütun kademesinde; dış ekran iPhone sekmeleri |
| Mac hızlı giriş | MenuBarExtra ve Carbon `RegisterEventHotKey` nonactivating bir `NSPanel` açar. Panel ortak `QuickEntryBar`, `QuickEntryModel` ve `IndexStore` kullanır. Kısayol UserDefaults'ta durur. Uygulama Dock'ta kalır |
| Mac menü komutları | "Ara", "Hızlı geçiş" ve "Bugüne git" pencereden odaklanmış değerle gelir (`focusedSceneValue`). Uygulamanın sahnesi (`KenetApp`) bu değerleri okur. Değer kimlikli bir `ShellAction` olur ve sahibi onu bir kez üretir: `init` içinde ya da tuttuğu nesnede. Ortam değeri `\.openSearch` aynı kurala uyar. Kapanış her body'de yeni bir değer sayılır: sahne yeniden kurulur, pencere içeriği yeni kapanış üretir ve uygulama boşta da durmadan güncellenir |
| Ortak | Ekranlar ortak SwiftUI görünümleridir; düzen platforma göre değişir |

Ekranların ayrıntısı için bkz. [Ekranlar](screens.md).

## Taşınabilirlik

Android ve Windows kapsam dışıdır. İleride mümkün kalması için:

1. Format `vault-format.md` belgesinde eksiksiz tanımlıdır.
2. `Core`, Apple çerçevelerine bağımlı değildir.
3. `Fixtures/` altındaki örnek dosyalar ve beklenen çıktılar dilden bağımsızdır.

Proje çekirdeği şimdiden ortak bir teknolojiyle yazmaz. Örnek teknolojiler: Rust, Kotlin Multiplatform.

## Test ve CI

Test katmanlarını, ekran görüntüsü testlerini ve CI işlerini [Geliştirme](development.md#test-katmanları) belgesi anlatır.

## İlgili belgeler

- [Kasa biçimi](vault-format.md)
- [Ekranlar](screens.md)
- [Geliştirme](development.md)
- [Örnek dosyalar](fixtures.md)
- [Kararlar](decisions.md)
