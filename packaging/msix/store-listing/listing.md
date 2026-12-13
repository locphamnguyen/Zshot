# Zshot Screen Capture — Microsoft Store listing (draft)

Tên hiển thị / Display name: **Zshot Screen Capture** (tên «Zshot» đã có người giữ)
Danh mục / Category: Productivity › (hoặc Utilities & tools)
Giá / Price: Free · Độ tuổi / Age rating: 3+ (IARC questionnaire: no user
interaction, no shared location, no purchases)
Chính sách quyền riêng tư / Privacy policy URL (đề xuất, chưa đăng):
`https://github.com/locphamnguyen/Zshot/blob/main/packaging/msix/store-listing/privacy-policy.md`
(hoặc chép sang `https://zopen.vn/zshot/privacy`)
Website: https://github.com/locphamnguyen/Zshot
Hỗ trợ / Support contact: locnt@locnguyendata.com

## Capabilities (khai báo trong gói)

| Capability | Lý do / Why |
|---|---|
| `runFullTrust` (restricted) | Ứng dụng Win32 (Qt) đóng gói MSIX: cần chụp toàn màn hình, phím tắt toàn cục, biểu tượng khay. / Win32 (Qt) desktop app packaged as MSIX: full-screen capture, global hotkey, tray icon. |

Không khai báo internetClient, webcam, micro, vị trí, danh bạ… (ứng dụng full
trust đã có mạng cho lệnh ping phiên bản). Extensions: `windows.startupTask`
(tắt mặc định, người dùng bật trong Cài đặt › Ứng dụng › Khởi động),
`windows.appExecutionAlias` (`zshot.exe` trong dòng lệnh).

Giải thích cho runFullTrust khi nộp (Partner Center hỏi):
> Zshot is a Win32 desktop application (Qt) converted with the MSIX packaging
> tool chain. It needs full trust to capture the whole screen across monitors,
> register a global keyboard shortcut (Print Screen) and show a notification
> area icon.

## Tiếng Việt

**Mô tả ngắn:** Chụp màn hình, ghi chú và làm đẹp ảnh chụp chỉ trong vài giây.

**Mô tả:**
Zshot Screen Capture giúp bạn chụp một vùng màn hình, ghi chú ngay trên ảnh và
chia sẻ trong vài giây.

• Chọn vùng chụp bằng chuột, chỉnh lại bằng tay cầm hoặc phím mũi tên.
• Công cụ ghi chú: khung, mũi tên, đường thẳng, bút, vòng tròn, bút đánh dấu,
  chữ, số thứ tự, làm mờ/pixel hoá thông tin nhạy cảm.
• Nét vẽ mặc định mảnh (2 px), đổi nhanh bằng con lăn chuột.
• Làm đẹp ảnh: đặt ảnh chụp lên nền chuyển sắc, màu hoặc ảnh, bo góc, đổ bóng,
  chọn tỉ lệ khung (1:1, 16:9, 9:16…) cho mạng xã hội và tài liệu.
• Sao chép vào clipboard, lưu tệp, ghim ảnh nổi trên màn hình.
• Phím tắt tuỳ chỉnh, chạy nền ở khay hệ thống, giao diện tiếng Việt và tiếng Anh.
• Ảnh chụp ở lại trên máy bạn — không tải lên đâu cả.

Zshot là phần mềm tự do, phát triển từ Flameshot (© Flameshot Contributors),
phát hành theo giấy phép GNU GPL phiên bản 3 trở lên. Mã nguồn đầy đủ:
https://github.com/locphamnguyen/Zshot

**Tính năng nổi bật (Product features, tối đa 20):**
- Chụp vùng màn hình bằng một phím tắt
- Khung, mũi tên, bút, chữ, số thứ tự, đánh dấu
- Làm mờ thông tin nhạy cảm
- Nền làm đẹp ảnh chụp với bo góc và đổ bóng
- Sao chép, lưu, ghim ảnh nổi
- Giao diện tiếng Việt

**Từ khoá (Search terms, tối đa 7):** chụp màn hình, screenshot, ghi chú ảnh,
snipping, screen capture, annotate, Zshot

**Ghi chú phiên bản:** Nét vẽ mặc định mảnh hơn (2 px). Bản đầu tiên trên
Microsoft Store.

## English

**Short description:** Capture, annotate and beautify screenshots in seconds.

**Description:**
Zshot Screen Capture lets you grab any part of your screen, annotate it right
away and share it in seconds.

• Select an area with the mouse, fine-tune it with handles or arrow keys.
• Annotation tools: box, arrow, line, pen, circle, highlighter, text, numbered
  steps, blur/pixelate sensitive details.
• Thin 2 px strokes by default; change the size with the mouse wheel.
• Beautify: place the capture on a gradient, colour or image background with
  rounded corners, shadow and aspect ratios (1:1, 16:9, 9:16…) for social media
  and documents.
• Copy to clipboard, save to file, pin a floating screenshot on screen.
• Custom shortcuts, runs in the notification area, Vietnamese and English UI.
• Your screenshots stay on your PC — nothing is uploaded.

Zshot is free software based on Flameshot (© Flameshot Contributors), released
under the GNU GPL version 3 or later. Full source code:
https://github.com/locphamnguyen/Zshot

**Product features:**
- Capture a screen area with one shortcut
- Box, arrow, pen, text, numbered steps, highlighter
- Blur sensitive information
- Beautiful backgrounds with rounded corners and shadow
- Copy, save or pin screenshots
- Vietnamese and English interface

**Search terms:** screenshot, screen capture, snipping tool, annotate, markup,
print screen, Zshot

**What's new:** Thinner default strokes (2 px). First Microsoft Store release.

## Ảnh chụp / Screenshots (1920×1080, chụp bằng chính Zshot)

`screenshots/vi/` và `screenshots/en/`:
1. Chọn vùng chụp / Select an area
2. Ghi chú: khung 2 px, mũi tên, đánh dấu, số thứ tự / Annotate
3. Làm đẹp ảnh với nền / Background editor
4. Cài đặt / Settings

Nền là trang báo cáo dựng sẵn, không có dữ liệu thật.
