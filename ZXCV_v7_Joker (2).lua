--[[
    ╔════════════════════════════════════════════════════╗
    ║                 Z X C V   v7.0                     ║
    ║     نسخة الجوكر الأسطورية — حماية على جهازك فقط    ║
    ╚════════════════════════════════════════════════════╝
    • RightShift أو زر Z العائم لفتح / إخفاء القائمة
    • زر P = وضع الطوارئ (يفعّل كل الحمايات ويرجعك لمكان آمن)
    • v7: ثيمات ألوان مدموجة • 7 لغات • إصلاح التفعيل الخاطئ للمضادات
    • TikTok: w.w.aah   |   Roblox: SJJ_ATRpzx
    • يعمل على جهازك فقط: لا يرسل Remotes ولا يعمل Hooks ولا تزوير.
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LP               = Players.LocalPlayer

local TIKTOK_USER = "w.w.aah"
local ROBLOX_USER = "SJJ_ATRpzx"

---------------------------------------------------------------------
-- Single instance guard
---------------------------------------------------------------------
local env = (getgenv and getgenv()) or _G
if env.__ZXCVUnload then pcall(env.__ZXCVUnload) end

---------------------------------------------------------------------
-- I18N  (7 لغات: العربية • English • کوردی • Türkçe • فارسی • Français • Español)
---------------------------------------------------------------------
local LANGS = {
    { "ar", "العربية" }, { "en", "English" }, { "ku", "کوردی" }, { "tr", "Türkçe" },
    { "fa", "فارسی" }, { "fr", "Français" }, { "es", "Español" },
}
local LANG_IDX = { ar = 1, en = 2, ku = 3, tr = 4, fa = 5, fr = 6, es = 7 }
local LANG = "ar"
local LCODES = { "en", "ku", "tr", "fa", "fr", "es" }
local DICT, FRAG, FKEYS = {}, {}, {}

local function D(ar, ...)
    local t = {}
    for i, v in ipairs({ ... }) do t[LCODES[i]] = v end
    DICT[ar] = t
end
local function F(ar, ...)
    local t = {}
    for i, v in ipairs({ ... }) do t[LCODES[i]] = v end
    FRAG[ar] = t
    FKEYS[#FKEYS + 1] = ar
end

-- يترجم النص إلى لغة الواجهة الحالية (مطابقة كاملة ثم أجزاء). أي نص ناقص يرجع بالإنجليزي ثم العربي.
local function TR(s)
    if LANG == "ar" or type(s) ~= "string" or s == "" or not string.find(s, "[\216-\219]") then return s end
    local row = DICT[s]
    if row then return row[LANG] or row.en or s end
    local out = s
    for _, k in ipairs(FKEYS) do
        local a, b = string.find(out, k, 1, true)
        if a then
            local r = FRAG[k]
            r = r[LANG] or r.en
            if r then out = string.sub(out, 1, a - 1) .. r .. string.sub(out, b + 1) end
        end
    end
    return out
end

-- ===== أسماء المضادات =====
D("مضاد القذف", "Anti-Fling", "دژە فڕێدان", "Fırlatma Koruması", "ضد پرتاب", "Anti-projection", "Anti-lanzamiento")
D("مضاد القاذفين", "Anti-Flinger", "دژە فڕێدەران", "Fırlatıcı Koruması", "ضد پرتاب‌کننده‌ها", "Anti-lanceurs", "Anti-lanzadores")
D("مضاد المضايقة", "Anti-Harassment", "دژە ئازاردان", "Taciz Koruması", "ضد آزار", "Anti-harcèlement", "Anti-acoso")
D("مضاد الالتصاق", "Anti-Attach", "دژە نوسان", "Yapışma Koruması", "ضد چسبیدن", "Anti-attache", "Anti-adhesión")
D("مضاد المحركات", "Anti-BodyMover", "دژە جووڵێنەر", "Hareket Koruması", "ضد نیروهای اجباری", "Anti-moteurs", "Anti-motores")
D("مضاد الجلوس", "Anti-Sit", "دژە دانیشتن", "Oturma Koruması", "ضد نشستن اجباری", "Anti-assise", "Anti-sentarse")
D("مضاد الهاوية", "Anti-Void", "دژە کەوتنە بۆشایی", "Boşluk Koruması", "ضد سقوط در خلأ", "Anti-vide", "Anti-vacío")
D("مضاد التجميد", "Anti-Anchor", "دژە ڕاگرتن", "Dondurma Koruması", "ضد قفل شدن", "Anti-gel", "Anti-congelación")
D("مضاد الشلل", "Anti-Freeze", "دژە شەلەلبوون", "Felç Koruması", "ضد فلج", "Anti-paralysie", "Anti-parálisis")
D("مضاد النقل", "Anti-Teleport", "دژە گواستنەوە", "Işınlanma Koruması", "ضد انتقال", "Anti-téléport", "Anti-teletransporte")
D("مضاد خطف الكاميرا", "Anti-Camera Hijack", "دژە دزینی کامێرا", "Kamera Koruması", "ضد ربودن دوربین", "Anti-vol de caméra", "Anti-secuestro de cámara")
D("مضاد التصادم", "Anti-Collision", "دژە پێکدادان", "Çarpışma Koruması", "ضد برخورد", "Anti-collision", "Anti-colisión")
D("مضاد السقوط", "Anti-Trip", "دژە کەوتن", "Düşme Koruması", "ضد زمین‌خوردن", "Anti-chute", "Anti-caída")
D("النظام", "System", "سیستەم", "Sistem", "سیستم", "Système", "Sistema")

-- ===== الحالة =====
D("متوقف", "Stopped", "وەستاوە", "Durdu", "متوقف", "Arrêté", "Detenido")
D("الدرع معطّل", "Shield disabled", "قەڵغان ناچالاکە", "Kalkan devre dışı", "سپر غیرفعال است", "Bouclier désactivé", "Escudo desactivado")
D("آمن", "Safe", "سەلامەت", "Güvenli", "امن", "Sûr", "Seguro")
D("لا توجد تهديدات", "No threats", "هیچ هەڕەشەیەک نییە", "Tehdit yok", "تهدیدی وجود ندارد", "Aucune menace", "Sin amenazas")
D("تنبيه", "Alert", "ئاگادارکردنەوە", "Uyarı", "هشدار", "Alerte", "Alerta")
D("تم صد نشاط مشبوه", "Suspicious activity blocked", "چالاکی گوماناوی ڕاگیرا", "Şüpheli etkinlik engellendi", "فعالیت مشکوک مسدود شد", "Activité suspecte bloquée", "Actividad sospechosa bloqueada")
D("خطر", "Danger", "مەترسی", "Tehlike", "خطر", "Danger", "Peligro")
D("هجوم! الدرع صامد", "Attack! Shield holding", "هێرش! قەڵغان بەرگەدەگرێت", "Saldırı! Kalkan dayanıyor", "حمله! سپر مقاوم است", "Attaque ! Le bouclier tient", "¡Ataque! El escudo resiste")
D("النسخة الأسطورية  •  v7.0", "Legendary Edition  •  v7.0", "وەشانی ئەفسانەیی  •  v7.0", "Efsanevi Sürüm  •  v7.0", "نسخه افسانه‌ای  •  v7.0", "Édition légendaire  •  v7.0", "Edición legendaria  •  v7.0")
D("محمي", "Protected", "پارێزراو", "Korumalı", "محافظت‌شده", "Protégé", "Protegido")
D("معطّل", "Disabled", "ناچالاک", "Devre dışı", "غیرفعال", "Désactivé", "Desactivado")

-- ===== التبويبات =====
D("الرئيسية", "Home", "سەرەکی", "Ana Sayfa", "خانه", "Accueil", "Inicio")
D("الحمايات", "Protections", "پاراستنەکان", "Korumalar", "حفاظت‌ها", "Protections", "Protecciones")
D("الضبط", "Settings", "ڕێکخستن", "Ayarlar", "تنظیمات", "Réglages", "Ajustes")
D("الألوان", "Colors", "ڕەنگەکان", "Renkler", "رنگ‌ها", "Couleurs", "Colores")
D("اللاعبون", "Players", "یاریزانان", "Oyuncular", "بازیکنان", "Joueurs", "Jugadores")
D("السجل", "Log", "تۆمار", "Kayıt", "گزارش", "Journal", "Registro")
D("معلومات", "Info", "زانیاری", "Bilgi", "اطلاعات", "Infos", "Info")

-- ===== الرئيسية =====
D("التهديدات المحظورة", "Threats blocked", "هەڕەشە ڕاگیراوەکان", "Engellenen tehditler", "تهدیدهای مسدودشده", "Menaces bloquées", "Amenazas bloqueadas")
D("مدة التشغيل 00:00", "Uptime 00:00", "ماوەی کارکردن 00:00", "Çalışma süresi 00:00", "مدت اجرا 00:00", "Durée active 00:00", "Tiempo activo 00:00")
D("مدة التشغيل", "Uptime", "ماوەی کارکردن", "Çalışma süresi", "مدت اجرا", "Durée active", "Tiempo activo")
D("حالة الدرع", "Shield status", "دۆخی قەڵغان", "Kalkan durumu", "وضعیت سپر", "État du bouclier", "Estado del escudo")
D("رادار التهديدات", "Threat radar", "ڕادارى هەڕەشە", "Tehdit radarı", "رادار تهدید", "Radar de menaces", "Radar de amenazas")
D("المحظور", "Blocked", "ڕاگیراو", "Engellenen", "مسدود", "Bloquées", "Bloqueadas")
D("الإطارات", "Frames", "فرەیم", "Kare", "فریم", "Images", "Fotogramas")
D("القريبون", "Nearby", "نزیکەکان", "Yakındakiler", "نزدیکان", "À proximité", "Cercanos")
D("وضع الطوارئ", "Emergency mode", "دۆخی نائاسایی", "Acil durum modu", "حالت اضطراری", "Mode urgence", "Modo emergencia")
D("تم تفعيل الحمايات الأساسية وإرجاعك لآخر مكان آمن", "Core protections enabled and you were returned to your last safe spot", "پاراستنە سەرەکییەکان چالاککران و گەڕێنرایتەوە بۆ دوایین شوێنی سەلامەت", "Temel korumalar açıldı ve son güvenli yerine döndürüldün", "حفاظت‌های اصلی فعال شد و به آخرین مکان امن برگشتید", "Protections de base activées, retour au dernier endroit sûr", "Protecciones básicas activadas y volviste a tu último lugar seguro")
D("وضع الطوارئ  •  زر P", "Emergency mode  •  Key P", "دۆخی نائاسایی  •  دوگمەی P", "Acil durum modu  •  P tuşu", "حالت اضطراری  •  کلید P", "Mode urgence  •  Touche P", "Modo emergencia  •  Tecla P")
D("الدرع يعمل  •  اضغط للإيقاف", "Shield ON  •  tap to stop", "قەڵغان کارایە  •  بیگوشە بۆ وەستاندن", "Kalkan açık  •  durdurmak için dokun", "سپر روشن است  •  برای توقف بزنید", "Bouclier actif  •  touche pour arrêter", "Escudo activo  •  toca para detener")
D("الدرع متوقف  •  اضغط للتشغيل", "Shield OFF  •  tap to start", "قەڵغان ناکارایە  •  بیگوشە بۆ کارپێکردن", "Kalkan kapalı  •  başlatmak için dokun", "سپر خاموش است  •  برای شروع بزنید", "Bouclier éteint  •  touche pour démarrer", "Escudo apagado  •  toca para iniciar")
D("الدرع يعمل", "Shield ON", "قەڵغان کارایە", "Kalkan açık", "سپر روشن است", "Bouclier actif", "Escudo activo")
D("الدرع متوقف", "Shield OFF", "قەڵغان ناکارایە", "Kalkan kapalı", "سپر خاموش است", "Bouclier éteint", "Escudo apagado")
D("كل الحمايات المفعّلة تعمل الآن.", "All enabled protections are running now.", "هەموو پاراستنە چالاکەکان ئێستا کاردەکەن.", "Tüm etkin korumalar şimdi çalışıyor.", "همه حفاظت‌های فعال اکنون کار می‌کنند.", "Toutes les protections activées fonctionnent.", "Todas las protecciones activadas funcionan ahora.")
D("أنت لست محميًا الآن!", "You are not protected now!", "ئێستا پارێزراو نیت!", "Şu an korumalı değilsin!", "اکنون محافظت نمی‌شوید!", "Tu n'es plus protégé !", "¡Ahora no estás protegido!")

-- ===== الحمايات =====
D("الدرع الرئيسي", "Main shield", "قەڵغانی سەرەکی", "Ana kalkan", "سپر اصلی", "Bouclier principal", "Escudo principal")
D("تشغيل / إيقاف كل الحمايات", "Turn all protections on / off", "کارپێکردن / ناچالاککردنی هەموو پاراستنەکان", "Tüm korumaları aç / kapat", "روشن / خاموش کردن همه حفاظت‌ها", "Activer / désactiver toutes les protections", "Activar / desactivar todas las protecciones")
D("يحد سرعتك حسب WalkSpeed، يوقف القذفة قبل الفيزياء، يرجعك لمكان قديم نظيف ويحدد المهاجم", "Limits your speed by WalkSpeed, stops flings before physics, rolls you back to a clean spot and tracks the attacker", "خێراییت سنووردار دەکات بەپێی WalkSpeed، فڕێدان پێش فیزیا ڕادەگرێت، دەتگەڕێنێتەوە شوێنێکی پاک و هێرشکەر دیاری دەکات", "Hızını WalkSpeed'e göre sınırlar, fırlatmayı fizikten önce durdurur, seni temiz bir yere döndürür ve saldırganı belirler", "سرعت را بر اساس WalkSpeed محدود می‌کند، پرتاب را پیش از فیزیک متوقف می‌کند، به جای امن برمی‌گرداند و مهاجم را مشخص می‌کند", "Limite ta vitesse selon WalkSpeed, stoppe les projections avant la physique, te ramène à un endroit sûr et repère l'attaquant", "Limita tu velocidad según WalkSpeed, detiene los lanzamientos antes de la física, te devuelve a un punto limpio e identifica al atacante")
D("يكشف السرعة والدوران والاندفاع نحوك، يخفي المهاجم ويحظره للجلسة إذا كرر", "Detects speed, spinning and charging at you; hides the attacker and bans them for the session if repeated", "خێرایی و سووڕانەوە و هێرشبردن بۆ سەرت دەدۆزێتەوە؛ هێرشکەر دەشارێتەوە و ئەگەر دووبارە بکاتەوە بۆ ئەم دانیشتنە قەدەغەی دەکات", "Hızı, dönmeyi ve sana atılmayı algılar; saldırganı gizler, tekrarlarsa oturum boyunca engeller", "سرعت، چرخش و هجوم به سمت شما را تشخیص می‌دهد؛ مهاجم را پنهان و در صورت تکرار برای نشست مسدود می‌کند", "Détecte vitesse, rotation et charge vers toi ; cache l'attaquant et le bannit pour la session s'il récidive", "Detecta velocidad, giro y embestidas hacia ti; oculta al atacante y lo veta en la sesión si repite")
D("أجزاء الآخرين بلا تصادم وبلا كتلة، وأي حركة عنيفة منهم تُصفّر", "Other players' parts have no collision or mass, and any violent motion from them is zeroed", "بەشەکانی کەسانی تر بێ پێکدادان و بێ کێشن و هەر جووڵەیەکی توند لێیان سفر دەکرێت", "Diğerlerinin parçaları çarpışmasız ve kütlesiz olur, şiddetli hareketleri sıfırlanır", "اجزای دیگران بدون برخورد و جرم می‌شود و هر حرکت شدیدشان صفر می‌شود", "Les pièces des autres n'ont ni collision ni masse, tout mouvement violent est annulé", "Las piezas de los demás no colisionan ni pesan, y todo movimiento violento se anula")
D("يكشف الاهتزاز والالتصاق والقرب الطويل ويتذكر المضايق (الهروب المستمر ضمن خيار مستقل)", "Detects thrusting, sticking and long closeness and remembers the harasser (continuous dodge is a separate option)", "لەرینەوە و نوسان و نزیکی درێژخایەن دەدۆزێتەوە و ئازاردەر دەهێنێتەوە بیر (هەڵاتنی بەردەوام هەڵبژاردەیەکی جیایە)", "Titremeyi, yapışmayı ve uzun yakınlığı algılar, tacizciyi hatırlar (sürekli kaçış ayrı bir seçenektir)", "لرزش، چسبیدن و نزدیکی طولانی را تشخیص می‌دهد و مزاحم را به خاطر می‌سپارد (فرار مداوم گزینه‌ای جداست)", "Détecte les secousses, le collage et la proximité prolongée, et mémorise l'harceleur (l'esquive continue est une option à part)", "Detecta sacudidas, pegado y cercanía prolongada y recuerda al acosador (la esquiva continua es otra opción)")
D("الهروب المستمر من المضايقة", "Continuous dodge from harassment", "هەڵاتنی بەردەوام لە ئازاردان", "Tacizden sürekli kaçış", "فرار مداوم از آزار", "Esquive continue du harcèlement", "Esquiva continua del acoso")
D("أول ما أحد يلزق عليك تنتقل بسرعة لأماكن قريبة وتستمر لين يتركك (يشتغل مع مضاد المضايقة)", "As soon as someone sticks to you, you hop between nearby spots until they leave (works with Anti-Harassment)", "هەر کە کەسێک پێوەت بنووسێت بە خێرایی بۆ شوێنی نزیک دەگوازرێیتەوە تا بەجێت دەهێڵێت (لەگەڵ دژە ئازاردان کاردەکات)", "Biri sana yapışınca yakın yerlere hızla atlarsın, o bırakana kadar sürer (Taciz Koruması ile çalışır)", "به محض چسبیدن کسی، سریع بین نقاط نزدیک جابه‌جا می‌شوید تا رهایتان کند (با ضد آزار کار می‌کند)", "Dès que quelqu'un te colle, tu sautes entre des endroits proches jusqu'à ce qu'il parte (avec Anti-harcèlement)", "En cuanto alguien se te pega, saltas entre lugares cercanos hasta que te deje (funciona con Anti-acoso)")
D("يقطع الوصلات التي تربطك باللاعبين", "Cuts links that tie you to other players", "ئەو بەستەرانە دەبڕێت کە تۆ بە یاریزانانەوە دەبەستنەوە", "Seni oyunculara bağlayan bağlantıları keser", "اتصال‌هایی که شما را به بازیکنان وصل می‌کنند قطع می‌کند", "Coupe les liens qui t'attachent aux joueurs", "Corta los enlaces que te atan a otros jugadores")
D("يحذف محركات القوة المفروضة عليك", "Removes force movers imposed on you", "جووڵێنەرە زۆرەملێکانی سەرت لادەبات", "Üzerine uygulanan kuvvet hareketlendiricilerini siler", "نیروهای اجباری اعمال‌شده روی شما را حذف می‌کند", "Supprime les moteurs de force imposés", "Elimina los motores de fuerza impuestos")
D("يمنع السقوط والترنح الإجباري", "Prevents forced falling and stumbling", "ڕێگری لە کەوتن و لەنگبوونی زۆرەملێ دەکات", "Zorla düşmeyi ve sendelemeyi engeller", "از افتادن و تلو‌تلو خوردن اجباری جلوگیری می‌کند", "Empêche les chutes et trébuchements forcés", "Evita caídas y tropiezos forzados")
D("يلغي الجلوس الإجباري بدون مقعد", "Cancels forced sitting without a seat", "دانیشتنی زۆرەملێ بێ کورسی هەڵدەوەشێنێتەوە", "Koltuksuz zorla oturmayı iptal eder", "نشستن اجباری بدون صندلی را لغو می‌کند", "Annule l'assise forcée sans siège", "Cancela el sentarse forzado sin asiento")
D("يرجعك قبل السقوط للفراغ", "Brings you back before falling into the void", "پێش کەوتنە بۆشایی دەتگەڕێنێتەوە", "Boşluğa düşmeden önce seni geri getirir", "قبل از سقوط در خلأ شما را برمی‌گرداند", "Te ramène avant la chute dans le vide", "Te devuelve antes de caer al vacío")
D("يفك تثبيت شخصيتك إذا تجمدت", "Unanchors your character if frozen", "ئەگەر جێگیر کرایت جێگیرییەکە دەکاتەوە", "Donarsan karakterinin sabitliğini çözer", "اگر قفل شدید، قفل شخصیت را باز می‌کند", "Libère ton personnage s'il est figé", "Libera a tu personaje si se congela")
D("يرجع سرعتك ويلغي الشلل", "Restores your speed and cancels paralysis", "خێراییت دەگەڕێنێتەوە و شەلەلبوون هەڵدەوەشێنێتەوە", "Hızını geri verir ve felci iptal eder", "سرعت را برمی‌گرداند و فلج را لغو می‌کند", "Rétablit ta vitesse et annule la paralysie", "Restaura tu velocidad y cancela la parálisis")
D("يرجع كاميرتك إذا أحد خطفها (يعطل المشاهدة)", "Restores your camera if hijacked (disables spectating)", "ئەگەر کەسێک کامێراکەتی دزی دەیگەڕێنێتەوە (سەیرکردن ناچالاک دەکات)", "Biri çalarsa kameranı geri verir (izlemeyi kapatır)", "اگر کسی دوربین را بدزدد برمی‌گرداند (تماشا را غیرفعال می‌کند)", "Rétablit ta caméra si elle est détournée (désactive le spectate)", "Restaura tu cámara si te la secuestran (desactiva espectear)")
D("يعيد النقل المفاجئ (قد يؤثر على لعبتك)", "Reverts sudden teleports (may affect your game)", "گواستنەوەی لەناکاو هەڵدەوەشێنێتەوە (لەوانەیە کار لە یارییەکەت بکات)", "Ani ışınlanmaları geri alır (oyununu etkileyebilir)", "انتقال ناگهانی را برمی‌گرداند (ممکن است روی بازی اثر بگذارد)", "Annule les téléportations soudaines (peut gêner ton jeu)", "Revierte teletransportes bruscos (puede afectar tu juego)")

-- ===== الضبط =====
D("مرن", "Flexible", "نەرم", "Esnek", "منعطف", "Souple", "Flexible")
D("متوازن", "Balanced", "هاوسەنگ", "Dengeli", "متعادل", "Équilibré", "Equilibrado")
D("صارم", "Strict", "توند", "Sıkı", "سخت‌گیر", "Strict", "Estricto")
D("أسطوري", "Legendary", "ئەفسانەیی", "Efsanevi", "افسانه‌ای", "Légendaire", "Legendario")
D("تم تطبيق الإعداد", "Preset applied", "ڕێکخستنەکە جێبەجێکرا", "Ayar uygulandı", "تنظیم اعمال شد", "Réglage appliqué", "Ajuste aplicado")
D("حد سرعة القذف (أقل = أصرم)", "Fling speed limit (lower = stricter)", "سنووری خێرایی فڕێدان (کەمتر = توندتر)", "Fırlatma hız sınırı (düşük = sıkı)", "حد سرعت پرتاب (کمتر = سخت‌گیرتر)", "Limite de vitesse de projection (bas = strict)", "Límite de velocidad de lanzamiento (menos = más estricto)")
D("%d وحدة/ث", "%d u/s", "%d یەکە/چ", "%d birim/sn", "%d واحد/ث", "%d u/s", "%d u/s")
D("حد الدوران", "Spin limit", "سنووری سووڕانەوە", "Dönme sınırı", "حد چرخش", "Limite de rotation", "Límite de giro")
D("حد كشف القاذف (سرعة لاعب آخر)", "Flinger detection limit (other player's speed)", "سنووری دۆزینەوەی فڕێدەر (خێرایی یاریزانی تر)", "Fırlatıcı algılama sınırı (diğer oyuncunun hızı)", "حد تشخیص پرتاب‌کننده (سرعت بازیکن دیگر)", "Seuil de détection des lanceurs (vitesse d'un autre joueur)", "Límite de detección de lanzadores (velocidad de otro jugador)")
D("زمن كشف المضايقة", "Harassment detection time", "کاتی دۆزینەوەی ئازاردان", "Taciz algılama süresi", "زمان تشخیص آزار", "Délai de détection du harcèlement", "Tiempo de detección de acoso")
D("%.1f ث", "%.1f s", "%.1f چ", "%.1f sn", "%.1f ث", "%.1f s", "%.1f s")
D("مسافة كشف المضايقة", "Harassment detection distance", "مەودای دۆزینەوەی ئازاردان", "Taciz algılama mesafesi", "فاصله تشخیص آزار", "Distance de détection du harcèlement", "Distancia de detección de acoso")
D("%.1f وحدة", "%.1f u", "%.1f یەکە", "%.1f birim", "%.1f واحد", "%.1f u", "%.1f u")
D("مسافة الهروب", "Escape distance", "مەودای هەڵاتن", "Kaçış mesafesi", "فاصله فرار", "Distance de fuite", "Distancia de escape")
D("%d وحدة", "%d u", "%d یەکە", "%d birim", "%d واحد", "%d u", "%d u")
D("حد النقل المفاجئ", "Sudden teleport limit", "سنووری گواستنەوەی لەناکاو", "Ani ışınlanma sınırı", "حد انتقال ناگهانی", "Limite de téléportation soudaine", "Límite de teletransporte brusco")
D("اللغة", "Language", "زمان", "Dil", "زبان", "Langue", "Idioma")
D("اختر لغة الواجهة — 7 لغات", "Choose interface language — 7 languages", "زمانی ڕووکار هەڵبژێرە — 7 زمان", "Arayüz dilini seç — 7 dil", "زبان رابط را انتخاب کنید — ۷ زبان", "Choisis la langue — 7 langues", "Elige el idioma — 7 idiomas")
D("تم تغيير اللغة", "Language changed", "زمان گۆڕدرا", "Dil değiştirildi", "زبان تغییر کرد", "Langue modifiée", "Idioma cambiado")
D("الواجهة الآن بالعربية", "The interface is now in Arabic", "ڕووکار ئێستا بە عەرەبییە", "Arayüz artık Arapça", "رابط اکنون عربی است", "L'interface est en arabe", "La interfaz ahora está en árabe")

-- ===== الألوان =====
D("اختر ثيم ألوان مدموجة — يتغير فورًا ويُحفظ", "Pick a blended color theme — applies instantly and is saved", "ڕەنگی تێکەڵ هەڵبژێرە — دەستبەجێ دەگۆڕێت و پاشەکەوت دەکرێت", "Karışık renk teması seç — anında uygulanır ve kaydedilir", "یک تم رنگ ترکیبی انتخاب کنید — فوری اعمال و ذخیره می‌شود", "Choisis un thème de couleurs mélangées — appliqué et sauvegardé", "Elige un tema de colores mezclados — se aplica al instante y se guarda")
D("تم تغيير الثيم", "Theme changed", "ڕووکار گۆڕدرا", "Tema değiştirildi", "تم تغییر کرد", "Thème modifié", "Tema cambiado")
D("ملكي بنفسجي", "Royal Purple", "مۆری شاهانە", "Kraliyet Moru", "بنفش سلطنتی", "Violet royal", "Púrpura real")
D("الجوكر", "The Joker", "جۆکەر", "Joker", "جوکر", "Le Joker", "El Joker")
D("دم وليل", "Blood & Night", "خوێن و شەو", "Kan ve Gece", "خون و شب", "Sang et Nuit", "Sangre y Noche")
D("ذهب وسواد", "Gold & Black", "زێڕ و ڕەش", "Altın ve Siyah", "طلا و سیاه", "Or et Noir", "Oro y Negro")
D("نار وجليد", "Fire & Ice", "ئاگر و بەستەڵەک", "Ateş ve Buz", "آتش و یخ", "Feu et Glace", "Fuego y Hielo")
D("نيون غريب", "Weird Neon", "نیۆنی سەیر", "Garip Neon", "نئون عجیب", "Néon bizarre", "Neón extraño")
D("سم أسود", "Black Venom", "ژەهری ڕەش", "Kara Zehir", "زهر سیاه", "Venin noir", "Veneno negro")
D("فجر كوني", "Cosmic Dawn", "بەرەبەیانی گەردوونی", "Kozmik Şafak", "سپیده‌دم کیهانی", "Aube cosmique", "Alba cósmica")

-- ===== اللاعبون / السجل / معلومات =====
D("وحدة", "u", "یەکە", "birim", "واحد", "u", "u")
D("غير متاح", "N/A", "بەردەست نییە", "Yok", "در دسترس نیست", "Indisponible", "No disponible")
D("  •  مخفي يدويًا", "  •  hidden manually", "  •  بە دەست شاردراوەتەوە", "  •  elle gizlendi", "  •  پنهان دستی", "  •  masqué manuellement", "  •  oculto manualmente")
D("  •  مخفي تلقائيًا", "  •  hidden automatically", "  •  بە خۆکار شاردراوەتەوە", "  •  otomatik gizli", "  •  پنهان خودکار", "  •  masqué automatiquement", "  •  oculto automáticamente")
D("إخفاء", "Hide", "شاردنەوە", "Gizle", "پنهان", "Masquer", "Ocultar")
D("إظهار", "Show", "پیشاندان", "Göster", "نمایش", "Afficher", "Mostrar")
D("مسح السجل", "Clear log", "پاککردنەوەی تۆمار", "Kaydı temizle", "پاک کردن گزارش", "Effacer le journal", "Borrar registro")
D("تم مسح السجل", "Log cleared", "تۆمار پاککرایەوە", "Kayıt temizlendi", "گزارش پاک شد", "Journal effacé", "Registro borrado")
D("صاحب السكربت  •  حساب روبلوكس", "Script owner  •  Roblox account", "خاوەنی سکریپت  •  هەژماری ڕۆبلۆکس", "Script sahibi  •  Roblox hesabı", "صاحب اسکریپت  •  حساب روبلاکس", "Propriétaire du script  •  compte Roblox", "Dueño del script  •  cuenta de Roblox")
D("نسخ", "Copy", "لەبەرگرتنەوە", "Kopyala", "کپی", "Copier", "Copiar")
D("تم النسخ", "Copied", "لەبەرگیرایەوە", "Kopyalandı", "کپی شد", "Copié", "Copiado")
D("الحساب", "Account", "هەژمار", "Hesap", "حساب", "Compte", "Cuenta")
D("حساب تيك توك", "TikTok account", "هەژماری تیکتۆک", "TikTok hesabı", "حساب تیک‌تاک", "Compte TikTok", "Cuenta de TikTok")
D("حساب روبلوكس", "Roblox account", "هەژماری ڕۆبلۆکس", "Roblox hesabı", "حساب روبلاکس", "Compte Roblox", "Cuenta de Roblox")
D("عن السكربت", "About the script", "دەربارەی سکریپت", "Script hakkında", "درباره اسکریپت", "À propos du script", "Acerca del script")
D("ZXCV v7.0 — النسخة الأسطورية.\nافتح أو أخفِ القائمة بزر RightShift أو بزر Z العائم.", "ZXCV v7.0 — Legendary Edition.\nOpen or hide the menu with RightShift or the floating Z button.", "ZXCV v7.0 — وەشانی ئەفسانەیی.\nلیستەکە بکەرەوە یان بشارەوە بە RightShift یان دوگمەی Z.", "ZXCV v7.0 — Efsanevi Sürüm.\nMenüyü RightShift veya yüzen Z düğmesiyle aç/gizle.", "ZXCV v7.0 — نسخه افسانه‌ای.\nمنو را با RightShift یا دکمه شناور Z باز/پنهان کنید.", "ZXCV v7.0 — Édition légendaire.\nOuvre ou masque le menu avec RightShift ou le bouton Z flottant.", "ZXCV v7.0 — Edición legendaria.\nAbre u oculta el menú con RightShift o el botón Z flotante.")
D("كيف يعمل", "How it works", "چۆن کاردەکات", "Nasıl çalışır", "چگونه کار می‌کند", "Comment ça marche", "Cómo funciona")
D("كل شيء يعمل على جهازك أنت فقط: يوقف الحركات العنيفة قبل الفيزياء، ويقطع الوصلات الغريبة، ويلغي تصادم اللاعبين، ويخفي القاذف والمضايق.", "Everything runs on your device only: it stops violent motion before physics, cuts strange links, removes player collisions and hides flingers and harassers.", "هەموو شتێک تەنها لەسەر ئامێرەکەی خۆت کاردەکات: جووڵەی توند پێش فیزیا ڕادەگرێت، بەستەری سەیر دەبڕێت، پێکدادانی یاریزانان لادەبات و فڕێدەر و ئازاردەر دەشارێتەوە.", "Her şey yalnızca senin cihazında çalışır: şiddetli hareketi fizikten önce durdurur, garip bağlantıları keser, oyuncu çarpışmasını kaldırır, fırlatıcı ve tacizciyi gizler.", "همه‌چیز فقط روی دستگاه شما اجرا می‌شود: حرکات شدید را پیش از فیزیک متوقف می‌کند، اتصال‌های عجیب را قطع می‌کند، برخورد بازیکنان را حذف می‌کند و پرتاب‌کننده و مزاحم را پنهان می‌کند.", "Tout tourne uniquement sur ton appareil : stoppe les mouvements violents avant la physique, coupe les liens étranges, annule les collisions et cache lanceurs et harceleurs.", "Todo funciona solo en tu dispositivo: detiene el movimiento violento antes de la física, corta enlaces extraños, anula colisiones y oculta a lanzadores y acosadores.")
D("جديد في v7.0", "New in v7.0", "نوێ لە v7.0", "v7.0'da yeni", "تازه در v7.0", "Nouveau dans v7.0", "Novedades de v7.0")
D("ثيمات ألوان مدموجة (أحمر وأسود وغيرها)، 7 لغات، إشعارات بتصميم جديد، وإصلاح التفعيل الخاطئ للمضادات: صار الكشف يحتاج مهاجمًا فعليًا قربك وإشارات متكررة قبل أي رد فعل.", "Blended color themes (red & black and more), 7 languages, redesigned notifications, and a fix for false triggers: detection now needs a real attacker near you and repeated signals before any reaction.", "ڕەنگی تێکەڵ (سوور و ڕەش و زیاتر)، 7 زمان، ئاگادارکردنەوەی نوێ، و چارەسەری کارپێکردنی هەڵە: ئێستا دۆزینەوە پێویستی بە هێرشکەرێکی ڕاستەقینە لە نزیکت و نیشانەی دووبارە هەیە.", "Karışık renk temaları (kırmızı-siyah ve daha fazlası), 7 dil, yeniden tasarlanan bildirimler ve yanlış tetiklenme düzeltmesi: artık tepki için yakında gerçek bir saldırgan ve tekrarlı sinyaller gerekiyor.", "تم‌های رنگی ترکیبی (قرمز و سیاه و بیشتر)، ۷ زبان، اعلان‌های بازطراحی‌شده و رفع فعال‌شدن اشتباه: اکنون تشخیص به مهاجم واقعی در نزدیکی و سیگنال‌های تکراری نیاز دارد.", "Thèmes de couleurs mélangées (rouge et noir…), 7 langues, notifications redessinées et correction des faux déclenchements : il faut désormais un vrai attaquant proche et des signaux répétés.", "Temas de colores mezclados (rojo y negro y más), 7 idiomas, notificaciones rediseñadas y arreglo de falsas activaciones: ahora hace falta un atacante real cerca y señales repetidas.")
D("آمن بالتصميم", "Safe by design", "پارێزراو بە دیزاین", "Tasarımı gereği güvenli", "ایمن از نظر طراحی", "Sûr par conception", "Seguro por diseño")
D("لا يرسل Remotes ولا يعمل Hooks ولا يزوّر شيئًا. الأشياء التي يتحكم بها السيرفر بالكامل لا يمكن منعها من جهازك.", "It sends no Remotes, makes no Hooks and fakes nothing. Things fully controlled by the server cannot be blocked from your device.", "هیچ Remoteێک نانێرێت، Hook ناکات و هیچ ساختە ناکات. ئەو شتانەی تەواو لەلایەن سێرڤەرەوە کۆنترۆڵ دەکرێن ناتوانرێت لە ئامێرەکەتەوە ڕابگیرێن.", "Remote göndermez, Hook yapmaz, hiçbir şeyi taklit etmez. Tamamen sunucunun kontrol ettiği şeyler cihazından engellenemez.", "Remote نمی‌فرستد، Hook نمی‌کند و چیزی جعل نمی‌کند. چیزهایی که کاملاً توسط سرور کنترل می‌شوند از دستگاه شما قابل جلوگیری نیستند.", "N'envoie aucun Remote, ne fait aucun Hook et ne falsifie rien. Ce que le serveur contrôle entièrement ne peut pas être bloqué depuis ton appareil.", "No envía Remotes, no hace Hooks ni falsifica nada. Lo que el servidor controla por completo no se puede bloquear desde tu dispositivo.")
D("نصيحة", "Tip", "ئامۆژگاری", "İpucu", "نکته", "Astuce", "Consejo")
D("إذا أثّر الدرع على ميزات اللعبة (قواذف، نقل، مشاهدة)، اختر وضع \"مرن\" أو أطفئ الخيار المناسب.", "If the shield affects game features (launchers, teleports, spectating), choose \"Flexible\" or turn off the matching option.", "ئەگەر قەڵغان کار لە تایبەتمەندییەکانی یاری بکات (فڕێدەر، گواستنەوە، تەماشاکردن)، دۆخی «نەرم» هەڵبژێرە یان هەڵبژاردەی گونجاو بکوژێنەوە.", "Kalkan oyun özelliklerini etkilerse (fırlatıcılar, ışınlanma, izleme) \"Esnek\" modunu seç veya ilgili seçeneği kapat.", "اگر سپر روی ویژگی‌های بازی اثر گذاشت (پرتاب‌گرها، انتقال، تماشا) حالت «منعطف» را انتخاب یا گزینه مربوط را خاموش کنید.", "Si le bouclier gêne le jeu (lanceurs, téléportations, spectate), choisis « Souple » ou désactive l'option concernée.", "Si el escudo afecta funciones del juego (lanzadores, teletransportes, espectear), elige «Flexible» o apaga la opción correspondiente.")

-- ===== الإغلاق والإشعارات =====
D("إغلاق ZXCV؟", "Close ZXCV?", "ZXCV دابخرێت؟", "ZXCV kapatılsın mı?", "ZXCV بسته شود؟", "Fermer ZXCV ?", "¿Cerrar ZXCV?")
D("ستتوقف الحماية وتُحذف الواجهة بالكامل.", "Protection will stop and the interface will be removed completely.", "پاراستن دەوەستێت و ڕووکار بە تەواوی دەسڕێتەوە.", "Koruma duracak ve arayüz tamamen kaldırılacak.", "حفاظت متوقف و رابط کاملاً حذف می‌شود.", "La protection s'arrêtera et l'interface sera supprimée.", "La protección se detendrá y la interfaz se eliminará por completo.")
D("إغلاق", "Close", "داخستن", "Kapat", "بستن", "Fermer", "Cerrar")
D("لا", "No", "نەخێر", "Hayır", "خیر", "Non", "No")
D("تم تشغيل ZXCV", "ZXCV started", "ZXCV کارپێکرا", "ZXCV başlatıldı", "ZXCV اجرا شد", "ZXCV démarré", "ZXCV iniciado")
D("الدرع يعمل  •  RightShift لإخفاء القائمة  •  P للطوارئ", "Shield ON  •  RightShift hides the menu  •  P = emergency", "قەڵغان کارایە  •  RightShift بۆ شاردنەوە  •  P بۆ نائاسایی", "Kalkan açık  •  RightShift menüyü gizler  •  P acil durum", "سپر روشن است  •  RightShift برای پنهان کردن منو  •  P اضطراری", "Bouclier actif  •  RightShift masque le menu  •  P = urgence", "Escudo activo  •  RightShift oculta el menú  •  P = emergencia")

-- ===== شاشة التحميل =====
D("نسخة الجوكر الأسطورية", "Legendary Joker Edition", "وەشانی جۆکەری ئەفسانەیی", "Efsanevi Joker Sürümü", "نسخه افسانه‌ای جوکر", "Édition Joker légendaire", "Edición Joker legendaria")
D("جاري خلط الأوراق...", "Shuffling the deck...", "کاغەزەکان تێکەڵ دەکرێن...", "Kartlar karılıyor...", "در حال بر زدن کارت‌ها...", "Mélange des cartes...", "Barajando las cartas...")
D("توزيع الأوراق...", "Dealing the cards...", "کاغەزەکان دابەش دەکرێن...", "Kartlar dağıtılıyor...", "در حال پخش کارت‌ها...", "Distribution des cartes...", "Repartiendo las cartas...")
D("تجهيز الدرع...", "Forging the shield...", "قەڵغان ئامادە دەکرێت...", "Kalkan hazırlanıyor...", "در حال آماده‌سازی سپر...", "Forge du bouclier...", "Forjando el escudo...")
D("الجوكر يراقب اللاعبين...", "The Joker is watching the players...", "جۆکەر چاودێری یاریزانان دەکات...", "Joker oyuncuları izliyor...", "جوکر بازیکنان را زیر نظر دارد...", "Le Joker surveille les joueurs...", "El Joker vigila a los jugadores...")
D("اكتمل التحميل — ابتسم!", "Loaded — smile!", "تەواو بوو — بزەبکە!", "Yüklendi — gülümse!", "بارگذاری شد — لبخند بزن!", "Chargé — souris !", "¡Cargado — sonríe!")
D("اضغط للتخطي", "Tap to skip", "بیگوشە بۆ تێپەڕاندن", "Geçmek için dokun", "برای رد شدن بزنید", "Touche pour passer", "Toca para saltar")

-- ===== شاشة التحميل القديمة =====
D("تخطي ››", "Skip ››", "تێپەڕاندن ››", "Geç ››", "رد کردن ››", "Passer ››", "Saltar ››")
D("البوابة مقفولة...", "The gate is locked...", "دەروازەکە داخراوە...", "Kapı kilitli...", "دروازه قفل است...", "La porte est verrouillée...", "La puerta está cerrada...")
D("السيف يتشكّل...", "The sword is forming...", "شمشێر دروست دەبێت...", "Kılıç şekilleniyor...", "شمشیر شکل می‌گیرد...", "L'épée prend forme...", "La espada toma forma...")
D("السيف يستيقظ...", "The sword awakens...", "شمشێر هەڵدەستێتەوە...", "Kılıç uyanıyor...", "شمشیر بیدار می‌شود...", "L'épée s'éveille...", "La espada despierta...")
D("السيف يدخل القفل...", "The sword enters the lock...", "شمشێر دەچێتە قفڵەوە...", "Kılıç kilide giriyor...", "شمشیر وارد قفل می‌شود...", "L'épée entre dans la serrure...", "La espada entra en la cerradura...")
D("السيف يدوّر القفل...", "The sword turns the lock...", "شمشێر قفڵەکە دەسوڕێنێت...", "Kılıç kilidi çeviriyor...", "شمشیر قفل را می‌چرخاند...", "L'épée tourne la serrure...", "La espada gira la cerradura...")
D("انفتحت البوابة", "The gate is open", "دەروازەکە کرایەوە", "Kapı açıldı", "دروازه باز شد", "La porte est ouverte", "La puerta se abrió")
D("فك القفل الأول...", "Unlocking the first lock...", "یەکەم قفڵ دەکرێتەوە...", "İlk kilit açılıyor...", "باز کردن قفل اول...", "Déverrouillage du premier verrou...", "Abriendo el primer cerrojo...")
D("تفعيل مضاد القذف...", "Enabling Anti-Fling...", "دژە فڕێدان چالاک دەکرێت...", "Fırlatma Koruması açılıyor...", "فعال‌سازی ضد پرتاب...", "Activation Anti-projection...", "Activando Anti-lanzamiento...")
D("تجهيز مضاد المضايقة...", "Preparing Anti-Harassment...", "دژە ئازاردان ئامادە دەکرێت...", "Taciz Koruması hazırlanıyor...", "آماده‌سازی ضد آزار...", "Préparation Anti-harcèlement...", "Preparando Anti-acoso...")
D("تشغيل الرادار...", "Starting the radar...", "ڕادار دەستپێدەکات...", "Radar başlatılıyor...", "روشن کردن رادار...", "Démarrage du radar...", "Iniciando el radar...")
F("أهلاً ", "Welcome ", "بەخێربێیت ", "Hoş geldin ", "خوش آمدی ", "Bienvenue ", "Bienvenido ")

-- ===== أجزاء رسائل الكشف (تُركّب مع أسماء اللاعبين) =====
F("تم قطع وصلة (", "Cut a link (", "بەستەرێک بڕدرا (", "Bir bağlantı kesildi (", "یک اتصال قطع شد (", "Lien coupé (", "Enlace cortado (")
F(") تربطك بلاعب آخر", ") tying you to another player", ") کە بە یاریزانێکی ترەوە دەیبەستیتەوە", ") seni başka bir oyuncuya bağlıyordu", ") که شما را به بازیکن دیگر وصل می‌کرد", ") qui t'attachait à un autre joueur", ") que te ataba a otro jugador")
F("تم حظر محرك (", "Blocked a mover (", "جووڵێنەرێک قەدەغە کرا (", "Bir hareketlendirici engellendi (", "یک نیروی اجباری مسدود شد (", "Moteur bloqué (", "Motor bloqueado (")
F(") مفروض عليك", ") forced on you", ") کە بەسەرتدا سەپێنرابوو", ") üzerine uygulanıyordu", ") که بر شما اعمال شده بود", ") imposé sur toi", ") impuesto sobre ti")
F(" كرر الهجوم — تم إخفاؤه حتى تظهره يدويًا", " repeated the attack — hidden until you show them manually", " هێرشەکەی دووبارە کردەوە — دەشاردرێتەوە تا بە دەست پیشانی بدەیتەوە", " saldırıyı tekrarladı — elle gösterene kadar gizlendi", " حمله را تکرار کرد — تا نمایش دستی پنهان است", " a récidivé — masqué jusqu'à ce que tu l'affiches", " repitió el ataque — oculto hasta que lo muestres")
F(" محظور طوال الجلسة", " banned for the session", " بۆ ئەم دانیشتنە قەدەغەکرا", " oturum boyunca engellendi", " برای کل نشست مسدود شد", " banni pour la session", " vetado toda la sesión")
F("تم إيقاف قذفة بقوة", "Stopped a fling of force", "فڕێدانێک ڕاگیرا بە هێزی", "Bir fırlatma durduruldu, güç", "یک پرتاب متوقف شد، قدرت", "Projection stoppée, force", "Lanzamiento detenido, fuerza")
F("  •  المهاجم: ", "  •  attacker: ", "  •  هێرشکەر: ", "  •  saldırgan: ", "  •  مهاجم: ", "  •  attaquant : ", "  •  atacante: ")
F(" يحرّك أجزاءه بعنف قربك — تم تحييده", " moves their parts violently near you — neutralized", " بەشەکانی بە توندی لە نزیکت دەجووڵێنێت — بێ کاریگەر کرا", " parçalarını yakınında şiddetle oynatıyor — etkisiz hale getirildi", " اجزایش را نزدیک شما شدید حرکت می‌دهد — خنثی شد", " bouge ses pièces violemment près de toi — neutralisé", " mueve sus piezas con violencia cerca de ti — neutralizado")
F("قطعة سائبة سريعة قربك — تم إلغاء تصادمها", "A fast loose part near you — its collision was disabled", "پارچەیەکی خێرا لە نزیکت — پێکدادانەکەی لابرا", "Yakınında hızlı bir serbest parça — çarpışması iptal edildi", "یک قطعه رهای سریع نزدیک شما — برخوردش لغو شد", "Pièce libre rapide près de toi — collision désactivée", "Pieza suelta rápida cerca de ti — colisión desactivada")
F(" لازم عليك — هروب مستمر بين الأماكن القريبة", " is stuck on you — continuous dodging between nearby spots", " پێوەت نوسا — هەڵاتنی بەردەوام لە نێوان شوێنە نزیکەکان", " sana yapıştı — yakın yerler arasında sürekli kaçış", " به شما چسبیده — فرار مداوم بین نقاط نزدیک", " te colle — esquive continue entre des endroits proches", " se te pegó — esquiva continua entre lugares cercanos")
F("المضايق طلع من اللعبة", "The harasser left the game", "ئازاردەر لە یارییەکە چووە دەرەوە", "Tacizci oyundan çıktı", "مزاحم از بازی خارج شد", "L'harceleur a quitté le jeu", "El acosador salió del juego")
F("المضايق تركك — رجعت لوضعك الطبيعي", "The harasser left you — back to normal", "ئازاردەر بەجێی هێشتیت — گەڕایتەوە دۆخی ئاسایی", "Tacizci seni bıraktı — normale döndün", "مزاحم رهایتان کرد — به حالت عادی برگشتید", "L'harceleur t'a laissé — retour à la normale", "El acosador te dejó — volviste a la normalidad")
F("تم سحبك من الهاوية", "You were pulled back from the void", "لە بۆشاییەکە ڕاکێشرایتەوە", "Boşluktan geri çekildin", "از خلأ بیرون کشیده شدید", "Tu as été sorti du vide", "Te sacaron del vacío")
F("تم التراجع عن نقل مفاجئ", "A sudden teleport was reverted", "گواستنەوەیەکی لەناکاو هەڵوەشایەوە", "Ani bir ışınlanma geri alındı", "یک انتقال ناگهانی برگردانده شد", "Une téléportation soudaine a été annulée", "Se revirtió un teletransporte brusco")
F("تم فك تثبيت شخصيتك", "Your character was unanchored", "جێگیرکردنی کارەکتەرەکەت کرایەوە", "Karakterinin sabitliği çözüldü", "قفل شخصیت شما باز شد", "Ton personnage a été libéré", "Tu personaje fue liberado")
F("تم إلغاء الشلل الإجباري", "Forced paralysis was cancelled", "شەلەلبوونی زۆرەملێ هەڵوەشایەوە", "Zorla felç iptal edildi", "فلج اجباری لغو شد", "Paralysie forcée annulée", "Parálisis forzada cancelada")
F("تمت استعادة سرعة مشيك", "Your walk speed was restored", "خێرایی ڕۆیشتنت گەڕایەوە", "Yürüme hızın geri yüklendi", "سرعت راه رفتن شما بازیابی شد", "Ta vitesse de marche a été rétablie", "Se restauró tu velocidad al caminar")
F("تم إلغاء جلوس إجباري", "A forced sit was cancelled", "دانیشتنێکی زۆرەملێ هەڵوەشایەوە", "Zorla oturma iptal edildi", "نشستن اجباری لغو شد", "Assise forcée annulée", "Se canceló un sentarse forzado")
F("تم إرجاع كاميرتك بعد أن خطفها ", "Your camera was restored after it was hijacked by ", "کامێراکەت گەڕایەوە دوای ئەوەی دزرابوو لەلایەن ", "Kameran geri verildi, şu kişi çalmıştı: ", "دوربین شما پس از ربوده شدن توسط این فرد برگردانده شد: ", "Ta caméra a été rétablie après avoir été détournée par ", "Tu cámara fue restaurada tras ser secuestrada por ")
F(" يحاول قذفك — تم إخفاؤه وتصفير حركته", " is trying to fling you — hidden and motion zeroed", " هەوڵی فڕێدانت دەدات — شاردرایەوە و جووڵەی سفر کرا", " seni fırlatmaya çalışıyor — gizlendi ve hareketi sıfırlandı", " می‌خواهد شما را پرتاب کند — پنهان و حرکتش صفر شد", " essaie de te projeter — masqué et mouvement annulé", " intenta lanzarte — oculto y movimiento anulado")
F(" التصق بك", " stuck to you", " پێوەت نوسا", " sana yapıştı", " به شما چسبید", " s'est collé à toi", " se te pegó")
F(" كان يضايقك", " was harassing you", " ئازاری دەدایت", " seni rahatsız ediyordu", " مزاحم شما بود", " te harcelait", " te estaba acosando")
F(" — هروب ", " — escaped ", " — هەڵاتن ", " — kaçış ", " — فرار ", " — fuite de ", " — escape de ")
F(" وحدة وإخفاؤه", " units and hid them", " یەکە و شاردنەوەی", " birim ve gizlendi", " واحد و پنهان شد", " unités et masqué", " unidades y ocultado")
F("الوضع: ", "Mode: ", "دۆخ: ", "Mod: ", "حالت: ", "Mode : ", "Modo: ")
F("الحساب: ", "Account: ", "هەژمار: ", "Hesap: ", "حساب: ", "Compte : ", "Cuenta: ")
D("حظر للجلسة", "Session ban", "قەدەغەی دانیشتن", "Oturum engeli", "مسدود در نشست", "Bannissement de session", "Veto de sesión")
table.sort(FKEYS, function(a, b) return #a > #b end)

---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------
local FONTMAP = {
    [Enum.Font.Gotham]       = Enum.Font.SourceSansSemibold,
    [Enum.Font.GothamMedium] = Enum.Font.SourceSansSemibold,
    [Enum.Font.GothamBold]   = Enum.Font.SourceSansBold,
    [Enum.Font.GothamBlack]  = Enum.Font.SourceSansBold,
    [Enum.Font.Code]         = Enum.Font.SourceSansSemibold,
}

local function new(class, props, parent)
    local o = Instance.new(class)
    props = props or {}
    if class == "TextLabel" or class == "TextButton" then
        if props.Font then props.Font = FONTMAP[props.Font] or props.Font end
        if props.TextSize then props.TextSize = math.floor(props.TextSize * 1.18 + 0.5) end
        if props.Text then props.Text = TR(props.Text) end
    end
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function tween(o, t, props, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function loop(o, t, props, style)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), props)
    tw:Play()
    return tw
end

local function corner(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) end
local function round(o) return new("UICorner", { CornerRadius = UDim.new(1, 0) }, o) end
local function stroke(o, col, th, tr)
    return new("UIStroke", { Color = col, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function lbl(parent, t)
    local d = {
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left, Text = "",
    }
    for k, v in pairs(t) do d[k] = v end
    return new("TextLabel", d, parent)
end
local function RGB(r, g, b) return Color3.fromRGB(r, g, b) end
local function KP(t, c) return ColorSequenceKeypoint.new(t, c) end
local function NK(t, v) return NumberSequenceKeypoint.new(t, v) end

local C = {
    bg     = RGB(66, 54, 170),
    panel  = RGB(104, 92, 218),
    panel2 = RGB(150, 138, 244),
    accent = RGB(196, 148, 255),
    accent2= RGB(64, 242, 255),
    gold   = RGB(255, 222, 112),
    good   = RGB(84, 255, 178),
    bad    = RGB(255, 98, 128),
    warn   = RGB(255, 208, 88),
    text   = RGB(255, 255, 255),
    dim    = RGB(228, 224, 255),
    off    = RGB(116, 110, 182),
}

-- ألوان إضافية للثيمات
C.bgA = RGB(86, 74, 206)
C.bgB = RGB(160, 92, 236)
C.ink = C.ink

-- ثيمات الألوان المدموجة (كل ثيم يخلط لونين أو أكثر)
local THEMES = {
    { name = "ملكي بنفسجي", c = {
        bg = RGB(66, 54, 170), panel = RGB(104, 92, 218), panel2 = RGB(150, 138, 244), accent = RGB(196, 148, 255),
        accent2 = RGB(64, 242, 255), gold = RGB(255, 222, 112), dim = RGB(228, 224, 255), off = RGB(116, 110, 182),
        bgA = RGB(86, 74, 206), bgB = RGB(160, 92, 236), ink = C.ink } },
    { name = "الجوكر", c = {
        bg = RGB(30, 10, 58), panel = RGB(74, 30, 124), panel2 = RGB(116, 62, 176), accent = RGB(178, 84, 255),
        accent2 = RGB(120, 255, 70), gold = RGB(255, 226, 70), dim = RGB(228, 216, 255), off = RGB(90, 62, 134),
        bgA = RGB(40, 10, 76), bgB = RGB(10, 78, 44), ink = RGB(22, 8, 50) } },
    { name = "دم وليل", c = {
        bg = RGB(20, 6, 8), panel = RGB(70, 10, 18), panel2 = RGB(120, 24, 32), accent = RGB(255, 44, 64),
        accent2 = RGB(255, 112, 96), gold = RGB(255, 200, 160), dim = RGB(255, 216, 216), off = RGB(112, 40, 46),
        bgA = RGB(8, 8, 10), bgB = RGB(156, 10, 30), ink = RGB(30, 4, 8) } },
    { name = "ذهب وسواد", c = {
        bg = RGB(14, 12, 8), panel = RGB(52, 42, 18), panel2 = RGB(102, 84, 30), accent = RGB(255, 200, 60),
        accent2 = RGB(255, 240, 170), gold = RGB(255, 226, 90), dim = RGB(255, 244, 214), off = RGB(90, 76, 40),
        bgA = RGB(10, 10, 10), bgB = RGB(136, 102, 10), ink = RGB(30, 22, 0) } },
    { name = "نار وجليد", c = {
        bg = RGB(14, 18, 48), panel = RGB(32, 62, 124), panel2 = RGB(64, 104, 176), accent = RGB(255, 112, 40),
        accent2 = RGB(90, 225, 255), gold = RGB(255, 200, 90), dim = RGB(226, 240, 255), off = RGB(60, 84, 132),
        bgA = RGB(176, 30, 28), bgB = RGB(20, 84, 176), ink = RGB(16, 16, 50) } },
    { name = "نيون غريب", c = {
        bg = RGB(32, 0, 52), panel = RGB(94, 22, 124), panel2 = RGB(144, 52, 176), accent = RGB(255, 40, 210),
        accent2 = RGB(170, 255, 20), gold = RGB(255, 255, 90), dim = RGB(255, 225, 255), off = RGB(102, 42, 124),
        bgA = RGB(74, 0, 104), bgB = RGB(0, 114, 84), ink = RGB(30, 0, 40) } },
    { name = "سم أسود", c = {
        bg = RGB(4, 16, 10), panel = RGB(16, 58, 32), panel2 = RGB(28, 100, 54), accent = RGB(60, 255, 120),
        accent2 = RGB(200, 255, 60), gold = RGB(230, 255, 150), dim = RGB(214, 255, 226), off = RGB(30, 82, 52),
        bgA = RGB(4, 8, 6), bgB = RGB(12, 116, 52), ink = RGB(2, 26, 12) } },
    { name = "فجر كوني", c = {
        bg = RGB(18, 10, 54), panel = RGB(54, 42, 136), panel2 = RGB(104, 78, 196), accent = RGB(255, 110, 200),
        accent2 = RGB(80, 200, 255), gold = RGB(255, 190, 100), dim = RGB(236, 230, 255), off = RGB(72, 62, 142),
        bgA = RGB(30, 20, 116), bgB = RGB(226, 88, 124), ink = RGB(24, 12, 70) } },
}

-- تعتيم الثيمات (ما عدا الملكي الأصلي) حتى تكون ألوانها أهدأ ومعتمة شوي
do
    local K = { bg = 0.7, panel = 0.72, panel2 = 0.74, bgA = 0.72, bgB = 0.74, accent = 0.86, accent2 = 0.86, gold = 0.88, off = 0.8 }
    for i = 2, #THEMES do
        for k, f in pairs(K) do
            local v = THEMES[i].c[k]
            if v then THEMES[i].c[k] = Color3.new(v.R * f, v.G * f, v.B * f) end
        end
    end
end

-- تفضيلات المستخدم (تُحفظ مع الإعدادات)
local P = { lang = "ar", theme = 1 }

local function applyTheme(i)
    local th = THEMES[i] or THEMES[1]
    for k, v in pairs(th.c) do C[k] = v end
end


local conns = {}
local function bind(signal, fn)
    local c = signal:Connect(fn)
    conns[#conns + 1] = c
    return c
end

---------------------------------------------------------------------
-- State
---------------------------------------------------------------------
local S = {
    Master = true, AntiFling = true, AntiFlinger = true, AntiCollide = true, AntiBang = true, AntiAttach = true,
    AntiBodyMover = true, BangDodge = true, AntiTrip = true, AntiSit = true, AntiVoid = true, AntiAnchor = true,
    AntiFreeze = false, AntiTeleport = false, AntiCamera = false,
}
-- القيم الافتراضية "متوازن" (الأسطوري القديم كان شديد الحساسية ويفعّل المضاد لوحده)
local T = { FlingVel = 120, SpinVel = 50, BangTime = 1.5, BangDist = 3.5, Escape = 16, TpDist = 80, FlingerVel = 150 }
local stats = { blocked = 0, start = os.clock(), last = -100 }
local counts = {}
local recent = {}
local UI = { modLabels = {}, renderers = {}, sliders = {}, mainConns = {} }

local Root, Main, rootScale
local isOpen = false
local refreshStatus, setOpen, askClose

local KIND_AR = {
    ["Anti-Fling"] = "مضاد القذف", ["Anti-Flinger"] = "مضاد القاذفين", ["Anti-Bang"] = "مضاد المضايقة",
    ["Anti-Attach"] = "مضاد الالتصاق", ["Anti-BodyMover"] = "مضاد المحركات", ["Anti-Sit"] = "مضاد الجلوس",
    ["Anti-Void"] = "مضاد الهاوية", ["Anti-Anchor"] = "مضاد التجميد", ["Anti-Freeze"] = "مضاد الشلل",
    ["Anti-Teleport"] = "مضاد النقل", ["Anti-Camera"] = "مضاد خطف الكاميرا", ["System"] = "النظام",
}

---------------------------------------------------------------------
-- GUI root
---------------------------------------------------------------------
local gui = new("ScreenGui", {
    Name = "ZXCV", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true, DisplayOrder = 999,
})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
local okParent = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not okParent or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

local rotors = {}
local function spin(o, speed) rotors[#rotors + 1] = { o = o, s = speed } end
bind(RunService.RenderStepped, function(dt)
    for i = #rotors, 1, -1 do
        local r = rotors[i]
        if r.o.Parent then r.o.Rotation = (r.o.Rotation + r.s * dt) % 360
        else table.remove(rotors, i) end
    end
end)

local function glowStroke(parent, thickness, speed)
    local s = new("UIStroke", { Thickness = thickness or 2, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
    local g = new("UIGradient", {
        Color = ColorSequence.new({ KP(0, C.accent), KP(0.33, C.accent2), KP(0.66, C.gold), KP(1, C.accent) }),
    }, s)
    spin(g, speed or 120)
    return s
end

-- fake radial glow = concentric translucent circles
local function orb(parent, col, size, pos, layers, tr, z)
    local h = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1, ZIndex = z or 1,
    }, parent)
    local list = {}
    for i = 1, layers do
        local s = 1 - (i - 1) / layers * 0.85
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(s, s),
            BackgroundColor3 = col, BackgroundTransparency = tr, BorderSizePixel = 0, ZIndex = z or 1,
        }, h)
        round(f)
        list[i] = f
    end
    return h, list
end

local function makeDraggable(handle, target)
    local dragging, dStart, tStart
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dStart, tStart = true, i.Position, target.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    bind(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dStart
            target.Position = UDim2.new(tStart.X.Scale, tStart.X.Offset + d.X, tStart.Y.Scale, tStart.Y.Offset + d.Y)
        end
    end)
end

-- click ripple on any button
local function ripple(btn)
    btn.ClipsDescendants = true
    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            local px = i.Position.X - btn.AbsolutePosition.X
            local py = i.Position.Y - btn.AbsolutePosition.Y
            local r = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(px, py), Size = UDim2.fromOffset(0, 0),
                BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = btn.ZIndex + 3,
            }, btn)
            round(r)
            local m = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 2.6
            tween(r, 0.6, { Size = UDim2.fromOffset(m, m), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
            task.delay(0.65, function() r:Destroy() end)
        end
    end)
end

-- staggered pop-in for every card of a page
local function cascade(body)
    if not body then return end
    local i = 0
    for _, c in ipairs(body:GetChildren()) do
        if c:IsA("GuiObject") then
            local sc = c:FindFirstChild("CS") or new("UIScale", { Name = "CS" }, c)
            sc.Scale = 0.82
            i += 1
            task.delay(i * 0.045, function()
                if sc.Parent then tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Back) end
            end)
        end
    end
end

---------------------------------------------------------------------
-- Roblox account avatar (retried until it loads)
---------------------------------------------------------------------
local avatarImages, avatarUrl = {}, nil
local function bindAvatar(img)
    avatarImages[#avatarImages + 1] = img
    local ph = lbl(img, {
        Name = "ph", Size = UDim2.fromScale(1, 1), Text = "S", Font = Enum.Font.GothamBlack, TextSize = 26,
        TextXAlignment = Enum.TextXAlignment.Center, ZIndex = (img.ZIndex or 1) + 1,
    })
    if avatarUrl then img.Image = avatarUrl; ph:Destroy() end
end
task.spawn(function()
    for _ = 1, 8 do
        local ok, id = pcall(function() return Players:GetUserIdFromNameAsync(ROBLOX_USER) end)
        if ok and id then
            local ok2, url = pcall(function()
                return (Players:GetUserThumbnailAsync(id, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150))
            end)
            if not (ok2 and url) then url = "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150" end
            avatarUrl = url
            for _, img in ipairs(avatarImages) do
                if img.Parent then
                    img.Image = url
                    local ph = img:FindFirstChild("ph")
                    if ph then ph:Destroy() end
                end
            end
            return
        end
        task.wait(2)
    end
end)

---------------------------------------------------------------------
-- Toasts
---------------------------------------------------------------------
local toastW = math.clamp(((workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X) or 900) - 20, 220, 310)
local toastHolder = new("Frame", {
    BackgroundTransparency = 1, Size = UDim2.new(0, toastW, 1, -20), Position = UDim2.new(1, -(toastW + 10), 0, 10), ZIndex = 50,
}, gui)
new("UIListLayout", {
    Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right,
}, toastHolder)

local TOAST_H, TOAST_LIFE = 68, 4.2
local toastActive, toastList, toastSeq = {}, {}, 0

local function dismissToast(t)
    if t.dead then return end
    t.dead = true
    toastActive[t.key] = nil
    for i, x in ipairs(toastList) do if x == t then table.remove(toastList, i) break end end
    if not t.wrap.Parent then return end
    tween(t.inner, 0.38, { Position = UDim2.new(1.2, 0, 0, 0), GroupTransparency = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
    task.delay(0.3, function()
        if t.wrap.Parent then tween(t.wrap, 0.28, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quint) end
    end)
    task.delay(0.65, function() if t.wrap.Parent then t.wrap:Destroy() end end)
end

-- إشعارات v7: تنزلق من اليمين، أيقونة نابضة، شريط وقت، تتكدّس بسلاسة، والمكرر يتجمّع (×2) بدل ما يزدحم
local function notify(title, text, col)
    if not gui.Parent then return end
    col = col or C.accent2
    local key = tostring(title) .. "|" .. tostring(text)

    local ex = toastActive[key]
    if ex and not ex.dead then
        ex.count += 1
        ex.token += 1
        local tk = ex.token
        ex.badge.Text = "×" .. ex.count
        ex.badge.Visible = true
        ex.tl.Size = UDim2.new(1, 0, 0, 3)
        tween(ex.tl, TOAST_LIFE, { Size = UDim2.new(0, 0, 0, 3) }, Enum.EasingStyle.Linear)
        ex.stroke.Thickness = 3.5
        tween(ex.stroke, 0.4, { Thickness = 1.5 })
        ex.inner.Position = UDim2.new(0, -8, 0, 0)
        tween(ex.inner, 0.4, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Back)
        task.delay(TOAST_LIFE, function() if ex.token == tk then dismissToast(ex) end end)
        return
    end
    if #toastList >= 4 then dismissToast(toastList[1]) end

    toastSeq += 1
    local wrap = new("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, LayoutOrder = -toastSeq, ZIndex = 51 }, toastHolder)
    local inner = new("CanvasGroup", {
        Position = UDim2.new(1.2, 0, 0, 0), Size = UDim2.new(1, 0, 0, TOAST_H), BackgroundTransparency = 1,
        GroupTransparency = 1, BorderSizePixel = 0, ZIndex = 52,
    }, wrap)
    corner(inner, 14)
    local strokeObj = stroke(inner, col, 1.5, 0.3)

    local bgf = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 52 }, inner)
    new("UIGradient", {
        Color = ColorSequence.new(C.panel, Color3.new(C.bg.R * 0.75, C.bg.G * 0.75, C.bg.B * 0.75)), Rotation = 25,
    }, bgf)
    -- توهّج لون الإشعار من اليسار
    local glowf = new("Frame", { Size = UDim2.new(0, 120, 1, 0), BackgroundColor3 = col, BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = 53 }, inner)
    new("UIGradient", { Transparency = NumberSequence.new({ NK(0, 0), NK(1, 1) }) }, glowf)
    new("Frame", { Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 54 }, inner)

    -- الأيقونة
    local ic = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, -1), Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = col, BackgroundTransparency = 0.8, BorderSizePixel = 0, ZIndex = 54,
    }, inner)
    round(ic)
    stroke(ic, col, 1.5, 0.1)
    if col == C.good then
        local function arm(x, y, w, h, r)
            new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0.5, y), Size = UDim2.fromOffset(w, h), Rotation = r, BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 55 }, ic)
        end
        arm(-4.5, 1.5, 3.5, 9, -45)
        arm(3, 0, 3.5, 16, 45)
    else
        lbl(ic, { Size = UDim2.fromScale(1, 1), Text = (col == C.bad or col == C.warn) and "!" or "i", Font = Enum.Font.GothamBlack, TextSize = 17, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 55 })
    end
    -- نبضة حلقية عند الظهور
    local pr = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(34, 34), BackgroundTransparency = 1, ZIndex = 54 }, ic)
    round(pr)
    local prs = stroke(pr, col, 2, 0.1)
    tween(pr, 0.9, { Size = UDim2.fromOffset(62, 62) }, Enum.EasingStyle.Quad)
    tween(prs, 0.9, { Transparency = 1 })

    lbl(inner, { Position = UDim2.fromOffset(60, 8), Size = UDim2.new(1, -112, 0, 18), Text = title, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 55 })
    lbl(inner, { Position = UDim2.fromOffset(60, 27), Size = UDim2.new(1, -72, 0, 32), Text = text, TextSize = 11, TextColor3 = C.dim, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 55 })
    local badge = lbl(inner, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.fromOffset(40, 16), Text = "", Font = Enum.Font.Code, TextSize = 11, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Right, Visible = false, ZIndex = 55 })

    -- شريط الوقت
    local tl = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 56 }, inner)
    new("UIGradient", { Transparency = NumberSequence.new({ NK(0, 0), NK(1, 0.6) }) }, tl)
    tween(tl, TOAST_LIFE, { Size = UDim2.new(0, 0, 0, 3) }, Enum.EasingStyle.Linear)

    -- لمعة تمر على الإشعار
    local sh = new("Frame", { Size = UDim2.new(0, 50, 1, 0), Position = UDim2.new(0, -60, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.8, BorderSizePixel = 0, ZIndex = 57, Rotation = 0 }, inner)
    new("UIGradient", { Transparency = NumberSequence.new({ NK(0, 1), NK(0.5, 0), NK(1, 1) }) }, sh)

    -- اضغط على الإشعار لإغلاقه
    local t = { key = key, wrap = wrap, inner = inner, tl = tl, badge = badge, stroke = strokeObj, count = 1, token = 1, dead = false }
    toastActive[key] = t
    toastList[#toastList + 1] = t
    local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 60 }, inner)
    hit.MouseButton1Click:Connect(function() dismissToast(t) end)

    -- دخول: تتوسع الخانة أولًا ثم ينزلق الإشعار بارتداد
    tween(wrap, 0.3, { Size = UDim2.new(1, 0, 0, TOAST_H) }, Enum.EasingStyle.Quint)
    task.delay(0.1, function()
        if not inner.Parent then return end
        tween(inner, 0.6, { Position = UDim2.new(0, 0, 0, 0), GroupTransparency = 0 }, Enum.EasingStyle.Back)
        strokeObj.Thickness = 4
        tween(strokeObj, 0.6, { Thickness = 1.5 })
        tween(sh, 0.9, { Position = UDim2.new(1, 10, 0, 0) }, Enum.EasingStyle.Sine)
    end)
    task.delay(TOAST_LIFE + 0.1, function() if t.token == 1 then dismissToast(t) end end)
