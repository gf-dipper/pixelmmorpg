# UI/UX – tervezési javaslat (T8)

> **Tulajdonos:** Art Director (a 8. pontot a Lead Programmer pontosítja). **Állapot:** tervezési javaslat a CD-nek, **semmit nem
> rögzít**, assetet és kódot nem gyárt. A CD döntéseit a Technical Writer veszi fel a GDD-be (D-xxx).
> **Keretek:** D-009, D-013, D-015 (640×360, egész számú skálázás), D-016, D-023, D-025 – D-029, D-030 (kulcsalapú lokalizáció),
> D-032 – D-035, valamint a CD 2026-11-30-i döntései, amelyeket adottnak veszünk: 8 irányú mozgás és játékos (M3-ban 4 irányú sprite,
> D-036), Vándorrang 0–70 statbónusz és tartalomzár nélkül (D-037), mana **vagy** Fókusz (M3-teszt, adatkapcsoló), PvP-ben a nagy
> sebzésű képesség előrejelzése ≥ 0,45 s, egy játékosra egyszerre legfeljebb 2 támadó készülődés (a rajzók kivételek), mesterfok
> karakterenként 2, fiókonként 3, Mélyülő 1–10. **Ház (D-044, CD 2026-11-30):** külön instance, a világban egy kapu vezet hozzá
> (kívülről a homlokzat, a név és a címer látszik), **fiókonként 1 ház**, amelyet a fiók minden karaktere használhat. A fokozatok
> (Vándorkamra → Kunyhó → Ház → Udvarház) méretkategóriája kötött, a belső elrendezés szabad. A Vándorkamrában mind a 8 mesterségnek saját,
> 4 állapotú munkaállomása van. A városi műhely ugyanazt az alapfunkciót adja. A céhház külön rendszer. (D-045 szerint frissítve, 2026-11-30) Realmenként 1 ház, lakótárs nincs; a Unique szellemváltozatként állítható ki, a valódi tárgy a hordozónál marad (D-045).
> **Kapcsolódó:** `ART_BIBLE.md`, `ARCHITECTURE.md` 7., `PROGRESSION.md`, `CHARACTER.md` (3.3, 4.3, 7.2), `COMBAT_PVP.md` (2.3, 4.,
> 6.), `CONTENT.md` (2.2, 3.3, 4.), `ITEMS_ECONOMY.md` (2., 3.3, 4.3, 5.8), `SOCIAL_HOUSING.md` (3. változat: 2., 4–6., 8.), `TECH_ARCHITECTURE.md` 9. (ház), `ART_AUDIO.md` (4.3, 6.).
> A mostani HUD: `game/scripts/ui/hud.gd`, `hud_bar.gd`, `hud_pixel_font.gd`, `world/dialogue_box.gd`.
> **Utolsó frissítés:** 2026-11-30 · Jelölés: **[J]** = javaslat · **[E]** = ellenőrizendő · minden méret a 640×360-as vásznon, px-ben.

## 0. Összefoglaló

| Téma | Javaslat |
|---|---|
| Alapelv | A UI ugyanazon a 640×360-as vásznon, ugyanakkora pixelekkel készül, mint a játék („UI = játékpixel”). Így a skálázás 2×, 3× és 4× esetén is pixelpontos. |
| Harci HUD | Csak a képernyő szélein van HUD-elem. Középen egy 400×252-es **harci zóna** marad, ahol csak a világhoz kötött jelek látszanak: telegraph, sebzésszám, fej feletti sáv és célzási nyíl. |
| Képességsáv | 8 hely egy sorban, 256×28 px, alul középen: alaptámadás, kitérés · 2 fegyver, 1 kiegészítő · 2 szabad · stílus (passzív). A cooldownt pixeles óramutató-söprés mutatja. |
| Erőforrás | A `resource_rules.json` dönti el: `cooldown_only` esetén nincs sáv, `focus_spells` vagy `focus_all` esetén „Fókusz” vagy „Mana” sáv jelenik meg. A név és a szín kulcsból jön. |
| Célzás | Hardveres kurzor egész skálára előre nagyított képekkel. A pontos célirányt 16 szögű nyíl mutatja a karakter lábánál, a sprite 8 irányba fordul (M3-ban 4 irányba). |
| Szöveg | Saját, szkriptből generált pixelfont 3 méretben, teljes magyar ékezetkészlettel. Minden szöveg kulcsból jön, magyar és angol `.po` fájlból, CI-ellenőrzött pixelkerettel. |
| Bemenet | **KB-A:** egér + Q/E/R/F, a 2 fegyverhely RMB és Q, kitérés Space, interakció G. Kontroller nem kell az induláshoz, de a menük induláskor is fókusszal navigálhatók. |
| Gyártás | ≈ 600 ikon és ≈ 25 panel, ≈ 1 300 gen és ≈ 105 óra kézi munka. Az ikonok `create_image_pixen` 24×24-es hívással készülnek (1 gen/db), a díszes keretek `create_ui_asset` hívással, a sima keretek, a státuszikonok és a font szkriptből. |

## 1. UI-elvek

### 1.1 Olvashatóság 640×360-on

| Elem | Minimum / szabvány [J] | Indok |
|---|---|---|
| Szöveg | `ui_regular`: nagybetű 7 px, x-magasság 5 px, sormagasság **12 px** (2 px hely az ő/ű kettős ékezetnek) | ART_AUDIO 6.; egy teljes szélességű sorba ~95 karakter fér |
| Cím, nagy szöveg | `ui_large`: nagybetű 10 px, sormagasság 16 px | régiócím, ablakcím, akadálymentes mód |
| Számok | `ui_numeric` 5×7 körvonallal (sebzés), `ui_tiny` 3×5 (sávszám, billentyűjel) | a `ui_tiny`-be **lokalizált szöveg nem kerülhet** (nincs benne ékezet) |
| Ikon | képesség és tárgy 24×24 (slot 28×28), fogyó 16×16, státusz 8×8 (kerettel 10×10) | ART_AUDIO 6., COMBAT 4.2 |
| Kattintható felület | ≥ 12×12 px (3× skálán 36×36 képernyőpixel) | egérrel kényelmes |
| Kontraszt | szöveg `f4f1f8` a `1c1826` alapon; másodlagos szöveg `9d99b0`; a világ fölött lebegő szöveg 1 px-es `0d0b14` körvonalat kap | Art Bible 7.2: a legvilágosabb színek a karakterek, a fény és a jelek színei |
| Fény a kereten | a bronzkeret (`7a4f1c` → `b88a2e`) bal felső éle világos, a jobb alsó sötét | Art Bible 5.: a fény balról felülről jön |
| Áttetszőség | nincs félig átlátszó UI-pixel. A „sötétített háttér” 2×2-es dither | bináris alfa (Art Bible 2.) |

### 1.2 Pixel-perfect skálázás

A mostani projektbeállítás (`stretch/mode="viewport"`, `scale_mode="integer"`) mellett a UI a 640×360-as nézetben rajzolódik, így
a játékkal együtt skálázódik.

| Kimenet | Skála | Megjelenés |
|---|---|---|
| 1280×720 | 2× | teljes kép |
| 1366×768 | 2× | 43/24 px-es fekete keret |
| 1280×800 (Steam Deck) | 2× | 40 px-es sáv fent és lent |
| 1920×1080 | 3× | teljes kép |
| 1920×1200, 2560×1080 | 3× | fekete sáv, illetve oldalsáv. A „kitöltés” (expand) a D-015 módosítása lenne, ezért most nem javaslom. |
| 2560×1440 / 3840×2160 | 4× / 6× | teljes kép |

### 1.3 Opcionális UI-skála és a D-015

| | **U1: UI = játékpixel** (alap) | **U2: nagy szöveg** (akadálymentes) | U3: sűrű UI-réteg |
|---|---|---|---|
| Lényeg | minden 1× a 640×360-as vásznon | a szöveg `ui_large`-ra vált, az ablakok újratördelődnek, a HUD-ikonok maradnak | a UI külön vásznon fut: 3× kimeneten 960×540 2×-es pixelekkel, 4× kimeneten 1280×720-on |
| ×2 a belső vásznon? | – | **nem**: a 2×-es HUD a kép felét eltakarná, ezért nagyobb betűt rajzolunk a nagyítás helyett | – |
| D-015 | ✅ | ✅ (natív betű, egész pixel) | ⚠️ kétféle pixelméret („mixel”), módosítja a renderelési szabályt → CD |
| Költség | 0 | +1 betűméret, és minden ablaknak tördelhetőnek kell lennie | nagy: a játékot `SubViewport`-ba kell tenni, és két UI-elrendezést kell karbantartani |
| Javaslat | **induláskor** | **induláskor** | később, csak a szövegnehéz ablakokra (chat, piac, krónika), külön CD-döntéssel |

