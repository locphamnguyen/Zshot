# Kiểm thử gói Microsoft Store Zshot 1.1.4 (17/12/2026)

Gói thử: `Zshot_1.1.4.0_x64.msixupload` của [bản phát hành v1.1.4](https://github.com/locphamnguyen/Zshot/releases/tag/v1.1.4),
nộp cho Zshot Screen Capture (Store ID 9P943VXML901, trên Store hiện là 1.1.3).

Máy thử: Windows 10 Pro 19045, giao diện Windows tiếng Anh (en-US), một màn hình 1920x1080.
Trên máy, Zshot 1.1.3 (bản MSI) vẫn đang chạy.

Cách thử: **không cài gói**. Tôi giải nén `.msixupload` → `.msix` → thư mục rồi chạy thẳng `bin\zshot.exe`.
Mọi lần chạy đều đặt `USERPROFILE`, `APPDATA`, `LOCALAPPDATA` sang một thư mục tạm,
nên bản 1.1.4 đọc và ghi `zshot.ini` riêng. Đã kiểm lại: tệp `%APPDATA%\zshot\zshot.ini` của máy không đổi
(thời điểm sửa vẫn như trước khi thử). Không tắt, không đụng bản 1.1.3; tiến trình nào tôi mở thì tôi dừng bằng PID.

## Kết quả

| # | Mục | Kết quả |
|---|-----|---------|
| 1 | Tải gói, so SHA-256 | **Đạt**: `c247d758…64df02a3`, khớp, 54.143.586 byte |
| 2 | Manifest: Identity, Publisher, Version, ngôn ngữ, capabilities | **Đạt** (chi tiết bên dưới) |
| 2b | Version > 1.1.3 | **Đạt**: 1.1.4.0 > 1.1.3.0; `zshot.exe` có FileVersion 1.1.4 |
| 2c | Kiểm tĩnh gói (`makeappx unpack`, có kiểm manifest) | **Đạt**: giải nén thành công, mã thoát 0 |
| 3a | Cấu hình mới tinh, Windows tiếng Anh → giao diện tiếng Anh, không còn mặc định tiếng Việt | **Đạt** (ảnh `cau-hinh-moi-mac-dinh.png`, `cau-hinh-auto.png`) |
| 3b | Giao diện tiếng Đức, Hindi, Tây Ban Nha (chọn trong cài đặt) | **Đạt**: chữ dịch đủ, không vỡ khung, chữ Hindi hiện đúng (ảnh `cau-hinh-de-de.png`, `cau-hinh-hi.png`, `cau-hinh-es.png`) |
| 3c | Chế độ "auto" theo ngôn ngữ **Windows** de/hi | **Chưa thử được**: xem ghi chú 1 |
| 4a | `full -p <tệp>` (toàn bộ màn hình) | **Đạt**: mã 0, PNG 1920x1080 |
| 4b | `screen -p` và `screen -n 0 -p` (một màn hình) | **Đạt**: mã 0, PNG 1920x1080 |
| 4c | Chụp vùng không tương tác `screen --region 400x300+100+100 -p` | **Đạt**: mã 0, PNG 400x300 |
| 4d | `-p` trỏ tới tên chưa có | **Đạt**: lưu thành `<tên>.png` (đúng như `--help` ghi "thư mục có sẵn hoặc tệp mới") |
| 4e | Copy vào clipboard: `screen --region 320x200+0+0 -c`, `full -c -p` | **Đạt**: clipboard nhận ảnh 320x200 và 1920x1080, `full -c -p` lưu cả tệp; xem ghi chú 2 |
| 4f | Chụp vùng tương tác `gui` | **Chưa thử được**: phải kéo chuột trên lớp phủ toàn màn hình, tức là che màn hình anh Lộc đang làm việc |
| 4g | Chụp **cửa sổ** | **Không có tính năng này**: Zshot/Flameshot không có lệnh hay chế độ chụp một cửa sổ (chỉ có `gui`, `screen`, `full`, `launcher`) |
| 4h | Phím tắt toàn cục | **Chưa thử được**: bản 1.1.3 đang chạy giữ phím tắt, và bản 1.1.4 chạy không tham số sẽ tự thoát (cùng khoá một phiên `vn.zopen.Zshot`); xem ghi chú 3 |
| 5 | WACK (`appcert.exe` 10.0.26100.7705) | **Chưa chạy**: có sẵn trên máy, nhưng manifest của nó đòi `requireAdministrator`, tức là phải bấm UAC |
| 6 | Cài/gỡ gói MSIX thật | **Chưa thử được**: phải có Developer Mode hoặc chứng thư trong kho máy (sideload). Gói chưa ký, bình thường với gói nộp Store vì Store sẽ ký |

### Manifest (AppxManifest.xml)

- Identity: `Name="Zprofile.ZshotScreenCapture"`, `Publisher="CN=8E590A36-76A2-4A60-B044-DCBB2576729F"`, `Version="1.1.4.0"`, `ProcessorArchitecture="x64"`
- DisplayName "Zshot Screen Capture", PublisherDisplayName "Zprofile"
- TargetDeviceFamily Windows.Desktop, MinVersion 10.0.17763.0, MaxVersionTested 10.0.26100.0
- Ngôn ngữ khai báo (10): vi-VN, en-US, de-DE, es-MX, fil-PH, fr-FR, hi-IN, id-ID, pt-BR, zh-CN. Thư mục `bin\translations` có đủ tệp `.qm` cho cả 10 thứ tiếng (tổng cộng 45 tệp)
- Capabilities: chỉ `runFullTrust` (rescap). Có thêm startupTask `ZshotStartup` (mặc định tắt) và bí danh dòng lệnh `zshot.exe`

### Ảnh (cửa sổ Cấu hình của chính `zshot.exe` trong gói, chụp riêng cửa sổ bằng PrintWindow)

| Ảnh | Cấu hình |
|-----|----------|
| [cau-hinh-moi-mac-dinh.png](cau-hinh-moi-mac-dinh.png) | Không có `zshot.ini` (lần chạy đầu), Windows tiếng Anh → tiếng Anh. Ô đường dẫn đã được che vì có tên thư mục người dùng |
| [cau-hinh-auto.png](cau-hinh-auto.png) | `uiLanguage=auto` → tiếng Anh |
| [cau-hinh-de-de.png](cau-hinh-de-de.png) | `uiLanguage=de_DE` → tiếng Đức |
| [cau-hinh-hi.png](cau-hinh-hi.png) | `uiLanguage=hi` → tiếng Hindi |
| [cau-hinh-es.png](cau-hinh-es.png) | `uiLanguage=es` → tiếng Tây Ban Nha |

Văn bản `zshot --help` cũng đổi đúng theo `uiLanguage` (de_DE, hi, vi, auto→en).
Ảnh chụp màn hình thật ở mục 4 không đưa vào đây vì chứa nội dung màn hình của máy; tôi chỉ ghi kích thước và mã thoát.

## Ghi chú

1. **"auto" trên Windows không đọc `LANG`/`LANGUAGE`.** Đặt `LANG=de_DE`, `hi_IN`, `vi_VN`, `es_MX`, `fr_FR` thì `--help` vẫn
   ra tiếng Anh. Lý do: `QLocale::system().uiLanguages()` trên Windows lấy danh sách ngôn ngữ hiển thị của tài khoản Windows,
   không lấy biến môi trường. Đây là cách Qt chạy, không phải lỗi. Muốn thử "auto → de/hi" trên Windows thật thì phải đổi ngôn ngữ
   hiển thị Windows của tài khoản (đụng cài đặt của anh Lộc) hoặc thử trên máy/tài khoản khác. Phần ánh xạ de-DE → `de_DE`,
   hi-IN → `hi` đã có kiểm thử tự động trong CI (`tests/ui_language_test.cpp`, `tests/ui_language_cli.sh`).
2. **Clipboard khi bản khác đang chạy.** Lệnh `-c` gửi ảnh cho tiến trình nền qua kênh một phiên `vn.zopen.Zshot`. Trên máy này
   tiến trình nền là bản 1.1.3, nên chính bản 1.1.3 đặt ảnh vào clipboard. Như vậy đã kiểm được phía gửi của 1.1.4; còn phía nhận
   của 1.1.4 thì phải chờ thử lại khi cài gói thật và không có bản MSI nào chạy.
3. **Bản Store và bản MSI dùng chung khoá một phiên.** Đang chạy bản MSI (1.1.x) mà mở bản Store thì bản Store thoát luôn,
   không báo gì. Đây là thiết kế cũ, không phải lỗi mới của 1.1.4, nhưng nên dặn người dùng gỡ bản MSI hoặc thoát nó trước khi dùng bản Store.
4. Gói không kèm plugin `qoffscreen.dll` (chỉ có `qwindows.dll`). Vì vậy chạy với `QT_QPA_PLATFORM=offscreen` thì treo hoặc thoát
   với mã 0xC0000602. Gói phát hành đúng ra chỉ cần `qwindows`, nên đây không phải lỗi. Kiểm thử offscreen làm trên bản build.
5. Chi tiết nhỏ, không chặn nộp: `zshot.exe` có CompanyName "The flameshot Org." (bản 1.1.3 cũng vậy); dòng
   "Allow multiple zshot GUI instances" viết thường "zshot" ở mọi thứ tiếng.

## Còn lại trước khi nộp

- Cài/gỡ gói thật (Add-AppxPackage), chạy từ menu Start và từ bí danh `zshot`, bật/tắt startupTask: chờ anh Lộc chọn cách làm
  (Developer Mode, chứng thư thử, hoặc máy khác).
- WACK: chạy `appcert.exe` bằng quyền quản trị (trên máy này phải bấm UAC, hoặc chạy trên máy khác).
- Chụp vùng `gui` và phím tắt toàn cục: thử khi bản 1.1.3 không chạy và có người ngồi máy.
