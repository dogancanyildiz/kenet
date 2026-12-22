# Ajan kuralları

**Amaç:** Bu belge depoda çalışan her ajanın uyacağı kuralları tek kaynakta toplar.

**Kapsam:**
- Claude Code ve öteki CLI (komut satırı arayüzü) ajanları.
- Proje, belge, kod, git, sürüm, gizlilik ve onay kuralları.
- `CLAUDE.md` yalnız bu dosyayı içe aktarır; ayrı kural taşımaz.

## Proje özeti

| Konu | Değer |
|---|---|
| Ad | Kenet. Şema, hedef ve modül adları da `Kenet` taşır. Kasa biçimi gün klasörü için `diary/`, serbest yazı için `## Diary` kullanır. |
| Platform | iPhone, iPad ve Mac, SwiftUI |
| Ürün | Kişi ve konumları kendiliğinden bağlayan kısa olay günlüğü; görevler ve hedefler de içinde. Ayrıntı: `docs/product.md` |
| Gerçek kaynak | Obsidian uyumlu Markdown dosyaları |
| İndeks | SQLite |
| Kimlikler | Bundle `com.dogancanyildiz.kenet`, iCloud kapsayıcısı `iCloud.com.dogancanyildiz.kenet`, App Group `group.com.dogancanyildiz.kenet`. Üçü de kalıcıdır. |

Widget'lar ve paylaşım uzantısı veriyi App Group'tan okur. Kasa iCloud kapsayıcısında durabilir. Özelliklerin durumunu `docs/roadmap.md` tutar.

