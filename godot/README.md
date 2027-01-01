# Kuşların Savaşı — Godot 4

Bu klasör, ana Angry-Birds-GPT projesinin yanında duran Godot 4 tabanlı 3D prototiptir. Mevcut web oyunu ve Android/Windows sarmalayıcıları değiştirilmemiştir.

## Açma
1. Godot 4.3 veya daha yeni Godot 4.x sürümünü kurun.
2. Godot Project Manager'dan **Import** seçin.
3. Bu klasördeki `project.godot` dosyasını seçin.
4. Projeyi F6 değil F5 ile çalıştırın.

## Kontroller
Fare veya dokunmatik ekranda kuşu basılı tutup geriye çekin ve bırakın. Yeniden başlat / sonraki bölüm düğmeleri ekranın sağ altındadır.

## Android APK ve Windows EXE
Godot Editor içinden Project > Export bölümünde Android ve Windows Desktop preset'leri ekleyin. İlgili Godot export templates, Android SDK/JDK ve imzalama ayarları kurulmalıdır. Kaynak kodun GitHub'a yüklenmesi tek başına APK/EXE üretmez; dışa aktarma ortamı gerekir.

## İçerik
- 3D kamera, gökyüzü, ışık ve zemin
- Dokunmatik/fare ile kuş fırlatma
- RigidBody3D tabanlı fiziksel yapılar ve domuzlar
- Bölüm, puan ve atış arayüzü

Bu, geliştirmeye açık ilk Godot prototipidir; son kalite sürümünde özel 3D modeller, animasyonlar, sesler, parçacıklar, kayıt sistemi ve bölüm haritası eklenecektir.
