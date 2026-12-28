# Changelog

Biten işler, tarihe göre (en yenisi üstte).

## 2026-12-28

- Flutter 3.50 uyumu: şablonlar package:flutter/material.dart yerine material_ui paketini kullanıyor (CI bu uyarıyla durmuştu)

## 2026-12-27

- proje paketleri güncellendi (Dart SDK ^3.13.0, dio doğrudan bağımlılık oldu; build_runner 2.17'yi flutter_gen_runner engelliyor)
- route_map (discontinued) kaldırıldı, go_router'a geçildi (core ve page brick)
- Flutter 3.47 derleme hataları giderildi (error_interceptor: transformTimeout, theme.dart: services importu)
- core brick: proje adı snakeCase oldu ("My App" -> my_app)
- core brick: koda gömülü AES anahtarı kaldırıldı, AppStorage flutter_secure_storage kullanıyor (encrypt ve shared_preferences çıkarıldı)
- core brick hataları düzeltildi: dio hata eşlemesi, handleErrorWithSnackbar/showLoading (hata olursa null döner), çoklu görsel seçimi, sürüm kontrolü hatası, desteklenmeyen cihaz dili
- CI: GitHub Actions her push/PR'da ve haftalık olarak brick'lerden proje üretip build_runner, analyze ve testleri çalıştırıyor (yerelde: tool/verify_bricks.sh)
- test altyapısı: Environment.test kayıtları tamamlandı, core brick'e örnek unit/widget testleri eklendi
- core brick 0.2.0: kurulumda org, açıklama, platform, dil, ana renk ve font soruluyor; girdiler doğrulanıyor (pre_gen hook)
- post_gen hook: flutter create, pub get, gen-l10n ve build_runner otomatik çalışıyor, iOS dilleri Info.plist'e yazılıyor
- cli kurulumu gözden geçirildi: tek komutla çalışır proje üretiliyor, README kurulum adımları güncellendi
- state management kurulumda seçiliyor: change_notifier (varsayılan), riverpod, bloc; page brick projedekini kendisi algılıyor; CI üçünü de doğruluyor
- ui kurulum ekranı eklendi (setup_ui, `flutter_mason` komutu): tarayıcıda form, renk ve font önizlemesi, tek düğmeyle proje oluşturma
- lint/deprecation temizliği: göreli importlar, RadioGroup, withValues, toARGB32; üretilen projede analiz notu kalmadı, CI artık info notlarında da hata veriyor
- kullanılmayan bağımlılıklar çıkarıldı (cached_network_image, collection, pretty_dio_logger)
- repo temizliği: .DS_Store takipten çıktı, üretilen .gitignore pubspec.lock'u artık yok saymıyor
- core brick: LocalDataSource.clear() kayıtlı tüm değerleri siliyor
- core brick: tek platform seçilen projede flutter_launcher_icons çökmesi giderildi
- README'ler: brick README ve CHANGELOG'ları yazıldı, üretilen projeye kendi README'si eklendi, olmayan staging/flavor anlatımı kaldırıldı (readme/build.md)
- README.md baştan yazıldı (kurulum ekranı görseliyle)
- core brick: koda gömülü Türkçe metinler (bağlantı yok, güncelleme, ağ hataları) arb dosyalarına taşındı, her dilde test ediliyor
- core brick: lisans sayfasındaki gömülü "mahmuthanb" yazısı kaldırıldı
- lisans MIT olarak seçildi (kök klasör ve dört brick)
