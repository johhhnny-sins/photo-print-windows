# Imprimer plusieurs photos sur une page sous Windows : léger, sans bordure, avec aperçu

![Deux mains tiennent une photo imprimée à côté du titre Print Photos](images/banner.png)

[English](README.md) · [中文](README.zh-CN.md) · [हिन्दी](README.hi.md) · [Español](README.es.md) · [العربية](README.ar.md) · **Français** · [日本語](README.ja.md) · [한국어](README.ko.md) · [Română](README.ro.md)

**Léger. S’ouvre en 1 seconde. Déposez vos photos, regardez la feuille, imprimez.**

Photo Print est un petit outil Windows qui place plusieurs photos sur une feuille et les imprime sur l’imprimante que vous avez déjà : 2 ou 4 par feuille, ou en taille réelle, par exemple 10 × 15 cm, avec des repères de coupe. Vous voyez la feuille avant de l’imprimer. Il n’y a ni autocollants, ni modèles, ni compte à créer, et rien à installer. Vos photos restent sur votre PC et ne sont jamais modifiées. Le téléchargement complet pèse 0,6 MB.

<p align="center">
<a href="../../archive/refs/heads/main.zip"><img src="https://img.shields.io/badge/Download_for_Windows_%28ZIP%29-A8327D?style=for-the-badge&logo=windows&logoColor=white" alt="Download for Windows (ZIP)" height="46"></a>
&nbsp;
<a href="https://buy.stripe.com/5kQ8wQ01hbys7MVbGQ5wI01"><img src="https://img.shields.io/badge/Leave_a_tip-635BFF?style=for-the-badge&logo=stripe&logoColor=white" alt="Laisser un pourboire" height="46"></a>
</p>

**Pourquoi celui-ci**

- **Tailles réelles** : deux photos 10 × 15 cm sur une feuille A4, avec des repères de coupe
- **Copies par photo** : par exemple 3 de la première et 1 de la deuxième, en une seule impression
- **Gratuit, même pour vos prestations photo payées** : rien à installer, aucun compte

> [!NOTE]
> **Première version (0.1), tests non terminés.** L’outil devrait fonctionner, mais les tailles réelles n’ont pas encore été mesurées sur papier. Imprimez d’abord une seule feuille et vérifiez les couleurs, les bords et les dimensions avant d’en imprimer beaucoup.

![La fenêtre : les photos à gauche, une feuille avec deux photos 10 × 15 cm et des repères de coupe au centre, les réglages à droite](images/window.png)

## Ce qui a été testé

| Configuration | Résultat |
|---|---|
| Epson L8050 en Wi-Fi, Windows 11 | Imprimé par l’auteur sur papier A4 brillant, sans bordure. Sur ce papier, les couleurs à 100 % étaient trop rouges ; à 85 %, le rendu était bon. Le pilote accepte les 7 formats de papier. |
| Tailles réelles (10 × 15 cm, 35 × 45 mm et autres) | Exactes dans le fichier envoyé à l’imprimante. **Pas encore mesurées sur papier.** |
| Brother HL-1210W et Microsoft Print to PDF, Windows 11 | Vérifications automatiques uniquement : nombre et taille des feuilles, options acceptées par le pilote |
| JPG, PNG, WebP, AVIF, GIF, BMP, TIFF, PDF et fichiers avec une mauvaise extension | Ouverts et comparés à la feuille envoyée à l’imprimante |
| HEIC | Non testé |
| Autres imprimantes | Non testées. La liste des papiers et des options vient du pilote de votre imprimante. |
| Windows 10 | Non testé |

## Ce que fait l’outil

| Étape | Ce qui se passe |
|---|---|
| Ouvre les photos et les PDF | L’outil regarde le contenu du fichier, pas son extension. Un PDF ajoute toutes ses pages. Vos fichiers ne sont ni convertis ni modifiés. |
| Dispose | La feuille entière, 2 ou 4 par feuille, ou une taille réelle : 10 × 15 cm (4 × 6 in), 13 × 18 cm (5 × 7 in), 9 × 13 cm (3.5 × 5 in), photo d’identité 35 × 45 mm ou 51 × 51 mm (2 × 2 in) |
| Indique où couper | En taille réelle, de petits traits autour des photos montrent où couper |
| Cadre | **Fill** coupe ce qui dépasse ; faites glisser la photo pour choisir ce qui reste. **Whole photo** ne coupe rien et laisse du blanc. |
| Compte | **−** et **+** sous chaque photo : par exemple, 3 de la première et 1 de la deuxième |
| Adoucit les couleurs | Une valeur **Strength** inférieure à 100 % aide lorsque votre papier rend les couleurs trop fortes |
| Interroge l’imprimante | Si elle ne peut pas imprimer sans bordure sur ce papier, vous le savez avant d’imprimer |
| Avertit | Vous prévient quand une photo est trop petite pour le papier et risque d’être floue |
| Se souvient | Vous retrouvez la même imprimante, le même papier et la même disposition la fois suivante |

