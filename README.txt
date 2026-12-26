========================================================================
PD2 PERFORMANCE BOOST v2.0
Payday 2 (64-bit / DX11) Yüksek Performans & Patates Mod Optimizasyonu
========================================================================

En güncel 64-bit PAYDAY 2 (Diesel Engine 3.0 / DirectX 11 / Update
247-249+) ve 64-bit SuperBLT için sıfırdan güçlendirilmiş, oyun içi
Mod Options menülü, çökme korumalı ve hilesiz FPS optimizasyon modudur.

NOT (%100 İstemci Taraflı & Hilesiz):
Yalnızca yerel GPU/CPU görsel efektlerini, ceset/kalkan limitlerini,
dekoratif parçacıkları ve artımlı bellek temizliğini yönetir. Flashbang
körlüğüne veya oynanış mekaniklerine dokunmaz, cheater tag vermez.


========================================================================
1. YENİLİKLER (v2.0 - 2x-3x FPS, PATATES MOD & OYUN İÇİ MENÜ)
========================================================================

Ayarlar "Options -> Mod Options -> PD2 Performance Boost" altından anlık
(oyunu yeniden başlatmadan) değiştirilir ve otomatik olarak şu dosyaya
kaydedilir:
  mods/saves/pd2_perf_boost.json  (SuperBLT SavePath)

------------------------------------------------------------------------
5 Hazır Seviye + Tek Tık Patates Mod
------------------------------------------------------------------------

1. Dengeli (balanced)
   - Ceset Limiti (Loud)      : 8  (Temizleme Aralığı: 1.5 sn)
   - Stealth Pager Koruması   : Açık (Stealth modda en az 8 ceset korunur)
   - Kalkan Limiti            : 4
   - Mermi Kovanı / Kan İzleri: Açık / Açık
   - Mermi İzi / Parçacık     : 0.04 sn sınırlı / Parçacık azaltma kapalı
   - GPU & Post-Processing    : DOF ve Chromatic Aberration kapalı
   - Artımlı GC Aralığı       : 8.0 sn

2. Yüksek Performans (high - VARSAYILAN)
   - Ceset Limiti (Loud)      : 4  (Temizleme Aralığı: 0.5 sn)
   - Stealth Pager Koruması   : Açık
   - Kalkan Limiti            : 2
   - Mermi Kovanı / Kan İzleri: Kapalı / Açık
   - Mermi İzi / Parçacık     : 0.08 sn / 0.03 sn
   - GPU & Post-Processing    : DOF, Chromatic, SSAO, Parallax, AA,
                                Bloom/Flare kapalı + Gölge/Işık Opt. açık
   - Artımlı GC Aralığı       : 5.0 sn

3. Ultra FPS (ultra)
   - Ceset Limiti (Loud)      : 1  (Temizleme Aralığı: 0.2 sn)
   - Stealth Pager Koruması   : Açık
   - Kalkan Limiti            : 1
   - Mermi Kovanı / Kan İzleri: Kapalı / Kapalı
   - Mermi İzi / Parçacık     : 0.14 sn / 0.08 sn
   - GPU & Post-Processing    : Yüksek Performans + Color Grading kapalı
   - Artımlı GC Aralığı       : 4.0 sn

4. Patates Mod (potato)
   - Ceset Limiti (Loud)      : 0  (Temizleme Aralığı: 0.1 sn)
   - Stealth Pager Koruması   : Açık
   - Kalkan Limiti            : 0
   - Mermi Kovanı / Kan İzleri: Kapalı / Kapalı
   - Mermi İzi / Parçacık     : 0.22 sn / 0.15 sn
   - GPU & Post-Processing    : Tümü kapalı + Agresif Duman/Toz &
                                Viewport LOD/Yansıma sadeleştirmesi
   - Artımlı GC Aralığı       : 3.0 sn

5. Özel (custom)
   - Herhangi bir ayarı elle değiştirdiğinizde otomatik seçilir.
   - Ceset Limiti: 0-16 | Temizleme: 0.1-5.0 sn | Kalkan: 0-8
   - Mermi İzi: 0.00-0.30 sn | Parçacık: 0.00-0.25 sn | GC: 1.0-15.0 sn

------------------------------------------------------------------------
Oyun İçi Menü Kontrolleri (Options -> Mod Options -> PD2 Performance Boost)
------------------------------------------------------------------------

- Genel & Profiller:
  + PD2 Performance Boost Aktif (enabled): Tek tıkla modu aç/kapat.
  + Optimizasyon Seviyesi (preset_index): Dengeli, Yüksek Performans,
    Ultra FPS, Patates Mod, Özel.
  + Hızlı Patates Mod (potato_mode): Tek tıkla maksimum FPS modunu açar;
    kapatıldığında önceki profilinize geri döner.
  + Menü Dili (language_choice): Otomatik (TR / EN), Türkçe, English.

