# Windows에서 여러 사진을 한 페이지에 인쇄: 가볍게, 여백 없이, 미리 보기로 확인

![인쇄한 사진을 두 손으로 들고 있는 모습과 Print Photos 제목](images/banner.png)

[English](README.md) · [中文](README.zh-CN.md) · [हिन्दी](README.hi.md) · [Español](README.es.md) · [العربية](README.ar.md) · [Français](README.fr.md) · [日本語](README.ja.md) · **한국어** · [Română](README.ro.md)

**가볍습니다. 1초 만에 열립니다. 사진을 끌어다 놓고, 용지를 확인하고, 인쇄하세요.**

Photo Print는 여러 사진을 용지 한 장에 배치해 지금 쓰는 프린터로 인쇄하는 작은 Windows 도구입니다. 한 장에 2장 또는 4장을 넣거나, 10 × 15cm(4 × 6인치) 같은 실제 크기로 재단선과 함께 인쇄할 수 있습니다. 인쇄하기 전에 용지 전체를 미리 볼 수 있습니다. 스티커나 템플릿, 계정이 없고 설치할 것도 없습니다. 사진은 PC에 그대로 남아 있으며 절대 수정되지 않습니다. 전체 다운로드 크기는 0.6 MB입니다.

<p align="center">
<a href="../../archive/refs/heads/main.zip"><img src="https://img.shields.io/badge/Download_for_Windows_%28ZIP%29-A8327D?style=for-the-badge&logo=windows&logoColor=white" alt="Download for Windows (ZIP)" height="46"></a>
&nbsp;
<a href="https://buy.stripe.com/5kQ8wQ01hbys7MVbGQ5wI01"><img src="https://img.shields.io/badge/Leave_a_tip-635BFF?style=for-the-badge&logo=stripe&logoColor=white" alt="팁 보내기" height="46"></a>
</p>

**이 도구를 고르는 이유**

- **실제 크기**: A4 한 장에 4 × 6인치 사진 두 장, 자를 위치 표시 포함
- **사진별 장수**: 예를 들어 첫 번째 3장, 두 번째 1장을 한 번에 인쇄
- **무료, 직접 맡은 유료 사진 작업에도 사용 가능**: 설치도 계정도 필요 없음

> [!NOTE]
> **초기 버전(0.1)이며 테스트가 아직 끝나지 않았습니다.** 정상적으로 작동할 것으로 보이지만 실제 크기는 아직 종이에서 재 보지 않았습니다. 많이 인쇄하기 전에 한 장만 먼저 인쇄해 색상, 가장자리, 크기를 확인하세요.

![창 화면: 왼쪽에 사진, 가운데에 10 × 15cm 사진 두 장과 재단선이 있는 용지, 오른쪽에 설정](images/window.png)

## 테스트한 환경

| 환경 | 결과 |
|---|---|
| Epson L8050(Wi-Fi), Windows 11 | 제작자가 A4 광택지에 여백 없이 인쇄했습니다. 이 용지에서는 원래 색이 너무 붉었고, 강도 85%가 알맞았습니다. 드라이버는 용지 크기 7종을 모두 지원합니다. |
| 실제 크기(10 × 15cm, 35 × 45mm 등) | 프린터로 보내는 파일에서는 정확합니다. **아직 종이에서 재 보지는 않았습니다.** |
| Brother HL-1210W와 Microsoft Print to PDF, Windows 11 | 자동 검사만 했습니다: 장수, 용지 크기, 드라이버가 받아들이는 옵션 |
| JPG, PNG, WebP, AVIF, GIF, BMP, TIFF, PDF, 확장자가 잘못된 파일 | 파일을 열어 프린터로 보내는 페이지와 비교했습니다 |
| HEIC | 테스트하지 않음 |
| 다른 프린터 | 테스트하지 않음. 용지와 옵션 목록은 사용 중인 프린터의 드라이버에서 가져옵니다. |
| Windows 10 | 테스트하지 않음 |

## 하는 일

