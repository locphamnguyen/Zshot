# Zshot Screen Capture — hồ sơ Microsoft Store / Microsoft Store listing

Bản cho phiên bản 1.1.3.0. Marketing nộp trên Partner Center; tệp này chỉ là
nội dung để chép vào. / Content for the 1.1.3.0 submission; Marketing submits it
in Partner Center.

## Định danh / Product identity

| Trường / Field | Giá trị / Value |
|---|---|
| Store ID | `9P943VXML901` |
| Package/Identity/Name | `Zprofile.ZshotScreenCapture` |
| Package/Identity/Publisher | `CN=8E590A36-76A2-4A60-B044-DCBB2576729F` |
| Package/Properties/PublisherDisplayName | `Zprofile` |
| Package Family Name | `Zprofile.ZshotScreenCapture_v5h70wkd8ymxr` |
| Tên hiển thị / Display name | **Zshot Screen Capture** |

Các giá trị này nằm trong `packaging/msix/store-identity.json`; gói
`Zshot_1.1.3.0_x64.msixupload` (đính trong GitHub Release v1.1.3) đã dựng với
chúng. Gói Store không tự ký: Microsoft ký khi phát hành.

## Thông tin chung / Properties

| | Tiếng Việt | English |
|---|---|---|
| Danh mục / Category | Năng suất (Productivity) | Productivity |
| Danh mục phụ (nếu được chọn) / Secondary | Ảnh & video (Photo & video) | Photo & video |
| Giá / Price | Miễn phí | Free |
| Độ tuổi / Age rating | 3+ (mọi lứa tuổi) | 3+ (IARC: everyone) |
| Chính sách quyền riêng tư / Privacy policy | https://github.com/locphamnguyen/Zshot/blob/main/packaging/msix/store-listing/privacy-policy.md | (same) |
| Website | https://github.com/locphamnguyen/Zshot | (same) |
| Hỗ trợ / Support | https://github.com/locphamnguyen/Zshot/issues | (same) |

Bảng hỏi IARC (độ tuổi) — trả lời «Không» cho tất cả: không bạo lực, không nội
dung người lớn, không cho người dùng trò chuyện hay chia sẻ nội dung với nhau,
không chia sẻ vị trí, không mua trong ứng dụng, không quảng cáo. Ứng dụng là
công cụ (Utility/Productivity), không phải trò chơi.
/ IARC questionnaire: answer "No" to everything — no violence, no mature
content, no user-to-user interaction or content sharing, no location sharing,
no in-app purchases, no ads. The app is a utility, not a game.

Thiết bị / Device families: Windows 10/11 desktop, x64.
Hệ thống tối thiểu / Minimum OS: Windows 10 1809 (build 17763).
RAM: tối thiểu 2 GB, khuyến nghị 4 GB / Memory: minimum 2 GB, recommended 4 GB.

Câu hỏi «Ứng dụng có truy cập, thu thập hay gửi thông tin cá nhân không?» —
trả lời **Yes**: ứng dụng gửi lệnh kiểm tra phiên bản kèm mã cài đặt ngẫu nhiên
(`instanceId`) và số phiên bản; vì vậy bắt buộc có privacy policy URL (đã có ở
bảng trên). / "Does your product access, collect or transmit personal
information?" — answer **Yes**: the app sends a version check with a random
install id (`instanceId`) and the version number, so the privacy policy URL
above is required.

## Khả năng của gói / Package capabilities

Gói chỉ khai báo **một** capability: `runFullTrust` (restricted). Không khai
báo webcam, micro, vị trí, danh bạ hay quyền nào khác.
Extensions: `windows.startupTask` (tắt mặc định, người dùng tự bật),
`windows.appExecutionAlias` (`zshot.exe` trong dòng lệnh).

### Giải trình runFullTrust / Restricted capability justification

Ô giải trình restricted capability trên Partner Center nhận **tối đa 500 ký
tự**. Dán nguyên đoạn dưới (473 ký tự, đủ 4 lý do); nếu sửa thì đếm lại cho
dưới 500. / The Partner Center box takes at most 500 characters; this text is
473.

```text
Zshot is a Win32 (Qt) screen capture app packaged as MSIX, so it needs runFullTrust to: 1) capture the whole desktop on all monitors, not only its own window; 2) register a system-wide shortcut (Print Screen) that works while other apps have focus; 3) run in the background with a notification area (tray) icon; 4) show a full-screen, top-most overlay on every monitor to select and annotate. Screenshots stay on the PC; the only network call is an anonymous version check.
```

### Ghi chú cho người duyệt / Notes for certification

Ô «Notes for certification» không bị giới hạn 500 ký tự như trên; dán bản đầy
đủ dưới đây:

