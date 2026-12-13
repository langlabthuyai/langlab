# Đưa LangLab thành trang web riêng của bạn

Sau khi làm xong, LangLab:
- Có địa chỉ riêng, dạng `https://ten-cua-ban.github.io/langlab/`.
- Đăng nhập bằng Gmail. Tiến độ lưu trên Firebase của bạn và đồng bộ điện thoại ↔ máy tính.
- Không phụ thuộc tài khoản Claude hay tài khoản công ty nào.
- Mã nguồn và lịch sử mọi thay đổi nằm trên GitHub của bạn, nên không bao giờ mất.

Tổng thời gian: khoảng 20 phút, làm một lần. Tất cả đều miễn phí.

---

## Bước 0. Sao lưu tiến độ cũ (1 phút)
Mở bản LangLab trong Claude, vào **Cài đặt · Sao lưu**, bấm **Tải file sao lưu** (hoặc **Copy dữ liệu** rồi dán vào ghi chú).
Đừng đưa file này lên GitHub.

## Bước 1. Tạo tài khoản GitHub (5 phút)
1. Vào https://github.com, đăng ký bằng **Gmail cá nhân**.
2. Bấm **+ → New repository**, đặt tên `langlab`, chọn **Public**, bấm **Create repository**.
   GitHub Pages miễn phí yêu cầu kho Public. Ai cũng đọc được bài học và code, nhưng **tiến độ học của bạn không nằm ở đây** mà nằm trong Firebase, chỉ bạn xem được.
3. Vào **Settings → Pages**, ở mục **Source** chọn **GitHub Actions**.

## Bước 2. Tạo Firebase (10 phút)
1. Vào https://console.firebase.google.com, đăng nhập Gmail, bấm **Create a project**, đặt tên `langlab`. Có thể tắt Google Analytics.
2. **Build → Authentication → Get started → Sign-in method → Google → Enable**, chọn email hỗ trợ, rồi **Save**.
3. Vẫn trong Authentication, vào **Settings → Authorized domains → Add domain**, thêm `ten-cua-ban.github.io` (tên GitHub của bạn).
4. **Build → Firestore Database → Create database**, chọn vị trí `asia-southeast1` (Singapore), chọn **production mode**.
5. Trong Firestore, mở tab **Rules**, xoá hết rồi dán nội dung file `firestore.rules` trong thư mục này, bấm **Publish**.
6. Bấm biểu tượng bánh răng **Project settings**, kéo xuống **Your apps**, bấm biểu tượng web `</>`, đặt tên `langlab`, **Register app**.
7. Copy đoạn `firebaseConfig = { ... }` hiện ra rồi dán vào chat cho Claude. Đây không phải mật khẩu; các giá trị này vốn luôn công khai trong mọi trang web dùng Firebase.

## Bước 3. Đưa code lên GitHub (Claude làm giúp)
Nói với Claude: *"Đây là firebaseConfig và tên GitHub của mình, đẩy LangLab lên kho langlab"*. Claude sẽ:
- Điền cấu hình vào `hub/firebase-config.js` rồi commit.
- Đẩy lên GitHub. Lần đầu, Windows sẽ mở cửa sổ đăng nhập GitHub; **bạn tự đăng nhập**.

Khoảng 1–2 phút sau, trang có ở `https://ten-cua-ban.github.io/langlab/`.

## Bước 4. Dùng hằng ngày
- Mở trang, bấm **Đăng nhập Google để lưu và đồng bộ**.
- Vào **Cài đặt · Sao lưu → Khôi phục**, chọn file ở Bước 0.
- Điện thoại: mở trang trong Chrome hoặc Safari, rồi **Thêm vào màn hình chính**. Trang chạy như một ứng dụng và mở được cả khi mất mạng.

---

## Sau này phát triển thêm
- **Thêm bài mới:** sửa `hub/lessons.json`, chạy `tools/make-audio.ps1`, rồi commit và push. Trang tự cập nhật.
- **Lịch sử:** mọi thay đổi đều nằm trong git, lỡ sửa hỏng thì quay lại được.
- **Bản trong Claude** vẫn dùng được song song, nhưng tiến độ hai bản tách riêng. Nên chọn bản GitHub làm bản chính.

## Khác biệt so với bản trong Claude
| | Bản Claude | Bản riêng |
|---|---|---|
| Chấm Writing | tự động | bấm Copy, dán vào claude.ai, rồi dán kết quả lại (lỗi vẫn vào kho) |
| Micro | không chọn được ngôn ngữ | Chrome nghe đúng tiếng Hàn hoặc tiếng Trung |
| Mất mạng | không dùng được | vẫn học được, đồng bộ lại khi có mạng |