end

---------------------------------------------------------------------
-- DETECTION / LOGGING
---------------------------------------------------------------------
local lastDet = {}
local logData = {}
local function addLog(kind, msg, col, replay)
    local e = replay
    if not e then
        e = { kind = kind, msg = msg, col = col, ck = os.clock(), tm = os.date("%H:%M:%S") }
        logData[#logData + 1] = e
        if #logData > 60 then table.remove(logData, 1) end
    end
    local page = UI.logs
    if not page then return end
    local row = new("Frame", {
        Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.panel,
        BackgroundTransparency = 0.15, LayoutOrder = -math.floor(e.ck * 100), BorderSizePixel = 0,
    }, page)
    corner(row, 8)
    new("Frame", { Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = e.col or C.bad, BorderSizePixel = 0 }, row)
    local t = lbl(row, {
        Size = UDim2.new(1, -16, 0, 0), Position = UDim2.fromOffset(12, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Text = string.format("[%s]  %s — %s", e.tm, TR(KIND_AR[e.kind] or e.kind), TR(e.msg)), Font = Enum.Font.Code, TextSize = 11,
        TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
    })
    new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, t)
end

local function detect(kind, msg)
    stats.blocked += 1
    stats.last = os.clock()
    counts[kind] = (counts[kind] or 0) + 1
    if UI.modLabels[kind] then UI.modLabels[kind].Text = "×" .. counts[kind] end
    local now = os.clock()
    recent[#recent + 1] = now
    if now - (lastDet[kind] or 0) < 1.5 then return end
    lastDet[kind] = now
    addLog(kind, msg)
    notify(KIND_AR[kind] or kind, msg, C.bad)
    if UI.pulse then UI.pulse(C.bad) end
end

---------------------------------------------------------------------
-- SAVED SETTINGS (only if the executor supports files)
---------------------------------------------------------------------
local HttpService = game:GetService("HttpService")
local CFG_FILE = "ZXCV_v7.json"
local canFS = (typeof(writefile) == "function") and (typeof(readfile) == "function") and (typeof(isfile) == "function")

if canFS then
    pcall(function()
        if isfile(CFG_FILE) then
            local data = HttpService:JSONDecode(readfile(CFG_FILE))
            if type(data) == "table" then
                for k, v in pairs(data.S or {}) do if type(S[k]) == "boolean" and type(v) == "boolean" then S[k] = v end end
                for k, v in pairs(data.T or {}) do if type(T[k]) == "number" and type(v) == "number" then T[k] = v end end
                local pr = data.P
                if type(pr) == "table" then
                    if type(pr.lang) == "string" and LANG_IDX[pr.lang] then P.lang = pr.lang end
                    if type(pr.theme) == "number" and THEMES[pr.theme] then P.theme = pr.theme end
                end
            end
        end
    end)
    S.Master = true
    task.spawn(function()
        local last = ""
        while gui.Parent do
            task.wait(3)
            pcall(function()
                local a = {}
                for k, v in pairs(S) do a[#a + 1] = k .. "=" .. tostring(v) end
                for k, v in pairs(T) do a[#a + 1] = k .. "=" .. tostring(v) end
                a[#a + 1] = "lang=" .. P.lang
                a[#a + 1] = "theme=" .. tostring(P.theme)
                table.sort(a)
                local sig = table.concat(a, ";")
                if sig ~= last then
                    last = sig
                    writefile(CFG_FILE, HttpService:JSONEncode({ S = S, T = T, P = P }))
                end
            end)
        end
    end)
end

LANG = P.lang
applyTheme(P.theme)
local function savePrefs()
    if canFS then pcall(function() writefile(CFG_FILE, HttpService:JSONEncode({ S = S, T = T, P = P })) end) end
end

---------------------------------------------------------------------
-- PROTECTION ENGINE v7
---------------------------------------------------------------------
local char, hrp, hum
local lastSafe, lastPos, prevV
local spawnTime, safeTimer, sitT, scanT = 0, 0, 0, 0
local origWS = 16
local charConn
local bangS = {}
local hist, histT, stabUntil, attackers, lastFlag = {}, 0, 0, {}, {}
local ghostUntil, ghosted = {}, {}   -- ghostUntil[p] = math.huge  => hidden manually
local partsOf = {}
local lastLoose, flS = -100, {}   -- آخر قطعة سائبة مشبوهة + عداد إشارات القاذفين
local nearestPlayer               -- تُعرّف لاحقًا
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local BODYMOVERS = {
    BodyVelocity = true, BodyPosition = true, BodyGyro = true, BodyThrust = true, BodyAngularVelocity = true,
    BodyForce = true, RocketPropulsion = true, AlignPosition = true, AlignOrientation = true, LinearVelocity = true,
    VectorForce = true, AngularVelocity = true, LineForce = true, Torque = true,
}

local function applyTrip()
    if not hum or not hum.Parent then return end
    local en = not (S.Master and S.AntiTrip)
    pcall(function()
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, en)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, en)
    end)
end

local function isForeign(part)
    if not part or not part:IsA("BasePart") then return false end
    if char and part:IsDescendantOf(char) then return false end
    local m = part:FindFirstAncestorOfClass("Model")
    return m ~= nil and Players:GetPlayerFromCharacter(m) ~= nil
end

local function jointParts(d)
    if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
        return d.Part0, d.Part1
    elseif d:IsA("Constraint") then
        return d.Attachment0 and d.Attachment0.Parent, d.Attachment1 and d.Attachment1.Parent
    end
end

local function inspectLink(d)
    if not d.Parent or not char then return end
    if not (S.Master and S.AntiAttach) then return end
    local p0, p1 = jointParts(d)
    if not p0 and not p1 then return end
    local mine = (p0 and p0:IsDescendantOf(char)) or (p1 and p1:IsDescendantOf(char))
    if mine and (isForeign(p0) or isForeign(p1)) then
        local cls = d.ClassName
        d:Destroy()
        detect("Anti-Attach", "تم قطع وصلة (" .. cls .. ") تربطك بلاعب آخر")
    end
end

local function scanLinks()
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") then inspectLink(d) end
    end
end

-- returns ground position below `pos`, or nil if there is none nearby
local function findGround(pos)
    local filter = { char }
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then filter[#filter + 1] = p.Character end
    end
    rayParams.FilterDescendantsInstances = filter
    local hit = workspace:Raycast(pos + Vector3.new(0, 8, 0), Vector3.new(0, -60, 0), rayParams)
    if hit then return hit.Position + Vector3.new(0, 3.5, 0) end
    return nil
end

-- picks the escape spot (on solid ground) that is farthest from every other player
local function pickEscape(fromPos, awayDir, escDist)
    local best, bestScore
    for _, ang in ipairs({ 0, 50, -50, 100, -100, 150, -150, 180 }) do
        local dir = CFrame.Angles(0, math.rad(ang), 0):VectorToWorldSpace(awayDir)
        local cand = fromPos + dir * escDist
        local g = findGround(cand)
        if g and math.abs(g.Y - fromPos.Y) < 35 then
            local score = math.huge
            for _, p in ipairs(Players:GetPlayers()) do
                local r = p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if r then score = math.min(score, (r.Position - g).Magnitude) end
            end
            if not bestScore or score > bestScore then best, bestScore = g, score end
        end
    end
    return best or (fromPos + awayDir * escDist)
end

local function harden(part)
    pcall(function()
        part.Massless = true
        part.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0, 0, 0, 0)
    end)
end

local function watchOther(p)
    if p == LP then return end
    local function hook(c)
        local set = {}
        partsOf[p] = set
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") then set[d] = true; harden(d) end
        end
        bind(c.DescendantAdded, function(d)
            if d:IsA("BasePart") then set[d] = true; harden(d) end
            if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") then
                task.delay(0.1, inspectLink, d)
            end
        end)
        bind(c.DescendantRemoving, function(d) set[d] = nil end)
    end
    if p.Character then hook(p.Character) end
    bind(p.CharacterAdded, hook)
end

local function bindChar(c)
    char = c
    hrp = c:WaitForChild("HumanoidRootPart", 10)
    hum = c:WaitForChild("Humanoid", 10)
    spawnTime = os.clock()
    sitT, prevV = 0, nil
    hist, histT, stabUntil = {}, 0, 0
    if hrp then lastSafe = hrp.CFrame; lastPos = hrp.Position end
    if hum then origWS = hum.WalkSpeed end
    applyTrip()
    if charConn then charConn:Disconnect() end
    charConn = c.DescendantAdded:Connect(function(d)
        if os.clock() - spawnTime < 2 or not S.Master then return end
        -- محركات اللعبة نفسها (بدون لاعب قريب) ما نلمسها
        if S.AntiBodyMover and BODYMOVERS[d.ClassName] and not d:FindFirstAncestorOfClass("Tool") and nearestPlayer and nearestPlayer(80) then
            local cls = d.ClassName
            task.defer(function()
                if d.Parent then
                    d:Destroy()
                    detect("Anti-BodyMover", "تم حظر محرك (" .. cls .. ") مفروض عليك")
                end
            end)
        elseif d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") then
            task.delay(0.1, inspectLink, d)
        end
    end)
    conns[#conns + 1] = charConn
end

if LP.Character then task.spawn(bindChar, LP.Character) end
bind(LP.CharacterAdded, bindChar)
for _, p in ipairs(Players:GetPlayers()) do watchOther(p) end
bind(Players.PlayerAdded, watchOther)
bind(Players.PlayerRemoving, function(p)
    bangS[p] = nil; attackers[p] = nil; lastFlag[p] = nil; ghostUntil[p] = nil; ghosted[p] = nil; partsOf[p] = nil; flS[p] = nil
    if UI.radarDots and UI.radarDots[p] then UI.radarDots[p]:Destroy(); UI.radarDots[p] = nil end
end)

-- ============================================================================
-- ENGINE v6 — طبقات حماية متعددة
--  1) عزل الفيزياء: أجزاء اللاعبين الآخرين بلا تصادم + بلا كتلة + تصفير أي حركة عنيفة
--  2) حارس الحركة: يفحص سرعتك ودورانك قبل/أثناء/بعد الفيزياء (3 مرات كل إطار)
--  3) رجوع ذكي لموقع قديم نظيف + تثبيت الحركة بعد أي ضربة
--  4) تحديد المهاجم (الأقرب وقت الضربة) وإخفاؤه، ولو تكرر يُحظر طوال الجلسة
--  5) مضاد مضايقة متعدد الإشارات: اهتزاز، التصاق، قرب طويل + ذاكرة وهروب أبعد كل مرة
-- ============================================================================
local function killMotion()
    if not (char and hrp and hrp.Parent) then return end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    for _, d in ipairs(char:GetChildren()) do
        if d:IsA("BasePart") then
            d.AssemblyLinearVelocity = Vector3.zero
            d.AssemblyAngularVelocity = Vector3.zero
        end
    end
