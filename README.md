# FPGA Tabanlı Otonom Sumo Robot Kontrol Sistemi

Bu proje, Gowin (Tang Nano 9K) FPGA geliştirme kartı üzerinde Verilog HDL kullanılarak tasarlanmış tam otonom bir sumo robot kontrol donanımıdır. Sistem; MZ80 kızılötesi sensörlerinden gelen verileri işleyerek rakibin konumunu algılar, dinamik PWM kontrolü ile motor hızlarını ayarlar ve rakip görüş açısından çıktığında "son konum hafızası" (state memory) kullanarak arama algoritmasını sürdürür.

## 🚀 Projenin Temel Donanım Özellikleri

- **Dinamik PWM Hız Kontrolü (Duty Cycle):** Motor sürücüsüne gönderilen sinyaller için özel bir PWM jeneratörü tasarlanmıştır. Robot, rakibi gördüğünde saldırı için **%100 tam güç (255)**, rakibi ararken ise daha kontrollü dönebilmek için **%70 güç (178)** seviyesine otomatik geçiş yapar.
- **Konum Hafızası (Target Memory):** Rakip sensörlerin kör noktasına düştüğünde sistem standart bir dönüşe geçmez. Rakibi son gördüğü yönü (Ön, Sağ veya Sol) hafızasında tutarak o yöne doğru arama yapmaya devam eder.
- **Yarışma Standartları Uyumluluğu:** Müsabaka kuralları gereği, sisteme güç verildikten sonra otonom hareketin başlaması için **1 saniyelik başlama gecikmesi** (27 MHz osilatör için `27_000_000` çevrim) donanımsal olarak eklenmiştir.
- **Power-On Reset (POR):** Sistem ilk enerji aldığında tüm register'ların ve motorların güvenli (kapalı) konumda başlamasını sağlayan dahili reset bloğu içerir.

---

## 🏗 Sistem Blok Şeması (RTL Mimarisi)

Aşağıdaki diyagram, sensör girişlerinin karar mekanizmasına nasıl aktarıldığını ve motor sürücülerine (L298N / TB6612FNG vb.) giden sinyallerin donanım mimarisini göstermektedir:

```mermaid
graph TD
    subgraph Girişler [Sensör ve Saat Sinyalleri]
        CLK([27 MHz Saat Sinyali])
        MZ_ON([MZ80 - Ön Sensör])
        MZ_SAG([MZ80 - Sağ Sensör])
        MZ_SOL([MZ80 - Sol Sensör])
        MZ_ARKA([MZ80 - Arka/Zemin Sensörü])
    end

    subgraph Kontrolcü [FPGA: sumo_tam_sistem Modülü]
        direction TB
        
        POR[Power-On Reset & <br> 1 Sn Başlama Gecikmesi]
        
        Logic[Hedef Algılama ve <br> Hafıza Karar Mekanizması]
        
        PWM[8-bit Dinamik PWM <br> Jeneratörü]
    end

    subgraph Çıkışlar [Motor Sürücü - H Bridge]
        IN12([IN1 & IN2 - Sağ Motorlar])
        IN34([IN3 & IN4 - Sol Motorlar])
    end

    %% Bağlantılar
    CLK --> POR
    CLK --> PWM
    CLK --> Logic
    
    MZ_ON --> Logic
    MZ_SAG --> Logic
    MZ_SOL --> Logic
    MZ_ARKA -. Zemin Koruması .-> Logic
    
    POR -- "Başla Sinyali" --> Logic
    Logic -- "Hız Verisi (255 veya 178)" --> PWM
    Logic -- "Yön Matrisi" --> IN12
    Logic -- "Yön Matrisi" --> IN34
    
    PWM -- "PWM Modülasyonu" --> IN12
    PWM -- "PWM Modülasyonu" --> IN34