**Menübeli nagyítás [J]:** a karakterkészítés és a paper doll előnézete 2× vagy 3× egész számú nagyítással jelenik meg (64 → 128/192 px).
Ez szintén „mixel”, de csak harcon kívüli menükben, ezért külön CD-kérdés (10/3.).

### 1.4 Minimalista harci HUD – zónák

```
 x: 0   8         120                                      520        632 640
 y:0 ┌──────────────────────────────────────────────────────────────────────┐
     │ játékoskeret     │ bosskeret / régióbanner (felső sáv)│  minitérkép  │
  48 ├──────────────────┼────────────────────────────────────┼──────────────┤
     │ csapat / raid    │                                    │ küldetés-    │
     │ (bal oszlop)     │        HARCI ZÓNA 400×252          │ követő       │
     │                  │  csak világhoz kötött jelek:       │ (jobb oszlop)│
     │                  │  telegraph, sebzésszám, fej feletti│              │
     │                  │  sáv, célzási nyíl, saját előnézet │              │
 300 ├──────────────────┴────────────────────────────────────┴──────────────┤
     │ chat (összecsukva 3 sor)   │  képességsáv 256×28  │ fogyók │ társ    │
 360 └──────────────────────────────────────────────────────────────────────┘
```

Szabályok: (1) képernyőhöz kötött HUD-elem nem lóghat a harci zónába. Kivétel a kinyitott chat, ha a játékos gépel. (2) Harcon kívül
teljes HP mellett a játékoskeret beállítástól függően elrejthető. A képességsáv marad, mert a játékos megszokja a helyét. (3) Egyszerre
legfeljebb 1 felugró értesítés (toast) látszik, a jobb oszlopban, 3 s-ig.

### 1.5 Akadálymentesség

| Beállítás | Változatok | Mit érint |
|---|---|---|
| Színvak mód | ki / deuteranópia / protanópia / tritanópia | telegraph: a narancs dupla peremet, a lila befelé mutató chevronokat kap (ART_AUDIO 4.3), és a módhoz igazított színt; a ritkaságot a keret formája is jelzi; a házszerkesztőben az érvényes és érvénytelen cella mintát is kap (✓ vagy × sraffozás) |
| Szövegméret | normál (`ui_regular`) / nagy (`ui_large`) | ablakok, tooltip, párbeszéd, chat (U2) |
| Képremegés | 0 / 50 / 100% | kamerarázás becsapódáskor |
| Villogás csökkentése | ki / be | a telegraph utolsó 0,15 s-os villanása helyett vastagodó perem; találatkor a fehér villanás 1 kocka; a „kész” jelzés villanás nélkül |
| Sebzésszámok | mind / csak saját és bejövő (alap) / ki | 2.6 |
| Tartás vagy váltás | íjfelhúzás, előnézet, Pajzsfal | kattintásra váltó mód a tartás helyett |
| Kurzor | méret 1×/2× (a skálán felül), magas kontrasztú változat | 2.4 |
| Hangjelzés | külön hangerő a telegraph-hangoknak; felirat a hangjelzésekhez | ART_AUDIO 7. |
| Billentyűzetes játék | csak billentyűzetes preset (6.3) | egér nélküli célzás a nézési irányba |

### 1.6 Magyar és angol szöveg, kulcsalapú lokalizáció

| Kulcs | HU | EN | Tanulság |
|---|---|---|---|
| `ui.market.order_board` | Megrendeléstábla | Order Board | a magyar összetett szó hosszabb, és nem törhető |
| `ui.journal.wanderer` | Vándornapló | Wanderer's Journal | itt az angol a hosszabb |
| `status.root` | Gyökerezés | Rooted | rövid címke: ikon és tooltip |
| `ui.housing.visitor_mode` | Látogatói mód | Visitor Mode | ≈ azonos |

Szabályok [J]: (1) **Minden szöveg kulcs**, a kódban nincs beégetett felirat (a mai „HP” és „[E]” is kulcs lesz). (2) Helykeret: a
legrövidebb gombra is `max(HU, EN) × 1,3` szélesség jut (tartalék egy harmadik nyelvnek). Ha nem fér el, `…` és tooltip következik,
gombon soha nem tördelünk. (3) A HUD szöveg nélküli: ikon és szám, a szöveg tooltipbe kerül. (4) A mondatok nem állnak össze darabokból,
hanem teljes mondatkulcsok névvel ellátott helyőrzőkkel (`{item}`). A ragozott helyre nem kerül változó név: „Ereklye: {item} – halványul”
a „A(z) {item} halványul” helyett, vagy egy `a/az` névelő-segédfüggvény illeszti a névelőt. (5) Számformátum: HU „1 500”, „1,5 s”;
EN „1,500”, „1.5 s”. Többes szám: a magyar számnév után egyes számot használ, az angolnál `tr_n` kell. (6) Nyelvváltás újraindítás
nélkül működik. (7) Pszeudonyelv (`xx`): +40% hossz és minden ékezet, a CI-ben és a QA-képernyőképeken fut.

## 2. Harci HUD

### 2.1 Elemek és helyük (640×360)

| Elem | Téglalap (x, y, w, h) | Tartalom | Adatforrás |
|---|---|---|---|
| Játékoskeret | 8, 6, 112, 32 | szív-ikon, HP-sáv 100×7 a számmal (`ui_tiny`), erőforrássáv 100×4, státuszsor (10×10, max. 8, utána „+N”) | `Health`, `resource_rules.json`, `StatusEffects` |
| Bosskeret | 200, 4, 240, 42 | név, HP 240×6 fázisjelekkel (pl. 70%, 35%), törésmérő 240×2, megszakítható cast fehér keretben | COMBAT 3.3, 4.3 |
| Minitérkép | 560, 8, 72, 72 | 2 px/tile (36×36 tile), 8 irányú játékosnyíl, csapattagok, mécses, küldetés-területkör | `MapData` |
| Zóna és követő | 520, 82, 112, 88 | zónanév, fokozat (I–V, Hősi, Mélyülő n + fonatjegy-ikonok), max. 3 követett küldetés (cím + lépés) | CONTENT 2. |
| Csapatkeretek (2–5) | 8, 48, 88, 80 | név, HP 60×3, 2 státusz; az NPC-társ lámpásjelet kap; halott: szürke + 10 s-os „hamvadó” gyűrű | CHARACTER 5.1 |
| Képességsáv | 192, 324, 256, 28 | 2.3 | loadout |
| Mesteri XP | 192, 320, 256, 2 | az utoljára nőtt iskola sávja, 5 s után eltűnik | PROGRESSION 3.1 |
| Fogyók, társ | 456, 332, 64, 20 | 2 fogyóhely (16×16, közös 20 s cd), társparancs | CHARACTER 4.2, CONTENT 7.2 |
| Chat (összecsukva) | 8, 280, 176, 36 | az utolsó 3 sor 8 s-ig, körvonalas szöveggel, háttér nélkül | 5.1 |

### 2.2 Életerő és erőforrás (Mana vagy Fókusz)

| `resource_rules.mode` | Erőforrássáv | Képességikon | Megjegyzés |
|---|---|---|---|
| `cooldown_only` (E-A) | nincs, a keret 8 px-lel alacsonyabb | csak cooldown | a HUD semmit nem mutat, ami nem működik |
| `focus_spells` (E-C) | „Fókusz”, kék (`4f74c4` → `7fb0e8`) | a Fókuszba kerülő ikon sarkában költségpötty; ha nincs elég Fókusz, az ikon sötétített ditherrel és piros számmal jelenik meg | az alaptámadás találata tölt: a sáv 1 kockára felvillan |
| `focus_all` (E-B) | „Mana”, ugyanaz a sáv | minden ikonnál ugyanígy | |

A név (`display_key`), a szín és a láthatóság a `resource_rules.json`-ból jön [J, LP-séma], így az M3-teszt kódváltozás nélkül
kapcsolható. A HP-sáv 25% alatt lassan pulzál, és szívdobbanás-hang szól. **Teljes képernyős piros szín nincs**, mert eltakarná a narancs
telegraphot: helyette a kép szélén egy 4 px-es ditheres sáv jelenik meg.

### 2.3 Képességsáv (5 hely + alaptámadás, kitérés, stílus)

```
 192                                                                  448
 ┌──┐┌──┐  ┌──┐┌──┐┌──┐  ┌──┐┌──┐  ┌──┐     slot 28×28 (ikon 24×24), csoportköz 8 px, helyköz 2 px
 │BM││␣ │  │JM││Q ││E │  │R ││F │  │✦ │     BM/JM = bal/jobb egérgomb-glifa · ␣ = Szóköz
 └──┘└──┘  └──┘└──┘└──┘  └──┘└──┘  └──┘
 alap kit.  fegyv.fegyv.kieg. szab. szab. stílus (passzív, aura színével)
```