end

local function flagAttacker(p, secs)
    local now = os.clock()
    if now - (lastFlag[p] or -100) > 3 then
        lastFlag[p] = now
        attackers[p] = (attackers[p] or 0) + 1
        if attackers[p] >= 4 and ghostUntil[p] ~= math.huge then
            ghostUntil[p] = math.huge
            notify("حظر للجلسة", p.DisplayName .. " كرر الهجوم — تم إخفاؤه حتى تظهره يدويًا", C.bad)
            addLog("System", p.DisplayName .. " محظور طوال الجلسة", C.bad)
            return
        end
    end
    if ghostUntil[p] ~= math.huge then
        ghostUntil[p] = math.max(ghostUntil[p] or 0, now + secs)
    end
end

nearestPlayer = function(radius)
    local best, bd = nil, radius
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if r and hrp then
                local d = (r.Position - hrp.Position).Magnitude
                if d < bd then best, bd = p, d end
            end
        end
    end
    return best
end

local function pickRollback(now)
    for i = #hist, 1, -1 do
        if now - hist[i].t >= 0.35 then return hist[i].cf end
    end
    return lastSafe or hrp.CFrame
end

-- حارس الحركة: حدود تتكيف مع WalkSpeed حقك (أقوى بكثير من رقم ثابت)
local function flingCheck()
    if not (S.Master and S.AntiFling and char and hrp and hrp.Parent and hum and hum.Health > 0) then return false end
    local now = os.clock()
    if now - spawnTime < 1.0 then prevV = hrp.AssemblyLinearVelocity; return false end

    local v, w = hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity
    local flat = Vector3.new(v.X, 0, v.Z)
    local seated = hum.SeatPart ~= nil
    local ws = math.max(hum.WalkSpeed, 16)
    local flatLimit = seated and (T.FlingVel * 2.5) or math.min(T.FlingVel, ws * 2.2 + 20)
    local upLimit = seated and (T.FlingVel * 2) or math.max(75, T.FlingVel * 0.9)
    local dFlat = prevV and (flat - Vector3.new(prevV.X, 0, prevV.Z)).Magnitude or 0
    local spike = dFlat > T.FlingVel * 0.45 and flat.Magnitude > 30
    local spinning = (not seated) and w.Magnitude > T.SpinVel
    local bad = flat.Magnitude > flatLimit or v.Y > upLimit or spinning or spike
    prevV = v

    if not bad then return false end

    -- v7: بدون لاعب قريب (أو قطعة سائبة مشبوهة) هذي حركة من اللعبة نفسها (قاذف/منصة/سرعة)، مو هجوم
    local extreme = flat.Magnitude > flatLimit * 2.5 or v.Y > upLimit * 2.5 or w.Magnitude > T.SpinVel * 3
    if not extreme and not nearestPlayer(40) and (now - lastLoose) > 3 then return false end

    local peak = math.max(flat.Magnitude, v.Y, w.Magnitude)
    killMotion()
    if not seated then
        hrp.CFrame = pickRollback(now)
        lastPos = hrp.Position -- حتى ما يعتبرها مضاد النقل هجوم
        pcall(function()
            hum.PlatformStand = false
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
    end
    prevV = Vector3.zero
    stabUntil = now + 0.5

    local culprit = nearestPlayer(25)
    if culprit then
        flagAttacker(culprit, 15)
        local cr = culprit.Character and culprit.Character:FindFirstChild("HumanoidRootPart")
        if cr then
            cr.AssemblyLinearVelocity = Vector3.zero
            cr.AssemblyAngularVelocity = Vector3.zero
        end
    end
    detect("Anti-Fling", string.format("تم إيقاف قذفة بقوة %.0f%s", peak, culprit and ("  •  المهاجم: " .. culprit.DisplayName) or ""))
    return true
end

-- Stepped = قبل الفيزياء
bind(RunService.Stepped, function()
    local now = os.clock()
    pcall(flingCheck)
    if now < stabUntil then pcall(killMotion) end

    local collide = S.Master and S.AntiCollide
    local myPos = (hrp and hrp.Parent) and hrp.Position or nil
    for p, set in pairs(partsOf) do
        local gh = ghostUntil[p] and ghostUntil[p] > now
        local oc = p.Character
        local root = oc and oc:FindFirstChild("HumanoidRootPart")
        local oh = oc and oc:FindFirstChildOfClass("Humanoid")
        local oseat = oh and oh.SeatPart ~= nil
        local near = (myPos and root) and (root.Position - myPos).Magnitude < 45 or false
        local hot = false
        for part in pairs(set) do
            if part.Parent then
                if collide or gh then part.CanCollide = false end
                if collide and near and not oseat then
                    local lv, av = part.AssemblyLinearVelocity, part.AssemblyAngularVelocity
                    local lspeed = Vector3.new(lv.X, math.max(lv.Y, 0), lv.Z).Magnitude -- السقوط الحر ما يُحسب
                    if lspeed > math.max(70, T.FlingerVel) or av.Magnitude > math.max(30, T.SpinVel * 1.6) then
                        part.AssemblyLinearVelocity = Vector3.zero
                        part.AssemblyAngularVelocity = Vector3.zero
                        hot = true
                    end
                end
                if gh then part.LocalTransparencyModifier = 1
                elseif ghosted[p] then part.LocalTransparencyModifier = 0 end
            end
        end
        if hot and S.AntiFlinger then
            if not gh then detect("Anti-Flinger", p.DisplayName .. " يحرّك أجزاءه بعنف قربك — تم تحييده") end
            flagAttacker(p, 12)
        end
        if gh ~= (ghosted[p] or false) then
            if oh then
                pcall(function()
                    oh.DisplayDistanceType = gh and Enum.HumanoidDisplayDistanceType.None or Enum.HumanoidDisplayDistanceType.Viewer
                end)
            end
        end
        ghosted[p] = gh or nil
    end
end)

-- فحص إضافي قبل الرسم (بعد الفيزياء)
bind(RunService.RenderStepped, function() pcall(flingCheck) end)

-- حماية من القطع السائبة: هاكرات يقذفون بقطع ما تابعة لأي لاعب
local looseParts, looseT = {}, 0
local looseParams = OverlapParams.new()
looseParams.FilterType = Enum.RaycastFilterType.Exclude

local function scanLoose()
    looseParams.FilterDescendantsInstances = { char }
    local mineRoot = hrp.AssemblyRootPart
    for _, part in ipairs(workspace:GetPartBoundsInRadius(hrp.Position, 30, looseParams)) do
        if not looseParts[part] and part.CanCollide and not part.Anchored and part.AssemblyRootPart ~= mineRoot and not isForeign(part) then
            local pv = part.AssemblyLinearVelocity
            local rel = hrp.Position - part.Position
            local dist = rel.Magnitude
            local closing = (dist > 0.1) and pv:Dot(rel.Unit) or 0
            -- لازم القطعة تندفع نحوك فعلًا (مو أي قطعة تمر بسرعة)
            if (dist < 22 and closing > math.max(90, T.FlingerVel)) or (dist < 12 and part.AssemblyAngularVelocity.Magnitude > math.max(60, T.SpinVel * 2)) then
                looseParts[part] = os.clock() + 5
                lastLoose = os.clock()
                detect("Anti-Flinger", "قطعة سائبة سريعة قربك — تم إلغاء تصادمها")
            end
        end
    end
end

bind(RunService.Stepped, function()
    local now = os.clock()
    local on = S.Master and S.AntiFlinger
    for part, untilT in pairs(looseParts) do
        if not part.Parent then
            looseParts[part] = nil
        elseif not on or now > untilT then
            part.CanCollide = true
            looseParts[part] = nil
        else
            part.CanCollide = false
        end
    end
end)

---------------------------------------------------------------------
-- الهروب المستمر: إذا أحد التصق بك، تنتقل لأماكن قريبة بسرعة وبدون توقف
-- لين يتركك (يعني ما يلحقك أحد)
---------------------------------------------------------------------
local dodge = nil
local HOP_EVERY = 0.05 -- ثانية بين كل نقلة والثانية

local function endDodge(msg)
    dodge = nil
    if msg then notify("مضاد المضايقة", msg, C.good) end
end

local function startDodge(p, now)
    if dodge then
        dodge.who[p] = true
        dodge.chase = now
        return
    end
    dodge = { who = { [p] = true }, start = now, chase = now, nextHop = 0, trail = {}, hops = 0, fails = 0 }
    detect("Anti-Bang", p.DisplayName .. " لازم عليك — هروب مستمر بين الأماكن القريبة")
end

local function hopOnce(now)
    -- جهة بعيدة عن المهاجمين
    local awaySum = Vector3.zero
    for p in pairs(dodge.who) do
        local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if r then awaySum += (hrp.Position - r.Position) * Vector3.new(1, 0, 1) end
    end
    local base = (awaySum.Magnitude > 0.1) and awaySum.Unit or hrp.CFrame.LookVector * Vector3.new(1, 0, 1)

    local filter = { char }
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl.Character then filter[#filter + 1] = pl.Character end
    end
    rayParams.FilterDescendantsInstances = filter
    local cur = hrp.Position
    local fh = workspace.FallenPartsDestroyHeight
    local function groundY(x, z)
        local hit = workspace:Raycast(Vector3.new(x, cur.Y + 8, z), Vector3.new(0, -40, 0), rayParams)
        return hit and hit.Position.Y
    end

    -- ما نقفز إلا لمكان محاط بأرض من كل الجهات (يعني بعيد عن الحافات والفراغ)
    local need = (dodge.fails >= 3) and 4 or 6
    local best, bestScore
    for _ = 1, 6 do
        local dir = CFrame.Angles(0, math.rad(math.random(-140, 140)), 0):VectorToWorldSpace(base)
        local c = cur + dir * (math.random(40, 110) / 10) -- من 4 إلى 11 وحدة فقط
        local gy = groundY(c.X, c.Z)
        if gy and math.abs(gy - (cur.Y - 3.5)) < 6 and not (fh > -1e5 and gy < fh + 120) then
            local support = 0
            for k = 0, 7 do
                local a = k * math.pi / 4
                local y2 = groundY(c.X + math.cos(a) * 7, c.Z + math.sin(a) * 7)
                if y2 and math.abs(y2 - gy) < 5 then support += 1 end
            end
            if support >= need and (not bestScore or support > bestScore) then
                best, bestScore = Vector3.new(c.X, gy + 3.5, c.Z), support
                if support == 8 then break end
            end
        end
    end
    if not best then
        dodge.fails += 1
        return
    end
    dodge.fails = 0
    local look = hrp.CFrame.LookVector
    killMotion()
    hrp.CFrame = CFrame.new(best, best + Vector3.new(look.X, 0, look.Z))
    hrp.AssemblyLinearVelocity = Vector3.zero
    lastPos = hrp.Position
    stabUntil = now + 0.3
    dodge.hops += 1
    dodge.trail[#dodge.trail + 1] = { t = now, pos = best }
end

-- ترجع true إذا الهروب شغال هذا الإطار
local function stepDodge(now)
    if not dodge then return false end
    if not (S.BangDodge and S.AntiBang) or hum.SeatPart or now - dodge.start > 90 then
        endDodge()
        return false
    end
    -- سجل النقلات الأخيرة (آخر ثانية تقريباً)
    local trail = dodge.trail
    while trail[1] and now - trail[1].t > 1 do table.remove(trail, 1) end

    -- هل المهاجم لسا يلحقني؟ (قريب من مكاني الحالي أو من أي مكان مرّيت فيه قبل لحظات)
    local chased, alive = false, false
    for p in pairs(dodge.who) do
        local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if r and p.Parent then
            alive = true
            ghostUntil[p] = math.max(ghostUntil[p] or 0, now + 4)
            local pos = r.Position
            if (pos - hrp.Position).Magnitude < 9 then
                chased = true
            else
                for _, tp in ipairs(trail) do
                    if (pos - tp.pos).Magnitude < 9 then chased = true; break end
                end
            end
        end
    end
    if chased then dodge.chase = now end
    if not alive then
        endDodge("المضايق طلع من اللعبة")
        return false
    end
    if now - dodge.chase > 2 then
        endDodge("المضايق تركك — رجعت لوضعك الطبيعي")
        return false
    end
    if now >= dodge.nextHop then
        dodge.nextHop = now + HOP_EVERY
        hopOnce(now)
    end
    return true
end

local function engineStep(dt)
    if not (S.Master and char and hrp and hrp.Parent and hum and hum.Health > 0 and lastSafe) then return end
    local now = os.clock()
    local sp = now - spawnTime
    if sp < 1.0 then prevV = hrp.AssemblyLinearVelocity; return end

    local flung = flingCheck()
    local v, w = hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity
    local fh = workspace.FallenPartsDestroyHeight
    local vFlat = Vector3.new(v.X, math.max(v.Y, 0), v.Z).Magnitude
    local seated = hum.SeatPart ~= nil

    -- سجل المواقع النظيفة (للرجوع)
    if not flung then
        safeTimer += dt
        histT += dt
        local calm = vFlat < 30 and w.Magnitude < 15 and hum.FloorMaterial ~= Enum.Material.Air
        if calm and not (fh > -1e5 and hrp.Position.Y < fh + 150) then
            if safeTimer > 0.2 then lastSafe = hrp.CFrame; safeTimer = 0 end
            if histT >= 0.1 then
                hist[#hist + 1] = { t = now, cf = hrp.CFrame }
                if #hist > 30 then table.remove(hist, 1) end
                histT = 0
            end
        end
    end

    -- Anti-Void
    if S.AntiVoid and fh > -1e5 and hrp.Position.Y < fh + 60 then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = lastSafe + Vector3.new(0, 3, 0)
        detect("Anti-Void", "تم سحبك من الهاوية")
    end

    -- Anti-Teleport
    if S.AntiTeleport and lastPos and (hrp.Position - lastPos).Magnitude > T.TpDist then
        hrp.CFrame = CFrame.new(lastPos)
        detect("Anti-Teleport", "تم التراجع عن نقل مفاجئ")
    end
    lastPos = hrp.Position

    -- Anti-Anchor
    if S.AntiAnchor and sp > 3 and hrp.Anchored and nearestPlayer(80) then
        hrp.Anchored = false
        detect("Anti-Anchor", "تم فك تثبيت شخصيتك")
    end

    -- Anti-Freeze
    if S.AntiFreeze then
        if hum.PlatformStand and not hum.SeatPart then
            hum.PlatformStand = false
            detect("Anti-Freeze", "تم إلغاء الشلل الإجباري")
        end
        if hum.WalkSpeed > 0 then origWS = hum.WalkSpeed
        elseif origWS > 0 and sp > 3 then
            hum.WalkSpeed = origWS
            detect("Anti-Freeze", "تمت استعادة سرعة مشيك")
        end
    end

    -- Anti-Sit
    if S.AntiSit and hum.Sit and not hum.SeatPart and nearestPlayer(60) then
        sitT += dt
        if sitT > 0.6 then
            sitT = 0
            hum.Sit = false
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            detect("Anti-Sit", "تم إلغاء جلوس إجباري")
        end
    else
        sitT = 0
    end

    -- Anti-Camera
    if S.AntiCamera and not seated then
        local cam = workspace.CurrentCamera
        local sub = cam and cam.CameraSubject
        if sub and sub ~= hum then
            local m = sub:FindFirstAncestorOfClass("Model")
            local pl = m and Players:GetPlayerFromCharacter(m)
            if pl and pl ~= LP then
                cam.CameraSubject = hum
                detect("Anti-Camera", "تم إرجاع كاميرتك بعد أن خطفها " .. pl.DisplayName)
            end
        end
    end

    looseT += dt
    if looseT > 0.1 then
        looseT = 0
        if S.AntiFlinger then pcall(scanLoose) end
    end

    -- فحص الوصلات الغريبة
    if stepDodge(now) then return end

    scanT += dt
    if scanT > 0.35 then
        scanT = 0
        if S.AntiAttach then scanLinks() end
    end

    -- اللاعبون الآخرون
    local mySpeed = hrp.AssemblyLinearVelocity.Magnitude
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local oc = p.Character
            local r = oc and oc:FindFirstChild("HumanoidRootPart")
            if r then
                local oh = oc:FindFirstChildOfClass("Humanoid")
                local oseat = oh and oh.SeatPart ~= nil
                local rel = hrp.CFrame:PointToObjectSpace(r.Position)
                local dist = rel.Magnitude
                local gone = ghostUntil[p] and ghostUntil[p] > now

                -- ANTI-FLINGER: سرعة، دوران، أو اندفاع نحوك
                if S.AntiFlinger and dist < 90 and not oseat then
                    local rv = r.AssemblyLinearVelocity
                    local rs = Vector3.new(rv.X, math.max(rv.Y, 0), rv.Z).Magnitude
                    local ang = r.AssemblyAngularVelocity.Magnitude
                    local closing = (dist > 0.1) and rv:Dot((hrp.Position - r.Position).Unit) or 0
                    local raw = rs > T.FlingerVel or ang > T.SpinVel * 1.6 or (dist < 35 and closing > T.FlingerVel * 0.6)
                    flS[p] = raw and ((flS[p] or 0) + 1) or 0
                    -- لازم الإشارة تتكرر عدة إطارات (أو تكون عنيفة جدًا) قبل ما نعتبره مهاجمًا
                    local hostile = flS[p] >= 3 or rs > T.FlingerVel * 3 or ang > T.SpinVel * 5
                    if hostile then
                        if not gone then
                            detect("Anti-Flinger", p.DisplayName .. " يحاول قذفك — تم إخفاؤه وتصفير حركته")
                        end
                        flagAttacker(p, 12)
                        r.AssemblyLinearVelocity = Vector3.zero
                        r.AssemblyAngularVelocity = Vector3.zero
                    elseif gone and ghostUntil[p] ~= math.huge and dist < 50 then
                        r.AssemblyLinearVelocity = Vector3.zero
                        r.AssemblyAngularVelocity = Vector3.zero
                    end
                end

                -- ANTI-BANG: عينات كل 0.1 ثانية (ثابتة رغم تقطيع الشبكة)
                if S.AntiBang and not hum.SeatPart then
                    local st = bangS[p]
                    if not st then
                        st = { acc = 0, t = 0, fl = {}, sign = 0, mem = -100, reps = 0, glue = 0, relS = rel, distS = dist }
                        bangS[p] = st
                    end
                    st.acc += dt
                    if st.acc >= 0.1 then
                        local ds = st.acc
                        st.acc = 0
                        local relSpeed = (rel - st.relS).Magnitude / ds
                        local dr = (dist - st.distS) / ds
                        st.relS, st.distS = rel, dist

                        local near = dist < T.BangDist + 1
                        local remembered = (now - st.mem) < 45
                        local fl = st.fl -- أوقات تغيّر اتجاه الحركة (ذهاب/إياب) خلال آخر 1.5 ثانية
                        while fl[1] and now - fl[1] > 1.5 do table.remove(fl, 1) end
                        if near then
                            if mySpeed < 10 then
                                if math.abs(dr) > 4 then
                                    local sg = (dr > 0) and 1 or -1
                                    if st.sign ~= 0 and sg ~= st.sign then fl[#fl + 1] = now end
                                    st.sign = sg
                                end
                                if relSpeed > 4 then st.t += ds else st.t = math.max(0, st.t - ds) end
                            end
                            -- ملتصق بك وأنت تتحرك (لازم قريب جدًا وثابت لفترة طويلة)
                            if dist < 2.2 and relSpeed < 1.2 and mySpeed > 6 then st.glue += ds
                            else st.glue = math.max(0, st.glue - ds * 2) end
                        else
                            st.t = math.max(0, st.t - ds * 2)
                            st.glue = 0
                            if dist > T.BangDist + 4 then st.sign = 0; table.clear(fl) end
                        end

                        -- v7: مجرد مرور لاعب أو وقوفه بجانبك ما يكفي. لازم اهتزاز سريع متكرر أو التصاق طويل
                        local needT = remembered and math.max(0.8, T.BangTime * 0.6) or math.max(1.2, T.BangTime)
                        local needFlips = remembered and 4 or 5
                        local thrust = #fl >= needFlips
                        local lingering = st.t >= needT and #fl >= 3
                        local glued = st.glue > math.max(6, T.BangTime * 4)

                        if near and (thrust or lingering or glued) then
                            if now - st.mem > 120 then st.reps = 0 end
                            st.reps += 1
                            st.t, st.sign, st.glue, st.mem = 0, 0, 0, now
                            table.clear(fl)
                            if S.BangDodge then
                                flagAttacker(p, 25)
                                startDodge(p, now)
                                hopOnce(now)
                                return
                            end
                            local esc = math.min(T.Escape * (1 + 0.5 * math.min(st.reps - 1, 4)), 70)
                            local away = (hrp.Position - r.Position) * Vector3.new(1, 0, 1)
                            local look = hrp.CFrame.LookVector
                            away = (away.Magnitude > 0.1) and away.Unit or -Vector3.new(look.X, 0, look.Z).Unit
                            local target = pickEscape(hrp.Position, away, esc)
                            killMotion()
                            hrp.CFrame = CFrame.new(target, target + look)
                            stabUntil = now + 0.3
                            r.AssemblyLinearVelocity = Vector3.zero
                            flagAttacker(p, 25)
                            detect("Anti-Bang", p.DisplayName .. (glued and " التصق بك" or " كان يضايقك") .. " — هروب " .. math.floor(esc) .. " وحدة وإخفاؤه")
                        elseif near and #fl >= 3 and (ghostUntil[p] or 0) < now + 4 then
                            ghostUntil[p] = now + 4   -- إخفاء فوري أول ما يبدأ الشك
                        end
                    end
                end
            end
        end
    end
end

bind(RunService.Heartbeat, function(dt)
    pcall(engineStep, dt)
end)

---------------------------------------------------------------------
-- MAIN WINDOW
---------------------------------------------------------------------
local function paintOrb()
    if not UI.orbText then return end
    local now, n = os.clock(), 0
    for i = #recent, 1, -1 do
        if now - recent[i] > 8 then table.remove(recent, i) else n += 1 end
    end
    local state, txt, sub, col
    if not S.Master then state, txt, sub, col = "off", "متوقف", "الدرع معطّل", C.bad
    elseif n == 0 then state, txt, sub, col = "safe", "آمن", "لا توجد تهديدات", C.good
    elseif n < 3 then state, txt, sub, col = "alert", "تنبيه", "تم صد نشاط مشبوه", C.warn
    else state, txt, sub, col = "danger", "خطر", "هجوم! الدرع صامد", C.bad end
    if UI.orbSub then UI.orbSub.Text = TR(sub) end
    if UI.orbState == state then return end
    UI.orbState = state
    UI.orbText.Text = TR(txt)
    UI.orbText.TextColor3 = col
    tween(UI.coreStroke, 0.3, { Color = col })
    for _, f in ipairs(UI.glowLayers) do tween(f, 0.3, { BackgroundColor3 = col }) end
    if UI.coreScale then
        UI.coreScale.Scale = 1.25
        tween(UI.coreScale, 0.6, { Scale = 1 }, Enum.EasingStyle.Elastic)
    end
end

local function buildMain()
    local outerBind = bind
    local bind = function(sig, fn) -- كل اتصالات القائمة تُسجَّل لتنفصل عند إعادة البناء (تغيير لغة/ثيم)
        local c = outerBind(sig, fn)
        UI.mainConns[#UI.mainConns + 1] = c
        return c
    end
    UI.modLabels, UI.renderers, UI.sliders = {}, {}, {}
    local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(900, 500)
    local W = math.min(600, vp.X - 16)
    local H = math.min(390, vp.Y - 16)
    UI.W, UI.H = W, H

    Root = new("Frame", {
        Name = "Root", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, Visible = false, ZIndex = 10,
    }, gui)
    rootScale = new("UIScale", { Scale = 0.8 }, Root)

    UI.glows, UI.glowTr = {}, {}
    for i, ex in ipairs({ 10, 24, 42 }) do
        local g = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, ex, 1, ex),
            BackgroundColor3 = (i == 2) and C.accent2 or C.accent, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1,
        }, Root)
        corner(g, 16 + ex / 2)
        UI.glows[i], UI.glowTr[i] = g, 0.82 + i * 0.03
        loop(g, 2.2 + i * 0.5, { Size = UDim2.new(1, ex + 16, 1, ex + 16) })
    end

    Main = new("CanvasGroup", {
        Name = "Main", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
        GroupTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
    }, Root)
    corner(Main, 16)
    local myMain = Main
    local bgGrad = new("UIGradient", { Color = ColorSequence.new(C.bgA, C.bgB), Rotation = 45 }, Main)
    spin(bgGrad, 9)
    glowStroke(Main, 2.5, 80)

    -- aurora bands
    for i, cfg in ipairs({ { 0.25, C.accent2, -12 }, { 0.72, C.gold, 10 } }) do
        local band = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, cfg[1]), Size = UDim2.new(1.8, 0, 0, 120),
            Rotation = cfg[3], BackgroundColor3 = cfg[2], BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 1,
        }, Main)
        new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NK(0, 1), NK(0.5, 0), NK(1, 1) }) }, band)
        loop(band, 4 + i * 1.5, { Position = UDim2.fromScale(0.5 + ((i == 1) and 0.06 or -0.06), cfg[1] + 0.08), Rotation = -cfg[3] })
    end

    -- rising sparkles
    for i = 1, 24 do
        task.spawn(function()
            task.wait(math.random() * 4)
            local sz = math.random(2, 5)
            local d = new("Frame", {
                Size = UDim2.fromOffset(sz, sz), BackgroundColor3 = (i % 3 == 0) and C.gold or ((i % 3 == 1) and Color3.new(1, 1, 1) or C.accent2),
                BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1, Rotation = 45,
            }, Main)
            while myMain.Parent and gui.Parent do
                local x = math.random()
                d.Position = UDim2.fromScale(x, 1.02)
                d.BackgroundTransparency = 0.25
                local t = math.random(60, 110) / 10
                tween(d, t, { Position = UDim2.fromScale(x + (math.random() - 0.5) * 0.1, -0.05), BackgroundTransparency = 1, Rotation = 225 }, Enum.EasingStyle.Linear)
                task.wait(t)
            end
        end)
    end

    ------------------------------------------------ effects used by open/close/detect
    local function shockwave(col, from, to, th, t)
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(from, from),
            BackgroundTransparency = 1, ZIndex = 20,
        }, Root)
        round(f)
        local st = stroke(f, col, th, 0)
        tween(f, t, { Size = UDim2.fromOffset(to, to) }, Enum.EasingStyle.Quad)
        tween(st, t, { Transparency = 1 })
        task.delay(t + 0.05, function() f:Destroy() end)
    end
    local function burst(n)
        for k = 1, n do
            local a = math.random() * 6.283
            local dist = math.random(140, 300)
            local sz = math.random(4, 9)
            local d = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(sz, sz), Rotation = 45,
                BackgroundColor3 = (k % 3 == 0) and C.gold or ((k % 3 == 1) and Color3.new(1, 1, 1) or C.accent2),
                BorderSizePixel = 0, ZIndex = 30,
            }, Root)
            tween(d, 0.9, { Position = UDim2.new(0.5, math.cos(a) * dist, 0.5, math.sin(a) * dist), BackgroundTransparency = 1, Rotation = 405 }, Enum.EasingStyle.Quad)
            task.delay(1, function() d:Destroy() end)
        end
    end
    UI.shockwave, UI.burst = shockwave, burst

    UI.pulse = function(col)
        if not isOpen or not Main then return end
        for i, g in ipairs(UI.glows) do
            g.BackgroundColor3 = col
            g.BackgroundTransparency = 0.4
            tween(g, 0.7, { BackgroundTransparency = UI.glowTr[i], BackgroundColor3 = (i == 2) and C.accent2 or C.accent })
        end
        task.spawn(function()
            for _ = 1, 6 do
                Main.Position = UDim2.fromOffset(math.random(-3, 3), math.random(-3, 3))
                task.wait(0.02)
            end
            Main.Position = UDim2.new()
        end)
    end

    ------------------------------------------------ header
    local header = new("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, ZIndex = 5, ClipsDescendants = true }, Main)
    makeDraggable(header, Root)
    local line = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 6 }, header)
    new("UIGradient", {
        Color = ColorSequence.new({ KP(0, C.accent), KP(0.5, C.accent2), KP(1, C.gold) }),
        Transparency = NumberSequence.new({ NK(0, 1), NK(0.2, 0.1), NK(0.8, 0.1), NK(1, 1) }),
    }, line)

    local logo = new("Frame", { Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 6 }, header)
    corner(logo, 9)
    new("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2), Rotation = 45 }, logo)
    glowStroke(logo, 1.5, 200)
    lbl(logo, { Size = UDim2.fromScale(1, 1), Text = "Z", TextSize = 18, TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBlack, ZIndex = 7 })
    loop(logo, 1.2, { Rotation = 6 })

    -- ZXCV title: each letter bobs with its own gradient
    for i, ch in ipairs({ "Z", "X", "C", "V" }) do
        local l = lbl(header, {
            Position = UDim2.fromOffset(52 + (i - 1) * 15, 5), Size = UDim2.fromOffset(16, 22), Text = ch,
            Font = Enum.Font.GothamBlack, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6,
        })
        local g = new("UIGradient", { Color = ColorSequence.new({ KP(0, C.accent2), KP(0.5, Color3.new(1, 1, 1)), KP(1, C.gold) }) }, l)
        spin(g, 110)
        task.delay(i * 0.15, function()
            if l.Parent then loop(l, 0.7, { Position = UDim2.fromOffset(52 + (i - 1) * 15, 1) }) end
        end)
    end
    lbl(header, { Position = UDim2.fromOffset(52, 27), Size = UDim2.fromOffset(190, 16), Text = "النسخة الأسطورية  •  v7.0", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.gold, ZIndex = 6 })

    local pillF = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -82, 0.5, 0), Size = UDim2.fromOffset(112, 26), BackgroundColor3 = C.panel, ZIndex = 6 }, header)
    round(pillF)
    UI.pillStroke = stroke(pillF, C.good, 1.5, 0)
    UI.pillDot = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = C.good, BorderSizePixel = 0, ZIndex = 7 }, pillF)
    round(UI.pillDot)
    loop(UI.pillDot, 0.8, { BackgroundTransparency = 0.7, Size = UDim2.fromOffset(11, 11) })
    UI.pillText = lbl(pillF, { Position = UDim2.fromOffset(25, 0), Size = UDim2.new(1, -28, 1, 0), Text = "محمي", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.good, ZIndex = 7 })
    UI.fps = lbl(header, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -202, 0.5, 0), Size = UDim2.fromOffset(60, 14), Text = "-- FPS", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6 })

    local function hbtn(txt, xOff, col, fn)
        local b = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOff, 0.5, 0), Size = UDim2.fromOffset(28, 28),
            BackgroundColor3 = C.panel2, Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = col,
            AutoButtonColor = false, ZIndex = 8,
        }, header)
        corner(b, 8)
        ripple(b)
        b.MouseEnter:Connect(function() tween(b, 0.15, { BackgroundColor3 = col, TextColor3 = C.bg }) end)
        b.MouseLeave:Connect(function() tween(b, 0.15, { BackgroundColor3 = C.panel2, TextColor3 = col }) end)
        b.MouseButton1Click:Connect(fn)
    end
    hbtn("X", -10, C.bad, function() askClose() end)
    hbtn("-", -44, C.gold, function() setOpen(false) end)

    task.spawn(function()
        while myMain.Parent and gui.Parent do
            task.wait(3.5)
            if not myMain.Parent then break end
            local sh = new("Frame", { Size = UDim2.new(0, 90, 1, 0), Position = UDim2.new(0, -100, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.75, BorderSizePixel = 0, ZIndex = 5 }, header)
            new("UIGradient", { Transparency = NumberSequence.new({ NK(0, 1), NK(0.5, 0), NK(1, 1) }) }, sh)
            tween(sh, 1.2, { Position = UDim2.new(1, 10, 0, 0) }, Enum.EasingStyle.Sine)
            task.delay(1.3, function() sh:Destroy() end)
        end
    end)

    ------------------------------------------------ مذنّب ضوئي على خط العنوان
    local comet = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -90, 0, 49), Size = UDim2.fromOffset(90, 3), BackgroundColor3 = C.gold, BorderSizePixel = 0, ZIndex = 9 }, Main)
    new("UIGradient", { Transparency = NumberSequence.new({ NK(0, 1), NK(1, 0) }) }, comet)
    loop(comet, 2.6, { Position = UDim2.new(1, 0, 0, 49) })

    ------------------------------------------------ sidebar + tabs
    local side = new("Frame", { Position = UDim2.fromOffset(0, 50), Size = UDim2.new(0, 132, 1, -50), BackgroundTransparency = 1, ZIndex = 4 }, Main)
    -- "معلومات" دائمًا آخر خانة
    local TABS = { "الرئيسية", "الحمايات", "الضبط", "الألوان", "اللاعبون", "السجل", "معلومات" }
    local TAB_H, TAB_STEP = 32, 35
    UI.TABS, UI.TAB_STEP, UI.tabBtns = TABS, TAB_STEP, {}
    local holder = new("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, #TABS * TAB_STEP), BackgroundTransparency = 1, ZIndex = 5 }, side)
    local hl = new("Frame", { Size = UDim2.new(1, 0, 0, TAB_H), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 5 }, holder)
    corner(hl, 10)
    new("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2) }, hl)
    stroke(hl, C.accent2, 1, 0.2)
    local hlBar = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, 18), BackgroundColor3 = C.gold, BorderSizePixel = 0, ZIndex = 6 }, hl)
    round(hlBar)
    loop(hlBar, 0.7, { Size = UDim2.fromOffset(3, 26) })

    local content = new("Frame", { Position = UDim2.fromOffset(140, 58), Size = UDim2.new(1, -150, 1, -68), BackgroundTransparency = 1, ZIndex = 4 }, Main)
    local pages, bodies, tabBtns = {}, {}, UI.tabBtns
    local current

    local function makePage(name, scrolling)
        local pg = new("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 5 }, content)
        local body
        if scrolling then
            body = new("ScrollingFrame", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
                ScrollBarImageColor3 = C.gold, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 5,
            }, pg)
            new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, body)
        else
            body = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5 }, pg)
        end
        pages[name] = pg
        bodies[name] = body
        return body
    end
    UI.cascadeCurrent = function() if current then cascade(bodies[current]) end end

    local function selectTab(name)
        if current == name then return end
        current = name
        UI.curTab = name
        for n, pg in pairs(pages) do if n ~= name then pg.Visible = false end end
        local pg = pages[name]
        pg.Position = UDim2.fromOffset(0, 22)
        pg.GroupTransparency = 1
        pg.Visible = true
        tween(pg, 0.5, { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 }, Enum.EasingStyle.Back)
        cascade(bodies[name])
        for i, t in ipairs(TABS) do
            local on = (t == name)
            tween(tabBtns[t], 0.25, { TextColor3 = on and C.text or C.dim })
            if on then tween(hl, 0.5, { Position = UDim2.fromOffset(0, (i - 1) * TAB_STEP) }, Enum.EasingStyle.Back) end
        end
    end

    for i, t in ipairs(TABS) do
        local b = new("TextButton", {
            Position = UDim2.fromOffset(0, (i - 1) * TAB_STEP), Size = UDim2.new(1, 0, 0, TAB_H), BackgroundTransparency = 1,
            Text = t, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.dim,
            TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, ZIndex = 7,
        }, holder)
        new("UIPadding", { PaddingLeft = UDim.new(0, 16) }, b)
        tabBtns[t] = b
        b.MouseButton1Click:Connect(function() selectTab(t) end)
        b.MouseEnter:Connect(function() if current ~= t then tween(b, 0.15, { TextColor3 = C.text }) end end)
        b.MouseLeave:Connect(function() if current ~= t then tween(b, 0.15, { TextColor3 = C.dim }) end end)
    end

    local sc = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 62), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, ZIndex = 5 }, side)
    corner(sc, 10)
    stroke(sc, C.panel2, 1, 0)
    lbl(sc, { Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 14), Text = "التهديدات المحظورة", Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.dim, ZIndex = 6 })
    UI.sideBlocked = lbl(sc, { Position = UDim2.fromOffset(10, 16), Size = UDim2.new(1, -20, 0, 28), Text = "0", Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = C.accent2, ZIndex = 6 })
    UI.sideUptime = lbl(sc, { Position = UDim2.fromOffset(10, 44), Size = UDim2.new(1, -20, 0, 14), Text = "مدة التشغيل 00:00", Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.dim, ZIndex = 6 })

    ------------------------------------------------ shared widgets
    local function card(parent, pos, size)
        local f = new("Frame", { Position = pos, Size = size, BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 5 }, parent)
        corner(f, 12)
        stroke(f, C.panel2, 1, 0)
        return f
    end

    local function hover(frame, st)
        frame.MouseEnter:Connect(function() tween(st, 0.2, { Color = C.gold, Thickness = 2 }) end)
        frame.MouseLeave:Connect(function() tween(st, 0.2, { Color = C.panel2, Thickness = 1 }) end)
    end

    ------------------------------------------------ DASHBOARD
    local dash = makePage("الرئيسية", false)

    local oc = card(dash, UDim2.fromOffset(0, 0), UDim2.new(0.5, -3, 0, 150))
    lbl(oc, { Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -24, 0, 14), Text = "حالة الدرع", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.dim, ZIndex = 6 })
    local orbHolder, glowLayers = orb(oc, C.good, 130, UDim2.new(0.5, 0, 0.5, -4), 7, 0.9, 5)
    UI.glowLayers = glowLayers
    loop(orbHolder, 1.4, { Size = UDim2.fromOffset(150, 150) })
    local r1 = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -4), Size = UDim2.fromOffset(96, 96), BackgroundTransparency = 1, ZIndex = 6 }, oc)
    round(r1); glowStroke(r1, 3, 170); spin(r1, 40)
    local r2 = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -4), Size = UDim2.fromOffset(78, 78), BackgroundTransparency = 1, ZIndex = 6 }, oc)
    round(r2); glowStroke(r2, 1.5, -240)
    local coreF = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -4), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = C.bg, ZIndex = 7 }, oc)
    round(coreF)
    UI.coreStroke = stroke(coreF, C.good, 2.5, 0)
    UI.coreScale = new("UIScale", { Scale = 1 }, coreF)
    loop(coreF, 1.1, { Size = UDim2.fromOffset(66, 66) })
    UI.orbText = lbl(coreF, { Size = UDim2.fromScale(1, 1), Text = "آمن", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = C.good, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 })
    UI.orbSub = lbl(oc, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -5), Size = UDim2.new(1, -16, 0, 16), Text = "لا توجد تهديدات", TextSize = 10, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6 })

    local rc = card(dash, UDim2.new(0.5, 3, 0, 0), UDim2.new(0.5, -3, 0, 150))
    lbl(rc, { Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -24, 0, 14), Text = "رادار التهديدات", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.dim, ZIndex = 6 })
    local RADIUS = 56
    UI.RADIUS = RADIUS
    local rad = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 8), Size = UDim2.fromOffset(RADIUS * 2, RADIUS * 2), BackgroundColor3 = C.bg, ZIndex = 6 }, rc)
    round(rad); stroke(rad, C.accent2, 1.5, 0)
    for _, sz in ipairs({ 0.66, 0.33 }) do
        local rr = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(sz, sz), BackgroundTransparency = 1, ZIndex = 7 }, rad)
        round(rr); stroke(rr, C.accent2, 1, 0.55)
    end
    new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.accent2, BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 7 }, rad)
    new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = C.accent2, BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 7 }, rad)
    local sweep = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = C.good, BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 8 }, rad)
    spin(sweep, 140)
    local me = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 10 }, rad)
    round(me)
    -- radar ping rings
    task.spawn(function()
        while rad.Parent and gui.Parent do
            local pr = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundTransparency = 1, ZIndex = 9 }, rad)
            round(pr)
            local ps = stroke(pr, C.good, 1.5, 0.2)
            tween(pr, 1.8, { Size = UDim2.fromOffset(RADIUS * 2 - 4, RADIUS * 2 - 4) }, Enum.EasingStyle.Quad)
            tween(ps, 1.8, { Transparency = 1 })
            task.delay(1.9, function() pr:Destroy() end)
            task.wait(1.7)
        end
    end)
    UI.radarDots = {}
    UI.makeDot = function(p)
        local d = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = C.accent2, ZIndex = 9, Visible = false }, rad)
        round(d)
        UI.radarDots[p] = d
        return d
    end

    local row = new("Frame", { Position = UDim2.fromOffset(0, 156), Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, ZIndex = 5 }, dash)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, row)
    local function stat(order, name, col)
        local c = card(row, UDim2.new(), UDim2.new(0.25, -4.5, 1, 0))
        c.LayoutOrder = order
        lbl(c, { Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -16, 0, 14), Text = name, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.dim, ZIndex = 6 })
        return lbl(c, { Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -16, 0, 30), Text = "0", Font = Enum.Font.GothamBlack, TextSize = 19, TextColor3 = col, ZIndex = 6 })
    end
    UI.sBlocked = stat(1, "المحظور", C.accent2)
    UI.sUptime  = stat(2, "مدة التشغيل", C.gold)
    UI.sFps     = stat(3, "الإطارات", C.good)
    UI.sNear    = stat(4, "القريبون", C.accent)

    local mb = new("TextButton", {
        Position = UDim2.fromOffset(0, 220), Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Color3.new(1, 1, 1),
        Text = "", AutoButtonColor = false, ZIndex = 6,
    }, dash)
    corner(mb, 12)
    ripple(mb)
    UI.masterGrad = new("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2) }, mb)
    UI.masterText = lbl(mb, { Size = UDim2.fromScale(1, 1), Text = "", Font = Enum.Font.GothamBlack, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7 })
    new("UIStroke", { Color = RGB(40, 20, 110), Thickness = 1.2, Transparency = 0.4 }, UI.masterText)
    mb.MouseEnter:Connect(function() tween(mb, 0.15, { BackgroundTransparency = 0.2 }) end)
    mb.MouseLeave:Connect(function() tween(mb, 0.15, { BackgroundTransparency = 0 }) end)
    mb.MouseButton1Click:Connect(function() S.Master = not S.Master; refreshStatus() end)

    -- panic / emergency button (also key P)
    local function panic()
        if UI.loading then return end
        S.Master = true
        for _, k in ipairs({ "AntiFling", "AntiFlinger", "AntiCollide", "AntiAttach", "AntiBodyMover", "AntiBang", "BangDodge", "AntiVoid" }) do S[k] = true end
        if hrp and hrp.Parent then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            if lastSafe then hrp.CFrame = lastSafe + Vector3.new(0, 3, 0) end
        end
        for _, f in pairs(UI.renderers) do pcall(f, true) end
        refreshStatus(true)
        notify("وضع الطوارئ", "تم تفعيل الحمايات الأساسية وإرجاعك لآخر مكان آمن", C.warn)
        if isOpen then
            UI.pulse(C.warn)
            UI.shockwave(C.warn, 40, UI.W * 1.5, 5, 0.7)
            UI.burst(14)
        end
    end
    local pb = new("TextButton", {
        Position = UDim2.fromOffset(0, 266), Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.warn,
        Text = "وضع الطوارئ  •  زر P", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = C.ink,
        AutoButtonColor = false, ZIndex = 6,
    }, dash)
    corner(pb, 12)
    ripple(pb)
    pb.MouseEnter:Connect(function() tween(pb, 0.15, { BackgroundTransparency = 0.25 }) end)
    pb.MouseLeave:Connect(function() tween(pb, 0.15, { BackgroundTransparency = 0 }) end)
    pb.MouseButton1Click:Connect(panic)
    bind(UserInputService.InputBegan, function(i, gpe)
        if not gpe and i.KeyCode == Enum.KeyCode.P then panic() end
    end)

    ------------------------------------------------ PROTECTIONS
    local prot = makePage("الحمايات", true)
    local MODS = {
        { "Master", "الدرع الرئيسي", "تشغيل / إيقاف كل الحمايات", "M", nil },
        { "AntiFling", "مضاد القذف", "يحد سرعتك حسب WalkSpeed، يوقف القذفة قبل الفيزياء، يرجعك لمكان قديم نظيف ويحدد المهاجم", "F", "Anti-Fling" },
        { "AntiFlinger", "مضاد القاذفين", "يكشف السرعة والدوران والاندفاع نحوك، يخفي المهاجم ويحظره للجلسة إذا كرر", "FL", "Anti-Flinger" },
        { "AntiCollide", "مضاد التصادم", "أجزاء الآخرين بلا تصادم وبلا كتلة، وأي حركة عنيفة منهم تُصفّر", "C", nil },
        { "AntiBang", "مضاد المضايقة", "يكشف الاهتزاز والالتصاق والقرب الطويل ويتذكر المضايق (الهروب المستمر ضمن خيار مستقل)", "B", "Anti-Bang" },
        { "BangDodge", "الهروب المستمر من المضايقة", "أول ما أحد يلزق عليك تنتقل بسرعة لأماكن قريبة وتستمر لين يتركك (يشتغل مع مضاد المضايقة)", "D", nil },
        { "AntiAttach", "مضاد الالتصاق", "يقطع الوصلات التي تربطك باللاعبين", "A", "Anti-Attach" },
        { "AntiBodyMover", "مضاد المحركات", "يحذف محركات القوة المفروضة عليك", "BM", "Anti-BodyMover" },
        { "AntiTrip", "مضاد السقوط", "يمنع السقوط والترنح الإجباري", "T", nil },
        { "AntiSit", "مضاد الجلوس", "يلغي الجلوس الإجباري بدون مقعد", "S", "Anti-Sit" },
        { "AntiVoid", "مضاد الهاوية", "يرجعك قبل السقوط للفراغ", "V", "Anti-Void" },
        { "AntiAnchor", "مضاد التجميد", "يفك تثبيت شخصيتك إذا تجمدت", "AN", "Anti-Anchor" },
        { "AntiFreeze", "مضاد الشلل", "يرجع سرعتك ويلغي الشلل", "FZ", "Anti-Freeze" },
        { "AntiCamera", "مضاد خطف الكاميرا", "يرجع كاميرتك إذا أحد خطفها (يعطل المشاهدة)", "CM", "Anti-Camera" },
        { "AntiTeleport", "مضاد النقل", "يعيد النقل المفاجئ (قد يؤثر على لعبتك)", "TP", "Anti-Teleport" },
    }
    for i, m in ipairs(MODS) do
        local key, name, desc, icon, tag = m[1], m[2], m[3], m[4], m[5]
        local r = new("Frame", { Size = UDim2.new(1, -6, 0, 58), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, LayoutOrder = i, BorderSizePixel = 0, ZIndex = 6 }, prot)
        corner(r, 12)
        local st = stroke(r, C.panel2, 1, 0)
        hover(r, st)
        local ib = new("Frame", { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 7 }, r)
        corner(ib, 10)
        local ig = new("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2), Rotation = 45 }, ib)
        spin(ig, 40)
        lbl(ib, { Size = UDim2.fromScale(1, 1), Text = icon, TextSize = (#icon > 1) and 12 or 16, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 })
        lbl(r, { Position = UDim2.fromOffset(58, 7), Size = UDim2.new(1, -170, 0, 20), Text = name, Font = Enum.Font.GothamBold, TextSize = 13, ZIndex = 7 })
        lbl(r, { Position = UDim2.fromOffset(58, 28), Size = UDim2.new(1, -140, 0, 26), Text = desc, TextSize = 10, TextColor3 = C.dim, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 7 })
        if tag then
            UI.modLabels[tag] = lbl(r, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -66, 0.5, 0), Size = UDim2.fromOffset(40, 16), Text = "×" .. (counts[tag] or 0), Font = Enum.Font.Code, TextSize = 11, TextColor3 = C.gold, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 7 })
        end
        local sw = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(44, 24), BackgroundColor3 = C.off, ZIndex = 7 }, r)
        round(sw)
        local knob = new("Frame", { Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 8 }, sw)
        round(knob)
        local function render(anim)
            local on = S[key]
            local t = anim and 0.3 or 0
            tween(sw, t, { BackgroundColor3 = on and C.good or C.off })
            tween(knob, t, { Position = on and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3) }, Enum.EasingStyle.Back)
            if anim then
                knob.Size = UDim2.fromOffset(26, 18)
                tween(knob, 0.35, { Size = UDim2.fromOffset(18, 18) }, Enum.EasingStyle.Elastic)
            end
        end
        render(false)
        UI.renderers[key] = render
        local hit = new("TextButton", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "", ZIndex = 9 }, r)
        ripple(hit)
        hit.MouseButton1Click:Connect(function()
            S[key] = not S[key]
            render(true)
            if key == "Master" then refreshStatus() elseif key == "AntiTrip" then applyTrip() end
        end)
    end

    ------------------------------------------------ TUNING
    local tune = makePage("الضبط", true)
    local PRESETS = {
        { "مرن",     C.good,   { FlingVel = 200, SpinVel = 90, FlingerVel = 260, BangTime = 3.0, BangDist = 3,   Escape = 12, TpDist = 120 } },
        { "متوازن",  C.accent, { FlingVel = 120, SpinVel = 50, FlingerVel = 150, BangTime = 1.5, BangDist = 3.5, Escape = 16, TpDist = 80 } },
        { "صارم",    C.warn,   { FlingVel = 90,  SpinVel = 40, FlingerVel = 110, BangTime = 1.0, BangDist = 4.5, Escape = 20, TpDist = 60 } },
        { "أسطوري",  C.bad,    { FlingVel = 70,  SpinVel = 30, FlingerVel = 80,  BangTime = 0.6, BangDist = 5,   Escape = 24, TpDist = 50 } },
    }
    local prow = new("Frame", { Size = UDim2.new(1, -6, 0, 38), BackgroundTransparency = 1, LayoutOrder = 0, ZIndex = 6 }, tune)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, prow)
    for i, p in ipairs(PRESETS) do
        local b = new("TextButton", {
            Size = UDim2.new(1 / #PRESETS, -5, 1, 0), BackgroundColor3 = p[2], Text = p[1], Font = Enum.Font.GothamBold, TextSize = 13,
            TextColor3 = C.ink, AutoButtonColor = false, LayoutOrder = i, ZIndex = 7,
        }, prow)
        corner(b, 10)
        ripple(b)
        b.MouseEnter:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0.25 }) end)
        b.MouseLeave:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0 }) end)
        b.MouseButton1Click:Connect(function()
            for k, v in pairs(p[3]) do if UI.sliders[k] then UI.sliders[k](v) end end
            notify("تم تطبيق الإعداد", "الوضع: " .. TR(p[1]), p[2])
        end)
    end

    local function slider(order, name, key, min, max, step, fmt)
        local r = new("Frame", { Size = UDim2.new(1, -6, 0, 56), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, LayoutOrder = order, BorderSizePixel = 0, ZIndex = 6 }, tune)
        corner(r, 12)
        local st = stroke(r, C.panel2, 1, 0)
        hover(r, st)
        lbl(r, { Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -120, 0, 20), Text = name, Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 7 })
        local val = lbl(r, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 6), Size = UDim2.fromOffset(100, 20), Text = "", Font = Enum.Font.Code, TextSize = 12, TextColor3 = C.gold, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 7 })
        local track = new("Frame", { Position = UDim2.new(0, 14, 0, 38), Size = UDim2.new(1, -28, 0, 6), BackgroundColor3 = C.off, BorderSizePixel = 0, ZIndex = 7 }, r)
        round(track)
        local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 8 }, track)
        round(fill)
        new("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2) }, fill)
        local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 9 }, track)
        round(knob); stroke(knob, C.gold, 2.5, 0)
        local function setV(v)
            v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
            T[key] = v
            local a = (v - min) / (max - min)
            fill.Size = UDim2.fromScale(a, 1)
            knob.Position = UDim2.fromScale(a, 0.5)
            val.Text = string.format(TR(fmt), v)
        end
        setV(T[key])
        UI.sliders[key] = setV

        local hit = new("TextButton", { Position = UDim2.new(0, 8, 0, 26), Size = UDim2.new(1, -16, 0, 30), BackgroundTransparency = 1, Text = "", ZIndex = 10 }, r)
        local dragging = false
        local function fromX(x)
            local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            setV(min + (max - min) * a)
        end
        hit.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                tune.ScrollingEnabled = false
                tween(knob, 0.15, { Size = UDim2.fromOffset(22, 22) }, Enum.EasingStyle.Back)
                fromX(i.Position.X)
            end
        end)
        bind(UserInputService.InputChanged, function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                fromX(i.Position.X)
            end
        end)
        bind(UserInputService.InputEnded, function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                dragging = false
                tune.ScrollingEnabled = true
                tween(knob, 0.2, { Size = UDim2.fromOffset(16, 16) }, Enum.EasingStyle.Back)
            end
        end)
    end
    slider(1, "حد سرعة القذف (أقل = أصرم)", "FlingVel", 40, 400, 5, "%d وحدة/ث")
    slider(2, "حد الدوران", "SpinVel", 10, 200, 5, "%d")
    slider(3, "حد كشف القاذف (سرعة لاعب آخر)", "FlingerVel", 40, 400, 5, "%d وحدة/ث")
    slider(4, "زمن كشف المضايقة", "BangTime", 0.3, 8, 0.1, "%.1f ث")
    slider(5, "مسافة كشف المضايقة", "BangDist", 2, 8, 0.5, "%.1f وحدة")
    slider(6, "مسافة الهروب", "Escape", 5, 60, 1, "%d وحدة")
    slider(7, "حد النقل المفاجئ", "TpDist", 20, 300, 5, "%d وحدة")

    ------------------------------------------------ COLORS (ثيمات مدموجة)
    local colPage = makePage("الألوان", true)
    lbl(colPage, { Size = UDim2.new(1, -6, 0, 32), Text = "اختر ثيم ألوان مدموجة — يتغير فورًا ويُحفظ", TextSize = 11, TextColor3 = C.dim, TextWrapped = true, LayoutOrder = 0, ZIndex = 6 })
    ------------------------------------------------ LANGUAGE (داخل الألوان)
    do
        local lc = new("Frame", { Size = UDim2.new(1, -6, 0, 138), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, LayoutOrder = -1, BorderSizePixel = 0, ZIndex = 6 }, colPage)
        corner(lc, 12)
        hover(lc, stroke(lc, C.panel2, 1, 0))
        lbl(lc, { Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -28, 0, 20), Text = "اللغة", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.gold, ZIndex = 7 })
        lbl(lc, { Position = UDim2.fromOffset(14, 26), Size = UDim2.new(1, -28, 0, 16), Text = "اختر لغة الواجهة — 7 لغات", TextSize = 10, TextColor3 = C.dim, ZIndex = 7 })
        local grid = new("Frame", { Position = UDim2.fromOffset(10, 48), Size = UDim2.new(1, -20, 0, 80), BackgroundTransparency = 1, ZIndex = 7 }, lc)
        new("UIGridLayout", { CellSize = UDim2.new(0.25, -6, 0, 36), CellPadding = UDim2.fromOffset(6, 8), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
        for i, l in ipairs(LANGS) do
            local on = (P.lang == l[1])
            local b = new("TextButton", {
                BackgroundColor3 = on and C.gold or C.panel2, Text = l[2], Font = Enum.Font.GothamBold, TextSize = 12,
                TextColor3 = on and C.ink or C.text, AutoButtonColor = false, LayoutOrder = i, ZIndex = 8,
            }, grid)
            corner(b, 9)
            ripple(b)
            b.MouseButton1Click:Connect(function()
                if P.lang == l[1] then return end
                P.lang, LANG = l[1], l[1]
                savePrefs()
                task.defer(UI.rebuild, "الألوان", function() notify(TR("تم تغيير اللغة"), l[2], C.good) end)
            end)
        end
    end

    for i, th in ipairs(THEMES) do
        local on = (P.theme == i)
        local r = new("Frame", { Size = UDim2.new(1, -6, 0, 58), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, LayoutOrder = i, BorderSizePixel = 0, ZIndex = 6 }, colPage)
        corner(r, 12)
        local rst = stroke(r, on and C.gold or C.panel2, on and 2.5 or 1, 0)
        if not on then hover(r, rst) end
        local pv = new("Frame", { Position = UDim2.fromOffset(10, 9), Size = UDim2.fromOffset(86, 40), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 7 }, r)
        corner(pv, 10)
        new("UIGradient", { Color = ColorSequence.new(th.c.bgA, th.c.bgB), Rotation = 30 }, pv)
        stroke(pv, th.c.accent, 1.5, 0)
        for k, col in ipairs({ th.c.accent, th.c.accent2, th.c.gold }) do
            local d = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 18 + (k - 1) * 25, 0.5, 0), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 8 }, pv)
            round(d)
            stroke(d, Color3.new(1, 1, 1), 1, 0.4)
        end
        lbl(r, { Position = UDim2.fromOffset(106, 8), Size = UDim2.new(1, -170, 0, 22), Text = th.name, Font = Enum.Font.GothamBold, TextSize = 13, ZIndex = 7 })
        local bar = new("Frame", { Position = UDim2.fromOffset(106, 36), Size = UDim2.new(1, -170, 0, 8), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 7 }, r)
        round(bar)
        new("UIGradient", { Color = ColorSequence.new({ KP(0, th.c.bgA), KP(0.34, th.c.accent), KP(0.67, th.c.accent2), KP(1, th.c.bgB) }) }, bar)
        if on then
            local dot = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = C.gold, BorderSizePixel = 0, ZIndex = 8 }, r)
            round(dot)
            loop(dot, 0.7, { Size = UDim2.fromOffset(23, 23) })
        end
        local hit = new("TextButton", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "", ZIndex = 9 }, r)
        ripple(hit)
        hit.MouseButton1Click:Connect(function()
            if P.theme == i then return end
            P.theme = i
            applyTheme(i)
            savePrefs()
            task.defer(UI.rebuild, "الألوان", function() notify(TR("تم تغيير الثيم"), TR(th.name), C.good) end)
        end)
    end

    ------------------------------------------------ PLAYERS
    local plPage = makePage("اللاعبون", true)
    local rowsOf = {}
    local function addPlayerRow(p)
        if p == LP or rowsOf[p] then return end
        local r = new("Frame", { Size = UDim2.new(1, -6, 0, 46), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 6 }, plPage)
        corner(r, 12)
        local st = stroke(r, C.panel2, 1, 0)
        hover(r, st)
        lbl(r, { Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -110, 0, 20), Text = p.DisplayName, Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 7 })
        local ds = lbl(r, { Position = UDim2.fromOffset(12, 24), Size = UDim2.new(1, -110, 0, 16), Text = "--", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.dim, ZIndex = 7 })
        local b = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(84, 30), BackgroundColor3 = C.accent,
            Text = "إخفاء", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.ink, AutoButtonColor = false, ZIndex = 8,
        }, r)
        corner(b, 9)
        ripple(b)
        b.MouseButton1Click:Connect(function()
            if ghostUntil[p] == math.huge then ghostUntil[p] = nil else ghostUntil[p] = math.huge end
        end)
        rowsOf[p] = { r = r, ds = ds, b = b }
    end
    for _, p in ipairs(Players:GetPlayers()) do addPlayerRow(p) end
    bind(Players.PlayerAdded, addPlayerRow)
    bind(Players.PlayerRemoving, function(p)
        local o = rowsOf[p]
        if o then o.r:Destroy(); rowsOf[p] = nil end
    end)
    task.spawn(function()
        while myMain.Parent and gui.Parent do
            task.wait(0.5)
            for p, o in pairs(rowsOf) do
                local rr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                local d = (rr and hrp and hrp.Parent) and math.floor((rr.Position - hrp.Position).Magnitude) or nil
                local manual = ghostUntil[p] == math.huge
                local hidden = ghostUntil[p] and ghostUntil[p] > os.clock()
                o.ds.Text = (d and (d .. " " .. TR("وحدة")) or TR("غير متاح")) .. (hidden and TR(manual and "  •  مخفي يدويًا" or "  •  مخفي تلقائيًا") or "")
                o.ds.TextColor3 = hidden and C.warn or C.dim
                o.b.Text = TR(manual and "إظهار" or "إخفاء")
                o.b.BackgroundColor3 = manual and C.good or C.accent
            end
        end
    end)

    ------------------------------------------------ LOGS
    local logsPage = makePage("السجل", false)
    local clr = new("TextButton", {
        Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.bad, Text = "مسح السجل", Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, ZIndex = 6,
    }, logsPage)
    corner(clr, 9)
    ripple(clr)
    clr.MouseEnter:Connect(function() tween(clr, 0.15, { BackgroundTransparency = 0.25 }) end)
    clr.MouseLeave:Connect(function() tween(clr, 0.15, { BackgroundTransparency = 0 }) end)
    local logScroll = new("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.gold, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 5,
    }, logsPage)
    new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, logScroll)
    UI.logs = logScroll
    for _, e in ipairs(logData) do addLog(e.kind, e.msg, e.col, e) end
    clr.MouseButton1Click:Connect(function()
        table.clear(logData)
        for _, c in ipairs(logScroll:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end
        notify("السجل", "تم مسح السجل", C.warn)
    end)

    ------------------------------------------------ INFO
    local info = makePage("معلومات", true)
    local clip = setclipboard or toclipboard or (Clipboard and Clipboard.set)

    local pc = new("Frame", { Size = UDim2.new(1, -6, 0, 168), BackgroundColor3 = C.panel, BackgroundTransparency = 0.08, LayoutOrder = 1, BorderSizePixel = 0, ZIndex = 6 }, info)
    corner(pc, 14)
    glowStroke(pc, 2, 100)
    local pcOrb = orb(pc, C.gold, 150, UDim2.new(0.5, 0, 0, 56), 6, 0.92, 6)
    loop(pcOrb, 1.6, { Size = UDim2.fromOffset(176, 176) })
    local ringAv = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(100, 100), BackgroundTransparency = 1, ZIndex = 7 }, pc)
    round(ringAv); glowStroke(ringAv, 3.5, 200); spin(ringAv, 30)
    local avBig = new("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14), Size = UDim2.fromOffset(88, 88),
        BackgroundColor3 = C.panel2, BorderSizePixel = 0, Image = "", ZIndex = 8,
    }, pc)
    round(avBig)
    bindAvatar(avBig)
    lbl(pc, { Position = UDim2.fromOffset(0, 110), Size = UDim2.new(1, 0, 0, 24), Text = ROBLOX_USER, Font = Enum.Font.GothamBlack, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 })
    lbl(pc, { Position = UDim2.fromOffset(0, 136), Size = UDim2.new(1, 0, 0, 20), Text = "صاحب السكربت  •  حساب روبلوكس", TextSize = 11, TextColor3 = C.gold, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 })

    local function accountRow(order, code, grad, title, user)
        local r = new("Frame", { Size = UDim2.new(1, -6, 0, 56), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, LayoutOrder = order, BorderSizePixel = 0, ZIndex = 6 }, info)
        corner(r, 12)
        local st = stroke(r, C.panel2, 1, 0)
        hover(r, st)
        local ib = new("Frame", { Position = UDim2.fromOffset(10, 9), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 7 }, r)
        corner(ib, 10)
        new("UIGradient", { Color = grad, Rotation = 45 }, ib)
        lbl(ib, { Size = UDim2.fromScale(1, 1), Text = code, TextSize = 13, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 })
        lbl(r, { Position = UDim2.fromOffset(58, 6), Size = UDim2.new(1, -150, 0, 18), Text = title, TextSize = 11, TextColor3 = C.dim, ZIndex = 7 })
        lbl(r, { Position = UDim2.fromOffset(58, 24), Size = UDim2.new(1, -150, 0, 24), Text = user, Font = Enum.Font.GothamBlack, TextSize = 16, ZIndex = 7 })
        local cb = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(66, 30), BackgroundColor3 = C.gold,
            Text = "نسخ", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.ink, AutoButtonColor = false, ZIndex = 8,
        }, r)
        corner(cb, 9)
        ripple(cb)
        cb.MouseEnter:Connect(function() tween(cb, 0.15, { BackgroundTransparency = 0.25 }) end)
        cb.MouseLeave:Connect(function() tween(cb, 0.15, { BackgroundTransparency = 0 }) end)
        cb.MouseButton1Click:Connect(function()
            local ok = clip and pcall(clip, user)
            notify(ok and "تم النسخ" or "الحساب", ok and user or ("الحساب: " .. user), C.good)
        end)
    end
    accountRow(2, "TT", ColorSequence.new(RGB(255, 70, 140), RGB(40, 220, 255)), "حساب تيك توك", TIKTOK_USER)
    accountRow(3, "RB", ColorSequence.new(RGB(255, 120, 90), RGB(255, 80, 150)), "حساب روبلوكس", ROBLOX_USER)

    local function infoCard(order, head, body)
        local f = new("Frame", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, LayoutOrder = order, BorderSizePixel = 0, ZIndex = 6 }, info)
        corner(f, 12)
        stroke(f, C.panel2, 1, 0)
        new("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, f)
        new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, f)
        lbl(f, { Size = UDim2.new(1, 0, 0, 20), Text = head, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.gold, LayoutOrder = 1, ZIndex = 7 })
        lbl(f, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = body, TextSize = 11, TextColor3 = C.dim, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, ZIndex = 7 })
    end
    infoCard(4, "عن السكربت", "ZXCV v7.0 — النسخة الأسطورية.\nافتح أو أخفِ القائمة بزر RightShift أو بزر Z العائم.")
    infoCard(5, "كيف يعمل", "كل شيء يعمل على جهازك أنت فقط: يوقف الحركات العنيفة قبل الفيزياء، ويقطع الوصلات الغريبة، ويلغي تصادم اللاعبين، ويخفي القاذف والمضايق.")
    infoCard(6, "جديد في v7.0", "ثيمات ألوان مدموجة (أحمر وأسود وغيرها)، 7 لغات، إشعارات بتصميم جديد، وإصلاح التفعيل الخاطئ للمضادات: صار الكشف يحتاج مهاجمًا فعليًا قربك وإشارات متكررة قبل أي رد فعل.")
    infoCard(7, "آمن بالتصميم", "لا يرسل Remotes ولا يعمل Hooks ولا يزوّر شيئًا. الأشياء التي يتحكم بها السيرفر بالكامل لا يمكن منعها من جهازك.")
    infoCard(8, "نصيحة", "إذا أثّر الدرع على ميزات اللعبة (قواذف، نقل، مشاهدة)، اختر وضع \"مرن\" أو أطفئ الخيار المناسب.")

    selectTab(UI.startTab or "الرئيسية")
    UI.startTab = nil
