# MuratusDesk – Değişiklikler (1. aşama, yalnızca Windows)

Temel: CrossDesk (kunkundi/crossdesk, dal `dev`), GPL-3.0. Hiçbir şey GitHub'a gönderilmedi, hiçbir program kurulmadı, **derleme çalıştırılmadı**.

## Yapılanlar
1. **Ad:** Görünen ad, pencere/servis/kayıt defteri/veri klasörü adları, sürüm bilgisi (.rc/.manifest) ve yerelleştirme (`localization/catalog.json`) CrossDesk → MuratusDesk oldu. Dosya adları (`crossdesk.exe` vb.) derleme sistemi bozulmasın diye aynı kaldı; yükleyici bunları `MuratusDesk.exe` olarak kuruyor.
2. **Varsayılan sunucu:** `192.168.178.48:9099` (`config_center.h`).
3. **Dış çağrılar kapalı:** crossdesk.cn'e giden duyuru ve güncelleme denetimi devre dışı (`version_checker`, `update_checker`). `apps/desktop` içinde `crossdesk.cn` kalmadı (yalnız açıklama satırları).
4. **Sponsor şeridi** ve sponsor simgeleri silindi.
5. **Tema:** Slint renkleri tasarıma çevrildi — zemin `#0D111B`, panel `#131824`, vurgu `#FF6E32` / `#FFC85A`, durdur `#E5484D`, bağlı `#3DDC97`.
6. **Logo:** `crossdesk.ico`, `apps/mcp/ui/assets` ve `plugins/crossdesk/logo.png` verilen logoyla değişti; `docs/images/muratusdesk-logo.png` eklendi.
7. **NSIS (`nsis_script.nsi`):** VB-CABLE ve Amyuni sanal monitör sürücüsü kurulumu/kaldırması çıkarıldı; sürücü dosyaları ve `VBCABLE_Driver_Pack46.zip` depodan silindi; `xmake` ve `pkg.ps1` buna göre düzeltildi. Yükleyici Türkçe (+İngilizce). Çıktı adı `muratusdesk-win-x64-<sürüm>.exe`. Kilit ekranı sağlayıcısı yeni kimlik (CLSID) ve `muratusdesk_unlock.dll` kullanıyor; kurulu bir CrossDesk ile çakışmaz.
8. **`build.yml`:** Sadece Windows x64, sadece elle başlatma (`workflow_dispatch`). Linux, macOS, iOS, Android, Harmony, imzalama (SignPath) ve release işleri silindi.
9. **`apps/mcp`:** Başlık/açıklama ve logo MuratusDesk oldu. Paket kimliği (`@chunkdash/crossdesk-mcp`, `crossdesk-mcp`) betiklere bağlı olduğu için bilerek değişmedi.

## Dokunulmayanlar
Android, iOS, macOS, Linux, Harmony, CLI klasörleri: değişiklik yok (git ile doğrulandı: 0 dosya). Not: önceki çalışmada `apps/desktop/resources/linux/*.png` simgeleri logoyla değişmişti; istenmediği için olduğu gibi bırakıldı. Diğer `.github/workflows/*.yml` dosyaları da duruyor (yalnız `build.yml` değişti).

## Doğrulanamadı
- Proje derlenmedi (xmake/Slint/NSIS bu makinede çalıştırılmadı); derleme hatası çıkabilir.
- Yükleyici çalıştırılmadı; NSIS söz dizimi yalnızca gözle denetlendi.
- `build.yml` GitHub'da çalıştırılmadı; sürüm tarihi için saat dilimi `Europe/Istanbul` ayarlandı.
- Sunucu `192.168.178.48:9099`'da gerçekten yanıt veriyor mu: denenmedi.
- Renklerin ekranda göründüğü hâl: görsel kontrol yapılmadı.


## Türkçe/Almanca dil

