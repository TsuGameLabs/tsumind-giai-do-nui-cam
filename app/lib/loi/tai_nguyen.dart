/// Gốc tài nguyên của trò chơi. Ở app quốc tế, mã này là một gói phụ thuộc nên Flutter xếp tài nguyên dưới `packages/`.
library;

import 'package:tsumind_game_kit/tsumind_game_kit.dart' show banQuocTe;

const gocTaiNguyen = banQuocTe ? 'packages/hop_nhat_hinh_tron/assets' : 'assets';
