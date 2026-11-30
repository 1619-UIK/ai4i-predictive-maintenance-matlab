# AI4I 2020 Kestirimci Bakım (MATLAB)

Bu depo, AI4I 2020 Predictive Maintenance veri seti (10.000 gözlem) üzerinde MATLAB kullanılarak yapılan fiziksel özellik türetme, arıza tiplerine göre çalışma rejimi incelemesi ve karar ağacı tabanlı arıza tahmini (MachineFailure) çalışmalarını içerir. Kestirimci bakım ve makine öğrenmesi iş akışlarını pekiştirmek amacıyla hazırlanmış kişisel bir portfolyo çalışmasıdır.

## Fiziksel Yaklaşım ve Özellik Mühendisliği

Ham sensör değerlerine ek olarak iki fiziksel değişken türetilmiştir:

- **Mekanik Şaft Gücü (`Power_W`):** Tork ve açısal hızdan hesaplanır (ω = 2πN/60, P = τ·ω).
- **Sıcaklık Farkı (`DeltaT_K`):** Proses sıcaklığı ile ortam sıcaklığı arasındaki farktır (ΔT = T_proses − T_hava).

## Dosya Yapısı ve İş Akışı

1. `1_arizalar_analiz.m`: Arıza tiplerini ve arızalı/sağlam durumlardaki fiziksel değişken davranışlarını inceler.
2. `2_gorsellestirme.m`: Arıza tipleri ile genel fiziksel ortalamaları iki panelli `subplot` grafiğinde karşılaştırır.
3. `3_veri_hazirligi.m`: `ai4i2020.csv` dosyasını okur, sütunları güvenli biçimde eşleştirir ve `Power_W` ile `DeltaT_K` özelliklerini tabloya ekler.
4. `4ariza_tahmin_modeli.m`: Classification Learner ile yapılandırılan, 5-fold cross-validation kullanan ve `fitctree` (`MaxNumSplits = 100`, `gdi`) ile model eğiten fonksiyonu içerir.

## Model Değerlendirmesi (Özet)

Dengesiz sınıf dağılımı nedeniyle yalnızca genel doğruluğa değil, arıza sınıfı (`1`) performansına da bakılmıştır. 5-fold cross-validation sonuçları:

- **Genel Doğruluk:** ~%98,7
- **Arıza Yakalama Oranı (TPR):** ~%77,9 (kaçırma oranı FNR ~%22,1)
- **Tahmin Kesinliği (PPV):** Arıza (`1`) tahminlerinde ~%83,5 (yanlış keşif oranı FDR ~%16,5)

## Kullanım

Veri hazırlığı tamamlandıktan sonra (`T` tablosunda `Power_W` ve `DeltaT_K` mevcutken):

```matlab
[trainedClassifier, validationAccuracy] = trainClassifier(T);
yTahmin = trainedClassifier.predictFcn(T);
```

## Sınırlamalar

- Veri seti sentetiktir ve arıza kuralları belli bir mantığa göre üretilmiştir. Bu yüzden sonuçlar gerçek fabrika verisindeki performansı yansıtmaz.
- Çalışma bir başlangıç projesidir. Model karşılaştırması ve hiperparametre ayarı ilerleyen aşamalarda eklenebilir.

## Yapay Zeka Desteği

Kod yazımında ve hata ayıklamada yapay zeka araçlarından destek alınmıştır. Çalışmanın kurgusu, analizi ve yorumu bana aittir.

## Veri Kaynağı

Bu çalışmada AI4I 2020 Predictive Maintenance Dataset (Matzka, S., 2020, UCI Machine Learning Repository) kullanılmıştır. Veri seti, ilgili kaynağın kullanım koşulları kapsamında akademik/öğrenme ve portfolyo amaçlı analizlerde referans gösterilerek değerlendirilmiştir. Ham veri dosyası (`ai4i2020.csv`) çalışma dizinine eklenerek çalıştırılır.