| Állapot | Megjelenés [J] |
|---|---|
| Cooldown | **pixeles óramutató-söprés**: egy előre számolt 24×24-es szögtérkép alapján pixelenként sötétedik (2×2 dither), középen `ui_numeric` másodperc (> 1 s), 1 s alatt nincs szám |
| Kész | 1 px-es arany keretvillanás egy kockán át, villogáscsökkentés mellett csak keretszín |
| Nem használható | erőforráshiány: piros költség · harcban zárt csere: lakat a sáv bal végén · CC alatt: lila sarokjel |
| Tartott előnézet | az ikon 1 px-lel lejjebb, a keret cián |
| Billentyűjel | a slot bal alsó sarkában `ui_tiny` vagy glifa, átkiosztáskor automatikusan frissül |
| Stílus | passzív ikon; a tooltip a szabályt, az árát (pirossal) és az átalakított képességeket mutatja. Nem kap külön gombot: a stílus a meglévő képességeket alakítja át (PROGRESSION 2. B) |

### 2.4 Célzás: kurzor, célkereszt, irányjelzés

- **Kurzor:** a hardveres kurzor (`Input.set_custom_mouse_cursor`) skálánként előre nagyított képekből áll (16 → 32/48/64 px, nearest).
  Így nincs képkockányi késés, és pixelpontos marad. A célzási szög a nem kerekített egérpozícióból számol (szögindex 0–255, COMBAT 2.3).
- **Két kurzor:** *mutató* a UI fölött és harcon kívül, *célkereszt* harci állapotban (az utolsó 1,5 s-ban célzott vagy castolt).
- **Irányjelző nyíl:** egy 5×5-ös nyíl 20 px-re a karakter közepétől, **16 előre rajzolt szögben** (ugyanaz a felosztás, mint az
  effekteknél, ART_AUDIO 4.4). A 8 irányú sprite 45°-os lépésben fordul, a nyíl pontosabb, a hitbox pedig a pontos szöget használja.
  M3-ban, a 4 irányú sprite mellett a nyíl adja az átlós célzás olvashatóságát.
- **Saját előnézet:** gombtartás közben a hatásterület **csak cián, pontozott körvonal kitöltés nélkül** (`3fd1c4`) és csak a saját
  kliensen. Így soha nem téveszthető össze az ellenfél meleg színű, kitöltött telegraphjával. Gyorscast módban nincs előnézet.
- **Irány rögzítése:** a cast kezdő tickjén a nyíl 1 kockára kifehéredik (R6: a windup alatt nem követi az egeret).

### 2.5 Csapat-, raid- és bossmezők

| Mód | Keretek | Különlegesség |
|---|---|---|
| Csapat (2–5) | bal oszlop, 88×18 tagonként | szerepcímke (opcionális), „tanulós” jel, felélesztés-gyűrű |
| Raid (6–10) | 2 oszlop × 5 cella, 54×14 (név 7 karakterig, HP 52×2), 8, 48, 112, 80 | MMB-vel földi jelölő (5 szín + forma); csoportosítás a mechanikákhoz („1. csoport fent”) |
| Boss | felül középen (az M1-ben alul volt) | fázisjelek, törésmérő, megszakítható cast; több boss esetén 2 keskeny sáv egymás alatt |
| Elit, PvP-ellenfél | fej fölött: név, 2 módosító-ikon, HP 20×2, 8×8-as státuszok (max. 3) | a ≥ 0,45 s-os PvP-windupot és a megszakítható castot a fej fölötti cast-sáv is jelzi |

### 2.6 Sebzésszámok és állapothatások

| Szám | Szín | Szabály [J] |
|---|---|---|
| Kimenő | `f4f1f8` körvonallal | a mai arany helyett: a sárga-arany a telegraph színe (ART_AUDIO 4.3) |
| Kritikus | `e6c25a`, `ui_large` számjegy + „!” | ritka, ezért kiemelhető |
| Bejövő | `e0513e` | a játékos fölött, balra sodródik |
| Gyógyulás, elnyelés | `80b84a` „+N”, acél `9aa6bd` „(N)” | |
| Halmozás | a DoT- és rajzótalálatok 0,5 s-onként összeadódnak; legfeljebb 24 szám; csak egész pixeles mozgás (12 px / 0,6 s) | |
| Raidben | alapból csak a saját és a bejövő szám látszik | a zsúfoltság ellen |

**Státusz:** a COMBAT 4.1 8 hatása + buffok. Saját keretben 10×10 (8×8 ikon + 1 px-es keret); a keret formája a kategória: kemény CC
lila, szögletes keret · DoT cakkos keret · buff kerek sarkú arany keret · debuff piros keret. Az ikon alatt egy 8 px-es,
1 px magas sáv mutatja a hátralévő időt (szám helyett). Az immunitást fehér körvonal jelzi (COMBAT 4.2).

### 2.7 Telegraph és UI együtt

1. **Rétegsorrend:** talaj → saját előnézet → **ellenfél-telegraph** → karakterek → fej feletti sávok → sebzésszámok → képernyő-HUD.
2. **Foglalt színek:** a telegraph telített sárga, narancs, lila és fehér árnyalatai a harci zónában UI-felületen (panel, nagy kitöltés)
   nem jelenhetnek meg. Kis, körvonalas szövegben megengedettek (krit-szám).
3. **Képernyőn kívüli fenyegetés [J]:** ha egy rád irányuló windup a kép szélén kívül indul (a 640×360 csak 20×11 tile-t mutat), a kép
   szélén egy 7×7-es nyíl jelzi az irányát a veszély színével. Egyszerre legfeljebb 2 ilyen nyíl látszik, mert egyszerre legfeljebb
   2 támadó készülődhet; a rajzók nem kapnak nyilat.
4. **Mások effektjei:** raidben a többi játékos képesség-effektje beállítástól függően „csökkentett” (csak körvonal, részecske nélkül),
   hogy a boss telegraphja olvasható maradjon. Az alapérték 6 fő felett „csökkentett”.
5. A HUD nem villog a harci zónában. A „kész” villanás és a toast a kép szélén marad.

### 2.8 Vázlatok (1 karakter = 8 px)

**(b) Dungeon-harc – részletes** (1 sor = 12 px, 80×30):

```
  0         10        20        30        40        50        60        70       79
 ┌────────────────────────────────────────────────────────────────────────────────┐
 │♥[■■■■■■■■■□□□]112/140   SPÓRAANYA   2. fázis                     ┌─────────┐   │0
 │◆[▪▪▪▪▪▪▪▫▫▫▫▫] 64/100   [██████████████|█████████|░░░░░░░░░░░░]  │ ·  ▲    │   │1
 │▣▣▣                      törés ▮▮▮▮▮▯▯▯  ⟦Spóraszív-ének ▒▒▒░░⟧   │   ◉  ·  │   │2
 │                                                                  │ ○       │   │3
 │Liss     ■■■■■■■□                                                 └─────────┘   │4
 │ ▣                                                               Spórakripta    │5
 │Brenna ◊ ■■■■■□□□                                                  Hősi · II    │6
 │                                                             ▸ A kripta szíve   │7
 │Halvar   ■■■□□□□□                                               Győzd le a...   │8
 │ ▣▣                                                                             │9
 │                                                                                │10
 │                          ░░░░░░░                                               │11
 │                        ░░░░░░░░░░░   ← telegraph (narancs, ditherrel)          │12
 │                        ░░░(BOSS)░░░                                            │13
 │                          ░░░░░░░       24                                  ▶!  │14
 │                                   @›   -12                                     │15
 │                          ┊┊┊┊┊        ← saját előnézet (cián pontozás)         │16
 │                          ┊┊┊┊┊                                                 │17
 │                                                                                │18
 │                                                                                │19
 │                                                                                │20
 │                                                                                │21
 │                                                                                │22
 │[Csapat] Liss: gyűrű jön, ki a szélére!                                         │23
 │[Csapat] Brenna: gyógyítok                                                      │24
 │[Rendszer] Spóraanya: 2. fázis                                                  │25
 │                       ┌──┐┌──┐ ┌──┐┌──┐┌──┐ ┌──┐┌──┐ ┌──┐ ┌─┐┌─┐┌─┐            │26
 │                       │BM││␣ │ │JM││Q4││E │ │R ││F9│ │✦ │ │1││2││T│            │27
 │                       └──┘└──┘ └──┘└──┘└──┘ └──┘└──┘ └──┘ └─┘└─┘└─┘            │28
 └────────────────────────────────────────────────────────────────────────────────┘
```

(Q4 = 4 s-os cooldown, F9 = 9 s; ▶! = képernyőn kívüli windup; ◊ = NPC-társ; @› = játékos és célzási nyíl.)

**(a) Felfedezés** (1 sor = 24 px):