end

---------------------------------------------------------------------
-- Status / window control / confirm dialog / floating button
---------------------------------------------------------------------
local OK_GRAD = ColorSequence.new(RGB(30, 190, 130), RGB(44, 220, 255))
local OFF_GRAD = ColorSequence.new(RGB(235, 62, 104), RGB(255, 140, 90))

refreshStatus = function(silent)
    if not UI.pillText then return end
    local on = S.Master
    local col = on and C.good or C.bad
    UI.pillText.Text = TR(on and "محمي" or "معطّل")
    tween(UI.pillText, 0.3, { TextColor3 = col })
    tween(UI.pillStroke, 0.3, { Color = col })
    tween(UI.pillDot, 0.3, { BackgroundColor3 = col })
    UI.masterText.Text = TR(on and "الدرع يعمل  •  اضغط للإيقاف" or "الدرع متوقف  •  اضغط للتشغيل")
    UI.masterGrad.Color = on and OK_GRAD or OFF_GRAD
    if UI.renderers.Master then UI.renderers.Master(true) end
    applyTrip()
    UI.orbState = nil
    paintOrb()
    if not silent then
        notify(on and "الدرع يعمل" or "الدرع متوقف", on and "كل الحمايات المفعّلة تعمل الآن." or "أنت لست محميًا الآن!", col)
        if UI.pulse then UI.pulse(col) end
        if isOpen and UI.shockwave then UI.shockwave(col, 40, UI.W * 1.3, 4, 0.6) end
    end
