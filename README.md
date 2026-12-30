<div align="center">

# 🎯 quiz-com-vn

**Bộ Skill Antigravity chuyên tạo, thiết kế và tối ưu Quiz tương tác Tiếng Việt trên [Quiz.com](https://quiz.com/)**  
*Antigravity Skill for Building & Localizing Multi-Round Vietnamese Interactive Quizzes on Quiz.com*

[![Platform](https://img.shields.io/badge/Platform-Quiz.com-5b21b6?style=for-the-badge)](https://quiz.com/)
![Language](https://img.shields.io/badge/Language-Ti%E1%BA%BFng%20Vi%E1%BB%87t%20%2F%20EN-0f766e?style=for-the-badge)
![TTS Voice](https://img.shields.io/badge/TTS%20Voice-Vietnamese%20(Linh)-1d4ed8?style=for-the-badge)
[![Antigravity Skill](https://img.shields.io/badge/Antigravity-Skill-111827?style=for-the-badge)](./SKILL.md)

</div>

---

## 🇻🇳 Tiếng Việt

**`quiz-com-vn`** đúc kết toàn bộ quy trình, mẹo thiết kế gameshow và các giới hạn thực tế khi xây dựng quiz tiếng Việt nhiều vòng (như *Cầm Kỳ Thi Họa*, *Rung Chuông Vàng*, *Đoán Nhạc Xưa & Nay*, *Ẩm Thực & Địa Danh Việt Nam*) trực tiếp trên trình chỉnh sửa của **Quiz.com** thông qua browser agent.

### ✨ Điểm nổi bật

- **🎙️ Đồng bộ giọng đọc `Vietnamese (Linh)`:** Tự động cấu hình ngôn ngữ `Vietnamese (vi)` và chuyển giọng câu hỏi/đáp án từ mặc định `English (Charles)` sang `Vietnamese (Linh)` trên từng slide, đồng thời giữ câu hỏi ngắn gọn (`45–85` ký tự) để chữ chạy khớp nhịp đọc.
- **🎵 Nghe nhạc đoán bài hát (Xưa & Nay):** Kiểm tra nhúng `youtube-nocookie.com` trực tiếp, đặt `Start time` tránh tiêu đề/điệp khúc lộ tên, ghép `Duration 25s` với timer `45s` để không bị cắt ngang âm thanh.
- **🗺️ Ghim bản đồ Việt Nam miễn phí (`Pinpoint`):** Tích hợp sẵn bản đồ Việt Nam không nhãn chữ ([`vietnam-map.png`](./resources/vietnam-map.png)) thay thế miễn phí cho tính năng `Location ⚡` / `Street View ⚡` bị khóa gói trả phí **Boost**.
- **🖼️ Mẹo xử lý ảnh & 1 slot media:** Dùng hiệu ứng lật `12 random squares`, `crop/zoom` giấu chữ trên bao bì, ghép nhiều dữ kiện (`Dữ kiện`) vào 1 ảnh PNG, và hỗ trợ ảnh GIF động.
- **⌨️ Chuẩn hóa `Type answer` tiếng Việt:** Tự động thêm biến thể có dấu, không dấu, viết tắt (`BTBT` / `Bạn tốt bạn tồi`), tiếng lóng (`@` / `A còng`) và song ngữ.
- **🏆 Dàn dựng nhiều vòng & nhịp chơi ~30 phút:** Chia chặng bằng `Info slide` (slide luật chơi 30s + banner từng vòng 12s + ~24 câu hỏi phân bổ `20s` / `45s`).

---

## 🇺🇸 English Overview

**`quiz-com-vn`** is an Antigravity skill runbook for authoring, localizing, and verifying multi-round Vietnamese interactive quizzes on **Quiz.com**. It encodes real-world UI constraints, TTS timing workarounds, free alternatives to Boost-gated features, and engagement patterns studied from top-rated Vietnamese community quizzes.

---

## 🧩 Hỗ trợ thể loại câu hỏi / Supported Question Types

| Thể loại / Type | Dùng khi nào / Best Use Case | Miễn phí / Free |
|---|---|---|
| **Buttons** | Trắc nghiệm 1 đáp án đúng với 3 đáp án nhiễu cùng nhóm | ✅ |
| **Checkboxes** | Chọn nhiều đáp án đúng (tác phẩm, di sản, món vùng miền) | ✅ |
| **Type answer** | Đoán tên bài hát, món ăn, tác phẩm (kèm alias có dấu & không dấu) | ✅ |
| **Reorder** | Sắp xếp trình tự lịch sử hoặc địa lý (Bắc–Nam, triều đại) | ✅ |
| **Range** | Ước lượng số liệu kèm đơn vị (`km`, `câu`, `ngày`, `cạnh`) | ✅ |
| **Pinpoint** | Ghim vị trí trên bản đồ Việt Nam không nhãn (`vietnam-map.png`) | ✅ |
| **Info slide** | Banner chia vòng, luật chơi, video chuyển tiếp hoặc tổng kết | ✅ |
| **Location / Street View ⚡** | Ghim Google Maps / Panorama 360° *(thay bằng `Pinpoint`)* | 🔒 Boost |

---

## 📏 Giới hạn & Tối ưu Tiếng Việt

| Trường dữ liệu / Field | Giới hạn / Max | Khuyến nghị / Target |
|---|---|---|
| Câu hỏi (`Question`) | `120` ký tự | **45–85 ký tự** *(hạn chế trễ chữ so với giọng Linh)* |
| Đáp án (`Answer option`) | `75` ký tự | `<= 75` ký tự |
| Tên Quiz (`Quiz name`) | `75` ký tự | `<= 75` ký tự |
| Mô tả & `Info slide` | `250` ký tự | `<= 250` ký tự |

---

## 📦 Cấu trúc thư mục / Repository Structure

```text
quiz-com-vn/
├── SKILL.md                           # Tài liệu hướng dẫn chính cho Antigravity agent
├── README.md                          # Giới thiệu song ngữ & hướng dẫn cài đặt
├── scripts/
│   └── validate_quiz.ps1              # Script kiểm tra giới hạn ký tự, timer & giọng đọc trước khi tạo
├── references/
│   ├── patterns-vi.md                 # Bộ mẫu gameshow, quy tắc alias, nhiễu & cân bằng âm thanh Host
│   └── vietnam-map-coords.md          # Bảng tọa độ chuẩn (x%, y%) cho 14 địa danh trên vietnam-map.png
├── examples/
│   └── cam-ky-thi-hoa.json            # Mẫu JSON hoàn chỉnh 29 slide (4 vòng Cầm - Kì - Thi - Họa)
└── resources/
    └── vietnam-map.png                # Bản đồ Việt Nam không nhãn (960x1880 px, dùng cho Pinpoint)
```

### ✅ Kiểm tra file JSON trước khi tạo / Pre-Flight Validation

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\validate_quiz.ps1" -Path ".\examples\cam-ky-thi-hoa.json"
```

---

## 🚀 Cài đặt nhanh / Quick Install

### Windows (PowerShell)

```powershell
git clone https://github.com/Tunnek123/quiz-com-vn.git "$env:USERPROFILE\.gemini\config\skills\quiz-com-vn"
```

### macOS / Linux

```bash
git clone https://github.com/Tunnek123/quiz-com-vn.git ~/.gemini/config/skills/quiz-com-vn
```

> **Tip (Project-local):** Bạn cũng có thể clone vào `.agents/skills/quiz-com-vn` trong thư mục dự án để dùng riêng cho từng workspace.

---

<div align="center">

Made for Vietnamese interactive quizzes on **Quiz.com** · Powered by **Antigravity Skills**

</div>