```
 ┌────────────────────────────────────────────────────────────────────────────────┐
 │♥[■■■■■■■■■■■■] (teljes HP-nál elrejthető)    ~ MOHASZÉL · I ~       ┌───────┐  │
 │                                          (régióbanner 3 s-ig)       │minitér│  │
 │                                                                     └───────┘  │
 │                                                         ▸ Az üszög nyoma       │
 │                                                         ◷ Mohaszarvas 14:20    │
 │                                @›                                              │
 │                                                       [hallott hír: Mécsvár…]  │
 │                                                                                │
 │ [Közeli] Edra: A láng hívott.                                                  │
 │                        [BM][␣] [JM][Q][E] [R][F] [✦]  [1][2]                   │
 └────────────────────────────────────────────────────────────────────────────────┘
```

**(c) Raid, 6–10 fő** és **(d) aréna, 3v3** (1 sor = 24 px):

```
 ┌───────────────────────────────────────┐  ┌───────────────────────────────────────┐
 │♥[■■■■■]  A LÁPI FONÓ [████|███░░] ┌──┐│  │♥[■■■■] ◆[▪▪▪] ⏱ 2:41  2 – 1  ┌───────┐│
 │Ann ■■ Bor■■  törés ▮▮▯ ⟦Fonás⟧    │mt││  │[PvP-értékek]                 │Kai ■■■││
 │Csa ■■ Dor■□                       └──┘│  │                              │Mo  ■□□││
 │Eli ■□ Fen■■   ③ ①  ← földi jelölők    │  │       @›        ‹ellenfél    │Rin ■■■││
 │Gáb ■■ Hed■■ (2×5 raidcella, 54×14)    │  │      (≥0,45 s cast-sáv fent) └───────┘│
 │      @›   (mások effektjei: csökk.)   │  │                         52 ms (ping)  │
 │ [Raid] Ann: 1. csoport fent!          │  │ (a chat csak a csapaté)               │
 │     [BM][␣] [JM][Q][E] [R][F] [✦]     │  │     [BM][␣] [JM][Q][E] [R][F] [✦]     │
 └───────────────────────────────────────┘  └───────────────────────────────────────┘
```

Az arénában a minitérkép helyére az ellenfelek keretei kerülnek, ellenfél-cooldown nem látszik (az a játékos tudása). A
„PvP-értékek” jelvény a PvP-réteget jelzi (COMBAT 5.4). A rangsorolt meccsen a stat-normalizálás a tooltipben látszik.

## 3. Képernyők és ablakok

**Ablakrendszer [J]:** három méret. **Kicsi** 240×160 (megerősítés, kötegbontás, csere-összegzés). **Közepes** 304×328 (két ablak
elfér egymás mellett: 8 + 304 + 16 + 304 + 8 = 640). **Nagy** 624×344 (térkép, fák, piac, krónika). Egyszerre legfeljebb
2 közepes vagy 1 nagy ablak lehet nyitva. Az ablak nem állítja meg a játékot, és a mozgást sem zárja le; a szövegmezőbe írás közben a
WASD nem mozgat. Az Esc a legfelső ablakot zárja. Ha a kurzor ablak fölött van, a kattintás nem támad. A tooltip legfeljebb 200 px
széles; az összevetés két tooltip egymás mellett.

| Képernyő | Tartalom | Elrendezés | Prioritás [J] |
|---|---|---|---|
| **Felszerelés és táska** (I, C) | paper doll: fej, test, kéz, láb, nyaklánc, 2 gyűrű, fő fegyver, kiegészítő; „Megjelenés” fül 6 kozmetikai hellyel és festékkel; a 3 fő stat, a hatékony HP, a sebzésszorzó, a Vándorrang (statok nélkül) és a felszerelés-sáv; táska 8×6 slot 26 px-es rácson, szűrőfülekkel | 2 közepes ablak, lásd a vázlatot. Tooltip: összevetés nyíllal (CHARACTER 3.3), jegyek, képességmódosító, mesterjel, kötődés, tartósság, Unique-állapot („Az ereklye nyugodt”, halványuló keret) | **M4** (az M3-ban egy minimális változat) |
| **Képességfák** (K) | 7 iskola listája mesteri szinttel (1–10) és XP-vel; a kiválasztott kis fa (5–8 csomópont: új képesség, ágválasztás bármikor átkapcsolva, passzív, cím); loadout: 5 hely + alap + kitérés + stílus; 3 profil (I–III); build-kód másolása | nagy ablak, 3 oszlop (vázlat lent). A húzás csak érvényes helyre sikerül (fegyverképesség a fegyverhelyre, mágia a szabad helyre). Harc közben a loadout zárva van | **M3** (3 iskola) |
| **Stílusok** (Örökmécses) | csak a felfedezett stílusok: név, auraelőnézet, szabály, ár pirossal, átalakított képességek (előtte → utána); „Felveszem” szertartás | közepes ablak a mécses mellé dokkolva, a szertartás animációja a világban játszódik (2–3 s, másodszorra átugorható). **A felfedezetlen stílusok száma nem látszik** (10/6.) | **M3** (1 stílus) |
| **Mesterség és crafting** (**közös munkaállomás-UI**: ugyanaz a jelenet a házi és a városi állomáson, D-044) | az állomás állapota (tétlen, dolgozik, kész, hideg); receptlista szűrővel és keresővel; anyagválasztás minőséggel; részegységhely; szerszámzat (0/5/10); a várható minőség sávja a küszöbökkel (Durva…Remek); választott jegy; mesterjel-előnézet; kísérletezés (3 hely, „meleg/hideg” mérő); megrendelések; mesterségpanel: szintek, **mesterfok 2/2 (karakter), mesterpecsét 3/3 (fiók)**, mesterág, mesterhírnév-fok | a munkaállomás-UI **oldalra dokkolt** közepes ablak (vázlat lent). A kamera eltolódik, hogy az állomás és a karakter a szabad félen látsszon, mert az állomás látványa a jutalom (SOCIAL 4.3–4.4; közös `CraftingService`, TECH 9.4.2) | **M4** |
| **Piac és standok** | piactábla: keresés, szűrők (kategória, sáv, minőség, jegy, ár), találati lista (ár/db, mennyiség, stand, város, távoli vásárlásnál +5%); fülek: Vásárlás · Vételi megbízás · Megrendeléstábla · Saját eladások; árgrafikon (7/30 nap); saját stand berendezése a padlóár-tippel; közvetlen csere két oszlopban, a végén összegzéssel; posta | nagy ablak; a stand a világban kicsi ablakot nyit | **M4** (árgrafikon: később) |
| **Térkép és minitérkép** (M) | világtérkép (Elmora, régiók, fokozatok), régiótérkép felfedezési köddel; mécsesek (**mécses-utazás rangkapu nélkül**, D-037), területkörök (J-B), saját jegyzettűk (20/régió), csapattagok, világfőnök-ablakok időzítővel, a fiók házának kapuja (egy jel fiókonként, D-044) | nagy ablak; a minitérkép 2.1 szerint; a minitérképen nincs ellenfél-pötty (felfedezés, olvasás a világban) | minitérkép **M2**, térkép **alfa** |
| **Küldetésnapló és Vándornapló** (J) | fülek: Küldetések (fő, régió, frakció, munka; szöveges útmutatás), Vándornapló (nyomok régiónként, kis vázlatképek, hallott hírek, ismert stílusok, receptek; régiónként %-os teljesség a hiányzók felsorolása nélkül), Kódex | közepes ablak párban (lista + részlet) | **alfa** |
| **Szerverkrónika** | évadfejezetek; kategóriák: Csapat, Esemény, Egyedül, NPC-társakkal, Felfedezés, Évad, Mesterek csarnoka, PvP (külön fejezet); szűrés (saját, céh, név); a bejegyzésből ugrás a Krónikacsarnok helyére; saját krónikalap | nagy ablak, könyv-stílusú keret; a Krónikacsarnokban a világból is megnyílik | **alfa** (egyszerű lista), díszítés később |
| **Párbeszéd** | NPC-portré 48×48, név, 3 sor szöveg (~95 karakter), írógép-effekt átugrással, max. 4 választás (1–4 vagy kattintás), kiemelt kulcsszó → Vándornapló | alsó doboz 608×84 (a mai M1-es helyén), a portré balra | **M3** (portré: alfa) |
| **Karakterkészítés** | kultúra (5 preset + emlékfoszlány), testalkat (2), bőr (8), arc (4) és szem (8), haj (10×10), kezdő ruha (5+1), hang, név (3–16 karakter, élő ellenőrzés); véletlen gomb | teljes képernyő: balra 3×-os előnézet 8 irány-gombbal és animációváltóval, mohaszéli háttérrel, jobbra fülek | **alfa** (M3-ban 1 preset) |
| **Beállítások** (Esc) | Grafika (skála, ablakmód, vsync, fps), Felület (szövegméret, HUD-elemek, sebzésszámok, mások effektjei), Hang (külön telegraph-csúszka), Irányítás (átkiosztás, presetek, kitérés iránya, gyorscast, tartás/váltás), Akadálymentesség (1.5), Közösség (szűrő, meghívók, párbaj-némítás), Nyelv, Értesítések (Unique e-mail opt-in, ITEMS 3.3.3) | közepes ablak bal oldali fülekkel; fiókszintű mentés (CHARACTER 7.2) | **M2** az alap, **M3** az átkiosztás, **alfa** a teljes |