end

setOpen = function(v)
    if not Root or v == isOpen then return end
    isOpen = v
    if v then
        Root.Visible = true
        rootScale.Scale = 0.45
        Root.Rotation = -5
        tween(rootScale, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)
        tween(Root, 0.7, { Rotation = 0 }, Enum.EasingStyle.Back)
        tween(Main, 0.4, { GroupTransparency = 0 })
        for i, g in ipairs(UI.glows) do tween(g, 0.7, { BackgroundTransparency = UI.glowTr[i] }) end
        UI.shockwave(C.accent2, 40, UI.W * 1.5, 4, 0.8)
        task.delay(0.12, function() if isOpen then UI.shockwave(C.gold, 40, UI.W * 1.3, 3, 0.8) end end)
        UI.burst(18)
        for i, t in ipairs(UI.TABS) do
            local b = UI.tabBtns[t]
            b.Position = UDim2.fromOffset(-26, (i - 1) * UI.TAB_STEP)
            b.TextTransparency = 1
            task.delay(0.15 + i * 0.06, function()
                tween(b, 0.45, { Position = UDim2.fromOffset(0, (i - 1) * UI.TAB_STEP), TextTransparency = 0 }, Enum.EasingStyle.Back)
            end)
        end
        if UI.cascadeCurrent then UI.cascadeCurrent() end
    else
        tween(rootScale, 0.35, { Scale = 0.6 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        tween(Root, 0.35, { Rotation = 5 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(Main, 0.3, { GroupTransparency = 1 })
        for _, g in ipairs(UI.glows) do tween(g, 0.25, { BackgroundTransparency = 1 }) end
        task.delay(0.38, function() if not isOpen and Root then Root.Visible = false; Root.Rotation = 0 end end)
    end
end

local function unload()
    pcall(function()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        for _, set in pairs(partsOf) do
            for part in pairs(set) do pcall(function() part.LocalTransparencyModifier = 0 end) end
        end
        for p in pairs(ghosted) do
            local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer end) end
        end
        if hum and hum.Parent then
            pcall(function()
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
            end)
        end
        gui:Destroy()
    end)
    env.__ZXCVUnload = nil
end
env.__ZXCVUnload = unload

askClose = function()
    if UI.confirm then return end
    local dim = new("TextButton", {
        Name = "ConfirmDim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.bg, BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, ZIndex = 300,
    }, gui)
    UI.confirm = dim
    tween(dim, 0.3, { BackgroundTransparency = 0.55 })

    local box = new("CanvasGroup", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(310, 156),
        BackgroundColor3 = Color3.new(1, 1, 1), GroupTransparency = 1, BorderSizePixel = 0, ZIndex = 301,
    }, dim)
    corner(box, 16)
    glowStroke(box, 2.5, 120)
    local bs = new("UIScale", { Scale = 0.6 }, box)
    new("UIGradient", { Color = ColorSequence.new(C.bgA, C.bgB), Rotation = 60 }, box)

    lbl(box, { Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 28), Text = "إغلاق ZXCV؟", Font = Enum.Font.GothamBlack, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 302 })
    lbl(box, { Position = UDim2.fromOffset(16, 50), Size = UDim2.new(1, -32, 0, 36), Text = "ستتوقف الحماية وتُحذف الواجهة بالكامل.", TextSize = 12, TextColor3 = C.dim, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 302 })

    local function dlgBtn(text, col, xScale, xOff, tcol, fn)
        local b = new("TextButton", {
            Position = UDim2.new(xScale, xOff, 1, -16), AnchorPoint = Vector2.new(0, 1), Size = UDim2.new(0.5, -22, 0, 40),
            BackgroundColor3 = col, Text = text, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = tcol or Color3.new(1, 1, 1),
            AutoButtonColor = false, ZIndex = 303,
        }, box)
        corner(b, 10)
        ripple(b)
        b.MouseEnter:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0.25 }) end)
        b.MouseLeave:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0 }) end)
        b.MouseButton1Click:Connect(fn)
    end

    local function dismiss(after)
        tween(bs, 0.25, { Scale = 0.7 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(box, 0.25, { GroupTransparency = 1 })
        tween(dim, 0.25, { BackgroundTransparency = 1 })
        task.delay(0.28, function()
            if dim.Parent then dim:Destroy() end
            UI.confirm = nil
            if after then after() end
        end)
    end

    dlgBtn("إغلاق", C.bad, 0, 16, nil, function()
        dismiss(function()
            setOpen(false)
            if UI.float then
                tween(UI.floatScale, 0.4, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
            end
            task.delay(0.5, unload)
        end)
    end)
    dlgBtn("لا", C.gold, 0.5, 6, C.ink, function() dismiss() end)

    tween(box, 0.3, { GroupTransparency = 0 })
    tween(bs, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
end

local function buildFloat()
    local outerBind = bind
    local bind = function(sig, fn)
        local c = outerBind(sig, fn)
        UI.mainConns[#UI.mainConns + 1] = c
        return c
    end
    local f = new("TextButton", {
        Name = "Float", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 70, 0.5, 0), Size = UDim2.fromOffset(52, 52),
        BackgroundColor3 = Color3.new(1, 1, 1), Text = "", AutoButtonColor = false, ZIndex = 40, Visible = false,
    }, gui)
    round(f)
    new("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2), Rotation = 45 }, f)
    glowStroke(f, 2.5, 160)
    UI.float = f
    UI.floatScale = new("UIScale", { Scale = 0 }, f)
    lbl(f, { Size = UDim2.fromScale(1, 1), Text = "Z", TextSize = 24, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 41 })

    -- ثلاث دوائر تدور حول الزر، كل وحدة بمدار وسرعة واتجاه
    for i, o in ipairs({
        { size = 84, dot = 9, speed = 210, color = C.gold },
        { size = 102, dot = 9, speed = -160, color = C.accent2 },
        { size = 120, dot = 9, speed = 115, color = C.accent },
    }) do
        local orbit = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(o.size, o.size), BackgroundTransparency = 1,
            Rotation = (i - 1) * 120, ZIndex = 42,
        }, f)
        round(orbit)
        stroke(orbit, o.color, 1, 0.8) -- خط المدار الخفيف
        -- الدائرة مع ذيل ضوئي يتلاشى وراها
        for k = 5, 0, -1 do
            local a = math.rad(-90 - k * 11 * math.sign(o.speed))
            local sz = o.dot * (1 - k * 0.13)
            local d = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5 + math.cos(a) * 0.5, 0.5 + math.sin(a) * 0.5),
                Size = UDim2.fromOffset(sz, sz), BackgroundColor3 = o.color,
                BackgroundTransparency = k * 0.16, BorderSizePixel = 0, ZIndex = 43,
            }, orbit)
            round(d)
            if k == 0 then
                stroke(d, Color3.new(1, 1, 1), 1.5, 0.1)
                loop(d, 0.65, { Size = UDim2.fromOffset(o.dot + 4, o.dot + 4) })
            end
        end
        spin(orbit, o.speed)
    end

    task.spawn(function()
        while f.Parent and gui.Parent do
            local ring = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(52, 52),
                BackgroundTransparency = 1, ZIndex = 39,
            }, f)
            round(ring)
            local rs = stroke(ring, C.gold, 2.5, 0.05)
            tween(ring, 1.4, { Size = UDim2.fromOffset(96, 96) }, Enum.EasingStyle.Quad)
            tween(rs, 1.4, { Transparency = 1 })
            task.delay(1.45, function() ring:Destroy() end)
            task.wait(2.2)
        end
    end)

    local dragging, moved, dStart, fStart = false, false, nil, nil
    f.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, dStart, fStart = true, false, i.Position, f.Position
            tween(UI.floatScale, 0.15, { Scale = 0.88 })
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    tween(UI.floatScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Elastic)
                    if not moved and not UI.loading then setOpen(not isOpen) end
                end
            end)
        end
    end)
    bind(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dStart
            if d.Magnitude > 6 then moved = true end
            if moved then
                f.Position = UDim2.new(fStart.X.Scale, fStart.X.Offset + d.X, fStart.Y.Scale, fStart.Y.Offset + d.Y)
            end
        end
    end)
    f.MouseEnter:Connect(function() if not dragging then tween(UI.floatScale, 0.25, { Scale = 1.15 }, Enum.EasingStyle.Back) end end)
    f.MouseLeave:Connect(function() if not dragging then tween(UI.floatScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back) end end)
