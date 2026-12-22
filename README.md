# StudyDeck – Question Practice MVP

## Chạy local
1. Cài Node.js 20+.
2. Giải nén project.
3. Chạy `npm install`.
4. Chạy `npm run dev`.
5. Mở URL Vite in ra (thường là http://localhost:5173).

## Nguồn câu hỏi
- Bộ câu hỏi mẫu nằm ở `public/questions.seed.json`.
- Có thể nhập thêm JSON trong mục **Ngân hàng câu hỏi**.
- Định dạng: `id, subject, topic, question, type, options, correctAnswer, explanation, source`.
- `type`: `single` hoặc `multiple`.
- `options`: mảng `{ "id": "A", "text": "..." }`.
- `correctAnswer`: mảng ID đáp án đúng, ví dụ `["B"]`. Nếu chưa xác minh, để `[]`.
- `explanation`: lời giải; để chuỗi rỗng nếu nguồn không có lời giải.

## Bật đồng bộ cloud bằng Supabase
1. Tạo project tại Supabase.
2. Vào SQL Editor, chạy `supabase/schema.sql`.
3. Sao chép `.env.example` thành `.env`.
4. Điền `VITE_SUPABASE_URL` và `VITE_SUPABASE_ANON_KEY` từ Project Settings → API.
5. Khởi động lại `npm run dev`.
6. Đăng nhập bằng email trong giao diện sẽ gửi magic link. Khi đăng nhập, tiến độ được đồng bộ vào bảng `question_progress`.

Lưu ý: câu hỏi hiện được tải từ file JSON tĩnh trong `public/`. Bản MVP lưu tiến độ cloud theo tài khoản. Để chia sẻ/người quản trị cập nhật cùng một ngân hàng câu hỏi trên cloud, bước tiếp theo là đưa bảng `questions` lên Supabase và xây dựng quyền quản trị.

## Trạng thái nguồn PDF
PDF đề giữa kỳ Pháp luật đại cương được cung cấp có 49 trang. Bản mẫu chỉ đưa vào 5 câu đầu để kiểm tra quy trình. Tài liệu hiển thị câu hỏi và lựa chọn nhưng không thấy đáp án chuẩn/giải thích đi kèm; do đó các `correctAnswer` để trống và nút chấm điểm được khóa đến khi bạn bổ sung đáp án đã xác minh. Cần rà soát OCR/trích xuất trước khi nhập toàn bộ ngân hàng.