- Ceset & Kalkan Temizliği:
  + Maksimum Aktif Ceset Sayısı (0-16)
  + Ceset Temizleme Aralığı (corpse_cleanup_interval: 0.1 sn - 5.0 sn)
  + Stealth Güvenli Pager Koruması (gizlilikte cesetleri en az 8'de
    tutarak telsiz/ceset torbası çökmelerini önler)
  + Maksimum Düşen Kalkan Sayısı (0-8)

- GPU & Post-Processing:
  + DOF, Chromatic Aberration, SSAO, Parallax, Post-Process AA,
    Color Grading, Bloom / Lens Flare kapatma
  + Gölge ve Dinamik Işıkları Optimize Et (optimize_shadows_lights)

- Parçacık & Silah Efektleri:
  + Boş Mermi Kovanlarını Kapat
  + Mermi Çarpma Efektlerini Sınırla (0.00 - 0.30 sn)
  + Ağır Kan Sıçrama İzlerini Kapat
  + Dekoratif Duman ve Parçacıkları Azalt (0.00 - 0.25 sn; lazer,
    tripmine, göz yaşartıcı gaz, molotof ve işaret fişeği gibi kritik
    efektleri korur)

- Bellek & Sıfırlama:
  + Takılmasız Artımlı Bellek Temizliği (GC) + Adım Aralığı (1.0-15.0 sn)
  + Varsayılan Ayarlara Sıfırla düğmesi

- Canlı Kısayol Tuşu:
  Options -> Mod Keybinds -> Cycle Performance Preset üzerinden menüde
  veya çatışma ortasında "Dengeli -> Yüksek Performans -> Ultra FPS ->
  Patates Mod" arası anlık geçiş yapabilirsiniz.


========================================================================
2. 64-BİT PAYDAY 2 (DIESEL 3.0 / DX11) & 64-BİT SUPERBLT KURULUMU
========================================================================

PAYDAY 2 (Update 247 ve sonrası) artık 64-bit (PAYDAY2.exe) ve doğal
DirectX 11 (d3d11) motoruna geçmiştir. Eski 32-bit dosyaları bırakmak
açılışta anında çökmeye yol açar.

------------------------------------------------------------------------
Adım A - Eski 32-Bit Kalıntıları Temizleyin (Önemli!)
------------------------------------------------------------------------

Steam -> PAYDAY 2 sağ tık -> Yönet (Manage) -> Yerel dosyalara göz at
(Browse local files) ile oyun klasörünü açın (PAYDAY2.exe bulunan klasör):

1. Eski 32-bit WSOCK32.dll veya IPHLPAPI.dll dosyaları varsa silin.
2. Eski 32-bit mods/base/ klasörü varsa silin (64-bit SuperBLT temiz
   64-bit basemod indirecektir).
3. Eski 32-bit DX9/DXVK sarmalayıcıları (d3d9.dll, dxgi.dll vb.) varsa
   silin; oyun artık doğrudan DirectX 11 kullanır.

------------------------------------------------------------------------
Adım B - 64-Bit SuperBLT Kurulumu
------------------------------------------------------------------------

1. Microsoft Visual C++ 2015-2022 Redistributable (x64) paketini kurun
   (64-bit PAYDAY2.exe ve 64-bit WSOCK32.dll için zorunludur).
2. https://superblt.znix.xyz/ (veya ModWorkshop) üzerinden en güncel
   64-bit SuperBLT WSOCK32.dll dosyasını indirin.
3. WSOCK32.dll dosyasını ana PAYDAY 2 klasörüne, PAYDAY2.exe yanına
   bırakın.
4. Oyunu başlatın ve SuperBLT basemod indirme sorusuna "Yes" deyin
   (mods/ klasörü otomatik oluşur).

------------------------------------------------------------------------
Adım C - PD2PerformanceBoost Kurulumu
------------------------------------------------------------------------

PD2PerformanceBoost klasörünü olduğu gibi <PAYDAY 2>/mods/PD2PerformanceBoost/
içine kopyalayın (mods/PD2PerformanceBoost/mod.txt yolu oluşmalıdır):

  PAYDAY 2/
  +-- mods/
      +-- PD2PerformanceBoost/
          |-- mod.txt
          |-- menu/
          |   +-- options.json
          |-- loc/
          |   |-- tr.json
          |   +-- en.json
          +-- lua/
              |-- config.lua
              |-- menu.lua
              |-- env_optimizer.lua
              |-- render_optimizer.lua
              |-- corpse_optimizer.lua
              |-- effects_optimizer.lua
              |-- world_optimizer.lua
              +-- keybind_cycle_preset.lua

