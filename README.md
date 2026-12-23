# QuickChoice

Game "finger chooser" kiểu Chwazi, viết bằng Flutter, build cho **iOS** và **Android** từ một codebase.

Mọi người cùng đặt một ngón tay lên màn hình. Khi không ai thêm hoặc nhấc ngón tay trong 2,5 giây, app sẽ quyết định ngẫu nhiên:

| Chế độ | Kết quả |
| --- | --- |
| **Choose** | Chọn 1–5 người thắng. Nếu chỉ có 1 người, màu của người đó tràn ra cả màn hình. |
| **Teams** | Chia thành 2–5 đội cân bằng, mỗi ngón đổi sang màu và số của đội. |
| **Order** | Xếp thứ tự ngẫu nhiên 1…n, các số hiện lần lượt. |

Nhấc hết ngón tay ra để bắt đầu vòng mới. Ai chạm vào sau khi đã có kết quả sẽ không được tính.

**iPhone chỉ nhận tối đa 5 ngón cùng lúc**: đây là giới hạn của iOS, và ngón thứ 6 làm iOS hủy tất cả các điểm chạm. Vì vậy trên iPhone, chế độ Choose chỉ cho chọn tối đa 4 người thắng, và app hiện thông báo khi iOS hủy hết 5 điểm chạm. iPad (11 ngón) và Android (đa số 10 ngón) không bị giới hạn này.

## Yêu cầu

- Flutter 3.50.3 (stable) trở lên, Dart 3.14
- Android: Android SDK 36, JDK 21+ (lint của bản release lỗi trên JDK 17)
- iOS: máy Mac có Xcode và CocoaPods

## Chạy app

```bash
flutter pub get
flutter run            # chạy trên thiết bị / emulator đang kết nối
```

Multi-touch cần thử trên **máy thật**. Simulator / emulator chỉ giả lập được 2 ngón.

## Build

```bash
# Android
flutter build apk --release          # APK để cài trực tiếp
flutter build appbundle --release    # AAB để đưa lên Google Play

# iOS (trên Mac)
flutter build ios --release          # sau đó Archive trong Xcode
flutter build ipa --release          # IPA cho TestFlight / App Store
```

Package name: `duckky.lab.quickchoice`, dùng chung cho Android (`applicationId`, `namespace`) và iOS (Bundle Identifier).

Trước khi phát hành:

- **Android**: xem [Phát hành lên Google Play](#phát-hành-lên-google-play).
- **iOS**: mở `ios/Runner.xcworkspace` trong Xcode, chọn Team (Apple Developer account) ở mục *Signing & Capabilities* (xem [Build and release an iOS app](https://docs.flutter.dev/deployment/ios)).

CI (`.github/workflows/build.yml`) chạy format, analyze, test, build APK và AAB (Ubuntu) và build iOS không ký (macOS) trên mỗi PR và mỗi lần push lên `main`. Mỗi lần chạy xuất 2 artifact: `quickchoice-android-apk` và `quickchoice-ios-unsigned-ipa`.

## Phát hành lên Google Play

Làm một lần:

1. Tạo upload key. **Sao lưu file `.jks` và mật khẩu**, không đưa lên git. Nếu máy không có `keytool`, dùng bản đi kèm Android Studio: `/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool`.

   ```bash
   keytool -genkeypair -v -keystore ~/quickchoice-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Tạo file `android/key.properties` (đã được gitignore), `storeFile` là đường dẫn đầy đủ:

   ```properties
   storeFile=/Users/<ten-ban>/quickchoice-upload.jks
   storePassword=<mat-khau>
   keyAlias=upload
   keyPassword=<mat-khau>
   ```

3. Điền App ID (có dấu `~`) và Ad unit ID interstitial (có dấu `/`) của Android vào `store/play.json`. Hai ID này không phải thông tin bí mật, có thể commit.

Mỗi lần nộp bản mới, tăng số sau dấu `+` của `version` trong `pubspec.yaml` (Google Play không nhận lại số đã dùng), rồi chạy:

```bash
tool/build_play.sh
```

Script dừng lại nếu thiếu key hoặc ID, và in đường dẫn file `.aab` để tải lên Play Console. Chưa có ID AdMob mà muốn nộp bản thử nghiệm thì thêm `--test-ads`.

Khi đã có `key.properties`, `flutter run --release` cũng ký bằng upload key, nên phải gỡ bản cũ (ký bằng debug key) khỏi máy trước khi cài.

## Cài lên iPhone không cần Xcode

File `.ipa` do CI build chưa được ký, nên iPhone chưa chạy được ngay. Có thể tự ký bằng Apple ID miễn phí và cài qua [Sideloadly](https://sideloadly.io), có bản cho Mac và Windows:

1. Tải artifact `quickchoice-ios-unsigned-ipa` từ trang workflow run trên GitHub Actions rồi giải nén để lấy `QuickChoice-unsigned.ipa`.
2. Cắm iPhone vào máy tính và bấm **Tin cậy** trên điện thoại. Trên Windows cần cài iTunes và iCloud bản tải từ trang Apple, không dùng bản Microsoft Store.
3. Mở Sideloadly, kéo file `.ipa` vào, nhập Apple ID rồi bấm **Start**. Nên dùng một Apple ID phụ, không dùng tài khoản chính.
4. Trên iPhone (iOS 16+): bật **Cài đặt → Quyền riêng tư & Bảo mật → Chế độ nhà phát triển**. Sau đó vào **Cài đặt → Cài đặt chung → Quản lý VPN & Thiết bị**, chọn Apple ID vừa dùng và bấm **Tin cậy**.

Với Apple ID miễn phí, app chạy được 7 ngày. Hết hạn thì cài lại bằng Sideloadly.

## Cài đặt, màu sắc và ngôn ngữ

Nút bánh răng cạnh phần chỉnh số người mở màn hình cài đặt. Lựa chọn được lưu trên máy (`lib/src/settings/app_preferences.dart`).

- **Màu ngón tay và màu nền:** khai báo trong `lib/src/game/palette.dart`. Mỗi bộ có 10 màu, 5 màu đầu cũng là màu đội. `test/palette_test.dart` kiểm tra độ tương phản.
- **Ngôn ngữ:** Anh, Tây Ban Nha, Pháp, Hindi, Nhật, Hàn, Việt, Trung (giản thể). Mặc định theo ngôn ngữ của máy, không hỗ trợ thì dùng tiếng Anh.

Sửa bản dịch trong `lib/l10n/app_<mã>.arb` rồi chạy `flutter gen-l10n`. Thêm ngôn ngữ mới thì tạo thêm file `.arb`, thêm tên vào `languageNames` (`lib/src/ui/settings_screen.dart`) và thêm mã vào `CFBundleLocalizations` (`ios/Runner/Info.plist`).

## Quảng cáo

App dùng Google AdMob, chỉ có quảng cáo toàn màn hình (interstitial) **giữa các vòng chơi**. Không có banner, vì cả màn hình là vùng chơi và ngón tay rất dễ chạm nhầm vào quảng cáo.

Cách hoạt động:

- Quảng cáo chỉ hiện khi đã chơi ít nhất 4 vòng từ lần trước **và** cách lần trước (hoặc lúc mở app) ít nhất 2 phút. Chỉnh trong `AdPolicy` (`lib/src/ads/ad_policy.dart`).
- Khi mọi người nhấc hết tay sau kết quả, app hiện "Short ad break" 2 giây và **không nhận chạm** trong lúc đó, rồi mới hiện quảng cáo. Nhờ vậy không ai vô tình bấm vào quảng cáo khi định chơi tiếp.
- Nếu quảng cáo chưa tải xong thì bỏ qua, vòng chơi không bị chờ. App thử tải lại sau mỗi vòng, kể cả khi bước xin đồng ý hoặc khởi động SDK bị lỗi mạng.
- Lần đầu mở app, người dùng ở khu vực có luật yêu cầu (GDPR...) sẽ thấy hộp thoại xin đồng ý (Google UMP). Chưa đồng ý thì app không yêu cầu quảng cáo.

Để thử quảng cáo trên máy mà không phải chờ, bật chế độ hiện sau mỗi vòng. Các dòng `[ads]` trong terminal cho biết quảng cáo đang ở bước nào:

```bash
flutter run --release --dart-define=ADS_EVERY_ROUND=true
```

Không build được trên máy mình thì vào tab **Actions → Build → Run workflow** trên GitHub, chọn branch và tick `ads_every_round`: CI build APK và IPA ở chế độ này, đồng thời thử tải quảng cáo trên iPhone giả lập.

Phần quyền riêng tư của app nằm trong **Cài đặt** (nút bánh răng). Ở khu vực có luật yêu cầu, trong đó có thêm nút **Ad privacy choices** để đổi lựa chọn đồng ý.

Mặc định app dùng **ID thử nghiệm của Google**, luôn trả về quảng cáo mẫu và không sinh doanh thu, nên tự chạy app không ảnh hưởng tài khoản AdMob. ID thật khai báo ở:

| ID | File |
| --- | --- |
| Android (App ID và Ad unit ID) | `store/play.json`, chỉ dùng khi build bằng `tool/build_play.sh` |
| App ID iOS | `ios/Runner/Info.plist` (`GADApplicationIdentifier`) |
| Ad unit ID iOS | `lib/src/ads/ad_config.dart` |

Cần làm thêm trước khi phát hành:

- Tạo thông báo xin đồng ý (GDPR) trong AdMob console, mục Privacy & messaging.
- Cập nhật danh sách `SKAdNetworkItems` trong `Info.plist` theo [danh sách của Google](https://developers.google.com/admob/ios/privacy/strategies).
- Khai báo có quảng cáo và dữ liệu thu thập trên Google Play (Data safety) và App Store (App Privacy).
- Khai báo link chính sách quyền riêng tư: <https://duckky93.github.io/QuickChoice/privacy.html>. Nội dung nằm ở `docs/privacy.html`, đăng bằng GitHub Pages (Settings → Pages, branch `main`, thư mục `/docs`). Khi app thu thập thêm dữ liệu thì phải cập nhật trang này và hộp thoại Privacy trong app.

## App icon

File gốc nằm trong `assets/icon/`: `icon.svg` là icon đầy đủ (iOS, Android cũ, ảnh store), còn `icon_foreground.svg` và `icon_background.svg` là 2 lớp của adaptive icon (Android 8+). Hình ở lớp foreground nằm gọn trong vùng an toàn, nên không bị cắt dù launcher dùng mặt nạ tròn hay vuông bo góc.

Muốn đổi icon: sửa file SVG, xuất lại PNG 1024×1024 cùng tên, rồi chạy:

```bash
dart run flutter_launcher_icons
git checkout ios/Runner.xcodeproj/project.pbxproj   # bỏ thay đổi sai của tool (xem flutter_launcher_icons.yaml)
```

## Cấu trúc

```
lib/
  main.dart                     # Entry point, theme, chế độ full màn hình
  src/game/
    game_settings.dart          # Chế độ chơi, số người thắng / số đội
    choice.dart                 # Logic chọn ngẫu nhiên (pure, dễ test)
    game_controller.dart        # State machine: idle → waiting → result → finishing
    palette.dart                # Màu ngón tay và màu đội
  src/ads/
    ad_policy.dart              # Khi nào được hiện quảng cáo (pure, dễ test)
    ad_controller.dart          # Luồng nghỉ quảng cáo: thông báo → hiện → chơi tiếp
    interstitial_ads.dart       # Interface nguồn quảng cáo, và NoAds
    admob_interstitials.dart    # Cài đặt bằng google_mobile_ads, xin đồng ý (UMP)
    ad_config.dart              # Ad unit ID
  src/ui/
    chooser_screen.dart         # Màn hình chơi: nhận multi-touch, haptic, overlay
    finger_painter.dart         # CustomPainter vẽ ngón tay, vòng đếm ngược, kết quả
    settings_bar.dart           # Chọn chế độ và số lượng
test/                           # Unit test logic, controller và widget test
```

`GameController` lấy thời gian từ một `clock` được truyền vào, nên toàn bộ luồng chơi được test mà không phải chờ thật.

```bash
flutter analyze
flutter test
```
