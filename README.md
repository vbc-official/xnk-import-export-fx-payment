# Thực hiện thanh toán quốc tế (T/T, D/P, D/A) và chứng từ ngoại hối ngân hàng

> **Nhóm chuyên môn:** Xuất Nhập Khẩu, Hải quan & Logistics | **Kho độc lập:** `vbc-official/xnk-import-export-fx-payment` | **Giấy phép:** MIT

Hướng dẫn quy trình chuyển tiền quốc tế (T/T trả trước/trả sau), nhờ thu chứng từ (D/P, D/A) theo URC 522 và hoàn thiện hồ sơ chứng từ ngoại hối tại ngân hàng thương mại Việt Nam đúng Pháp lệnh Ngoại hối.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Thực hiện thanh toán quốc tế (T/T, D/P, D/A) và chứng từ ngoại hối ngân hàng** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Khi doanh nghiệp cần chuyển tiền đặt cọc hoặc thanh toán phần còn lại (T/T) cho nhà cung cấp nước ngoài qua ngân hàng Việt Nam.
- Khi xuất khẩu hoặc nhập khẩu theo phương thức Nhờ thu kèm chứng từ (D/P - trả tiền giao chứng từ, D/A - chấp nhận thanh toán giao chứng từ).
- Khi ngân hàng yêu cầu bổ sung tờ khai hải quan sau khi đã chuyển tiền đặt cọc (T/T in advance) để giải tỏa cam kết ngoại hối.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `xnk-import-export-fx-payment` để thực hiện: Thực hiện thanh toán quốc tế (T/T, D/P, D/A) và chứng từ ngoại hối ngân hàng."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Thực hiện thanh toán quốc tế (T/T, D/P, D/A) và chứng từ ngoại hối ngân hàng."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Thực hiện thanh toán quốc tế (T/T, D/P, D/A) và chứng từ ngoại hối ngân hàng."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Pháp lệnh Ngoại hối 2005 (sửa đổi 2013) và Thông tư 20/2022/TT-NHNN về thanh toán chuyển tiền một chiều và giao dịch vãng lai.
- Quy tắc thống nhất về Nhờ thu của ICC - URC 522 (Uniform Rules for Collections).
- Quy định quản lý ngoại hối và phòng chống rửa tiền (AML) của các ngân hàng thương mại tại Việt Nam.

## Quy chuẩn Kỹ thuật Trình bày Văn bản & Hợp đồng Chuẩn Nhà nước (Nghị định 30/2020/NĐ-CP)

Khi soạn thảo hoặc xuất bản in văn bản hành chính, hợp đồng, hồ sơ thủ tục hành chính, bắt buộc tuân thủ **Phụ lục I Nghị định 30/2020/NĐ-CP**:

| Thành phần kỹ thuật | Quy chuẩn bắt buộc |
| :--- | :--- |
| **Khổ giấy** | Khổ **A4 (210 mm x 297 mm)**, mặc định trình bày theo chiều dài (portrait); chỉ xoay ngang (landscape) khi có bảng, biểu rộng không làm phụ lục riêng. |
| **Định lề trang** | Lề trên: **20-25 mm** - Lề dưới: **20-25 mm** - Lề trái: **30-35 mm** - Lề phải: **15-20 mm**. |
| **Phông chữ & Bảng mã** | Phông **Times New Roman**, bảng mã **Unicode (TCVN 6909:2001)**, chữ **màu đen**. |
| **Cỡ chữ nội dung chính** | Cỡ **13 hoặc 14** (kiểu chữ đứng); lùi đầu dòng đoạn 1 cm hoặc 1,27 cm; khoảng cách đoạn tối thiểu 6 pt; giãn dòng đơn đến 1,5 lines. |
| **Đánh số trang** | Đánh bằng **chữ số Ả Rập** (cỡ 13-14, kiểu chữ đứng), **canh giữa lề trên** và **ẩn số trang 1**. |
| **Thể thức đầu trang** | Quốc hiệu (12-13 pt in hoa đậm) & Tiêu ngữ (13-14 pt đậm, gạch chân liền); Tên cơ quan (12-13 pt in hoa đậm, gạch dưới dài 1/3-1/2); Số/ký hiệu (13 pt đứng); Địa danh, ngày tháng năm (13-14 pt nghiêng, ngày < 10 và tháng 1, 2 thêm số 0). |

Mẫu HTML/CSS in A4 chuẩn đã được đính kèm sẵn tại `templates/mau-van-ban-a4-nd30.html`.


## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Phương thức thanh toán đã ký** | T/T in advance (trả trước), T/T after shipment (trả sau), D/P, hay D/A. |
| **Hồ sơ giao dịch tại ngân hàng** | Sales Contract, Commercial Invoice, Lệnh chuyển tiền quốc tế, Tờ khai hải quan thông quan (nếu trả sau) hoặc Công văn cam kết bổ sung tờ khai (nếu trả trước). |
| **Thông tin đối tác & Ngân hàng nhận** | Tên tài khoản, số tài khoản/IBAN, SWIFT Code, ngân hàng trung gian (nếu có) và chi phí chuyển tiền (OUR, SHA, BEN). |
| **Lịch trình giao hàng & Nguồn ngoại tệ** | Ngày giao hàng dự kiến (để ước tính thời điểm bổ sung tờ khai) và phương án mua ngoại tệ hay dùng tài khoản ngoại tệ sẵn có. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Phương thức thanh toán đã ký": "<T/T in advance (trả trước), T/T after shipment (>",
  "Hồ sơ giao dịch tại ngân hàng": "<Sales Contract, Commercial Invoice, Lệnh chuyển >",
  "Thông tin đối tác & Ngân hàng nhận": "<Tên tài khoản, số tài khoản/IBAN, SWIFT Code, ng>",
  "Lịch trình giao hàng & Nguồn ngoại tệ": "<Ngày giao hàng dự kiến (để ước tính thời điểm bổ>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Lựa chọn phương thức thanh toán và phân chia phí ngân hàng
  - So sánh mức độ rủi ro: T/T trả trước (rủi ro cao cho người mua), D/P (ngân hàng giữ chứng từ đến khi người mua trả tiền), D/A (người mua ký chấp nhận hối phiếu là lấy được hàng - rủi ro cao cho người bán).
  - Thỏa thuận rõ phí chuyển tiền quốc tế: OUR (người chuyển trả toàn bộ phí), SHA (chia sẻ phí - phổ biến), BEN (người nhận trả toàn bộ phí).

### Bước 2: Chuẩn bị hồ sơ chuyển tiền T/T tại ngân hàng Việt Nam
  - Nếu T/T trả trước (đặt cọc): Nộp Hợp đồng, Invoice/PI, Lệnh chuyển tiền và Giấy cam kết bổ sung Tờ khai hải quan (thường cam kết trong vòng 30-90 ngày tùy ngân hàng).
  - Nếu T/T trả sau: Nộp thêm Tờ khai hải quan nhập khẩu đã thông quan và Vận đơn (B/L).

### Bước 3: Vận hành quy trình Nhờ thu D/P hoặc D/A theo URC 522 (nếu áp dụng)
  - Bên bán lập Hối phiếu (Bill of Exchange) và Chỉ thị nhờ thu (Collection Instruction) gửi ngân hàng thu hộ (Collecting Bank) qua ngân hàng chuyển (Remitting Bank).
  - Chỉ thị rõ điều kiện giao chứng từ: D/P at sight (trả tiền ngay mới giao B/L) hay D/A X days (ký chấp nhận hối phiếu là giao B/L).

### Bước 4: Theo dõi điện SWIFT MT103 và hoàn tất bổ sung tờ khai
  - Lấy bản sao điện SWIFT MT103 từ ngân hàng gửi cho nhà cung cấp để xác nhận đã chuyển tiền (và lưu làm chứng từ chứng minh trị giá hải quan).
  - Nộp bổ sung Tờ khai hải quan thông quan cho ngân hàng đúng hạn cam kết đối với các khoản chuyển tiền đặt cọc để tránh bị khóa tính năng thanh toán quốc tế.

### Bước 5: Đối chiếu công nợ ngoại tệ và lưu trữ chứng từ kế toán
  - Ghi nhận chênh lệch tỷ giá hạch toán giữa ngày chuyển tiền đặt cọc, ngày thông quan tờ khai và ngày thanh toán phần còn lại.
  - Lưu trữ đồng bộ Hợp đồng, Invoice, Tờ khai, Lệnh chuyển tiền và điện MT103 phục vụ kiểm toán và quyết toán thuế.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Nếu hợp đồng có thanh toán trả chậm (trên 365 ngày kể từ ngày giao hàng/thông quan), giao dịch có thể bị coi là khoản vay nước ngoài và phải đăng ký với Ngân hàng Nhà nước.
- Trong phương thức D/P hoặc D/A, ngân hàng CHỈ đóng vai trò trung gian thu hộ, KHÔNG cam kết bảo lãnh thanh toán như L/C: nếu người mua từ chối nhận hàng/trả tiền, người bán phải tự chịu rủi ro lưu bãi và kéo hàng về.
- Mục đích chuyển tiền trên Lệnh chuyển tiền phải ghi rõ số Hợp đồng/Invoice và thanh toán tiền hàng hóa (Goods).

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Chuyển tiền đặt cọc T/T đi nước ngoài nhưng sau đó hủy đơn hàng hoặc đi đường tiểu ngạch không có tờ khai hải quan bổ sung cho ngân hàng, dẫn đến vi phạm quy định ngoại hối.
- [!] Chọn phí BEN khi thanh toán khiến số tiền thực nhận của nhà cung cấp bị trừ phí ngân hàng trung gian (thiếu 20-50 USD), dẫn đến nhà cung cấp giữ không giao hàng/chứng từ.
- [!] Xuất khẩu theo điều kiện D/P nhưng lại phát hành Seaway Bill hoặc giao B/L gốc trực tiếp cho người mua thay vì gửi qua ngân hàng.

### Checklist đầu ra bắt buộc
- [ ] Bảng so sánh rủi ro và chi phí giữa T/T, D/P, D/A và L/C.
- [ ] Checklist hồ sơ chuyển tiền T/T trả trước và T/T trả sau tại ngân hàng Việt Nam.
- [ ] Hướng dẫn lựa chọn cơ cấu phí OUR/SHA/BEN và đọc hiểu điện MT103.
- [ ] Bảng theo dõi thời hạn bổ sung tờ khai hải quan giải tỏa cam kết ngoại hối.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/xnk-import-export-fx-payment.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\xnk-import-export-fx-payment` (Windows) hoặc `~/.gemini/config/plugins/xnk-import-export-fx-payment` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/xnk-import-export-fx-payment/` vào `.agents/skills/xnk-import-export-fx-payment` hoặc `.claude/skills/xnk-import-export-fx-payment`.

### Cấu trúc tệp trong Repository
```text
xnk-import-export-fx-payment/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/xnk-import-export-fx-payment/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
├── templates/mau-van-ban-a4-nd30.html  # Mẫu in A4 chuẩn NĐ 30/2020/NĐ-CP
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
