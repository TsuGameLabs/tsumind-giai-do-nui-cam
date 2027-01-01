/// Toạ độ ô trong `assets/vat_pham.webp`. Tệp do `tools/vat-pham/xep_tam_anh.py` sinh ra, không sửa tay.
library;

/// Lề trong suốt quanh mỗi ô (điểm ảnh).
const double leO = 3;

/// Điểm ảnh trên một đơn vị bảng ở cỡ gốc của vật.
const double matDoAnhVat = 2.6;

/// Ô vuông (trái, trên, cạnh) theo cấp; ô cuối là vật vạn năng.
const List<(double, double, double)> oVat = [
  (0, 1219, 110),
  (908, 927, 136),
  (741, 927, 167),
  (537, 927, 204),
  (292, 927, 245),
  (0, 927, 292),
  (401, 526, 344),
  (0, 526, 401),
  (526, 0, 464),
  (0, 0, 526),
  (110, 1219, 110),
];

/// Ô ánh sáng dùng chung, vẽ đè lên mọi vật và không xoay.
const (double, double, double) oSang = (745, 526, 306);