end

-- إعادة بناء القائمة (عند تغيير اللغة أو الثيم) مع الحفاظ على مكان الزر العائم والتبويب والسجل
UI.rebuild = function(tab, after)
    if UI.rebuilding or not gui.Parent then return end
    UI.rebuilding = true
    local wasOpen = isOpen
    local fpos = UI.float and UI.float.Position
    local rpos = Root and Root.Position
    for _, c in ipairs(UI.mainConns) do pcall(function() c:Disconnect() end) end
    UI.mainConns = {}
    if Root then pcall(function() Root:Destroy() end) end
    if UI.float then pcall(function() UI.float:Destroy() end) end
    UI.orbText, UI.pillText = nil, nil
    isOpen = false
    UI.startTab = tab
    local ok, err = pcall(function()
        buildMain()
        buildFloat()
    end)
    if ok then
        refreshStatus(true)
        if fpos then UI.float.Position = fpos end
        UI.float.Visible = true
        UI.floatScale.Scale = 1
        if rpos then Root.Position = rpos end
        if wasOpen then -- يظهر فورًا بدون أنيميشن الفتح (حتى ما يبين وكأنه انغلق وانفتح)
            isOpen = true
            Root.Visible = true
            rootScale.Scale = 1
            Root.Rotation = 0
            for i, g in ipairs(UI.glows) do g.BackgroundTransparency = UI.glowTr[i] end
            Main.GroupTransparency = 0.7
            tween(Main, 0.25, { GroupTransparency = 0 })
        end
    else
        warn("[ZXCV] rebuild failed: " .. tostring(err))
    end
    UI.rebuilding = false
    if after then pcall(after) end
