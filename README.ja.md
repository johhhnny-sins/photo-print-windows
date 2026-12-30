# Windows で複数の写真を 1 枚の用紙に印刷：軽量、フチなし、プレビュー付き

![印刷した写真を両手で持っている様子と Print Photos の文字](images/banner.png)

[English](README.md) · [中文](README.zh-CN.md) · [हिन्दी](README.hi.md) · [Español](README.es.md) · [العربية](README.ar.md) · [Français](README.fr.md) · **日本語** · [한국어](README.ko.md) · [Română](README.ro.md)

**軽量。1 秒で起動。写真をドラッグして、仕上がりを見て、印刷するだけ。**

Photo Print は、複数の写真を 1 枚の用紙に並べ、お使いのプリンターで印刷する Windows 用の小さなツールです。1 枚に 2 面または 4 面で配置できるほか、10 × 15 cm（4 × 6 インチ）などの実寸でも、カット用の目印付きで印刷できます。印刷する前に用紙の仕上がりを確認できます。スタンプ、テンプレート、アカウント登録はなく、インストールも不要です。写真はパソコンの中に残り、変更されることはありません。ダウンロードは全体で 0.6 MB です。

<p align="center">
<a href="../../archive/refs/heads/main.zip"><img src="https://img.shields.io/badge/Download_for_Windows_%28ZIP%29-A8327D?style=for-the-badge&logo=windows&logoColor=white" alt="Download for Windows (ZIP)" height="46"></a>
&nbsp;
<a href="https://buy.stripe.com/5kQ8wQ01hbys7MVbGQ5wI01"><img src="https://img.shields.io/badge/Leave_a_tip-635BFF?style=for-the-badge&logo=stripe&logoColor=white" alt="チップを送る" height="46"></a>
</p>

**選ぶ理由**

- **実寸で印刷**：A4 用紙 1 枚に 4 × 6 インチの写真を 2 枚、切る位置の目印付き
- **写真ごとの枚数指定**：1 枚目を 3 枚、2 枚目を 1 枚など、まとめて印刷できます
- **無料、自分の有償の写真の仕事にも使える**：インストールもアカウントも不要です

> [!NOTE]
> **初期バージョン (0.1) で、テストはまだ完了していません。** 動作するはずですが、実寸は紙の上でまだ測定していません。たくさん印刷する前に、まず 1 枚だけ印刷して、色、端、サイズを確認してください。

![ウィンドウ：左に写真、中央に 10 × 15 cm の写真 2 枚とカット用の目印がある用紙、右に設定](images/window.png)

## テスト状況

| 環境 | 結果 |
|---|---|
| Epson L8050（Wi-Fi 接続）、Windows 11 | 作者が A4 光沢紙にフチなしで印刷しました。その用紙では元の色だと赤みが強く、強度 85% でちょうどよくなりました。ドライバーは 7 種類の用紙サイズすべてに対応しています。 |
| 実寸（10 × 15 cm、35 × 45 mm など） | プリンターに送るファイル上では正確です。**紙の上ではまだ測定していません。** |
| Brother HL-1210W と Microsoft Print to PDF、Windows 11 | 自動チェックのみ：枚数、用紙サイズ、ドライバーが受け付ける設定 |
| JPG、PNG、WebP、AVIF、GIF、BMP、TIFF、PDF、拡張子が間違っているファイル | 開いて、プリンターに送るページと比較しました |
| HEIC | 未テスト |
| その他のプリンター | 未テスト。用紙や設定の一覧は、お使いのプリンターのドライバーから取得します。 |
| Windows 10 | 未テスト |

## できること

| 手順 | 内容 |
|---|---|
| 写真と PDF を開く | 拡張子ではなく、ファイルの中身を見て判別します。PDF は全ページが追加されます。元のファイルは変換も変更もされません。 |
| 並べる | 用紙全体、2 面、4 面、または実寸：10 × 15 cm（4 × 6 インチ）、13 × 18 cm（5 × 7 インチ）、9 × 13 cm（3.5 × 5 インチ）、証明写真 35 × 45 mm、51 × 51 mm（2 × 2 インチ） |
| カット位置を示す | 実寸のときは、写真の周りの短い線で切る位置がわかります |
| 収める | **Fill** は、はみ出す部分を切り取ります。写真をドラッグすると、残す部分を選べます。**Whole photo** は何も切り取らず、余白を残します。 |
| 枚数を決める | 写真ごとに **−** と **+** があり、たとえば 1 枚目を 3 枚、2 枚目を 1 枚にできます |
| 色を抑える | 用紙によって色が濃く出すぎるときは、**Strength** を 100% より下げると落ち着きます |
| プリンターに確認する | その用紙でフチなし印刷ができない場合は、印刷前にお知らせします |
| 注意を表示する | 用紙に対して写真が小さく、ぼやける可能性があるときに知らせます |
| 設定を覚える | 次回も同じプリンター、用紙、配置で始められます |

