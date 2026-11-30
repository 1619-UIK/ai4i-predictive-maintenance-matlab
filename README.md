# AI4I 2020 Kestirimci Bakım (MATLAB)

Bu depo, **AI4I 2020 Predictive Maintenance** veri seti (10.000 gözlem) üzerinde MATLAB kullanılarak yapılan fiziksel özellik türetme, arıza tiplerine göre çalışma rejimi incelemesi ve karar ağacı tabanlı arıza tahmini (`MachineFailure`) çalışmalarını içerir.

## Fiziksel Yaklaşım ve Özellik Mühendisliği
Ham sensör değerlerine ek olarak iki fiziksel değişken türetilmiştir:
- **Mekanik Şaft Gücü (`Power_W`)**: Tork ve açısal hızdan hesaplanır ($\omega = 2\pi N / 60$, $P = \tau \cdot \omega$).
- **Sıcaklık Farkı (`DeltaT_K`)**: Proses sıcaklığı ile ortam sıcaklığı arasındaki farktır ($\Delta T = T_{\text{proses}} - T_{\text{hava}}$).

## Dosya Yapısı ve İş Akışı
1. **`1_arizalar_analiz.m`**: Arıza tiplerini ve arızalı/sağlam durumlardaki fiziksel değişken davranışlarını inceler.
2. **`2_gorsellestirme.m`**: Arıza tipleri ile genel fiziksel ortalamaları iki panelli `subplot` grafiğinde karşılaştırır.
3. **`3_veri_hazirligi.m`**: `ai4i2020.csv` dosyasını okur, sütunları güvenli biçimde eşleştirir ve `Power_W` ile `DeltaT_K` özelliklerini tabloya ekler.
4. **`4_ariza_tahmin_modeli.m`** *(veya `ariza_tahmin_modeli.m`)*: Classification Learner ile yapılandırılan, 5-fold cross-validation kullanan ve `fitctree` (`MaxNumSplits = 100`, `gdi`) ile model eğiten fonksiyonu içerir.

## Model Değerlendirmesi (Özet)
Dengesiz sınıf dağılımı nedeniyle yalnızca genel doğruluğa değil, arıza sınıfı (`1`) performansına da bakılmıştır:
- **Genel Doğruluk (5-fold CV):** ~%98.7
- **Arıza Yakalama Oranı (TPR):** ~%77.9 (kaçırma oranı FNR ~%22.1)
- **Tahmin Kesinliği (PPV):** Arıza (`1`) tahminlerinde ~%83.5 (yanlış keşif oranı FDR ~%16.5)

## Kullanım
Veri hazırlığı tamamlandıktan sonra (`T` tablosunda `Power_W` ve `DeltaT_K` mevcutken):

```matlab
[trainedClassifier, validationAccuracy] = trainClassifier(T);
yTahmin = trainedClassifier.predictFcn(T);

## Not ve Geliştirme Süreci
Bu çalışma, kestirimci bakım ve makine öğrenmesi iş akışlarını öğrenme ve portfolyo amacıyla hazırlanmıştır. Veri analizi, fiziksel özellik türetme (`Power_W`, `DeltaT_K`) ve model sonuçlarının yorumlanması mühendislik mantığıyla kurgulanmış; kod yazımı, görselleştirme ve dokümantasyon adımlarında yapay zekâ desteğinden yararlanılmıştır.