| 단계 | 설명 |
|---|---|
| 사진과 PDF 열기 | 확장자가 아니라 파일 내용을 보고 구분합니다. PDF는 모든 페이지를 추가합니다. 원본 파일은 변환하거나 수정하지 않습니다. |
| 배치 | 용지 전체, 한 장에 2장 또는 4장, 실제 크기: 10 × 15cm(4 × 6인치), 13 × 18cm(5 × 7인치), 9 × 13cm(3.5 × 5인치), 증명사진 35 × 45mm, 51 × 51mm(2 × 2인치) |
| 자를 위치 표시 | 실제 크기를 고르면 사진 둘레의 짧은 선이 자를 위치를 알려 줍니다 |
| 맞춤 | **Fill**은 들어가지 않는 부분을 잘라냅니다. 사진을 끌어서 남길 부분을 고르세요. **Whole photo**는 아무것도 자르지 않고 흰 여백을 남깁니다. |
| 장수 지정 | 사진마다 아래에 **−** 버튼과 **+** 버튼이 있습니다. 예를 들어 첫 번째는 3장, 두 번째는 1장으로 정할 수 있습니다 |
| 색상 낮추기 | 용지 때문에 색이 너무 진하게 나오면 **Strength**를 100%보다 낮춰 보세요 |
| 프린터 확인 | 고른 용지에 여백 없이 인쇄할 수 없으면 인쇄하기 전에 알려 줍니다 |
| 경고 | 용지에 비해 사진이 작아 흐릿할 수 있으면 알려 줍니다 |
| 설정 기억 | 다음에도 같은 프린터, 용지, 배치로 시작합니다 |

용지 크기: A4, Letter, A5, 10 × 15cm(4 × 6인치), 13 × 18cm(5 × 7인치), 20 × 25cm(8 × 10인치), 9 × 13cm(3.5 × 5인치). 사용 중인 프린터가 지원하는 크기만 표시됩니다.

## 필요한 것

| 항목 | 필수 여부 | 구하는 방법 |
|---|---|---|
| Windows 10 또는 11 | 필수 | Windows 11에서 테스트함 |
| Windows PowerShell 5.1 | 필수 | Windows에 포함 |
| Windows에 설치된 프린터와 전용 드라이버 | 필수 | 프린터 제조사 웹사이트에서 받을 수 있습니다. 여백 없는 인쇄와 사진 용지는 드라이버가 지원할 때만 나타납니다. |
| HEIC, AVIF, WebP 지원 | 선택 | 이미 들어 있는 PC가 많습니다. 파일이 열리지 않으면 Microsoft Store에서 무엇을 설치할지 알려 줍니다: "HEIF Image Extensions", "AV1 Video Extension", "WebP Image Extensions". |
| 인터넷 연결 | 다운로드할 때만 | |

## 빠른 시작

![네 단계: Start.bat 열기, 사진 추가, 용지 선택, 인쇄](images/steps.png)

1. ZIP 전체의 압축을 푸세요. 압축 파일 안에서 바로 실행하지 마세요.
2. **Start.bat**을 여세요. 인터넷에서 받은 파일이라 Windows가 경고를 표시할 수 있습니다.
3. 사진을 창으로 끌어다 놓거나 **+ Add files**를 누르세요. 폴더와 PDF도 됩니다.
4. 용지, 용지 종류, 사진 크기를 고르세요.
5. 용지 미리 보기를 확인한 뒤 **Print**를 누르세요.

**마우스 오른쪽 버튼으로 사진을 열려면:** **Add to Send To.bat**을 한 번 실행하세요. 그런 다음 Windows에서 사진을 선택하고 마우스 오른쪽 버튼을 눌러 **추가 옵션 표시**, **보내기**, **Photo Print**를 차례로 고르세요. 메뉴에서 없애려면 아래 예시처럼 `photo-print.ps1 -SendTo off`를 실행하세요.

창은 영어로 표시되며, Windows가 루마니아어이면 루마니아어로 표시됩니다.

## 명령줄

```powershell
git clone https://github.com/johhhnny-sins/photo-print-windows
cd photo-print-windows
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -List
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper 4x6 -Simulate
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -Size 4x6
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -PerPage 4 -Copies 2
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -SendTo off
```

첫 번째 인수는 사진, PDF, 사진 폴더 또는 `"C:\Photos\*.jpg"` 같은 패턴입니다. 여러 개를 함께 쓸 수 있습니다.