**Felszerelés + táska** és **képességfák** (1 sor = 24 px):

```
 ┌ Felszerelés ──────────────── C ┐┌ Táska ──────────────────── I ┐   ┌ Képességek ─────────────────────────────────────── K ┐
 │[Fej ]   ┌────────┐   [Nyakl.]  ││Mind│Felsz│Anyag│Fogyó│Küld.  │   │ ◆Penge  6 ▮▮▮▯│1 ●Kardív ●Pengeroham│ Profil I·II·III│
 │[Test]   │ 2× pa- │   [Gyűrű ]  ││▢▢▢▢▢▢▢▢   8×6 slot, 26 px    │   │ ◇Tőr    1 ▯▯▯▯│2 ●Hárítás           │ [BM][␣]        │
 │[Kéz ]   │ per    │   [Gyűrű ]  ││▢▢▢▢▢▢▢▢                      │   │ ◆Íj     3 ▮▯▯▯│3 ●Forgószél         │ [JM][Q] [E]    │
 │[Láb ]   │ doll   │             ││▢▢▢▢▢▢▢▢                      │   │ ◆Tűz    2 ▮▮▯▯│4 ◐Roham: táv/kábít  │ [R ][F]  [✦]   │
 │[Fegyv]  └────────┘   [Kieg. ]  ││▢▢▢▢▢▢▢▢                      │   │ ◆Jég    0 ▯▯▯▯│5 ○Megtörő csapás    │ ⟨fegyver: kard⟩│
 │Erő 25 · Véd 50 (33%) · HP 140  ││▢▢▢▢▢▢▢▢                      │   │ ◆Fény   4 ▮▮▮▯│6 ◑ … 7 ✧passzív     │ [Build-kód ⧉]  │
 │Vándorrang 34 · sáv II          ││ 1 240 arany        [Rendez]  │   │ ◆Term.  0 ▯▯▯▯│10 ★„A Penge mestere”│ ⊘ harcban zárva│
 └────────────────────────────────┘└──────────────────────────────┘   └──────────────────────────────────────────────────────┘
```

**Munkaállomás oldalra dokkolva** (1 sor = 24 px):

```
 ┌ Kovácstűz · Fegyverkovács 7 ───┐
 │Keresés[____] ▾Sáv II ▾Tudom    │
 │▸ Vaskard (II)                  │        (szabad terület: a kovácstűz animációja,
 │  Anyag: Vasrúd ×3  [Finom ▾]   │        a karakter kalapál, szikra, fény;
 │  Részegység: [markolat · Liss] │        a kamera ide igazítja a karaktert)
 │  Szerszámzat: +5               │
 │  Minőség: Rendes▕▓▓▓▒▒░▏Finom  │
 │  Jegy: [Éles ▾]  Jel: ⚒ Halvard│
 │  [Készítés ×1]  Kísérlet│Megr. │
 └────────────────────────────────┘
```

## 4. Házszerkesztő UI (D-044; SOCIAL_HOUSING 2., 4–6.; TECH 9.1–9.4)

**Keret (D-044):** a ház **fiókszintű** (fiókonként 1, SOCIAL 2.5), külön instance (SOCIAL 2.1). A világban kapuk vezetnek hozzá:
a kamraajtó a fogadóban, a negyedkapu a keresővel, a homlokzat-hely és a címerfal (SOCIAL 2.2). Az interakció (G) egy kis ablakot
nyit: „Belépés” (a fiók bármely karakterével) vagy „Látogatás” (a jogosultság szerint, SOCIAL 2.4). A fokozat **mérete kötött**
(SOCIAL 3.1), ezért a szerkesztő nem bővít: a keret a fokozat alaprajza, a fokozatlépés pedig külön ablakban történik (ár, új
alaprajz-előnézet). A karakterválasztóban és a térképen nincs karakterenkénti ház.

A szerkesztő a saját fiók házában vagy jogosultsággal nyílik meg (B). Asztali gépre tervezzük, egérrel és billentyűzettel; a
mobilbarátság nem cél (bőven használunk lebegtetést és jobb gombot).

```
 ┌────────────────────────────────────────────────────────────────────────────────┐
 │[Elhelyez][Mozgat][Fal][Fest][Fény][Kert][Ház]│Réteg 1 2 3[4]5 6 7 8│#☀↶↷│Vázlat│
 ├───────────────────┬────────────────────────────────────────────────────────────┤
 │Keresés [szék____] │                                                            │
 │▾Bútor ▾Konyha     │      ┌─────────────── ház (cutaway) ───────────────┐       │
 │ □ Tárolóban (12)  │      │  ▓▓ kovácstűz (dolgozik)    ┌──┐            │       │
 │[▣][▣][▣][▣]       │      │                             │✓✓│ ← lenyomat │       │
 │[▣][▣][▣][▣]       │      │        ▒▒ asztal            └──┘   (zöld/✓) │       │
 │ forrás: craft·NPC │      │   foglalat ◇ ◇ ◇                            │       │
 │ ·felfedezés·bolt  │      └─────────────────────────────────────────────┘       │
 ├───────────────────┴────────────────────────────────────────────────────────────┤
 │Tölgyszék · 1×1 · cella 4,3 · eltolás +3,−2 · ↓ ·keret 61/120 │Sablonok│Látogató│
 └────────────────────────────────────────────────────────────────────────────────┘
```

| Funkció | Megoldás [J] |
|---|---|
| Eszköztár | módok: Elhelyez, Mozgat, Fal (belső falak húzása a cellahatárokon, ajtó, boltív, a kötött alaprajzon belül), Fest (anyag + palettaszín, D-016), **Fény** (fényforrások sugara és színe), Kert, Ház (név, címer, homlokzat); napszak-előnézet (reggel, délután, este, éjjel); vázlat mentése vagy elvetése |
| Rétegek | rétegezett dekoráció (D-044), javaslat: 8 réteg (SOCIAL 5.2: padló, fal, padlódísz, bútor, felület, fali, mennyezeti, kültéri); kapcsolók: „csak az aktív réteg szerkeszthető”, a többi elhalványul (2×2 dither). Szám-billentyűk: 1–8 |
| Interaktív bútorok | az elhelyezett szék, ágy, ajtó, kandalló, tároló és munkaállomás interakcióját (pl. ajtójog) az info-sor „Beállítások” gombja nyitja |
| Munkaállomások | mind a 8 mesterség alapállomása megvan (SOCIAL 4.1, 4.3); az állapot (tétlen, dolgozik, kész, hideg; TECH 9.4.1) a katalógusban és az alaprajzon is ikonnal látszik. A **fejlett műhely** a fiók mesterfokaiból épül, legfeljebb 3 (SOCIAL 4.4, TECH 9.4.3), és külön „Műhely” fület kap. Ugyanaz a munkaállomás-UI nyílik, mint a városban (3.) |
| Unique-kiállítás | (D-045 szerint frissítve, 2026-11-30) a Unique **szellemváltozatként** állítható ki (D-045; SOCIAL 6., TECH 9.2.6): a „kiállító” bútorkategória foglalatába kerül, áttetsző effekttel; a valódi tárgy a hordozónál marad, ezért a kiállítás nem veszi el a felszerelésből. A pontos UI-elemek javaslatok |
| Rács és finom eltolás | a lenyomat a 32 px-es cellához tapad (zöld ✓ vagy piros × sraffozás); a sprite a nyilakkal 1 px-enként, Shift+nyíllal 4 px-enként tolható ±16 px-ig (a tartomány adat, SOCIAL 5.1, TECH 9.3.5); a G-vel ki-be kapcsolható a rács |
| Forgatás | R: 4 irány (irányos bútor) · T: tükrözés (szimmetrikus bútor) · szabad szög nincs (D-009) |
| Foglalatok | felületi vagy fali tárgy tartásakor a szabad foglalatok ◇ jellel kigyulladnak |
| Katalógus és keresés | kategória, szobatéma, forrás (craft, NPC, felfedezés, bolt), „van a tárolóban” szűrő, színszűrő; a bélyegkép az 1×-es sprite, szkript vágja a 32×32-es cellába (0 gen) |
| Sablonok | 5 mentett elrendezés; **szoba- és ház-sablon** (SOCIAL 5.6). Megosztás rövid kóddal (pl. `HZ-4K7P-9QDM`) vagy szövegkóddal (TECH 9.3.4). Import után a vázlatba kerül, és egy jelentés-ablak mutatja: a **bevásárlólistát** a hiányzó darabokkal és egy „Keresés a piacon” gombbal, valamint a keretbe nem fért, kimaradt elemeket |
| Visszavonás | Ctrl+Z / Ctrl+Y, 50 lépés (TECH 9.3.3); ha a szerver elutasít egy inverz lépést, az info-sor megmondja, miért állt meg a verem. A vázlat szerveroldalon él, a mentés egy tranzakció; ütközéskor a hibás elemek kijelölve maradnak (TECH 9.3.2). „Visszaállítás”: az utolsó 5 mentés listája |
| Látogatói mód | egy kapcsoló elrejti a szerkesztőt, és a ház idegen szemmel látszik a beállított jogosultságokkal (belső tér, műhely, kert) |
| Kamera | WASD vagy a szélre húzott egér görget; nagyítás nincs (csak egész skála lehetne, és az a teljes képet érintené); a felső sarokban 4 px/cella sematikus alaprajz |
| Hibák | „a lenyomat ütközik”, „a keret megtelt”, „ehhez az ajtóhoz jogosultság kell”, „a bejárat nem érhető el” (TECH 9.3.5/7): a sorban, ikonnal, nem felugró ablakban |

