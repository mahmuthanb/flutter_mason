# CLAUDE.md

## Test hesapları (DevDash)

- Uygulamada giriş / hesap varsa (kullanıcı girişi, admin paneli, API anahtarıyla giriş vb.), localde ve canlıda kullanılan **test hesapları** proje kökündeki `TEST_ACCOUNTS.md` dosyasında tutulur. Giriş yoksa bu dosya oluşturulmaz.
- `TEST_ACCOUNTS.md` şifre içerir: `.gitignore`'dadır ve asla commit edilmez. İçindeki bilgiler koda, commit mesajına, README'ye, `TODO.md` / `CHANGELOG.md`'ye ya da loglara kopyalanmaz.
- Biçim: `## Local` ve `## Canlı` başlıkları ortamlardır (gerekirse `## Staging` gibi yenisi eklenir). Her hesap bir madde, ayrıntıları girintili `anahtar: değer` satırlarıdır:

  ```
  ## Local

  - Admin
    kullanıcı: admin@example.com
    şifre: gizli123
    url: http://localhost:3000/admin
    not: tüm yetkiler, seed ile oluşur
  ```

- **Aynı turda güncelle:** bir test hesabı oluşturduğunda (seed, kayıt akışı, admin paneli), şifresini / rolünü değiştirdiğinde, sildiğinde ya da kodda (seed, fixture, test) listede olmayan bir test hesabı fark ettiğinde. Dosya yoksa bu biçimde oluştur ve `.gitignore`'da olduğunu doğrula.
- Giriş gerektiren bir şeyi denerken önce bu dosyaya bak; yenisini açmak yerine var olan hesabı kullan.
- Buraya yalnızca test hesapları girer; gerçek kullanıcıların ya da müşterilerin bilgileri yazılmaz.
- Kullanıcı test hesaplarını sorduğunda bu dosyadaki listeyi ortamlara göre göster.

## Commit düzeni (DevDash)

- Commitler DevDash'in **Commitler** ekranından atılır. Kullanıcı açıkça istemedikçe `git commit` / `git push` çalıştırma.
- Bir iş (ya da kendi başına anlamlı bir parçası) bittiğinde, aynı turda bir **commit önerisi** bırak; DevDash onu "hazır" olarak listeler:

  ```
  "$HOME/Documents/GitHub/devdash/bin/devdash-commit.sh" propose yol/dosya1 yol/dosya2 <<'EOF'
  Kısa başlık (en fazla ~72 karakter)

  Ne yapıldı, neden; etkilenen dosyalar.
  EOF
  ```

- Bir öneri = tek mantıksal değişiklik. İlgisiz dosyaları aynı öneriye koyma; aynı dosyalar için yeniden öneri bırakırsan eskisinin yerini alır. `list` ile mevcut önerileri görürsün.
- Mesaj: projenin commit diline ve biçimine uy (`git log --oneline -10`). Gövdede ne yapıldı, neden, hangi dosyalar. `Co-Authored-By` satırı yazma.
- Yarım iş için öneri bırakma; neyde kalındığını `TODO.md`'ye not düş.
- Repoya girmemesi gerekenleri (`.env`, anahtarlar, `TEST_ACCOUNTS.md`, build çıktıları, büyük arşivler) öneriye koyma; gerekiyorsa `.gitignore`'a ekle.
- Hedef: gün sonunda commitlenmemiş değişiklik kalmaması. DevDash bekleyenleri ekranda ve Telegram'da gün sonu raporunda gösterir.

## Görev takibi (DevDash)

- Yapılacaklar `TODO.md` içinde. `##` başlıkları kolonlardır (ör. Devam Eden, Sıradaki, Backlog); maddeler `- [ ] metin`, devam edenler `- [~] metin`. Maddenin altındaki girintili satırlar notlarıdır.
- **İşe başlarken**, koda dokunmadan önce: maddeyi notlarıyla birlikte `## Devam Eden` başlığının altına taşı ve işaretini `[~]` yap. Böyle bir kolon yoksa maddeyi yerinde bırakıp sadece işaretini `[~]` yap. Aynı anda yalnızca gerçekten üzerinde çalışılan maddeler `[~]` olsun.
- **İş yarım kalırsa** (oturum biter, başka işe geçilir) maddeyi `[~]` bırak ve neyde kalındığını maddenin altına girintili bir not olarak ekle.
- **Bitirdiğinde** maddeyi `TODO.md`'den sil ve `CHANGELOG.md`'de bugünün `## YYYY-MM-DD` başlığının altına `- metin` olarak ekle (başlık yoksa ilk `##` başlığının üstüne oluştur; dosyada `## [Unreleased]` varsa oraya ekle).
- Çalışırken yeni bir iş fark edersen `TODO.md`'ye uygun kolona ekle. Var olan maddelerin metnini gerekmedikçe değiştirme.