Oyunu açtığınızda "Options -> BLT Mods" altında PD2 Performance Boost
(v2.0.0) ve "Options -> Mod Options -> PD2 Performance Boost" altında
tüm ayarlar görünecektir.

64-Bit Diesel 3.0 Uyumluluk Güvencesi:
Mod içindeki tüm C++ motor nesnesi (userdata) erişimleri (Viewport,
PostProcessor, EffectManager, TimerManager, CoreEnvironmentControllerManager)
pcall ile korunmuştur; eksik veya değişen DX11 motor metotları asla
çökme üretmez.


========================================================================
3. DİĞER POPÜLER MODLARLA KARŞILAŞTIRMA & ÖNLENEN ÇÖKME/BUG'LAR
========================================================================

Topluluk crash.txt kayıtları ve mod yorumları analiz edilerek en sık
görülen çökme kaynakları v2.0 mimarisinde kökten çözülmüştür:

1. Low Violence / Ceset Siliciler
   - Bilinen Sorun: Stealth sırasında ölü gardiyanları erken silerek
     telsiz (pager) / ceset torbası çökmesi, alarm tetiklenmesi, Joker
     senkronizasyon bozulması ve Lua'da 0 truthiness hatası.
   - Bizim Çözümümüz: whisper_mode() koruması ile gizlilikte
     corpse_limit >= 8 korunur ve World:delete_unit asla çağrılmaz.
     0 ceset ve 0.1 sn temizleme yalnızca çatışmada (loud) çalışır;
     0 değeri açık type == "number" kontrolüyle güvenle işlenir.

2. Performance Friendly Effects / Agresif Parçacık Engelleyiciler
   - Bilinen Sorun: World:effect_manager():spawn() engellenirken nil
     döndürülmesi yüzünden effect_manager C++ handle çökmesi; kasa
     lazerleri, tripmine'lar, göz yaşartıcı gaz, molotof ve işaret
     fişeklerinin görünmez olması.
   - Bizim Çözümümüz: Atlanan efektlerde nil yerine -1 döndürülür ve
     tüm EffectManager metotları -1/nil için korunur. Lazer, tripmine,
     işaret fişeği, gaz, molotof, termit, matkap vb. efektler beyaz
     listede (whitelist) her zaman görünür kalır.

3. Celer & Map-Based Optimizations
   - Bilinen Sorun: Harita portallarının bozulması, duvarların
     kaybolması ve CoreWorldDefinition:make_unit ile statik obje
     silinmesi yüzünden DLC haritalarında Access Violation çökmeleri.
   - Bizim Çözümümüz: CoreWorldDefinition:make_unit kullanılmaz; statik
     harita nesneleri veya portallar asla silinmez. Tüm resmi, DLC ve
     özel haritalarla %100 uyumludur.

4. Eski No Post Processing Modları
   - Bilinen Sorun: Flashbang körlüğünü kapatma (hilesiz oynanışı bozar)
     ve refresh_render_settings kancasında sonsuz döngü (C stack overflow).
   - Bizim Çözümümüz: Flashbang'lere asla dokunulmaz. _applying_env ve
     _applying_render yeniden giriş kilitleri pcall ile güvence altındadır.

5. Eski BLT 1.x Menü Modları
   - Bilinen Sorun: "parent_menu_id": "lua_mod_options_menu" yüzünden
     menünün Mod Options altında hiç görünmemesi; toggle "off" metninin
     Lua'da true sayılması yüzünden ayarların kapanmaması.
   - Bizim Çözümümüz: Modern "parent_menu_id": "blt_options" kullanılır,
     toggle değerleri açıkça "on"/"off" olarak işlenir ve TR/EN
     çeviriler %100 eşleşir.

6. Agresif RAM Cleaner Scriptleri
   - Bilinen Sorun: Aktif çatışmada tam collectgarbage("collect")
     çalıştırarak 50-200 ms donmalara yol açması (Update 248.1 Lua GC
     düzeltmesini bozması).
   - Bizim Çözümümüz: Yalnızca çok küçük, takılma yapmayan artımlı
     collectgarbage("step", 64) adımları kullanılır.

7. Bozuk JSON / SavePath:GetPath() Hataları
   - Bilinen Sorun: SavePath string iken fonksiyon gibi çağrılması veya
     bozuk ayar JSON'ının oyunu açılışta çökertmesi.
   - Bizim Çözümümüz: String SavePath birleştirme + pcall korumalı
     io.open / json.decode + aralık sınırlaması ile bozuk dosya yok
     sayılıp güvenli varsayılanlar yüklenir.

