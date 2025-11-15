# 🪴 2D Plant Sim (Bitki Yetiştirme Simülasyonu)

Bu proje, Godot Engine (GDScript) kullanılarak geliştirilmiş, basit bir 2D tarla ve bitki yetiştirme simülasyon oyunudur. Oyuncular, tarlalarına rastgele gelen tohumları ekerek, su ve sıcaklık gibi parametreleri yönetir ve bitkileri hasat ederek skor (para) kazanır.

---

## 🎯 Temel Özellikler

* **3x3 Grid Tabanlı Oynanış:** Bitki ekimi için 9 adet yetiştirme karesi.
* **Dinamik Büyüme Döngüsü:** Bitkiler, gerçek zamanlı olarak ve bakım (su/sıcaklık) kalitesine bağlı olarak büyür.
* **3 Aşamalı Görselleştirme:** Her bitki (Domates, Üzüm, Kabak vb.) Fide, Gelişim ve Meyve aşamaları ile görselleştirilir.
* **HUD Kontrolü:** Tarlaya tıklanarak açılan arayüz üzerinden sulama ve sıcaklık ayarı yapılır.
* **Hasat ve Skorlama:** Olgunlaşan bitkiler hasat edilerek skora (paraya) dönüştürülür.

---

## 🛠️ Teknolojiler ve Kurulum

### Gereksinimler

* **Oyun Motoru:** Godot Engine 4.x (4.5.1 Stable önerilir.)

### Yerel Kurulum

Projeyi kendi bilgisayarınızda çalıştırmak için aşağıdaki adımları izleyin:

1.  **Depoyu Klonlayın:**
    ```bash
    git clone [https://github.com/vamcar/2D-Plant-Sim.git](https://github.com/vamcar/2D-Plant-Sim.git)
    ```

2.  **Godot'ta Açın:** Godot Engine'i açın ve "İçe Aktar" (Import) seçeneği ile bu klasörü seçerek projeyi motorunuza ekleyin.

3.  **Başlatın:** Projeyi açın ve F5 tuşuna basarak oyunu çalıştırın.

---

## 📄 Katkıda Bulunma (Contribution)

Geliştirmeye katkıda bulunmak isterseniz, lütfen değişikliklerinizi ayrı bir `branch` (dal) üzerinde yapın ve bir **Pull Request (Çekme İsteği)** gönderin.

---

## 💡 Proje Veri Yapıları

Oyun verileri, Godot'un **Resource** sistemi (`.tres` dosyaları) kullanılarak yönetilir:

* `PlantData.gd`: Bitki adı, büyüme süresi, su ihtiyacı (`water_need`), ideal sıcaklık (`ideal_temp`) ve hasat değeri (`harvest_value`) gibi tüm özellikleri tutar.
* `uzum.tres`, `domates.tres`, vb.: Her bitki türünün spesifik verilerini içerir.
