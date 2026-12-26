# Kiểm thử gói Microsoft Store Zshot 1.1.4 (17/12 và 26/12/2026)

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
| 3c | Chế độ "auto" theo ngôn ngữ **Windows** de/hi | **Đạt (máy ảo, 26/12)**: đổi danh sách ngôn ngữ Windows sang de-DE / hi-IN thì Configuration và `--help` đổi theo ngay; xem mục máy ảo |
| 4a | `full -p <tệp>` (toàn bộ màn hình) | **Đạt**: mã 0, PNG 1920x1080 |
| 4b | `screen -p` và `screen -n 0 -p` (một màn hình) | **Đạt**: mã 0, PNG 1920x1080 |
| 4c | Chụp vùng không tương tác `screen --region 400x300+100+100 -p` | **Đạt**: mã 0, PNG 400x300 |
| 4d | `-p` trỏ tới tên chưa có | **Đạt**: lưu thành `<tên>.png` (đúng như `--help` ghi "thư mục có sẵn hoặc tệp mới") |
| 4e | Copy vào clipboard: `screen --region 320x200+0+0 -c`, `full -c -p` | **Đạt**: clipboard nhận ảnh 320x200 và 1920x1080, `full -c -p` lưu cả tệp; xem ghi chú 2 |
| 4f | Chụp vùng tương tác `gui` | **Đạt (máy ảo, 26/12)**: `gui -p`, kéo vùng, Enter ⇒ PNG 700x450; lớp chụp qua `Win+Shift+X`: nút Copy và Save đều đúng |
| 4g | Chụp **cửa sổ** | **Không có tính năng này**: Zshot/Flameshot không có lệnh hay chế độ chụp một cửa sổ (chỉ có `gui`, `screen`, `full`, `launcher`) |
| 4h | Phím tắt toàn cục | **`Win+Shift+X` Đạt. PrtSc: lỗi ở gói 1.1.4 gốc, đã sửa (máy ảo, 26/12)**: [issue #28](https://github.com/locphamnguyen/Zshot/issues/28), xem V11 và V14 |
| 5 | WACK (`appcert.exe` 10.0.26100.7705) | **Đã chạy trong máy ảo (26/12)**: xem mục WACK bên dưới |
| 6 | Cài/gỡ gói MSIX thật | **Đạt (máy ảo, 26/12)**: ký thử, cài, chạy từ Start và bí danh `zshot`, gỡ sạch |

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

## Kiểm thử trong máy ảo Hyper-V (26/12/2026)

Phần trên chưa thử được trên máy thật, nên tôi làm trong một máy ảo riêng. Máy thật không bật Developer Mode, không thêm chứng thư nào, không bấm UAC. Zshot 1.1.3 trên máy thật vẫn chạy suốt lúc thử.

- **Máy ảo:** Hyper-V Gen 2, 4 GB RAM, 4 vCPU, Secure Boot, vTPM, Default Switch, màn hình 1920x1080.
- **Windows:** Windows 11 Enterprise Evaluation 26H2, tiếng Anh (en-US). ISO tải từ trang Evaluation Center của Microsoft. Windows tự cài bằng `autounattend.xml`, mất khoảng 20 phút.
- **Chuẩn bị trong máy ảo:**
  - Bật Developer Mode (`AllowDevelopmentWithoutDevLicense=1`).
  - Tạo chứng thư thử có subject trùng Publisher của gói (`CN=8E590A36-…`), đưa vào `LocalMachine\TrustedPeople`.
  - Ký `Zshot_1.1.4.0_x64.msix` bằng `signtool`.
  - Gói đúng là bản phát hành (SHA-256 `.msixupload` khớp). Ký lại chỉ để sideload; bản nộp Store vẫn là gói chưa ký.
- **Cách thao tác:**
  - Phím: gửi từ máy chủ qua bàn phím ảo của Hyper-V (`Msvm_Keyboard`), nên PrtSc là phím thật.
  - Chuột: `SendInput` trong phiên của người dùng thử `tester`.
  - Ảnh: lấy bằng ảnh màn hình máy ảo của Hyper-V, thu nhỏ còn 1280x720.

| # | Mục | Kết quả | Ảnh |
|---|-----|---------|-----|
| V1 | Cài gói đã ký (`Add-AppxPackage`) | **Đạt**: `Zprofile.ZshotScreenCapture_1.1.4.0_x64__v5h70wkd8ymxr`, Status Ok, có bí danh `zshot.exe` | |
| V2 | Mở từ Start (`shell:AppsFolder\…!Zshot`) | **Đạt**: chạy từ `WindowsApps`, biểu tượng khay hiện ra, menu khay tiếng Anh | [vm-01](vm-01-mo-app.jpg), [vm-02](vm-02-menu-khay.jpg) |
| V3 | Ngôn ngữ mặc định theo Windows en-US | **Đạt**: Configuration tiếng Anh, «Version v1.1.4», thư mục lưu `C:/Users/tester/Pictures` | [vm-04](vm-04-cau-hinh-en.jpg) |
| V4 | «auto» theo ngôn ngữ Windows (`Set-WinUserLanguageList`) | **Đạt**: de-DE ⇒ tiếng Đức, hi-IN ⇒ tiếng Hindi, đổi ngay mà không cần đăng nhập lại; trả về en-US ⇒ tiếng Anh | [vm-10](vm-10-windows-de.jpg), [vm-11](vm-11-windows-hi.jpg) |
| V5 | `zshot --version` qua bí danh | **Đạt**: `Zshot v1.1.4 (f5c1aa6e) Compiled with Qt 6.12.0` | |
| V6 | Chụp toàn bộ / màn hình / vùng (dòng lệnh) | **Đạt**, mã thoát 0 ở mọi lệnh: `full -p` 1920x1080 · `screen -p` và `screen -n 0 -p` 1920x1080 · `screen --region 400x300+100+100 -p` 400x300 · `full --background -p` 2028x1188 | |
| V7 | Clipboard khi chỉ có bản 1.1.4 chạy | **Đạt**: `full -c` ⇒ clipboard 1920x1080; `screen --region 320x200+0+0 -c -p` ⇒ cả tệp lẫn clipboard 320x200 (khép ghi chú 2) | |
| V8 | Chụp tương tác bằng phím tắt `Win+Shift+X` | **Đạt**: lớp chụp hiện bảng trợ giúp tiếng Anh; kéo vùng thì thanh công cụ hiện ra | [vm-06](vm-06-win-shift-x.jpg), [vm-07](vm-07-chon-vung.jpg) |
| V9 | Lưu từ lớp chụp | **Đạt**: nút Copy ⇒ clipboard 800x500; nút Save ⇒ hộp «Save screenshot» mở ở Pictures ⇒ `2026-12-26_13-49.png` 800x500 | [vm-08](vm-08-hop-luu.jpg) |
| V10 | `zshot gui -p <tệp>` | **Đạt**: kéo vùng, Enter ⇒ PNG 700x450, tiến trình tự thoát | [vm-09](vm-09-gui-p.jpg) |
| V11 | Phím **PrtSc** (gói 1.1.4 gốc) | **LỖI, đã sửa ở V14**: lần đầu mở Configuration, Zshot hỏi có tắt PrtSc của Windows không. Bấm Yes thì không báo lỗi, nhưng khởi động lại Zshot và bấm PrtSc vẫn mở **Snipping Tool**. Nguyên nhân: gói MSIX ảo hoá lệnh ghi HKCU, nên `PrintScreenKeyForSnippingEnabled` thật không đổi. [Issue #28](https://github.com/locphamnguyen/Zshot/issues/28) | [vm-03](vm-03-hoi-prtsc.jpg), [vm-05](vm-05-prtsc-mo-snipping-tool.jpg) |
| V12 | Nơi lưu cấu hình | **Đạt** (đúng kiểu MSIX): `zshot.ini` nằm ở `%LOCALAPPDATA%\Packages\Zprofile.ZshotScreenCapture_v5h70wkd8ymxr\LocalCache\Roaming\zshot\`; thư mục `%APPDATA%\zshot` thật không có | |
| V13 | Gỡ gói (`Remove-AppxPackage`) | **Đạt, gỡ sạch**: không còn gói (kể cả `-AllUsers`), mục Start, bí danh `zshot.exe`, thư mục `Packages\<PFN>` hay thư mục trong `WindowsApps`; không còn tiến trình zshot. Ảnh đã chụp trong Pictures vẫn giữ (đúng ý: dữ liệu của người dùng) | |
| V14 | **Sửa PrtSc** (gói dựng lại từ nhánh PR #27, cùng phiên bản 1.1.4) | **Đạt**. Khi chạy trong gói, Zshot không ghi registry nữa. Câu hỏi đổi thành hướng dẫn tắt «Use the Print screen key to open screen capture», kèm nút **Open Windows Settings**; nút này mở đúng trang Bluetooth & devices › Keyboard (`ms-settings:devices-keyboard`; Windows cũ hơn build 26100 thì mở Accessibility › Keyboard). Gạt tắt ở đó thì giá trị thật thành 0. Khởi động lại Zshot, bấm PrtSc ⇒ lớp chụp của Zshot hiện ra. Trong gói, trang Shortcuts không còn ô MS-SCREENCLIP (ô đó ghi HKLM, không chạy được trong gói) | [vm-12](vm-12-sua-prtsc-truoc.jpg) trước khi tắt, [vm-13](vm-13-sua-prtsc-hoi.jpg), [vm-14](vm-14-sua-prtsc-settings.jpg), [vm-15](vm-15-sua-prtsc-zshot.jpg) |

**Chưa thử trong máy ảo:**
- Bật/tắt startupTask `ZshotStartup` qua Settings › Apps › Startup.
- Ô «Register Zshot as MS-SCREENCLIP application»: từ bản sửa, ô này ẩn khi chạy trong gói.
- Máy nhiều màn hình.

### WACK (Windows App Certification Kit)

WACK 10.0.26100.7705 chạy trong máy ảo bằng `appcert.exe test -appxpackagepath <gói đã ký>`, mất 167 giây, mã thoát 0. Báo cáo đầy đủ: [wack-1.1.4.xml](wack-1.1.4.xml).

**Kết quả tổng: WARNING** (WACK không báo FAIL ở mục bắt buộc nào).

| Test | Kết quả | Ghi chú |
|------|---------|---------|
| 22 test còn lại (App manifest, Banned file analyzer, Branding, Debug configuration, Platform appropriate files, Registry checks, Special use capabilities, User account control run level, các test siêu dữ liệu WinRT…) | PASS | |
| Blocked executables | FAIL, nhưng là test **tuỳ chọn** (`OPTIONAL="TRUE"`), không làm tổng thành FAIL | Các DLL của Qt và GLib/ICU có gọi `CreateProcessW`/`ShellExecute`, hoặc chứa chuỗi giống tên lệnh (`cmd`, `reg`, `CSI`, `CDB`). `zshot.exe` có chuỗi «PowerShell». Bản 1.1.3 dùng cùng bộ DLL Qt và đã lên Store |
| DPIAwarenessValidation | WARNING | Manifest của `bin\zshot.exe` không khai PerMonitorV2. Qt tự bật DPI awareness lúc chạy (trong `qwindows.dll`), nên WACK không thấy. Nên thêm `<dpiAwareness>PerMonitorV2</dpiAwareness>` vào manifest của exe để hết cảnh báo; không chặn nộp |

Lần chạy đầu, máy ảo chưa có siêu dữ liệu nền tảng (`UnionMetadata`), nên 6 test siêu dữ liệu WinRT FAIL. Đó là lỗi môi trường. Cài thêm 2 MSI «Windows SDK for Windows Store Apps Metadata/Contracts» từ ISO Windows SDK 26100 rồi chạy lại, cả 6 test đều PASS.

## Còn lại trước khi nộp

- Lỗi PrtSc trong gói MSIX ([issue #28](https://github.com/locphamnguyen/Zshot/issues/28)): đã sửa trên nhánh của PR #27 và kiểm trong máy ảo (V14). Cần dựng lại `.msixupload` 1.1.4 từ nhánh này trước khi nộp; gói đã gắn ở bản phát hành v1.1.4 vẫn là bản lỗi. Người dùng Store 1.1.3 từng bấm Yes ở bản cũ: giá trị 0 nằm trong bản sao registry riêng của gói, nên Zshot tưởng đã tắt và không hỏi lại. Họ vẫn tự tắt được trong Settings
- Có thể thêm PerMonitorV2 vào manifest của `zshot.exe` để hết cảnh báo DPI của WACK (không bắt buộc).
- Chưa thử: startupTask, ô MS-SCREENCLIP, máy nhiều màn hình.
