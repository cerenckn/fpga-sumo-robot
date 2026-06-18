# FPGA Tabanlı Otonom Sumo Robot 🤖

Bu proje, dijital elektronik laboratuvarı kapsamında geliştirilmiş, **Tang Nano 9K FPGA** kartı kullanılarak tasarlanan donanımsal mantık tabanlı otonom bir sumo robot projesidir. Sistem tamamen donanımsal durum makineleri (State Machines) ile kontrol edilmekte olup, sensör verilerini işleyerek motor sürücüleri üzerinden otonom kararlar almaktadır.

## 🛠️ Kullanılan Teknolojiler ve Donanımlar
* **Donanım Geliştirme Kartı:** Tang Nano 9K FPGA
* **Donanım Tanımlama Dili (HDL):** Verilog
* **Bileşenler:** Motor sürücü devreleri, kızılötesi (IR) ve mesafe sensör dizileri, güç kaynağı.

## ⚙️ Proje Mimarisi ve Özellikler
* **Donanımsal Durum Makinesi (FSM):** Robotun "Rakip Arama", "Saldırı/İtme" ve "Ring Sınırından Kaçma" gibi davranış modelleri Verilog üzerinde tasarlanmış paralel çalışan durum makineleri ile yönetilmektedir.
* **Sensör Entegrasyonu:** Sensör dizilerinden alınan sinyaller FPGA üzerinde anlık olarak işlenerek mikrodenetleyicilere kıyasla çok daha düşük gecikmeli (low-latency) tepki süreleri elde edilmiştir.
* **Motor Kontrolü:** İstenen manevralar için gerekli PWM (Pulse Width Modulation) sinyalleri donanımsal olarak üretilip motor sürücülere aktarılmıştır.

## 📂 Dosya Yapısı
* `src/`: Verilog kaynak kodları (.v)
* `constraints/`: Pin atama konfigürasyonları