- `-Simulate`: 용지, 장수, 경고를 보여 주고 인쇄는 하지 않습니다
- `-List`: 프린터 목록과 그중 한 대의 용지, 종류, 품질을 보여 줍니다
- `-Printer`: 프린터 이름의 일부. 생략하면 기본 프린터를 씁니다.
- `-Paper`: `A4`, `Letter`, `A5`, `4x6` 또는 `10x15`, `5x7` 또는 `13x18`, `8x10` 또는 `20x25`, `3.5x5` 또는 `9x13`
- `-Type`, `-Quality`: `-List`에 나온 이름의 일부. 생략하면 프린터의 기본 설정을 씁니다.
- `-PerPage`: `1`, `2` 또는 `4`. `-Copies`: `1`부터 `99`까지.
- `-Size`: 재단선이 있는 실제 크기: `4x6` 또는 `10x15`, `5x7` 또는 `13x18`, `3.5x5` 또는 `9x13`, `35x45`, `2x2` 또는 `51x51`. 용지마다 들어가는 만큼 배치합니다. 마지막 두 가지는 증명사진 크기이며 사진마다 최대 8장씩 인쇄합니다.
- `-Color`: 색상 강도(퍼센트), `50`부터 `100`까지
- `-Whole`: 사진을 자르지 않습니다. `-Margins`: 여백 없는 인쇄 대신 흰 여백을 둡니다.
- `-Window`: 바로 인쇄하지 않고 해당 사진을 창에서 엽니다

## Claude Code, Codex 등 AI 명령줄 도구와 함께 사용

[`AGENTS.md`](AGENTS.md)에 AI가 안전하게 인쇄하는 방법이 적혀 있습니다. Codex는 자동으로 읽고, Claude Code는 `CLAUDE.md`를 통해 불러옵니다. 다른 도구에서는 먼저 `AGENTS.md`를 읽으라고 하세요.

> AGENTS.md를 읽어 줘. C:\Photos\Trip에 있는 사진을 4x6 용지에 인쇄하고 싶어. 시뮬레이션을 실행해서 결과를 설명하고, 인쇄하기 전에 먼저 나에게 물어봐.

## 얼마나 빨리 열리나요?

| 도구 | 창이 나타날 때까지 걸린 시간 |
|---|---|
| **Photo Print** | **0.99초** |
| Epson Photo+ 4.0.4.0 | 6.44초 |

Photo Print는 Epson Photo+보다 6.5배 빨리 열립니다. 2026년 12월 30일에 번갈아 5번씩 실행한 중앙값입니다(Windows 11, AMD Ryzen 5 5600X, 메모리 32 GB). 용지가 나오는 속도는 프린터에 따라 다릅니다.

## 얼마나 작나요?

| 도구 | 크기 | 측정한 대상 |
|---|---|---|
| **Photo Print** | **0.6 MB** | ZIP 전체. 프로그램 자체는 53 KB짜리 텍스트 파일 하나입니다. |
| IrfanView 4.76 (64-bit) | 4.5 MB | 설치 프로그램 |
| FastStone Image Viewer 8.5 | 12.5 MB | 설치 프로그램 |
| Epson Photo+ 4.0.4.0 | 54 MB | 설치된 폴더, 파일 1,035개 |

2026년 12월 30일에 측정했습니다. 다른 도구는 기능도 더 많습니다. IrfanView와 FastStone은 이미지 뷰어이고, Photo+에는 템플릿과 디스크 인쇄가 있습니다. Photo Print는 Windows 시작 때 실행되지 않으며 백그라운드에 아무것도 남기지 않습니다.

## 다른 도구

