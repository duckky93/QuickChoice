// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get modeChoose => 'Chọn';

  @override
  String get modeTeams => 'Đội';

  @override
  String get modeOrder => 'Thứ tự';

  @override
  String winners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chọn $count người',
    );
    return '$_temp0';
  }

  @override
  String teams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đội',
    );
    return '$_temp0';
  }

  @override
  String get fewer => 'Giảm';

  @override
  String get more => 'Tăng';

  @override
  String get settings => 'Cài đặt';

  @override
  String hintChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Mỗi người đặt một ngón tay lên màn hình.\nSẽ chọn ra $count người.',
    );
    return '$_temp0';
  }

  @override
  String hintTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Mỗi người đặt một ngón tay lên màn hình.\nCả nhóm sẽ được chia thành $count đội.',
    );
    return '$_temp0';
  }

  @override
  String get hintOrder =>
      'Mỗi người đặt một ngón tay lên màn hình.\nThứ tự sẽ được chọn ngẫu nhiên.';

  @override
  String hintMoreFingers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cần ít nhất $count ngón tay',
    );
    return '$_temp0';
  }

  @override
  String hintTouchLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Điện thoại này chỉ nhận được $count ngón tay cùng lúc.\nHãy chơi tối đa $count người.',
    );
    return '$_temp0';
  }

  @override
  String get adBreakTitle => 'Nghỉ quảng cáo một chút';

  @override
  String get adBreakBody => 'Vòng tiếp theo bắt đầu ngay sau quảng cáo.';

  @override
  String get close => 'Đóng';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get systemLanguage => 'Theo thiết bị';

  @override
  String get fingerColors => 'Màu ngón tay';

  @override
  String get paletteNeon => 'Neon';

  @override
  String get palettePastel => 'Pastel';

  @override
  String get paletteJewel => 'Đá quý';

  @override
  String get paletteColorBlind => 'Dễ phân biệt cho người mù màu';

  @override
  String get background => 'Màu nền';

  @override
  String get backgroundBlack => 'Đen';

  @override
  String get backgroundMidnight => 'Tím đêm';

  @override
  String get backgroundNavy => 'Xanh navy';

  @override
  String get backgroundCharcoal => 'Xám than';

  @override
  String get privacy => 'Quyền riêng tư';

  @override
  String get adPrivacyChoices => 'Tuỳ chọn quảng cáo';

  @override
  String get privacyBody =>
      'QuickChoice không có tài khoản, và nhà phát triển không thu thập hay lưu dữ liệu nào về bạn. Thao tác chạm và cài đặt của bạn chỉ nằm trên thiết bị này.\n\nQuảng cáo do Google AdMob cung cấp. Để hiển thị, đo lường quảng cáo và chống gian lận, Google có thể thu thập địa chỉ IP (có thể cho biết vị trí gần đúng), mã thiết bị và mã quảng cáo, cách bạn tương tác với quảng cáo và thông tin chẩn đoán.\n\nCách Google sử dụng dữ liệu này:\npolicies.google.com/technologies/partner-sites\n\nBạn có thể đặt lại hoặc xoá mã quảng cáo trong phần cài đặt của thiết bị. Nếu có câu hỏi, hãy dùng thông tin liên hệ của nhà phát triển trên trang ứng dụng trong cửa hàng.';
}