**A SOCIAL_HOUSING 3. változatából adódó új UI-igények [J]:**

| Igény | UI-javaslat [J] |
|---|---|
| Kapu és homlokzat-hely a külvilágban (SOCIAL 2.2, TECH 9.1.5) | a homlokzat-helyen a név (`ui_regular`, körvonalas) és a 16×16-os címer az ajtó fölött; Alt-ra vagy lebegtetésre egy kis kártya: ház neve, képviselő karakter, fokozat, „Nyitott”/„Barátoknak” jel. A **negyedkapu** kicsi ablaka keresővel (név, képviselő karakter, céh, barát) és a „Nyitott kapuk” listájával. A **címerfal**: rácsos lista címerrel, lámpásszámmal (Házak tablója) |
| Képviselő karakter és kijelölt karakterek (SOCIAL 2.5, 6.) | a szerkesztő „Ház” fülén: név, címerszerkesztő (mező, címerkép, 2 palettaszín), **képviselő karakter** legördülő listája (vagy „nincs”), és a fiók karaktereinek listája jelölőnégyzettel: „Megjelenhet a házban”. Az alapérték csak a képviselő. A nem kijelölt karakterek falai a szerkesztőben áthúzott szem ikonnal, „csak neked látszik” felirattal jelennek meg. A látogatói mód ezt pontosan így mutatja |
| A Vándorkamra 8 kompakt állomása (SOCIAL 4.3) | a Vándorkamra katalógusa egy „Mesterségek” fülön mind a 8 kompakt állomást mutatja (1×1 / 2×1). Ha egy állomás nincs lerakva, a fül figyelmeztet („Az Alkimista állomása a bútorraktárban van”), mert a garancia: mind a 8 elérhető. A nagyobb fokozatban kompakt ↔ teljes méretű változat cseréje egy kattintással |
| A fejlett műhely 3 variánsa (SOCIAL 4.4) | a „Műhely” fülön mesterségenként (legfeljebb 3): a **műhelygazda** választása a mesterfokú karakterek közül, a 3 regionális variáns (gerendás, vakolt, kovácsoltvas) előnézettel, a kiegészítők foglalatai és a szint (Mester → Ágcsúcs → Hírnév). Szunnyadó műhely (a pecsét áthelyezése után): szürke kártya „Újraépítés” gombbal. Gazdasági számot (minőség, sebesség) a fül **nem** mutat, mert nincs ilyen különbség |
| Vendégmester-jogosultság (céhház, SOCIAL 7.) | a céhház külön rendszer, ezért nem a házszerkesztőben, hanem a Közösség ablak **Céh** fülén (5.2): „Vendégjogok” alfül (látogató, vendégmester, szövetséges), időkorlátos meghívó és napló. A saját házban a vendég csak a 4 jogosultsági szintet kapja (zárt, barátok, céh, nyitott; belső tér, műhely, kert külön; SOCIAL 2.4) |

## 5. Közösségi UI

### 5.1 Chat

| Elem | Javaslat |
|---|---|
| Csatornák | fülek: Általános (közeli, zóna, csapat, raid, céh, suttogás egyben, színkóddal) · Céh · Kereskedés · Csapatkereső · Vándortűz · Rendszer; olvasatlan-számláló; kis szervernél az „Elmora” összevont csatorna (SOCIAL 8.4) |
| Elrendezés | Enter nyitja: 256×120 (8, 196) fülekkel és beviteli sorral; összecsukva 3 sor, háttér nélkül. A Kereskedés lassított módja (1/30 s) visszaszámlálóval látszik a beviteli sorban |
| Hivatkozás | Shift+kattintás egy tárgyon, képességen vagy krónika-bejegyzésen → `[Vaskard]` link tooltippel |
| Moderáció | jobb gomb a néven: suttogás, meghívás, némítás, letiltás, **bejelentés** (az előzmények automatikusan csatolódnak); választható trágárságszűrő; új fióknál a link és a Kereskedés csatorna 24 óra után nyílik meg, erről magyarázó sor szól; a lassított mód és a rate limit (1 üzenet/s) üzenete kulcsból jön |
| Betűkészlet | a beviteli mező csak a font glifáit fogadja el (7.3); az ismeretlen karakter helyén „?” jelenik meg |

### 5.2 Csapat, céh, barátok, levelezés (O = Közösség ablak, fülekkel)

| Fül | Tartalom | Prioritás |
|---|---|---|
| Csapat | meghívás név alapján vagy a jobb gombos menüből, készenléti ellenőrzés, szerep- és „tanulós” címke, NPC-társak (bérlet ideje, parancs); **csapatkereső**: hirdetés (tevékenység, fokozat, keresett szerepek), lista szűrőkkel | **M2** (csapat), **alfa** (kereső) |
| Céh | Áttekintés (napi üzenet, céhház – **külön rendszer**, D-044 –, kaláka-projektek haladása), Tagok (rang, online, mesterségek), Rangok és jogok (a SOCIAL 7. táblázata kapcsolókkal), Céhbank (rekeszek, napló), Vendégjogok (látogató, vendégmester, szövetséges; SOCIAL 7.), Naptár, Krónika, Szövetség | **alfa** |
| Barátok | fiókszintű lista; a karakter csak akkor látszik, ha a barát engedi; jegyzet; üzenet, meghívás, **házlátogatás**; letiltottak listája | **M2** |
| Levelezés | beérkezett üzenetek (rendszerlevél külön ikonnal: Unique-figyelmeztetés, megrendelés kézbesítése), küldés 1–5 tárggyal és díjjal, lejárati idő | **M4** |

## 6. Bemenet

### 6.1 A Q-006 frissítése az egeres célzáshoz

A mostani kiosztás (`ARCHITECTURE.md` 7.: 4 irány, J/bal egér, K/Shift, E) a 4 irányú, egér nélküli M1-re készült. Egeres célzásnál
a bal kéz a WASD-n van, a jobb kéz az egéren, ezért a 8 aktív gombnak a bal kéz körül kell lennie.

| | **KB-A: egér + QERF** (javasolt) | KB-B: számbillentyűk |
|---|---|---|
| Alaptámadás | bal egérgomb | bal egérgomb |
| Fegyver 1 / 2 | **jobb egérgomb** / Q | 1 / 2 |
| Kiegészítő | E | 3 |
| Szabad 1 / 2 | R / F | 4 / 5 |
| Kitérés | **Space** (Shift is) | Space (Shift is) |
| Interakció | **G** (az E képességgé válik) | E (marad) |
| Előny | minden harci gomb mozgás közben is elérhető; a leggyakoribb fegyverképesség az egéren van | kisebb változás az M1-hez képest |
| Hátrány | az interakció átkerül (új szokás) | az 5-ös gomb messze van, mozgás közben nehéz elérni |

Elv: az időkritikus akciók kapják a legközelebbi gombokat, a nem időkritikusak (interakció, menük) mehetnek messzebbre.

### 6.2 Alapkiosztás (KB-A)

| Csoport | Gombok |
|---|---|
| Mozgás | WASD (8 irány a kombinációkból); a nyilak csak a billentyűzetes presetben mozgatnak |
| Harc | 6.1 · fogyók: 1, 2 · társparancs: T (támadj → tartsd → gyere) · földi jelölő: középső egérgomb |
| Kitérés iránya [J] | a mozgás irányába; álló helyzetben a kurzor felé (beállítható: a kurzortól el) |
| Ablakok | I táska · C felszerelés · K képességek · J napló · M térkép · O közösség · Enter chat · Esc menü/bezárás |
| Loadout | Ctrl+1/2/3 = I–III. profil (csak harcon kívül) |
| Egyéb | Alt (lenyomva): tárgynevek és névtáblák · F12 képernyőkép · Shift+kattintás: link a chatbe |

