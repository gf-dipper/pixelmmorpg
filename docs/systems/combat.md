# Rendszer: harc, ellenség-AI, boss

> **Tulajdonos:** Technical Writer (leírás). A rendszer gazdája a Lead Programmer, a lényadatoké a World Designer. **Állapot:** M1, 2026-11-29.
> Tervezési alap: GDD D-013, D-014, 5.1. Technikai részletek: `docs/ARCHITECTURE.md` 9.5. Lények leírása: `docs/WORLD.md` 4.

## A játékos

| Elem | Hogyan működik | Jelenlegi érték |
|---|---|---|
| **Támadás** | A nézési irányba (vagy a támadáskor lenyomott irányba) üt. Rövid felkészülés után egy külön hitbox egy pillanatig aktív a karakter előtt; ez a kardív effekt helye. Támadás alatt a karakter nem mozog. Nyomva tartva cooldownonként ismétel. | 10 sebzés · 0,1 s felkészülés · 0,12 s aktív · 0,35 s cooldown (két támadás kezdete között) · hitbox 28×20 px, 20 px-re előre · 6 px hátralökés |
| **Kitérés** | Gyors elmozdulás a mozgás irányába; a teljes idő alatt sérthetetlen (i-frame). | 0,25 s · 160 px/s (≈ 40 px) · 0,8 s cooldown |
| **Sérülés** | Fehér villanás, rövid megtorpanás és hátralökés, utána villogó sérthetetlenség; sebzésszám a feje fölött. | 0,4 s sérthetetlenség · 4 px hátralökés · 0,15 s megtorpanás |
| **HP és halál** | 100 HP. Halálkor 1,5 s (pontosan 90 tick) múlva Lámpásvölgyben éled, a `P` ponton, teljes HP-val. Nincs tárgy- vagy XP-veszteség (D-014). | – |

**Gyógyulás az M1-ben nincs:** a HP a helyszínek között megmarad, csak a halál tölti vissza (nyitott kérdés: GDD Q-011).

## Ellenségek

Közös viselkedés: **járőrözés** a spawn körül → **üldözés**, ha a játékos az észlelési távon belül van → **telegraph** (a támadás
előtt jól látható jelzés; ekkor rögzül az irány) → **támadás** → **visszaállás** → újra üldözés. Ha a játékos túl messzire viszi
(leash), visszamegy a spawnjához. A lények minden helyszín-újratöltéskor újraéledenek.

| Lény | HP | Támadás | Ellenjáték |
|---|---|---|---|
| **Spórás** (alap) | 30 | Öklelés: 8 sebzés, 0,5 s telegraph (lekuporodik, a kalapja felvillan) | Oldalra lépés vagy kitérés; 3 találattal meghal |
| **Kriptaspórás** (elit) | 70 | Öklelés: 12 sebzés, 0,45 s telegraph. **Roham:** 15 sebzés, 0,8 s telegraph (porcsík mutatja az irányt), egyenesen 128 px, utána 1,0 s kábulás | A roham elől oldalra lépni; a kábulás az ütési ablak |

## Boss: Spóraanya

Az arénába lépve (vagy egy találattól) ébred fel, és nem hagyja el az arénát. Mindig a játékos felé fordul. Ha a játékos 96 px-en belül
van, **Kalapcsapás**, különben **Spóra-sortűz**. Két támadás között 2,0 s szünet.

| Minta | Sebzés | Telegraph | Ellenjáték |
|---|---|---|---|
| **Kalapcsapás** | 25 | 1,0 s: felemelkedik, a talajon egy gyűrű kifelé töltődik (a gyűrű pontosan a 64 px-es hitbox) | Kisétálni a gyűrűből, vagy kitérni a becsapódáskor. Utána 1,2 s visszaállás: ez a fő ütési ablak |
| **Spóra-sortűz** | 12 / gömb | 0,7 s: a kalap felfúvódik, 3 gömb nő a peremén | 3 lassú gömb 30°-os legyezőben a játékos kilövéskori helyzetére: oldalra lépni a gömbök közé vagy a legyezőn kívülre, kitérni, vagy az oszlopok mögé állni |

A boss halálakor aktiválódik a győzelmi portál (lásd [`world.md`](world.md)). Ha a játékos meghal, a boss teljes HP-val, alvó állapotban vár.

## HUD

Játékos HP-sáv bal felül; boss HP-sáv a névvel alul középen (csak boss-harcban); emelkedő sebzésszámok. Minden egész pixelen, élsimítás nélkül.

## Hangolás

| Mit | Fájl | Mezők |
|---|---|---|
| Játékos | `game/data/player.json` (Lead Programmer) | `max_hp`, `attack.{damage, windup, active_time, recovery, cooldown, hitbox_size, hitbox_offset, knockback}`, `dodge.{duration, speed, cooldown}`, `hurt.{invulnerable_time, knockback, stagger_time, flash_time}` |
| Lények és boss | `game/data/world/creatures.json` (World Designer) | `hp`, `damage`, `move_speed`, `patrol_radius`, `aggro_range`, `leash_range`, `attack_range`, `attack_cooldown`, `telegraph_time`, `hurtbox`, `attacks[]` (`pattern`, `damage`, `windup`, `active_time`, `recovery`, `hitbox`, `use_when_distance`, roham- és lövedékmezők, opcionális `knockback`) |

A mezők pontos jelentése: `ARCHITECTURE.md` 9.5 „Adatmezők”. A lények értékei `"balance_status": "proposal"` állapotúak.

## Balansz (M1-mérés)

A mérést és a célértékeket lásd: `docs/qa/reports/2026-11-29-m1-e2e.md` 5–6. és `docs/qa/M1_TEST_PLAN.md` 5. Röviden: a TTK a célon belül
van (spórás 3, kriptaspórás 7 találat), de a **boss-harc túl rövid** (~22,7 s optimális, ~37,9 s átlagos; cél 60–120 s), és a
**spórás túl kíméletes** (13 találatot bír ki a játékos; cél 6–10). A hangolás CD-döntésre vár (GDD Q-010).