end

---------------------------------------------------------------------
-- LIVE UI UPDATES
---------------------------------------------------------------------
local fpsAcc, fpsN, uiT = 0, 0, 0
bind(RunService.Heartbeat, function(dt)
    fpsAcc += dt; fpsN += 1; uiT += dt
    if uiT < 0.25 or not UI.sBlocked then return end
    local fps = math.floor(fpsN / math.max(fpsAcc, 1e-3) + 0.5)
    fpsAcc, fpsN, uiT = 0, 0, 0
    local up = math.floor(os.clock() - stats.start)
    local upS = string.format("%02d:%02d", math.floor(up / 60) % 100, up % 60)
    UI.sBlocked.Text = tostring(stats.blocked)
    UI.sideBlocked.Text = tostring(stats.blocked)
    UI.sUptime.Text = upS
    UI.sideUptime.Text = TR("مدة التشغيل") .. " " .. upS
    UI.sFps.Text = tostring(fps)
    UI.fps.Text = fps .. " FPS"
    UI.sFps.TextColor3 = (fps >= 50 and C.good) or (fps >= 30 and C.warn) or C.bad
    paintOrb()
end)

bind(RunService.RenderStepped, function()
    if not (isOpen and UI.radarDots and UI.makeDot) then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local near = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            local d = UI.radarDots[p] or UI.makeDot(p)
            if r and hrp and hrp.Parent then
                local v = r.Position - hrp.Position
                local lv = cam.CFrame:VectorToObjectSpace(v)
                local range = 80
                local nx, ny = lv.X / range, lv.Z / range
                local mag = math.sqrt(nx * nx + ny * ny)
                if mag > 1 then nx, ny = nx / mag, ny / mag end
                d.Position = UDim2.new(0.5, nx * (UI.RADIUS - 4), 0.5, ny * (UI.RADIUS - 4))
                local st = bangS[p]
                local threat = (st and st.t > 0.4) or r.AssemblyLinearVelocity.Magnitude > T.FlingerVel * 0.8 or (ghostUntil[p] and ghostUntil[p] > os.clock())
                d.BackgroundColor3 = threat and C.bad or (v.Magnitude < 15 and C.warn or C.accent2)
                d.Visible = true
                if v.Magnitude < 60 then near += 1 end
            else
                d.Visible = false
            end
        end
    end
    UI.sNear.Text = tostring(near)
end)

bind(UserInputService.InputBegan, function(input, gpe)
    if gpe or UI.loading then return end
    if input.KeyCode == Enum.KeyCode.RightShift then setOpen(not isOpen) end
end)