**Bulgu:** Türkçe (`tr`) ve Almanca (`de`) zaten sistemde var. `localization/catalog.json` 12 dil ve 1210 anahtar içeriyor; tr ve de için 1210 anahtarın tamamı çevrilmiş (Çince karakter kalmamış, boş çeviri yok). Masaüstü çeviri tablosu (`localization_data.h`) katalogla birebir aynı (kontrol edildi). Ayarlardaki dil listesinde "Deutsch" ve "Türkçe" var, ayrıca "Sistemi izle" seçeneği.

**Varsayılan dil nasıl seçiliyor:** Yeni kurulumda ayar "sistemi izle"dir (`ConfigCenter::language_ = SYSTEM`). Windows'ta `GetUserPreferredUILanguages` listesindeki ilk desteklenen dil alınır: tr-* ise Türkçe, de-* ise Almanca, listede hiçbir desteklenen dil yoksa İngilizce. Çince yalnızca sistem listesinde zh varsa seçilir. Kullanıcı ayarlardan elle dil seçerse o geçerlidir.

**Bu çalışmada değişen:**
- `localization/generate.py`: iOS izin metni anahtarları katalogdaki "MuratusDesk" adına uyduruldu (önceden `--check` KeyError ile çöküyordu).
- Katalog ve arayüz koduna dokunulmadı; tr/de zaten eksiksizdi.

**Hâlâ Çince/İngilizce kalabilecek yerler (yalnız zh/en sabit yazılmış, upstream tasarımı):**
- `file_browser.slint` ve `file_browser_window.cpp` (dosya aktarım penceresi): Çince değilse İngilizce gösterir.
- `connection_runtime.cpp`, `unlock_runtime.cpp`, `gui_application.cpp` içindeki bazı hata iletileri (grup adı hataları, bağlantı zaman aşımı, kilit açma notları) kaynak kodda Çince; yalnızca bir kısmı çeviri tablosundan geçer.
- `privacy_cover_renderer.cpp`: gizlilik ekranındaki " MuratusDesk 远程控制中" yazısı sabit Çince.
- `server_window.slint`: varsayılan Çince, çalışma sırasında çeviriyle değiştirilir.

**Doğrulanamadı:** Derleme yapılmadı. Arayüzün neden Çince açıldığı kaynak kodda bulunamadı (algılama mantığı doğru görünüyor); derlemeden sonra ayarlardan dil seçilerek denenmeli. Windows'taki sistem dil listesi karışıksa ilk sıradaki desteklenen dil kazanır.


## Ses ve dil düzeltmesi

### Ses / sanal sürücüler (VB-CABLE, usbmmidd, Amyuni)
Sorun: Taşınabilir sürümde uzaktan biri "mikrofon paylaş" isteyince program kendiliğinden VB-CABLE'ı kuruyor ve etkinleştiriyordu; ayrıca bağlantı sırasında varsayılan kayıt cihazını değiştiriyordu.

Yapılanlar (hepsi yalnızca apps/desktop altında):
- `vb_cable_setup.cpp`: tamamen boşaltıldı. Hiçbir kurulum çalıştırmıyor, PowerShell açmıyor, sürücüye dokunmuyor.
- `session_microphone_defaults.cpp`: tamamen boşaltıldı. Windows varsayılan ses cihazını (çıkış ya da giriş) değiştiren kod (IPolicyConfig / SetDefaultEndpoint) kaldırıldı. Kodda artık başka hiçbir yerde bu çağrı yok.
- `microphone_runtime.cpp`: gelen mikrofon isteği her zaman "kullanılamıyor" diye reddediliyor; kurulum başlatan işlev etkisiz.
- `usbmmidd_virtual_display.cpp`: sürücü paketi hiç bulunmuyor, kurulum ve takma işlevleri hata döndürüyor (sanal monitör sürücüsü kurulamaz).
- `main.cpp`: `--install-audio-driver` / `--install-display-driver` komutları artık hiçbir şey kurmuyor.
- `session_device_manager.cpp`: sistem sesi yakalama (ses akışı) kapalı; yerel ses de susturulmuyor.
- Arayüz: ayarlardaki VB-CABLE satırı gizlendi, akış penceresindeki mikrofon düğmesi gizlendi.
- `install_vb_cable.ps1` silindi, `.rc` dosyalarından ve `xmake/targets.lua`'dan bağlantıları çıkarıldı.
- Yükleyici (NSIS) ve paketleme betiği önceki aşamada zaten sürücüsüz yapılmıştı.