Birlikte Uyumlu Modlar:
The Fixes, Full Speed Swarm (FSS) / Iter ve Adaptive Streaming Chunk
Size ile çakışma olmadan birlikte kullanılabilir.


========================================================================
4. VANILLA PERFORMANSINI 2x-3x KATINA ÇIKARMAK İÇİN TAM AYAR KOMBİNASYONU
========================================================================

Özellikle zayıf ekran kartı (GPU), dahili grafik (Intel UHD/Iris, AMD
Vega iGPU) veya eski işlemcilerde maksimum FPS için aşağıdaki 3 katmanı
birlikte uygulayın:

------------------------------------------------------------------------
Katman 1 - Mod Profili: Ultra FPS veya Patates Mod
------------------------------------------------------------------------
Options -> Mod Options -> PD2 Performance Boost içinden "Ultra FPS"
(dengeli netlik + çok yüksek FPS) veya "Patates Mod (Potato)" (en
yüksek 2x-3x FPS) profilini seçin.

------------------------------------------------------------------------
Katman 2 - DirectX 11 renderer_settings.xml (En Büyük GPU+CPU Çarpanı)
------------------------------------------------------------------------
1. Win + R tuşlarına basıp şu klasörü açın:
     %localappdata%\PAYDAY 2\
2. (32-bit'ten yeni geçtiyseniz ve siyah ekran yaşıyorsanız) eski
   renderer_settings.xml dosyasını silip oyunu bir kez açarak temiz
   d3d11 dosyasını oluşturun.
3. Düzenlemeden önce mutlaka renderer_settings.xml yedeğini alın
   (örnek: renderer_settings.xml.bak).
4. Dosyayı Not Defteri ile açıp <render_settings> bloğundaki şu
   satırları güncelleyin:

     <variable name="shadow_quality" value="disabled"/>
     <variable name="max_anisotropy" value="1"/>
     <variable name="v_sync" value="0"/>
     <variable name="anti_aliasing" value="0"/>

   (Entegre GPU'larda max_anisotropy için "0" da kullanılabilir; GPU
   darboğazı sürüyorsa çözünürlüğü 1600 900 veya 1280 720 yapın.)

ÖNEMLİ SALT OKUNUR (READ-ONLY) UYARISI:
renderer_settings.xml dosyasını Windows'tan Salt okunur (Read-only)
yaparsanız, daha sonra oyun içi "Options -> Video" ekranından ayar
değiştirdiğinizde oyun dosyaya yazamadığı için çökebilir. Oyun içi
video ayarı değiştirmeden önce salt okunur işaretini mutlaka kaldırın.

------------------------------------------------------------------------
Katman 3 - Oyun İçi Video Ayarları (Options -> Video -> Advanced)
------------------------------------------------------------------------
- Texture Quality : Medium (64-bit motor 4 GB bellek çökme sınırını
                    kaldırdı; Medium hem net görünür hem VRAM bant
                    genişliğini korur. 2 GB altı VRAM varsa Low seçin.)
- Shadow Quality  : Very Low (XML'de disabled yapmadıysanız.)
- Flush GPU       : Önce Off test edin (çoğu sistemde daha yüksek FPS
                    verir); fare gecikmesi (input lag) hissederseniz
                    On yapın.
- Corpse Limit    : Low (mod zaten profil bazlı 8/4/1/0 limitini yönetir.)


========================================================================
5. SORUN GİDERME
========================================================================

- Mod Options altında görünmüyor:
  + Klasörün çift iç içe olmadığından emin olun; doğru yol şu olmalıdır:
    PAYDAY 2/mods/PD2PerformanceBoost/mod.txt
  + Eski 32-bit WSOCK32.dll / mods/base/ kalıntılarını temizleyip
    64-bit SuperBLT kurduğunuzu doğrulayın.

- Ayarları sıfırlama:
  + Oyun içinden "Varsayılan Ayarlara Sıfırla" düğmesini kullanabilir
    veya PAYDAY 2/mods/saves/pd2_perf_boost.json dosyasını silebilirsiniz.

- Log ve Güvenli Mod kontrolü:
  + Hata kayıtları için <PAYDAY 2>/mods/logs/ klasöründeki en güncel
    YYYY_MM_DD_log.txt dosyasını inceleyin.
  + Update 249+ ile gelen --safemode başlatma seçeneğini kullanarak
    herhangi bir çökmenin moddan mı yoksa sistem/sürücüden mi
    kaynaklandığını hızlıca ayırt edebilirsiniz.


========================================================================
LİSANS
========================================================================

Bu proje MIT Lisansı ile lisanslanmıştır. Detaylar için aynı klasördeki
LICENSE dosyasına bakınız.