### 6.3 Átállíthatóság

- Minden akció átállítható (elsődleges és másodlagos gomb). A billentyűk **fizikai kódokkal** vannak kiosztva (QWERTZ-en is ugyanott
  vannak), de a UI a felhasználó kiosztásának betűjét mutatja (`key_label`).
- Ütközésnél figyelmeztetés és csere jelenik meg. Egy gomb nem lehet két játékakcióé (a meglévő `test_input_and_layers.gd` elve).
- **Presetek:** KB-A · KB-B · balkezes (IJKL mozgás, egér bal kézben) · **csak billentyűzet** (nyilak mozgatnak, J alaptámadás, K
  kitérés, U/I/O/P/L az 5 hely; a célzás a nézési irányba megy, COMBAT 2.3). Fiókszintű mentés.
- **Mozgássérült-barát opciók:** tartás helyett váltás (1.5), gyorscast vagy előnézet képességenként.

### 6.4 Kontroller

| Kérdés | Javaslat |
|---|---|
| Kell-e induláskor? | **Harcra nem.** Az asztali, egeres célzás az elsődleges (D-034), és a PvP-olvashatóság is egérre van hangolva. A **menük fókusz-navigációja** viszont induláskor is készüljön el: így a billentyűzetes akadálymentesség is működik, és később olcsó lesz a kontroller. |
| Célzás | két karos irányítás: bal kar mozgat, **jobb kar céloz**; a kurzor helyett csak az irányjelző nyíl látszik (2.4), hosszabban, 32 px-re; ha a jobb kar nyugalomban van, a célzás a mozgás irányába mutat |
| Célzássegítés | PvE-ben ±10° a legközelebbi ellenfél felé, **PvP-ben kikapcsolva** (COMBAT 2.3) |
| Kiosztás (vázlat) | RT alaptámadás · LT kitérés · X/Y/B fegyver 1, fegyver 2, kiegészítő · LB/RB szabad 1/2 · A interakció · D-pad: fogyók, társ, jelölő · Start menü · Select térkép |
| Mikor | az indulás után, Steam Deck-céllal (1280×800 → 2×, 40 px-es sáv) |

## 7. UI-art gyártása

### 7.1 Ablakkeretek (9-slice)

| Elem | Méret, 9-slice | Készül |
|---|---|---|
| Ablak (3 méret), fejléc-ornamens | sarok 8 px, betét 8/8/14/8 (a fejlécsor 14 px) | `create_ui_asset` (ornamens) + szkript (keret) |
| Belső panel, tooltip, párbeszéd, chat | sarok 4–6 px | szkript |
| Gomb (4 állapot), fül (2), mező, csúszka, jelölő, görgető | sarok 3 px | szkript, a díszes gombok állapotai `create_ui_states`-szel |
| Slot (üres, kijelölt, 4 ritkasági keret + Unique), hotbar-slot | 28×28, 26×26, 20×20 | szkript: a ritkaság színe **és** a keret formája (Jeles: sima, Nevezetes: sarokdísz, Unique: egyedi keret) |
| Bosskeret, minitérkép-gyűrű, régióbanner, krónikakönyv | egyedi | `create_ui_asset` |

Stílus (ART_AUDIO 6.): a háttér tintakék (`1c1826` / `2e2a3d`), a keret bronz (`3d2614` → `7a4f1c` → `b88a2e`), a kiemelés lámpásarany
(`e6c25a` / `fff0a8`), a fény balról felülről jön. A keretgenerátor (`tools/art/build_ui.py` [J]) az `envlib` palettáját és sel-out
logikáját használja, így determinisztikus, és a validátor ellenőrzi.

### 7.2 Ikonok – darabszám-becslés

| Csoport | Darab | Méret | Forrás |
|---|---|---|---|
| Képességek (7 iskola × 6–7, 7 alaptámadás, kitérés, ágváltozat-jel) | ≈ 60 | 24×24 | `create_image_pixen` (1 gen), az Erő színével |
| Stílusok | 7–10 | 24×24 | pixen + kézi |
| Tárgyak: fegyver és kiegészítő 45, páncél ≈ 70, alapanyag ≈ 90, fogyó ≈ 50, küldetés és lore ≈ 40, ereklye ≈ 15 | ≈ 310, ebből ≈ 220 egyedi forma | 24×24 | pixen; a minőségi, sáv- és festékváltozat palettacsere (0 gen) |
| Státusz, buff, elit-módosító, fonatjegy | ≈ 60 | 8×8 | **kézzel vagy szkripttel**: a 8×8 a PixelLab legkisebb méreténél (16) is kisebb |
| Térkép- és UI-jelek (mécses, tű, billentyű- és egérglifák, kontrollergombok, mesterjel 24 választható, iskolajel 7, Erő-jel 4, frakció 9) | ≈ 130 | 7×7 – 16×16 | szkript + pixen |
| **Összesen** | **≈ 580** | | (ART_AUDIO 8.3: ~600) |

### 7.3 Pixelfont

| | **Saját, szkriptből** (javasolt) | Kész OFL/CC0 pixelfont | PixelLab `create_font` |
|---|---|---|---|
| Magyar ékezet | teljes (á é í ó ö ő ú ü ű és nagybetűs párjaik) | jelöltenként ellenőrizendő, mert az ő és az ű gyakran hiányzik [E] | **nincs**: 80 ASCII glifa, ékezet és szóköz nélkül |
| Stílus | a mi rácsunkhoz rajzolva (7/10 px nagybetű) | kompromisszum | – |
| Licenc | nincs teendő | OFL: credits és a módosított változat átnevezése; CC0: nincs feltétel → CD (licencdöntés) | ÁSZF |
| Munka | ≈ 20 óra | ≈ 4 óra + ékezetpótlás | – |

**Javaslat:** saját font. A `tools/art/build_font.py` [J] kb. 70 alapglifát és 15 mellékjelet rajzol, a többit **összerakja** (alapbetű
+ mellékjel), így a Latin-1 és a Latin Extended-A (≈ 320 glifa) is olcsón elkészül, ha később bővül a nyelvek száma. A kimenet BMFont
(`.fnt` + `.png`), a Godot ezt bitmap `FontFile`-ként tölti be, csak natív méretben. Három méret: `ui_regular`, `ui_large`,
`ui_numeric`; a mai 3×5-ös `HudPixelFont` marad `ui_tiny`-ként. Ha mégis kész fontot választunk, jelöltek [E]: *Pixel Operator*
(CC0), *monogram* (CC0), *Silver* (CC BY 4.0): a lefedettséget és a licencet a letöltéskor ellenőrizni kell.

### 7.4 PixelLab `create_ui_asset` – munkamenet

1. **Stílusfeltárás:** 3 irány × 256×256 (10 gen/db), `palette` = a `studio_base` 71 színe (az eszköz így csak palettaszínt rajzol),
   és `style_image` = a stílushorgony (ART_AUDIO 2.). A CD választ.
2. **Díszes elemek** (ornamens, bosskeret, minitérkép-gyűrű, banner, könyv): `elements`/`pieces` sablonnal, `nine_slice` betéttel;
   `update_ui_asset(split=True)` után a darabok külön elemként jönnek. **A legkisebb vászon 192 px**, ezért a kicsi kereteket nem
   ezzel készítjük, hanem szkripttel.
3. **Állapotok:** `create_ui_states` (hover, pressed, disabled, selected) egy hívásban az összes elemre, hogy összeillő legyen.
4. **Import:** a G3–G5 lánc (ART_AUDIO 1.1): palettavetítés, bináris alfa, 9-slice betétek a `ui_skin.json`-ba, review-lap
   640×360-as mockon 1×, 2× és 3× nagyításban.
5. **Ikonok:** `create_image_pixen` 24×24-en (1 gen, ehhez kell a négyzetes vászon), `no_background=true`. **Megjegyzés az ART_AUDIO
   6.-hoz:** a `create_1_direction_object` darabonként 10–15 gen, ezért ikonokhoz nem gazdaságos.

### 7.5 Generálásköltség-becslés

| Tétel | Darab × gen × iteráció | Gen |
|---|---|---|
| Stílusfeltárás | 3 × 10 × 2 | 60 |
| Díszes elemek | 10 × 10 × 2 | 200 |
| Állapotok | ≈ 6 hívás × ≈ 10 [E] | 60 |
| Képesség- és stílusikon | 70 × 1 × 3 | 210 |
| Tárgyikon (egyedi forma) | 220 × 1 × 3 | 660 |
| Térkép- és UI-jel (pixen-rész) | 60 × 1 × 2 | 120 |
| Keretek, státuszikon, font, glifa | szkript | 0 |
| **Összesen** | | **≈ 1 310 gen** (≈ 0,26 Artisan-hónap; ART_AUDIO 8.3: 1 400) |