Formats de papier : A4, Letter, A5, 10 × 15 cm (4 × 6 in), 13 × 18 cm (5 × 7 in), 20 × 25 cm (8 × 10 in), 9 × 13 cm (3.5 × 5 in). Seuls ceux que votre imprimante connaît sont affichés.

## Prérequis et dépendances

| Élément | Obligatoire ? | Où le trouver |
|---|---|---|
| Windows 10 ou 11 | Oui | Testé sous Windows 11 |
| Windows PowerShell 5.1 | Oui | Inclus dans Windows |
| Une imprimante installée dans Windows, avec son propre pilote | Oui | Sur le site du fabricant. L’impression sans bordure et les papiers photo n’apparaissent que si le pilote les propose. |
| Prise en charge de HEIC, AVIF et WebP | Facultatif | Beaucoup de PC l’ont déjà. Si un fichier ne s’ouvre pas, le message indique quoi installer depuis le Microsoft Store : « HEIF Image Extensions », « AV1 Video Extension » ou « WebP Image Extensions ». |
| Connexion internet | Uniquement pour le téléchargement | |

## Démarrage rapide

![Quatre étapes : ouvrir Start.bat, ajouter des photos, choisir le papier, imprimer](images/steps.png)

1. Extrayez tout le ZIP. Ne lancez pas l’outil depuis l’archive.
2. Ouvrez **Start.bat**. Windows peut afficher un avertissement, car le fichier vient d’internet.
3. Déposez vos photos dans la fenêtre ou cliquez sur **+ Add files**. Les dossiers et les PDF fonctionnent aussi.
4. Choisissez le papier, le type de papier et la taille des photos.
5. Regardez la feuille, puis cliquez sur **Print**.

**Pour ouvrir des photos d’un clic droit :** lancez **Add to Send To.bat** une seule fois. Sélectionnez ensuite des photos dans Windows, puis clic droit, **Afficher d’autres options**, **Envoyer vers**, **Photo Print**. Pour retirer cette entrée, lancez `photo-print.ps1 -SendTo off` comme indiqué plus bas.

La fenêtre est en anglais, ou en roumain si votre Windows est en roumain.

## Ligne de commande

```powershell
git clone https://github.com/johhhnny-sins/photo-print-windows
cd photo-print-windows
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -List
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper 4x6 -Simulate
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -Size 4x6
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -PerPage 4 -Copies 2
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -SendTo off
```

Le premier argument est une photo, un PDF, un dossier de photos ou un motif comme `"C:\Photos\*.jpg"`. Vous pouvez en donner plusieurs.

- `-Simulate` : affiche le papier, le nombre de feuilles et les avertissements, sans rien imprimer
- `-List` : vos imprimantes, ainsi que les papiers, types et qualités de l’une d’elles
- `-Printer` : une partie du nom de l’imprimante. Sans cette option, l’imprimante par défaut est utilisée.
- `-Paper` : `A4`, `Letter`, `A5`, `4x6` ou `10x15`, `5x7` ou `13x18`, `8x10` ou `20x25`, `3.5x5` ou `9x13`
- `-Type`, `-Quality` : une partie d’un nom affiché par `-List`. Sans ces options, les préférences de votre imprimante sont utilisées.
- `-PerPage` : `1`, `2` ou `4`. `-Copies` : de `1` à `99`.
- `-Size` : une taille réelle avec repères de coupe : `4x6` ou `10x15`, `5x7` ou `13x18`, `3.5x5` ou `9x13`, `35x45`, `2x2` ou `51x51`. Chaque feuille en contient autant que possible. Les deux dernières sont des formats d’identité et impriment jusqu’à 8 exemplaires de chaque photo.
- `-Color` : intensité des couleurs en pourcentage, de `50` à `100`
- `-Whole` : ne coupe pas la photo. `-Margins` : marge blanche au lieu de l’impression sans bordure.
- `-Window` : ouvre la fenêtre avec ces photos au lieu de les imprimer

## Utilisation avec Claude Code, Codex ou une autre IA en terminal

[`AGENTS.md`](AGENTS.md) explique à l’agent comment imprimer sans risque. Codex le lit automatiquement et Claude Code le charge via `CLAUDE.md`. Dans tout autre outil, demandez-lui d’abord de lire `AGENTS.md`.

> Lis AGENTS.md. Je veux imprimer les photos de C:\Photos\Trip sur du papier 10x15. Lance la simulation, explique-moi le résultat et demande-moi avant d’imprimer.

## En combien de temps s’ouvre-t-il ?

| Outil | Temps avant l’affichage de la fenêtre |
|---|---|
| **Photo Print** | **0,99 s** |
| Epson Photo+ 4.0.4.0 | 6,44 s |

Photo Print s’ouvre 6,5 fois plus vite qu’Epson Photo+. Médiane de 5 démarrages de chaque programme, en alternance, le 30 décembre 2026 : Windows 11, AMD Ryzen 5 5600X, 32 Go de mémoire. La vitesse de sortie du papier dépend de votre imprimante.

## Combien pèse-t-il ?

