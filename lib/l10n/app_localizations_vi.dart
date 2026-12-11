// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get back => 'Quay lại';

  @override
  String get close => 'Đóng';

  @override
  String get trophies => 'Cúp';

  @override
  String get settings => 'Cài đặt';

  @override
  String get playAgain => 'Chơi lại';

  @override
  String get tryAgain => 'Thử lại';

  @override
  String get backToLevels => 'Quay lại chọn màn';

  @override
  String get restartLevel => 'Chơi lại màn này';

  @override
  String get soundOn => 'Bật âm thanh';

  @override
  String get soundOff => 'Tắt âm thanh';

  @override
  String get musicOn => 'Bật nhạc';

  @override
  String get musicOff => 'Tắt nhạc';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get languageAuto => 'Tự động (ngôn ngữ của máy)';

  @override
  String get resetProgress => 'Xóa tiến trình';

  @override
  String get resetTitle => 'Xóa toàn bộ tiến trình?';

  @override
  String get resetMessage =>
      'Các màn chơi, sao, cúp và cài đặt của bạn sẽ bị xóa. Không thể hoàn tác.';

  @override
  String get resetConfirm => 'Xóa';

  @override
  String get resetDone => 'Đã xóa tiến trình';

  @override
  String get cancel => 'Hủy';

  @override
  String get colorGlyphsOn => 'Hiện ký hiệu màu';

  @override
  String get colorGlyphsOff => 'Ẩn ký hiệu màu';

  @override
  String get help => 'Trợ giúp';

  @override
  String get helpTitle => 'TRỢ GIÚP';

  @override
  String get next => 'Tiếp';

  @override
  String get cardBasicsTitle => 'Cách chơi';

  @override
  String get cardBasicsText =>
      'Chạm vào các ô để xoay cung và đưa mỗi màu từ mũi tên đến dấu sao.';

  @override
  String get cardStartTitle => 'Xoay mũi tên';

  @override
  String get cardStartText => 'Chạm vào mũi tên để đổi hướng đi của màu.';

  @override
  String get cardWrapTitle => 'Các cạnh nối liền';

  @override
  String get cardWrapText =>
      'Thứ gì ra khỏi một cạnh bảng sẽ vào lại từ cạnh đối diện.';

  @override
  String get cardMeetTitle => 'Mỗi cung một màu';

  @override
  String get cardMeetText =>
      'Hai màu không thể đi chung một cung: gặp nhau là dừng lại ở đó.';

  @override
  String get videoUnavailable =>
      'Hiện chưa có video. Hãy thử lại sau giây lát.';
}