**Kézi munka:** ikontakarítás ≈ 30 óra (290 × 6 perc), státuszikonok ≈ 5 óra, keretek ≈ 35 óra, font ≈ 20 óra, glifák és kurzorok
≈ 8 óra, review ≈ 7 óra → **≈ 105 óra**.

## 8. Technikai megjegyzések a Lead Programmernek

| Téma | Javaslat [J] |
|---|---|
| Control-fa | `CanvasLayer`-ek: HUD (10), világhoz kötött UI (fej feletti sávok és sebzésszámok, a kamerát követve), ablakok (20), modális ablak és tooltip (30), húzás és kurzor (40), debug (50). Egy `UiManager` kezeli a nyitott ablakokat, az Esc-et, a fókuszt és az ablakméret-szabályt (3.) |
| Bemenet | a játékmenet `_unhandled_input`-ból olvas, így a GUI kapja meg először az eseményt; az `InputFrame`-építő kihagyja a billentyűket, ha egy `LineEdit` fókuszban van; a kurzor alatti `MOUSE_FILTER_STOP` vezérlő elnyeli a támadást |
| Téma | az AD a 9-slice PNG-ket és a `ui_skin.json`-t (betétek, színek, font-id-k) adja a `game/assets/ui/` alá. Az LP ebből szkripttel determinisztikus `Theme`-et épít (`StyleBoxTexture`, bitmap font). `StyleBoxFlat` antialiasinggal nem használható (a mai `PixelUi.panel_style` csere-jelölt) |
| Skálázás | a mostani `viewport` + `integer` marad (U1). A `gui/common/snap_controls_to_pixels` maradjon bekapcsolva; a konténerek páros magasságot kapjanak, mert a középre igazítás páratlan magasságnál fél pixelt csúszik. A kurzorképet a skála változásakor (`size_changed`) kell cserélni. U3 csak `SubViewport` + külön UI-skála mellett működne → CD-döntés |
| Lokalizáció | `TranslationServer` + `game/locale/hu.po`, `en.po` (a PO tud többes számot és kontextust). Az adatfájlok `name_key`/`desc_key` mezőt kapnak. CI-ellenőrzés [J, `tools/ci/check_locale.py`]: hiányzó és fölösleges kulcsok, **glifa-lefedettség** (minden `.po`-karakter benne van a fontban), **pixelkeret** (`ui_text_budgets.json`: kulcsonként max. px a font metrikájával mérve), helyőrző-egyezés a nyelvek között |
| Mana/Fókusz | a HUD a `resource_rules.json` `mode`, `display_key`, `color` mezőiből rajzol; nincs külön kódág nyelvenként vagy módonként |
| Tiszta logika | nézetmodellek (`CooldownSweep` szögtérkép, `TextBudget`, `InventoryModel`, `LoadoutRules` érvényesség) jelenet nélkül tesztelhetők, mint a mai `*_model.gd` osztályok |
| E2E-bot | minden interaktív vezérlőnek stabil neve és `ui_id` metaadata van; a QA `UiDriver`-e a vezérlő közepére **valódi** egéreseményt küld (nem metódust hív), és `window_opened(id)` jelzésre vár. A Control-elrendezés headless módban is kiszámolódik, így a teszt ellenőrizheti, hogy minden vezérlő egész pixelen van, a 640×360-on belül, és nem lóg a harci zónába. Pszeudonyelvi futás: nincs levágott címke |
| Képernyőkép | a meglévő `screenshot_check.py` 1×, 2× és 3× nagyításban fut a HUD-vázlatok jeleneteire (felfedezés, dungeon, raid-mock, aréna-mock) |
| Teljesítmény | a chat legfeljebb 200 sort őriz, sorokat újrahasznosít; a sebzésszámok készletből jönnek (a mai plafon: 24) |

## 9. Ütközések és jelzések (nem írtam felül semmit)

| # | Mi | Hol | Teendő |
|---|---|---|---|
| 1 | A Q-006 kiosztása 4 irányra és egér nélküli játékra készült (J/K, E, „nincs átló”) | `ARCHITECTURE.md` 7., GDD Q-006 | a CD döntése után LP: Input Map, teszt, E2E-bot (interakció: E → G) |
| 2 | A Vándorrang 5 nyitja a mécses-utazást, de a D-037 szerint a rang semmit nem zár el | `CHARACTER.md` 2.2 | WD: rangkapu nélküli mécses-utazás |
| 3 | A boss HP-sávja az M1-ben alul középen van; ez ütközne a képességsávval | `hud.gd` | LP: felülre helyezés az M3-ban |
| 4 | A kimenő sebzésszám arany, a telegraph színe szintén sárga-arany (`fff0a8`) | `hud.gd`, `CombatFx` | LP: fehér szám, a krit arany (2.6) |
| 5 | A HUD-font az ékezetet alapbetűre cseréli, a párbeszéd a Godot tartalékfontját használja | `hud_pixel_font.gd`, `pixel_ui.gd` | a saját font után cserélni (M3) |
| 6 | Az ART_AUDIO 6. ikonokra a `create_1_direction_object`-et javasolja (10–15 gen/db) | `ART_AUDIO.md` 6. | AD: pixen 24×24, 1 gen (7.4) |
| 7 | ~~A COMBAT 3.5 régi dungeon-fokozat neve~~ | `COMBAT_PVP.md` | **Megoldva:** D-041, „Mélyülő 1–10” (2026-11-30) |
| 8 | ~~Melyik karakter mesterfoka határozza meg a fejlett műhelyt?~~ | D-044, ITEMS 4.3 | **Megoldva:** a fiók összes mesterfoka, legfeljebb 3 (D-044, SOCIAL_HOUSING 4.4, TECH 9.4.3); a „Műhely” fül a 4. szerint |
| 9 | ~~A 4. szakasz a SOCIAL_HOUSING régi, közös utcás szövegére épült~~ | `SOCIAL_HOUSING.md` 3. változat | **Megoldva:** a hivatkozások a 3. változatra és a TECH 9. szakaszra mutatnak (2026-11-30) |

## 10. Döntésre vár (CD)

| # | Kérdés | Javaslat |
|---|---|---|
| 1 | Billentyűkiosztás (a Q-006 frissítése): KB-A (egér + Q/E/R/F, interakció G) vagy KB-B (1–5, E marad) | **KB-A**, Space kitéréssel, minden átállítható, csak billentyűzetes presettel |
| 2 | UI-skála: U1 (UI = játékpixel) + U2 (nagy szöveg betűváltással), vagy U3 (külön, sűrűbb UI-réteg) | **U1 + U2 induláskor**; U3 csak később, külön döntéssel |
| 3 | Egész számú nagyítás (2×/3×) a menükben (karakterkészítés, paper doll) mint „mixel”-kivétel | **igen**, de csak harcon kívüli menükben, a játéktérben soha |
| 4 | Pixelfont: saját (szkriptből) vagy kész OFL/CC0 font | **saját**, 3 méret, teljes magyar ékezetkészlettel |
| 5 | Kontroller induláskor | **a menük fókusz-navigációja igen, a harc nem**; kontrolleres harc az indulás után (jobb kar = célzás, PvP-ben célzássegítés nélkül) |
| 6 | Mutassa-e a stílusablak a felfedezetlen stílusok számát („3/10”) | **nem**: csak a felfedezettek látszanak, a titok titok marad |
| 7 | Képernyőn kívüli fenyegetésjelző (max. 2 nyíl a kép szélén) | **igen**: a 20×11 tile-os látótér miatt kell, és a 2 támadós szabály tisztán tartja |
| 8 | HUD-alapértékek: sebzésszámok (csak saját és bejövő), mások effektjei 6 fő felett csökkentve, teljes HP-nál elrejthető játékoskeret | **igen**, mind átállítható |

## 11. Átadások (a CD döntése után)

- **Lead Programmer:** Input Map (KB-A, presetek, átkiosztás), `UiManager` és rétegek, `resource_rules` → HUD, kurzorcsere skálánként,
  lokalizációs infrastruktúra és `check_locale.py`, nézetmodellek, a boss-sáv áthelyezése, képernyőn kívüli jelző.
- **QA Engineer:** `UiDriver` az E2E-bothoz, elrendezés-lint (egész pixel, harci zóna), pszeudonyelvi és 1×/2×/3×-os képernyőkép-tesztek.
- **World Designer:** a szövegek kulcsosítása (NPC, küldetés, tárgy), a kulcsonkénti pixelkeretek, a CHARACTER 2.2 rangkapujának törlése.
- **Art Director (saját):** `build_font.py`, `build_ui.py`, ikon-asset-kártyák, kurzorkészlet, a 2.8 vázlatainak 640×360-as mockja a
  CD-nek (review-lap).