| Outil | Taille | Ce qui a été mesuré |
|---|---|---|
| **Photo Print** | **0,6 MB** | Le ZIP complet. Le programme lui-même est un seul fichier texte de 53 KB. |
| IrfanView 4.76 (64-bit) | 4,5 MB | Le programme d’installation |
| FastStone Image Viewer 8.5 | 12,5 MB | Le programme d’installation |
| Epson Photo+ 4.0.4.0 | 54 MB | Le dossier installé, 1 035 fichiers |

Mesuré le 30 décembre 2026. Les autres outils en font aussi davantage : IrfanView et FastStone sont des visionneuses d’images, et Photo+ propose des modèles et l’impression sur disque. Photo Print ne se lance pas au démarrage de Windows et ne laisse rien tourner en arrière-plan.

## Alternatives

| Outil | Préférable si vous voulez |
|---|---|
| Windows lui-même (sélection des photos, clic droit, **Imprimer**) | Une impression rapide sans rien télécharger, même avec plusieurs photos par page |
| [Epson Photo+](https://www.epson.eu/en_EU/faq/KA-01495/contents) | Des modèles, des autocollants, des collages, ou imprimer sur des disques et des cartes avec une imprimante Epson |

## Questions fréquentes

**Comment imprimer 2 ou 4 photos sur une page sous Windows ?** Ouvrez **Start.bat**, déposez les photos, choisissez **2 per sheet** ou **4 per sheet** sous **Photo size**, puis cliquez sur **Print**.

**Comment imprimer des photos 10 × 15 sur du papier A4 ?** Choisissez le papier A4 (ou Letter), puis **10 × 15 cm (4 × 6 in)** sous **Photo size**. Deux photos tiennent sur chaque feuille, avec des repères de coupe. En taille réelle, l’impression sans bordure est désactivée, car elle agrandirait les photos.

**Puis-je imprimer des photos de passeport ou d’identité ?** Vous pouvez imprimer la bonne taille : 35 × 45 mm ou 51 × 51 mm (2 × 2 in). L’outil ne vérifie ni la taille du visage, ni le fond, ni les autres règles, qui varient d’un pays à l’autre.

**Pourquoi manque-t-il une fine bande sur ma photo sans bordure ?** Beaucoup de pilotes agrandissent légèrement la photo pour ne laisser aucun filet blanc. Si le bord compte, utilisez **Whole photo** ou désactivez **Borderless**.

**Une partie de la photo est coupée.** Le papier et la photo n’ont pas les mêmes proportions. Faites glisser la photo sur la feuille pour choisir ce qui reste, ou prenez **Whole photo** pour tout garder.

**Peut-il imprimer des fichiers WebP ou HEIC ?** Oui, si Windows sait les ouvrir. Il n’est pas nécessaire de les convertir avant.

**Les fichiers SVG, TGA ou Word ne s’ouvrent pas.** Enregistrez-les d’abord en JPG, PNG ou PDF.

**L’option sans bordure est grisée, ou un message dit que l’imprimante ne peut pas.** Cela vient du pilote. Installez celui du fabricant, pas seulement celui ajouté par Windows, ou choisissez un autre papier.

**Envoie-t-il mes photos sur internet ?** Non. Le code n’établit aucune connexion internet et se contente de lire vos photos.

**La fenêtre ne répond plus pendant l’impression.** Avec beaucoup de feuilles, elle attend que tout soit envoyé à l’imprimante. Laissez-la ouverte.

## D’autres outils gratuits

- [SD Archive](https://github.com/johhhnny-sins/sd-archive/blob/main/README.fr.md): Copie les cartes SD sur deux disques et vérifie chaque fichier
- [Wedding Auto Exposure](https://github.com/johhhnny-sins/lightroom-wedding-auto-exposure/blob/main/README.fr.md): Exposition et balance des blancs par lot dans Lightroom Classic, apprises de vos propres retouches
- [Photo Archive Shrinker](https://github.com/johhhnny-sins/photo-archive-shrinker/blob/main/README.fr.md): Réduit les photos JPG livrées à environ un tiers, avec annulation
- [Android Photo Backup](https://github.com/johhhnny-sins/android-photo-backup/blob/main/README.fr.md): Copie les photos d’un téléphone Android vers un PC en USB, avec vérification

## Contribuer

Ouvrez une [issue](../../issues) avec le modèle de votre imprimante, le papier, la version de Windows et ce qu’affiche `-Simulate`. Ne publiez pas de photos privées.

Une question ou une idée ? Écrivez dans [Discussions](../../discussions).

## Licence

[PolyForm Noncommercial 1.0.0](LICENSE). Gratuit, y compris pour vos propres prestations photo et vidéo rémunérées. Pour le vendre, le proposer comme service ou l’intégrer à un produit commercial, demandez d’abord dans une [issue](../../issues). Projet indépendant, sans lien avec Epson, Brother ou Microsoft. À utiliser à vos risques.

La bannière utilise deux photos de Pixabay ([photo principale](https://pixabay.com/photos/photos-wall-art-prints-wall-8010156/), [pouce levé](https://pixabay.com/photos/hand-finger-like-arm-thumbs-up-5983039/)), qui restent soumises à la [licence de contenu Pixabay](https://pixabay.com/service/license-summary/). Les photos d’exemple visibles dans la fenêtre viennent aussi de Pixabay.