Klasörlerin işi ve bağımlılığı: [Modül düzeni](docs/architecture.md#modül-düzeni). Kurulum, test, CI ve dağıtım: [Geliştirme](docs/development.md).

## Başlangıç akışı

**Bir işe başlarken hangi belgeyi hangi durumda okuyacağını gösterir.**

```mermaid
flowchart TD
  A["İşe başla"] --> B["docs/roadmap.md: aktif aşamayı oku"]
  B --> C["Yalnız aktif aşamanın maddesinde çalış"]
  C --> D{"İş dosya okuyor ya da yazıyor mu?"}
  D -- Evet --> E["docs/vault-format.md belgesine uy"]
  D -- Hayır --> F{"Arayüz işi mi?"}
  E --> F
  F -- Evet --> G["docs/screens.md: neyin nerede olacağı"]
  G --> H["docs/design.md: nasıl görüneceği"]
  F -- Hayır --> I{"Test verisi ekliyor mu?"}
  H --> I
  I -- Evet --> J["docs/fixtures.md belgesine uy"]
  I -- Hayır --> O{"Derleme, test ya da dağıtım işi mi?"}
  J --> O
  O -- Evet --> P["docs/development.md adımlarını izle"]
  O -- Hayır --> K{"Mimari ya da gerekçe sorusu var mı?"}
  P --> K
  K -- Mimari --> L["docs/architecture.md"]
  K -- Gerekçe --> M["docs/decisions.md"]
  K -- Yok --> N["Çalış"]
  L --> N
  M --> N
```

`docs/screens.md` neyin nerede olacağını tarif eder, nasıl görüneceğini tarif etmez. Görünümü `docs/design.md` tarif eder.

## Serbest alanlar

| Alan | Senin kararın | Koşul |
|---|---|---|
| Kodun iç yapısı | Modül ve tip tasarımı, adlandırma, algoritmalar, veri yapıları, indeks şemasının ayrıntıları, performans iyileştirmeleri | Yok |
| Arayüz ayrıntıları | Görsel tasarım, yerleşim, animasyon, etkileşim, erişilebilirlik | `screens.md` bir taslaktır. Daha iyi bir çözüm görürsen uygula. Nedenini PR açıklamasına yaz. |
| Araç ve kütüphane seçimi | İşi belirgin biçimde iyileştiren bir bağımlılık | Gerekçesini PR açıklamasına yaz. |
| Test yaklaşımı | Zorunlu testlerin ötesinde neyi nasıl test edeceğin | Yok |

- Belgede hata, çelişki ya da daha iyi bir yol görürsen körü körüne uygulama.
- Sorunu söyle.
- Önerini yaz.
- Bir kuralın gerekçesi o durumda geçerli değilse gerekçenin neden geçmediğini belirt.

"Değişmez kurallar" dışındaki her şey senin kararındır. Belgeler neyi yapacağını ve hangi sınırı aşmayacağını söyler. Yöntemi sen seçersin. Belgeler de değişir.

## Değişmez kurallar

**Verinin yönünü gösterir: kullanıcı işlemi önce dosyaya, sonra indekse gider.**

```mermaid
flowchart LR
  K["Kullanıcı işlemi"] -->|"1. yaz"| M["Markdown dosyası: gerçek kaynak"]
  M -->|"2. güncelle"| S["SQLite: yalnız indeks"]
  M -.->|"indeks yoksa yeniden kur"| S
```

| Kural | Ayrıntı |
|---|---|
| **Markdown dosyalarını gerçek kaynak say.** | SQLite yalnız indekstir. Uygulama indeksi her an yalnız dosyalardan eksiksiz yeniden kurabilmeli. Dosyada olmayan bilgiyi indekste tutma. |
| **Önce dosyaya yaz. Sonra indeksi güncelle.** | Tersini yapma. |
| **Tanımadığın içeriğe dokunma.** | Uygulama bir dosyada yalnız kullanıcı işleminin hedeflediği satırı ya da alanı değiştirir. Uygulama dosyanın geri kalanını bayt düzeyinde korur. |
| **Core paketinde Apple çerçevesi kullanma.** | `Core` içinde SwiftUI, UIKit, AppKit, EventKit, CoreLocation, WidgetKit ya da iCloud API'si kullanma. `Core` yalnız Foundation ve SQLite katmanını kullanır. |
| **Format değişikliğini önce belgeye yaz.** | `docs/vault-format.md` belgesini güncellemeden ayrıştırıcı ya da yazıcı davranışını değiştirme. |
| **Sonraki aşamaların özelliklerini erken yazma.** | Aktif aşama bitmeden ileriki özellikleri ekleme. İleriki özellikleri kolaylaştıran tasarım tercihleri serbesttir. Proje bu tercihleri teşvik eder. |
| **Arayüz metnini koda gömme.** | String Catalog kullan: `App/Resources/Localizable.xcstrings`. Her anahtara Türkçe ve İngilizce çeviri yaz. |

Değişmez kurallar zevk değil, ürünün temel vaatleridir. Veri kullanıcınındır, hiçbir şey kaybolmaz, kullanıcı veriyi başka platforma taşıyabilir. CI (sürekli bütünleştirme) Core kuralını `.github/scripts/check-core-imports.sh` ile denetler. Yol haritası sonraki aşamanın bir dilimini açıkça aktif aşamayla birlikte yürütebilir. Birlikte yürüyen dilimleri `docs/roadmap.md` durum tablosu listeler.

## Belge kuralları

| Durum | Kural |
|---|---|
| Yeni bilgi | Önce mevcut belgelere bak. Bilgi bir belgeye aitse bilgiyi o belgeye ekle. Aynı konuyu iki yerde anlatma. |
| Mevcut belgelere sığmayan ayrı konu | `docs/` altında yeni belge aç. Yeni belgeyi `README.md` içindeki belge tablosuna ekle. Örnek konu: bir aşamanın ayrıntılı tanımı. |
| Belgenin yeri | Yeni belgeyi yalnız `docs/` altında aç. Kök dizine ya da kod klasörlerine `.md` dosyası koyma. |
| Rapor ve not | Rapor, denetim çıktısı, geçici plan ya da not dosyasını repoya koyma. |
| Yeni karar | `docs/decisions.md` karar tablosuna tek satır ekle. |
| Kapanan açık soru | Soruyu `docs/decisions.md` içinden sil. |
| Biten aşama maddesi | `docs/roadmap.md` içindeki kutuyu işaretle. |

**Doküman türleri.** Her `docs/` belgesinin tek türü ve cevapladığı tek soru vardır.

| Belge | Tür | Cevapladığı soru |
|---|---|---|
| `docs/roadmap.md` | Plan | Ne, ne zaman yapılır? |
| `docs/product.md` | Açıklama | Ürün nedir ve neden vardır? |
| `docs/screens.md` | Referans | Hangi öğe nerede durur ve ne yapar? |
| `docs/vault-format.md` | Referans | Dosyada ne nerede yazılır? |
| `docs/design.md` | Referans ve gerekçe | Arayüz nasıl görünür ve neden? |
| `docs/decisions.md` | Açıklama | Neden böyle karar verildi? |
| `docs/architecture.md` | Açıklama | Sistem nasıl çalışır? |
| `docs/development.md` | Nasıl yapılır | Yapı nasıl kurulur, sınanır ve dağıtılır? |
| `docs/fixtures.md` | Referans | Test verisi nedir ve nerededir? |

**Cümle ve biçim kuralları.** Bu kurallar `docs/`, `AGENTS.md` ve `README.md` için geçerlidir.

| Kural | Ayrıntı |
|---|---|
| Bir cümle, bir fikir | Cümle en çok 20 sözcüktür. |
| Etken çatı | Özneyi yaz: "Uygulama dosyayı yazar." |
| Emir kipi | Bir emir cümlesi tek adım söyler. |
| Sıra | Önce tablo ya da Mermaid gelir. Ardından en çok 3 kısa cümle gelir. |
| Sayı, tarih, kimlik, yol | Tabloda, listede ya da `kod` içinde yaz. |
| Belirsiz zarf | "Yakında", "genelde" yerine ölçü yaz: tarih, süre, sayı. |
| Doğrulanmamış bilgi | Başına "**Varsayım:**" yaz. |
| Değişiklik kaydı | Üç şey söyle: ne değişti, önceki değer, nasıl geri alınır. Karar tablosu ve şema sürümü notları bu kurala uyar. |
| Terim | `docs/design.md` "Terim sözlüğü" tablosundaki adı kullan. Yeni terimi önce tabloya ekle. |

Bu kuralları denetleyen betikler: [Denetim betikleri](docs/development.md#denetim-betikleri).

## Kod kuralları

| Konu | Kural |
|---|---|
| Dil | Swift'in güncel kararlı sürümünü ve SwiftUI'yi kullan. |
| Adlar | Kod, tip ve dosya adlarını İngilizce yaz. |
| Arayüz metni | Kullanıcıya görünen metni yerelleştir. |
| Ayrıştırıcı ve yazıcı testi | Her davranışı `Fixtures/` altında bir örnek Markdown dosyası ve beklenen çıktıyla test et. |
| Gidiş dönüş testi | Gidiş dönüş testini her zaman yaz. Uygulama bir dosyayı okur ve değiştirmeden yazarsa dosya birebir aynı kalmalı. |
| İndeks şeması | Şema değişirse şema sürümünü artır. Göç yazma. Uygulama eski indeksi siler ve dosyalardan yeniden kurar. |
| Belge biçim denetimi | `sh .github/scripts/check-docs.sh` komutunu çalıştır. |

`Fixtures/` dosyaları dilden bağımsızdır; ileride başka platformlar bu dosyaları yeniden kullanır. `project.yml` Swift 6 dil kipini ve tam eşzamanlılık denetimini açar; derleyici uyarıyı hata sayar. Arayüz testi hedefleri `minimal` eşzamanlılık denetimiyle derlenir. Kökteki `Shared/` klasörü yalnız Foundation ve `Core` kullanır.

## Git kuralları

### Dallar

**Her dalın kaynağını ve birleşme yolunu gösterir.**

| Dal | Açıldığı dal | Hedef | Birleştirme | Rol |
|---|---|---|---|---|
| `main` | Yok | Yok | Yok | Yalnız yayımlanan sürümler. Her birleştirme bir sürümdür. Ürünün aldığı sürüm; mağaza yapıları `main`'den gelir. |
| `dev` | `main` | `main` | Merge commit | Geliştirme dalı ve reponun varsayılan dalı. Derleme ve testler her zaman geçer. TestFlight yapıları `dev`'den gelir. |
| `feat/...`, `fix/...`, `docs/...`, `test/...`, `chore/...` | `dev` | `dev` | Squash | İş dalı |
| `hotfix/...` | `main` | `main` | `main`'e PR; sonra `main` `dev`'e merge commit ile döner | Acil düzeltme |

Hotfix sonrası `main` dalını `dev` dalına merge commit ile geri birleştir. Bu geri birleştirmede squash kullanma; squash iki dalın ortak geçmişini koparır. GitHub ruleset iki dalı da korur: PR ve yeşil `ci` denetimi zorunludur, force push ve dal silme kapalıdır.

### Akış

1. `dev`'den iş dalı aç.
2. Değişikliği yap.
3. PR'ı tek bir yol haritası maddesiyle sınırla.
4. `dev`'e PR aç.
5. PR'ı squash ile birleştir.
6. Karar ya da format değiştiren PR'da ilgili belgeyi aynı PR içinde güncelle.

### Sürüm

Dal ve sürüm şemaları ile sürüm geçmişi: [Dal ve sürüm akışı](docs/development.md#dal-ve-sürüm-akışı).

| Durum | Numara | Örnek |
|---|---|---|
| `v1.0.0` sonrası | SemVer: `1.<özellik>.<yama>` | Düzeltme `v1.0.1`; yeni özellik `v1.1.0` |
| Ana sürüm | `<ana>.0.0` | Kasa formatı geriye uyumsuz değişirse `v2.0.0` |

- Sürüm numarasını kök dizindeki `VERSION` dosyasında tut: tek satır, `X.Y.Z`.
- Yapı numarasını elle yazma; derleme üretir. Anlatım: `docs/development.md`, "Yapı numarası".
- Mağazaya yükleyeceğin yapıyı commit'lenmiş bir `dev` ya da `main` durumundan arşivle.
- Sürümü `dev`'den `main`'e bir PR ile kes.
- `VERSION`'ı önce `dev`'e açılan bir PR'la yükselt.
- Sonra `dev`'i `main`'e sürüm PR'ıyla getir.
- Sürüm PR'ını squash ile değil, merge commit ile birleştir.
- Sürüm kesme kararını kullanıcıya bırak.
- `main`'e yalnız kullanıcının istediği sürüm PR'ını aç.
- `main`'e birleştirme yapma; sürüm PR'ını kullanıcı birleştirir.
- Sürüm PR'ını yalnız kullanıcı isteyince hazırla.

Xcode projesi ve iş akışları sürüm numarasını `VERSION` dosyasından okur. `main`'e birleştirme `.github/workflows/release.yml` iş akışını başlatır; kararı `.github/scripts/release.sh` verir.

### Commit

| Kural | Örnek |
|---|---|
| Conventional Commits öneklerini kullan. | `feat:`, `fix:`, `docs:`, `test:`, `refactor:`, `chore:` |
| Öneki İngilizce, açıklamayı Türkçe yaz. | `feat: olay satırı ayrıştırıcısı` |
| Commit'i küçük ve tek amaçlı tut. | Bir commit, bir değişiklik |
| Commit mesajına ve PR açıklamasına yapay zeka imzası ekleme. | `Co-Authored-By`, "Generated with" ve benzeri satırlar |

İmza yasağı hangi ajan çalışırsa çalışsın geçerlidir.

### Yasaklar

- `main` ve `dev` dallarına doğrudan push yapma.
- Her değişikliği PR ile getir.
- Force push yapma.
- Testler geçmeden birleştirme yapma.

## Gizlilik

- Repo herkese açıktır.
- Gerçek kişilere, konumlara ya da kişisel günlüğe ait veriyi repoya koyma.
- `Fixtures/` altındaki örnek kasayı tamamen kurgusal adlarla yaz.
- Gerçek takım kimliğini repoya koyma.

Takım kimliği `Config/Local.xcconfig` dosyasında durur; git bu dosyayı izlemez. CI belgelerdeki takım kimliğini `.github/scripts/check-team-id.sh` ile arar.

## Onay gerektiren işler

| İş | Örnek |
|---|---|
| Kendi oluşturmadığın dosya ya da klasörü silmek | Yok |
| Dosya ya da klasörleri toplu yeniden adlandırmak | Yok |
| Uygulamanın ana gezinme düzenini değiştirmek | Sekme yapısı |
| Kasa formatını geriye uyumsuz değiştirmek | Yok |
| Sonradan değiştirmesi zor değerleri belirlemek | Bundle kimliği, iCloud kapsayıcı kimliği, App Group kimliği |

Tablodaki bir işi yapmadan önce dur. Kullanıcıya sor. Kimlikler karara bağlandı; değerler "Proje özeti" tablosundadır.
