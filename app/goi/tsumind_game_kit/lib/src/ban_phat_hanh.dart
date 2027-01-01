/// Bản phát hành đang dựng: bản Việt Nam (mặc định, APK ở game.tsumind.com) hay bản quốc tế (tiếng Anh, chỉ trên Google Play).
library;

/// Bật bằng `--dart-define=TSU_BAN_QUOC_TE=true`. Hằng lúc dựng: nhánh không dùng bị cắt khỏi bản phát hành.
const banQuocTe = bool.fromEnvironment('TSU_BAN_QUOC_TE');

/// Chọn chuỗi theo bản đang dựng. Hai câu đặt cạnh nhau để sửa câu này thì thấy câu kia.
String dich(String vi, String en) => banQuocTe ? en : vi;