| 도구 | 이런 경우에 더 좋습니다 |
|---|---|
| Windows 기본 기능(사진 선택, 마우스 오른쪽 버튼, **인쇄**) | 내려받지 않고 빠르게 인쇄할 때(한 페이지에 여러 장도 가능) |
| [Epson Photo+](https://www.epson.eu/en_EU/faq/KA-01495/contents) | 템플릿, 스티커, 콜라주가 필요하거나 Epson 프린터로 디스크나 카드에 인쇄할 때 |

## 자주 묻는 질문

**Windows에서 한 페이지에 사진 2장이나 4장을 인쇄하려면?** **Start.bat**을 열고 사진을 끌어다 놓은 다음, **Photo size**에서 **2 per sheet** 또는 **4 per sheet**를 고르고 **Print**를 누르세요.

**A4나 Letter 용지에 4 × 6 사진을 인쇄하려면?** 용지로 A4나 Letter를 고르고 **Photo size**에서 **10 × 15 cm (4 × 6 in)** 항목을 선택하세요. 용지 한 장에 두 장이 들어가고 재단선이 표시됩니다. 여백 없는 인쇄는 사진을 확대하기 때문에 실제 크기에서는 꺼집니다.

**여권 사진이나 증명사진을 인쇄할 수 있나요?** 35 × 45mm 또는 51 × 51mm(2 × 2인치) 크기로 인쇄할 수 있습니다. 얼굴 크기나 배경 같은 규정은 나라마다 다르며, 이 도구가 확인하지는 않습니다.

**여백 없이 인쇄한 사진의 가장자리가 조금 잘리는 이유는?** 흰 선이 남지 않도록 사진을 살짝 확대하는 드라이버가 많습니다. 가장자리가 중요하면 **Whole photo**를 쓰거나 **Borderless**를 끄세요.

**사진 일부가 잘립니다.** 용지와 사진의 비율이 다르기 때문입니다. 용지 위에서 사진을 끌어 남길 부분을 고르거나, **Whole photo**를 선택해 전체를 남기세요.

**WebP나 HEIC 파일도 인쇄할 수 있나요?** 네, Windows에서 열 수 있는 파일이면 됩니다. 미리 변환할 필요가 없습니다.

**SVG, TGA, Word 파일이 열리지 않습니다.** 먼저 JPG, PNG 또는 PDF로 저장하세요.

**여백 없음 옵션이 흐리게 표시되거나 프린터가 지원하지 않는다고 나옵니다.** 프린터 드라이버에 따른 제한입니다. Windows가 자동으로 추가한 드라이버 대신 제조사 드라이버를 설치하거나 다른 용지를 고르세요.

**사진이 인터넷에 업로드되나요?** 아니요. 코드는 인터넷에 연결하지 않고 사진을 읽기만 합니다.

**인쇄하는 동안 창이 응답하지 않습니다.** 장수가 많으면 모두 프린터로 보낼 때까지 기다립니다. 창을 닫지 마세요.

## 다른 무료 도구

- [SD Archive](https://github.com/johhhnny-sins/sd-archive/blob/main/README.ko.md): SD 카드를 두 드라이브에 복사하고 모든 파일을 검증
- [Wedding Auto Exposure](https://github.com/johhhnny-sins/lightroom-wedding-auto-exposure/blob/main/README.ko.md): Lightroom Classic에서 노출과 화이트 밸런스를 일괄 보정, 내 편집에서 학습
- [Photo Archive Shrinker](https://github.com/johhhnny-sins/photo-archive-shrinker/blob/main/README.ko.md): 납품한 JPG 사진을 약 3분의 1 크기로 축소, 되돌리기 가능
- [Android Photo Backup](https://github.com/johhhnny-sins/android-photo-backup/blob/main/README.ko.md): Android 휴대폰 사진을 USB로 PC에 복사하고 검증

## 기여하기

프린터 모델, 용지, Windows 버전, `-Simulate` 결과를 적어 [issue](../../issues)를 열어 주세요. 개인 사진은 올리지 마세요.

질문이나 아이디어는 [Discussions](../../discussions)에 남겨 주세요.

## 라이선스

[PolyForm Noncommercial 1.0.0](LICENSE). 직접 맡은 유료 사진·영상 작업을 포함해 무료로 쓸 수 있습니다. 판매하거나 서비스로 제공하거나 상용 제품에 넣으려면 먼저 [issue](../../issues)로 문의하세요. Epson, Brother, Microsoft와(과) 관련 없는 독립 프로젝트입니다. 사용에 따른 책임은 사용자에게 있습니다.

배너에 쓰인 사진 두 장([메인 사진](https://pixabay.com/photos/photos-wall-art-prints-wall-8010156/), [엄지를 든 손](https://pixabay.com/photos/hand-finger-like-arm-thumbs-up-5983039/))은 Pixabay에서 가져왔으며 [Pixabay 콘텐츠 라이선스](https://pixabay.com/service/license-summary/)가 적용됩니다. 창 화면의 예시 사진도 Pixabay에서 가져왔습니다.
