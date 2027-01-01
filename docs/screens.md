# Ekranlar

**Amaç:** Bu belge uygulamanın ekranlarını, her ekranda ne olduğunu ve ekranlar arası geçişleri tarif eder.

**Kapsam:**

- iPhone sekmeleri ve geniş düzen: Mac penceresi ve bölünmüş kabuk.
- Bölünmüş kabuk iPhone Duo iç ekranında ve iPad'de açılır.
- Her ekranın öğeleri, yerleri ve davranışı.
- Ekranlar arası geçişler, hızlı giriş akışı ve Ayarlar.

Bu belge neyin nerede olduğunu söyler. Görsel kurallar [Tasarım dili](design.md) belgesindedir. Büyük yazıda ekranların yerleşimi [Büyük yazıda yerleşim](#büyük-yazıda-yerleşim) bölümündedir.

## Tasarım ilkeleri

| No | İlke | Anlamı |
|---|---|---|
| 1 | Kilit ekranından ilk sözcüğe en kısa yol | Hızlı giriş her zaman bir dokunuş uzaklıktadır. |
| 2 | Sade Bugün ekranı | Uygulama çok şey yapar. Her gün bakılan ekran kalabalıklaşmaz. Ayrıntı öteki sekmelerdedir. |
| 3 | Telefon ve Mac için ayrı rol | Telefon hızlı giriş ve hızlı bakış içindir. Mac düzenleme ve geniş görünümler içindir. |
| 4 | Kalanı vurgula | Listeler ve widget'lar biteni değil, kalanı öne çıkarır. |
| 5 | Cezalandırma yok | Uygulama kaçan günü, devreden görevi ve boş günlük yazısını suçlayıcı dille göstermez. |

## Gezinme haritası

**iPhone'da 5 sekme var; her sekme kendi gezinme yığınını tutar.**

```mermaid
flowchart TD
    Kok[Uygulama] --> Bugun[Bugün sekmesi]
    Kok --> Gunluk[Günlük sekmesi]
    Kok --> Gorevler[Görevler sekmesi]
    Kok --> Varliklar[Kişiler ve Konumlar sekmesi]
    Kok --> Hedefler[Hedefler sekmesi]
    Bugun --> GunuKapat[Günü kapat sheet]
    Bugun --> Ayarlar[Ayarlar sheet]
    Bugun --> BaglantiSheet[Bağlantı sheet: varlık ekranı]
    Gunluk --> Ozetler[Özetler ekranı]
    Gunluk --> Haftalik[Haftalık inceleme sheet]
    Gunluk --> GunEkrani[Gün ekranı]
    Gorevler --> Liste[Liste]
    Gorevler --> Kanban[Kanban]
    Gorevler --> Cizelge[Zaman çizelgesi]
    Liste --> Proje[Proje ekranı]
    Liste --> GorevAyrinti[Görev ayrıntısı]
    Varliklar --> Graph[Graph ekranı]
    Varliklar --> Harita[Harita ekranı]
    Varliklar --> Rehber[Rehberden aktar]
    Varliklar --> VarlikEkrani[Varlık ekranı]
    Hedefler --> HedefAyrinti[Hedef ayrıntısı]
    Hedefler --> YeniHedef[Yeni hedef sheet]
    Arama[Arama sheet] -.-> Bugun
    Arama -.-> Gunluk
    Arama -.-> Gorevler
    Arama -.-> Varliklar
    Arama -.-> Hedefler
```

Arama bir sekme değildir. iPhone'da arama simgesi her kök ekranın manşet satırındadır: Bugün dışında en sağda, Bugün'de Ayarlar'ın solunda. Ayarlar'ı yalnız Bugün gün başlığındaki düğme açar. Ekran üstü, seçici, sıralama ve sheet kalıpları [Tasarım dili](design.md) belgesinin "Denetim kalıpları" bölümündedir.

**Mac'te kenar çubuğu girdisi pencerenin düzenini seçer: üç sütun ya da iki sütun.**

| Kenar çubuğu girdisi | Düzen | Liste sütunu | Ayrıntı sütunu |
|---|---|---|---|
| Bugün | Üç sütun | Günlük sütunu | Bugün ekranı: gün zaman çizelgesi ve sağ panel |
| Günlük | Üç sütun | Günlük sütunu | Seçili günün ekranı ya da "Bir gün seç" |
| Görevler | Üç sütun | Görev listesi | Görev ayrıntısı ya da "Bir görev seç" |
| Proje adı | Üç sütun | Proje ekranı | Görev ayrıntısı ya da "Bir görev seç" |
| Kişiler, Konumlar | Üç sütun | Varlık listesi | Varlık ekranı ya da "Bir varlık seç" |
| Hedefler | Üç sütun | Hedef listesi | Hedef ayrıntısı ya da "Bir hedef seç" |
| Kanban, Zaman çizelgesi | İki sütun | Yok | Tam genişlikte pano |
| Özetler, Graph, Harita | İki sütun | Yok | Tam genişlikte ekran |

Bugün girdisi de Günlük sütununu gösterir. Kullanıcı o sütunda bir gün seçerse kenar çubuğu Günlük girdisine geçer. Kabuğun kuralları [Geniş düzen](#geniş-düzen) bölümünde, sütun ölçüleri [Tasarım dili](design.md#boşluk-inkspacing) belgesindedir.

## Ekran listesi

**Her ekranın yeri, iki platformdaki girişi ve kaynak klasörü.**

| Ekran | iPhone'da yeri | Mac'te yeri | Kaynak |
|---|---|---|---|
| Bugün | Bugün sekmesi | Bugün girdisi, ayrıntı sütunu | `App/Screens/Today`; Mac: `App/Mac/TodayDeskView.swift` |
| Gün ekranı | Günlük listesi iter | Günlük sütununda seçim | `App/Screens/Today` |
| Günü kapat | Bugün'den sheet | Bugün'den sheet | `App/Screens/Today/CloseDayView.swift` |
| Hızlı giriş | Bugün ve gün ekranının altında | Kenar çubuğunun altındaki kart ve hızlı giriş penceresi | `App/Screens/Today`, `App/Mac` |
| Günlük | Günlük sekmesi | Günlük sütunu | `App/Screens/Days` |
| Özetler | Günlük iter | Kenar çubuğu ve Günlük sütunundaki bağlantı | `App/Screens/Summaries` |
| Haftalık inceleme | Günlük'ten sheet | Günlük sütunundan sheet | `App/Screens/Summaries/WeeklyReviewView.swift` |
| Görevler | Görevler sekmesi | Görevler girdisi | `App/Screens/Tasks` |
| Kanban | Görevler sekmesi | Kanban girdisi | `App/Screens/Tasks/Kanban` |
| Zaman çizelgesi | Görevler sekmesi | Zaman çizelgesi girdisi | `App/Screens/Tasks/Timeline` |
| Kişiler ve Konumlar | Kişiler ve Konumlar sekmesi | Kişiler ve Konumlar girdileri | `App/Screens/Entities` |
| Varlık ekranı | Liste iter | Ayrıntı sütunu | `App/Screens/Entities/EntityView.swift` |
| Bağlantı bulunamadı | Bağlantı sheet'inde | Bağlantı sheet'inde | `App/Screens/Entities/UnresolvedEntityView.swift` |
| Rehberden aktar | Kişiler türünde satır | Yok | `App/Screens/Entities/ContactImportView.swift` |
| Graph | Kişiler ve Konumlar listesinde kart | Graph girdisi | `App/Screens/Graph` |
| Harita | Kişiler ve Konumlar listesinde kart | Harita girdisi | `App/Screens/Map` |
| Hedefler | Hedefler sekmesi | Hedefler girdisi | `App/Screens/Goals` |
| Arama | Manşet satırındaki simge; iPad’de donanım klavyesiyle ⇧⌘F ve ⌘K | Kenar çubuğunun tepesindeki alan, ⌘F, ⌘K | `App/Screens/Shared/SearchView.swift` |
| Serbest not | Aramadan ve bağlantıdan | Aramadan ve bağlantıdan | `App/Screens/Shared/SearchNoteView.swift` |
| Ayarlar | Bugün'den sheet | Sistem Settings sahnesi | `App/Screens/Settings`, `App/Mac/MacSettingsView.swift` |
| Tanıtım | Kasa yokken, bir kez; Ayarlar → Hakkında | Kasa yokken, bir kez; Ayarlar → Hakkında | `App/Screens/Onboarding/TourView.swift` |
| İlk açılış | Kasa yokken | Kasa yokken | `App/Screens/Onboarding` |
| Uygulama kilidi örtüsü | Kilit açıkken | Kilit açıkken | `App/Screens/Shared/AppLockCover.swift` |
| Paylaşım formu | Paylaşım sayfasında "Kenet" | Yok | `ShareExtension/Form/ShareFormView.swift` |

## Ekranlar arası geçişler

**Bağlantılar, bildirimler ve kısayollar kullanıcıyı başka ekrana götürür.**

```mermaid
flowchart LR
    OlaySatiri[Bugün olay ve görev satırı] -->|kişi ya da konum bağlantısı| BaglantiSheet[Bağlantı sheet]
    BaglantiSheet -->|varlık var| VarlikEkrani[Varlık ekranı]
    BaglantiSheet -->|varlık yok| Bulunamadi[Bağlantı bulunamadı]
    Bulunamadi -->|kişi, konum ya da özel tip| VarlikEkrani
    Bulunamadi -->|not olarak oluştur| NotEkrani
    Baglam[Bağlam satırı] --> GunEkrani[Gün ekranı]
    Baglam --> VarlikEkrani
    Gelenler[Bu güne bağlananlar satırı] --> GunEkrani
    Gelenler --> VarlikEkrani
    Gelenler --> NotEkrani[Serbest not]
    ZamanAkisi[Varlık zaman akışı satırı] --> GunEkrani
    Anma[Bağlanmamış anma satırı] --> GunEkrani
    VarlikEkrani -->|Graph'ta göster| Graph[Graph]
    Graph -->|Sayfayı aç| VarlikEkrani
    Harita[Harita pini] --> VarlikEkrani
    Gorusulmeyen[Bir süredir görüşmediklerin] -->|an düğmesi| Bugun[Bugün hızlı giriş]
    BildirimGorev[Görev bildirimi] --> Gorevler[Görevler]
    BildirimHedef[Hedef bildirimi] --> Bugun
    BildirimGunluk[Günlük hatırlatması] --> GunuKapat[Günü kapat: günlük adımı]
    BildirimGorusme[Görüşme hatırlatması] --> Gorusulmeyen
    Siri[Bugünü aç kısayolu] --> Bugun
```

Bildirim ve "Bugünü aç" kısayolu hedef sekmenin gezinme yığınını başa alır. iPhone'da Ayarlar sheet'i de kapanır. Mac'te bildirim ve kısayol ana pencereyi öne getirir. Bildirim kuralları [Ayarlar — Bildirimler](#ayarlar--bildirimler) bölümündedir.

## Ekranlar

Her ekran önce iPhone sekme kabuğundaki düzeniyle anlatılır. Mac ve bölünmüş kabuk farkı ekranın "Platform farkı" satırlarındadır.

### Bugün

**Bugün ekranında yukarıdan aşağıya nerede ne var.**

| Sıra | Öğe | İçerik | Ne zaman görünür |
|---|---|---|---|
| 1 | Gün başlığı | Solda gün halkası, yanında gün rakamı ve gün adı, sağda arama ve Ayarlar. Altında hafta şeridi, onun altında künye cümlesi ve 3 çip. | Her zaman. Künye ve çipler yalnız söyleyecek bir şey varken görünür. |
| 2 | Hedefler | Günlük dönemli hedefler. Altında haftalık ve yıllık hedefler aynı satır bileşeniyle durur. | Hedef varken. |
| 3 | Görevler | Devreden görevler, bugünün görevleri ve bugün yazılan açık görevler. Bugün yazılan görev bitiş tarihi ileride olsa da görünür. | Görev varken. |
| 4 | Takvim | Cihaz takvimindeki bugünkü etkinlikler. Satır etkinlik ayrıntısını açar. Başlığın sağında "Takvime etkinlik ekle" düğmesi durur. | İzin sorulmadıysa ya da okuma izni varsa. |
| 5 | Olaylar | Bugün yazılan olaylar, dosyadaki sırayla. İşaret sütununda saat durur. | Olay varken. |
| 6 | Bağlam | "Bu gün geçmişte" ve "Önemli tarihler" satırları. Başlık yoktur. | Yalnız Bugün'de, söyleyecek bir şey varken. |
| 7 | Günlük yazısı | Serbest yazının ilk 4 satırı ve "Devamını yaz". | Her zaman. |
| 8 | Bu güne bağlananlar | Başka dosyalardan bu güne bağlanan satırlar. | Satır varken. |
| 9 | Günü kapat ya da Gün tamam | Tek satırlık kart. | Yalnız Bugün'de. Koşullar: [Günü kapat satırı](#günü-kapat-satırı). |
| — | Hızlı giriş kapsülü | En altta sabit kapsül; içeriğin üstüne binmez. Yüzen "+" düğmesi yoktur. iPhone'da iki satır, iPad ve Mac'te tek satırdır: kip, saat, alan, gönder. | Her zaman. |
| — | Boş gün metni | Bugün'de "Gününden bir an yaz; @ ile kişi ekle". | Gün tümüyle boşken. |

Uygulama açılışta Bugün ekranını gösterir. Bölüm 2–9 kartlarda durur; bölüm başlığı ve sayaç kartın üstündedir. Geçmiş günün düzeni [Gün ekranı](#gün-ekranı) bölümündedir.

**Bölüm başlıklarındaki sayaçlar.**

| Bölüm | Sayaç |
|---|---|
| Hedefler | Yapılan ve toplam: `m/n`. Sayaç günlük ve haftalık hedefleri sayar: `countedGoalIDs` ile aynı küme. Haftalık hedef haftası tamamsa yapılmış sayılır. Yıllık hedef sayaca girmez. Hedefler ekranındaki "Bugün 1/3 tamam" aynı kümeyi sayar. |
| Görevler | Kalan görev sayısı. |
| Olaylar | Olay sayısı. |

Ölçü 390×844 ekran ve yaklaşık 84 pt alt güvenli alandır. Bu ölçüde gün başlığı, hedefler, görevler ve ilk olay satırı kaydırmadan görünür. Hızlı girişin parçaları [Hızlı giriş](#hızlı-giriş) bölümündedir.

**Platform farkı: Bugün.**

| Düzen | Fark |
|---|---|
| Bölünmüş kabuk | Ayrıntı sütunu iPhone'daki düzeni çizer: gün başlığı, hafta şeridi, künye, kartlar. Hızlı giriş kapsülü alttadır. |
| Mac: ayrıntı sütunu | Üstte gün başlığı ve künye cümlesi durur. Altında saat sütunlu gün zaman çizelgesi gelir: olaylar ve saatli görevler zaman kartlarında, "şimdi" çizgisiyle. En altta günlük yazısı kartı durur. |
| Mac: saatli görev kartı | Kartta tamamlama kutusu vardır. Kutuya tıklama görevi gün ekranındaki görev satırı gibi tamamlar; kartın geri kalanı düzenleyiciyi açar. Bugün tamamlanan görev çizelgede tamamlanmış görünümle kalır. |
| Mac: saatsiz kayıtlar | Saatsiz görevler ve olaylar çizelgenin altında, gün ekranının Görevler ve Olaylar bölümlerindedir. Saatli kayıtlar yalnız çizelgede durur. |
| Mac: Bugün sağ paneli | Ayrıntı sütununun sağında "Bugün" paneli durur. İçinde sıradaki olay büyük saatle, Hedefler ve en çok 2 devreden görev durur. Ardından "N devreden daha", Bu gün geçmişte ve "Günü kapat" ya da "Gün tamam" gelir. Bağlananlar da bu paneldedir. |
| Mac: panelde hedef | Hedefin adına tıklama ayrıntıyı açar. Satırın sağındaki artı hedefi işaretler ya da 1 artırır. Hedefi `20`'den büyük sayı hedefinde kalem durur ve ayrıntıyı miktar alanı odaklı açar. İşaretli hedefte "✓" durur; işareti gün ekranındaki kart kaldırır. |
| Mac: panelde devreden görev | Satırın kutusuna tıklama görevi gün ekranındaki görev satırı gibi tamamlar. |
| Mac: dar ayrıntı sütunu | Sayfa ve panel sütuna sığmazsa panel kapanır; bölümler zaman çizelgesinin altına iner. Eşik `design.md` boşluk tablosundadır. |

#### Gün başlığı

| Konu | Davranış |
|---|---|
| Gün halkası | Sayılan hedeflerin (günlük ve haftalık) yapılan oranını vurgu yayıyla çizer. Halka Hedefler sayacıyla aynı kümeyi sayar. Ortasında tamamlanan pay yüzde olarak yazar ("67"). Sayılan hedef yoksa halka çizilmez. VoiceOver "3 hedef kaldı" okur. |
| Gün rakamı ve gün adı | Gün rakamı büyük ve kalındır; gün adı aynı taban çizgisinde yanındadır: "20 Pazar". Satır daralınca önce gün adı kısalır: "19 Cumartesi", sonra "19 Cmt", sonra yalnız "19". Gün rakamı satır kırmaz ve gün adı üç noktayla kesilmez. VoiceOver her durumda tam gün adını okur. |
| Hafta şeridi | Cihaz takviminin hafta başından 7 gün: Pzt–Paz ya da Paz–Cmt. Olaylı ya da yazılı her günün altında nokta durur. Bir güne dokunma o günün Gün ekranını açar; bugünden sonraki gün dokunulmaz. |
| Künye cümlesi | Saate göre selamlama ve günün sayıları: "Günaydın. Bugün 2 olay, 6 görev ve 3 hedef var." Sayılar olay, kalan görev ve kalan hedeftir (günlük ve haftalık, sayaçla aynı küme). Sıfır olan parçayı yazmaz; hiçbir sayı yoksa yalnız selamlama durur. |
| Künye cümlesi: dönüş | Selamlamadan sonra "Bugün bir satırla başla." yazar. Bugün ve önceki 3 gün hiç kayıt yoksa, daha eski bir kayıt varsa görünür. Kayıt, o günün dosyasındaki olay, görev, günlük yazısı ya da hedef işaretidir. Günün sayıları arkasından gelir. Uygulama kaç gün gelinmediğini yazmaz. İlk kayıt cümleyi kaldırır. |
| Künye cümlesi: selamlama | 05:00–11:59 "Günaydın", 12:00–17:59 "İyi günler", öteki saatlerde "İyi akşamlar". |
| Künye çipleri | 3 çip: zincir ("12 gün zincir"), dünün olay sayısı ("Dün 4 olay"), son görüşülen kişi. Her çip yalnız verisi varken görünür. Kişi çipi kişinin ekranını açar. |
| Kaydırma | Kaydırınca gün başlığı tek satıra iner: sayısız küçük halka, "20 Eylül Pazar" ve arama. Satırın altında ince çizgi durur. |
| Gezinme çubuğu | Bugün sekmesi gezinme çubuğunu gizler. |
| Arama ve Ayarlar | iPhone'da gün başlığının sağında önce arama, sonra Ayarlar durur. iPad'de sıra Günün grafiği, Ayarlar, aramadır; simgeler çerçevesizdir. Kimlik `button.settings`. |
| Günün grafiği | Gün başlığında Graph simgesi durur: arama ve Ayarlar'ın solunda. Simge yalnız gün dosyası en az bir kişi, konum ya da özel tip varlığına çözülen bağlantı içerirken görünür. Dokunma o günün grafiğini açar: [Günün grafiği](#günün-grafiği); kimlik `button.dayGraph`. |
| Günün grafiği: platform farkı | iPad Bugün manşetinde simge hep yerindedir; bağlantı yokken soluk ve kapalıdır. Mac'te sabit manşet şeridindedir. |
| Büyük yazı | Kaydırılmış tek satır sığana göre kısalır: "19 Eyl Cumartesi", "19 Eyl", "19". iPad'de başlık tek satırda kalır ve sığana göre kısalır: "20 Eyl Pazar", "20 Eyl Paz", "20 Eyl". Yerleşim [Büyük yazıda yerleşim](#büyük-yazıda-yerleşim) tablosundadır. |
| VoiceOver | Okuma metinleri `design.md` [Erişilebilirlik](design.md#erişilebilirlik) tablosundadır. `navigationTitle` VoiceOver ve geçmiş için tarih metnidir. |

#### Hedefler bölümü

| Konu | Davranış |
|---|---|
| Liste | Önce sayılan hedefler (günlük, sonra haftalık) durur, sonra yıllık hedefler. Haftalık ve yıllık hedeflerin meta satırında dönem ilerleme metni vardır. |
| Sıra | Uygulama sırayı günün ilk yüklemesinde kurar: önce açık hedefler, sonra dönemi biten hedefler; her grup ada göre. Gün ekranda kaldıkça sıra değişmez. Biten hedef yerinde kalır. Yeni hedef sona eklenir. Gün ya da kasa değişince sıra yeniden kurulur. |
| İşaretleme | Tek dokunuşluk artı hedefi işaretler ya da sayısal değeri 1 artırır. Sayı hedefinde artı yalnız hedef `20` ya da altındayken durur. |
| İşaretleme: çizim | Ekran işareti yazmayı beklemeden hemen çizer. İkinci dokunuş ekrandaki duruma göre işler. Yazma hiçbir şey kaydetmezse ekran işareti geri alır. |
| İlk hedef | Kasada hiç hedef yokken bölümün yerinde "İlk hedefini ekle" düğmesi durur ve yeni hedef sheet'ini açar. Düğme hedefler yüklenmeden görünmez. Kasa salt okunursa ya da bir hedef varsa düğme yoktur. |
| Miktar girişi | Hedefi `20`'den büyük sayı hedefinde artı yerine kalem durur. Kalem ayrıntıyı miktar alanı odaklı açar. Basılı tutma menüsündeki "Miktar gir" de aynısını yapar. Ayrı miktar sayfası yoktur. |
| Dokunma | Kartın tamamı tek dokunma alanıdır. Karta dokunma hedefin ayrıntı ekranını açar; değer metni de dahildir. Artı, kalem ve işaretli halka kendi işlerini yapar. |
| Dokunma: ayrıntının yeri | Geçmiş günün kartı ayrıntıyı o günü düzenler hâlde açar. Ekran sayfanın gezinme yığınına girer: iPhone'da Bugün sekmesi, Mac'te ayrıntı sütunu. |
| Dokunma: VoiceOver | VoiceOver kartı ad, değer ve "Ayrıntıları göster" ipucuyla okur; artı ve kalem ayrı öğedir. |
| Zincir günü rozeti | Günlük hedefin zincir günü bakiyesi 1–3 ise adın yanında rozet durur; bakiye 0 ise rozet yoktur. VoiceOver satırın değerine "2 zincir günü" ekler. Çizim `design.md` "Zincir günü rozeti" paragrafında, kural `architecture.md` "Zincir günü" bölümündedir. |
| Görünüm | Bekleyen hedefler belirgindir, biten hedefler soluktur. Her hedef kendi küçük kartındadır: üstte halka ve artı, altta ad ve değer. Bölüm başlığında yükleme göstergesi yoktur. |
| Görünüm: artı yuvası | Artı yuvası her satırda yerini korur. Yazma ya da yükleme sürerken artı soluk ve devre dışıdır. Satır yüksekliği ve genişliği yazmadan önce ve sonra aynıdır. |
| Görünüm: biten hedef | İşaretli evet/hayır hedefte artı yuvasında "✓ Tamam" durur. Sayı hedefinde artı dönem bitince de kalır: miktar hedefi aşabilir. |

#### Görevler bölümü

| Konu | Davranış |
|---|---|
| Kapsam | Bölüm üç grup gösterir: devreden görevler, bitişi bugün olan görevler ve bugünün dosyasına yazılan açık görevler. Hiçbir görev iki kez görünmez: bitişi geçmiş olan görev devreden grupta durur. Görev sayacı ve künye bu görevleri kalan görev sayar. |
| Kapsam: bugün yazılan görev | Bitiş tarihi yoksa ya da ileride ise görev üçüncü grupta durur. Bitiş tarihi ileride olan satırın altında tarih yazar: "9 Eki". |
| Tamamlama | Kutuya ya da bağlantısız satıra dokunma görevi tamamlar. Basılı tutma düzenleme açar. |
| Devreden görev | Altında geldiği tarih yazar: "30 Eyl'den". En çok 3 tanesi görünür; "N devreden daha" satırı kalanı toplar. Satıra dokununca liste genişler; açılan satırlar da geldiği tarihi yazar. |
| İlk ekran katlaması | Yalnız Bugün'de ve sekme kabuğunda. Bölümler ilk ekrana sığmazsa uygulama açık görevlerden 3'ünü gösterir. Bugünün görevi varsa en az biri görünür; devredenler en çok 2 satır alır. Katlama yalnız en az 2 görev saklanacaksa olur. "N görev daha" satırı kalanı toplar; satıra dokununca liste genişler. |
| İlk ekran katlaması: satır metni | Katlama yalnız devreden görevleri saklıyorsa satır "N devreden daha" yazar ve uyarı rengindedir. Karışıksa "N görev daha" gri yazar. |
| Tamamlanan görev | Listenin sonuna iner. Uygulama birden çok tamamlanan görevi tek satıra katlar: "N görev tamamlandı". Satıra dokununca liste genişler. |
| Taşıma menüsü | Açık görev satırının menüsünde Bugüne, Yarına ve Haftaya vardır. |
| Gereksiz seçenek | Görevin bitişi zaten o günse menü o eylemi sunmaz. Bugüne ait görevde Bugüne yoktur. Yarına ait görevde Yarına yoktur. |
| Kapalı görev | Tamamlanmış ya da iptal görevde taşıma yoktur. |
| Haftaya | Haftaya, sonraki haftanın başıdır. Hızlı girişte ve kısayolda yazılan "haftaya" ile aynı gündür. Üç yol aynı kuralı okur. |
| Hafta başı | Hafta başı cihaz takviminden gelir. Pazartesi başlayan takvimde pazartesi, öteki takvimlerde pazardır. |
| VoiceOver | VoiceOver eylemleri menüyle aynı listeden gelir. |
| Hepsini bugüne | Devreden görev varken Görevler başlığının ve "N devreden daha" satırının menüsünde durur. Katlanmışlar dahil bütün devreden görevleri bugüne yazar. |
| Toplu yazma | Uygulama her görevi yazmadan hemen önce dosyadan yeniden okur ve ayrı yazar. Bir görev değişmişse ya da yazma hata verirse uygulama kalan görevleri yine yazar. |
| Sonuç | Bilgi bandı sayıları gösterir: taşınan, değişmiş olduğu için taşınmayan ve taşınamayan görev. Otomatik yeniden deneme yoktur. |

#### Takvim bölümü

| Konu | Davranış |
|---|---|
| İzin sorulmadı | Bölüm "Takvim etkinliklerini göstermek için izin ver" düğmesini gösterir. |
| İzin var | Bölüm her zaman görünür. Etkinlik yoksa kartta tek satır durur: "Takvime etkinlik ekle". Okuma hatasında bantta "Yeniden dene" durur. |
| İzin yok | Bölüm, satır ve eylem yoktur. |
| Ekle | Etkinlik varken başlığın sağındaki "+" düğmesi formu o günle açar. Boş günde "+" yoktur; kartın satırı açar. VoiceOver adı "Takvime etkinlik ekle"dir. |
| Test ve tur | UI testinde ve ekran turunda takvim yalnız bellekteki sahte takvimden okunur; gerçek takvim okunmaz. Kişi sayfası da aynı kuralla çalışır. |
| Satır | Satıra dokunma etkinlik ayrıntısı sheet'ini açar. Alt satırda takvimin renkli noktası, saat aralığı ve takvimin adı durur: "19:00–20:00 · Ev". Ertesi gün biten etkinlikte yalnız bitiş yazar: "Bitiş 12 Kas 00:20 · Ev". Tekrarlayan etkinlikte tekrar da yazar. |
| Olay taslağı | Satırın bağlam menüsündeki ve ayrıntı sheet'indeki **Olay taslağı** etkinliği o günün hızlı girişine taslak olarak koyar. VoiceOver'da aynı adlı eylem vardır. Ayrıntı [Hızlı giriş](#hızlı-giriş) bölümündedir. |

**Etkinlik ayrıntısı sheet'i.**

| Konu | Davranış |
|---|---|
| İçerik | Kapat sağ üsttedir. Başlık onun altında, kendi satırında manşettir. Altında tarih ve saat aralığı ("11 Kas Çar · 19:00–20:00"), renkli noktayla takvimin adı, tekrar ve katılımcılar. |
| Eylemler | Kartın altında tek satır, küçük ve simgeli: "Düzenle", "Olay taslağı", sağda kırmızı "Etkinliği sil". Satır sığmazsa alt alta dizilir. |
| Düzenle | Form sheet içinde açılır. "Vazgeç" ayrıntıya döner. "Kaydet" sheet'i kapatır. |
| Salt okunur etkinlik | Yazılamayan takvimde (abonelik, doğum günleri) ve düzenleyeni başkası olan davette "Düzenle" ve "Sil" yoktur. Sheet "Bu etkinlik burada düzenlenemez." yazar. |
| 29 Şubat | Şubatın son günü kuralı tekrar satırında "Her yıl, şubatın son günü" yazar. Form bu kuralı menüde gösterir ve değiştirilmedikçe korur. |
| Tekrar bitişi | Kuralın bitiş tarihi varsa tekrar satırı onu da yazar: "Her hafta · 1 Oca 2027 tarihine kadar". |
| Silme | Onay ister: "Etkinlik silinsin mi?". Tekrarlayan etkinlikte iki seçenek vardır: "Yalnız bu etkinlik" ve "Bu ve sonrakiler". |
| Değişmiş etkinlik | Etkinlik bu arada takvimde silindi ya da taşındıysa uygulama yazmaz. Bant "Etkinlik takvimde değişmiş. Listeyi yenileyip yeniden dene." yazar. Tekrarlayan seride uygulama başka bir oluşuma yazmaz. |

**Etkinlik formu.**

| Alan | Davranış |
|---|---|
| Kalıp | Ortak sheet kalıbı: solda Vazgeç, sağda yeni etkinlikte "Oluştur", düzenlemede "Kaydet". Başlık boşken onay kapalıdır. |
| Başlık | Tek satır metin alanı. |
| Tüm gün | Anahtar. Açıkken başlangıç ve bitiş yalnız tarih seçer. |
| Başlangıç ve bitiş | Tarih ve saat seçicileri. Bitiş başlangıçtan önce olamaz. Gece yarısında biten etkinlik tüm güne geçince o tek gün olur. |
| Başlangıç: varsayılan | Yeni etkinlik bir sonraki tam saatte başlar ve 1 saat sürer. Bugün saat 23'ten sonra şimdiki 5 dakikada başlar. Başka günde 09:00'da başlar. |
| Satır dili | Bütün satırlarda etiket solda, değer ya da denetim sağdadır. Tekrar ve Takvim değeri vurgu renginde menüdür. |
| Tekrar | Menü: Yok, Her gün, Her hafta, Her ay, Her yıl. Takvimde başka bir kural varsa menüde "Özel" görünür; uygulama o kurala dokunmaz. Sayıyla biten kural da özeldir. Tarihle biten kuralda tekrar değişirse bitiş tarihi korunur. |
| Takvim | Menü: yazılabilir takvimler. Yeni etkinlikte seçim Ayarlar'daki varsayılan takvimdir. Tekrarlayan etkinlikte menü kapalıdır. Yazılabilir takvim yoksa "Oluştur" kapalıdır. |
| Tekrarlayan etkinliği kaydetme | Uygulama sorar: "Yalnız bu etkinlik" ya da "Bu ve sonrakiler". Tekrar değiştiyse yalnız ikincisi vardır. |
| Hata | Yazılamayan etkinlikte sheet açık kalır ve hatayı bantta gösterir. |
| Yazma | Uygulama yalnız takvime yazar. Düzenlemede yalnız kullanıcının değiştirdiği alanlar yazılır. Gün dosyasına ve kasaya hiçbir şey yazılmaz. Görev ve olay takvime yazılmaz. |

#### Olaylar bölümü

Uygulama saatli olayı dosyada saat sırasındaki yerine yazar. Ekran olayları dosyadaki sırayla gösterir. Kişi ve konum adları dokunma hedefi olan bağlantılardır. Bağlantıya dokunma varlık ekranını sheet içinde açar.

Olay metni düzenleme sheet'indeki anma şeridi hızlı girişteki yeni varlık kuralını kullanır. Yazarken oluşturulan varlık sheet'i kaydetmez ve kapatmaz. Kaydet sonrasında çıkan soruya verilen cevap kaydı tamamlar ve sheet'i kapatır.

#### Bağlam bölümü

| Satır | İçerik | Kural |
|---|---|---|
| Bu gün geçmişte | Önceki yıllarda aynı ay ve günde kişi ya da konum bağlantısı olan en yakın yıl. Tek satırdır. | İşaret sütununda yıl durur. Satırda o günün kaynak sırasındaki ilk 2 kişi ve ilk konum durur. Altında kaç yıl önce olduğu ve başka yıl sayısı yazar: "1 yıl önce bugün · ve 2 yıl daha". |
| Bu gün geçmişte: dışarıda kalan | Kişi ve konum bağlantısı olmayan gün, bugünün kendisi ve ileri tarihli dosyalar. | Özetler'deki gibi frontmatter bağlantıları dışarıdadır. |
| Bu gün geçmişte: 29 Şubat | 29 Şubat yalnız artık yılın 29 Şubat'ında görünür. | Satıra dokunma o günün ekranını açar. |
| Önemli tarihler | Kişi dosyasındaki ve kayıtlı özel tip dosyasındaki her tarih alanı. Bugün dahil sonraki 7 günde yıl dönümüyse bir satırdır. | En çok 3 satır görünür. Fazlası "ve N tarih daha" satırıdır. |
| Önemli tarihler: satır | İşaret sütununda Bugün, Yarın ya da kısa tarih durur. Satırda varlığın adı, altında alanın adı ve yıl yazar: "doğum günü · 31 yıl". | Aynı kişide 2 tarih alanı 2 satırdır. Satıra dokunma varlığın ekranını açar. |
| Önemli tarihler: dışarıda kalan | Konum dosyaları, geçersiz yazımlar, kaynak yılı bu yıldan büyük olanlar, ilk yıl dönümü gelmemiş olanlar ve kaynak tarihin kendisi: 0. yıl. | 29 Şubat tarihi, artık olmayan yılda 28 Şubat'a düşer. Bildirim yoktur. |

Uygulama bağlamı yalnız söyleyecek bir şey varken çizer. Bağlam boşken kart da yer tutmaz; başlığı yoktur.

#### Günlük yazısı

Varsa ekran serbest yazının ilk 4 satırını ve "Devamını yaz" bağlantısını gösterir. Dokunma tam ekran yazma alanını açar. Yazma alanındaki `@` önerileri ve belirsiz ya da bilinmeyen açık anma çözümü hızlı girişteki ortak şerittir. Uygulama kesin bağlantıyı yalnız değişen satırlara uygular. Yeni varlık kuralı hızlı girişteki gibidir: yazarken oluşturulan varlık metni kaydetmez, imleç alanda kalır. Kaydetme sonrasında çıkan soruya verilen cevap kaydı tamamlar.

#### Bu güne bağlananlar

| Konu | Davranış |
|---|---|
| Yer | Günlük yazısından sonra, ekranın sonunda. |
| Kaynak | Notlar, varlık dosyaları ve başka günler. Günün kendi dosyası dahil değildir. Bölüm o güne çözülen wikilink satırlarını listeler. |
| Satır | Kaynak adı ve bağlantılı satırın metni. Başlıkta `SectionHeader` ve sayaç durur. |
| Dokunma | Kaynağın ekranını açar: not, varlık ya da gün. |
| Boş ya da hata | Bölüm boşsa ya da sorgu hata verirse uygulama bölümü çizmez. Bölüm yer tutmaz. |
| Geçmiş gün | Bugün'de ve Gün ekranında aynıdır. |

#### Günü kapat satırı

| Konu | Davranış |
|---|---|
| Yer | Ekranın son öğesi. Tek satırlık kart: "Günü kapat", `button.closeDay`. Bölüm başlığı yoktur. |
| Koşul | Akışın listeleyeceği açık görev ya da işaretlenmemiş günlük hedef varken görünür. İkisi de yokken, o gün hiçbir şey bitmediyse ve günlük yazısı yoksa da görünür. |
| Gün tamam | Açık görev ve günlük hedef kalmamışken ve o gün en az biri bitmişken aynı yerde "Gün tamam" satırı durur. Günlük yazısının eksik olması satırı engellemez. Dokunma akışı özet adımından açar. |
| Künyeden ayrıldığı yer | Künye kalan iş sayarken de "Gün tamam" durabilir. Bu iki durumda olur: bugün yazılıp bitişi ileride olan görev ve tamamlanmamış haftalık hedef. İkisi de bugün kapanması gereken iş değildir. |
| Satır yok | Kalan ve biten bir şey yokken günlük yazısı varsa satır yer tutmaz. |
| Mac | Sağ paneldeki düğme aynı koşullara uyar. |
| Günlük yazısı tanımı | `Diary` bölümündeki düz metin. Ölçü, ekrandaki "Günlük yazısı ekle…" önizlemesiyle aynıdır. Bölüm yoksa, boşsa ya da yalnız başlık taşıyorsa günlük yazısı yoktur. |
| Boş gün | Ekran kısa olduğu için satır ilk ekranda görünür. |
| Geçmiş gün | Satır yoktur. |
| Neden sonda | Yukarıdaki her satır ilk olay satırını ilk ekrandan aşağı iter. |

### Günü kapat

**Günü kapat akışının adımları ve geçişleri.**

```mermaid
stateDiagram-v2
    [*] --> Gorevler: açık görev var
    [*] --> Hedefler: açık görev yok, bekleyen günlük hedef var
    [*] --> Gunluk: ikisi de yok ya da günlük hatırlatması
    [*] --> Ozet: Gün tamam satırı
    Gorevler --> Hedefler: Atla ya da İleri
    Gorevler --> Gunluk: Atla ya da İleri, hedef adımı yok
    Hedefler --> Gunluk: İleri
    Hedefler --> Gorevler: Geri
    Gunluk --> Hedefler: Geri
    Gunluk --> Gorevler: Geri, hedef adımı yok
    Gunluk --> Ozet: İleri
    Ozet --> Gunluk: Geri
    Gorevler --> [*]: Kapat
    Hedefler --> [*]: Kapat
    Gunluk --> [*]: Kapat
    Ozet --> [*]: Bitir ya da Kapat
```

**Akışın girişleri ve genel kuralları.**

| Konu | Davranış |
|---|---|
| Giriş | Bugün'deki "Günü kapat" satırı kısa bir sheet açar. Mac'te sheet aynıdır. |
| Bildirimden giriş | Akşamki günlük hatırlatmasına (`diary-<gün>`) dokunma akışı günlük adımından açar. |
| Bildirim günü | Bildirimdeki gün akışın günü değildir. Dünkü hatırlatma da bugünün akışını açar. O gün için görev ya da hedef adımı varsa akışta durur. "Geri" bu adımlara döner. |
| Tek açılış | Her dokunuş akışı bir kez açar. Bugün ekranı sonradan yenilense de uygulama akışı kendiliğinden yeniden açmaz. |
| Soğuk açılış | Uygulama soğuk açılıyorsa akış kasa okunana kadar bekler. |
| Amaç | Bugün açık kalanların üstünden bir kez geçmek. Suçlayıcı söz yoktur. |
| Kasaya işaret | Akış "gün kapandı" işareti yazmaz. Uygulama yalnız kullanıcının seçtiklerini yazar. Seçim ve cümle yoksa hiçbir dosyaya dokunmaz. |
| Çubuk | Çubukta yalnız "Kapat" vardır. Eylemler ekrandadır. "Vazgeç" yoktur, çünkü işaretlenen hedef, uygulanan görev seçimi ve yazılan cümle anında dosyaya gider. Uygulanmamış seçimi ve boş cümleyi kapatma yazmaz. |
| Yazılmamış cümle | Metin adımlar arasında alanda kalır. Alanda metin varken kapatma "Kaydedilmemiş değişiklikler" sorusunu açar: "Yaz" cümleyi ekler ve akışı kapatır, "At" metni bırakır, "Vazgeç" akışta kalır. Yazma hata verirse akış günlük adımında açık kalır ve metin alanda durur. Aşağı çekme sheet'i kapatmaz. |
| Sayı kartı | İlk üç adımın üstünde olay, biten görev ve kalan görev sayısı durur. Sayılar Bugün'ün sayaçlarıyla aynı kaynaktan gelir ve akıştaki her yazmayla yenilenir. |
| Yazma sırasında | Görevler uygulanırken ve cümle yazılırken sheet kapanmaz. "Kapat" ve aşağı çekme yazma bitene kadar bekler. Kullanıcı sonucu görür. |
| Gece yarısı | Akış açıldığı günü kapatır. Liste, tamamlanma tarihi, hedef işareti, cümle ve özet o güne aittir. |
| Adım sayacı | Manşetin altında adım yazar: dört adım da varken "Adım 1/4". Akış boş adımı atlar ve sayaç yalnız kalan adımları sayar. "Gün tamam" satırından açılan sheet'in başlığı "Gün tamam"dır ve adım yazmaz. |
| Değişmeyen adımlar | Günlük ve özet adımları her açılışta vardır. |
| Boşalan adım | Akış sırasında boşalan adım yerinde kalır ve tek cümle söyler: "Bugün için açık görev yok." |
| Güncellik | Akış her açılışta kasanın o anki durumunu gösterir. |
| VoiceOver | Adım değişince VoiceOver ekranın başına döner ve yeni adımı okur. |

**Her adımın içeriği.**

| Adım | İçerik | Eylemler ve yazma |
|---|---|---|
| 1 Görevler | Bugün'deki açık görevler: devredenler katlanmadan, bugünün görevleri, bugün yazılan tarihsizler. Bugün yazılıp bitişi ileride olan görev Bugün'de görünür ama bu adıma girmez: bitiş tarihi zaten seçilmiştir, Yarına onu geri çekerdi. | Her görevin altında "Karar" menüsü durur: Kalsın (varsayılan), Bitti, Yarına, Haftaya. VoiceOver her görevi tek öğe okur: ad görev metni, değer seçimdir. |
| 1 Görevler: Uygula | "Uygula" seçimleri birlikte yazar. Bitti görevi bugünün tarihiyle tamamlar. Yarına ve Haftaya yalnız bitiş tarihini değiştirir. Kalsın hiçbir şey yazmaz. | Taşıma kuralı ve yazma yolu Bugün'deki [toplu yazma](#görevler-bölümü) ile aynıdır. |
| 1 Görevler: Hepsini yarına | 2 ve üstü açık görev varken listenin üstünde durur. Kalsın durumundaki her görevin seçimini Yarına yapar; Bitti ve Haftaya seçimlerine dokunmaz. | Dosyaya yazmaz; kullanıcı "Uygula" ile onaylar. |
| 1 Görevler: ilerleme | "Uygula" hatasız biter ve açık görev kalmazsa akış sonraki adıma kendiliğinden geçer. Sonuç bandı o adımın üstünde de durur ve VoiceOver sonucu okur. | Kısmi ya da hatalı sonuçta ve açık görev kaldığında akış bu adımda kalır. |
| 1 Görevler: sonuç | Bilgi bandı sayıları gösterir: tamamlanan, taşınan, değişmiş olduğu için yazılmayan, yazılamayan. | Yazılan görev listeden çıkar. |
| 1 Görevler: tekrar | Tekrarlayan görev tamamlanınca yeni örnek doğar. Bitişi bugün ya da öncesiyse yeni örnek Bugün'deki gibi listeye açık görev olarak girer. | Seçim yoksa "Uygula" kapalıdır. "Atla" sonraki adıma geçer. Uygulamadan sonra düğmenin adı "İleri" olur. |
| 2 Hedefler | Akış açıldığında bugün hedefine ulaşmamış günlük hedefler. Satır Bugün'deki hedef satırıdır. | Artı hedefi işaretler ya da 1 artırır; hedefi `20`'den büyük sayı hedefinde artı yoktur. Uygulama her dokunuşu Bugün'deki gibi hemen yazar. |
| 2 Hedefler: miktar | Sayısal değere dokunma satırın altında miktar alanını açar. | Alan hedef ayrıntısındaki miktar alanıyla aynıdır. Akış zaten sheet olduğu için ayrıntıya geçilmez. |
| 2 Hedefler: liste | İşaretlenen hedef bu açılışta listede kalır. Kullanıcı işareti geri alabilir. Sonraki açılışta hedef görünmez. | Haftalık ve yıllık hedefler burada yoktur. "Geri" görev adımına, "İleri" günlük adımına gider. Görev adımı yoksa "Geri" yoktur. |
| 3 Günlük | Tek satırlık alan: "Bugünden bir cümle". Alan boşken ana düğme "İleri"dir. Alan doluyken ana düğme "Yaz" olur: cümleyi yazar ve özete geçer. | Boş ya da yalnız boşluk olan metin hiçbir dosyaya dokunmaz ve dosya oluşturmaz. |
| 3 Günlük: yazma | Kullanıcı çok satır yapıştırırsa uygulama metni olduğu gibi günlüğün sonuna ekler. Var olan baytlar değişmez. | Görev, başlık ya da kod çiti gibi okunan satır düz metin olarak gider. Görev doğmaz. |
| 3 Günlük: dosya | Gün dosyası yoksa uygulama var olan gün oluşturma yolunu kullanır. | Başarıda alan boşalır ve kısa onay özet adımında görünür. Kullanıcı özetten "Geri" ile dönüp ikinci cümle yazabilir. |
| 3 Günlük: hata | Yazma hata verirse akış bu adımda kalır, metin alanda durur ve hata türüne göre mesaj görünür. | İndeks güncellemesi hata verirse cümle dosyadadır. Uygulama cümleyi yeniden eklemez. "Geri" önceki adıma döner. |
| 4 Özet: görevler | O gün biten görevlerin sayısı ve adları. En çok 5 ad durur, sonra "N görev daha" gelir. | Bu adım hiçbir şey yazmaz. |
| 4 Özet: hedefler | O günkü kayıtla tamamlanan günlük ve haftalık hedefler, güncel zincir sayısıyla. Kilometre taşı ulaşıldığı gün, yıllık hedef hedefine o günün kaydıyla ulaştığında görünür. | Haftanın önceki günlerinde tamamlanan ve bugün kaydı olmayan hedef görünmez. |
| 4 Özet: olay ve kişiler | O günkü olay sayısı ile olaylarda ve günlük yazısında anılan kişiler. Her kişi bir kez görünür. | "Bitir" akışı kapatır. "Geri" günlük adımına döner. İkisi ekranın altında sabit durur. |
| 4 Özet: hafta | "Bu hafta 5 gün yazdın, geçen hafta aynı güne kadar 3." Hafta ve sayım [Özetler](#özetler) ile aynıdır. | Satır yalnız bu hafta öndeyken görünür. Eşitlikte, gerideyken ya da geçen hafta kayıt yokken çizilmez. |
| 4 Özet: boş gün | Biten bir şey yoksa yalnız olay sayısı durur. Olay da yoksa "Bugün için bu kadar." yazar. | Özet kalan işi saymaz. Biten iş varken "İleri" ile özete ilk gelişte iPhone başarı titreşimi verir. Aynı açılışta titreşim yinelenmez. "Gün tamam" satırından açılışta titreşim yoktur. |

### Hızlı giriş

**Gönderim sırasında hızlı giriş, model, kasa ve indeks arasındaki akış.**

```mermaid
sequenceDiagram
    actor Kullanici as Kullanıcı
    participant Kutu as Hızlı giriş
    participant Serit as Anma şeridi
    participant Model as Giriş modeli
    participant Kasa as Gün dosyası
    participant Indeks as İndeks
    Kullanici->>Kutu: Metni yazar, Gönder
    Kutu->>Model: submit
    Model->>Model: Görev kipinde tarih, öncelik ve tekrarı ayırır
    alt Belirsiz ya da bilinmeyen açık anma var
        Model->>Serit: Soruyu gösterir
        Serit->>Kullanici: Hangisi? ya da kişi veya konum olarak ekle
        Kullanici->>Serit: Seçer
        Serit->>Kasa: Yeni varlık dosyasını yazar, gerekirse
        Serit->>Model: submit yeniden
    end
    Note over Kullanici,Serit: Yazarken oluşturma varlığı yazar ama submit çağırmaz. Yalnız gönderimdeki soru gönderimi tamamlar.
    Model->>Model: Anmaları bağlantıya çevirir
    Model->>Kutu: Alanı boşaltır, klavye açık kalır
    Model->>Kasa: Olayı ya da görevi gün dosyasına yazar
    Kasa->>Indeks: Uygulama değişen dosyayı indekse işler
    alt Yazma hata verir
        Model->>Kutu: Taslağı ve çipleri geri koyar, hata metni
    end
```

Uygulama önce dosyaya yazar, sonra indeksi günceller. Yazma hata verirse alan taslağı geri alır. Art arda giriş için alan gönderimden hemen sonra boşalır.

**Hızlı girişte nerede ne var.**

| Öğe | Yer | Davranış |
|---|---|---|
| Kip | iPhone'da üst satırın başı; Mac'te hızlı girişin başı | İki sözcük: **Olay** ve **Görev**. Varsayılan Olay'dır. Mac'te ⌘⇧T kipi değiştirir. |
| Saat | Olay kipinde üst satırın sonunda saat simgeli çip ("⏱ 09:41"); saatsizken "⏱ Saat". iPad ve Mac'te kipin yanında | Olay varsayılan olarak şu anki saati alır. Kullanıcı saati kaldırabilir ya da değiştirebilir. |
| Çip satırı | iPhone'da hızlı girişin üst satırı, kip ile saat ya da tarih arası; iPad'de ve Mac'te hızlı girişin üstü | Ad çipleri, öncelik ve tekrar çipleri, takvim katılımcı çipleri. Sığmayan çipler yana kayar; şerit sona kayınca son çip solmadan görünür. Alanın içinde vurgu yoktur. |
| Çip satırı: iPhone | Hızlı girişin üst satırı | Tarih denetimi tam görünür; yalnız çipler daralır ve kesilen çip sağda solar. Hızlı giriş satır eklemez; klavye açıkken sayfayı örtmez. |
| Tarih denetimi | Görev kipinde; iPhone'da üst satırın sonunda, saat çipinin yerinde; öteki düzenlerde çip satırının başında | Metinden okunan tarihi onay için gösterir. Kullanıcı dokunup düzeltir. |
| Proje önerisi | Hızlı girişin üstü | Görev kipinde `#project/` yazınca var olan proje adları çıkar. |
| Anma şeridi | Hızlı girişin üstü | `@` önerileri, "hangisi?" sorusu ve yeni varlık oluşturma. Aday tek satırdır: "Mert Aksu (iş)". Eylemler tek satırdır; sığmayan eylem alt satıra geçer. |
| Öneriler | Olay kipinde boş alanın sonu, yalnız iPhone | Simge sistemin günlük önerileri seçicisini açar. iPad, Mac ve çerçevesi olmayan yapı simgeyi göstermez. Alan dolunca simge gider. |
| Gönderim | iPhone'da alt satırın sonu, alanın yanında; Mac'te hızlı girişin sonu | Gönder düğmesi her zaman yerindedir. Gönderimde alan boşalır, klavye açık kalır; kullanıcı art arda giriş yapar. |

**Günlük önerisinden olay metni (iPhone).**

| Konu | Davranış |
|---|---|
| Doldurma | Seçilen öneri alana metin olarak girer. Uygulama kendiliğinden yazmaz; kullanıcı Gönder'e basar. Alanda yazılmış taslak varsa uygulama öneriyi almaz ve nedenini söyler: takvim taslağıyla aynı kural. |
| Konum ve kişi | Konum yalnız konumlarla, kişi yalnız kişilerle ve tam adıyla eşlenir. Tek eşi olan ad metne `@Ad` olarak girer ve sabitlenir. Belirsiz ad `@Ad` olarak girer; gönderim "hangisi?" sorusunu açar. |
| Eşi olmayan ad | Öteki adlar metne girmez: kendi türünü ve tam adını taşıyan bir çip olur. Yalnız öteki türde eşi olan ad da çip olur. Dokunulmayan çip yazılmaz. |
| Ad çipine dokunma | Ad o türle oluşturulur; ad alınmışsa şerit ayırt ediciyi sorar. Oluşan ad metne sabitlenmiş girer. |
| Ad kuralının nedeni | Tanıyıcı tür bilmez ve adın ilk sözcüklerini başka bir varlığa bağlayabilir. Ad, rehberden içe aktarmadaki gibi temizlenir: bağlantıyı bozan işaretler düşer, adres ad sayılmaz. |
| Kısa metin | Egzersiz: `Koşu 32 dk`. Adım: `5.234 adım`. Şarkı, podcast ve öteki medya: `Şarkı – Sanatçı`. |
| Kısa metin: takvim ve yansıma | Takvim etkinliği yalnız başlığıdır; saati girişin saati olur: `- 16:00 Diş hekimi`. Yansıma sorusu ve ruh hali (`Ruh hali: iyi`) metin olur. Emoji yoktur. |
| Kısa metin: işaretler | Başlıktaki `[[` ve `]]` tek parantez olur. Sözcük başındaki `@` ve `#` tam genişlikli `＠` ve `＃` olur. Böylece başlık bağlantı, anma ya da etiket oluşturmaz. |
| Ad yalnızsa | Öneride yalnız konum ve kişi varsa satır önerinin başlığıyla başlar. Başlık adlardan biriyse başlık yazılmaz. |
| Birden çok öğe | Kendi sözcüğü olan her öğe ayrı olay satırıdır. Konum ve kişiler ilk satıra bir kez girer. İlk satır alana girer; sonraki satır ancak öneri satırı gönderilince gelir. |
| Sıradaki satır | Kullanıcının kendi yazdığı olay ya da görev sıradaki satırı getirmez ve kipi değiştirmez. Alan boşsa not satırındaki "Sıradaki" bekleyen satırı getirir. |
| Fotoğraf ve video | Yazılmaz: kasa biçiminde ek dosya kuralı yoktur. Hızlı girişin üstünde tek satır not durur: "Fotoğraf ve videolar yazılmaz." Not bekleyen satır sayısını da söyler. ✕ notu ve bekleyen satırları kapatır. |
| Gün ve saat | Öğenin anı girişin saati olur. Anın günü sayfanın günüyse satır o sayfaya gider; değilse anın gününün dosyasına gider. Anın günü bugünse satır bugüne gider. |
| Başka güne yazma | Hızlı girişin üstündeki not o günü söyler, örneğin "19 Eki için.". Kullanıcı tarihi görmeden başka güne yazılmaz. Alan boşalınca gün de gider; sonra yazılan giriş sayfanın gününe gider. |

**Anma ve ad çipi kuralları.**

| Konu | Davranış |
|---|---|
| `@` önerisi | `@` kişi ve konum önerilerini açar. Aynı `@` şeridi olay metni düzenleme sheet'inde ve günlük yazısı düzenleyicisinde de vardır. |
| `@` olmadan tanıma | Uygulama bilinen adları yazarken de tanır. |
| Rakam adı | Uygulama adı tamamen rakam olan varlığı (`12`) yalnız `@` ile tanır. Öneriden seçilen rakam adı metne `@12` olarak girer. Gönderim onu bağlantıya çevirir. |
| Ad çipi | `@` olmadan yazılıp tanınan her ad, olay ve görev kipinde, tek çip satırında bir çiptir: `Deniz ✕`. |
| Belirsiz ad çipi | Birden çok varlığa uyan adın çipi işaretlidir: `Mert Aksu? ✕`. |
| Çipe dokunma | Uygulama o geçişi bu girişte bağlamaz. Uygulama adı dosyaya düz metin olarak yazar: ekiyle birlikte `Deniz'le`. Hangisi olduğunu sormaz. Uygulama aynı satırdaki başka bir `Deniz` geçişini yine bağlar. |
| Çip almayan adlar | Kullanıcının `@` ile yazdığı ad, öneriden seçtiği ad, takvim taslağının ve konum önerisinin sabitlediği `@Ad`. Kullanıcı bu adları kendisi istedi. Vazgeçmek için metni düzenler. |
| Metin değişimi | Geri alma, görev ifadelerindeki gibi adla birlikte yer değiştirir. Kullanıcı adı silerse ya da değiştirirse uygulama geri almayı unutur. Kullanıcı adın önüne `@` yazarsa uygulama adı bağlar. |
| İfade içindeki ad | Görev kipinde bir ifadenin içindeki ad çip almaz: `Cuma` adlı kişi, `Cuma'yı ara`. Gönderim adı ifadeyle birlikte çıkarır. Kullanıcı ifadenin çipini geri alınca adın çipi gelir. |
| Birleşen ad | İfade çıkınca geri alınan ad yanındaki sözcükle daha uzun bir ada birleşirse birleşen ad da düz kalır: `Mert yarın Aksu` → `Mert Aksu`. |
| Birden çok aday | Uygulama en olası adayı önerir. Emin değilse seçim ister. |
| Tanınmayan `@` adı | Şerit "kişi olarak ekle" ya da "konum olarak ekle" seçeneğini gösterir. Aynı adda varlık varsa kısa bir ayırt edici sorar. |
| Yeni varlık: yazarken | "Yeni kişi oluştur", "Yeni konum oluştur" ya da "… olarak ekle" varlık dosyasını yazar. `@Ad` metinde sabit kalır, hızlı giriş ve klavye açık kalır; uygulama metni göndermez. Sabit ad yeni öneri ya da ikinci oluşturma seçeneği açmaz. |
| Yeni varlık: gönderim sonrasında | "Kişi olarak ekle" ya da "Konum olarak ekle" varlığı yazar ve gönderimi tamamlar. |
| Oluşturma onayı | Yazarken oluşturmadan sonra şeritte tek satır durur: "Deniz Arıkan kişi olarak eklendi". Satır 2 saniye sonra ya da bir sonraki tuşta gider. VoiceOver aynı metni duyurur. Gönderim sonrasında onay satırı yoktur; olay listeye girer. |
| Oluşturmada "Vazgeç" | Yazarken: soru kapanır, metin yazıldığı gibi kalır. Gönderim sonrasında: `@` işareti kalkar, ad düz metin olur ve gönderim sürer. |

**Görev kipi kuralları.**

| Konu | Davranış |
|---|---|
| Öncelik | Başta ya da sonda bağımsız `!` orta, `!!` yüksek önceliktir. |
| Tekrar | `her hafta` ya da `every week` gibi tekrar ifadesini uygulama önceden gösterir. Gönderim ifadeyi alanlara çevirir. |
| Tarih | Uygulama tarihi cümleden çıkarır: "yarın Ahmet'i ara". Tarih hızlı girişin üstünde onay için durur. |
| İfade çipi | Tanınan her tarih, öncelik ve tekrar ifadesi tarih denetimiyle aynı satırda bir çiptir: `yarın ✕`, `!! ✕`, `Her hafta ✕`. Tekrar çipi ifadenin nasıl anlaşıldığını gösterir. Ayrı tekrar etiketi yoktur. |
| Çipe dokunma | Uygulama tanımayı geri alır. İfade görev metninde düz sözcük olarak kalır ve alana dönüşmez. |
| Metin değişimi | Geri alma sözcüğüyle birlikte yer değiştirir. Kullanıcı sözcüğü silerse ya da değiştirirse uygulama geri almayı unutur. |
| Taşma | Çipler satıra sığmazsa satır yana kayar. |
| Elle seçilen tarih | Metinden okunan tarih değişene kadar geçerlidir. Başka sözcük yazmak ya da silmek seçimi bozmaz. Metne tarih ifadesi yazmak ya da olanı değiştirmek seçimi düşürür. |
| Tekrar içindeki gün | `her salı` gibi tekrarın içindeki gün adı tarih ifadesi değildir. |

**Takvim etkinliğinden taslak.**

| Konu | Davranış |
|---|---|
| Doldurma | Takvim satırındaki "Olay taslağı" eylemi hızlı girişi olay kipine alır. Metin etkinliğin başlığıdır. Saat etkinliğin başlangıcıdır. |
| Saatsiz taslak | Tüm gün etkinliğinde ve başka bir gün başlamış etkinlikte taslak saatsizdir. |
| Tek eşleşen katılımcı | Kasada tek varlığa uyan katılımcı metne sabitlenmiş `@Ad` olarak girer. Eşleşme adın ya da takma adın tamamıdır. |
| Belirsiz katılımcı | Birden çok varlığa uyan ad sabitlenmeden `@Ad` olarak girer. Gönderimde ortak şerit hangisi olduğunu sorar. |
| Karşılığı olmayan katılımcı | Metne kendiliğinden girmez. Hızlı girişin üstünde `+ Ad` çipi olur. Dokunma `@Ad` ekler. "Kişi olarak ekle" sorusu her `@` anmasındaki gibi gönderimde çıkar. |
| Kullanılmayan bilgi | E-posta biçimindeki ad, boş ad, takvimin kullanıcının kendisi diye işaretlediği katılımcı, oda, kaynak, grup ve etkinliğin konumu. |
| Dolu alan | Alanda taslak varsa eylem alana dokunmaz. Şerit nedenini söyler. |
| Yazma | Kaydı kullanıcı gönderir. Gönderimden önce uygulama dosyaya yazmaz. Taslak takvime yazmaz. |
| Temizleme | Kullanıcı metni tümüyle silince ya da gönderince taslağın saati ve çipleri de gider. |

**Konum önerisi.**

| Konu | Davranış |
|---|---|
| İzin | Kullanıcı konum iznini Ayarlar → Takvim ve Konum düğmesiyle verir. |
| Ölçüm | Odaklanma ve gönderim en çok dakikada bir, tek seferlik GPS ölçümü ister. |
| Çip | Hızlı girişin üstündeki en yakın konum çipi dokunmayla sabit `@Konum` anması ekler. |
| Kapatma | Kapatma o taslak oturumu boyunca geçerlidir. Gönderim kapatmayı sıfırlar. |
| Kip | Olay ve görev aynı davranışı kullanır. |
| Ayar | Konum önerisi anahtarı ve sistem ayarları bağlantısı Ayarlar → Takvim ve Konum'dadır. |

### Günlük

**Günlük ekranında nerede ne var.**

| Öğe | Yer | Davranış |
|---|---|---|
| Manşet | Listenin içinde | Manşet "Günlük". Gezinme çubuğunda büyük başlık yoktur. Sağda arama simgesi durur. |
| Özetler ve Haftalık inceleme | Manşetin altı, sola yaslı | İki çip. Özetler çipi Özetler ekranını iter; Haftalık inceleme çipi (`button.weeklyReview`) sheet açar. Bu hafta yapıldıysa çipin altında "Bu hafta yapıldı" yazar. |
| Bilgi bandı | Çiplerin altı | İnceleme yazıldıktan sonra görünür. Kapatma düğmesi vardır. |
| Ay takvimi | Çiplerin altı, kartta | Ay adı solda, önceki ve sonraki ay okları sağda yan yanadır. Gün başlıkları kısaltmadır ("Pzt Sal Çar"). Bir güne dokunma o güne atlar. |
| Ay takvimi: gün işaretleri | Takvim hücresi | Günün altında yoğunluk düzeyine göre 1–3 nokta durur; boş gün işaretsizdir. Bugün halkalıdır. Gelecek günler üçüncül metin rengindedir. |
| Gün listesi | Takvimin altı | Ters kronolojik; her ayın günleri tek kartta, ayraçlı satırlardır. İçinde bulunulan ay başlıksızdır; önceki ayların kartı üstünde ay adı ve yılı yazar. Gün yoksa "Henüz gün yok". |
| Gün satırı | Gün listesi | Solda büyük gün rakamı ve kısa gün adı; ortada "Bugün · 2 olay · 2 görev" ve ilk olayın ilk satırı; sağda "›". Olay yoksa günlük yazısının ilk satırı durur. |
| Platform farkı: Günlük sütunu | Mac ve bölünmüş kabuk | Manşetin altında Özetler ve Haftalık inceleme bağlantıları, altında ay takvimi ve gün listesi durur. Gün satırı kalın "20 Eylül Pazar", sağda "2 olay · 6 görev" ve altında günün ilk satırını gösterir. Mac'te manşet ve bağlantılar sabittir; takvim ve gün listesi birlikte kayar. |
| Platform farkı: sütun takvimi | Mac ve bölünmüş kabuk | Ay adı ortadadır, oklar iki yandadır, gün adları tek harftir. iPad'de takvim kartsızdır, Mac'te karttadır. |

Bir güne dokunma Gün ekranını açar.

#### Gün ekranı

**Geçmiş günün ekranı saatli bir programdır.**

```mermaid
flowchart TD
    A[Gezinme satırı: geri, ay seçici; sağda günün grafiği ve arama] --> B[Hafta şeridi]
    B --> B1[Gün başlığı: tam tarih ve günün sayıları]
    B1 --> B2[Takvim bölümü]
    B2 --> C[Saatli program: saat sütunu ve kartlar]
    C --> D[Saatsiz grubu]
    D --> E[Hedef kayıtları kartı]
    E --> F[Günlük yazısı kartı]
    F --> G[Bu güne bağlananlar kartı]
    G --> H[Altta sabit hızlı giriş kapsülü]
```

| Öğe | Davranış |
|---|---|
| Gezinme satırı | En üstte tek satır: solda "‹" geri çipi, ortada ay seçici (ay, yıl ve aşağı ok), sağda arama. Gün dosyası bağlantı içeriyorsa aramanın solunda günün grafiği simgesi durur. Ay seçici dokunmayla "Ay seç" sheet'ini açar; seçilen gün ekranı değiştirir. |
| Gezinme satırı: sığmayan ay seçici | Ay seçici ortaya sığmazsa geri çipi ile simgelerin arasına kayar; oraya da sığmazsa satırın altına iner. |
| Gezinme satırı: platform farkı | iPhone sekme kabuğunda sistem gezinme çubuğu gizlidir. iPad bölünmüş kabukta geri düğmesi sistem çubuğundadır. |
| Hafta şeridi | Bugün'deki şerit. Bir güne dokunma o günü gösterir. |
| Gün başlığı | Hafta şeridinin altında günün tam tarihi: "12 Ekim Pazartesi"; başka yılın gününde yıl da yazar. Sağında günün sayıları durur: "3 olay · 2 görev"; sığmazsa sayılar tarihin altına iner. Sıfır olan parça yazılmaz; Bugün'deki künye cümlesi ve çipler yoktur. |
| Saatli program | Solda saat sütunu, sağda olay ve görev kartları saat sırasıyla. Kartın solunda simge kutusu, sağında "›" durur; görev kartı görev kutusunu taşır. Renkli çubuk yoktur. |
| Saatsiz grubu | Saati olmayan olay ve görevler en altta "Saatsiz" başlığının altında, dosyadaki sırayla. |
| Takvim | Gün başlığının altında, Bugün'deki [Takvim bölümü](#takvim-bölümü): o günün etkinlikleri ve "Takvime etkinlik ekle". |
| Seçili kart | Dokunulan kart seçilir ve altında not satırını gösterir: olayın alt satırları ya da görevin tarihi. İkinci dokunma düzenlemeyi açar. |
| Hedef kayıtları | O günün hedef kayıtları kartta. Kullanıcı kaydı düzeltir. |
| Günlük yazısı ve bağlananlar | Bugün'deki kartların aynısı. |
| Platform farkı: üst bölüm | iPad ve Mac'te hafta şeridi ve ay seçici yoktur; takvim yandaki sütundadır. Başlık "17 Eylül" ve gün adıdır. Altında "3 olay · 2 görev · 2 hedef kaydı" yazar; sonra hedef kartları gelir. |
| Platform farkı: Program kartı | iPad ve Mac'te tek "Program" kartı durur; başlığın sağında "3 olay · 2 görev" yazar. Kartta her kayıt saat sırasıyla bir satırdır; saatsiz kayıt sonda "—" taşır. Satırın sağında "Olay" ya da "Görev" etiketi durur. |
| Platform farkı: seçim | Seçme ve düzenleme iPhone'daki gibidir. Satır çizimi `design.md` "Ekran başına görünüm" tablosundadır. |
| Boş gün | "Bu gün henüz bir şey yazılmadı." |
| Taşıma | Gün ekranında görev taşıma menüsü ve VoiceOver taşıma eylemleri yoktur. |
| İtilen sayfa | Gün ekranından açılan sayfanın geri öğesi günün kısa tarihidir: "‹ 17 Eyl". Başka yılın gününde yıl da yazar. |

Kullanıcı geçmiş bir güne olay ekler ve o günün hedef kayıtlarını düzeltir.

### Özetler

**Özetler ekranının yukarıdan aşağı sırası.**

```mermaid
flowchart TD
    A[Manşet: Özetler] --> B[Sekme: Hafta, Ay, Yıl]
    B --> C[Dönem satırı: önceki, dönem adı, sonraki]
    C --> D{Dönem boş mu}
    D -->|Evet| E[Tek cümle, açık görevler satırı, Önceki döneme git]
    D -->|Hayır| G[3 sayı kartı ve fark yazısı]
    G --> F[Ritim: haftada 7 gün çubuğu, ayda 30 günlük kare, yılda 12 ay çubuğu]
    F --> Y[Yalnız yılda: Yazılan günler haritası]
    Y --> W[Ay ve yılda: Haftanın günleri]
    W --> J[Görevler: açık görev eğrisi ve yığılı çubuk]
    J --> H[En çok görüşülen ve En çok gidilen]
```

| Öğe | Davranış |
|---|---|
| Giriş | Günlük ve Mac kenar çubuğu Özetler'i açar. |
| Dönem sekmesi | Hafta \| Ay \| Yıl. Hafta pazartesi–pazar haftasıdır. Ay takvim ayıdır. Yıl takvim yılıdır. |
| Dönem düğmeleri | Önceki ve sonraki dönem. Bugünün döneminden sonraki döneme geçiş yoktur. Gösterilen dönem bugünü içermiyorsa dönem adının yanında "Bu hafta", "Bu ay" ya da "Bu yıl" kapsülü görünür; ayrı satır açmaz. iPhone'da yatay kaydırma da dönemi değiştirir. |
| Ritim | Kartta. Hafta ve Yıl: dönemin birimleri başına olay sayısı çubuğu; hafta birimi gündür, yıl birimi aydır. Önceki dönemin aynı sıradaki birimi arkada geniş ve soluk çubuktur. |
| Ritim: Ay | Ayın her günü için içinde gün rakamı olan bir kare, satırda 10 gün. Olaylı gün dolu, yalnız günlük yazısı olan gün yarım, yazılmayan gün boş karedir. Gelecek günde kare yoktur; bugün halkalıdır. |
| Ritim: Ay başlığı | Süren ayda başlığın sağında sayılan son gün yazar: "20 Eyl'e kadar"; biten ayda "26/30". VoiceOver tek öğe okur: "30 günün 22'sinde yazıldı". |
| Yazıldı işareti | Hafta ve Yıl ritminde her birimin altında durur. Dolu nokta: gün yazıldı ya da birimin ölçülen günlerinin en az yarısı yazıldı. Halka: yarıdan azı yazıldı. Kısa çizgi: hiç yazılmadı. İşaret yok: birim henüz başlamadı. |
| Yazılan günler | Yalnız Yıl sekmesinde, ritim şeridinin altında. 12 satır: satır başında kısa ay adı, ardından ayın 1'inden 31'ine kadar birer ısı haritası hücresi. Başlığın sayacı yılın "Yazılan gün" sayısıdır: "243 gün". |
| Yazılan günler: hücre | Yazılmayan gün boş, yalnız `Diary` yazısı olan gün kısmi, en az bir olayı olan gün tam hücredir. Bugün çerçevelidir. Ayda olmayan tarih ve bugünden sonraki gün çizilmez. |
| Haftanın günleri | Ay ve Yıl sekmelerinde, ritim şeridinin (yılda yazılan günler haritasının) altında, ana sayıların üstünde. Pazartesi'den Pazar'a 7 satır: gün adı, yazma oranı çubuğu ve sağda "3/4" sayacı. Hafta sekmesinde ve ölçülen günü sıfır olan dönemde çizilmez. |
| Haftanın günleri: en yüksek gün | En yüksek yazma oranlı günün başında nokta işareti durur. Eşitlikte olay sayısı yüksek olan, yine eşitse haftanın ilk günü seçilir. |
| Sayı kartları | Sekmenin hemen altında 3 kart yan yana: Yazılan gün (ölçülen gün üzerinden: "22/30"), Olay, Tamamlanan görev. Her kartın altında fark yazar. |
| Fark | Uygulama farkı yazıyla verir. Üç sayı kartının farkı kartların altında tek satırdır, farklar kalındır: "Önceki aya göre +3 gün, +69 olay, −1 görev"; değişmeyen sayı "±0" yazar. Görevler kartının farkı başlık satırındadır: "önceki aya göre +4". Ok yoktur. |
| Süren dönem farkı | Süren dönemde uygulama önceki dönemi aynı tarihe kadar sayar. Etiket bunu söyler: "geçen yılın aynı tarihine göre +12". |
| En çok görüşülen ve En çok gidilen | İki kart: ilk 5 kişi ve ilk 5 konum satırı. Satırda baş harf rozeti, ad ve geçiş sayısı durur. Satır varlığın kendi ekranını açar. Sıra geçiş sayısına göre azalandır. Eşitlikte ad, sonra yol sırası geçerlidir. |
| İlk kez işareti | Dönemde ilk kez geçen adın satırında yıldız işareti durur. Bölümün altındaki "İlk kez:" satırı bu adları sayar. İlk 5'in dışındaki adlar da satırdadır. Satır en çok 10 ad gösterir, kalanı sayıyla söyler: "ve 3 kişi daha". |
| Görevler | Kartta. "N görev oluşturuldu" ve fark. Altında açık görev eğrisi, ardından tek yığılı çubuk gelir: tamamlanan, devreden, tarihsiz açık. Her parçanın sayısı açıklamada yazar. |
| Görevler: açık görev eğrisi | Üç sekmede de durur: ritim birimlerinin ölçülen son günündeki açık envanter. Önceki dönemin bütün birimleri kesikli çizgidir; başlamamış birim çizilmez. Başlangıç, dönemden önceki günün sonudur. |
| Görevler: eğri metinleri | Son noktada sayı, altında "— açık görev ┄ Önceki ay/hafta/yıl" ve "Dönem sonunda 23 açık · dönem başında 14" satırları durur. VoiceOver tek öğede "Açık görevler: başta 14, sonda 23; en çok 3. hafta 24" okur. Eşit en yüksek değerde ilk birim okunur. |
| Sıfır bölüm | Sayısı sıfır olan bölümü uygulama çizmez. |
| Boş dönem | "Bu dönemde kayıt yok." yazar. Açık görev varsa altında tek satır durur: "Açık görevler: 6 devreden, 4 tarihsiz". En altta "Önceki döneme git" düğmesi durur. Uygulama öteki bölümleri çizmez. |
| Platform farkı: Mac | Sayı kartları üstte tam genişlikte, altında iki sütun durur. Sol sütun: ritim, yılda yazılan günler, ay ve yılda haftanın günleri. Sağ sütun: görevler, en çok görüşülen, en çok gidilen. |
| VoiceOver | Ritim şeridinin her sütunu birim adını ve değeri okur: olay sayısı, önceki dönem, yazıldı işareti. Yazılan günler haritası ay başına bir öğe okur: "Mart: 22 gün yazıldı". Haftanın günleri satır başına bir öğe okur: "Cumartesi: 4 günün 4'ü yazıldı". |
| VoiceOver: sayılar | Yığılı çubuğun sayıları açıklamada yazar. Kişi ve konum satırı sayıyı birimiyle okur: "Deniz Arıkan, 7 geçiş". |
| Yükleme | Dönem değişince ekran eski içeriği yeni yanıt gelene kadar gösterir. Gösterilecek içerik yoksa yükleme göstergesi çıkar. |
| Gün dönümü | Ekran açıkken gün değişirse uygulama özeti yeni günle yeniden yükler. |

Sayıların hesap tanımı ve süren dönemin karşılaştırma kuralı [Mimari](architecture.md#özetler) belgesindedir. Özetler hedef ilerlemesi göstermez. Hedef ilerlemesi, zincir ve skor Hedefler sekmesindedir.

### Haftalık inceleme

**Haftalık inceleme akışının 3 adımı.**

```mermaid
flowchart LR
    A[1 Hafta: mini ritim, fark, 3 soru kartı] --> B[2 Açık görevler ve hedefler]
    B --> C[3 Önizleme]
    C -->|Kaydet| G[Günün günlük yazısının sonu]
    A -.->|Vazgeç| H[Dosyaya dokunmaz]
```

Akış bir taslaktır. Tek yazma eylemi son adımdaki "Kaydet" düğmesidir. "Vazgeç" hiçbir dosyaya dokunmaz ve gün dosyası oluşturmaz.

**Akışın genel kuralları.**

| Konu | Davranış |
|---|---|
| Giriş | Günlük'teki "Haftalık inceleme" çipi sheet açar. Mac'te Günlük sütunundaki çip aynı sheet'i açar. |
| İsteğe bağlılık | Uygulama hatırlatmaz. Hiçbir adım ve hiçbir soru zorunlu değildir. Suçlayıcı söz yoktur. |
| Çubuk | Çubukta yalnız "Vazgeç" vardır. Bir soru kartı doluysa "Vazgeç" önce sorar. |
| Adım sayacı | Manşetin altında adım yazar: "Adım 1/3". |
| Gezinme | "Geri" ve "İleri" adımlar arasında gezer. Adım çıktıya bir şey katmıyorsa düğmenin adı "Atla" olur: anahtar kapalı ya da gösterecek bir şey yok. |
| Düğme yeri | iPhone'da düğmeler ekranın sonundadır. Mac'te sheet sabit boyuttadır. Düğmeler alt çubuğun hemen üstünde sabit durur. Uzun önizlemede "Kaydet" kaydırmadan görünür. |
| Hafta | İncelenen hafta cihaz takviminin hafta başına göre 7 gündür: pazartesi ya da pazar. Özetler'in sabit pazartesi haftasından ayrıdır. |
| Hafta seçimi | İlk adımdaki "Bu hafta \| Geçen hafta" sekmesi haftayı seçer. |
| Çıktının günü | Seçili hafta ne olursa olsun çıktı incelemenin yapıldığı günün günlük yazısının sonuna gider. Sheet açıkken gece yarısı geçerse açılış günü geçerlidir. |

**Her adımın içeriği.**

| Adım | İçerik |
|---|---|
| 1 Hafta: ritim | Kartta kısa ritim şeridi: incelenen haftanın 7 günü, cihaz takviminin hafta başından. Her günün arkasında önceki haftanın aynı sıradaki günü soluk çubuktur; gün altında yazıldı işareti durur. Bugünden sonraki günde günün çubuğu ve işareti yoktur; önceki haftanın soluk çubuğu durur. |
| 1 Hafta: fark | Şeridin altında olay farkı yazar: "Önceki haftaya göre +4 olay". Süren haftada uygulama önceki haftayı aynı güne kadar sayar: "Geçen haftanın aynı gününe göre +4 olay". Bugünden sonraki tarihli dosyanın olayları sayılmaz; "Geçen hafta" sekmesinde karşılaştırma ondan önceki haftayladır. |
| 1 Hafta: sayılar | Olay sayısı, tamamlanan görev ve yazılan gün. Tanımlar Özetler'deki tanımlardır. Sıfır olan sayı ve cümlesi görünmez. Üçü de sıfırsa "Bu dönemde kayıt yok." yazar ve şerit yoktur. Şerit ve fark çıktıya girmez; sayı cümleleri girer. |
| 1 Hafta: soru kartları | Sayıların altında 3 kart, her biri tek satırlık alan: "Ne iyi gitti?", "Ne aksadı?", "Gelecek hafta tek odak". Kartlar isteğe bağlıdır. Boş kart çıktıya girmez. |
| 2 Açık görevler | Haftadan kalan açık görevlerin sayısı ve ilk 3 görev: bitişi haftanın son günü ya da öncesi olanlar ve o hafta yazılan tarihsizler. Çıktı cümlesi kapsamı söyler: "İncelenen haftadan 11 görev açık kaldı". Sayı Görevler künyesindeki toplamdan küçük olabilir; künye ileri tarihli ve eski tarihsiz görevleri de sayar. |
| 2 Hedefler özeti | Günlük hedefte haftanın inceleme gününe kadarki günlerinden kaçında hedefe ulaşıldığı ("2/6 gün"). Haftalık hedefte incelenen haftanın günlerindeki miktar ("25/100 sayfa"; birimsiz hedefte "0/3"). Yıllık hedef yoktur. |
| 2 Adımın sınırı | Pazar takviminde de adım incelenen pazar–cumartesi günlerini sayar. Adım yalnız gösterir; taşıma ve tamamlama "Günü kapat" akışındadır. |
| 3 Önizleme | Dosyaya gidecek satırlar, baştaki `· ` işaretleriyle aynen. Seçim yoksa ve soru kartları boşsa "Yazılacak bir şey seçilmedi." yazar ve "Kaydet" kapalıdır. |

**Çıktı ve yazma kuralları.**

| Konu | Davranış |
|---|---|
| Anahtar | Adım 1'in sayıları ve adım 2 birer "Çıktıya ekle" anahtarı taşır. Varsayılan açıktır. Kapalı bölümün cümleleri çıktıya girmez. |
| Biçim | Kullanıcının dilinde bir `### Haftalık inceleme` alt başlığı ve düz satırlar. Biçim [Kasa biçimi](vault-format.md) belgesindedir. |
| Sıra | Sayı cümleleri, açık görev ve hedef cümleleri, sonra dolu soru kartları. Sayı cümlelerinin başında haftanın tarih aralığı durur. |
| Soru kartı satırı | Her dolu kart serbest not satırıdır: soru ve cevap tek satırda, "Ne iyi gitti: …". Çok satırlı cevap aynı temizlikten geçer. |
| Not içeriği | Cevapta görev, saatli olay ya da başlık gibi görünen satır yazı olarak kalır. Çıktı görev ya da olay üretmez. |
| İkinci yazma | İkinci yazma ikinci blok ekler. |
| Yazma sırasında | Düğmeler kapalıdır ve sheet kapanmaz. Bir geçiş bir kez yazar. |
| Başarı | Sheet kapanır. Günlük'te kapatma düğmeli bir bilgi bandı durur: "Haftalık inceleme günlüğe yazıldı." |
| Hata: dosyaya dokunmaz | Günün dosyasında günlük bölümü kapanmamış kod bloğunun içindeyse ya da uygulama dosyayı metin olarak okuyamıyorsa uygulama dosyaya dokunmaz. Sheet açık kalır ve nedeni söyler. |
| Hata: salt okunur kasa | Önizleme bunu baştan söyler. Düğme kapalıdır. |
| Hata: dışarıdan değişiklik | Dosya dışarıdan değiştiyse kullanıcı yeniden dener. |
| İndeks hatası | Metin dosyadaysa ve yalnız indeks güncellemesi hata verdiyse inceleme tamamdır. Sheet kapanır, bant uyarı olarak söyler. Uygulama yazmayı yinelemez. |
| Bu hafta yapıldı | Yalnız cihaz tercihidir: incelenen haftanın ilk günü. Kasaya işaret gitmez. Çipin altında yazar. |

### Görevler

**Kullanıcı Görevler ekranında görünümü iki katmanda seçer.**

```mermaid
flowchart TD
    Sekme[Sekme: Liste, Kanban, Zaman çizelgesi] --> Liste[Liste]
    Sekme --> Kanban[Kanban]
    Sekme --> Cizelge[Zaman çizelgesi]
    Liste --> Bolum[Bölüm menüsü: Yaklaşan, Tarihsiz, Tamamlanan, Projeler]
    Kanban --> Grupla[Grupla menüsü: durum, proje, kişi]
    Cizelge --> Olcek[Ölçek sekmesi: Gün, Hafta, Çeyrek]
```

Manşetin altında görünüm sekmesi durur. Sekmenin altında görünüme göre değişen tek seçici durur: Liste'de ve Kanban'da menü, Zaman çizelgesi'nde ölçek sekmesi. iPhone son görünümü ve her görünümün son seçimini hatırlar.

**Görevler ekranında nerede ne var.**

| Öğe | Yer | Davranış |
|---|---|---|
| Manşet ve künye | Listenin içinde | Manşet "Görevler"; altında künye: Liste ve Kanban'da "**6** açık · 2 devreden". Gezinme çubuğunda büyük başlık yoktur. Proje ve görev ayrıntısı ekranları aynı kalıbı kullanır. |
| Künye: Zaman çizelgesi | Manşetin altı | Gün'de "20 Eylül 2026 Pazar · 4 görev", Hafta'da hafta aralığı, Çeyrek'te ekrandaki aylar ("Eylül – Aralık 2026"). |
| Platform farkı: kenar çubuğundan açılan Zaman çizelgesi | Mac ve bölünmüş kabuk | Manşette "Zaman çizelgesi" yazar ve sekme taşımaz. Çeyrek künyesi "**8** tarihli görev · 6 proje" olur. |
| Filtre ve arama | Manşet satırı | Simge. Filtreler: kişi, konum, proje. |
| Sekme | Künyenin altı | Liste \| Kanban \| Zaman çizelgesi: altı çizili sekme. Dar sütunda (iPad liste sütunu) sözcükler tek satıra sığmazsa üçüncü sekme "Çizelge" olur. |
| Haftalık özet kartı | Liste'de sekmenin altı | Küçük "Bu hafta" etiketi, altında büyük "3/8 görev" ve ilerleme çubuğu. Pay ve paydanın hesabı [Mimari](architecture.md#görevler) belgesindedir. |
| Proje kartları | Liste'de özet kartının altı | Yatay kayan kartlar: durum çipi (Başlamadı, Sürüyor, Bitti; görev sayılarından), proje noktası ve ad, "1/3 görev" (biten/toplam) ve ilerleme çubuğu. Karta dokunma proje ekranını açar. Ad tek satırdır. |
| Seçici | Liste'de proje kartlarının altı, öteki görünümlerde sekmenin altı | Liste'de "Bölüm" menüsü, Kanban'da "Grupla" menüsü, Zaman çizelgesi'nde Gün \| Hafta \| Çeyrek sekmesi. Bölümler (Devreden, Bugün, Yaklaşan…) kart içindedir. |
| Geniş yüzey | Kanban ve Zaman çizelgesi | 680 pt sütun sınırına girmez. |
| Platform farkı: Mac kenar çubuğu | Mac | Kanban, Zaman çizelgesi ve proje girdileri gezinme düzenidir ve değişmez. |

**Liste bölümleri ve panolar.**

| Bölüm | İçerik |
|---|---|
| Yaklaşan | Tarihli görevler, güne göre gruplu ajanda listesi. Grup başlığı bölüm başlığı ve sayaçtır. "Devreden" grubu vardır. |
| Tarihsiz | Bitiş tarihi olmayan açık görevler. Alt satır proje ve oluşturma günüdür: "Projesiz · 19 Eyl". |
| Tamamlanan | Son tamamlananlar. Satır soluktur. Üstünde çizgi yoktur. Alt satır proje ve tamamlanma günüdür. |
| Projeler | Etiketlerden türeyen proje listesi kartta. Satır proje renkli nokta, ad ve açık görev sayısıdır. |
| Proje ekranı | Manşet proje adı; künye "3 açık · 5 bitti". Altında ilerleme kartı: tamamlanan/toplam ve çubuk. Satırlar Görevler ile aynı görev satırı bileşenidir. |
| Proje ekranı: açık görevler | "Açık görevler" başlığı ve sayısı; altında küçük etiketli gruplar: Devreden, Bu hafta, Sonra, Tarihsiz. Devreden, bitişi bugünden önce olandır; Bu hafta, bitişi bugünden hafta sonuna kadar olandır. Boş grup çizilmez. |
| Proje ekranı: son bölümler | Ardından "Tamamlanan" bölümü gelir. En altta ilgili günler durur: projenin görevlerinin yazıldığı günler, yeniden eskiye; satır o günü açar. |

**Kanban.**

| Konu | Davranış |
|---|---|
| Sütunlar | Durum, proje ya da kişi sütunları. Sütun başlığı sayaçlı bölüm başlığıdır. Kişisiz ve projesiz sütunlar vardır. |
| Kart | Sol kenarda proje rengi çubuk, proje çipi ve tarih. Öncelik kutunun içindedir. Çizim `design.md` "Ekran başına görünüm" tablosundadır. |
| İptal ve tamamlanan | İptal edilenler seçenekle görünür. Tamamlanan görevler son 30 takvim günüyle sınırlıdır: bugün dahil. Tarihsiz ve gelecek tarihli tamamlanmalar dışarıdadır. |
| Filtre | Kişi, konum ve proje filtreleri ortaktır. |
| Çok kişili görev | Birden çok çözülen kişiye bağlı görev her kişi sütununda görünür. |
| Kart sırası | Bitiş tarihi (tarihsiz en son), öncelik, metin, eşitlikte kimlik. Dosya sırası değişmez. |
| Bilinmeyen durum | Bilinmeyen açık durumlar Yapılacak sütununda kalır. |
| Telefon | Yatay kaydırmalı sütunlar; sütun panonun %72'sidir, sonraki sütun yanında görünür. Başlık durum simgesi, ad ve sayaçtır ("○ Yapılacak 4"). Kart menüsünden taşıma ve ayrıntı sheet'i. |
| Telefon: devreden kart | Kartın tarihi kısa uyarı etiketidir: "↪ 14 Eyl'den". |
| Yazma | Durum ve proje taşıması var olan dosya yazıcılarını kullanır. Kişi sütunları bağlantı metnini değiştirmez ve taşıma kabul etmez. |
| Tarih | Tarih kart menüsündeki seçiciden değişir. |

**Platform farkı: Mac'te Kanban.**

| Konu | Davranış |
|---|---|
| Yer | Kanban liste sütununu kullanmaz; kenar çubuğunun yanında tam genişlikte durur. |
| Sürükle bırak | Durumu ve projeyi değiştirir. Tarih kart menüsünden değişir. |
| Ayrıntı | Seçili kart sağ ayrıntı panelindedir. |

**Platform farkı: bölünmüş kabukta Kanban.**

| Konu | Davranış |
|---|---|
| Pano | Mac panosu; iPhone Duo iç ekranı da bu panoyu kullanır. Sekme kabuğunda (Split View, Slide Over) telefon panosu durur. |
| Sütunlar | Sütunlar genişliği paylaşır; sütun en az 240 pt'dir. Sütunlar sığmazsa pano serbest kayar ve sayfa sayfa durmaz. "Grupla" menüsü etiketi kadar geniştir. |
| Ayrıntı paneli | 340 pt panel, yanında en az iki 240 pt sütun sığarsa açılır. Hesap: aralarındaki 16 pt boşluk ve iki yandaki 12 pt iç boşlukla alan en az 860 pt. Panel açılınca manşet yerinde kalır; 13" yatay ekranda üç durum sütunu ve panel yan yana tam görünür. |
| Dar alan | Daha dar alanda ayrıntı sheet'te açılır. Panel açıkken alan daralırsa seçili görev sheet'e geçer. |
| Sürükleme | Uzun basılan kart kalkar ve başka sütuna sürüklenir. Parmağın altındaki sütun vurgulanır; vurgu çizgisi kartın kart sırasına göre ineceği yeri gösterir. Sürükleme Mac ile aynı satırı yazar; kart menüsündeki "Taşı" kalır. |

**Zaman çizelgesi.**

| Konu | Davranış |
|---|---|
| İçerik | Ortak kişi, konum ve proje filtreleriyle tarihli görevler. Tarihsizler ayrı listededir. Bu liste yalnız açık tarihsiz görevleri sayar; sayı Liste'nin "Tarihsiz" bölümüyle aynıdır. |
| Ölçek | Altı çizili sekme: Gün \| Hafta \| Çeyrek. Bütün platformlarda aynıdır. |
| Gün ölçeği | Dikey saat ekseni: varsayılan 09:00–18:00; o günün en erken ve en geç saatli kaydı aralığı genişletir. Saatli görevler ve olaylar zaman kartlarındadır; "şimdi" çizgisi ve saat rozeti durur. Saatsiz görevler eksenin altında ayrı listededir. |
| Gün ölçeği: devreden | Devreden görevin kartı "Devreden" etiketi taşır. |
| Hafta ölçeği | 7 gün sütunu. Her sütunda o günün olayları ve görevleri zaman kartındadır; çubuk yoktur. Boş sütunda "Görev veya olay yok." yazar. |
| Hafta ölçeği: çok günlük görev | Haftadaki her gününde durur: ilk günde tam kart, sonraki günlerde devam rozeti. Sürükleme yoktur. |
| Çeyrek ölçeği | Kartlı Gantt: yuvarlak uçlu çubuklar, tek günlük görev yuvarlak rozet, "Bugün" çizgisi. |
| Mac gruplama | Yalnız Çeyrek'te: proje (varsayılan), kişi ya da gruplamasız satırlar. Gün ve Hafta'da "Grupla" menüsü yoktur. Gruplar açılıp kapanır. Çok kişili görev kişi gruplarında tekrar eder. |
| Biçim | Başlangıç ve bitiş varsa yuvarlak uçlu çubuk. Yalnız bitiş varsa tek günlük yuvarlak rozet. Yalnız başlangıç varsa bugüne kadar açık uçlu çubuk. Gelecekteki başlangıç tek noktadan başlar. |
| Eksen | Tabular saat ve tarih sütunu; tarihler tek satırdadır. Kaydırmanın kestiği tarih çizilmez. "Bugün" çizgisinin üstünde, tarih satırının altında "Bugün" kapsülü durur. |
| Durum | İptaller gizlidir. Çubuk ve eksen biçimi `design.md` "Zaman kartı" bölümündedir. |
| Ters aralık | Başka bir uygulamanın yazdığı ters aralık kaynakta kalır ve uyarıyla görünür. Yeni değişiklikler ters aralık üretmez. |
| Aralık | Varsayılan: bugün -4 hafta / +12 hafta. Eksen ±365 gündür. Bugün düğmesi vardır. |
| Telefon | "Ölçek", ölçek sekmesi ve "Bugün" tek satırdadır. Gün ölçeği dikey saat eksenidir; üstündeki hafta şeridinde her gün ayrı küçük kutudur. Tarih menüden değişir; sürükleme yoktur. |
| Telefon: Çeyrek | İlk ekranda kartlı Gantt: dar etiket sütunu (tek satır başlık), proje grupları ve sayaç kapsülü, kendi kayan gün ekseni. Tarihsizler Gantt'ın altında kartta, kutulu satırlarla listelenir. Boş dönemde "Görev yok." Gantt kartının içindedir. |

**Platform farkı: Mac'te Zaman çizelgesi.**

| Konu | Davranış |
|---|---|
| Sürükleme | Tam genişlikteki alanda tarih taşıma ve uç sürükleyerek uzatma ya da kısaltma. |
| Ayrıntı | Sağ ayrıntı paneli seçili görevi gösterir: alanlar, "Bitti", "Yarına taşı" ve "Haftaya taşı". |
| Yapışma | Sürükleme gün ızgarasına yapışır. Çubukta iki tarih alanı aynı farkla kayar. Uç yalnız kendi alanını değiştirir. |
| Doğrulama | Uygulama sürükleme başlangıcındaki görevi ve kasayı doğrular. |
| İki tarih | Var olan yazıcı iki tarihi iki kez yazar. İkinci yazma ilkinden dönen görev hedefini kullanır. |
| Yazma sırasında | Çubuk geçici konumda durur. Hata ya da başarıdan sonra uygulama dosyayı yeniden okur. Kısmi yazma bildirimi otomatik tekrar göndermez. |

**Platform farkı: bölünmüş kabukta Zaman çizelgesi.**

| Konu | Davranış |
|---|---|
| Çizelge | Mac çizelgesi: etiket sütunu, kayan gün ekseni, manşet satırında "Grupla" menüsü. iPhone Duo iç ekranı da bu çizelgeyi kullanır. Sekme kabuğunda telefon listesi durur. |
| Dönem kapsülü | Manşet simgelerinin solunda durur: "‹ Eylül – Ekim 2026 ›"; oklar çizelgeyi bir ay kaydırır. Tarihsizler kartta listelenir. |
| Uç sürükleme | Parmak çubuğun ucunu sürükler ve tarihi Mac ile aynı satıra yazar. Ucun dokunma alanı çizilen tutamaktan geniştir. Kısa çubukta iki ucun alanı çubuğun ortasında ayrılır. |
| Gövde | Çubuğun gövdesine dokunmak ayrıntıyı açar. Gövdeden başlayan kaydırma çizelgeyi kaydırır; gövde sürüklenmez. Tek tarihli rozetin tarihi menüden değişir. |
| Ayrıntı paneli | Ayrıntı 340 pt paneldedir; panel açılınca manşet yerinde kalır. Alan 800 pt'den darsa ayrıntı sheet'te açılır. |

**Görev satırı ve sheet'ler.**

| Konu | Davranış |
|---|---|
| Sıra | Aynı gündeki görevler yüksek, orta, normal, düşük öncelik sırasındadır. Eşitlikte dosya ve satır sırası geçerlidir. |
| Satır | Öncelik kutunun içindedir. Tekrar rozeti vardır. Başlık en çok iki satırdır, sığmazsa kesilir; projesiz görev "Projesiz" yazar. |
| Satır: devreden | Alt satır devri söyler: "→ mobil · 14 Eyl'den devretti". Satır tek satır kalır ve tarihi kesilir; tekrar rozeti varsa rozet alt satıra iner. |
| Satır: sığmayan alt satır | Alt satırın parçaları yan yana sığmazsa sığmayan parça bütün olarak alt satıra iner; sözcük bölünmez. |
| Dokunma (Liste) | Telefonda kart içindeki satırın boş alanına dokunma bağlantısız görevi tamamlar. Bağlantıya dokunma bağlantıyı açar. Bölünmüş kabukta ve Mac'te satıra dokunma satırı seçer; yalnız kutu tamamlar. |
| Ayrıntı (telefon) | Satırın sağındaki "›" görev ayrıntısını açar; 44 pt alanı tamamlamaz. Bağlam menüsündeki "Ayrıntıları göster" de açar. VoiceOver aynı adlı eylemi sunar. |
| Düzenleme menüsü | Başta "Bitti" durur; kapalı görevde yeniden açma izinliyse "Görevi yeniden aç" durur. Ardından Bugüne, Yarına, Haftaya, Tekrar ve Öncelik gelir. Taşıma kuralları Bugün'deki görev satırıyla aynıdır: bitişin zaten olduğu gün yoktur, kapalı görevde taşıma yoktur. |
| Platform farkı: Mac bağlam menüsü | Metin, tarih, bugüne, yarına ya da haftaya taşıma, tekrar, öncelik ve silme. Silme onay diyaloğuna gider. |
| Tekrar sheet'i | Ortak sheet kalıbı, "Vazgeç / Kaydet". |
| Tarih sheet'i | Ortak sheet kalıbı, "Kapat". |
| Görev ayrıntısı | Sheet'te çubukta yalnız "Kapat" durur; başlık görevin kendi metnidir, arama simgesi aynı satırdadır. Panelde ve Mac'te "Görev" manşeti metnin üstündedir. |
| Görev ayrıntısı: içerik | Görev metni ve altında etiket-değer kartı: proje çipi, bitiş tarihi (devredende "30 Eyl'den"), tekrar, kişi ve konum. Öncelik sözcük seçimidir: Düşük · Normal · ! Orta · !! Yüksek. Altında not durur. |
| Görev ayrıntısı: eylemler | Altta "Yarına taşı" ve "Haftaya taşı" ikincil düğme, "Bitti" birincil düğme. Kapalı görevde taşıma ve "Bitti" yoktur. |

#### Tarihsiz görevler

**Tablo bitiş tarihi olmayan görevin göründüğü yerleri gösterir.**

| Yer | Tarihsiz görev |
|---|---|
| Oluşturulduğu günün ekranı | Görünür. Gün ekranı, o günün `diary/` dosyasında yazılı tarihsiz görevleri listeler. |
| Sonraki günlerin ekranı | Görünmez. |
| Görevler ekranı, "Tarihsiz" listesi | Görev açık kaldıkça, oluşturulduğu günden başlayarak görünür. |
| `notes/` altındaki tarihsiz görev | Hiçbir gün ekranında görünmez. "Tarihsiz" listesinde görünür. |

### Kişiler ve Konumlar

**Kişiler ve Konumlar ekranında nerede ne var.**

| Öğe | Yer | Davranış |
|---|---|---|
| Manşet | Listenin içinde | Manşet. Gezinme çubuğunda büyük başlık yoktur. Sekme adı ve Mac kenar çubuğu değişmez. |
| Sıralama ve arama | Manşet satırı | Simge. Sıra ada göre ya da son geçtiği tarihe göredir. |
| Tür seçici | Manşetin altı | Yalnız Kişiler ve Konumlar varken sekmedir. Kasada özel tip varsa seçenek sayısı 4'e ulaşınca "Tür" menüsü olur. Özel tipler de seçicide durur. |
| Süzgeç alanı | Tür seçicinin hemen altı, Graph ve Harita kartlarının üstü | Ara ekranındaki alanla aynı bileşen; yer tutucu "Süz". Alan Bir süredir görüşmediklerin bölümünü de süzer. |
| Graph ve Harita | Süzgeç alanının altı | Yan yana iki kart: simge kutusu, ad ve kısa sayı ("6 kişi · 4 konum", "4 konum"). Kart aynı gezinme yığınında ekranı açar; yeni sekme yoktur. |
| Liste satırı | Her varlık ayrı kart; üstte tipin çoğul adı ve sayaç ("Kişiler 6") | İki harfli rozet ("BT"), ad, altında alt satır, sağda 12 aylık mini geçiş çubuğu. Satırda ok yoktur. Hiç geçmemiş varlıkta son görüşme metni ve çubuk yoktur. |
| Liste satırı: alt satır | Adın altı | "Son görüşme 3 gün önce · 14 bağ"; konumda "Son ziyaret"; ayırt edici başta. Bağ sayısı açık bağların sayısıdır. Sığmazsa iki parçanın arasından ikinci satıra iner; uygulama metni kesmez. |
| Liste satırı: mini geçiş çubuğu | Satırın sağı | Ay başına ince çubuk, boş ay kısa çizgi, içinde bulunulan ay çerçeve. |
| Platform farkı: sütun satırı | iPad ve Mac sütunu | Alt satır kısadır ("son 3 gün önce"). Sağda çubuk yerine son 12 aydaki gün sayısı durur ("41 gün"). |
| Yeni kişi, Yeni konum ve Yeni <tip> | Graph ve Harita kartlarının altında tek eylem satırı: solda "+ Yeni kişi", sağda "…" menüsü | Kişiler türünde "Yeni kişi", Konumlar türünde "Yeni konum", özel tipte "Yeni <tipin tekil adı>" satırı; örnek "Yeni kitap". Satır ad ve gerektiğinde ayırt edici isteyen küçük sheet açar. Vazgeç dosya yazmaz. |
| Yeni varlık: Oluştur | Eylem satırının sheet'i | Oluştur varlığı tipin klasörüne, varsa tipin şablonuyla kaydeder ve varlık ekranını açar. Mac'te yeni varlık listede seçili olur. |
| Platform farkı: eylem satırı | Mac ve bölünmüş kabuk | Aynı satır liste sütununda, süzgeç alanının altında durur. |
| Rehberden aktar | Eylem satırının "…" menüsü | Yalnız iOS'ta (iPhone ve iPad), Kişiler türü seçiliyken. |
| Yeni tip… | Eylem satırının "…" menüsü; her türde durur | Varlık tipi galerisini açar ([Özel varlık tipleri](#özel-varlık-tipleri)). Kaydedilen tip tür seçicide seçili olur. Tip tanımı dosyası okunamıyorsa satır devre dışıdır. |
| Bir süredir görüşmediklerin | Kişi listesinin üstü | Katlanan bölüm. Ayrıntı [Kişi ve konum içgörüleri](#kişi-ve-konum-içgörüleri) bölümündedir. |
| Ayırt edici | Satırda adın altı | Aynı adlı varlıklarda görünür. |
| Uzun basma | Kişi, konum ve özel varlık satırı | Düzenle, Bağlantıyı kopyala (`[[Ad]]`), Sil. İkincil tık aynı menüyü açar. Sil onay ister; günlük kayıtlarındaki geçişler kalır. |

**Rehberden aktar.**

| Konu | Davranış |
|---|---|
| Giriş | "…" menüsündeki "Rehberden aktar" rehber seçicisini açar. Mac'te giriş yoktur. |
| Simge yok | Uygulama manşet satırına simge eklemez. Sırala ve ara ile üçüncü simge uzun ekran adını keser. |
| İzin | Uygulama sistemin süreç dışı seçicisini kullanır. Rehber izni istemez. |
| Yön | Tek yönlü ve bir kerelik. Eşitleme yoktur. Uygulama rehber kimliğini tutmaz. |
| Okunan alanlar | Yalnız kişinin sistemce biçimlenen tam adı ve varsa lakabı. Lakap takma ad olur. Uygulama telefon, e-posta, adres, doğum günü, şirket, not ve fotoğraf okumaz. |
| Geçersiz kart | Şirket kartı ve adı olmayan kart geçersizdir. Yalnız lakabı olan kartta lakap ad olur. |
| Özet sheet'i | Sistem seçicisinden sonra Kenet'in özet sheet'i açılır. Üç kart, sayılarıyla: oluşacak kişiler (lakabıyla), kasada adı, takma adı ya da dosya adı zaten olanlar ve geçersiz adlar. Eylem sayfada birincil "İçe aktar" düğmesidir. Uygulama var olanları, türü ne olursa olsun, atlar. |
| Lakap çakışması | Lakap kasadaki ya da seçimdeki başka bir adla çakışırsa uygulama lakabı eklemez. Kişi yine oluşur. |
| İçe aktar | "İçe aktar" kişileri sırayla yazar. Var olan dosyanın üzerine yazmayan oluşturma yolunu kullanır. Biri hata verirse uygulama kalanları dener. |
| Sonuç | Aynı sheet "Aktarma sonucu" sayfasına geçer. Sayfa oluşan, atlanan ve hata veren kişileri adlarıyla listeler. Çubukta yalnız "Kapat" durur. |
| Vazgeç | Hiçbir dosya oluşmaz. |

#### Varlık ekranı

**Varlık ekranının okuma düzeni, yukarıdan aşağıya.**

| Sıra | Öğe | Davranış |
|---|---|---|
| 1 | Manşet ve künye | Manşet ekranın içindedir: ad. Künye tip, takma adlar ve son görülme tarihini yazar: "Kişi · takma ad Baran · son görülme 19 Eyl"; yıl yalnız başka yıldaysa yazar. Sağda "Düzenle" ve arama durur. |
| 1a | Çip satırı | Künyenin altında yıl dönümü çipi ve "Graph'ta göster" çipi durur. İki çip yan yana sığmazsa alt alta durur; yıl dönümü çipi tek satıra sığmazsa sarılır. |
| 1b | Yıl dönümü | Çip satırında. Kişide ve özel tipte, tarih alanı varsa sıradaki yıl dönümü tek çiptir: "doğum günü · 12 Nis · 31 yıl". Pencere yoktur; konumda bu çip yoktur. |
| 1c | Graph'ta göster | Çip satırında; kişide, konumda ve özel tipte. Graph o düğümü seçer ve ortaya alır. Özel tipte Graph o tipi süzgeçte açarak açılır. |
| 2 | Son görüşme ya da Son ziyaret kartı | Yalnız kişi ve konumda, manşetin hemen altında. Kartta 12 aylık geçiş çubuğu ve 90 günlük şerit durur. Ayrıntı [Kişi ve konum içgörüleri](#kişi-ve-konum-içgörüleri) bölümündedir. |
| 3 | Alanlar kartı | Tek kart, anahtar solda, değer sağda: ayırt edici, takma adlar, şablon alanları, öteki alanlar ve en altta gelen bağlantı sayısı. Ayrı "Diğer alanlar" başlığı yoktur. Uygulama frontmatter'ı okuyamıyorsa "Frontmatter okunamıyor." yazar. |
| 3a | Takma adlar satırı | Kişi, konum ve özel tipte, Alanlar kartında. Değer takma adları virgülle yazar; sağdaki "Ekle" bağlantısı takma ad sheet'ini açar. Uygulama `aliases` alanını yazamıyorsa satır çizilmez; alanın ham metni kartın altında kalır. |
| 3b | Şablon ve öteki alanlar | Şablon alanları anahtar-değer satırlarıdır. Tanınmayan ön bilgi anahtarları şablon alanlarının altında ham adıyla durur. |
| 3c | Bağ anahtarları | Yalnız çözülen, uygulamanın yazdığı biçimdeki wikilinklerden (`[[Ad]]`) oluşan şema dışı bağ anahtarları Alanlar'da ve serbest alan düzenleyicisinde tekrar görünmez. Görünen metin (`[[Ad\|metin]]`) ya da çapa (`[[Ad#başlık]]`) taşıyan, karışık metinli, çözülmeyen ya da sayfanın kendisine bağlanan değeri olan alan Alanlar’da kalır. Şemadaki `link` alanı da kalır. |
| 4 | Bağlar | Kişi, konum ve özel tipte; kart üstünde başlık ve "Bağ kur" düğmesi. Satır yalnız karşı varlığın adını yazar; yön ifadesi yoktur. Dokunma karşı varlığı açar; VoiceOver satırı aynı metinle okur. |
| 4a | Bağlar: etiket | Etiketli giden satır "eşi · Selin Korkmaz", etiketli gelen satır "Mert Aksu · iş arkadaşı" biçimindedir. Karşı varlık geri bağ kurduysa bir kez görünür: sayfa aynı varlığa etiketsiz ya da aynı etiketle gelen bağı ayrı satır yapmaz. |
| 4b | Bağı kaldır | Uzun basma ya da Mac ikincil tık yalnız giden bağda "Bağı kaldır" sunar. Özel tipin şema alanından gelen bağda kaldırma yoktur; o bağ Alanlar’da düzenlenir. Kaldırma hatası bölümde bilgi bandıdır. |
| 4c | Bağ kur sheet’i | Üstte isteğe bağlı etiket ve kasadaki etiket önerileri, altında aramalı liste: kendisi hariç kişi, konum ve özel tip. Çubukta solda Vazgeç, sağda Kaydet durur; Kaydet hedef seçilince etkindir. Çakışan alan ve ayrılmış ad hatası sheet’te kalır. |
| 5 | Açık görevler | Bu varlığa bağlı tamamlanmamış görevler; başlık "Açık görevler" ve sayı, satırlar ayraçlı tek kartta. |
| 5a | Yaklaşan etkinlikler | Yalnız kişide ve takvim okuma izni varken. Bugünden sonraki 365 günde kişiyle eşleşen etkinlikler, en çok 5. Her etkinlik Zaman akışı satırı gibi ayrı karttır ve etkinlik ayrıntısını açar. |
| 5a | Etkinlik eşleşmesi | Çok sözcüklü ad ya da takma ad başlıkta bitişik tam sözcüklerle ya da katılımcının tam adıyla eşleşir. Tek sözcüklü ad yalnız katılımcının tam adıyla eşleşir. Harf boyuna bakılmaz; Türkçe `İ`/`ı` kuralı geçerlidir. |
| 5a | Etkinlik başlığının sağı | Doğum günü etkinliği yoksa küçük "Doğum günü ekle" bağlantısı durur; eşleşen etkinlik yoksa bölüm yalnız bu düğmedir. Bağlantı yoksa sayı durur: "2 etkinlik". |
| 5b | Doğum günü ekle | Tarih soran küçük sheet. Kişi dosyasında [doğum günü alanı](vault-format.md#doğum-günü-alanı) varsa tarih hazır gelir ve düğme tarihi de yazar: "Doğum günü ekle · 12 Nis". Alan yoksa tarih elle seçilir. |
| 5b | Doğum günü ekle: başlangıç | Yıllı değerde etkinlik doğum tarihinden başlar. Yılsız değerde bu yılın o gününden başlar; `--02-29` son artık yıldan başlar. |
| 5b | Doğum günü ekle: düğme | Başlık satırına sığmazsa tarih düşer; iPhone düğmeyi tarihsiz gösterir. |
| 5b | Doğum günü ekle: Kaydet | Kaydet her yıl tekrarlayan tüm gün etkinliği yazar: "<Ad> doğum günü", varsayılan takvime. Kaydetmeden önce uygulama doğum gününü yeniden arar. Varsa yazmaz; sheet açık kalır ve "Bu kişinin doğum günü takvimde zaten var." yazar. |
| 5b | Doğum günü sayılan etkinlik | Başlığı, işaret ve ek sözcükler çıkınca kişinin tam adına eşit olandır; işaret "doğum günü" ya da "birthday". Doğum günleri takviminden gelmeyen etkinlik ayrıca yıllık ve tüm gün olmalıdır. Şubatın son günü kuralı da yıllık sayılır. |
| 6 | Bağlanmamış anmalar | Zaman akışının hemen üstünde. |
| 7 | Zaman akışı | Bu varlığın geçtiği olaylar ve günlük paragrafları, yeniden eskiye. Gün başlığı yoktur; bölüm başlığında gün sayacı durur ("2 gün"). Boşsa "Henüz günlük kaydı yok." yazar. |
| 7 | Zaman akışı: satır | Her kayıt ayrı kart satırıdır: simge kutusu (olayda takvim, günlük yazısında kalem), metin, altında "19 Eyl Cmt · 10:30" ya da "19 Eyl Cmt · günlük yazısı", ok. Her satır ait olduğu günü açar. Satırın bağlam menüsü ve VoiceOver eylemi "Günün grafiği"ni açar. |
| 8 | Serbest notlar | Okumada ham wikilink ve blok kimliği gizlidir. Boşsa "—" yazar. |

Konumda koordinat, Alanlar kartında bir satırdır. Okuma ekranında harita yoktur. Konumların haritası Harita ekranındadır.

**Düzenleme sheet'i.**

| Konu | Davranış |
|---|---|
| Giriş | "Düzenle" ayrı bir kip olarak sheet açar. Alan ve takma ad düzenleyicileri sheet'tedir. |
| Kalıp | Ortak sheet kalıbı, tek "Kapat". Her alan kendi "Kaydet" düğmesiyle yazar; "Kapat" yazmaz. |
| Kirli taslak | Kullanıcı Kaydet ile yazmadığı alanı "Alanı kaldır" ile silerse taslak kirli değildir. Kaydı bekleyen alan metni varken sheet kapanmaz. `DiaryView` ile aynı `UnsavedDraftDecision` kalıbı "At" / "Vazgeç" sorar. |
| Ad değiştirme | Düzenleme sheet'i ad değiştirmeyi ikinci sheet olarak açar. |
| Varlığı sil | Sheet'in en altında kırmızı düğme. Kişi, konum ve özel tipte onay ister: "<Ad> silinsin mi? Günlük kayıtlarındaki geçişler kalır." Yalnız varlık dosyasını siler. |
| Varlığı sil: sonuç | Başarılı silme önce sheet'i, sonra varlık ekranını kapatır. Mac'te ayrıntı sütunu "Bir varlık seç" durumuna döner. Hata sheet'te kalır. |
| Görüşme ritmi | Yalnız kişide. Menü: Yok, 7, 14, 30, 60, 90 gün ve özel sayı. Özel sayı pozitif tam sayıdır. Boş, 0, harf ve taşan sayı "geçerli bir değer gir" uyarısı alır. |
| Ritim yazma | Ritim kendi "Kaydet" düğmesiyle yazar. Seçim tek başına yazmaz. Kaydı bekleyen seçimi "Kapat" sorar. |
| Yok seçimi | Yok `cadence_days` alanını siler. Dosyadaki değer zaten geçerli bir ritim değilse Yok hiçbir şey yazmaz. |
| Ritim anahtarları | 3 ritim anahtarı kişide serbest alan listesinde ham görünmez. Konumda ve özel tiplerde menü yoktur. Bu anahtarlar orada sıradan alandır. |
| Koordinat bölümü | Yalnız konumda. Enlem ve boylam alanları, "Şu anki konumumu kullan", Kaydet ve Koordinatı kaldır. Alanların etiketi doluyken de görünür. |
| Şu anki konum | Alanları o anki ölçümle doldurur. Yalnız var olan izinle çalışır. İzin istemez. |
| Koordinat yazma | Dosyaya yalnız Kaydet yazar. Değişiklik yoksa yazmaz. Kullanıcının dokunmadığı alanda dosyadaki sayı yazımı aynı kalır. |
| Ölçüm yok | Ölçüm gelmezse ya da izin yoksa bunu söyler. Elle giriş açık kalır. Kullanıcı alana elle yazınca bekleyen ölçüm alanı doldurmaz. |
| Okunamayan değer | Okunamayan kayıtlı değer dosyadaki haliyle görünür. |

**Takma ad sheet'i.**

| Konu | Davranış |
|---|---|
| Giriş | Varlık ekranındaki "Takma adlar" satırının "Ekle" bağlantısı. Düzenleme sheet'indeki takma ad düzenleyicisi de kalır. |
| Kalıp | Ortak sheet kalıbı, tek "Kapat". Her ekleme ve kaldırma dosyaya o anda yazar. |
| Ekleme | Üstte odaklı tek alan ve "Ekle". Klavyenin onay tuşu da ekler. Başarılı eklemeden sonra alan boşalır ve odak kalır. |
| Kaldırma | Mevcut takma adlar alanın altında çiptir. Çipin çarpısı o takma adı kaldırır. |
| Reddedilen | Boş ya da yalnız boşluk olan metin, varlığın kendi adı ve var olan takma ad. Karşılaştırma [ad anahtarıyla](vault-format.md#adlar-ve-karşılaştırma) yapılır. Hata alanın altında bilgi bandıdır. |
| Reddedilen karakterler | Kural [Kasa biçimi](vault-format.md#takma-ad-karakterleri) belgesindedir. |
| Art arda işlem | Yazma sürerken istenen ekleme ya da kaldırma bekler ve sırayla yazar. Alan yalnız eklenen metni hâlâ taşıyorsa boşalır. |
| Kaldırılan öğe | Uygulama değeri bayt bayt karşılaştırır ve yalnız o çipin öğesini siler. Aynı adın NFC ve NFD yazımı iki ayrı çiptir. |
| Başka kayıtla eşleşme | Uygulama eklemeyi engellemez. Bilgi bandı öteki kaydı adıyla söyler. Tanıma o adı kullanıcı seçmeden bağlamaz. |
| Yazılan | Yalnız `aliases` alanı; uygulama dosyayı yazma anında yeniden okur. Geçmiş olay satırları değişmez. |

**Bağlanmamış anmalar.**

| Konu | Davranış |
|---|---|
| İçerik | Gün dosyalarındaki olay ve görev satırlarında adı geçen ama bağlı olmayan her geçiş ayrı satırdır. |
| Başlık | Sayaçlıdır. Bölüm boşsa ya da sorgu hata verirse uygulama bölümü çizmez. Bölüm yer tutmaz. |
| Satır | Tarih, olayın ya da görevin metni ve "Bağla". Metinde liste işareti, saat ve blok kimliği yoktur. Wikilink'ler etiketiyle görünür. |
| Vurgu | Bağlantıya dönüşecek yazım vurguludur. Açık anmada silinecek `@` vurguya dahildir. |
| Notlar | Belirsiz geçiş "Başka bir kayıtla da eşleşiyor" notunu taşır. Harfi farklı geçiş "Yazımı farklı" notunu taşır. Bağla ikisini de yalnız bu varlığa bağlar. |
| Dokunma | Satıra dokunma o günü açar. |
| Uzun liste | 5'ten fazla satırda ilk 5 satır ve "Tümünü göster (N)" görünür. Liste aynı ekranda genişler. Hepsini bağla yoktur. |
| Bağla | Bağla yalnız o geçişi dosyaya yazar. Açık anmada önündeki `@` de gider. Sonra uygulama listeyi yeniden sorgular. |
| Dışarıda değişmiş satır | Uygulama yazmaz. Başlığın altındaki kapatma düğmeli bilgi bandı bunu söyler ve uygulama listeyi yeniler. Liste boşalsa da başlık bant kapanana kadar kalır. |
| Hata | Yazılamayan bağlama ve "kaydedildi, indeks güncellenemedi" durumu aynı banttadır. İkincisinde uygulama yazmayı yinelemez. |
| Bekleme | Yazma bitip liste yeniden gelene kadar bütün Bağla düğmeleri kapalıdır. |
| VoiceOver | Her Bağla düğmesi tarihini ve satırını söyler. |
| Yükleme | Ekran açılışı sorguyu beklemez. Bölüm doluysa sonradan belirir. |

#### Bağlantı sheet'i ve Bağlantı bulunamadı ekranı

| Durum | Ekran |
|---|---|
| Bugün'deki olay ya da görev satırında bağlantıya dokunma | Sheet varlık ekranını açar. Mac'te de sheet'tir. |
| Bağlantı bir varlığa çözülmedi | Sheet "Bağlantı bulunamadı" ekranını açar: "Bu ad için bir sayfa oluştur." |
| Bağlantının hedefi bir dosya ama kişi ya da konum değil | Sheet "Bu bağlantı kişi veya konum değil" yazar. |
| Bağlantı bulunamadı: eylemler | Ad alanı ve tek kartta seçenek satırları: Kişi, Konum, "Not olarak oluştur" ve her özel tip. Satırın başında türün Graph düğüm biçimi durur; notta belge simgesi. |
| Bağlantı bulunamadı: not | "Not olarak oluştur" `notes/` altına bağlantının adıyla boş bir not yazar ve not ekranını açar. Aynı adda dosya varsa uygulama yazmaz ve nedenini söyler. |
| Bağlantı bulunamadı: aynı ad | Aynı adda varlık varsa ekran "Ayırt edici (ör. iş)" alanını ve "Oluştur" düğmesini gösterir. |
| Bağlantı bulunamadı: sonuç | Aynı sheet oluşan varlığın ya da notun ekranını gösterir. |

#### Özel varlık tipleri

| Konu | Davranış |
|---|---|
| Tür seçici | Kişi ve konuma ek olarak kasanın özel tiplerini gösterir. Sekme adı ve Mac kenar çubuğu değişmez. |
| Özel varlık ekranı | Tanımın text, date, number, boolean ve link alanlarına uygun düzenleyiciler. Bilinmeyen alanlar, görevler, günlük zaman akışı ve serbest notlar. |
| Yerleşik tipe özgü | Görüşme kartı yalnız kişi ve konumdadır. Graph'ta tip başına süzgeç satırı varsayılan kapalıdır. Günün grafiği özel tipleri her zaman gösterir. |
| Anma | `@` önerileri özel tipleri de içerir. Bilinmeyen adın oluşturma menüsünde tanımlı tipler durur. |
| Ayarlar → Varlık tipleri | Yerleşik tipler salt okunurdur. Kullanıcı özel tip oluşturur, düzenler ve siler. "Yeni varlık tipi" galeriyi açar. |
| Galeri | "Varlık tipi ekle" sheet'i; çubukta yalnız Vazgeç. 10 hazır tip: Kitap, Film, Kurum, Proje, Etkinlik, Seyahat, Tarif, Ürün, Evcil hayvan, Araç. En altta "Boş tip…" boş formu açar. |
| Galeri satırı | Satırda simge, ad ve alan anahtarları. Kimliği ya da klasörü kasada olan tip "Zaten var" yazar ve seçilmez. |
| Hazır tip seçimi | Tip formu hazır değerlerle dolu açılır; kullanıcı her değeri değiştirebilir. Formun Vazgeç düğmesi galeriye döner. Oluştur tanımı yazar, sonra şablon dosyasını yazar ve galeriyi kapatır. |
| Şablon dosyası | Yeni tipin şablon yolu kökteki `templates/` altındaysa ve dosya yoksa uygulama şablonu tipin alanlarından yazar: `type`, boş `name` ve boş alanlar. Var olan şablona dokunmaz. Hazır tipte yol, kullanıcı yolu elle değiştirmedikçe kimliği izler (`templates/<kimlik>.md`). |
| Şablon yazılamazsa | Yol `templates/` dışındaysa formda yolun altında uyarı durur. Şablon yazılmazsa tip yine kaydedilir ve form "Tip kaydedildi, şablon dosyası yazılamadı." der. Nedenler: yol `templates/` dışında, şablon iCloud'dan inmeyi bekliyor ya da yazma hatası. |
| Tip formu | Kimlik, tr ve en tekil ve çoğul ad, klasör, SF Symbol, alanlar ve isteğe bağlı şablon yolu. Tip kimliği düzenlemede sabittir. |
| Bozuk tanım dosyası | Bozuk `types.json` uyarı verir. Uygulama dosyanın üzerine yazmaz. Kullanıcı dosyayı dışarıda onarır. |
| Silme | Silme onayı yalnız tanımı kaldırır. Varlık dosyaları kalır. |

### Kişi ve konum içgörüleri

**Son görüşme ya da Son ziyaret kartının içeriği.**

| Konu | Davranış |
|---|---|
| Kapsam | Zaman akışıyla aynı kapsam: gün dosyalarındaki olaylar ve `Diary` paragraflarının çözülen bağlantıları. |
| Dışarıda kalan | Görev, frontmatter, serbest not ve gelecek tarihli geçişler görüşme değildir. |
| Uyarı metni | Kart, günlük kaydının görüşme kanıtı olmadığını nötr dille söyler. |
| Satırlar | Başlık satırının sağında son geçiş: "19 Eyl Cmt · 1 gün önce". Grafiklerin altında son günün varlığa bağlı metinleri, bağlantıları dokunma hedefiyle; "O gün" ile o gün geçen öteki kişi ve konumların çipleri; ilk geçiş tarihi. |
| Çıkarım yok | Kart aynı olayda karşılaşma çıkarımı yapmaz. |
| Geçişler bölümü | Kartın içinde, başlığın hemen altında yer alır; ayrı başlığı yoktur. 12 takvim ayı çubuğu (ay adları altta, sayı yok) ve altında 90 günlük şerit (iki satır, 45+45). Hiç geçmemiş varlıkta bu bölüm görünmez; konum ekranında aynıdır. |
| Geçişler: sayım | Son 12 aydaki gün sayısı çubuğun VoiceOver etiketindedir. Eşit aylarda en erken ay en yoğun sayılır. |
| Sıklık ve ortalama aralık | Şerit altında tek satırdır ve uyarı metniyle biter: "Son 90 günde 43 gün · ortalama aralık 2,1 gün. Günlükteki geçişlere dayanır." |
| Sıklık: hesap | Pencere ve ortalama aralık hesabı [Mimari](architecture.md#varlık-zaman-akışı-ve-son-görüşme) belgesindedir. 2 günden az geçiş varsa aralık parçası görünmez. |
| İlk geçiş | Bütün geçmişten gelir. |
| Ritim satırı | Kişide ritim varsa: "Ritim: 30 günde bir". |
| Erteleme satırı | Erteleme sürüyorsa kısa tarihle: "1 Kas tarihine kadar ertelendi". |
| Duraklatma | Duraklatılmışsa "Duraklatıldı" ve "Sürdür" eylemi. Sürdür `cadence_paused` alanını siler. |
| Yıl dönümü dışı | 3 ritim anahtarı yıl dönümü değildir. |

**Bir süredir görüşmediklerin bölümü.**

| Konu | Davranış |
|---|---|
| Yer | Kişiler listesinin üstünde katlanan bölüm. Mac'te ve telefonda vardır. |
| Eşik | Ritmi olan kişinin eşiği kendi `cadence_days` değeridir. Ritmi olmayan kişinin eşiği Ayarlar'daki genel eşiktir. Son geçişten bu yana gün sayısı eşiğe ulaştıysa kişi listededir. |
| Sıra | Eşiği en çok aşan baştadır: geçen gün eksi ritim ya da genel eşik. Eşitlikte yol sırası geçerlidir. Hiçbir kişide ritim yokken en eski kayıt baştadır. |
| Duraklatılan | `cadence_paused: true` olan kişi listede hiç yoktur. |
| Ertelenen | `cadence_snoozed_until` günü dahil kişi listede yoktur. Ertesi gün döner. Uygulama dolmuş erteleme alanını silmez, yalnız yok sayar. |
| Geçersiz ritim | Uygulama geçersiz ritmi yok sayar. |
| Hiç geçmemişler | Ayrı gruptadır, ritmi olsa da. Ad sırasıyladır. Ertelenen ve duraklatılan burada da görünmez. Gelecekteki kayıt tek başına geçmiş görüşme değildir. |
| Süzgeç | Arama süzgeci bu bölümü de süzer. |
| Satır | Ad ve geçen tam hafta ya da gün sayısı, nötr dille. Satır kişiyi açar. |
| Menü | Bağlam menüsü ve aynı VoiceOver eylemleri: "1 hafta ertele", "1 ay ertele" ve "Duraklat". 1 hafta: bugünden 7 gün sonrası, o gün dahil. 1 ay: bugünden bir takvim ayı sonrası; ay sonu kısalır. |
| Hata | Yazılamayan eylemi bölümün başındaki hata bandı söyler. |
| An düğmesi | Bugün'e geçer ve taslağın sonuna `@Ad ` ekler. Var olan taslak kalır. Düğme aynı adlı kişinin yolunu sabitler. |
| An isteği | İstek yalnız Bugün'deki girişte bir kez ve aynı kasada geçerlidir. Menü çubuğundaki giriş isteği almaz. |

**Eşik ve hatırlatma ayarları.**

| Konu | Davranış |
|---|---|
| Eşik | Ayarlar → Gizlilik → Kişi hatırlatmaları. 1–365 gün. Varsayılan 30 gün. |
| Saklama | Cihaz tercihidir. Kasa alanı değildir. Ritmi olmayan kişiler için yedek eşiktir. |
| Yenileme | Değişiklik listeye hemen yansır. Uygulama tarihi gece yarısından sonra periyodik olarak yeniler. |
| Görüşme hatırlatması | Ayrı bildirim türüdür: [Ayarlar — Bildirimler](#ayarlar--bildirimler). Ritimsiz eşik aşımı bu bildirime girmez. |

### Graph ve Harita

**Graph ekranında nerede ne var.**

| Öğe | Yer | Davranış |
|---|---|---|
| Giriş | Mac kenar çubuğu, telefonda Kişiler ve Konumlar listesinin en üstü | Telefonda aynı gezinme yığınında tam ekran. Yeni sekme yoktur. Gün ekranının manşetindeki Graph simgesi aynı ekranı o günün grafiği olarak açar. |
| Tür süzgeci | Manşet satırındaki filtre menüsü | Kişi, konum ve kasanın her özel tipi için bir satır; çoklu seçim. Gün satırı yoktur: günler her zaman çizilir. Varsayılan: kişi ve konum açık, özel tipler kapalı. Varsayılan dışında vurgu rengine döner. |
| Dönem | Manşetin altında altı çizili sekme; yakınlaştırma simgeleri aynı satırın sağında | Bu ay \| 3 ay \| Yıl. Varsayılan "Bu ay". "Tümü" yoktur. |
| Yakınlaştırma | Düğmeler, pinch, Mac'te tekerlek ve trackpad kaydırması | Görüşü büyütür ve küçültür. |
| Ortala | Düğme | Düzeni o anki haliyle yeniden çerçeveler. |
| Düğüm seç | Göstergenin altında menü ("Düğüm seç ⌄") | Klavye ve erişilebilirlik için aynı seçimi sunar. Seçilen düğümü ortaya alır. |
| Seçim | Dokunulan düğüm | Dokunma düğümü seçer. Çizim `design.md` "Graph düğümleri" bölümündedir. |
| Seçim kartı | Tuvalin altı, iPhone ve iPad | Seçili düğümün özeti: "Baran Tunç · 8 bağ · son 3 gün önce" ve "Sayfayı aç". Seçim yokken kart yoktur. |
| Platform farkı: sağ ayrıntı paneli | Mac | Seçili düğümün adı, türü, bağ sayıları, birlikte geçtiği günler ve "Sayfayı aç". Seçim yokken panel "Düğüm seç" der. |
| Sayfayı aç | Seçim kartı ve panel | Varlık ya da gün ekranını açar. |

**Graph verisinin kuralları.**

| Konu | Davranış |
|---|---|
| Düğümler | Varsayılan: bütün kişi ve konumlar ve dönemin günleri. Süzgeçte açılan özel tipin bütün varlıkları da düğümdür. Bağlanmamış varlıklar da düğümdür. |
| Gün düğümleri | Her zaman çizilir; graph'ın merkezleridir. Dönemde ekrandaki bir varlığa bağlantı içeren her gün bir düğümdür. Ekranda varlığı olmayan gün düğüm olmaz. |
| Kenarlar | Gün düğümü o gün geçen ve ekranda olan her varlığa ağırlık 1 ile bağlanır: kişi, konum, özel tip. Varlıklar birbirine yalnız açık bağla bağlanır: varlık sayfasının frontmatter'ındaki wikilink alanları ve `related`. Aynı günde ya da aynı kayıtta birlikte geçmek iki varlığı bağlamaz. Açık bağ dönemden bağımsızdır: iki ucu da ekrandaysa çizilir. |
| Kaynak | Tarihli gün dosyalarındaki bütün çözülen bağlantılar gün–varlık kenarını üretir: olay, görev, paragraf, başlık ve frontmatter. Aynı tarihin birden çok dosyası tek gündür. Düğüm boyutu da bu anmalardan gelir. Çözülmeyen hedefler dışarıdadır. |
| Dönem aralığı | Bu ay: bugün dahil son 30 gün. 3 ay: son 90 gün. Yıl: son 365 gün. Aralık `bugün -(N-1)` … bugündür. |
| Düğüm boyutu | Seçilen dönemin günlerindeki geçiş sayısı. |
| Renk ve biçim | `design.md` "Graph düğümleri" bölümündedir. |
| Açıklama | “Gün, o gün geçen her kayda bağlanır. Öteki çizgiler elle kurulan bağları gösterir.” Aynı gün geçmek karşılaşma diye yorumlanmaz; kişi ve konumu birbirine yalnız kullanıcının yazdığı bağ bağlar. |

#### Günün grafiği

**Bir günün kendi grafiği: gün ekranından açılır, yalnız o günü gösterir.**

| Konu | Davranış |
|---|---|
| Giriş | Gün ekranının manşet satırındaki Graph simgesi. iPhone'da gün ekranının gezinme yığınında tam ekran, Mac'te ayrıntı sütununun yığınında açılır. Gün ekranı bir bağlantı sheet'inde açıksa grafik o sheet'in yığınına girer. Grafiğin kendi sheet'i yoktur. |
| Düzen | Ana Graph ile aynı sayfa düzeni: manşet, denetim satırı, tuval, gösterge, açıklama. Göstergede gün tek öğedir: "Gün". |
| Manşet | "Günün grafiği"; künye günün tam tarihidir. Satırda yalnız arama durur; tür süzgeci yoktur. |
| Düğümler | Ortada gün düğümü. O günün dosyasında çözülen bağlantısı olan her kişi, konum ve özel tip varlığı. Düğüm boyutu o günkü anma sayısıdır. Tür süzgeci ve dönem uygulanmaz. |
| Kenarlar | Ana Graph'taki kural: gün düğümü her varlığa ağırlık 1 ile bağlanır; varlıklar birbirine yalnız açık bağla bağlanır. Günün varlıkları arasındaki açık bağlar kalın çizilir; o gün anılmayan varlığa bağ çizilmez. |
| Denetimler | Dönem sekmesi yoktur. Yakınlaştırma, uzaklaştırma, metinli "Ortala" ve Düğüm seç vardır. |
| Sayfayı aç | Varlık düğümünde varlık ekranını açar. Gün düğümünde yoktur; kullanıcı o günden gelmiştir. |
| Açıklama | Ana Graph'ın açıklama metni. |
| Boş gün | Simge görünmez. Grafik yine açılırsa "Gösterilecek düğüm yok" yazar. |
| Erişilebilirlik | Ekran kimliği `screen.dayGraph`. VoiceOver düğümü ad, tür ve komşu sayısıyla okur; özel tipte tür, tipin kasadaki adıdır. Gün düğümünün adı gün ekranının manşet biçimindedir ("1 Ekim Perşembe"; başka yılda yıl da yazılır); "Düğüm seç" menüsü ve ana Graph'ın gün düğümleri aynı adı kullanır. |

**Graph yerleşimi ve etkileşimi.**

| Konu | Davranış |
|---|---|
| Benzetim | Canlı kuvvet benzetimi. Düğümler birbirini iter. Bağlantılar yay gibi çeker: gün–varlık ve bağ kenarlarının hepsi ağırlık 1 ile çeker; sık geçen varlık çok güne bağlandığı için o günlerin arasında kalır. Hafif merkez çekimi bağlantısız düğümleri görüş alanında tutar. |
| Oturma | Düzen açılışta ekranda oturur. Düzen durunca hesap da durur. |
| Düğüm sürükleme | Düğümün üstünde başlayan sürükleme düğümü taşır. Düğüm parmağı ya da fareyi izler. Komşular yayla peşinden gelir. Bırakınca düğüm serbest kalır ve düzen yeniden oturur. |
| Tuval kaydırma | Boşlukta başlayan sürükleme tuvali kaydırır. |
| Tutma alanı | Sürükleme düğümü yalnız çizilen biçimin hemen yakınından tutar: en az 8 nokta yarıçap. 44 noktalık geniş hedef yalnız dokunmada geçerlidir. Yoğun ya da yakın graph'ta kaydıracak boşluk kalır. |
| Seçim davranışı | Dokunma düğümü seçer. Uygulama düğümün adını ve komşularını vurgular; öteki düğümler ve adları solar. Görüş yerinde kalır. |
| Düğüm adı | Her varlık düğümünün altında küçük ad etiketi durur. Ana Graph'ta gün düğümünün adı yalnız seçiliyken görünür; Günün grafiğinde gün düğümü kısa tarihi taşır ("17 Eyl"). 80'den çok düğümde yalnız seçili düğüm ve komşuları ad taşır. |
| Belirlenimcilik | Benzetimin tohumu sabittir. Aynı graph her zaman aynı düzende oturur. Oturmuş düzende daireler arasında en az 8 nokta boşluk kalır. |
| Süzgeç değişimi | Graph düğümleri baştan dizmez. Bulundukları yerden yeni düzene geçer. |
| Kasa yenilemesi | Graph aynı kalırsa kullanıcının elle kurduğu düzen yerinde kalır. Kasa ya da filtre değişirse uygulama eski sonucu kullanmaz. |
| Hareketi Azalt | Canlı animasyon yoktur. Düzen arka planda oturur ve tek seferde görünür. Kullanıcı sürüklenen düğümü bırakınca yeni düzen yine tek seferde gelir. |

**Harita ekranı.**

| Konu | Davranış |
|---|---|
| Pinler | Geçerli koordinatı olan konumlar. Pin boyutu bütün kasadaki çözülen geçiş sayısına (ziyaret) bağlıdır. Konum önerisi yarıçapı pin için gerekli değildir. |
| İşaretçi | Ziyaret sayısı işaretçinin içindedir. Çizim `design.md` "Ekran başına görünüm" tablosundadır. |
| Yerleşim | Harita manşetin altında yuvarlak köşeli karttır; tam ekran değildir. |
| İlk görünüm | Son ziyaret edilen konumun çevresi, yaklaşık 2 km. Aynı gün iki konum varsa çok ziyaret edilen gelir. Hiçbir konumda ziyaret yoksa görünüm bütün pinleri kenardan ve harita logosundan uzak tutar. |
| İlk görünüm: konum izni | Konum izni ve etkin konum tercihi varsa ekran açılınca tek ölçüm ister. Ölçüm gelince harita kullanıcının çevresine geçer. Kullanıcı haritayı kaydırdıysa görünüm değişmez. Yeni izin istemez. |
| Konum kartları | Harita kartının altında yatay kayan şerit; kartlar haritanın üstünde yüzmez. Kart: simge, ad, ziyaret sayısı, son tarih, 12 aylık mini geçiş çubuğu ve ilk ile son ay adı. Karta dokunma pini seçer ve ortaya alır; seçili kartın "Sayfayı aç" eylemi konum ekranını açar. |
| Dokunma | Pin konum ekranını açar. |
| Boş durum | Hiçbir konumda koordinat yoksa boş görünüm nedenini söyler: konum izni konumlara koordinat eklemez. Koordinatı olmayan konumları listeler. Satır konum ekranını açar. Kullanıcı koordinatı oradaki Düzenle ile girer. |
| Beni göster | Yalnız var olan konum izni ve etkin konum tercihiyle tek ölçüm ister. Yeni izin istemez. Son geçerli konumu gösterir ve ortaya alır. Pin yokken de ölçüm gelince haritayı açar. |
| Beni göster: sınır | Dakikada bir sınırı yoktur. Ölçüm hata verdiyse yeni dokunuş yeniden ister. Ölçüm kasaya gitmez. |
| Manşet satırı | Sabit: ekran adı, "Beni göster" ve arama. |
| Sistem öğeleri | Harita döşemeleri MapKit ve sistem kromudur. Günlük metni MapKit'e gitmez. |

### Hedefler

**Hedefler ekranında nerede ne var.**

| Öğe | Yer | Davranış |
|---|---|---|
| Manşet | Listenin içinde | Manşet. Altında künye: "Bugün 1/3 tamam". Sağda "Yeni hedef" (artı) ve arama durur. |
| Özet kartı | Manşetin altı | Günlük ve haftalık hedeflerin büyük halkaları bir kartta yan yana: halkanın içinde yüzde, altında ad ve değer. Halkaya dokunma hedefin ayrıntısını açar. Böyle hedef yoksa kart yoktur. Sığmayan halkalar yatay kayar. |
| Tüm hedefler | Özet kartının altı | Bölüm başlığı ve hedef sayısı. |
| Hedef kartı | Liste | Her hedef bir kart satırıdır: ad, dönem çipi (Günlük, Haftalık, Yıllık), altında değer satırı, sağda büyük "+". Solda halka ve sağda "›" yoktur. En altta zincir simgeli satır: "Zincir 12 gün". |
| Hedef kartı: işaretleme | Kartın sağı | "+" hedefi işaretler ya da 1 artırır. Hedefi `20`'den büyük sayı hedefinde "+" yerine kalem durur; kalem ayrıntıyı miktar alanı odaklı açar. |
| Hedef kartı: çetele | Değer satırının altı | 7 günlük çetele: her gün için dolu ya da boş kare, bugün çerçeveli. Hücre en çok `30` pt olur. |
| Skor | Günlük hedef satırı | Değer satırının sonunda: "30/20 sayfa · Son 30 gün %87". Ölçülen gün yoksa (yeni hedef) skor yoktur. Haftalık ve yıllık satırda skor yerine kalan miktar durur: "7 kitap kaldı". |
| Zincir günü rozeti | Günlük hedef satırı | Bugün'deki [rozetle](#hedefler-bölümü) aynıdır; "Güncel zincir" metninin yanında durur. Sığmazsa zincir metninin altına iner. Öteki dönemlerde rozet yoktur. |
| Haftalık hedef | Kart | Çetele yoktur; değer satırı "0/3 · 3 kaldı" yazar. |
| Yıllık hedef | Kart | Çetele yerine 12 aylık mini çubuk: her ayın katkısı. |
| Kilometre taşı | Kart | Yıllık, miktarsız kart: yapıldı ya da yapılmadı ve tarih. Dokunma bugünü işaretler ya da bugünkü kaydı kaldırır. Önceki gün tamamlanmış satır salt okunurdur. Zincir ve ısı haritası yoktur. |
| Platform farkı: yükleme | Mac | Sütun ilk yanıta kadar boştur. Listede olmayan hedef seçiliyse ayrıntı "Bir hedef seç" gösterir. |
| Platform farkı: sütun kartı | iPad ve Mac | Özet kartı ve "Tüm hedefler" başlığı yoktur. Her hedef kompakt kart: küçük halka, ad, dönem çipi, sağda "**30** / 20 sayfa". "+" yoktur; işaret ve miktar bağlam menüsündedir. "Miktar gir" hedefi seçer ve ayrıntıdaki miktar alanını odaklar. |
| Platform farkı: sütun kartının altı | iPad ve Mac | Günlükte 7 günlük çetele ve "zincir 12", yıllıkta ilerleme çubuğu ve yüzde. Dönem çipi adın yanına sığmazsa adın altına iner. |
| Uzun basma | Hedef satırı | Boolean hedefte Bugünü işaretle ya da İşareti kaldır; sayısal hedefte Miktar gir (ayrıntıyı miktar alanı odaklı açar); ardından Düzenle ve Sil. Kilometre taşında yalnız Düzenle ve Sil. İkincil tık aynı menüyü açar. Sil onay ister; gün kayıtları kalır. |

**Zincir kuralı.** Af, zincir ve zincir günü kuralları [Mimari](architecture.md#zincir) belgesindedir: "Zincir" ve "Zincir günü" bölümleri.

**Hedef ayrıntısı: tek sayfa, yukarıdan aşağı.**

| Öğe | Davranış |
|---|---|
| Manşet | Hedefin adı; adın satırında sağda dönem çipi ("Günlük · 20 sayfa"). Arama gezinme satırındadır. |
| Büyük değer | Sayı hedefinde büyük rakam bugünün değeridir ve yazı alanıdır; sağında halka durur. Dokunma sayı klavyesini açar; kullanıcı "7500" ya da "7.500" yazar. Alanın altında okunan değer görünür: "7.500" için "= 7500 adım". |
| Büyük değer: kayıt yok | Günün kaydı yoksa alan boştur; soluk `0` yalnız yer tutucudur. Boş bırakılan alan kayıt yazmaz. Silinip boş bırakılan alan var olan kaydı korur. |
| Büyük değer: yazma | Uygulama yalnız kullanıcının değiştirdiği değeri yazar. Değer odak kalkınca, Enter'la, ✓ ile, panel kapanınca ya da uygulama arka plana geçince yazılır. Mac'te sayfada boş yere tıklamak da yazar. |
| Büyük değer: hata | Yazılamayan değer alanda kalır ve hata bandı çıkar. Kapanmış panelin hatası sayfada ve Bugün'ün hedef şeridinde bant olur. |
| Halka | Halka dönemin bütün günlerini sayar. |
| Değerin altı | Miktar çipleri ve "Hedefe tamamla" durur. En altta küçük "Kaydı kaldır" onay ister; kayıt yoksa bu bağlantı görünmez. Hedef ve birim alanın yanına sığmazsa alt satıra iner. |
| Öteki türler | Evet/hayır hedefte büyük değerin altında "Bugünü işaretle" durur. Kilometre taşında yapıldı ya da yapılmadı ve tarih durur. |
| Miktar çipleri | En çok 3 çip, küçükten büyüğe: "+500 +1000 +2500". Değerlerin hesabı aşağıdaki [Miktar çipleri](#miktar-çipleri) tablosundadır. |
| Hedefe tamamla | Dönemin eksiğini günün değerine ekler. Eksik dönemin bütün günleriyle hesaplanır; geçmiş Pazartesi Çarşamba'nın kaydını da sayar. |
| Düzenlenen gün | Panel bugünden başka bir günü düzenliyorsa üstünde günün satırı durur: "11 Eyl Cuma düzenleniyor"; bugün için satır yoktur. Isı haritası hücresi ya da son kayıt satırı o günü panele getirir; satıra "Bugüne dön" eklenir. Ayrı düzeltme sayfası yoktur. |
| Düzenlenen gün: yükleme | Gün yüklenene dek alan kapalıdır; yükleme hatası bantta yazar. |
| İstatistik şeridi | Kartta yan yana: güncel zincir ve en uzun zincir, son 30 gün yüzdesi, affedilen gün sayısı. Haftalık ve yıllık hedefte zincir ve skor yoktur. Kilometre taşında şerit yoktur. |
| Yaklaşan eşik | Günlük hedefte istatistik kartının altında tek satır: "30 güne 2 gün" ya da "Rekoruna 2 gün". Yalnız 7, 30, 100 ya da 365 güne veya rekoru geçmeye en çok 3 gün kala görünür. İkisi de yakınsa yakın olan yazar. Sayılan gün, başarı bildiriminin geleceği gündür. |
| Grafik kartı | Başlık kartın içindedir; sağında özet: "Ortalama **25,2** · hedefin üstünde **78** gün". Grafiğin altında gösterge: Ulaştı, Altında, 7 gün ort., Hedef 20. Kilometre taşında grafik yoktur. |
| Grafik: döneme göre | Günlük hedefte son 90 gün: günlük nokta, 7 günlük ortalama çizgisi, hedef çizgisi. Haftalık hedefte son 12 hafta toplamı. Yıllık hedefte 12 aylık toplam çubuğu ve altında aylık liste. Erişilebilirlik boyutu: [Büyük yazıda yerleşim](#büyük-yazıda-yerleşim). |
| Isı haritası | Grafik kartının altında kendi kartında. Başlık döneme göre hafta sayısı söylemez. Isı haritası geleceği çizmez; bugün çerçevelidir. |
| Isı haritası: kaydırma | Sığmazsa en yeni hafta açık gelir. Gösterge haftalarla birlikte kaymaz. |
| Affedilen gün satırı | Günlük hedefte istatistik kartının altında, son 90 gündeki en yeni affedilen gün için tek satır: "**14 Eyl affedildi:** önceki iki gün ve ertesi gün yapıldı." Böyle gün yoksa satır yoktur. |
| Affedilen gün | Isı haritasında af çerçevesi taşır; kısmi katkısı varsa dolgusu kalır. VoiceOver "affedildi" ya da "kısmi katkı, affedildi" der. |
| Zincir günüyle korunan gün | Af çerçevesi ve vurgu noktası taşır; çizim `design.md` "Isı haritası hücresi" bölümündedir. VoiceOver "zincir günüyle korundu" ya da "kısmi katkı, zincir günüyle korundu" der. Lejantta "Zincir günü" ayrı satırdadır ve yalnız haritada böyle bir gün görünürken çıkar. |
| Zincir günü | Günlük hedefte istatistik şeridinin altında: zincir simgesi ve "2 zincir günü", altında tek cümle kural: "Zincirdeki her 7 yapılmış gün 1 zincir günü kazandırır; kaçırılan gün zincir günüyle korunur. En çok 3." Bakiye 0 ise satır ve cümle yoktur. |
| Son kayıtlar | En yeni 3 kayıt kart satırlarında, yeniden eskiye: "19 Eyl Cumartesi", hedefe ulaşan günde ✓, değer ve "›". Başlığın sağında "Dokun, düzelt" yazar. Kullanıcı geçmiş günlerin kaydını üstteki alanda düzeltir. |
| Son kayıtlar: tümü | 3'ten çok kayıt varsa kartın altında "Tüm kayıtlar (12)" bütün listeyi açar. |
| Hedefi düzenle | Sayfanın altında solda; "Hedefi sil" aynı satırın sağındadır. Tanım formunu açar. Kasa yazılamıyorsa yoktur. |
| Hedefi sil | "Hedefi düzenle" ile aynı satırda sağda; yan yana sığmazsa ikisi alt alta durur. Onay ister: "<Ad> silinsin mi? Gün kayıtları kalır." Yalnız hedef dosyasını siler. |
| Hedefi sil: sonuç | Ayrıntı kapanır ve Hedefler listesi görünür. Mac'te ayrıntı sütunu "Bir hedef seç" durumuna döner. Silme başarısız olursa ayrıntı açık kalır ve nedeni yazar. |
| Tanım formu | Sheet; ortak kalıp: solda "Vazgeç", sağda "Kaydet". Alanlar: ad, anahtar (salt okunur), dönem (sekme), tür (sekme: İşaret \| Sayı), hedef miktar, birim. Birim sayı türünde ya da dosyada birim varsa görünür. |
| Tanım formu: kilometre taşı | Dönem ve tür salt okunur satırdır. Altında "Kilometre taşının dönemi ve türü değişmez." yazar. Hedef miktar yoktur. |
| Formda kaydetme | "Kaydet" yalnız değişen alanları yazar; öteki satırlar ve tanınmayan alanlar bayt düzeyinde kalır. Ad değişse de dosya adı değişmez. Değişen alanlardan biri geçersizse hiçbir alan yazılmaz. Hata alanın altında yazar: boş ad, kullanılan ad, sıfır ya da sayı olmayan miktar. Hiçbir alan değişmediyse "Kaydet" kapalıdır. Kasadaki adlar yüklenene kadar da kapalıdır. |
| Formdan çıkma | Kaydedilmemiş değişiklik varsa "Vazgeç" ve aşağı kaydırma soru sorar: "Değişiklikleri at" ya da "Düzenlemeye devam et". Değişiklik yoksa sheet hemen kapanır. |

Grafiğin ortalama, sayı ve çizgi hesabı [Mimari](architecture.md#hedef-hesapları) belgesindedir.

#### Miktar çipleri

**Hedef ayrıntısındaki miktar çiplerinin hesabı: `GoalAmountPanel`.**

| Konu | Kural |
|---|---|
| Paylar | Hedefin 1/15, 2/15 ve 1/3'ü |
| Yuvarlama | Her pay aşağı doğru 1, 2, 2,5 ya da 5 × 10ⁿ değerine iner. 2,5 yalnız sonuç tam sayıysa kullanılır |
| Sınır | Değer tam sayıdır, en az 1'dir ve tekrar etmez |
| Örnek | `7500` → +500 +1000 +2500; `20` → +1 +2 +5; `8` → +1 +2 |

**Yeni hedef sheet'i.**

| Konu | Davranış |
|---|---|
| Düzen | Ortak sheet kalıbı; bölümler kart içindedir. |
| Ad | Etiketin altında yazı alanı. |
| Hazır hedefler | Ad alanının altında 15 şablondan eşleşen ilk 5'i. Başlığın sağında "15 hedeften 5'i" yazar; fazlası "Tümünü göster" ile açılır. Liste sheet içinde kayar; şablon seçmeden de hedef oluşturulur. |
| Hazır hedef satırı | Simge kutusu, yerelleştirilmiş ad (eşleşen harfler kalın), sağda miktar/dönem özeti. Dokunma ad, tür, dönem, miktar ve birimi doldurur; kullanıcı düzenleyebilir. Seçili şablon onay işaretiyle vurgulanır; alan değişince seçim kalkmaz. |
| Hazır hedef süzme | Ad yazıldıkça yerel dilde büyük/küçük harf ve aksan duyarsız süzülür; eşleşme yoksa bölüm gizlenir. Dönem ve Tür ilk ekranda görünür. Şablon kimliği ve simgesi dosyaya yazılmaz. |
| Alanlar | Dönem altı çizili sekmedir: Günlük \| Haftalık \| Yıllık. Tür altı çizili sekmedir: İşaret \| Sayı \| Kilometre taşı. Hedef miktar etiketli alandır. |
| Çubuk | Ortak kalıp: solda "Vazgeç", sağda "Oluştur". Her yazı boyutunda üstte durur. |

### Arama

| Öğe | Davranış |
|---|---|
| Giriş | iPhone'da her kök ekranın manşet satırındaki simge. Mac ve bölünmüş kabuktaki yeri [Geniş düzen](#geniş-düzen) bölümündedir. |
| Manşet | Ekran adı manşet olarak ekranın içindedir. |
| Alan | Tek süzgeç alanı. |
| Kapsam çipleri | Alanın altında, sonuç gruplarının üstünde: Hepsi, Olaylar, Görevler, Kişiler, Günler. Varsayılan Hepsi. Çip sonuçları o türe süzer; Kişiler çipi kişi, konum ve özel tip sonuçlarını gösterir. |
| Sonuçlar | Türe göre gruplu, her grup bir kart: kişiler, konumlar, olaylar, görevler, günler, notlar. Grup başlığında sonuç sayısı durur ("Kişiler 1"). Notlar yalnız Hepsi'de görünür. |
| Sonuç satırı | Solda kişi ve konumda baş harf rozeti ("BT"), ötekilerde tür simgesi (takvim, not; görevde boş kutu) durur. Kişi satırının alt satırı "Kişi · son görülme 19 Eyl"; olay ve görev satırınınki "19 Eyl Cmt" yazar. Kendi sayfasını açan satırlar (kişi, konum, varlık, not) "›" ile biter. |
| Not önizlemesi | Düz metin. Başlık işaretleri ve liste tireleri yoktur. Sıra sayısı gibi içerik kalır. Kod çitinin içi olduğu gibi görünür. |
| Hızlı geçiş | Arama aynı zamanda hızlı geçiş ekranıdır. |

### Serbest notlar

| Konu | Davranış |
|---|---|
| Erişim | Kullanıcı nota Aramadan, gün sonundaki bağlantılardan ve çözülmeyen bağlantı ekranındaki "Not olarak oluştur" adımından ulaşır. Notların ayrı sekmesi ya da kenar çubuğu girdisi yoktur. |
| Kapsam | iPhone, iPad ve Mac aynı salt okunur ekranı açar (`SearchNoteView`). Uygulama içinde serbest not düzenleme yoktur. |
| İçerik | Uygulama frontmatter'ı gizler ve gövdeyi seçilebilir düz metin olarak gösterir. Ham wikilink işareti ve blok kimliği gizlidir. |
| Bu nota bağlananlar | Nota bağlanan günler metnin altında kart olarak listelenir. Bir satıra dokunmak o günün sayfasını açar. |
| Platform farkı | Mac'te arama sheet'i içinden açılan notta sonuçlara dönen geri düğmesi ve sheet'i kapatan "Kapat" düğmesi durur. |

Mac'te serbest not düzenleme yol haritasının "Yayın sonrası" bölümündedir.

### Bağlam menüsü

| Konu | Davranış |
|---|---|
| Açma | iPhone ve iPad'de satıra uzun basma; iPad ve Mac'te ikincil tık aynı menüyü açar. Satıra normal dokunma seçimi ve gezinmeyi korur. |
| İçerik | Her ekranın menüsü o ekranın tablosundadır. |
| Sil | Varlık ve hedef dosyasını silmeden önce kayıtların kalacağını açıklayan onay ister. |
| Erişim | Düzenle, Sil, işaretleme ve Miktar gir ana arayüzde de bulunur; menü onlara kestirme yoldur. Bağlantıyı kopyala yalnız menüdedir: bağlantı yazarken ad yazılarak da kurulur. |

Menünün grupları, sırası ve öğe sınırı [Tasarım dili](design.md#8-bağlam-menüsü) belgesindedir.

## Büyük yazıda yerleşim

**Büyük yazıda her ekranın kendine özgü yerleşimi.** Eşikler ve ortak bileşenler [Büyük yazı](design.md#büyük-yazı) tablosundadır.

| Ekran | Öğe | Eşik | Davranış |
|---|---|---|---|
| Bugün | Gün başlığı, iPhone | AX1–AX5 | Gün halkası ve düğmeler üst satırdadır; gün rakamı ve gün adı alt satırdadır. Halka ile düğmeler yan yana sığmazsa düğmeler kendi satırına çıkar. |
| Bugün | Gün başlığı, iPhone | Sığmazsa | Gün rakamı düğmelerin yanına sığmazsa başlık aynı düzene geçer. |
| Bugün | Hedef kartları | AX1–AX5 | Üç kart sığmazsa kartlar yana kayar. |
| Gün ekranı | Ay seçici | AX1–AX5 | Ay tek satıra sığmazsa yıl ve ok ayın altına iner. |
| Gün ekranı | Gün başlığının sayıları | AX1–AX5 | Tarihin altında sarar, kırpılmaz. |
| Gün ekranı | Saatli program kartı | AX1–AX5 | Simge kutusu ve "›" metnin üstündeki satıra çıkar; metin kartın tüm genişliğini alır. |
| Günlük | Özetler ve Haftalık inceleme çipleri | AX1–AX5 | Alt alta durur. |
| Günlük | iPad sütunu: gün sayıları | AX1–AX5 | Tarihin altında sarar, kırpılmaz. |
| Günlük | iPad sütunu: ay adı ve Özetler | Sığmazsa | Sözcük bölünmez, küçülür. |
| Özetler | Sayı kartları | AX1–AX5 | Alt alta durur. |
| Özetler | Ritim şeridi | AX1–AX5 | Sütunlar satıra döner. Kısa ritim şeridinde her satır sayıyı yazar. |
| Özetler | Yazılan günler haritası | AX1–AX5 | Hücreler büyür ve pazartesi haftalarına dizilir. Harita yatay kayar ve son ölçülen haftayla açılır. |
| Özetler | Haftanın günleri | AX1–AX5 | Gün adı ve sayaç üst satıra çıkar; çubuk altta tam genişlik alır. |
| Özetler | Açık görev eğrisi | AX1–AX5 | Grafik yerine birim adı ve sayı listesi durur; VoiceOver özeti aynıdır. |
| Görevler | Proje kartları | AX1–AX5 | Alt alta durur; nokta sayı satırının başına geçer. |
| Görevler | Proje kartının adı | Sığmazsa | Ad tek satırdır; karta sığmayan ad önce küçülür. |
| Görevler, Kanban | Durum çipi ve proje çipi | Sığmazsa | Çip tek satırdır; metin önce küçülür. |
| Görevler | Görev satırı | AX1–AX5 | Başlık ve devreden satır sarar; "›" kutunun satırında, sağda durur. |
| Kanban | Kart | AX1–AX5 | Görev kutusu metnin üstüne çıkar. |
| Kişiler ve Konumlar | Graph ve Harita kartları | AX1–AX5 | Alt alta durur. |
| Kişiler ve Konumlar | Liste satırı | AX1–AX5 | Rozet, ad, alt satır ve sayı ya da çubuk alt alta durur; ad sözcük aralarından sarar. |
| Kişiler ve Konumlar | Eylem satırı | AX1–AX5 | "…" menüsü "+ Yeni kişi" ile yan yana sığmazsa onun altına iner. |
| Varlık ekranı | Takma adlar satırı | AX1–AX5 | Adlar başlığın altına iner. |
| Varlık ekranı | Son geçiş | AX1–AX5 | Başlığın altına iner. |
| Varlık ekranı | 12 aylık geçiş çubuğu | AX1–AX5 | Sütunlar satıra döner. 90 günlük şerit her boyutta iki satır kalır. |
| Hedefler | Hedef kartı | AX1–AX5 | "+" ya da kalem metnin altına, sağa iner. |
| Hedefler | Dönem çipi | xxL ve üstü | Adın yanına sığmazsa adın altına iner; kural her genişlikte geçerlidir. |
| Hedefler | Sütun kartı | AX1–AX5 | Halka metnin üstüne çıkar. |
| Hedef ayrıntısı | Dönem çipi | AX1–AX5 | Miktar dönemin altına iner ve sarar. |
| Hedef ayrıntısı | Halka | AX1–AX5 | Sayı hedefinin halkası değerin altına iner. |
| Hedef ayrıntısı | İstatistik şeridi | AX1–AX5 | Değer ve etiket sarar. |
| Hedef ayrıntısı | Değer grafiği | AX1–AX5 | Günlük grafik son 30 günü çizer. X ekseni etiket taşımaz; ilk ve son dönemde birer çentik durur. Altındaki tek satır aralığı yazar ve sözcük arasından sarar: "12 Eyl – 11 Eki". |
| Hedef ayrıntısı | Son kayıtlar | AX1–AX5 | "Dokun, düzelt" başlığın altına, satırın değeri tarihin altına iner. |
| Kenet'i destekle | Destek satırı | AX1–AX5 | Fiyat adın altına iner; rozet satırın başında kalır. |
| İlk açılış | Ekran | AX1–AX5 | Ekran kayar. |
| Zincir widget'ı | Satırlar | AX1–AX5 | Küçük widget 1, orta widget 2 hedef gösterir. |
| Zincir widget'ı | Yazı | AX1–AX5 | Yazı AX3 boyutundan sonra büyümez (`GoalChainWidgetView`). |

Değer grafiğinin nedeni: eksendeki iki uç etiketi 320 pt ekranda üst üste biner.

## Geniş düzen

**Geniş düzen kenar çubuklu sütun düzenidir: Mac penceresi ve bölünmüş kabuk.** Bu bölüm yalnız kabuğu anlatır. Ekranların farkı her ekranın "Platform farkı" satırlarındadır.

### Bölünmüş kabuk: iPhone Duo iç ekranı ve iPad

**Uygulamanın iPhone Duo iç ekranında ve iPad'de hangi kabuğu ve hangi sütunları açtığını gösterir.**

```mermaid
flowchart TD
  A["Sahnenin boyut sınıfları"] --> B{"Yatay ve dikey sınıf düzenli mi?"}
  B -- Evet --> C["Bölünmüş kabuk: Mac kenar çubuğu ve sütunları"]
  B -- Hayır --> D["iPhone sekmeleri"]
  C --> E{"Genişlik 1000 pt altında mı?"}
  E -- Evet --> F["İki sütun: kenar çubuğu seçimden sonra gizlenir"]
  E -- Hayır --> G["Üç sütun yan yana: kenar çubuğu, liste, ayrıntı"]
```

| Sahne | Boyut sınıfı | Kabuk |
|---|---|---|
| iPhone dikey, Duo dış ekranı | Sıkışık × düzenli | iPhone sekmeleri |
| iPhone yatay | Sıkışık × sıkışık | iPhone sekmeleri |
| Pro Max yatay | Düzenli × sıkışık | iPhone sekmeleri |
| Duo iç ekranı: açık, kitap, çadır | Düzenli × düzenli | Bölünmüş kabuk |
| iPad tam ekran, her yön | Düzenli × düzenli | Bölünmüş kabuk |
| iPad dar Split View ve Slide Over | Sıkışık × düzenli | iPhone sekmeleri |

Kabuk cihaz türüne bakmaz; yalnız boyut sınıflarına ve genişliğe bakar. Genişlik değişince (döndürme, Split View) kademe yeniden hesaplanır; seçim ve taslaklar kalır. Bölünmüş görünüm ilk genişlik ölçümünden sonra kurulur; o ana kadar `paper` zemin çizilir.

| Pencere genişliği | Örnek | Sütunlar |
|---|---|---|
| 1000 pt altı | Duo iç ekranı (yaklaşık 890 × 626 pt), iPad 11" dikey (834 pt), iPad mini | İki sütun: liste ve ayrıntı. Kenar çubuğu düğmeyle açılır, seçimden sonra gizlenir. |
| 1000 pt ve üstü | iPad 13" dikey (1032 pt) ve yatay (1376 pt), iPad 11" yatay (1210 pt) | Üç sütun yan yana: kenar çubuğu, liste, ayrıntı. Pano ve tam sayfa: kenar çubuğu ve sayfa. |

İlk ölçümü beklemek, soğuk açılışta sistemin sütun seçimini ezmesini önler. Her girdinin liste ve ayrıntı sütunu [Gezinme haritası](#gezinme-haritası) tablosundadır; bölünmüş kabuk aynı tabloyu kullanır.

### Kabuğun öğeleri

| Öğe | Düzen | Davranış |
|---|---|---|
| Kenar çubuğu | Mac, bölünmüş kabuk | Girdiler [Gezinme haritası](#gezinme-haritası) tablosundadır. Görevler'in altında Kanban, Zaman çizelgesi ve proje adları ayrı satırdır. Bölünmüş kabukta sistem sekme kenar çubuğu değildir. |
| Kenar çubuğu çizimi ve genişliği | Mac, bölünmüş kabuk | `design.md` kural 12, "Mac kenar çubuğu satırı" bölümü ve boşluk tablosu. |
| Kenar çubuğu seçimi | Mac | Kenar çubuğu yalnız seçili girdiyi vurgular. Ok tuşları alt girdiler dahil bütün satırları gezer. |
| Kenar çubuğu seçimi | Bölünmüş kabuk, iki sütun | Bir girdi seçilince kenar çubuğu gizlenir; liste ve ayrıntı yeniden yan yana durur. Görevler'e dokunmak listeyi son seçilen bölümünde açar. |
| Gizlenen kenar çubuğu | Bölünmüş kabuk, üç sütun | Kullanıcının düğmeyle gizlediği kenar çubuğu, düzen değişince ya da pencere aynı kademede boyut değiştirince gizli kalır. Kademeye yeniden girilince (1000 pt altından dönünce) üç sütun geri gelir. |
| Düzen geçişi | Bölünmüş kabuk, üç sütun | Sütunlu düzene geçişte liste sütunu her zaman ayrıntıyla birlikte açılır. Panoya ya da tam sayfaya geçişte sayfa bütün genişliği alır. |
| Kenar çubuğu düğmesi | Bölünmüş kabuk | Sol sütunun gezinme çubuğundadır. Kök sayfalar bu kabukta gezinme çubuğunu gizlemez. |
| Odak | Bölünmüş kabuk | Klavyeyle seçim odağı izler. Yerleşimi değiştiren her seçimden sonra uygulama odağı yeni kenar çubuğuna bir kez geri verir, yalnız odak serbestse. Odak o pencerede başka bir denetimdeyse uygulama isteği bırakır. |
| Arama | Mac | Kenar çubuğunun tepesindeki tek alan: "Ara" ve ⌘F. ⌘F alana odak verir; yazılan sorgu Ara sheet'ini sonuçlarla açar. Araç çubuğunda arama düğmesi ve manşet satırlarında arama simgesi yoktur. |
| Arama istisnası | Mac | Ara sheet'inin içinde açılan not, varlık ve gün ekranında büyüteç durur; büyüteç sonuçlara döndürür. Neden: kenar çubuğunun arama alanı sheet'in arkasında kalır. |
| Arama | Bölünmüş kabuk | Manşet satırındaki büyüteç. Seçim yokken boş ayrıntı sütununun sağ üstünde de büyüteç durur; gezinme çubuğunda arama düğmesi yoktur. Ara sheet'i form boyutundadır ve yazılım klavyesi sonuçları örtmez; ölçü `design.md` boşluk tablosundadır. |
| Hızlı giriş kartı | Mac | Kenar çubuğunun altında sabit kart: "Hızlı giriş" ve genel kısayolun adı, örneğin ⌥Space. Karta tıklama hızlı giriş penceresini açar. Kısayol her uygulamadan aynı pencereyi açar. Kazanılmış rozet kartın sağ ucunda küçük durur: destekçi rozeti varsa o, yoksa test ekibi rozeti. Rozet süstür; VoiceOver okumaz, adı Ayarlar'dadır. |
| Pencere adı | Mac | Araç çubuğunda başlık yoktur. Pencerenin adı seçili kenar çubuğu girdisidir. |
| Liste sütunu | Mac, bölünmüş kabuk | Her liste sütunu manşetle başlar: Günlük, Görevler, proje adı, Kişiler / Konumlar, Hedefler. |
| Liste seçimi | Mac, bölünmüş kabuk | Satıra dokunmak ya da tıklamak satırı seçer ve ayrıntıyı açar; görev kutusu görevi tamamlar. Bölüm ya da süzgeç değişince, görev listeden çıkınca seçim kalkar. Çizim `design.md` "Liste seçimi" bölümündedir. |
| Boş ayrıntı | Bölünmüş kabuk | Kart ayrıntı sütununda ortalanır: iki yanda 16 pt pay, en çok 680 pt okuma sütunu. |
| Ekran genişliği ve pencere boyutu | Mac | Uygulama ekranları en çok 680 pt genişlikte ortalar. Sütun ve pencere ölçüleri `design.md` boşluk tablosundadır. |
| Kaydırma | Mac | Kısa pencerede sütunlar kayar. Manşet satırı sütunun üstünde kalır; ayrıntı `design.md` içindeki "Sayfa üstü" kalıbındadır. |
| Ayarlar | Mac | Sistem Settings sahnesi; sekme sırası [Ayarlar](#ayarlar) bölümündedir. |
| Ayarlar | Bölünmüş kabuk | Bugün manşetindeki dişli Ayarlar sheet'ini açar. |
| Sekme ve bölüm | Bölünmüş kabuk | Her sekme bir bölümü açar: Kişiler ve Konumlar sekmesi Kişiler bölümünü açar. Sekmesi olmayan bölüm onu barındıran sekmeye düşer: Özetler Günlük'e; Konumlar, Graph ve Harita Kişiler ve Konumlar'a. |

**NOT:** Seçim, Ayarlar ve günlük editörü sheet'leri, hızlı giriş ve günlük taslakları iki kabuk arasında taşınır. Kabuk üstünde tek bir `ShellNavigationState` nesnesi durur. Taslaklar yalnız bellektedir ve o kasaya aittir; başka kasa seçilince düşer.

### Hızlı giriş penceresi ve kısayollar

| Öğe | Davranış |
|---|---|
| Hızlı giriş penceresi | Sistem genelinde klavye kısayoluyla ya da kenar çubuğundaki hızlı giriş kartıyla açılan küçük pencere. Davranışı iPhone'daki hızlı giriş kapsülüyle aynıdır. Uygulama öne gelmeden kayıt yapar. |
| Kısayol ayarı | Settings → Hızlı giriş sekmesi; içeriği [Ayarlar — Hızlı giriş](#ayarlar--hızlı-giriş) bölümündedir. |
| Menü çubuğu | Menü çubuğu simgesinin menüsünde "Hızlı giriş" (kısayoluyla), "Uygulamayı aç" ve "Çıkış" vardır. Kısayol kaydı hata verirse menü hata metnini gösterir. |
| Klavye kısayolları: Mac | Arama alanı ⌘F; hızlı geçiş ⌘K aynı arama ekranını açar; bugüne git ⌘T. Hızlı girişte kip değiştirme ⌘⇧T. Sheet’te Esc kapatır, Return birincil eylemi yapar. |
| Klavye kısayolları: iPad | Donanım klavyesiyle ⇧⌘F ve ⌘K aramayı, ⌘T Bugün’ü açar. iPadOS ⌘F’yi sistem "Bul" komutuna ayırdığı için arama ⇧⌘F kullanır. |
| Klavye kısayolları: sınır | Uygulama kilidi örtüsü açıkken arama, hızlı geçiş ve bugüne git komutları kapalıdır. Donanım klavyesi bağlı iPhone’da da aynı kod çalışır; iPhone’da görünür kısayol yoktur. |

## Ayarlar

**Ayarlar'da 9 bölüm var; sıra iki platformda aynıdır.**

```mermaid
flowchart LR
    Ayarlar[Ayarlar] --> HG[Hızlı giriş]
    Ayarlar --> Gor[Görünüm]
    Ayarlar --> Giz[Gizlilik]
    Ayarlar --> Bil[Bildirimler]
    Ayarlar --> TK[Takvim ve Konum]
    Ayarlar --> Kasa[Kasa]
    Ayarlar --> Tan[Tanılama]
    Ayarlar --> Destekle[Kenet'i destekle]
    Ayarlar --> Hak[Hakkında]
    Giz --> Kilit[Uygulama kilidi]
    Giz --> KH[Kişi hatırlatmaları]
    TK --> Konuma[Konuma girince: yalnız iOS]
    Kasa --> Tipler[Varlık tipleri]
    Kasa --> Hazirlik[Kasa hazırlığı]
    Tan --> Lisans[Üçüncü taraf lisansları]
    Hak --> Lisans
```

| Konu | Davranış |
|---|---|
| Giriş | iPhone'da Ayarlar, Bugün gün başlığındaki düğmenin açtığı sheet'tir. Mac'te aynı 9 bölüm Settings sekmeleridir; Hızlı giriş ilk sekmedir. |
| Manşet | Ekran adı ve alt ekran adları manşet olarak listenin içindedir. |
| Kasa kartı | En üstte durur: kasa konumu (iCloud, Bu cihazda ya da Seçilen klasör) ve dosya sayısı. Karta dokunma Kasa bölümünü açar. |
| Rozetler | Kasa kartının altında ayrı kart; kullanıcının rozeti yoksa kart yoktur. Her rozet bir satırdır: çizim ve ad; iki rozet alt alta durur. Satıra dokunma adın altında teşekkürü açar: "Kenet'i destekledin. Teşekkürler." ya da "Kenet'i TestFlight'ta denedin. Teşekkürler." Rozet hiçbir özelliği açmaz. Çizim `design.md` "Rozetler" bölümündedir. Mac'te ana sayfa yoktur: test ekibi rozeti Kenet'i destekle sekmesindedir. |
| Bölüm satırları | Kasa ve rozet kartlarının altında 9 bölüm kart içinde satırdır. Her satırın altındaki kısa satır bölümün durumunu söyler; durumu olmayan bölümde içeriğini söyler. |

Hiçbir ayar kaybolmaz: iki platformda aynı ayarlar vardır.

**Hub satırının alt satırı.**

| Bölüm | Alt satır |
|---|---|
| Gizlilik | "Uygulama kilidi açık · kişi hatırlatmaları" ya da "kapalı" |
| Bildirimler | "Günlük hatırlatması 21:30" ya da "Günlük hatırlatması kapalı" |
| Takvim ve Konum | "2 takvim · konuma girince kapalı"; izin yoksa "Takvim izni yok" |
| Görünüm | Seçili tema: "Sistem", "Açık" ya da "Koyu" |
| Öteki bölümler | Bölümün içeriği: "Konum, varlık tipleri", "Sürüm, gizlilik politikası, yardım" |

**Alt ekran satır dili.**

| Satır | Görünüm |
|---|---|
| Alt ekran açan satır | Ad, sağda değer (varsa) ve "›". Örnek: "Varlık tipleri · 3 özel tip". |
| Web bağlantısı | Ad ve sağda "↗". Safari'de açılır. |
| Eylem | Metin düğmesi. |
| Açıklama | Kartın altında dipnot. Yalnız açıklaması olan bölümde kart yoktur. |

### Ayarlar — Hızlı giriş

| Öğe | Davranış |
|---|---|
| Kapsam | Var olan giriş yollarını gösterir. Yeni yol eklemez. iPhone'da bölüm bir ekrandır. Mac'te aynı satırlar Hızlı giriş sekmesindedir. Klavye kısayolu kaydı sekmenin başındadır. |
| Siri cümleleri | `KenetShortcuts` cümleleri, uygulama adıyla, kayıtlı sırada. Metin kısayol kataloğundan gelir. Kod cümleleri ekrana elle yazmaz. |
| Kısayollar | Aynı cümleler Kısayollar uygulamasında da çalışır. |
| Widget ve kilit ekranı | iOS’ta ana ekranı veya kilit ekranını düzenleyerek Yaz widget’ını ekleme açıklaması. |
| Denetim Merkezi | iOS’ta Kenet’e yaz kontrolünü ekleme açıklaması; iPhone’da başlık “Denetim Merkezi ve Eylem düğmesi” olur. |
| Eylem düğmesi | Yalnız iPhone'da (cihaz türü `phone`). Kullanıcı Ayarlar → Eylem Düğmesi → Denetimler bölümünde Kenet’e yaz kontrolünü seçer; Kısayollar üzerinden atama da çalışır. iPad'de ve Mac'te bu başlık ve metin yoktur. Kapı yalnız metin içindir, yerleşim boyut sınıfına bakar. **Varsayım:** Eylem Düğmesi yolu cihazda doğrulanmadı. |
| İlk kullanım ipucu | Ana ekranda, kasa açıldıktan sonra kapatma düğmeli bir ipucu durur. Tercih cihazdadır. Kullanıcı kapatınca ipucu bir daha görünmez. |
| İpucunun görünmediği durum | UI testinde ve `AppLaunchPolicy` otomatik başlatmaya izin vermediğinde. |
| İpucu içeriği | iPhone ipucu Siri, Kısayollar ve Eylem düğmesini adlandırır. iPad ipucu Siri ve Kısayollar'ı adlandırır. Mac ipucu Siri, Kısayollar ve klavye kısayolunu adlandırır. |

### Ayarlar — Görünüm

| Öğe | Davranış |
|---|---|
| Tema | Menü: Sistem (varsayılan), Açık, Koyu. Seçim bütün uygulama pencerelerine hemen uygulanır. |
| Kapsam | Cihaz tercihidir; uygulama kasaya yazmaz. Widget'lar ve paylaşım uzantısı sistemi izler. |

### Ayarlar — Gizlilik

| Öğe | Davranış |
|---|---|
| Uygulama kilidi | Anahtar. Açmak bir kez Face ID, Touch ID ya da cihaz parolası ister. Kullanıcı iptal ederse anahtar kapalı kalır. |
| Şu kadar sonra kilitle | Hemen, 1 dk, 5 dk ya da 15 dk. Tercihler cihazdadır. |
| Bildirim içeriği | Yalnız iPhone ve iPad'de. Satır değeri "Gizli" ya da "Gösterilir". Satır yalnız anahtarı ve açıklamasını taşıyan küçük ekranı açar. Aynı anahtar Bildirimler'de de durur. Mac'te Bildirimler sekmesini kullan. |
| Kişi hatırlatmaları | Görüşülmeyenler eşiği; cihaz tercihi. Aralık ve varsayılan [Kişi ve konum içgörüleri](#kişi-ve-konum-içgörüleri) bölümündedir. |

**Uygulama kilidinin durumları.**

```mermaid
stateDiagram-v2
    [*] --> Kilitli: uygulama yeni açıldı
    Acik --> Ortulu: uygulama etkinliğini kaybetti
    Ortulu --> Acik: süre dolmadan dönüş
    Ortulu --> Kilitli: süre doldu
    Kilitli --> Acik: doğrulama başarılı
    Kilitli --> Kilitli: iptal ya da hata, Tekrar dene
```

| Konu | Davranış |
|---|---|
| Örtü | Kilit açıkken uygulama etkinliğini kaybedince opak örtü içeriği gizler. Açık ekranlar ve taslaklar kalır. |
| Süre başlangıcı | iOS'ta arka plana geçiş. Mac'te uygulamanın etkinliğini kaybetmesi. |
| Dönüş | Süre dolmadan dönüşte örtü kalkar. Süre dolduysa ya da uygulama yeni açıldıysa doğrulama gerekir. |
| Kilit ekranı | Ortada simge, "Kenet kilitli" ve Face ID düğmesi (cihaza göre Touch ID ya da parola). İptal ya da hata durumunda düğmenin adı **Tekrar dene** olur. Örtü de aynı zemini kullanır. |
| Mac paneli | Mac menü çubuğu ve klavye kısayoluyla açılan hızlı giriş paneli de aynı kilidi denetler. |
| Kilitliyken | Kilit etkin ve doğrulama yokken Siri hedef adlarını listelemez. Kısayollar ve bildirimdeki İşaretle eylemi yazmaz. |
| Şifreleme | Uygulama kilidi kasayı şifrelemez. |

### Ayarlar — Bildirimler

**Bildirim türleri.**

| Tür | Varsayılan saat | Varsayılan durum | İçerik | Dokunma |
|---|---|---|---|---|
| Görev | 09:00 | Açık | Sabah tek görev özeti: o gün biten açık görevler, tek görevde metni (içerik gösterilirken; gizliyken "1 görev bugün"). Önceki günlerden açık görev sayısı da özettedir. | Görevler'in Bugün grubu; yoksa önceki günlerden açık grup. |
| Günlük hedef | 20:00 | Açık | Yalnız o gün tamamlanmamış günlük hedefler. Haftalık ve yıllık hedefler yoktur. | Bugün. |
| Günlük yazısı | 21:00 | Açık | Olay ve günlük yazısı olmayan güne gelir. | Bugün ve Günü kapat akışının günlük adımı. |
| Görüşme | 10:00 | Kapalı | Ritmi olup vadesi gelen kişiler: `people-<gün>`. | Kişiler'de açık "Bir süredir görüşmediklerin" bölümü. |

**Bildirim kuralları.**

| Konu | Davranış |
|---|---|
| İzin | Ana kabuk açılınca, kilit yokken ve ilk indeks bitince uygulama izni bir kez ister. Mevcut kullanıcı güncellemeden sonraki ilk açılışta görür. Ayarlar’daki izin düğmesi de ister. |
| Tercihler | Kullanıcı her türü ayrı açar ve kapatır. Saatler cihazdadır. |
| İçeriği göster | Anahtar: "Bildirimde içeriği göster", varsayılan kapalı. Kapalıyken afiş, bildirim merkezi ve kilit ekranı yalnız sayı ve genel başlık gösterir; görev metni, hedef adları ve kişi adları girmez. Anahtarın altındaki açıklama bunu söyler. |
| İçeriği göster: genel başlıklar | "N görev bugün", "Bugün bekleyen hedefler var", "Görüşme zamanı gelen N kişi var", "Bir hedefin yakınındasın". |
| İçeriği göster: saklama | Tercih cihazdadır. Seçimi kaydedilmiş cihazda seçim korunur. Kaydı olmayan ya da kaydında bu alan olmayan cihazda içerik gizlidir. |
| Pencere | Bugün dahil 7 gün, yerel takvim saatleriyle. |
| Görev özeti | Yalnız önceki günlerden açık görev varsa da tek sabah özeti gelir. Devreden görev için ayrı bildirim yoktur. Tarihsiz, tamamlanan ve iptal görevler bildirime girmez. |
| Günlük yazısı | Görev ya da hedef kaydı tek başına hatırlatmayı kapatmaz. |
| Görüşme: gövde | En çok 3 ad. Fazlası: "Ad, Ad, Ad ve N kişi daha". İçerik gizliyken gövde: "Görüşme zamanı gelen N kişi var". |
| Görüşme: sayım | Kimin hangi gün bildirime girdiği, yineleme ve kayıt kuralları [Mimari](architecture.md#bildirimler-ve-app-intents) belgesindedir. |
| Plan yenileme | Açılış, ön plana dönüş, indeks yenilemesi (2 saniye birleştirme) ve tercih değişimi planı yeniler. Arka plana geçiş bekleyen planlamayı bitirir. Plan bugünün geçmiş saatlerini atlar. |
| Kapalı uygulama | Uygulama kapalıyken planlı içeriği yeniden hesaplamaz. Yeni değişiklik sonraki açılışta ya da yenilemede yansır. 7 günlük pencere de yalnız uygulama çalışırken ileri gider. |
| Günlük hatırlatması | Dokunma Bugün'ü ve Günü kapat akışını günlük adımından açar. Gün kuralı [Günü kapat](#günü-kapat) bölümündedir. |
| Ön plan | Uygulama ön plandayken de banner görünür. |
| Planlananlar | "Planlananlar" listesi kimlik, tarih ve başlığı gösterir. "Şimdi yeniden planla" teşhis ve yeniden deneme içindir. |
| Yer | Mac'te Bildirimler ayar sekmesi. iPhone'da Ayarlar listesi. |

### Ayarlar — Takvim ve Konum

| Öğe | Davranış |
|---|---|
| Takvim izni | İzin düğmesi ve sistem ayarları bağlantısı. |
| Takvim erişimi | Uygulama etkinlikleri okur. Kullanıcının eklediği, düzenlediği ve sildiği etkinliği takvime yazar. Görev ve olay takvime yazılmaz. Gün dosyasına yalnız kullanıcının gönderdiği olay taslağı gider. |
| Varsayılan takvim | Okuma izni varken görünür. Menü yazılabilir takvimleri listeler. Yeni etkinlik ve doğum günü bu takvime gider. Seçim yoksa sistemin varsayılan takvimi kullanılır. |
| Konum önerisi | Anahtar, konum izni ve sistem ayarları bağlantısı. |
| Konuma girince | Yalnız iOS'ta, bu bölümün altında. macOS'ta gizlidir. Ayrıntı [Ayarlar — Konuma girince](#ayarlar--konuma-girince-ios) bölümündedir. |

### Ayarlar — Kasa

| Öğe | Davranış |
|---|---|
| Konum türü | iCloud, Bu cihazda veya Seçilen klasör. Altında kasa yolu görünür. |
| Kasa yolu | Ekran uzun yolu ortadan kırpar. Kullanıcı yolu seçer ve kopyalar. |
| iCloud’a taşı | Varsayılan yerel kasada ve iCloud kullanılabiliyorsa görünür; taşıma onay sheet’ini açar. Doğrulanmış kopya tamamlanınca yeni kasa açılır. Kaynak cihazda korunur; bilgi satırı kalır. |
| Eşitlenen klasör | Kasa eşitlenen bir klasördeyse yolun altında kalıcı bilgi bandı durur. Ayrıntı: [Eşitlenen klasör bandı](#eşitlenen-klasör-bandı). |
| Mac'e özgü | Finder'da göster. |
| Yedek | Konum kartının altında cümle: "Yedek almak için kasa klasörünü başka bir yere kopyala. Bütün kayıtların bu klasördedir." |
| Klasör | Klasör seç ya da değiştir. |
| Sayılar | Kartta yan yana dört sayı: dosya, gün, kişi, konum. Yan yana sığmazsa iki satıra iner. |
| İndeks | "Son güncelleme 11 Kas 14:32 · dosyalara dokunmaz" ve ikincil "İndeksi yeniden kur" düğmesi. |
| Kasa hazırlığı | İçe aktarma alt ekranı; hazırlık sürerken İndeks kartında satırdır. |
| Uyarılar ve ilerleme | İzlenmeyen dizin uyarısı ve indeksleme ilerlemesi. |
| Varlık tipleri | İndeks kartında alt ekrana bağlantı; değeri özel tip sayısıdır. Alt ekranın kuralları [Özel varlık tipleri](#özel-varlık-tipleri) bölümündedir. |
| Alt ekranlar | iPhone Varlık tipleri ve Kasa hazırlığı ekranlarını gezinme yığınına iter. Mac'te alt ekran Kasa sekmesinin içeriğinin yerine geçer. En üstteki "Kasa" düğmesi geri döndürür. Sekme şeridi değişmez. |

### Ayarlar — Tanılama

| Öğe | Davranış |
|---|---|
| İndeks eylemleri | Sayılardan ayrı kartta. İlk satır Kasa'daki İndeks satırıdır: son güncelleme ve ikincil "İndeksi yeniden kur". Altında "Arama geçmişini temizle" ve "Tanı özetini paylaş" eylemleri durur. |
| Tanı özeti | Düğme düz metin önizlemesini açar. Özet sürüm, OS, cihaz, kasa türü, indeks sayıları ve son indeks hatasının türünü (`domain code`) taşır. Dosya, kişi ya da konum adı yoktur. Kullanıcı önizlemeden paylaşır. |
| İndeks sayıları | "Sayılar" kartı: dosya, gün, kişi, konum, hedef, not, olay, görev, varlık, bağlantı, çözülmemiş, reddedilen iCloud indirme istekleri. Sayılar tabulardır. Widget verisi ya da konum hatırlatmaları okunamadıysa hata anı tehlike renginde bir satırda görünür. Sonraki başarılı okuma satırı kaldırır. |
| Atlanan yollar | Sembolik bağlantı, yinelenen yol ya da okunamayan dosya. Ekran uzun yolu kırpar. Kullanıcı yolu kopyalar. |
| Kopya dosyalar | Gün kopyaları ve varlık kopyaları. Her satır kopyanın yolunu ve altında özgün dosyanın yolunu gösterir; kopya yoksa bölüm görünmez. Kural: [Varlık kopyası](vault-format.md#varlık-kopyası). |
| Kopya dosyalar: sıra | Önce gün kopyaları birleştirme sırasıyla gelir. Sonra varlık kopyaları özgün yola ve sayıya göre gelir. |
| Kopya dosyalar: birleştirme | Tanılama kopyayı birleştirmez. Uygulama iCloud kasasında gün kopyalarını kendiliğinden birleştirir; birleşemeyen kopya burada kalır. |
| Çakışan sürümler | Yalnız iCloud Drive kasasında: iCloud'un çözülmemiş sürüm sakladığı dosyalar. Dosya yoksa bölüm görünmez. Kural: [Çakışan sürümün listesi](vault-format.md#çakışan-sürümün-listesi). |
| Çakışan sürümler: yenileme | Tanılama listeyi her indeks yenilemesinde ve uygulama ön plana her dönüşte yeniden okur. iCloud çakışması kasa klasöründe olay üretmeyebilir. |
| Çakışan sürümler: satır | Her satır dosyanın yolunu, "N sürüm" ve en yeni sürümün kayıt zamanını, altında sürümü kaydeden cihazların adlarını gösterir. Zamanı bilinmeyen sürümün satırında zaman yoktur. |
| Çakışan sürümler: sıra | Dosyalar yolun bayt sırasıyla gelir. Sürümler yeniden eskiye gelir. Aynı saniyedeki sürümler cihaz adına göre gelir; adsız sürüm sondadır. |
| Çakışan sürümler: cümle | Bölümün altında tek cümle durur: "Kenet sürümleri birleştirmez ve silmez." Cümle bir çözüm yolu vaat etmez. |
| Çakışma kopyaları | Gün kopyası birleştirmesinin `conflicts/` altına sakladığı sürümler. Her satır kopyanın yolunu ve altında gün dosyasının yolunu gösterir. Kopya yoksa bölüm görünmez. Uygulama kopyayı açmaz. Kural: [Çakışma kopyası](vault-format.md#çakışma-kopyası). |
| Çakışma kopyaları: silme | Satırın sağındaki çöp kutusu onay sorar ve yalnız o kopyayı siler. Onay kopyanın yolunu yazar ve sürümün yalnız bu kopyada kalmış olabileceğini söyler. Kasa değişince bekleyen onay kapanır. Kasa salt okunurken düğme kapalıdır. Silinemezse listenin altında hata bandı durur. |
| Çakışma kopyaları: sıra | Gün, addaki zaman, sonra sayı; sayısız ad önce gelir. |
| Üçüncü taraf lisansları | Salt okunur alt ekran. Uygulamaya giren her paketin adı, lisans türü ve paketlenmiş lisans metni. Uygulama metni çevirmez. |
| Lisans alt ekranı | iPhone alt ekranı gezinme yığınına iter. Mac'te alt ekran Tanılama sekmesinin içeriğinin yerine geçer. En üstteki "Tanılama" düğmesi geri döndürür. Sekme şeridi değişmez. |

### Ayarlar — Hakkında

| Öğe | Davranış |
|---|---|
| Sürüm | Paketin sürümü ve yapı numarası: `X.Y.Z (YYAAGG.SSDDss)`, örneğin `1.0.1 (261215.224654)`. Kullanıcı metni seçip kopyalar. |
| Gizlilik politikası | Web bağlantısı, Safari'de açılır. Adres uygulama dilini izler: `https://www.kenet.app/gizlilik` ya da `https://www.kenet.app/en/privacy`. |
| Yardım | Web bağlantısı: `https://www.kenet.app/destek` ya da `https://www.kenet.app/en/support`. Satırın adı "Destek" değildir; "Kenet'i destekle" satırıyla karışmaz. |
| Üçüncü taraf lisansları | Tanılama'daki lisans alt ekranının aynısı. Mac'te sekmenin içeriğinin yerine geçer; "Hakkında" düğmesi geri döndürür. |
| Tanıtımı göster | İlk açılış tanıtımını iOS'ta tam ekran, Mac'te sheet açar. Kapanınca Hakkında'ya döner. Bayrağı değiştirmez; her zaman açılır. |
| Geliştirici | Web bağlantısı, Safari'de açılır: `https://dogancanyildiz.com`. Adres dilden bağımsızdır. |
| Kaynak kod | Web bağlantısı: herkese açık depo, `https://github.com/dogancanyildiz/kenet`. |
| Dipnot | Kenet veri toplamaz; veri yalnız kullanıcının dosyalarındadır. |

Adresler tek sabittedir: `AppLinks`. Karar: `docs/decisions.md` 2026-10-21 alan adı satırı. App Store 5.1.1(i) uygulama içinde gizlilik bağlantısı ister.

### Ayarlar — Kenet'i destekle

**Destek alt ekranı gönüllü desteği sunar; hiçbir özelliği açmaz.**

| Öğe | Davranış |
|---|---|
| Yer | Ayarlar'ın kendi bölümüdür: iPhone ve iPad'de ana sayfadaki satır, Mac'te sekme. Satır satın alma başlatmaz. |
| Açıklama | Bütün özellikler ücretsizdir. Destek gönüllüdür ve hiçbir özelliği açmaz. |
| Seçenekler | Tek kartta üç satır, bu sırayla: Küçük destek, Orta destek, Büyük destek. Sıra ürün kimliğini izler, fiyatı izlemez. |
| Satır | Başta o desteğin kazandırdığı destekçi rozeti durur. Ardından uygulamanın kendi adı, sağda mağazanın döndürdüğü yerel fiyat gelir; uygulama fiyat yazmaz. Kullanıcının seviyesi satırlarda ek işaret taşımaz. |
| Satır: VoiceOver | Rozet süstür: VoiceOver satırı tek öğe okur ve değerde fiyatla rozeti söyler: "₺49,00, tek halkalı destekçi rozeti". |
| Dokunma | Mağazanın satın alma penceresini açar. Satın alma sürerken üç satır da kapalıdır; dokunulan satır ilerleme gösterir. |
| Test ekibi rozeti | Yalnız Mac'te, destekçi rozetinin altında satır olarak. iPhone ve iPad'de Ayarlar ana sayfasındadır. |
| Destekçi rozeti | Açıklamanın altında, ortada. Kullanıcı hiç destek vermediyse yoktur. Altında "Destekçi" yazar. Seviye alınan en yüksek katmandır: küçük tek halka, orta çift halka, büyük çerçeve içinde çift halka. |
| Başarı | Rozet canlanarak gelir; canlandırma `design.md` "Rozetler" bölümündedir. iPhone ve iPad hafif dokunsal geri bildirim verir. Rozetin altında teşekkür yazar; uygulama başka hiçbir şeyi değiştirmez. |
| İptal | Ekran ilk hâline döner; bant çıkmaz. |
| Onay bekleyen | Bilgi bandı satın almanın onay beklediğini söyler. Onay gelince bant kalkar ve rozet teşekkürle gelir. Sayfa yeniden açılınca bant kalkar; sonradan gelen onay yine teşekkür gösterir. |
| Hata | Mağaza satın almayı ödeme almadan reddetti. Hata bandı satın almanın tamamlanamadığını söyler; kullanıcı satıra yeniden dokunur. Sayfa yeniden açılınca bant kalkar. Hangi hatanın bu duruma gittiği: [Mimari](architecture.md#gönüllü-destek). |
| Sonucu belirsiz | Ödemenin alınıp alınmadığı bilinmez. Uyarı bandı: "Satın almanın sonucu belli değil. Ödeme alındıysa teşekkür burada görünür; yeniden satın alman gerekmez." Satırlar açık kalır. |
| Sonucu belirsiz: sonrası | Ödeme alındıysa işlem sonradan gelir; bant kalkar ve rozet teşekkürle gelir. Bant uygulama kapanınca kalkar. **Varsayım:** işlem uygulama açıkken `Transaction.updates` ile gelir; cihazda ölçülmedi. |
| Doğrulanamadı | Mağaza ödemeyi aldı ama cihaz imzayı doğrulayamadı. Uyarı bandı ödemenin alındığını ve yeniden satın almanın gerekmediğini söyler. Uygulama teşekkür göstermez. |
| Ürünler yüklenemedi | Kartın yerinde uyarı bandı ve "Yeniden dene" düğmesi durur. Çevrimdışı cihaz ve satışta olmayan ürün bu durumu verir. |
| Dipnot | Satırların altında tek paragraf: "Her destek bir destekçi rozeti kazandırır. Rozet hiçbir özelliği açmaz. Ödemeyi App Store alır. Destek tek seferliktir ve yenilenmez." |
| Olmayanlar | Dış ödeme bağlantısı, "satın alımları geri yükle" düğmesi ve kilitli özellik yoktur. |

Tüketilebilir ürün geri yüklenmez; bu yüzden geri yükleme düğmesi yoktur. Metinler "bağış" sözcüğünü kullanmaz: sözcük hayır kurumu çağrıştırır. Karar: `docs/decisions.md` 2026-11-13 gelir modeli satırı.

### Ayarlar — Konuma girince (iOS)

**Bölgeye girişte hedefin işlenmesi.**

| Konu | Davranış |
|---|---|
| Yer | Ayarlar → Takvim ve Konum içinde, Konum bölümünün altında. macOS'ta bu bölüm ve bölge izleme gizlidir. |
| İzin | Açık düğmesi Her zaman iznini ister. İzin olmadan uygulama bölge izlemez. Bildirim izni ayrı olarak Bildirimler ayarından gelir. |
| Uygun hedef | Konum bağlantısı çözülen, koordinat ve açık yarıçap alanı olan boolean hedef. |
| Mod | Kapalı, bildir ya da otomatik işaretle. Varsayılan bildir. |
| Liste | Liste izlenen bölgeleri hedef, konum ve yarıçapla gösterir. 20 sınırını aşan hedef sayısı görünür. Uygulama hedef dosya yolu sırasındaki ilk 20 açık hedefi izler. |
| Günde bir | Uygulama girişi bugünün hedef kaydı için günde bir kez işler. Uygulama zaten true olan kayda dokunmaz. |
| Bildirim eylemleri | Bildirimde İşaretle ve Şimdi değil eylemleri durur. İşaretle uygulamayı öne getirmeden dosyaya yazar. |
| Otomatik mod | Uygulama hedefi doğrudan işaretler ve kısa bildirim gönderir. Uygulama kilitliyken de işaretler. |
| Kilit etkinken | Bildirimde eylem yoktur. Bildirim yalnız uygulamayı açar. |
| Geçersiz eylem | Uygulama eski güne ait eylemi, farklı kasayı, kapanmış ya da değişmiş bölgeyi işlemez. |
| Yer imi hatası | Yer imi erişimi başarısızsa uygulama başka kasaya geçmez. Sonraki girişte yeniden dener. |

## Kısayollar ve Siri

| Cümle | Davranış |
|---|---|
| Günlüğe olay ekle | Saat verilmezse şimdi. |
| Görev ekle | Tarih metinden çıkar. Açık tarih parametresi önceliklidir. Siri ve Kısayollar varsayımlı (yılsız) tarihi onaysız uygulamaz. |
| Hedefi işaretle | Seçim listesi güncel tanımları gösterir. Boolean hedefe true yazar. Sayısal hedefe miktarı bugünün toplam kaydı olarak yazar; artırma değildir. |
| Bugünü aç | Uygulamayı öne getirir ve Bugün sekmesini ya da bölümünü seçer. Ayrıntı, arama ve telefondaki Ayarlar kapanır. Ana gezinme değişmez. |
| Kenet'e yaz | Uygulamayı Bugün'de açar; hızlı giriş alanı odakta ve klavye açıktır. Davranış [Hızlı giriş widget'ı](#hızlı-giriş-widgetı-ve-kontrolü) ile aynıdır. |

Beş cümle `KenetShortcuts` içinde Türkçe ve İngilizce App Shortcuts olarak gelir. Kasa eksikse ya da erişilemiyorsa kısayol uygulamadan kasayı açmasını isteyen hata verir. Yazma işlemleri uygulamayı öne getirmez ve kısa onay metni döndürür. Uygulama kesin anmaları hızlı girişteki gibi bağlar. Belirsiz ya da bilinmeyen `@` anmasında soru yoktur: `@` kalkar, metin düz kalır, varlık oluşmaz.

## Giriş noktaları

**Yazma yolları ve her yolun açtığı davranış.**

```mermaid
flowchart LR
    Kutu[Bugün ekranındaki hızlı giriş] --> HG[Hızlı giriş davranışı]
    Widget[Widget, kilit ekranı, Denetim Merkezi ve Eylem düğmesi] --> Kutu
    MacPencere[Mac hızlı giriş penceresi] --> HG
    Siri[Kısayollar ve Siri] --> HG
    Paylasim[Paylaşım sayfası: iOS] --> Form[Paylaşım formu: olay ya da görev]
    Bildirim[Akşam günlük hatırlatması] --> GunuKapat[Günü kapat: günlük adımı]
```

Kısayollar ve Siri arayüz göstermez; anma kuralı [Kısayollar ve Siri](#kısayollar-ve-siri) bölümündedir. Akşam günlük hatırlatmasının kuralı [Günü kapat](#günü-kapat) bölümündedir. Hızlı giriş widget'ı ve kontrolü Bugün'deki hızlı giriş alanını odaklar: [Widget'lar](#widgetlar) bölümüne bak.

Bu yolların Ayarlar'daki açıklaması [Ayarlar — Hızlı giriş](#ayarlar--hızlı-giriş) bölümündedir. Paylaşım formu: [Paylaşım formu](#paylaşım-formu-ios).

## Paylaşım formu (iOS)

Kullanıcı Safari'de bir sayfayı, başka bir uygulamada seçili metni paylaşır ve paylaşım sayfasında "Kenet"e dokunur. Form tek bir olay ya da tek bir görev ekler. Veri yolu: `architecture.md`, Paylaşım uzantısı.

**Tablo formun parçalarını gösterir.**

| Parça | İçerik |
|---|---|
| Araç çubuğu | Solda "Vazgeç"; ortak sheet kalıbı. |
| Manşet | "Kenet'e ekle" |
| Kip | Altı çizili sekme: Olay \| Görev. Varsayılan Olay'dır. |
| Alan | Tek alan. Yer tutucu Olay kipinde "Olay", Görev kipinde "Görev"dir. Önceden dolu: Safari'den "sayfa başlığı ve bağlantısı", başka uygulamadan seçili metin. Uzun metin beş satıra kadar sarılır. |
| Saat çipi | Olay kipinde alanın altında: şimdiki saat, "14:32". Dokunma saati değiştirir. Çipin yanındaki ✕ ("Saati kaldır") saati kaldırır; yerine "Saati ekle" düğmesi gelir. Saatsiz olay bugünün dosyasına saatsiz yazılır. Görev kipinde çip yoktur; görev bugünün dosyasına tarihsiz yazılır. |
| Eylem | Sayfada birincil dolu düğme: "Kenet'e ekle". |
| Açıklama | Saatli olayda "Bugüne, seçilen saatle eklenir.", saatsiz olayda "Bugüne, saatsiz eklenir.", görev kipinde "Bugüne görev olarak eklenir." |
| Hata | Kuyruk da yazılamazsa (App Group yok) alanın altında kırmızı "Paylaşım eklenemedi. Yeniden dene."; form açık kalır. |

- "Kenet'e ekle" metni tek satır olarak ekler: satır sonları boşluk olur. Boş alanda düğme kapalıdır.
- Kasa iCloud'daysa ve uygulama kilidi kapalıysa satır hemen gün dosyasına girer. Öteki durumlarda metin kuyrukta bekler: yerel kasa, seçili klasör, açık kilit, ulaşılamayan iCloud. Uygulama kasayı açıp kilidi çözünce satırı kendi gününe ve saatine ekler.
- Uygulama kuyruğu ya da uzantının satırlarını işleyince ana ekranın üstünde kapatılabilir bant çıkar. Örnek metin: "1 paylaşım eklendi." Bant okunamayan ya da yazılamayan kaydı ayrı cümleyle sayar; yazılamayan kayıt kuyrukta kalır.
- Formda ad tanıma yoktur. Kuyruktaki metindeki kesin adlar uygulama eklerken bağlanır, Kısayollar'daki gibi.

## Widget'lar

**Görünüm:** [Tasarım dili](design.md#widget) belgesinin "Widget" bölümündedir.

**Kapsam:** iOS ana ekran zincir widget'ı, kilit ekranı widget'ı, hızlı giriş widget'ı ve kontrolü. Veri yolu: `architecture.md`, Widget'lar. Mac widget'ları: `roadmap.md`, Y31.

| Widget | Yer | İçerik |
|---|---|---|
| Zincir | Ana ekran (iOS) | Günün günlük hedefleri ve zincirleri. Ayrıntı aşağıda. |
| Kilit ekranı | Kilit ekranı | Sıradaki etkinlik ve kalan görev sayısı. |
| Hızlı giriş | Ana ekran, kilit ekranı, Denetim Merkezi | Dokunma uygulamayı Bugün’de, hızlı giriş alanı odakta ve klavye açık olarak açar. |

### Hızlı giriş widget'ı ve kontrolü

Ana ekrandaki küçük “Yaz” widget’ı kalem simgesi ve bugünün tarihini gösterir. Kilit ekranında dairesel biçim kalem, satır içi biçim “Kenet’e yaz” gösterir. Hepsi `kenet-widget://write` bağlantısıyla Bugün’deki hızlı giriş alanını odaklar. Yeni yazma yolu oluşmaz; metin uygulamadaki aynı alana yazılır. Uygulama kilitliyse odak isteği kilit açılana kadar bekler. Widget kasa verisi ve anlık görüntü okumaz.

Denetim Merkezi’ndeki “Kenet’e yaz” kontrolü aynı alanı odaklar. Kısayollar ve Siri’de “Kenet’e yaz” da aynı davranışı sunar. Eylem düğmesine atama: [Ayarlar — Hızlı giriş](#ayarlar--hızlı-giriş).

### Kilit ekranı widget'ı

- Galerideki adı “Bugün”dür. Dikdörtgen (`accessoryRectangular`) sıradaki etkinliği ve görev sayısını gösterir. Daire (`accessoryCircular`) sayıyı ve küçük görev simgesini, satır (`accessoryInline`) saat ile görev sayısını gösterir. Tamamına dokunma Bugün'ü açar.
- “Bildirimde içeriği göster” kapalıyken (varsayılan) yalnız etkinlik saati ve görev sayısı görünür; başlık anlık görüntüye boş yazılır. Açıkken başlık da görünür. Görev metni hiçbir zaman yazılmaz. Tüm gün etkinliği saat yerine “Tüm gün” der. İçerik `privacySensitive` taşır.
- Görev sayısı bildirimdeki “N görev bugün” ile aynıdır: o güne vadesi gelen açık görevler. Devreden görevler bildirimde ayrı sayılır, bu sayıya girmez; tarihsiz görevler de girmez.
- Takvim izni yokken yalnız görev sayısı görünür. Widget EventKit'e erişmez; uygulamanın son yazdığı veriyi okur. Uygulama çalışmadan eklenen takvim etkinliği yansımaz.
- Bugünün girişi hemen başlar; her etkinliğin bitişinde sıradakine ilerler. Gece yarısı yarının kaydına geçer; yarından sonra “Kenet’i aç” gösterir. Gün başına başlangıca göre sıralı en çok 5 etkinlik saklanır.
- Anlık görüntü yoksa, eski dosyada bu alanlar yoksa ya da kilit süresi dolmuşsa widget “Kenet’i aç” gösterir. Etkinlik yok ve görev sayısı sıfırsa “Bugün boş” görünür.

### Zincir widget'ı

Widget galeride "Zincir" adıyla görünür. Widget yalnız günlük evet/hayır ve sayı hedeflerini gösterir. Haftalık hedefler, yıllık hedefler ve kilometre taşları widget'ta yoktur.

**Tablo widget'ın neyi gösterdiğini ve dokunmanın ne yaptığını gösterir.**

| Parça | Küçük | Orta |
|---|---|---|
| Başlık | "Hedefler" ve yapılan/toplam sayacı | Aynı |
| Satırlar | En çok 3 hedef; erişilebilirlik boyutunda 1 | En çok 3 hedef; erişilebilirlik boyutunda 2 |
| Satır | Halka, ad, zincir sayısı | Halka, ad, zincir günü rozeti, "N gün" zincir |
| Dokunma | Widget'ın tamamı uygulamayı Bugün'de açar | Satıra göre değişir: aşağıdaki tablo |

**Orta widget'ta dokunma.**

| Dokunulan yer | Kasa | Sonuç |
|---|---|---|
| Bekleyen evet/hayır hedefi | iCloud | Widget hedefi bugün için kendisi işaretler; uygulama açılmaz. |
| Bekleyen evet/hayır hedefi | Yerel ya da seçili klasör | Uygulama açılır ve hedefi bugün için işaretler. |
| Sayı hedefi | Her kasa | Uygulama hedefin ayrıntısını Bugün'ün üstünde, miktar alanı odaklı açar. |
| Yapılmış evet/hayır hedefi | Her kasa | Uygulama Bugün'de açılır. |
| Satır dışı | Her kasa | Uygulama Bugün'de açılır. |

- Bekleyen hedefler önce gelir. Bekleyen hedefin adı metin rengindedir, halkası vurgu rengindedir. Sayı hedefinin halkası günün ilerlemesini yay olarak çizer.
- Yapılmış hedefler sona iner. Adları ikincil metin rengindedir, halkaları doludur (Şafak kuralı 6). Durumu renk tek başına anlatmaz: dolu halka ve sıra da anlatır.
- Zincir günü rozeti Bugün'deki rozetle aynıdır; bakiye 0 iken rozet yoktur.
- Gece yarısı widget kendiliğinden yeni güne geçer ve bütün hedefler bekleyen olur.
- iCloud kasasında widget içinde işaretlenen hedef hemen yapılmış görünür: halka dolar, satır sona iner, zincir bir artar. Zincir 7'nin katına varırsa zincir günü rozeti de bir artar, en çok 3. Uygulama sonraki açılışta günü yeniden okur ve kendi hesabını yazar. İşaretleme yazılamazsa (iCloud kapalı, gün dosyası henüz inmedi) widget değişmez. Cihaz kilitliyken düğme önce cihaz kilidinin açılmasını ister.
- Uygulama kilitliyse ve dokunma uygulamayı açtıysa uygulama hedefi kilit açılınca işaretler. Sayı hedefinin ayrıntısı da kilit açılınca açılır. Hedef silinmişse uygulama Bugün'de kalır. Kilit gecikmesi dolunca widget "Kenet'i aç" gösterir ve işaretlemez. Kilit ve gün değişimi mekaniği: [Mimari](architecture.md#widgetlar).
- Ayarlar ve Arama dışında bir sheet açıkken widget, Siri ve bildirim sayfayı değiştirmez. Sheet ve altındaki sayfa yerinde kalır. Ayarlar'ın ya da Arama'nın üstünde açılan ikinci sheet için de böyledir. Evet/hayır hedefi yine işaretlenir. Yalnız Ayarlar ya da Arama açıksa o sheet kapanır; sayı hedefi ardından açılır.
- Boş durum metni: "Hedeflerini görmek için Kenet'i aç." Veri yoksa, kasa erişilemezse ya da kilit gecikmesi dolduysa görünür. Günlük hedef yoksa widget "Günlük hedef yok" der.

## Başarı bildirimi

**Kullanıcı bir hedefi ya da görevi bitirince uygulama ne yapar.**

| Durum | Titreşim | Bildirim |
|---|---|---|
| Hedef tamamlandı | Başarı | Aşağıdaki sırada ilk uyan metin |
| Hedef miktarı arttı, hedef tamamlanmadı | Hafif | Yok |
| Görev bitti | Başarı | Günün son açık göreviyse "Bugünün görevleri bitti" |
| Kayıt geri alındı | Yok | Görünen bildirim kalkar |

| Sıra | Koşul | Metin |
|---|---|---|
| 1 | Günlük hedefin zinciri 7, 30, 100 ya da 365 gün oldu | "Okuma: 30 gün üst üste" |
| 2 | Zincir en az 7 günlük eski rekoru geçti; yalnız geçtiği gün | "Okuma: en uzun zincirin, 13 gün" |
| 3 | Bugün'ün saydığı günlük ve haftalık hedeflerin hepsi tamam | "Bugünün hedefleri tamam" |
| 4 | Devreden, bugünkü ve bugün yazılmış tarihsiz görevlerin sonuncusu bitti | "Bugünün görevleri bitti" |

- Bildirim sayfanın üst satırının başında 4 saniye durur ve kendiliğinden kapanır. Dokunuş onu hemen kapatır; altındaki öğeye geçmez.
- iPhone'da bildirim arama ve Ayarlar simgelerini örtmez. Erişilebilirlik yazı boylarında satırın tamamını kullanır. iPad ve Mac'te üstte ortada durur.
- Aynı bildirim aynı gün bir kez çıkar. Uygulama bu bilgiyi kasaya yazmaz; yeniden açılış listeyi sıfırlar.
- Yalnız uygulama ekranındaki başarılı yazma bildirim gösterir. Yükleme, eşitleme, Siri, widget ve konum kaydı göstermez. Geçmiş günün kaydı yalnız titreşir.
- Görev ayrıntısı, Günü kapat ve hedef ayrıntısı bildirimi kendi düğme satırlarının altında gösterir. VoiceOver metni duyurur.
- Görev panosunda kartı "Bitti" sütununa taşımak görevi bitirmekle, "Yapılacak" sütununa taşımak geri almakla aynıdır.
- 0,5 saniyeden sık gelen tamamlamalar tek titreşim verir.

## Yükleme durumları

**Ekranların sorgu yanıtı beklerken ve okuma hatasında ne çizdiği.**

| Durum | Ekran davranışı |
|---|---|
| İlk yanıt gelmedi | Ekran kendi bölümlerini ve boş durumu çizmez. Hedefler listesi ve gün ekranının takvim günleri de buna uyar. |
| Yeniden yükleme sürüyor | Ekran eski yanıtı tutar; gece yarısı yeniden kurulumda da. |
| Okuma hata verdi | Ekran son yanıtı tutar ve "Kasa okunamadı" bandını gösterir. Bant sonraki yanıtta kalkar. |
| Gün ekranı ve Günü kapat | Gün ekranı bölümleri gün ve görev yanıtı gelince çizer. Akşam hatırlatması akışı görev yanıtı gelmeden açmaz. |
| Proje adları | Mac kenar çubuğu yeni yanıt gelene kadar eski listeyi tutar. Kanban ve zaman çizelgesinde sütun görevlerinden önce görünmez. |

Sorgu kalıbı [Mimari](architecture.md#sorgu-kalıbı) belgesindedir.

## Boş durumlar

**Uygulama açılışta hangi kök ekranı gösterir.**

```mermaid
flowchart TD
    Acilis[Açılış] --> YerImi{Yer imi ya da varsayılan kasa var mı}
    YerImi -->|hayır| Tur{Tanıtım görüldü mü}
    Tur -->|hayır| Tanitim[Tanıtım]
    Tur -->|evet| Ilk[İlk açılış ekranı]
    Tanitim -->|Geç ya da Başla| Ilk
    YerImi -->|evet| Erisim{Klasör açılıyor mu}
    Erisim -->|hayır| Erisilemiyor[Kayıtlı kasaya erişilemiyor ekranı]
    Erisim -->|evet| Ana[Sekmeler ya da Mac penceresi]
```

**Boş bölüm biçimi:** bölüm boşsa ve boş durumu gösteriyorsa kartın içinde simge rozeti, tek cümle ve bir eylem durur. Cümle cezalandırmayan dildedir: "Bugün için görev yok. Bir görev ekle."

| Durum | Ekran |
|---|---|
| Tanıtım | Kayıtlı kasası olmayan yeni kurulumda, bir kez. Üç tam ekran sayfa; kasa seçiminden önce. Çizim içerik alanının en çok %55'i (erişilebilirlik boyutunda %28); metin hemen altında; düğmeler en altta. Ara sayfada "İleri" ve "Geç"; son sayfada yalnız "Başla". Bayrak cihazda; kasaya yazılmaz. Güncellemede mevcut kullanıcıya çıkmaz. Mac'te sekme şeridi yok; sayfa düğmeyle değişir. |
| Tanıtım: sayfalar | (1) Yaz, bağlansın: kapsülde bağlı "Deniz", çip, gün satırında olay. (2) Görevler ve hedefler: üç sütunlu Kanban kesiti ve 7 günlük zincir şeridi. (3) Kişi ve gün geçmişi: ad, takma ad, son görüşme, nokta şeridi; Graph'ta adlı düğümler. |
| Tanıtım: çizim | Her sayfada gerçek bileşenlerle kurgusal örnek (`QuickEntryCapsule`, `InkLinkedText`, `TagChip`, `InkEventRow`, `InkKanbanCard`, `HeatmapCell`, `GraphNodeShape`). Görsel dosya yok. Erişilebilirlik boyutunda çizim küçülür. |
| İlk açılış | Tek ekran. Üstte simge, "Kenet" ve ana değer cümlesi; seçenekler ekranın altındadır. En altta yeni kasanın yeri yazar. |
| İlk açılış: ana değer | "Kısa olay yaz; kişi ve konumlar kendiliğinden bağlanır. Günlerin senin klasöründe, düz Markdown olarak kalır." |
| İlk açılış: iCloud varsa | İlk ve birincil seçenek “iCloud’da sakla” düğmesidir; altında “iPhone, iPad ve Mac aynı klasörü paylaşır.” açıklaması durur. Sonra “Bu cihazda” ve metin bağlantısı “Var olan klasörü seç” gelir. |
| İlk açılış: iCloud yoksa | İlk seçenek ve açıklaması görünmez; “Bu cihazda” birincil düğme olur. |
| İlk açılış: inen kasa | Kapsayıcıdaki kasa başka cihazdan iniyorsa “iCloud’daki kasa açılıyor…” ilerlemesi görünür ve ekran bekler. Süre dolarsa hata satırı yeniden denemeyi söyler. |
| Yerel kasayı iCloud’a taşıma | Uygulama önce yerel kasayı açar ve indeksler. iCloud varsa ana ekranın üstünde bir kez sorar. Sheet ve sonucu [Ayarlar — Kasa](#ayarlar--kasa) bölümündeki taşımayla aynıdır. |
| iCloud kapalı | Kayıtlı tür iCloud ise “iCloud kapalı” ve erişim açıklaması gösterilir. Önce birincil “Yeniden dene”, sonra “Bu cihazda devam et”, ardından “Başka klasör seç” gelir. Sessizce yerel kasaya geçilmez; veri silinmez. iCloud yanıt verir ama Kenet klasörü yoksa ya da açılmıyorsa başlık “iCloud’daki kasaya erişilemiyor.” olur; düğmeler aynıdır. |
| İlk kasa | Kullanıcı kasayı açınca boş Bugün ekranında ipucu görünür: "Gününden bir an yaz; @ ile kişi ekle". İlk kişi ve konum yazarken oluşur. |
| Kayıtlı kasaya erişilemiyor | Yer imi var ama klasör açılmıyorsa ya da yer imi bozuksa sekmelerin yerine durum ekranı gelir. "Yeniden dene" ve "Başka klasör seç" düğmeleri durur. Yerel kasaya sessiz geçiş yoktur. |
| Boş gün | Kartta simge, suçlayıcı olmayan kısa metin. Hızlı giriş hazırdır. |
| Eski gün klasörü | Yazılabilir kasa `journal/` klasörünü kullanıyorsa ana pencerenin üstünde bilgi bandı durur: “Bu kasa gün dosyalarını eski journal klasöründe tutuyor.” Bantta “Taşı…” ve kapatma vardır. Kapatma ya da “Sonra” öneriyi kasa yeniden açılana kadar erteler. |
| Eski gün klasörü: onay | “Taşı…” onay uyarısı açar: “Gün dosyaları taşınsın mı?”, “Taşı” ve “Sonra”. Metin önce Kenet'i bütün cihazlarda güncellemeyi ister. Sonra `diary/` taşımasını, başlık ve `type` değişimini ve kırılan `[[journal/…]]` bağlantılarını söyler. |
| Eski gün klasörü: sonuç | Kapatılabilir bant taşınan sayıyı söyler: “12 gün dosyası diary klasörüne taşındı.” Kalan dosya varsa bant uyarı tonundadır, kalanı sayar ve ilk 5 adı yazar. Kural: [Eski adlar ve geçiş](vault-format.md#eski-adlar-ve-geçiş). |
| Kasa eşitlenirken | Eldeki içerik görünür. Yalnız iCloud kasasında ana pencerenin üstünde, içeriği aşağı iterek küçük ve sessiz bir gösterge eşitleme durumunu söyler: “3 dosya iCloud’dan iniyor.” ya da “2 gün kopyası birleştiriliyor.” Eşitleme bitince gösterge kalkar. |
| Kasa eşitlenirken: gösterge | Gösterge eşitlenen klasör bandının biçimindedir: bilgi tonunda `InfoBand`, kapatma düğmesi yok. Sistem isteği reddederse ya da düşürürse uygulama ön plana her dönüşte bekleyen dosyaları yeniden ister. |
| Kasa eşitlenirken: birleştirme sonucu | Gün kopyası birleştirmesi bitince aynı yerde kapatılabilir bant sonucu söyler: “7 gün kopyası birleştirildi.” Birleşmeyen kopya varsa bant uyarı tonundadır ve kopyanın Tanılama’da durduğunu söyler. |

## Var olan klasörü seçme

**Kasa hazırlığı akışı.**

| Konu | Davranış |
|---|---|
| Seçici | İlk açılışta ve Ayarlar'da aynı klasör seçici çalışır. |
| Rapor | Kasa yapısı eksikse rapor şunları gösterir: bulunan klasörler, Markdown dosya sayısı, gün dosyaları, kişi, konum ve hedef sayıları, eksik `type` alanları ve atlanan dosyalar. |
| Kökteki gün dosyaları | Rapor kökteki ve `daily/` altındaki gün dosyalarını bilgi olarak listeler. Uygulama bu dosyaları taşımaz. |
| Harf farkı | Rapor, standart klasör adının yalnız harf farkı olan biçimini ayrıca söyler, örneğin `Diary/`. Kullanıcı adı Obsidian'da düzeltir. Uygulama taşımaz ve yeniden adlandırmaz. |
| Teklifler | Eksik klasör ve şablonları oluşturma, eksik kasa ayarını yazma ve kişi ve konum türlerini ekleme. Her teklif ayrı onay kutusudur. Varsayılan açıktır. |
| Uygula | Sonrasında oluşan ve değişen dosya sayıları, atlanan ve hatalı yollar görünür. "Kasayı aç" indeksi hazırlar. |
| Atla | Dosyalara yazmadan indeksi açar. |
| Desteklenmeyen sürüm | Desteklenmeyen ya da okunamayan kasa sürümünde hazırlama kapalıdır. Uygulama kasayı salt okunur açar. |
| Eşitlenen klasör | Rapor yolun altında [eşitlenen klasör bandını](#eşitlenen-klasör-bandı) gösterir. |
| İlk indeksleme | Toplam dosya sayısıyla belirsiz ilerleme göstergesi görünür; neden [Mimari](architecture.md#tam-yeniden-üretim) belgesindedir. Bitince gerçek indeks sayıları Ayarlar → Tanılama'dadır. |

### Eşitlenen klasör bandı

| Konu | Davranış |
|---|---|
| Yer | Kasa eşitlenen bir klasördeyse yolun altında durur: Kasa hazırlığı raporu, İlk açılış (kasa açılırken), Ayarlar → Kasa (kalıcı). Tespit: [Mimari](architecture.md#eşitleme). |
| Metin | "Bu klasör {hizmet} ile eşitleniyor. Kenet dosyaları koordineli yazar; iki cihaz aynı günü düzenlerse gün kopyası oluşabilir ve kopya Tanılama'da görünür." |
| Hizmet adı | iCloud Drive, Dropbox, OneDrive ya da Google Drive. Bilinmeyen dosya sağlayıcısında "bir eşitleme hizmeti". |
| Ton | Bilgi tonu. Uyarı tonu yok, kapatma düğmesi yok, izin isteği yok. |

## İlgili belgeler

- [Tasarım dili](design.md)
- [Kasa biçimi](vault-format.md)
- [Mimari](architecture.md)
- [Yol haritası](roadmap.md)
- [Kararlar](decisions.md)
