# Tipărește mai multe poze pe o pagină în Windows: fără bloat, fără margini, cu previzualizare

![Două mâini care țin o fotografie tipărită, lângă titlul Print Photos](images/banner.png)

[English](README.md) · [中文](README.zh-CN.md) · [हिन्दी](README.hi.md) · [Español](README.es.md) · [العربية](README.ar.md) · [Français](README.fr.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · **Română**

**Fără bloat. Se deschide într-o secundă. Tragi pozele, te uiți la foaie, tipărești.**

Photo Print e o unealtă mică pentru Windows care pune mai multe poze pe o foaie și le tipărește la imprimanta pe care o ai deja: câte 2 sau 4 pe foaie, ori la mărimi reale, de exemplu 10 × 15 cm, cu linii de tăiere. Vezi foaia înainte să o tipărești. Nu are stickere, șabloane sau conturi și nu trebuie instalat nimic. Pozele rămân pe PC-ul tău și nu sunt modificate. Toată descărcarea are 0,6 MB.

<p align="center">
<a href="../../archive/refs/heads/main.zip"><img src="https://img.shields.io/badge/Download_for_Windows_%28ZIP%29-A8327D?style=for-the-badge&logo=windows&logoColor=white" alt="Download for Windows (ZIP)" height="46"></a>
&nbsp;
<a href="https://buy.stripe.com/5kQ8wQ01hbys7MVbGQ5wI01"><img src="https://img.shields.io/badge/Leave_a_tip-635BFF?style=for-the-badge&logo=stripe&logoColor=white" alt="Lasă un bacșiș" height="46"></a>
</p>

**De ce asta**

- **Mărimi reale**: două poze 10 × 15 cm pe o foaie A4, cu linii care arată pe unde tai
- **Copii pe fiecare poză**: de exemplu, 3 din prima și 1 din a doua, la o singură tipărire
- **Gratuit, și pentru ședințele tale plătite**: fără instalare și fără cont

> [!NOTE]
> **Versiune timpurie (0.1), testele nu sunt terminate.** În principiu ar trebui să meargă, dar mărimile reale nu au fost încă măsurate pe hârtie. Tipărește întâi o singură foaie și verifică marginile, culorile și mărimea, abia apoi restul.

![Fereastra: pozele în stânga, o foaie cu două poze de 10 × 15 cm și linii de tăiere la mijloc, setările în dreapta](images/window.png)

## Ce s-a testat

| Configurație | Rezultat |
|---|---|
| Epson L8050 prin Wi-Fi, Windows 11 | Tipărit de autor pe hârtie A4 lucioasă, fără margini. Pe hârtia aceea, culorile neatinse ieșeau prea roșii, iar intensitatea de 85% a arătat bine. Driverul acceptă toate cele 7 mărimi de hârtie. |
| Mărimi reale (10 × 15 cm, 35 × 45 mm și altele) | Exacte în fișierul trimis la imprimantă. **Încă nemăsurate pe hârtie.** |
| Brother HL-1210W și Microsoft Print to PDF, Windows 11 | Doar verificări automate: numărul și mărimea foilor, opțiunile acceptate de driver |
| JPG, PNG, WebP, AVIF, GIF, BMP, TIFF, PDF și fișiere cu extensia greșită | Deschise și comparate cu foaia trimisă la imprimantă |
| HEIC | Netestat |
| Alte imprimante | Netestate. Lista de hârtii și opțiuni vine din driverul imprimantei tale. |
| Windows 10 | Netestat |

## Ce face

| Pas | Ce se întâmplă |
|---|---|
| Deschide poze și PDF | Se uită la conținutul fișierului, nu la extensie. Un PDF intră cu toate paginile. Fișierele tale nu sunt convertite sau modificate. |
| Așază | Toată foaia, 2 sau 4 pe foaie, ori o mărime reală: 10 × 15 cm (4 × 6 in), 13 × 18 cm (5 × 7 in), 9 × 13 cm (3.5 × 5 in), poză de act 35 × 45 mm sau 51 × 51 mm (2 × 2 in) |
| Arată unde tai | La mărimile reale, niște liniuțe în jurul pozelor arată pe unde se taie |
| Încadrează | **Umple cadrul** taie ce nu încape; tragi poza cu mouse-ul ca să alegi ce rămâne. **Poza întreagă** nu taie nimic și lasă alb. |
| Numără | **−** și **+** sub fiecare poză: de exemplu, 3 din prima și una din a doua |
| Liniștește culorile | **Intensitate** sub 100% ajută când hârtia ta scoate culorile prea tari |
| Întreabă imprimanta | Dacă imprimanta nu poate tipări fără margini pe hârtia aleasă, afli înainte de tipărire |
| Avertizează | Îți spune când o poză e prea mică pentru hârtie și poate ieși neclară |
| Ține minte | Imprimanta, hârtia și așezarea rămân la fel data viitoare |

Mărimi de hârtie: A4, Letter, A5, 10 × 15 cm (4 × 6 in), 13 × 18 cm (5 × 7 in), 20 × 25 cm (8 × 10 in), 9 × 13 cm (3.5 × 5 in). Le vezi pe cele știute de imprimanta ta.

## Cerințe și dependențe

| Ce | Obligatoriu? | De unde îl iei |
|---|---|---|
| Windows 10 sau 11 | Da | Testat pe Windows 11 |
| Windows PowerShell 5.1 | Da | Inclus în Windows |
| O imprimantă instalată în Windows, cu driverul ei | Da | De pe site-ul producătorului. Tipărirea fără margini și hârtiile foto apar doar dacă le oferă driverul. |
| Suport pentru HEIC, AVIF și WebP | Opțional | Multe PC-uri îl au deja. Dacă un fișier nu se deschide, mesajul spune ce instalezi din Microsoft Store: „HEIF Image Extensions”, „AV1 Video Extension” sau „WebP Image Extensions”. |
| Conexiune la internet | Doar la descărcare | |

## Pornire rapidă

![Patru pași: deschizi Start.bat, adaugi pozele, alegi hârtia, tipărești](images/steps.png)

1. Dezarhivează tot ZIP-ul. Nu porni aplicația din arhivă.
2. Deschide **Start.bat**. Windows poate afișa un avertisment, pentru că fișierul vine de pe internet.
3. Trage pozele în fereastră sau apasă **+ Adaugă fișiere**. Merg și folderele, și fișierele PDF.
4. Alege hârtia, tipul de hârtie și mărimea pozelor.
5. Uită-te la foaie, apoi apasă **Tipărește**.

**Ca să deschizi pozele cu clic dreapta:** rulează o dată **Add to Send To.bat**. Apoi selectezi pozele în Windows, clic dreapta, **Afișați mai multe opțiuni**, **Trimitere către**, **Photo Print**. Ca să scoți intrarea din meniu, rulează `photo-print.ps1 -SendTo off`, ca mai jos.

Fereastra e în română dacă ai Windows în română, altfel în engleză.

## Linia de comandă

```powershell
git clone https://github.com/johhhnny-sins/photo-print-windows
cd photo-print-windows
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -List
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper 4x6 -Simulate
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -Size 4x6
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -PerPage 4 -Copies 2
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -SendTo off
```

Primul argument e o poză, un PDF, un folder cu poze sau un model precum `"C:\Photos\*.jpg"`. Poți da mai multe.

- `-Simulate`: arată hârtia, numărul de foi și avertismentele, fără să tipărească nimic
- `-List`: imprimantele tale, plus hârtiile, tipurile și calitățile uneia dintre ele
- `-Printer`: o parte din numele imprimantei. Fără el se folosește imprimanta implicită.
- `-Paper`: `A4`, `Letter`, `A5`, `4x6` sau `10x15`, `5x7` sau `13x18`, `8x10` sau `20x25`, `3.5x5` sau `9x13`
- `-Type`, `-Quality`: o parte dintr-un nume din `-List`. Fără ele se folosesc preferințele imprimantei tale.
- `-PerPage`: `1`, `2` sau `4`. `-Copies`: de la `1` la `99`.
- `-Size`: o mărime reală, cu linii de tăiere: `4x6` sau `10x15`, `5x7` sau `13x18`, `3.5x5` sau `9x13`, `35x45`, `2x2` sau `51x51`. Pe fiecare foaie intră câte încap. Ultimele două sunt pentru acte și tipăresc până la 8 bucăți din fiecare poză.
- `-Color`: intensitatea culorilor în procente, de la `50` la `100`
- `-Whole`: nu taie poza. `-Margins`: margine albă în loc de „fără margini”.
- `-Window`: deschide fereastra cu pozele acestea, în loc să le tipărească

## Folosire cu Claude Code, Codex sau alt AI din terminal

[`AGENTS.md`](AGENTS.md) îi spune agentului cum să tipărească în siguranță. Codex îl citește singur, iar Claude Code îl încarcă prin `CLAUDE.md`. În orice altă unealtă, cere-i întâi să citească `AGENTS.md`.

> Citește AGENTS.md. Vreau să tipăresc pozele din C:\Photos\Trip pe hârtie 10x15. Rulează simularea, explică-mi rezultatul și întreabă-mă înainte să tipărești.

## Cât de repede se deschide?

| Unealtă | Timp până apare fereastra |
|---|---|
| **Photo Print** | **0,99 s** |
| Epson Photo+ 4.0.4.0 | 6,44 s |

Photo Print se deschide de 6,5 ori mai repede decât Epson Photo+. Mediana a 5 porniri pentru fiecare, pe rând, pe 30 decembrie 2026: Windows 11, AMD Ryzen 5 5600X, 32 GB de memorie. Cât de repede iese hârtia ține de imprimanta ta.

## Cât de mic e?

| Unealtă | Mărime | Ce s-a măsurat |
|---|---|---|
| **Photo Print** | **0,6 MB** | Tot ZIP-ul. Programul în sine e un singur fișier text de 53 KB. |
| IrfanView 4.76 (64-bit) | 4,5 MB | Programul de instalare |
| FastStone Image Viewer 8.5 | 12,5 MB | Programul de instalare |
| Epson Photo+ 4.0.4.0 | 54 MB | Folderul instalat, 1.035 de fișiere |

Măsurat pe 30 decembrie 2026. Celelalte fac și mai multe: IrfanView și FastStone sunt programe de văzut poze, iar Photo+ are șabloane și tipărire pe discuri. Photo Print nu pornește odată cu Windows și nu lasă nimic să ruleze în fundal.

## Alternative

| Unealtă | Mai potrivită dacă vrei |
|---|---|
| Windows, fără alt program (selectezi pozele, clic dreapta, **Imprimare**) | O tipărire rapidă, fără să descarci nimic, inclusiv cu mai multe poze pe pagină |
| [Epson Photo+](https://www.epson.eu/en_EU/faq/KA-01495/contents) | Șabloane, stickere, colaje sau tipărire pe discuri și carduri, cu o imprimantă Epson |

## Întrebări frecvente

**Cum tipăresc 2 sau 4 poze pe o pagină în Windows?** Deschide **Start.bat**, trage pozele, alege **2 pe foaie** sau **4 pe foaie** la **Mărimea pozelor**, apoi apasă **Tipărește**.

**Cum tipăresc poze 10 × 15 pe hârtie A4?** Alege hârtia A4, apoi **10 × 15 cm (4 × 6 in)** la **Mărimea pozelor**. Încap două pe foaie, cu linii de tăiere. La mărimile reale, „Fără margini” se oprește, pentru că ar mări pozele.

**Pot tipări poze de pașaport sau de act?** Poți tipări mărimea: 35 × 45 mm sau 51 × 51 mm (2 × 2 in). Unealta nu verifică mărimea feței, fundalul sau alte reguli, care diferă de la țară la țară.

**De ce lipsește o fâșie subțire din poza tipărită fără margini?** Multe drivere măresc puțin poza, ca să nu rămână o dungă albă. Dacă marginea contează, folosește **Poza întreagă** sau oprește **Fără margini**.

**Taie o parte din poză.** Hârtia și poza au proporții diferite. Trage poza pe foaie ca să alegi ce rămâne sau alege **Poza întreagă** ca să păstrezi tot.

**Tipărește fișiere WebP sau HEIC?** Da, dacă Windows le poate deschide. Nu trebuie să le convertești înainte.

**Fișierele SVG, TGA sau Word nu se deschid.** Salvează-le întâi ca JPG, PNG sau PDF.

**„Fără margini” e gri sau scrie că imprimanta nu poate.** Asta vine din driverul imprimantei. Instalează driverul producătorului, nu doar pe cel pus de Windows, sau alege altă hârtie.

**Îmi trimite pozele pe internet?** Nu. Codul nu se conectează la internet și doar citește pozele.

**Fereastra nu răspunde cât tipărește.** La multe foi, așteaptă până pleacă totul spre imprimantă. Las-o deschisă.

## Alte unelte gratuite

- [SD Archive](https://github.com/johhhnny-sins/sd-archive/blob/main/README.ro.md): Copiază cardurile SD pe două discuri și verifică fiecare fișier
- [Wedding Auto Exposure](https://github.com/johhhnny-sins/lightroom-wedding-auto-exposure/blob/main/README.ro.md): Expunere și temperatură de culoare în serie în Lightroom Classic, învățate din editările tale
- [Photo Archive Shrinker](https://github.com/johhhnny-sins/photo-archive-shrinker/blob/main/README.ro.md): Face pozele JPG livrate de vreo trei ori mai mici, cu anulare
- [Android Photo Backup](https://github.com/johhhnny-sins/android-photo-backup/blob/main/README.ro.md): Copiază pozele de pe un telefon Android pe PC prin USB, cu verificare

## Contribuie

Deschide un [issue](../../issues) cu modelul imprimantei, hârtia, versiunea de Windows și ce afișează `-Simulate`. Nu publica poze personale.

Ai o întrebare sau o idee? Scrie în [Discussions](../../discussions).

## Licență

[PolyForm Noncommercial 1.0.0](LICENSE). Gratuit, inclusiv pentru ședințele tale foto și video plătite. Dacă vrei să îl vinzi, să îl oferi ca serviciu sau să îl incluzi într-un produs comercial, anunță întâi printr-un [issue](../../issues). Proiect independent, fără legătură cu Epson, Brother sau Microsoft. Îl folosești pe propria răspundere.

Bannerul folosește două poze de pe Pixabay ([poza principală](https://pixabay.com/photos/photos-wall-art-prints-wall-8010156/), [mâna cu degetul mare ridicat](https://pixabay.com/photos/hand-finger-like-arm-thumbs-up-5983039/)), care rămân sub [licența Pixabay](https://pixabay.com/service/license-summary/). Și pozele de exemplu din fereastră sunt tot de pe Pixabay.
