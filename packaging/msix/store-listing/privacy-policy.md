# Zshot Screen Capture — Chính sách quyền riêng tư / Privacy policy

Cập nhật / Last updated: 2026-12-13 · BẢN NHÁP, CHƯA ĐĂNG / DRAFT, NOT PUBLISHED

## Tiếng Việt

Zshot Screen Capture ("Zshot") là ứng dụng chụp và ghi chú màn hình, phát
triển từ Flameshot (GPLv3). Người duy trì: Nguyễn Tiến Lộc (Loc Nguyen).

**Ảnh chụp ở trên máy của bạn.** Zshot không gửi ảnh chụp, nội dung màn hình,
tệp hay nội dung bộ nhớ tạm (clipboard) của bạn đi đâu cả. Ảnh chỉ được lưu vào
thư mục bạn chọn hoặc chép vào clipboard theo thao tác của bạn. Bản trên
Microsoft Store không có chức năng tải ảnh lên Internet.

**Thông tin duy nhất được gửi đi.** Tiến trình nền của Zshot gửi đúng hai trường
`{ instanceId, version }` tới `https://updater.zopen.vn/zshot/v1/ping` 30 giây
sau khi khởi động và mỗi 12 giờ:

- `instanceId`: một mã ngẫu nhiên tạo một lần cho mỗi bản cài, không gắn với
  tên, email, tài khoản Microsoft hay phần cứng của bạn;
- `version`: số phiên bản Zshot.

Máy chủ chỉ lưu `instanceId`, `version` và thời điểm gọi để đếm số bản đang
dùng. Máy chủ không ghi địa chỉ IP, không dùng cookie, không có quảng cáo hay
theo dõi, không bán hay chia sẻ dữ liệu với bên thứ ba. Mã nguồn phía ứng dụng:
`src/core/phonehome.cpp`.

**Cấu hình** (`zshot.ini`) chỉ nằm trên máy của bạn. Gỡ ứng dụng là xoá luôn
cấu hình và `instanceId`.

**Trẻ em.** Zshot không thu thập dữ liệu cá nhân của bất kỳ ai, kể cả trẻ em.

**Liên hệ:** locnt@locnguyendata.com · https://locnguyendata.com
Mã nguồn: https://github.com/locphamnguyen/Zshot

## English

Zshot Screen Capture ("Zshot") is a screen capture and annotation app based on
Flameshot (GPLv3). Maintainer: Nguyễn Tiến Lộc (Loc Nguyen).

**Your screenshots stay on your device.** Zshot never sends your screenshots,
screen content, files or clipboard content anywhere. Images are only saved to
the folder you choose or copied to the clipboard when you ask for it. The
Microsoft Store version has no upload feature.

**The only data sent.** Zshot's background process sends exactly two fields,
`{ instanceId, version }`, to `https://updater.zopen.vn/zshot/v1/ping` 30
seconds after start and every 12 hours:

- `instanceId`: a random id created once per installation, not linked to your
  name, email, Microsoft account or hardware;
- `version`: the Zshot version number.

The server stores only `instanceId`, `version` and the time of the call, to
count the copies in use. It does not record IP addresses, uses no cookies, no
ads and no tracking, and does not sell or share data with third parties.
App-side source code: `src/core/phonehome.cpp`.

**Settings** (`zshot.ini`) stay on your device. Uninstalling the app removes
them together with the `instanceId`.

**Children.** Zshot collects no personal data from anyone, children included.

**Contact:** locnt@locnguyendata.com · https://locnguyendata.com
Source code: https://github.com/locphamnguyen/Zshot