> Zshot Screen Capture is a Win32 desktop application (Qt 6, C++) packaged with
> MSIX, so it declares runFullTrust. A screen capture tool cannot work inside
> the app container because it must:
>
> 1. Capture the whole desktop across all monitors (not only its own window) —
>    the user selects any area of any screen.
> 2. Register a system-wide keyboard shortcut (Print Screen by default) so a
>    capture can start while another application has focus.
> 3. Keep an icon in the notification area (system tray) and run in the
>    background, so the shortcut is always available.
> 4. Show a full-screen, top-most overlay on every monitor to select the area
>    and annotate it.
>
> Screenshots stay on the user's PC: they are copied to the clipboard or saved
> to a folder the user chooses. Nothing is uploaded. The only network call is
> an anonymous version check (random install id + version number) described in
> the privacy policy.
>
> How to test: start Zshot from the Start menu (a tray icon appears), press
> Print Screen or click the tray icon, drag to select an area, draw with the
> toolbar, then press Ctrl+C to copy or Ctrl+S to save. Settings: right-click
> the tray icon > Configuration. No account or sign-in is needed.

Bản tiếng Việt (để anh Lộc/Marketing đọc, không cần dán):
Zshot là ứng dụng Win32 (Qt) đóng gói MSIX nên cần runFullTrust. Ứng dụng chụp
màn hình phải: (1) chụp toàn bộ màn hình trên mọi màn hình, không chỉ cửa sổ của
nó; (2) đăng ký phím tắt toàn hệ thống (mặc định Print Screen) để chụp khi đang
dùng ứng dụng khác; (3) chạy nền với biểu tượng ở khay hệ thống; (4) phủ lớp
chọn vùng toàn màn hình lên trên mọi cửa sổ. Ảnh chụp ở lại trên máy; chỉ có
lệnh kiểm tra phiên bản ẩn danh như chính sách quyền riêng tư đã nêu.

## Tiếng Việt

**Mô tả ngắn** (≤ 100 ký tự)**:**
Chụp màn hình, ghi chú và làm đẹp ảnh chụp chỉ trong vài giây.

**Mô tả:**

Zshot Screen Capture giúp bạn chụp một vùng màn hình, ghi chú ngay trên ảnh và
gửi đi trong vài giây — hợp cho hướng dẫn sử dụng, báo lỗi, tài liệu, bài đăng.

• Bấm Print Screen, kéo chuột chọn vùng; chỉnh lại bằng tay cầm hoặc phím mũi
  tên. Chụp được trên nhiều màn hình.
• Công cụ ghi chú: khung, mũi tên, đường thẳng, bút, vòng tròn, bút đánh dấu,
  chữ, số thứ tự, làm mờ hoặc pixel hoá thông tin nhạy cảm.
• Nét vẽ mặc định mảnh (2 px), đổi độ dày nhanh bằng con lăn chuột.
• Làm đẹp ảnh: đặt ảnh chụp lên nền chuyển sắc, màu đơn hoặc ảnh; bo góc, đổ
  bóng, chọn tỉ lệ khung 1:1, 4:5, 16:9, 9:16… cho mạng xã hội và tài liệu.
• Sao chép vào clipboard, lưu tệp PNG/JPG, ghim ảnh nổi trên màn hình để đối
  chiếu.
• Phím tắt tuỳ chỉnh, chạy nền ở khay hệ thống, giao diện tiếng Việt và tiếng
  Anh.
• Ảnh chụp ở lại trên máy bạn — không tải lên đâu cả, không cần tài khoản.

Zshot là phần mềm tự do, phát triển từ Flameshot (© Flameshot Contributors),
phát hành theo giấy phép GNU GPL phiên bản 3 trở lên. Mã nguồn đầy đủ:
https://github.com/locphamnguyen/Zshot

**Tính năng nổi bật (Product features, tối đa 20, mỗi dòng ≤ 200 ký tự):**
- Chụp vùng màn hình bằng một phím tắt
- Chụp trên nhiều màn hình
- Khung, mũi tên, bút, chữ, số thứ tự, bút đánh dấu
- Làm mờ hoặc pixel hoá thông tin nhạy cảm
- Nền làm đẹp ảnh chụp với bo góc, đổ bóng và tỉ lệ khung
- Sao chép, lưu tệp, ghim ảnh nổi trên màn hình
- Phím tắt tuỳ chỉnh, chạy nền ở khay hệ thống
- Giao diện tiếng Việt và tiếng Anh
- Ảnh ở lại trên máy, không cần tài khoản

**Từ khoá (Search terms, tối đa 7):** chụp màn hình, screenshot, ghi chú ảnh,
screen capture, annotate, print screen, Zshot

**Ghi chú phiên bản 1.1.3:**
- Nét ghi chú mặc định mảnh hơn: 2 px.
- Sửa lỗi nền làm đẹp bị lặp 2×2 trên màn hình độ phân giải cao.
- Chụp bằng dòng lệnh chọn đúng màn hình; tiếng Việt đầy đủ; bảng trợ giúp
  không che vùng đang chọn.