### Dil
- Windows dil listesi okuma kodu (`system_language.h`) doğru: tr→Türkçe, de→Almanca, bilinmeyen→İngilizce; Çince yalnızca zh ise.
- Dosya aktarım penceresi (`file_browser.slint`) yalnızca Çince/İngilizce biliyordu; Türkçe ve Almanca için İngilizce gösteriyordu. Bu aşamada Türkçe/Almanca eklendi (aşağıdaki "dil ayrıntısı" bölümüne bakın).

### Doğrulanamayanlar
- Derleme yapılmadı (yerel derleme yok); değişiklikler yalnızca okunarak kontrol edildi. GitHub derlemesi sonucu bekleniyor.
- Taşınabilir sürümün neden ilk açılışta Çince geldiği kesin olarak kanıtlanamadı (programı çalıştıramadım).

### Dil ayrıntısı (bu aşamada eklenenler)
- Dosya aktarım penceresi: tüm yazılar (başlıklar, düğmeler, durum ve hata iletileri, "N seçili" gibi sayılı metinler) Türkçe ve Almanca olarak eklendi. Önceden yalnız Çince/İngilizce vardı. Tablo `file_browser_window.cpp` içinde ve `file_browser.slint` içindeki `FbText.pick` ile bağlı.
- Gizlilik (karartma) ekranındaki "远程控制中" yazısı artık Windows dil ayarına göre: Türkçe "uzaktan kontrol ediliyor", Almanca "Fernsteuerung aktiv", Çince Windows'ta Çince, diğerlerinde İngilizce. (Uygulamanın kendi dil ayarını değil, Windows ekran dilini izler.)
- Ana arayüz: Slint'teki tüm Çince yazıların çeviri tablosunda karşılığı var (betikle kontrol edildi). Eksik kalan yalnızca cihaz sayısı yazıları (zaten her dil için kodlu) ve sunucu penceresi başlığı (kodla dolduruluyor).
- Çince açılmanın nedeni: kodda varsayılan dil "sistemi izle" ve algılama doğru görünüyor; kesin neden kanıtlanamadı. En olası açıklama: arayüz dosyalarındaki yazıların varsayılanı Çince ve çeviri, pencere açıldıktan sonra uygulanıyor; ayrıca dosya aktarım penceresi Türkçe/Almanca'yı hiç bilmiyordu. Derleme sonrası denenmeli.
- Doğrulanamayan: Slint arayüz dosyası ve C++ değişiklikleri derlenmedi; sözdizimi hatası olursa GitHub derlemesi hata verir.

## Dil: Çince açılış hatası, dil seçici, güncelleme notları (3. tur)

