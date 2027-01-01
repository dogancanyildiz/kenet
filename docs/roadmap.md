# Yol haritası

**Amaç:** Yol haritası neyin ne zaman yapılacağını ve her işin durumunu gösterir.

**Kapsam:**

- Aktif iş ve Aşama 12'den kalan satırlar
- Çıkış ölçütü açık aşamalar: 8, 11, 13
- Yayın sonrası temalar ve gerçek kullanım ölçütleri
- Tamamlanan aşamaların özeti

| Konu | Değer |
|---|---|
| Son güncelleme | `2027-01-01` |
| Aktif aşama | Yayın sonrası `1.0.x`: Düzeltmeler |
| Aktif aşamanın işi | "1.0.x: Düzeltmeler" tablosu ve "Yayına kalanlar" tablosunun açık "İyi olur" satırları |
| Birlikte yürüyen | Aşama 8 ve 11'in Şart kutuları Y6, Y7, Y10 kapandı (`2026-12-08`). Y8 yayın sonrası. |
| Kod işi biten aşamalar | 0–7, 9, 10, 12, 14–17 |
| Sürüm | `v1.1.0` `main` dalındadır (`2027-01-01`, #470). `v1.0.1` `main`'e `2026-12-16` (#442), `v1.0.0` `main`'e `2026-12-07` çıktı. |
| Mağaza durumu | iOS `1.0.1` yayında (`2026-12-16`). Mac `1.0.1` yayında (`2026-12-23`). `1.1.0` iki platformda incelemede (`2027-01-01`). 3 destek ürünü onaylı (`2026-12-17`). |
| Kullanıcıda bekleyen | Karar: Y15 onayı; `1.1.0` onaylanınca elle yayın |
| Dağıtım kanalı | `main` App Store; `dev` TestFlight. Kullanıcı `2026-11-23` teyit etti. |
| Mağaza yükleme | `testflight.sh --store` `main`'den yükler (#434). iOS ve Mac birlikte, elle yayına girer. CD (Y29) açık. |

Aşama 12 `2026-12-25` kullanıcı kararıyla kapandı. Önceki aktif aşama 12 idi. Bitmiş kutuların tek tek listesi git geçmişinde ve [karar günlüğünde](decisions.md) durur.

## Genel durum

**20 kutunun durumu:**

```mermaid
pie title Belgede duran kutular
    "Bitti" : 16
    "Açık" : 4
```

| İşaret | Anlamı |
|---|---|
| `[x]` | Kod `dev` dalında, testlerden ve CI'dan geçti. CI, sürekli bütünleştirme demektir. |
| `[ ]` | Madde açık. Kalan işi "Yayına kalanlar" tablosu söyler. |

Pasta yalnız bu belgede duran kutuları sayar. Biten kutular "Tamamlanan aşamalar" tablosundadır.

## Aşama 12: Yayın

### Yayına kalanlar

Sınıflar `2026-11-23` kullanıcı onayıyla kilitlidir. Ayrıntı [karar günlüğünde](decisions.md) durur.

| No | İş | Kimin işi | Ön koşul | Sınıf | Kaynak |
|---|---|---|---|---|---|
| Y1 | Mağazaya gönderilebilir yapı yolu. İlk `1.0.0` `main` arşivi elle App Store Connect'e yüklenir. `testflight.sh` `dev`'den iç test yapısı yükler; `--store` `main`'den mağaza yapısı alır (#434). `release.yml` yalnız etiket üretir. | Kod | Bitti `2026-11-23`: elle | Şart | E1 |
| Y2 | Gizlilik politikası sayfası yayında: `kenet.app/gizlilik`, `kenet.app/en/privacy` | Kullanıcı; metin taslağı kod | Bitti `2026-11-23` | Şart | E2; Aşama 12 |
| Y3 | Destek sayfası yayında: `kenet.app/destek`, `kenet.app/en/support` | Kullanıcı | Bitti `2026-11-23` | Şart | E2 |
| Y4 | Üç destek ürünü App Store Connect'te. Destek ekranı `1.0`'da açıktır. | Kullanıcı | Bitti `2026-12-17`: üçü onaylı | Şart | E3; Aşama 12 |
| Y5 | Mağaza kaydı içeriği: metinler, iPhone, iPad ve Mac ekran görüntüleri, yaş derecelendirmesi, gizlilik etiketi yanıtları, inceleme notu. Mac aynı gün çıkar. | Kod (görüntü, metin taslağı) ve kullanıcı (giriş) | Bitti `2026-12-07` | Şart | E4; Aşama 12 |
| Y6 | İki cihazda eşitleme denemesi: kayıp ve kopya dosya çıkmaz. Gün kopyası birleştirmesi varsayılan açıktır. Y14 öncesi. | Kullanıcı | Bitti `2026-12-08` | Şart | E5; Aşama 11 |
| Y7 | İndirilmemiş iCloud dosyası tespiti. Tespit yalnız `.icloud` yer tutucu adına bakar. Önce cihazda doğrula; yanlışsa düzelt. Y14 öncesi. | Kod ve kullanıcı | Bitti `2026-12-08` | Şart | E6; Aşama 11 |
| Y8 | iOS 27 CI kapısına girer: runner Xcode 27, referansların yeniden kaydı, `SplitShellHostedTests` | Kod | Runner imajında Xcode 27. Bugün `Xcode_26.6`. | Yayın sonrası | E7; Aşama 13 |
| Y9 | `dev` CI'ı yeşil kalır: iPad `testTasksPassesAccessibilityAudit` ve XCUITest düşüşleri. Y13 öncesi. | Kod | Bitti `2026-11-29`: koşu `45050754532` | Şart | E8 |
| Y10 | Kilit "Hemen" ayarının cihaz doğrulaması. Y14 öncesi; Y11 turuyla birlikte. | Kullanıcı | Bitti `2026-12-08` | Şart | Aşama 8 |
| Y11 | Cihaz kabul turu: widget'ta hedef işaretleme, kilit ekranı widget'ı, Eylem düğmesi ve kilit ekranı kontrolü, günlük önerileri, takvim, Dosyalar'da kasa. Y14 öncesi. | Kullanıcı | Bitti `2026-12-07` | Şart | Aşama 11 |
| Y12 | Koyu, açık ve Kontrastı Artır doğrulaması; Aşama 15 davranışları. Y14 öncesi; Y11 turuyla birlikte. | Kullanıcı | Bitti `2026-12-08` | Şart | Aşama 15 ve 17 |
| Y13 | Sürüm PR'ı: `dev`'den `main`'e, `VERSION` `1.0.0` | Kullanıcı talimatı; hazırlık kod | Bitti `2026-12-07` | Şart | E9 |
| Y14 | Mağaza gönderimi ve inceleme onayı. iOS `1.0.1` yayında (`2026-12-16`); Mac `1.0.1` yayında (`2026-12-23`); 3 destek ürünü onaylı (`2026-12-17`). | Kullanıcı | Bitti `2026-12-23` | Şart | İnceleme |
| Y15 | Yazılı "veri kilidi yok" taahhüdü. Taslak hazır (`2026-12-29`). | Kullanıcı (onay) | Y2 | İyi olur | Aşama 12 |
| Y16 | Not gövdesi Markdown başlığını ham gösterir | Kod | Bitti `2026-12-25` | İyi olur | Test turu |
| Y17 | iPad arama sheet'inde klavye son sonucu keser. Yeniden üretilemedi: 13 inç iPad'de (iOS 27.3) dik ve yatayda son sonuç klavyenin üstüne kayar. | Kod | Bitti `2026-12-25`: hata yok | İyi olur | Test turu |
| Y18 | iPad arayüz testleri CI kapısına girer: 5 test ve haftalık inceleme denetimi | Kod | Bitti `2026-12-29` | İyi olur | Test turu |
| Y19 | Hedef `target` türü: uygulama yalnız sayı yazar; dosyadaki tırnaklı sayı da okunur | Karar | Bitti `2026-12-25`: kod gerekmedi | İyi olur | Belge denetimi |
| Y20 | Çeviri tamlığı denetimi `AppShortcuts.xcstrings` ve `InfoPlist.xcstrings` dosyalarını kapsar | Kod | Bitti `2026-12-25` | İyi olur | Belge denetimi |
| Y21 | Terim tutarsızlıkları: "Geç" ile "devreden", "Açık işler" ile "Açık görevler" | Kod | Bitti `2026-12-25`: "Devreden" ve "Açık görevler" kaldı | İyi olur | Belge denetimi |
| Y22 | İlk kullanım: bildirim izni yalnız Ayarlar'da istenir; ilk açılış ana değeri ve iPad'i anmaz | Kod | Bitti `2026-11-29` | İyi olur | İnceleme |
| Y23 | İngilizce cilası: 22 tek biçimli çoğul anahtar; arayüzde ham kasa anahtarları | Kod | Bitti `2026-11-29` | İyi olur | İnceleme |
| Y24 | Veri sağlamlığı: okunamayan tek dosya indeks yenilemesini düşürür; varlık silme onayı notların silineceğini söylemez | Kod | Bitti `2026-11-29` | İyi olur | İnceleme |
| Y25 | Yükleme taraması: sağlık izni metni ve telif satırı | Kod | Bitti `2026-11-29` | İyi olur | İnceleme |
| Y26 | Kapı kapsamı: 7 iPad sayfası erişilebilirlik denetiminden geçer; gecelik iş 5 yıllık kasayı iPhone simülatöründe ölçer. Görüntü referansı tavanı 360 kalır. | Kod | Bitti `2026-12-29` | İyi olur | İnceleme |
| Y27 | Hata öğrenme yolu: Tanılama dışa aktarımı ya da benzeri | Kod | Bitti `2026-11-29` | İyi olur | İnceleme |
| Y28 | İlk dış kullanıcı uygulamayı TestFlight'tan kurar ve kendi kasasını açar | Kullanıcı | Bitti `2026-12-25`: kullanıcı teyidi | İyi olur | Aşama 12 |
| Y29 | CD'nin ilk koşusu: `testflight.yml`. CD, sürekli dağıtım demektir. | Kullanıcı | GitHub'da App Store Connect anahtarı ve imza sertifikaları | İyi olur | Aşama 12 |
| Y30 | `NSFileVersion` sürüm çözümleme | Karar | Bitti `2026-12-25`: uygulama çakışan sürümü listeler, çözmez | Yayın sonrası | Aşama 11 |
| Y31 | Mac widget'ları: hedefler ve Bugün | Kod | Widget hedefinin macOS'a açılması | Yayın sonrası | Aşama 11 |
| Y32 | Duo iOS 27.1 API uyarlaması | Kod | Y8 | Yayın sonrası | Aşama 13 |
| Y33 | Büyük yazıda kalan üç kusur düzeldi (`2026-12-25`): yıllık çubuk grafik, Kanban sütun başlığı, doğum günü çipi. Kırpılma denetimi: `LargeTextAuditUITests`, AX3. | Kod | Bitti `2026-12-25` | Yayın sonrası | Büyük yazı turları |
| Y34 | Görev başlığı iki satır oldu; Görevler son bölümünde açılır (`2026-12-27`). iPad'de Graph başlığı tuvalle aynı kenardan başlar. | Kod | Bitti `2026-12-29` | Yayın sonrası | Test turu |
| Y35 | Mac ekran turunda atlanan 9 adım düzeltildi; turun koşusu kaldı. Mac'te boş ayrıntı kartı #458 ile bitti. | Kod | Kullanıcının uygun saati | Yayın sonrası | Test turu; belge denetimi |
| Y36 | Core'da indekssiz yazma (açık soru 13). GRDB yükseltmesi #425 ile bitti. | Kod | Ertelendi `2026-12-25`: `1.3` ve sonrası | Yayın sonrası | Karar günlüğü |
| Y37 | Gerçek kullanım ölçütleri | Kullanıcı | Haftalar süren kullanım | Yayın sonrası | "Gerçek kullanım ölçütleri" |
| Y38 | Kasa format sürümü yükseltme planı: eski istemcili cihaz ne görür | Kullanıcı kararı; sonra kod | - | Yayın sonrası | Açık soru 17 |
| Y39 | `conflicts/` kopyalarını Tanılama'dan onayla silme ve yedek anlatımı | Kod | Bitti `2026-12-27` | Yayın sonrası | Karar günlüğü |
| Y40 | Yeni dilin maliyeti ve "kasanı Obsidian'da aç" rehberi | Kullanıcı; rehber taslağı kod | - | Yayın sonrası | Açık soru 20 |
| Y41 | İlk açılış tanıtımı: üç kaydırılan sayfa, kasa seçiminden önce; Ayarlar → Hakkında'dan yeniden açılır | Kod | Bitti `2026-11-30` | İyi olur | kullanıcı 2026-11-30 |
| Y42 | Başarı akışı: tamamlama titreşimi ve başarı bildirimi, gün özeti, kısalan "Günü kapat", dönüş cümlesi, ilk hedef düğmesi, Mac Bugün panelinde doğru hedef sayacı | Kod | Bitti `2026-12-29` | İyi olur | kullanıcı 2026-12-29 |

| Kaynak sütunu | Anlamı |
|---|---|
| E1–E9 | `2026-11-22` yayın hazırlığı incelemesinin dokuz engeli. Rapor depoda durmaz. |
| İnceleme | Aynı incelemenin engel sayılmayan bulguları |
| Test turu, büyük yazı turları, belge denetimi | Kasım 2026 turlarının bulguları |
| Aşama N | O aşamanın açık kutusu ya da çıkış ölçütü |
| Açık soru N | [Karar günlüğündeki](decisions.md#açık-sorular) açık soru |

Onaylı kararların listesi [karar günlüğünde](decisions.md) durur.

### Kutular

- [x] Y1 Mağazaya gönderilebilir yapı yolu: ilk `1.0.0` elle.
- [x] Y2 Gizlilik politikası sayfası yayında. Kanıt: `kenet.app/gizlilik`, `kenet.app/en/privacy` (`2026-11-23`).
- [x] Y3 Destek sayfası yayında. Kanıt: `kenet.app/destek`, `kenet.app/en/support` (`2026-11-23`).
- [x] Y4 Üç destek ürünü App Store Connect'te. Kanıt: üçü "Ready to Submit", taban fiyat USD (`2026-12-07`); üçü onaylı (`2026-12-17`).
- [x] Y5 Mağaza kaydı içeriği (Mac dahil). Kanıt: TR ve EN metinler, 59 görüntü, gizlilik etiketi (`2026-12-07`).
- [x] Y9 `dev` CI'ı yeşil. Kanıt: `dev` tam CI koşuları #417–#419, son koşu `45050754532`.
- [x] Y11 Cihaz kabul turu. Kanıt: kullanıcı onayı (`2026-12-07`).
- [x] Y12 Görünüm ve Aşama 15 doğrulaması. Kanıt: kullanıcı onayı, yapı `1.0.0 (261207.214318)` (`2026-12-08`).
- [x] Y13 Sürüm PR'ı: `VERSION` `1.0.0` (`2026-12-07`).
- [x] Y14 Mağaza gönderimi ve inceleme onayı. Kanıt: iOS `1.0.1` (`2026-12-16`) ve Mac `1.0.1` (`2026-12-23`) yayında.
- [ ] Y29 CD: TestFlight'a otomatik gönderimin ilk koşusu. Sınıfı "İyi olur"dur.
- [x] Yayın öncesi cila turları: büyük yazı dalgaları, tasarım farkı turları ve test turu bulguları (#385–#415). Kalan kusurlar Y16–Y26 ve Y33–Y35 satırlarındadır. Kanıt: sürüm PR'ı #432.
- [x] Gönüllü destek ekranı ve StoreKit katmanı: Ayarlar → Kenet'i destekle; `1.0`'da Hakkında altındaydı. Kanıt: #408, #411, #440.

Y6, Y7, Y8 ve Y10'un kutuları kendi aşamalarındadır. Y8 sınıfı Yayın sonrası'dır.

**Çıkış ölçütü:** Şart satırlarının hepsi kapandı; iOS ve Mac mağazada yayında. Sağlandı (`2026-12-25`). Açık "İyi olur" satırları `1.0.x` ile yürür.

## Aşama 8: Sağlamlaştırma

- [x] Uygulama kilidi: "Hemen" ayarında başarılı doğrulamadan sonra uygulama kendini yeniden kilitlemez. Kullanıcı davranışı gerçek cihazda doğrular. Kanıt: kullanıcı onayı, yapı `1.0.0 (261207.214318)` (`2026-12-08`).

**Çıkış ölçütü:** Aşama 8'deki her hatayı bir test ya da fixture koruyor. 5 yıllık sentetik kasada olay eklemek arayüzü dondurmuyor. İki haftalık gerçek kullanımda veri kaybı ya da yanlış gösterim çıkmıyor.

## Aşama 11: Kimlik, eşitleme ve widget'lar

| Açık kutu | Kalan iş | Satır |
|---|---|---|
| Mac widget'ları | Kod yok. Widget hedefi yalnız iOS'tur. | Y31 |

- [x] Eşitlenen kasada güvenli yazma: iki cihazda doğrulama. Kanıt: kullanıcı onayı, yapı `1.0.0 (261207.214318)` (`2026-12-08`).
- [x] İndirilmemiş iCloud dosyası tespiti: cihazda doğrulama ve gerekirse düzeltme. Kanıt: kullanıcı onayı, yapı `1.0.0 (261207.214318)` (`2026-12-08`).
- [x] Çakışan dosya sürümleri (`NSFileVersion`): uygulama tespit eder ve Tanılama'da listeler, çözmez (karar `2026-12-25`).
- [ ] Mac widget'ları: hedefler ve Bugün.

Biten parçalar "Tamamlanan aşamalar" tablosundadır. Biten maddelerin cihaz denemesi Y11 satırındadır.

**Çıkış ölçütü:** İki cihazda iki haftalık kullanımda kayıp ya da kopya dosya çıkmıyor. Kullanıcı alışkanlık uygulamasını ve Lockday'i telefondan sildi.

## Aşama 13: Uyarlanır düzen

| Açık kutu | Kalan iş | Satır |
|---|---|---|
| CI geçişi | Duo kümeleri `2026-11-16`'da CI kapısı oldu. Runner `Xcode_26.6` kullanır; geçiş runner imajını bekler. Sınıf Yayın sonrası. | Y8 |
| Duo iOS 27.1 API uyarlaması | Kod yok. SDK yerelde vardır (Xcode `27.3`). Kod CI geçişinden önce `dev`'e girmez. | Y32 |

- [ ] CI geçişi: xcode-27 runner, simülatör seçicileri, referansların yeniden kaydı, `testflight.sh` SDK denetimi.
- [ ] Duo iOS 27.1 API uyarlaması: poz turu, hızlı giriş bölgesi, düzenleme görünümü, bölmeye hizalı sütun, Kanban yarıları.

**Çıkış ölçütü:** Duo simülatöründe 4 pozda bütün ana ekranlar taslak kaybı olmadan çalışır. Var olan iPhone ve Mac görüntü referansları değişmeden geçer.

## Yayın sonrası

| Sürüm | Odak | Koşul |
|---|---|---|
| `1.0.x` | Saha düzeltmeleri ve eşitleme sağlamlığı. `1.0.1` `main`'de: #440, #441. | İlk kullanıcı geri bildirimi |
| `1.1` | Başarı akışı, kısalan gün kapatma, çakışma kopyası silme, büyük yazı ve iPad düzeltmeleri. `main`'de: #470. | Mağaza onayı |
| `1.2` | Mac, Duo, otomasyon | Runner imajında Xcode 27 |
| `1.3` ve sonrası | Karar bekleyen temalar | Her tema ayrı karar ister |

Numaralama SemVer'dir; kuralı `AGENTS.md` sürüm tablosu verir. **Varsayım:** Sürüm ataması öneridir; kullanıcı sırayı onaylamadı.

### 1.0.x: Düzeltmeler

| Tema | İçerik | Bağımlılık |
|---|---|---|
| Saha düzeltmeleri | Y35; ilk kullanıcı geri bildirimi | Yok |

### 1.2: Mac, Duo ve otomasyon

| Tema | İçerik | Bağımlılık |
|---|---|---|
| Mac | Mac widget'ları (Y31); yeni olay ve yeni görev kısayolu; serbest not düzenleme; Mac paylaşım uzantısı | Widget hedefinin macOS'a açılması |
| Duo ve katlanır | Duo iOS 27.1 API uyarlaması (Y32) | Y8 |
| Otomasyon ve sistem | Kestirmeler eylemleri: haftayı metin olarak ver, özeti kaydet. Kişi ve konumları Spotlight'a açma; Siri için okuma eylemleri. | Yok. Kullanıcı modeli Kestirmeler'de seçer; uygulama ağ kodu taşımaz. |
| Sesle giriş | Cihaz üstü sesle giriş | Yok |
| Tanıma kalitesi | Sık geçen sözcüğün takma ad olması | Gerçek kasalardan örnek |

### 1.3 ve sonrası: Karar bekleyen temalar

| Tema | İçerik | Bağımlılık |
|---|---|---|
| Fotoğraf | Fotoğraf ekleri: Obsidian uyumlu gömme; görsel paylaşımı | Biçim önce `vault-format.md` belgesine girer |
| İçe ve dışa aktarma | Day One ve Apple Journal'dan içe aktarma; yıl özeti, paylaşım kartı ve PDF | Yok |
| Yapay zeka ve içgörü | Haftalık ve aylık yazılı değerlendirme, yeni varlık önerisi, notlara soru. Değerlendirmenin kasada saklanması ve Özetler'de gösterimi. Ziyaret önerileri. | Açık soru 4; biçim kararı. Uygulama metni yalnız kullanıcı kaydederse yazar; sürekli konum izini kasaya yazmaz. |
| Öteki Apple yüzeyleri | Apple Watch: hızlı giriş ve hedef işaretleme. Kilit ekranında tek hedef widget'ı. | Widget anlık görüntüsü hazır |
| Şirket şema paketi | Şirket yapısı, çalışanlar, sorumluluklar | Özel tipler bitti |
| Android ve Windows | Ayrı istemci | Talep |
| Format ve dil | Format sürümü yükseltme planı (Y38); yeni dil ve Obsidian rehberi (Y40) | Karar |
| İç borç | Core'da indekssiz yazma (Y36) | Açık soru 13 |

Format sürümü ve yeni dil [açık sorular](decisions.md#açık-sorular) 17 ve 20'dedir. Hiçbiri karar değildir.

## Gerçek kullanım ölçütleri

| Aşama | Çıkış ölçütü | Durum |
|---|---|---|
| 1 Günlük | Kullanıcı iki hafta boyunca her gün günlüğünü uygulamada tutuyor | Başlamadı |
| 2 Görevler | Kullanıcı günlük görevlerini yalnız uygulamada izliyor | Başlamadı |
| 4 Otomasyon | İki hafta boyunca hiçbir hatırlatma kaçmıyor; uygulama konuma bağlı hedefleri kullanıcı işaretlemeden yazıyor | Başlamadı |
| 5 Proje görünümleri | Kullanıcı Kanban ve zaman çizelgesi için Notion'u açmıyor | Başlamadı |
| 6 Geri bildirim | Kullanıcı haftalık özeti 4 hafta üst üste okuyor | Başlamadı |
| 10 Bağlam ve geri dönüş | Kullanıcı haftalık incelemeyi 4 hafta üst üste tamamlıyor; "Bir süredir görüşmediklerin" listesinden ayda en az 1 görüşme çıkıyor | Başlamadı |
| 15 Kullanım kolaylığı | Davranışlar görüntü ve birim testiyle korunur; silme yolları Core testleriyle sınanır; kullanıcı TestFlight'ta doğrular | Sağlandı: testler ve Y12 onayı (`2026-12-08`) |
| 16 İlişkiler ve Graph | Aynı gün iki ayrı olaydaki varlıklar bağlanmaz; her gün kendi grafiğini açar; elle kurulan bağ Obsidian'da da görünür | Testler sağlandı; gerçek kullanım ölçülmedi |
| 17 Tasarım yenileme | Bütün ekranlar Şafak bileşenlerini kullanır; palet testi 4 varyantı denetler; kullanıcı koyu, açık ve KA'yı TestFlight'ta doğrular | Sağlandı: testler ve Y12 onayı (`2026-12-08`) |

Aşama 8, 11 ve 13'ün açık ölçütleri kendi bölümlerindedir. Gerçek kullanım gerçek cihazda kalıcı kurulum ister; App Store ya da TestFlight yapısı bunu sağlar. Bir ölçüt kullanımda tutmazsa sonraki işlerin sırasını yeniden kur.

## Tamamlanan aşamalar

| Aşama | Biten kutu | Kapsam | Kanıt ya da sürüm |
|---|---|---|---|
| 0 Temel | 9 | Proje, CI, sürüm otomasyonu, ayrıştırıcı ve yazıcı, indeks, dosya izleyici | `v0.9.0`, `2026-10-07` |
| 1 Günlük | 13 | Bugün, olay, ad tanıma, varlık sayfaları, arama, Mac hızlı giriş penceresi | `v0.9.0` |
| 2 Görevler | 7 | Görevler, doğal dille tarih, takvim okuma, ajanda | `v0.9.0` |
| 3 Hedefler ve widget'lar | 3 | Hedef, zincir, ısı haritası; widget maddeleri Aşama 11'e devretti | `v0.9.0` |
| 4 Otomasyon | 4 | Bildirim, konum, Siri ve Kısayollar | `v0.9.0` |
| 5 Proje görünümleri | 4 | Kanban, zaman çizelgesi, proje sayfaları, tekrar ve öncelik | `v0.9.0` |
| 6 Geri bildirim | 3 | Sayılara dayanan özetler, son görüşme, Graph ve harita | `v0.9.0`; #228 |
| 7 Genişleme | 2 ve 3 alt madde | İlk kullanım, var olan kasayı hazırlama, kilit, özel varlık tipleri | `v0.9.0` |
| 8 Sağlamlaştırma | 28 | Ekim 2026 heyet incelemesinin düzeltmeleri: doğruluk, ölçek, gizlilik, erişilebilirlik, kapılar | Her düzeltme bir test ya da fixture taşır |
| 9 Tasarım dili | 10 | Mürekkep dili, bileşen kitaplığı, görüntü testleri; Aşama 17 yönü Şafak'a çevirdi | #121–#127, #151, #254 |
| 10 Bağlam ve geri dönüş | 12 | Bu gün geçmişte, görüşme ritmi, günü kapat, haftalık inceleme, Rehberden aktarma | #162–#199 |
| 11 Kimlik, eşitleme ve widget'lar | 9 | iCloud kasa konumu, iOS widget'ları, paylaşım uzantısı, günlük önerileri, takvime yazma, ekran başına sorgu | #314, #318–#325, #359–#361, #369, #382 |
| 12 Yayın, biten parçalar | 4 | Gizlilik bildirimi, ihracat bildirimi, simge, lisans bildirimi, elle TestFlight yolu; ad, lisans ve gelir modeli kararı; destek ekranı; gizlilik ve destek sayfaları (`kenet.app`); mağaza yükleme yolu elle | #130, #131, #134, #151, #188, #197, #313, #408, #411; sayfalar ve Y1 `2026-11-23` |
| 13 Uyarlanır düzen | 4 | Duo kabuğu, iPad karma kabuk, iPad kısayolları, iPad cihaz ailesi `1,2` | #233–#242, #264–#277 |
| 14 Görselleştirme | 2 | Yedi grafik | #249–#251, #256, #257 |
| 15 Kullanım kolaylığı | 5 | Onaylı silme, hedef şeridi, tek form, şablonlar ve bağlam menüsü | #258–#262, #273, #275, #276 |
| 16 İlişkiler ve Graph | 3 | Gün düğümü, günün grafiği, açık bağ | #333, #334, #337, #341, #343, #347, #362 |
| 17 Tasarım yenileme | 9 | Şafak dili, D1–D9; çizimle altı fark turu | #371–#378, #380, #381, #383, #384, #387, #407 |

**Varsayım:** Aşama 0–7'nin `v0.9.0` içinde çıktığı sürüm tarihinden çıkarıldı; PR'lar tek tek eşlenmedi. Aşama 12 dışındaki satırlar 127 kutu eder. Betik Aşama 7'nin 3 alt maddesini saymıyordu.

## İlgili belgeler

- [Kasa biçimi](vault-format.md)
- [Tasarım dili](design.md)
- [Kararlar](decisions.md)