用紙サイズ：A4、Letter、A5、10 × 15 cm（4 × 6 インチ）、13 × 18 cm（5 × 7 インチ）、20 × 25 cm（8 × 10 インチ）、9 × 13 cm（3.5 × 5 インチ）。お使いのプリンターが対応しているものだけが表示されます。

## 必要なもの

| 項目 | 必須 | 入手方法 |
|---|---|---|
| Windows 10 または 11 | はい | Windows 11 でテスト済み |
| Windows PowerShell 5.1 | はい | Windows に付属 |
| Windows にインストール済みのプリンターと専用ドライバー | はい | プリンターメーカーのサイトから入手できます。フチなしや写真用紙は、ドライバーが対応している場合だけ表示されます。 |
| HEIC、AVIF、WebP への対応 | 任意 | 多くのパソコンにはすでに入っています。開けないファイルがあると、Microsoft Store から何を入れればよいか表示されます：「HEIF Image Extensions」「AV1 Video Extension」「WebP Image Extensions」 |
| インターネット接続 | ダウンロード時のみ | |

## クイックスタート

![4 つの手順：Start.bat を開く、写真を追加、用紙を選ぶ、印刷](images/steps.png)

1. ZIP をすべて展開します。圧縮ファイルの中から直接実行しないでください。
2. **Start.bat** を開きます。インターネットから入手したファイルのため、Windows の警告が出ることがあります。
3. 写真をウィンドウにドラッグするか、**+ Add files** を押します。フォルダーや PDF も追加できます。
4. 用紙、用紙の種類、写真のサイズを選びます。
5. 仕上がりを確認して、**Print** を押します。

**右クリックで写真を開くには：** **Add to Send To.bat** を一度だけ実行します。その後、Windows で写真を選んで右クリックし、**その他のオプションを確認**、**送る**、**Photo Print** の順に選びます。メニューから外すには、下の例のとおり `photo-print.ps1 -SendTo off` を実行します。

画面は英語です。Windows がルーマニア語の場合はルーマニア語で表示されます。

## コマンドライン

```powershell
git clone https://github.com/johhhnny-sins/photo-print-windows
cd photo-print-windows
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -List
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper 4x6 -Simulate
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -Size 4x6
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -PerPage 4 -Copies 2
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -SendTo off
```

最初の引数には、写真、PDF、写真のフォルダー、または `"C:\Photos\*.jpg"` のようなパターンを指定します。複数指定できます。

- `-Simulate`：用紙、枚数、注意を表示します。印刷はしません
- `-List`：プリンターの一覧と、そのうち 1 台の用紙、種類、品質を表示します
- `-Printer`：プリンター名の一部。省略すると既定のプリンターを使います。
- `-Paper`：`A4`、`Letter`、`A5`、`4x6` または `10x15`、`5x7` または `13x18`、`8x10` または `20x25`、`3.5x5` または `9x13`
- `-Type`、`-Quality`：`-List` に表示される名前の一部。省略するとプリンターの設定を使います。
- `-PerPage`：`1`、`2`、`4`。`-Copies`：`1` から `99`。
- `-Size`：カット用の目印が付く実寸：`4x6` または `10x15`、`5x7` または `13x18`、`3.5x5` または `9x13`、`35x45`、`2x2` または `51x51`。1 枚の用紙に入るだけ並べます。最後の 2 つは証明写真サイズで、写真 1 点につき最大 8 枚印刷します。
- `-Color`：色の強さ（パーセント）。`50` から `100`
- `-Whole`：写真を切り取りません。`-Margins`：フチなしではなく白い余白を付けます。
- `-Window`：印刷せずに、指定した写真をウィンドウで開きます

## Claude Code、Codex などの AI ツールで使う

[`AGENTS.md`](AGENTS.md) に、AI が安全に印刷するための手順があります。Codex は自動で読み込み、Claude Code は `CLAUDE.md` 経由で読み込みます。ほかのツールでは、最初に `AGENTS.md` を読むように指示してください。

> AGENTS.md を読んでください。C:\Photos\Trip の写真を 4x6 の用紙に印刷したいです。まずシミュレーションを実行して結果を説明し、印刷する前に必ず確認してください。

## 起動はどれくらい速い？

| ツール | ウィンドウが表示されるまでの時間 |
|---|---|
| **Photo Print** | **0.99 秒** |
| Epson Photo+ 4.0.4.0 | 6.44 秒 |

Photo Print は Epson Photo+ の 6.5 倍の速さで開きます。2026 年 12 月 30 日に交互に 5 回ずつ起動した中央値です（Windows 11、AMD Ryzen 5 5600X、メモリ 32 GB）。用紙が出てくる速さはプリンターによって変わります。

## どれくらい小さい？

