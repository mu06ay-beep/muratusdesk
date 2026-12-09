# MuratusDesk – İkinci aşama notları

## Önceki çalışma neden kesildi?
Ajanın 80 adımlık sınırı doldu. Sebep: çok sayıda dosya tek tek düzenlendi, ayrıca büyük çıktılar (uzun diff/workflow dökümleri) adım harcadı. Bu sefer toplu betiklerle (`work/scripts/*.py`) ilerlendi ve kalan işler tamamlandı.

## Sıradaki işler
1. **Derleme denemesi:** Windows'ta xmake ile `crossdesk` hedefini derleyip hataları gider (hiç derlenmedi).
2. **Yükleyiciyi dene:** NSIS ile paketle, sanal makinede kur/kaldır; servis ve kilit ekranı sağlayıcısı çalışıyor mu bak.
3. **Ses ve sanal monitör:** VB-CABLE/Amyuni çıkarıldı. Uygulama içinde bu özelliklerin menüleri/uyarıları hâlâ görünebilir (`vb_cable_setup.cpp`, `usbmmidd_virtual_display.cpp` derlemede duruyor). İstenirse arayüzden gizle.
4. **Kalan "crossdesk" adları:** Dosya/hedef adları (`crossdesk.exe`, `crossdesk_service.exe`, xmake hedefleri) bilerek değişmedi. İstenirse sonra topluca yeniden adlandır.
5. **Güncelleme sistemi:** Şu an kapalı. Kendi sunucundan güncelleme istenirse yeni adres ve imza anahtarı gerekir.
6. **İmzalama:** Yükleyici imzasız; Windows SmartScreen uyarı verebilir.
7. **Diğer platformlar:** Android/iOS/macOS/Linux sonraya bırakıldı; eski workflow dosyaları (`build-android.yml` vb.) hâlâ duruyor, istenirse sil.
8. **Lisans:** GPL-3.0 gereği kaynak kod ve telif notu korunmalı (`LICENSE` duruyor, yükleyicide telif satırı var).
