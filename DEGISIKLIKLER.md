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