| ツール | サイズ | 測定したもの |
|---|---|---|
| **Photo Print** | **0.6 MB** | ZIP 全体。プログラム本体は 53 KB のテキストファイル 1 つです。 |
| IrfanView 4.76 (64-bit) | 4.5 MB | インストーラー |
| FastStone Image Viewer 8.5 | 12.5 MB | インストーラー |
| Epson Photo+ 4.0.4.0 | 54 MB | インストール後のフォルダー、1,035 ファイル |

2026 年 12 月 30 日に測定。ほかのツールはできることも多く、IrfanView と FastStone は画像ビューアーで、Photo+ にはテンプレートやディスク印刷があります。Photo Print は Windows の起動時に立ち上がらず、バックグラウンドで動き続けるものもありません。

## ほかの選択肢

| ツール | こんなときにおすすめ |
|---|---|
| Windows の標準機能（写真を選んで右クリック、**印刷**） | 何もダウンロードせずにすぐ印刷したい（1 ページに複数枚も可能） |
| [Epson Photo+](https://www.epson.eu/en_EU/faq/KA-01495/contents) | テンプレート、スタンプ、コラージュを使いたい、または Epson のプリンターでディスクやカードに印刷したい |

## よくある質問

**Windows で 1 枚の用紙に 2 枚または 4 枚の写真を印刷するには？** **Start.bat** を開いて写真をドラッグし、**Photo size** で **2 per sheet** または **4 per sheet** を選んで **Print** を押します。

**A4 や Letter の用紙に 4 × 6 インチの写真を印刷するには？** 用紙に A4 または Letter を選び、**Photo size** で **10 × 15 cm (4 × 6 in)** を選びます。1 枚の用紙に 2 枚入り、カット用の目印が付きます。フチなしにすると写真が拡大されるため、実寸ではオフになります。

**パスポート写真や証明写真を印刷できますか？** 35 × 45 mm または 51 × 51 mm（2 × 2 インチ）のサイズで印刷できます。顔の大きさや背景などの条件は国によって異なり、このツールでは確認しません。

**フチなしの写真で、端が少し欠けるのはなぜですか？** 多くのドライバーは、白い線が残らないように写真を少し拡大します。端まで必要な場合は **Whole photo** を使うか、**Borderless** をオフにしてください。

**写真の一部が切れてしまいます。** 用紙と写真の縦横比が違うためです。用紙の上で写真をドラッグして残す部分を選ぶか、**Whole photo** を選ぶと全体が残ります。

**WebP や HEIC も印刷できますか？** はい。Windows で開けるファイルなら印刷できます。事前に変換する必要はありません。

**SVG、TGA、Word のファイルが開けません。** 先に JPG、PNG、PDF のいずれかで保存してください。

**フチなしが選べない、またはプリンターが対応していないと表示されます。** プリンターのドライバーによる制限です。Windows が自動で追加したものではなくメーカーのドライバーを入れるか、別の用紙を選んでください。

**写真がアップロードされることはありますか？** ありません。コードはインターネットに接続せず、写真を読み込むだけです。

**印刷中にウィンドウが反応しません。** 枚数が多いと、すべてをプリンターに送り終えるまで待ちます。閉じずにお待ちください。

## その他の無料ツール

- [SD Archive](https://github.com/johhhnny-sins/sd-archive/blob/main/README.ja.md): SD カードを 2 台のドライブにコピーし、全ファイルを検証
- [Wedding Auto Exposure](https://github.com/johhhnny-sins/lightroom-wedding-auto-exposure/blob/main/README.ja.md): Lightroom Classic で露出とホワイトバランスを一括調整。自分の編集から学習
- [Photo Archive Shrinker](https://github.com/johhhnny-sins/photo-archive-shrinker/blob/main/README.ja.md): 納品済みの JPG 写真を約 3 分の 1 に縮小。元に戻せます
- [Android Photo Backup](https://github.com/johhhnny-sins/android-photo-backup/blob/main/README.ja.md): Android スマホの写真を USB で PC にコピーして検証

## 協力する

プリンターの機種、用紙、Windows のバージョン、`-Simulate` の表示内容を添えて [issue](../../issues) を作成してください。個人的な写真は投稿しないでください。

質問やアイデアは [Discussions](../../discussions) へどうぞ。

## ライセンス

[PolyForm Noncommercial 1.0.0](LICENSE)。ご自身が有償で請け負う写真や動画の仕事も含め、無料で使えます。販売、サービスとしての提供、商用製品への組み込みを希望する場合は、事前に [issue](../../issues) でお問い合わせください。Epson、Brother、Microsoft とは関係のない独立したプロジェクトです。自己責任でご使用ください。

バナーの写真 2 点（[メイン写真](https://pixabay.com/photos/photos-wall-art-prints-wall-8010156/)、[親指を立てた手](https://pixabay.com/photos/hand-finger-like-arm-thumbs-up-5983039/)）は Pixabay のもので、[Pixabay コンテンツライセンス](https://pixabay.com/service/license-summary/)が適用されます。ウィンドウ内のサンプル写真も Pixabay のものです。
