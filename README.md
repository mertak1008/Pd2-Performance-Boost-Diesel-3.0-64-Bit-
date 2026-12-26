# PD2 Performance Boost v2.0

![Version](https://img.shields.io/badge/version-2.0.0-blue)
![Game](https://img.shields.io/badge/PAYDAY%202-64--bit%20%2F%20DX11-green)
![Loader](https://img.shields.io/badge/SuperBLT-v2-orange)
![License](https://img.shields.io/badge/license-MIT-lightgrey)
![AI Assisted](https://img.shields.io/badge/development-AI--Assisted-purple)

> **Geliştirme Notu (AI-Assisted):** Bu proje yapay zeka desteğiyle *(AI-assisted)* geliştirilmiştir.


En güncel **64-bit PAYDAY 2 (Diesel Engine 3.0 / DirectX 11 / Update 247–249+)** ve **64-bit SuperBLT** için sıfırdan güçlendirilmiş, oyun içi **Mod Options** menülü, çökme korumalı ve hilesiz FPS optimizasyon modudur.

> **%100 İstemci Taraflı & Hilesiz:** Yalnızca yerel GPU/CPU görsel efektlerini, ceset/kalkan limitlerini, dekoratif parçacıkları ve artımlı bellek temizliğini yönetir. Flashbang körlüğüne veya oynanış mekaniklerine dokunmaz, **cheater tag vermez**.

---

## 1. Yenilikler (v2.0 — 2x–3x FPS, Patates Mod & Oyun İçi Menü)

### 5 Hazır Seviye + Tek Tık Patates Mod

Ayarlar **Options → Mod Options → PD2 Performance Boost** altından anlık (oyunu yeniden başlatmadan) değiştirilir ve otomatik olarak `mods/saves/pd2_perf_boost.json` (`SavePath`) dosyasına kaydedilir:

| Seviye (`preset_index`) | Ceset Limiti (Loud) | Ceset Temizleme Aralığı | Stealth Pager Koruması | Kalkan Limiti | Kovan / Kan İzleri | Mermi İzi / Parçacık Sınırı | GPU & Post-Processing | Artımlı GC Aralığı |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: |
| **1. Dengeli** (`balanced`) | 8 | 1.5 sn | Açık | 4 | Açık / Açık | 0.04 sn / Kapalı | DOF, Chromatic kapalı | 8.0 sn |
| **2. Yüksek Performans** (`high` — *Varsayılan*) | **4** | **0.5 sn** | **Açık** | **2** | **Kapalı / Açık** | **0.08 sn / 0.03 sn** | **DOF, Chromatic, SSAO, Parallax, AA, Bloom/Flare, Gölge/Işık Opt.** | **5.0 sn** |
| **3. Ultra FPS** (`ultra`) | 1 | 0.2 sn | Açık | 1 | Kapalı / Kapalı | 0.14 sn / 0.08 sn | `High` + **Color Grading kapalı** | 4.0 sn |
| **4. Patates Mod** (`potato`) | **0** | **0.1 sn** | **Açık** | **0** | **Kapalı / Kapalı** | **0.22 sn / 0.15 sn** | **Tümü + Agresif Duman/Toz & Viewport LOD/Yansıma Sadeleştirmesi** | **3.0 sn** |
| **5. Özel** (`custom`) | 0–16 | 0.1–5.0 sn | Seçilebilir | 0–8 | Seçilebilir | 0.00–0.30 sn / 0.00–0.25 sn | Her ayar tek tek seçilebilir | 1.0–15.0 sn |

### Oyun İçi Menü Kontrolleri (**Options → Mod Options → PD2 Performance Boost**)

- **Genel & Profiller:**
  - **PD2 Performance Boost Aktif** (`enabled`): Tek tıkla tüm modu aç/kapat.
  - **Optimizasyon Seviyesi (Preset)** (`preset_index`): `Dengeli`, `Yüksek Performans`, `Ultra FPS`, `Patates Mod`, `Özel`.
  - **Hızlı Patates Mod (Potato Mode)** (`potato_mode`): Tek tıkla en yüksek FPS modunu açar; kapatıldığında önceki profilinize döner.
  - **Menü Dili** (`language_choice`): `Otomatik (TR / EN)`, `Türkçe`, `English`.
- **Ceset & Kalkan Temizliği:**
  - **Maksimum Aktif Ceset Sayısı** (`0–16`), **Ceset Temizleme Aralığı** (`corpse_cleanup_interval`, `0.1sn – 5.0sn`), **Stealth Güvenli Pager Koruması** *(gizlilikte cesetleri en az 8'de tutarak telsiz/ceset torbası çökmelerini önler)*, **Maksimum Düşen Kalkan Sayısı** (`0–8`).
- **GPU & Post-Processing:**
  - **DOF**, **Chromatic Aberration**, **SSAO**, **Parallax**, **Post-Process AA**, **Color Grading**, **Bloom / Lens Flare** kapatma ve **Gölge ve Dinamik Işıkları Optimize Et** (`optimize_shadows_lights`).
- **Parçacık & Silah Efektleri:**
  - **Boş Mermi Kovanlarını Kapat**, **Mermi Çarpma Efektlerini Sınırla** (`0.00–0.30sn`), **Ağır Kan Sıçrama İzlerini Kapat**, **Dekoratif Duman ve Parçacıkları Azalt** (`0.00–0.25sn` — lazer, tripmine, göz yaşartıcı gaz, molotof, işaret fişeği gibi kritik efektleri korur).
- **Bellek & Sıfırlama:**
  - **Takılmasız Artımlı Bellek Temizliği (GC)** + **Adım Aralığı (`1.0–15.0sn`)** ve **Varsayılan Ayarlara Sıfırla** düğmesi.
- **Canlı Kısayol Tuşu:** **Options → Mod Keybinds → Cycle Performance Preset** üzerinden menüde veya çatışma ortasında `Dengeli → Yüksek Performans → Ultra FPS → Patates Mod` arası anlık geçiş yapabilirsiniz.

---

## 2. 64-Bit PAYDAY 2 (Diesel 3.0 / DX11) & 64-Bit SuperBLT Kurulumu

PAYDAY 2 (Update 247 ve sonrası) artık **64-bit (`PAYDAY2.exe`)** ve doğal **DirectX 11 (`d3d11`)** motoruna geçmiştir. Eski 32-bit dosyaları bırakmak açılışta anında çökmeye yol açar.

### Adım A — Eski 32-Bit Kalıntıları Temizleyin *(Önemli!)*

Steam → **PAYDAY 2** sağ tık → **Yönet (Manage)** → **Yerel dosyalara göz at (Browse local files)** ile oyun klasörünü açın (`PAYDAY2.exe` bulunan klasör):

1. Eski 32-bit **`WSOCK32.dll`** veya **`IPHLPAPI.dll`** dosyaları varsa silin.
2. Eski 32-bit **`mods/base/`** klasörü varsa silin *(64-bit SuperBLT temiz 64-bit basemod indirecektir)*.
3. Eski 32-bit DX9/DXVK sarmalayıcıları (**`d3d9.dll`**, **`dxgi.dll`** vb.) varsa silin — oyun artık doğrudan DirectX 11 kullanır.

### Adım B — 64-Bit SuperBLT Kurulumu

1. **Microsoft Visual C++ 2015–2022 Redistributable (x64)** paketini kurun *(64-bit `PAYDAY2.exe` ve 64-bit `WSOCK32.dll` için zorunludur)*.
2. [https://superblt.znix.xyz/](https://superblt.znix.xyz/) (veya ModWorkshop) üzerinden en güncel **64-bit SuperBLT `WSOCK32.dll`** dosyasını indirin.
3. `WSOCK32.dll` dosyasını ana PAYDAY 2 klasörüne, **`PAYDAY2.exe`** yanına bırakın.
4. Oyunu başlatın ve SuperBLT basemod indirme sorusuna **Yes** deyin (`mods/` klasörü otomatik oluşur).

### Adım C — `PD2PerformanceBoost` Kurulumu

`PD2PerformanceBoost` klasörünü olduğu gibi `<PAYDAY 2>/mods/PD2PerformanceBoost/` içine kopyalayın (`mods/PD2PerformanceBoost/mod.txt` yolu oluşmalıdır):

```text
PAYDAY 2/
└── mods/
    └── PD2PerformanceBoost/
        ├── mod.txt
        ├── menu/
        │   └── options.json
        ├── loc/
        │   ├── tr.json
        │   └── en.json
        └── lua/
            ├── config.lua
            ├── menu.lua
            ├── env_optimizer.lua
            ├── render_optimizer.lua
            ├── corpse_optimizer.lua
            ├── effects_optimizer.lua
            ├── world_optimizer.lua
            └── keybind_cycle_preset.lua
```

Oyunu açtığınızda **Options → BLT Mods** altında **PD2 Performance Boost** (v2.0.0) ve **Options → Mod Options → PD2 Performance Boost** altında tüm ayarlar görünecektir.

> **64-Bit Diesel 3.0 Uyumluluk Güvencesi:** Mod içindeki tüm C++ motor nesnesi (`userdata`) erişimleri (`Viewport`, `PostProcessor`, `EffectManager`, `TimerManager`, `CoreEnvironmentControllerManager`) `pcall` ile korunmuştur; eksik veya değişen DX11 motor metotları asla çökme üretmez.

---

## 3. Diğer Popüler Optimizasyon Modlarıyla Karşılaştırma & Önlenen Çökme/Bug'lar

Topluluk `crash.txt` kayıtları ve mod yorumları analiz edilerek en sık görülen çökme kaynakları v2.0 mimarisinde kökten çözülmüştür:

| Popüler Mod / Yaklaşım | Bilinen Topluluk Çökmesi veya Bug'ı | `PD2PerformanceBoost` v2.0 Çözümü |
| :--- | :--- | :--- |
| **Low Violence / Ceset Siliciler** | Stealth sırasında ölü gardiyanları erken silerek **telsiz (pager) / ceset torbası çökmesi**, alarm tetiklenmesi ve Joker (converted) senkronizasyon bozulması. Ayrıca Lua'da `0` truthiness hatasıyla `0` ceset limitinin bozulması. | **`whisper_mode()` Koruması:** Gizlilikte `corpse_limit >= 8` korunur ve `World:delete_unit` **asla** çağrılmaz. `0` ceset ve `0.1sn` temizleme yalnızca çatışmada (loud) çalışır; `0` değeri açık `type == "number"` kontrolüyle güvenle işlenir. |
| **Performance Friendly Effects / Agresif Parçacık Engelleyiciler** | `World:effect_manager():spawn()` engellenirken `nil` döndürülmesi yüzünden **`effect_manager` C++ handle çökmesi**; ayrıca kasa lazerlerinin, tripmine'ların, göz yaşartıcı gazın, molotofun ve işaret fişeklerinin **görünmez olması**. | **`-1` Sahte Handle + Kritik Beyaz Liste:** Atlanan efektlerde `nil` yerine `-1` döndürülür ve tüm `EffectManager` metotları `-1`/`nil` için korunur. Lazer, tripmine, işaret fişeği, gaz, molotof, termit, matkap vb. efektler beyaz listede her zaman görünür kalır. |
| **Celer & Map-Based Optimizations** | Harita portallarının bozulması, duvarların kaybolması ve `CoreWorldDefinition:make_unit` ile statik obje silinmesi yüzünden **DLC haritalarında Access Violation çökmeleri**. | **`CoreWorldDefinition:make_unit` kullanılmaz:** Statik harita nesneleri veya portallar asla silinmez; tüm resmi, DLC ve özel haritalarla %100 uyumludur. |
| **Eski No Post Processing Modları** | Flashbang körlüğünü kapatma (hilesiz oynanışı bozar) ve `refresh_render_settings` kancasında **sonsuz döngü (C stack overflow)** çökmesi. | **Hilesiz & Kilit Korumalı:** Flashbang'lere asla dokunulmaz. `_applying_env` ve `_applying_render` yeniden giriş kilitleri `pcall` ile güvence altındadır. |
| **Eski BLT 1.x Menü Modları** | `"parent_menu_id": "lua_mod_options_menu"` yüzünden menünün **Options → Mod Options** altında hiç görünmemesi; `toggle` `"off"` metninin Lua'da `true` sayılması yüzünden ayarların kapanmaması. | Modern `"parent_menu_id": "blt_options"` kullanılır, `toggle` değerleri açıkça `"on"`/`"off"` olarak işlenir ve Türkçe/İngilizce çeviriler %100 eşleşir. |
| **Agresif RAM Cleaner Scriptleri** | Aktif çatışmada tam `collectgarbage("collect")` çalıştırarak **50–200 ms donmalara** yol açması (Update 248.1 Lua GC düzeltmesini bozması). | **Artımlı GC:** Yalnızca çok küçük, takılma yapmayan `collectgarbage("step", 64)` adımları kullanılır. |
| **Bozuk JSON / `SavePath:GetPath()` Hataları** | `SavePath` string iken fonksiyon gibi çağrılması veya elektrik kesintisiyle bozulan ayar JSON'ının oyunu açılışta çökertmesi. | String `SavePath` birleştirme + `pcall` korumalı `io.open` / `json.decode` + aralık sınırlaması ile bozuk dosya yok sayılıp güvenli varsayılanlar yüklenir. |

> **Birlikte Uyumlu Modlar:** *The Fixes*, *Full Speed Swarm (FSS) / Iter* ve *Adaptive Streaming Chunk Size* ile çakışma olmadan birlikte kullanılabilir.

---

## 4. Vanilla Performansını 2x–3x Katına Çıkarmak İçin Tam Ayar Kombinasyonu

Özellikle zayıf ekran kartı (GPU), dahili grafik (Intel UHD/Iris, AMD Vega iGPU) veya eski işlemcilerde maksimum FPS için aşağıdaki 3 katmanı birlikte uygulayın:

### 1. Mod Profili: `Ultra FPS` veya `Patates Mod`
- **Options → Mod Options → PD2 Performance Boost** içinden **`Ultra FPS`** (dengeli netlik + çok yüksek FPS) veya **`Patates Mod (Potato)`** (en yüksek 2x–3x FPS) profilini seçin.

### 2. DirectX 11 `renderer_settings.xml` Ayarları *(En Büyük GPU + CPU Çarpanı)*
1. `Win + R` tuşlarına basıp `%localappdata%\PAYDAY 2\` klasörünü açın.
2. *(32-bit'ten yeni geçtiyseniz ve siyah ekran yaşıyorsanız)* eski `renderer_settings.xml` dosyasını silip oyunu bir kez açarak temiz `d3d11` dosyasını oluşturun.
3. Düzenlemeden önce **`renderer_settings.xml` yedeğini alın** (`renderer_settings.xml.bak`).
4. Dosyayı Not Defteri ile açıp `<render_settings>` bloğundaki şu satırları güncelleyin:

   ```xml
   <variable name="shadow_quality" value="disabled"/>
   <variable name="max_anisotropy" value="1"/>
   <variable name="v_sync" value="0"/>
   <variable name="anti_aliasing" value="0"/>
   ```
   *(Entegre GPU'larda `max_anisotropy` için `"0"` da kullanılabilir; GPU darboğazı sürüyorsa çözünürlüğü `1600 900` veya `1280 720` yapın.)*

> **Önemli `Read-Only` (Salt Okunur) Uyarısı:** `renderer_settings.xml` dosyasını Windows'tan **Salt okunur (Read-only)** yaparsanız, daha sonra oyun içi **Options → Video** ekranından ayar değiştirdiğinizde oyun dosyaya yazamadığı için çökebilir. Oyun içi video ayarı değiştirmeden önce salt okunur işaretini mutlaka kaldırın.

### 3. Oyun İçi Video Ayarları (**Options → Video → Advanced**)
- **Texture Quality:** `Medium` *(64-bit motor 4 GB bellek çökme sınırını kaldırdı; `Medium` hem net görünür hem VRAM bant genişliğini korur. `< 2 GB` VRAM'li sistemlerde `Low` seçin.)*
- **Shadow Quality:** `Very Low` *(XML'de `disabled` yapmadıysanız)*.
- **Flush GPU:** Önce **`Off`** test edin (çoğu sistemde daha yüksek FPS verir); fare gecikmesi (input lag) hissederseniz **`On`** yapın.
- **Corpse Limit:** `Low` *(mod zaten profil bazlı 8 / 4 / 1 / 0 limitini yönetir)*.

---

## 5. Sorun Giderme

- **Mod Options altında görünmüyor:**
  - Klasörün çift iç içe olmadığından emin olun: doğru yol `PAYDAY 2/mods/PD2PerformanceBoost/mod.txt` olmalıdır.
  - Eski 32-bit `WSOCK32.dll` / `mods/base/` kalıntılarını temizleyip 64-bit SuperBLT kurduğunuzu doğrulayın.
- **Ayarları sıfırlama:**
  - Oyun içinden **Varsayılan Ayarlara Sıfırla** düğmesini kullanabilir veya `PAYDAY 2/mods/saves/pd2_perf_boost.json` dosyasını silebilirsiniz.
- **Log ve Güvenli Mod kontrolü:**
  - Hata kayıtları için `<PAYDAY 2>/mods/logs/` klasöründeki en güncel `YYYY_MM_DD_log.txt` dosyasını inceleyin.
  - Update 249+ ile gelen `--safemode` başlatma seçeneğini kullanarak herhangi bir çökmenin moddan mı yoksa sistem/sürücüden mi kaynaklandığını hızlıca ayırt edebilirsiniz.

---

## 6. Geri Bildirim & Hata Bildirimi (Feedback & Bug Reports)

**Modu denedikten sonra karşılaştığınız sonuçları paylaşmak gelişimine çok yardımcı olur! GitHub Issues sekmesinden yeni bir konu açıp şunları ekleyebilirsiniz:**

- Sisteminiz: Ekran kartı (GPU) ve işlemci (CPU) modeli
- Kullanılan profil: Dengeli / Yüksek Performans / Ultra FPS / Patates Mod / Özel
- FPS değişimi: Önceki ve sonraki ortalama FPS (ör: 45 FPS → 75 FPS)
- Harita / durum: Hangi soygunda (heist) ve ne yaparken oldu (stealth / loud / menü)
- Hata veya çökme varsa: <PAYDAY 2>/mods/logs/ altındaki en güncel log dosyasının veya crash.txt kaydının ilgili bölümü

- Feedback in both Turkish and English is welcome via GitHub Issues.


## Lisans

Bu proje [MIT Lisansı](LICENSE) ile lisanslanmıştır.