### Çince açılışın GERÇEK sebebi (bulundu)
`SettingsManager::Load()` (apps/desktop/src/gui/features/settings/settings_manager.cpp), ayar/önbellek dosyası olmayan **ilk açılışta** dili okumadan `return -1` ile erken çıkıyordu. Dilin okunduğu satır (`language_button_value_ = config_center_->GetLanguage()`) bu çıkıştan sonraydı. `language_button_value_` ise başlangıçta `0` idi (`runtime_state.h`); 0 = Çince. Yani temiz/taşınabilir kurulumda ayar dosyası olmadığı için sistem dili hiç devreye girmiyor, program Çince açılıyordu. (Ayarlar penceresindeki dil kutusu da aynı değerden dolduğu için orada da 简体中文 görünüyordu; Tamam'a basılırsa Çince kalıcı kaydedilirdi.)

### Çözüm
- `Load()` başında dil artık hemen okunuyor; ilk açılışta da geçerli. Başlangıç değerleri de Çince (0) yerine "sistemi izle" (12) yapıldı (`runtime_state.h`).
- Yeni kural (`system_language.h`): Windows dil listesindeki ilk Türkçe → Türkçe, Almanca → Almanca, Çince → Çince, İngilizce → İngilizce. Başka hiçbir dil otomatik seçilmez; hiçbiri yoksa **İngilizce**. Çince yalnızca Windows'ta Çince varsa gelir. Elle seçim her zaman önceliklidir.
- **Üstte dil seçici:** Ana pencerenin üst çubuğunda (menü düğmesinin solunda) açılır liste: Türkçe, Deutsch, English, 简体中文. Seçince tüm yazılar bir sonraki karede değişir ve `config.ini`'ye kaydedilir; Ayarlar'a girmek gerekmez. Ayarlar > Dil listesi de aynı seçimi gösterir. (Slint: `main_window.slint` `language-switch`; C++: `gui_application.cpp` `on_top_language_selected`.)
- **Güncelleme notları (更新内容) penceresi:** Pencere başlığı ve içeriği artık seçili dile uyuyor. Eski içerik CrossDesk'in Çince/çok dilli notlarıydı; `apps/desktop/resources/release-notes.json` MuratusDesk için yeniden yazıldı (Türkçe, Deutsch, English, 简体中文; diğer diller İngilizceye düşer). Pencere sürüm başına bir kez gösterilir.
- Dokunulmayanlar: turuncu görünüm, logo, VB-CABLE/sanal sürücü kapatmaları, sunucu ayarları (192.168.178.48:9099).

### Notlar / doğrulama
- Eski bir `config.ini` içinde daha önce Çince kaydedilmişse (`language=0`) o geçerli olur; üstteki seçiciden Türkçe/Deutsch seçmek yeterli.
- Slint/C++ değişiklikleri yalnızca GitHub Actions derlemesiyle doğrulanır (yerelde derleme yok); sonuç raporda belirtilir.

## 4. tur: Üst çubukta TR / DE / EN düğmeleri
Açılır liste yerine üç küçük düğme kondu (TR, DE, EN; menü düğmesinin solunda). Tek tıkla dil değişir ve config.ini'ye kaydedilir; seçili dil turuncu görünür. Çince seçeneği yalnızca Ayarlar  kaldı. Kaynak: main_window.slint (language-switch, language-de-button, language-en-button); C++ tarafı değişmedi (on_top_language_selected).


## 5. tur: Tek tıkla kurulum (MuratusDesk-Kurulum.exe)
- **Varsayılan sunucu:** Yeni kurulumda (config.ini yokken) sunucu omeerver.tail651f80.ts.net, port 8443, kendi sunucu modu açık. Bu adres Tailscale Funnel (herkese açık HTTPS/WSS); karşı tarafta Tailscale gerekmez. Dosyalar: config_center.h, runtime_state.h. Daha önce kaydedilmiş config.ini'ler aynen korunur. Dil: sistem dilini izleme (TR/DE/EN, diğerleri İngilizce) aynı.
- **Tek tık yükleyici:** NSIS yükleyicisinde karşılama, klasör seçme ve bitiş sayfaları kaldırıldı. Çift tık, Windows izin sorusu (Evet), kurulum çubuğu, kısayol (masaüstü + başlat menüsü) ve program kendiliğinden açılır. Yönetici izni servis kaydı için gereklidir (tek bir Evet).
- **Ad:** GitHub Actions ayrıca MuratusDesk-Kurulum adlı çıktı (MuratusDesk-Kurulum.exe) üretir; build.yml'e adım eklendi.
- **TURN/relay** ayarları değişmedi (relay dışarıdan henüz erişilebilir değil, sonraki iş).

