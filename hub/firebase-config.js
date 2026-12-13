// Cấu hình Firebase của LangLab (Firebase console → Project settings → Your apps → langlab-web).
// Các giá trị này không phải mật khẩu: chúng luôn nằm công khai trong trang web.
// Dữ liệu được bảo vệ bằng luật trong firestore.rules (mỗi người chỉ đọc/ghi được dữ liệu của mình)
// và danh sách tên miền được phép trong Authentication → Settings → Authorized domains.
// Đổi thành `export default null;` thì trang vẫn chạy, chỉ lưu tiến độ trên từng máy.
export default {
  apiKey: "AIzaSyDAUp_0itmgSN8Imu6tvMLwqvu2favUoaU",
  authDomain: "langlab-9b6f8.firebaseapp.com",
  projectId: "langlab-9b6f8",
  storageBucket: "langlab-9b6f8.firebasestorage.app",
  messagingSenderId: "543586218132",
  appId: "1:543586218132:web:465decba299eac6e60c481"
};