- Bản đầu tiên trên Microsoft Store.

**Bản quyền / Copyright:** © 2026 Zprofile. Dựa trên Flameshot © Flameshot
Contributors. GPLv3.

## English

**Short description** (≤ 100 characters)**:**
Capture, annotate and beautify screenshots in seconds.

**Description:**

Zshot Screen Capture lets you grab any part of your screen, annotate it right
away and share it in seconds — great for how-to guides, bug reports, documents
and posts.

• Press Print Screen and drag to select an area; fine-tune it with handles or
  arrow keys. Works across multiple monitors.
• Annotation tools: box, arrow, line, pen, circle, highlighter, text, numbered
  steps, blur or pixelate sensitive details.
• Thin 2 px strokes by default; change the size with the mouse wheel.
• Beautify: place the capture on a gradient, solid colour or image background
  with rounded corners, shadow and aspect ratios (1:1, 4:5, 16:9, 9:16…) for
  social media and documents.
• Copy to the clipboard, save as PNG/JPG, or pin a floating screenshot on
  screen for reference.
• Custom shortcuts, runs in the notification area, Vietnamese and English
  interface.
• Your screenshots stay on your PC — nothing is uploaded, no account needed.

Zshot is free software based on Flameshot (© Flameshot Contributors), released
under the GNU GPL version 3 or later. Full source code:
https://github.com/locphamnguyen/Zshot

**Product features:**
- Capture a screen area with one shortcut
- Works across multiple monitors
- Box, arrow, pen, text, numbered steps, highlighter
- Blur or pixelate sensitive information
- Beautiful backgrounds with rounded corners, shadow and aspect ratios
- Copy, save or pin screenshots on screen
- Custom shortcuts, runs in the notification area
- Vietnamese and English interface
- Screenshots stay on your PC, no account needed

**Search terms:** screenshot, screen capture, screen clip, annotate, markup,
print screen, Zshot

**What's new in 1.1.3:**
- Thinner default annotation strokes: 2 px.
- Fixed the beautify background repeating 2×2 on high-DPI screens.
- Command-line capture picks the right monitor; complete Vietnamese
  translation; the help panel no longer covers the selected area.
- First Microsoft Store release.

**Copyright:** © 2026 Zprofile. Based on Flameshot © Flameshot Contributors.
GPLv3.

## Bản 1.1.4 / Version 1.1.4

Gói: `Zshot_1.1.4.0_x64.msixupload` trong GitHub Release v1.1.4. Chưa nộp; các
mục khác của hồ sơ giữ như bản 1.1.3. / Package in GitHub Release v1.1.4, not
submitted yet; the rest of this listing stays as for 1.1.3.

**What's new in 1.1.4:**
- Zshot now starts in the language of your computer; a language you picked in
  Settings is kept. Change it any time in Settings > Interface.
- New languages: Hindi and Filipino.
- Complete translations: Spanish, German, French, Indonesian, Brazilian
  Portuguese and Simplified Chinese.
- Standard buttons such as OK and Cancel follow the same language.

**Ghi chú phiên bản 1.1.4:**
- Zshot tự dùng ngôn ngữ của máy; ngôn ngữ bạn đã chọn trong Cài đặt được giữ
  nguyên. Đổi lại trong Cài đặt > Giao diện.
- Thêm tiếng Hindi và tiếng Filipino.
- Dịch đủ tiếng Tây Ban Nha, Đức, Pháp, Indonesia, Bồ Đào Nha (Brazil) và
  Trung giản thể.
- Các nút như OK, Hủy hiện cùng ngôn ngữ.

Khi nộp 1.1.4 / When submitting 1.1.4:
- Gói khai báo 10 ngôn ngữ (vi-VN, en-US và 8 ngôn ngữ ở mục dưới), nên
  Partner Center có thể tự thêm trang listing cho chúng. / The package declares
  these 10 languages.
- listing-hi-IN.md và listing-fil-PH.md: dùng câu thay về giao diện Hindi /
  Filipino ở cuối mỗi tệp.
- Mô tả tiếng Anh và tiếng Việt: thay «Vietnamese and English interface» bằng
  «interface in 10 languages, including English and Vietnamese»; «giao diện
  tiếng Việt và tiếng Anh» bằng «giao diện 10 ngôn ngữ, có tiếng Việt và tiếng
  Anh».

## Các ngôn ngữ khác / Other languages