---------------------------------------------------------------------
-- LOADING SCREEN
---------------------------------------------------------------------
local function showLoader(onDone)
    local lg = Instance.new("ScreenGui")
    lg.Name = "ZXCVLoader"
    lg.ResetOnSpawn = false
    lg.IgnoreGuiInset = true
    lg.DisplayOrder = 10000
    lg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() lg.ScreenInsets = Enum.ScreenInsets.None end)
    pcall(function() lg.ClipToDeviceSafeArea = false end)
    lg.Parent = gui.Parent

    local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(900, 500)
    local fit = math.min(vp.X / 440, vp.Y / 550, 1.5)
    local skipped = false

    -- ألوان غامقة ومريحة للعين
    local STONE  = C.bg
    local DARK   = RGB(30, 22, 92)
    local IRON   = C.panel
    local STEEL  = C.dim
    local BRONZE = C.gold
    local RUNE   = C.accent2

    local function alive() return lg.Parent ~= nil and gui.Parent ~= nil end
    local function wait_(t)
        local stop = os.clock() + t
        while alive() and not skipped and os.clock() < stop do task.wait() end
    end

    local function box(parent, x, y, w, h, color, z)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.new(0.5, x, 0.5, y)
        f.Size = UDim2.fromOffset(w, h)
        f.BackgroundColor3 = color
        f.BorderSizePixel = 0
        f.ZIndex = z or 1
        f.Parent = parent
        return f
    end
    local function disc(parent, x, y, d, color, z)
        local f = box(parent, x, y, d, d, color, z)
        round(f)
        return f
    end
    local textLayer = Instance.new("Frame")
    textLayer.Size = UDim2.fromScale(1, 1)
    textLayer.BackgroundTransparency = 1
    textLayer.ZIndex = 30
    textLayer.Parent = lg

    local function text(str, y, w, h, color, font)
        local t = Instance.new("TextLabel")
        t.AnchorPoint = Vector2.new(0.5, 0.5)
        t.Position = UDim2.new(0.5, 0, 0.5, y * fit)
        t.Size = UDim2.fromOffset(w * fit, h * fit)
        t.BackgroundTransparency = 1
        t.Text = TR(str)
        t.TextScaled = true
        t.TextColor3 = color
        t.TextTransparency = 1
        t.Font = font or Enum.Font.Oswald
        t.ZIndex = 30
        t.Parent = textLayer
        return t
    end
    local function scaled(parent, z)
        local f = box(parent, 0, 0, 0, 0, DARK, z)
        f.BackgroundTransparency = 1
        local s = Instance.new("UIScale")
        s.Scale = fit
        s.Parent = f
        return f
    end

    ---------------------------------------------------------------
    -- بابا القلعة
    ---------------------------------------------------------------
    local function makeDoor(side) -- -1 يسار ، 1 يمين
        local door = Instance.new("Frame")
        door.Size = UDim2.new(0.5, 1, 1, 0)
        door.Position = UDim2.fromScale(side == -1 and 0 or 0.5, 0)
        door.BackgroundColor3 = STONE
        door.BorderSizePixel = 0
        door.ClipsDescendants = true
        door.Active = true
        door.ZIndex = 2
        door.Parent = lg
        new("UIGradient", {
            Color = ColorSequence.new(side == -1 and DARK or STONE, side == -1 and STONE or DARK),
        }, door)

        -- ألواح الباب
        for i = 1, 4 do
            local plank = box(door, 0, 0, 2, 0, DARK, 3)
            plank.Position = UDim2.fromScale(i / 5, 0.5)
            plank.Size = UDim2.new(0, 3, 1, 0)
        end
        -- أحزمة حديد بمسامير
        for _, y in ipairs({ 0.12, 0.5, 0.88 }) do
            local band = box(door, 0, 0, 0, 0, IRON, 4)
            band.Position = UDim2.fromScale(0.5, y)
            band.Size = UDim2.new(1, 0, 0, 30 * fit)
            stroke(band, DARK, 2, 0.2)
            for i = 1, 6 do
                local stud = disc(band, 0, 0, 11 * fit, BRONZE, 5)
                stud.Position = UDim2.fromScale((i - 0.5) / 6, 0.5)
            end
        end
        -- حافة الوسط
        local edge = box(door, 0, 0, 0, 0, BRONZE, 6)
        edge.Position = UDim2.fromScale(side == -1 and 1 or 0, 0.5)
        edge.Size = UDim2.new(0, 10, 1, 0)

        -- نصف الختم (كل باب يشيل نصه)
        local half = box(door, 0, 0, 0, 0, DARK, 7)
        half.Position = UDim2.new(side == -1 and 1 or 0, 0, 0.5, 0)
        half.BackgroundTransparency = 1
        local hs = Instance.new("UIScale")
        hs.Scale = fit
        hs.Parent = half
        local outer = disc(half, 0, 0, 140, IRON, 8)
        stroke(outer, BRONZE, 4, 0)
        local inner = disc(half, 0, 0, 96, DARK, 9)
        local ring = stroke(inner, IRON, 3, 0)
        disc(half, 0, 0, 28, BRONZE, 10)

        -- سلاسل حديد
        for k = 0, 15 do
            local thin = k % 2 == 1
            local link = box(door, 0, 0, (thin and 5 or 15) * fit, 24 * fit, DARK, 6)
            link.Position = UDim2.new(side == -1 and 0.08 or 0.92, 0, 0, k * 18 * fit)
            link.BackgroundTransparency = thin and 0 or 1
            corner(link, 8)
            stroke(link, IRON, 3 * fit, 0)
        end
        -- راية معلّقة
        local banner = box(door, 0, 0, 58 * fit, 0, C.accent, 7)
        banner.AnchorPoint = Vector2.new(0.5, 0)
        banner.Position = UDim2.fromScale(side == -1 and 0.45 or 0.55, 0)
        new("UIGradient", { Color = ColorSequence.new(C.panel, C.accent), Rotation = 90 }, banner)
        stroke(banner, C.gold, 2, 0)
        local mark = Instance.new("TextLabel")
        mark.Size = UDim2.new(1, 0, 0, 44 * fit)
        mark.Position = UDim2.new(0, 0, 1, -52 * fit)
        mark.BackgroundTransparency = 1
        mark.Text = "Z"
        mark.TextScaled = true
        mark.Font = Enum.Font.GothamBlack
        mark.TextColor3 = C.gold
        mark.ZIndex = 8
        mark.Parent = banner
        tween(banner, 1.4, { Size = UDim2.fromOffset(58 * fit, 150 * fit) }, Enum.EasingStyle.Back)

        return { door = door, ring = ring }
    end

    local left, right = makeDoor(-1), makeDoor(1)

    ---------------------------------------------------------------
    -- المشهد فوق البابين
    ---------------------------------------------------------------
    local stage = scaled(lg, 12)

    -- أقفال أفقية تنسحب قبل ما ينفتح الباب
    local bolts = {}
    for _, y in ipairs({ -34, 34 }) do
        for side = -1, 1, 2 do
            local b = box(stage, side * 92, y, 70, 13, IRON, 13)
            corner(b, 4)
            stroke(b, BRONZE, 1.5, 0.2)
            bolts[#bolts + 1] = { f = b, x = side, y = y }
        end
    end

    -- جواهر التحميل حول الختم
    local gems = {}
    for i = 1, 12 do
        local a = math.rad(-90 + (i - 1) * 30)
        local g = disc(stage, math.cos(a) * 88, math.sin(a) * 88, 13, DARK, 14)
        gems[i] = { f = g, s = stroke(g, BRONZE, 2, 0.2), on = false }
    end

    -- المشاعل
    local flames = {}
    for side = -1, 1, 2 do
        local x = side * 168
        local pole = box(stage, x, 8, 9, 70, IRON, 13)
        corner(pole, 3)
        local cup = box(stage, x, -28, 30, 12, BRONZE, 14)
        corner(cup, 4)
        local halo = disc(stage, x, -46, 90, C.accent, 12)
        halo.BackgroundTransparency = 0.9
        loop(halo, 0.7, { Size = UDim2.fromOffset(104, 104), BackgroundTransparency = 0.93 })
        for i = 1, 14 do
            local f = disc(stage, x, -36, 10, C.gold, 15)
            flames[#flames + 1] = { f = f, x = x, p = i / 14, v = 0.8 + math.random() * 0.6 }
        end
    end

    ---------------------------------------------------------------
    -- السيف: مبني من شرائح حتى يتجمّع ويدور
    ---------------------------------------------------------------
    local SC = 0.72 -- حجم السيف على الشاشة
    local HD = 3    -- يُرسم بدقة 3 أضعاف ثم يصغّر (حواف ناعمة)
    local clip = box(stage, 0, 0, 640, 900, DARK, 16)
    clip.AnchorPoint = Vector2.new(0.5, 1)
    clip.BackgroundTransparency = 1
    clip.ClipsDescendants = true -- كل شي تحت الختم ينقص = دخل جوه القفل
    local sword = box(clip, 0, 0, 0, 0, DARK, 16)
    sword.Position = UDim2.new(0.5, 0, 1, -26)
    sword.BackgroundTransparency = 1
    local hdScale = Instance.new("UIScale")
    hdScale.Scale = SC / HD
    hdScale.Parent = sword
    -- فتحة القفل المتوهجة
    local slot = box(stage, 0, 0, 0, 5, RUNE, 17)
    round(slot)

    local aura = {}
    for i = 1, 4 do
        local a = box(sword, 0, -150 * HD, (46 + i * 24) * HD, (250 + i * 22) * HD, RUNE, 15)
        a.BackgroundTransparency = 1
        round(a)
        aura[i] = a
    end

    -- ألوان أجزاء السيف { الجهة الفاتحة ، الجهة الغامقة }
    local GOLD2 = C.gold:Lerp(C.bg, 0.3)
    local KIND = {
        steel  = { RGB(236, 240, 255), RGB(150, 150, 210) },
        edge   = { RGB(255, 255, 255), RGB(196, 196, 236) },
        fuller = { RGB(150, 150, 200), RGB(110, 108, 176) },
        collar = { C.dim, C.panel2 },
        gold   = { C.gold, GOLD2 },
        gem    = { RUNE, C.accent },
        grip   = { C.panel2, C.panel },
    }

    -- شكل السيف: لكل صف y نرجع مقاطع { من x ، إلى x ، نوع } للجهة اليمنى (تنعكس لليسار)
    local function rowSegs(y)
        local out = {}
        local function add(a, b, k)
            if b - a > 0.4 then out[#out + 1] = { a, b, k } end
        end
        if y >= -176 and y <= 0 then -- النصل
            local hw
            if y > -62 then hw = 15.5 * ((-y / 62) ^ 0.55) else hw = 15.5 + 1.5 * ((-y - 62) / 114) end
            local fz = (y >= -150 and y <= -24) and 2.4 or 0
            if hw > 0.5 and hw > fz then
                add(0, fz, "fuller")
                local e0 = math.max(fz, hw - 3)
                add(fz, e0, "steel")
                add(e0, hw, "edge")
            end
        end
        if y >= -188 and y < -176 then add(0, 11, "collar") end
        if y >= -206 and y < -188 then -- الواقي (هلال)
            local hw = 20 + 5 * (1 - math.abs((y + 197) / 9) ^ 2)
            if math.abs(y + 197) <= 4.5 then add(0, 4.6, "gem"); add(4.6, hw, "gold") else add(0, hw, "gold") end
        end
        local lo, hi
        for x = 20, 84 do -- أجنحة الواقي المنحنية للأعلى
            local u = (x - 20) / 64
            local top = -206 - (u ^ 1.8) * 30
            if y >= top and y <= top + 16 * (1 - u ^ 0.8) + 3 then
                lo = lo or x
                hi = x
            end
        end
        if lo then add(lo, hi + 1, "gold") end
        if y >= -252 and y < -206 then -- المقبض
            local k = math.floor((-y - 206) / 7) % 2
            add(0, 7.2 + ((y > -232 and y < -224) and 1.2 or 0), (k == 0) and "gold" or "grip")
        end
        if y >= -286 and y < -252 then -- الرأس الكروي
            local hw = 17 * math.sqrt(math.max(0, 1 - ((y + 269) / 17) ^ 2))
            if math.abs(y + 269) <= 6.5 and hw > 2 then add(0, hw * 0.45, "gem"); add(hw * 0.45, hw, "gold") else add(0, hw, "gold") end
        end
        if y >= -298 and y < -286 then add(0, 4 * (1 - (-286 - y) / 12), "gold") end
        return out
    end

    local slices = {}
    do
        local y = -298
        while y < 0 do
            local step = (y > -62 or y < -176) and 1 or 2
            for _, sg in ipairs(rowSegs(y)) do
                for side = -1, 1, 2 do
                    local x0, x1 = sg[1] * side, sg[2] * side
                    if x0 > x1 then x0, x1 = x1, x0 end
                    local f = Instance.new("Frame")
                    f.BorderSizePixel = 0
                    f.BackgroundColor3 = KIND[sg[3]][side == -1 and 1 or 2]
                    f.BackgroundTransparency = 1
                    f.ZIndex = (sg[3] == "gold" or sg[3] == "gem") and 20 or 17
                    f.Parent = sword
                    slices[#slices + 1] = { f = f, x0 = x0, x1 = x1, y = y, h = step, order = -y / 298, dir = (#slices % 4 < 2) and -1 or 1 }
                end
            end
            y += step
        end
    end

    local groove = box(sword, 0, -87 * HD, 4 * HD, 126 * HD, RUNE, 19)
    groove.BackgroundTransparency = 1
    round(groove)
    local shine = box(sword, 0, -44 * HD, 30 * HD, 5 * HD, C.text, 22)
    shine.BackgroundTransparency = 1

    -- forge: تجميع السيف (0 → 1) ، turn: دوران ثلاثي الأبعاد ، power: توهج
    local pose = { forge = 0, turn = 0, power = 0 }
    local lastKey
    local function drawSword(t)
        local face = math.max(0.12, math.abs(math.cos(pose.turn)))
        local key = pose.forge * 1000 + face
        if key ~= lastKey then -- نعيد الرسم فقط إذا تغيّر شي (أخف على الجهاز)
            lastKey = key
            for _, s in ipairs(slices) do
                local k = math.clamp(pose.forge * 1.6 - s.order * 0.6, 0, 1)
                local e = 1 - (1 - k) ^ 3
                local fly = (1 - e) * 260 * HD * s.dir
                s.f.Position = UDim2.new(0.5, math.floor(s.x0 * face * HD + fly), 0.5, math.floor(s.y * HD))
                s.f.Size = UDim2.fromOffset(math.max(1, math.ceil((s.x1 - s.x0) * face * HD)), math.ceil(s.h * HD) + 1)
                s.f.BackgroundTransparency = 1 - e
            end
        end
        groove.Size = UDim2.fromOffset(4 * HD * face, 126 * HD)
        groove.BackgroundTransparency = 1 - pose.power * (0.75 + math.sin(t * 7) * 0.25)
        for i, a in ipairs(aura) do
            a.BackgroundTransparency = 1 - pose.power * (0.13 - i * 0.022) * (1 + math.sin(t * 4 - i) * 0.3)
        end
        local run = (t * 0.7) % 1.6
        shine.Position = UDim2.new(0.5, 0, 0.5, (-165 + run * 110) * HD)
        shine.Size = UDim2.fromOffset(26 * face * HD, 4 * HD)
        shine.BackgroundTransparency = (pose.forge >= 1 and run < 1) and 0.4 or 1
    end

    local function animatePose(key, goal, dur)
        local from, t0 = pose[key], os.clock()
        while alive() and not skipped do
            local k = math.clamp((os.clock() - t0) / dur, 0, 1)
            pose[key] = from + (goal - from) * (k * k * (3 - 2 * k))
            if k >= 1 then break end
            task.wait()
        end
    end

    -- دائرة سحرية تدور حول الختم
    local magic = {}
    for i = 1, 36 do
        local d = disc(stage, 0, 0, (i % 3 == 0) and 7 or 3, (i % 2 == 0) and RUNE or C.gold, 14)
        d.BackgroundTransparency = 1
        magic[i] = d
    end

    ---------------------------------------------------------------
    -- النصوص وزر التخطي
    ---------------------------------------------------------------
    local title = text("Z  X  C  V", 144, 260, 56, C.gold, Enum.Font.GothamBlack)
    local titleStroke = stroke(title, DARK, 2, 1)
    titleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    local sub = text("النسخة الأسطورية  •  v7.0", 184, 240, 17, C.accent)
    local status = text("", 214, 300, 19, C.text)

    local welcome = text("أهلاً " .. LP.DisplayName, 238, 300, 18, C.gold)
    local track = box(textLayer, 0, 260 * fit, 240 * fit, 5, DARK, 30)
    round(track)
    stroke(track, C.accent2, 1, 0.4)
    local fill = box(track, 0, 0, 0, 5, C.accent2, 31)
    fill.AnchorPoint = Vector2.new(0, 0)
    fill.Position = UDim2.new()
    fill.Size = UDim2.fromScale(0, 1)
    round(fill)

    local motes = {}
    for i = 1, 45 do
        local d = disc(lg, 0, 0, math.random(2, 5), (i % 3 == 0) and C.gold or ((i % 3 == 1) and C.accent2 or C.accent), 11)
        motes[i] = { f = d, x = math.random(), p = math.random(), v = math.random(4, 14) / 100 }
    end

    local skip = new("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 64), Size = UDim2.fromOffset(84, 30),
        BackgroundColor3 = DARK, BackgroundTransparency = 0.3, Text = TR("تخطي ››"), TextColor3 = STEEL,
        TextSize = 13, Font = Enum.Font.GothamBold, ZIndex = 40,
    }, lg)
    corner(skip, 8)
    skip.Activated:Connect(function() skipped = true end)

    local born = os.clock()
    local anim = RunService.RenderStepped:Connect(function()
        local t = os.clock() - born
        drawSword(t)
        for _, m in ipairs(motes) do
            local k = (m.p + t * m.v) % 1
            m.f.Position = UDim2.fromScale(m.x + math.sin(t + m.p * 9) * 0.02, 1.02 - k * 1.05)
            m.f.BackgroundTransparency = 0.25 + k * 0.7
        end
        for i, d in ipairs(magic) do
            local a = i / 36 * math.pi * 2 + t * 0.9
            local r = 108 + math.sin(t * 3 + i) * 4
            d.Position = UDim2.new(0.5, math.cos(a) * r, 0.5, math.sin(a) * r)
            d.BackgroundTransparency = 1 - pose.power * 0.9
        end
        for _, f in ipairs(flames) do
            local k = (t * f.v + f.p) % 1
            f.f.Position = UDim2.new(0.5, f.x + math.sin(t * 6 + f.p * 20) * 7 * k, 0.5, -36 - k * 48)
            local d = 20 * (1 - k) + 2
            f.f.Size = UDim2.fromOffset(d, d)
            f.f.BackgroundColor3 = C.gold:Lerp(C.accent, k)
            f.f.BackgroundTransparency = 0.15 + k * 0.85
        end
    end)

    local function sparks(y, count)
        for _ = 1, count do
            local a = math.rad(math.random(190, 350))
            local r = math.random(40, 130)
            local s = disc(stage, 0, y, math.random(3, 6), (math.random() < 0.5) and C.gold or C.accent2, 25)
            tween(s, 0.8, { Position = UDim2.new(0.5, math.cos(a) * r, 0.5, y + math.sin(a) * r + 70), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
            task.delay(0.85, function() s:Destroy() end)
        end
    end

    local function ringWave(color, size, delayTime)
        task.delay(delayTime, function()
            if not alive() then return end
            local f = disc(stage, 0, 0, 30, color, 13)
            f.BackgroundTransparency = 1
            local s = stroke(f, color, 6, 0.1)
            tween(f, 1, { Size = UDim2.fromOffset(size, size) }, Enum.EasingStyle.Quart)
            tween(s, 1, { Transparency = 1, Thickness = 1 }, Enum.EasingStyle.Quad)
            task.delay(1.05, function() f:Destroy() end)
        end)
    end

    local function cracks()
        for i = 1, 8 do
            local a = math.rad(i * 45 + 22)
            local x, y = math.cos(a) * 70, math.sin(a) * 70
            for k = 1, 4 do
                local a2 = a + math.rad(math.random(-28, 28))
                local nx, ny = x + math.cos(a2) * 38, y + math.sin(a2) * 38
                local c = box(stage, (x + nx) / 2, (y + ny) / 2, 0, 5 - k, RUNE, 12)
                c.Rotation = math.deg(math.atan2(ny - y, nx - x))
                task.delay(k * 0.07, function() tween(c, 0.15, { Size = UDim2.fromOffset(40, 5 - k) }) end)
                x, y = nx, ny
            end
        end
    end

    ---------------------------------------------------------------
    -- القصة
    ---------------------------------------------------------------
    wait_(0.5)
    tween(title, 1, { TextTransparency = 0 })
    tween(titleStroke, 1, { Transparency = 0 })
    tween(sub, 1.4, { TextTransparency = 0 })
    tween(welcome, 1.8, { TextTransparency = 0 })
    status.Text = TR("البوابة مقفولة...")
    tween(status, 0.6, { TextTransparency = 0 })
    wait_(1)

    -- السيف يتجمّع قطعة قطعة
    status.Text = TR("السيف يتشكّل...")
    animatePose("forge", 1, 1.6)
    ringWave(C.gold, 260, 0)
    status.Text = TR("السيف يستيقظ...")
    animatePose("power", 1, 0.6)
    animatePose("turn", math.pi * 2, 1.3)

    -- يرتفع ويشحن ثم يطعن
    tween(sword, 0.8, { Position = UDim2.new(0.5, 0, 1, -52) }, Enum.EasingStyle.Sine)
    ringWave(RUNE, 200, 0.2)
    wait_(1)
    tween(slot, 0.2, { Size = UDim2.fromOffset(54, 5) })
    tween(sword, 0.2, { Position = UDim2.new(0.5, 0, 1, 36) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    wait_(0.2)
    if not skipped then
        sparks(0, 34)
        local pillar = box(stage, 0, -130, 44, 280, RUNE, 12)
        pillar.BackgroundTransparency = 0.45
        new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NK(0, 1), NK(1, 0) }) }, pillar)
        tween(pillar, 0.9, { Size = UDim2.fromOffset(6, 360), BackgroundTransparency = 1 }, Enum.EasingStyle.Quart)
        task.delay(1, function() pillar:Destroy() end)
        ringWave(C.text, 340, 0)
        ringWave(RUNE, 460, 0.12)
        ringWave(C.gold, 580, 0.24)
        cracks()
        for i = 1, 8 do
            stage.Position = UDim2.new(0.5, 0, 0.5, (i % 2 == 0 and 1 or -1) * (9 - i))
            task.wait(0.025)
        end
        stage.Position = UDim2.fromScale(0.5, 0.5)
        -- يغوص ببطء لحد الواقي
        status.Text = TR("السيف يدخل القفل...")
        tween(sword, 1.1, { Position = UDim2.new(0.5, 0, 1, 112) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        for _ = 1, 5 do
            sparks(0, 9)
            wait_(0.22)
        end
        ringWave(RUNE, 300, 0)
    end
    left.ring.Color = RUNE
    right.ring.Color = RUNE

    -- الجواهر تضوي وحدة وحدة (شريط التحميل)
    local STEPS = { "فك القفل الأول...", "تفعيل مضاد القذف...", "تجهيز مضاد المضايقة...", "تشغيل الرادار..." }
    for i, g in ipairs(gems) do
        if skipped or not alive() then break end
        g.on = true
        tween(g.f, 0.3, { BackgroundColor3 = RUNE })
        g.s.Color = C.gold
        g.f.Size = UDim2.fromOffset(20, 20)
        tween(g.f, 0.4, { Size = UDim2.fromOffset(13, 13) }, Enum.EasingStyle.Back)
        status.Text = TR(STEPS[math.ceil(i / 3)]) .. "  " .. math.floor(i / 12 * 100) .. "%"
        tween(fill, 0.3, { Size = UDim2.fromScale(i / 12, 1) })
        wait_(0.3)
    end

    if alive() and not skipped then
        status.Text = TR("السيف يدوّر القفل...")
        animatePose("turn", math.pi * 4, 1)
        ringWave(C.gold, 420, 0)
        status.Text = TR("انفتحت البوابة")
        for _, b in ipairs(bolts) do
            tween(b.f, 0.6, { Position = UDim2.new(0.5, b.x * 175, 0.5, b.y), BackgroundTransparency = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        end
        wait_(0.8)
    end

    -- السيف يصعد والباب ينفتح
    if alive() then
        skip:Destroy()
        tween(sword, 0.8, { Position = UDim2.new(0.5, 0, 1, -800) }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        task.wait(0.5)
        -- كل شي فوق الباب يختفي بهدوء
        anim:Disconnect()
        for _, m in ipairs(motes) do m.f:Destroy() end
        for _, d in ipairs({ track, fill }) do tween(d, 0.4, { BackgroundTransparency = 1 }) end
        for _, d in ipairs(stage:GetDescendants()) do
            if d ~= sword and not d:IsDescendantOf(sword) then
                if d:IsA("Frame") then
                    tween(d, 0.4, { BackgroundTransparency = 1 })
                elseif d:IsA("TextLabel") then
                    tween(d, 0.4, { TextTransparency = 1 })
                elseif d:IsA("UIStroke") then
                    tween(d, 0.4, { Transparency = 1 })
                end
            end
        end
        for _, d in ipairs(textLayer:GetDescendants()) do
            if d:IsA("TextLabel") then
                tween(d, 0.4, { TextTransparency = 1 })
            elseif d:IsA("UIStroke") then
                tween(d, 0.4, { Transparency = 1 })
            end
        end
        -- شعاع ضوء من فتحة الباب
        local beam = box(lg, 0, 0, 0, 0, RUNE, 1)
        beam.Size = UDim2.new(0, 0, 1, 0)
        beam.BackgroundTransparency = 0.55
        new("UIGradient", { Transparency = NumberSequence.new({ NK(0, 1), NK(0.5, 0), NK(1, 1) }) }, beam)
        tween(beam, 2, { Size = UDim2.fromScale(1.2, 1), BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
        task.wait(0.4)
        tween(left.door, 2, { Position = UDim2.new(-0.52, 0, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
        tween(right.door, 2, { Position = UDim2.new(1.02, 0, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
        task.wait(2.05)
    end

    anim:Disconnect()
    lg:Destroy()
    if gui.Parent and onDone then onDone() end
end

---------------------------------------------------------------------
-- STARTUP  (تُبنى القائمة خلف شاشة التحميل ثم تُفتح بعد انتهائها)
---------------------------------------------------------------------
task.spawn(function()
    UI.loading = true
    buildMain()
    buildFloat()
    refreshStatus(true)
    addLog("System", "تم تشغيل ZXCV", C.good)
    if not gui.Parent then return end
    showLoader(function()
        UI.loading = false
        if not gui.Parent then return end
        UI.float.Visible = true
        tween(UI.floatScale, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)
        task.wait(0.1)
        setOpen(true)
        notify("ZXCV", "الدرع يعمل  •  RightShift لإخفاء القائمة  •  P للطوارئ", C.good)
    end)
end)