Mỗi ngôn ngữ một tệp, cùng cấu trúc với hai mục trên (mô tả ngắn, mô tả, tính
năng, từ khoá, What's new, bản quyền, chú thích ảnh). Tên sản phẩm giữ nguyên
**Zshot Screen Capture**. Từ khoá không dùng tên sản phẩm của Microsoft.
/ One file per language, same sections as above; product name unchanged.

| Ngôn ngữ / Language | Partner Center | Tệp / File |
|---|---|---|
| Deutsch | `de-DE` | [listing-de-DE.md](listing-de-DE.md) |
| Español (México) | `es-MX` | [listing-es-MX.md](listing-es-MX.md) |
| Filipino | `fil-PH` | [listing-fil-PH.md](listing-fil-PH.md) |
| Français | `fr-FR` | [listing-fr-FR.md](listing-fr-FR.md) |
| हिन्दी (Hindi) | `hi-IN` | [listing-hi-IN.md](listing-hi-IN.md) |
| Bahasa Indonesia | `id-ID` | [listing-id-ID.md](listing-id-ID.md) |
| Português (Brasil) | `pt-BR` | [listing-pt-BR.md](listing-pt-BR.md) |
| 简体中文 | `zh-CN` | [listing-zh-CN.md](listing-zh-CN.md) |

- **Ảnh chụp:** các trang này dùng lại 4 ảnh tiếng Anh `screenshots/en/`
  (không chụp riêng); chú thích ảnh đã dịch nằm cuối mỗi tệp.
  / These pages reuse the English screenshots.
- **Gói 1.1.3 không đổi:** `AppxManifest` của gói đang nộp chỉ khai báo
  `vi-VN` và `en-US`. Các ngôn ngữ trên thêm ở Partner Center > Store listings
  > «Manage additional languages» (ngôn ngữ listing không có trong gói), không
  cần dựng lại gói. / Add them in Partner Center as additional listing
  languages; the 1.1.3 package stays as is.
- **Giao diện trong gói 1.1.3:** de, es, fr, id, pt_BR, zh_CN có sẵn từ
  Flameshot nhưng phần chữ riêng của Zshot còn tiếng Anh; bản dịch đầy đủ và
  tiếng Hindi, Filipino vào từ bản sau 1.1.3. Vì thế listing hi-IN và fil-PH
  chỉ ghi giao diện tiếng Anh và tiếng Việt, có sẵn câu thay khi bản mới lên
  Store. Trong gói 1.1.3 giao diện mặc định là tiếng Việt; từ 1.1.4 Zshot theo
  ngôn ngữ của máy.

## Ảnh chụp / Screenshots

1920×1080 PNG, chụp trên Windows 10 (cửa sổ, khung viền và thanh tác vụ của
Windows) bằng Zshot 1.1.3 (`Zshot v1.1.3 (c63537fa)`, cùng commit với gói
MSIX). Nền là trang báo cáo dựng sẵn với số liệu mẫu mở trong cửa sổ Windows,
không có dữ liệu cá nhân hay dữ liệu khách hàng (đã kiểm từng ảnh; đường dẫn
lưu trong ảnh Cài đặt là `C:/Users/Public/Pictures`). Bộ ảnh cũ chụp trên
macOS bị Microsoft từ chối (10.1.1.3 Inaccurate Representation, 15/12/2026)
nên đã thay toàn bộ.
/ Captured on Windows 10 (Windows window frames and taskbar) with Zshot 1.1.3,
built from the same commit as the MSIX package, over a mock report page with
sample numbers; no personal or customer data. Replaces the earlier set taken
on macOS, which certification rejected under 10.1.1.3.

| # | Tiếng Việt (`screenshots/vi/`) | English (`screenshots/en/`) | Chú thích / Caption |
|---|---|---|---|
| 1 | `1-chon-vung.png` | `1-select-area.png` | Chọn vùng chụp / Select any area |
| 2 | `2-ghi-chu.png` | `2-annotate.png` | Ghi chú: khung, mũi tên, số thứ tự / Annotate with boxes, arrows, steps |
| 3 | `3-lam-dep-anh-nen.png` | `3-background.png` | Làm đẹp ảnh với nền / Beautify with backgrounds |
| 4 | `4-cai-dat.png` | `4-settings.png` | Cài đặt, tiếng Việt và tiếng Anh / Settings |

Logo cửa hàng / Store logo: Partner Center lấy từ gói (`Assets/StoreLogo`);
nếu cần ảnh vuông 300×300 thì xuất từ `data/img/app/flameshot.svg` (icon Zshot).

## Kiểm tra trước khi nộp / Before submitting

- Gói: `Zshot_1.1.3.0_x64.msixupload` từ
  https://github.com/locphamnguyen/Zshot/releases/tag/v1.1.3
- WACK (Windows App Certification Kit) cần PowerShell quản trị: xem
  `packaging/msix/run_wack.ps1` (anh Lộc tự chạy; Partner Center cũng tự chạy
  kiểm tra khi nộp).
- Giấy phép GPLv3 cho phép phát hành trên Store; mô tả đã ghi nguồn Flameshot
  và link mã nguồn.
