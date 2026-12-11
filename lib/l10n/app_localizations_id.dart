// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get back => 'Kembali';

  @override
  String get close => 'Tutup';

  @override
  String get trophies => 'Trofi';

  @override
  String get settings => 'Pengaturan';

  @override
  String get playAgain => 'Main lagi';

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get language => 'Bahasa';

  @override
  String get languageAuto => 'Otomatis (bahasa perangkat)';

  @override
  String get resetProgress => 'Hapus progres';

  @override
  String get resetTitle => 'Hapus semua progres?';

  @override
  String get resetMessage =>
      'Level, bintang, trofi, dan pengaturanmu akan dihapus. Ini tidak bisa dibatalkan.';

  @override
  String get resetConfirm => 'Hapus';

  @override
  String get resetDone => 'Progres dihapus';

  @override
  String get cancel => 'Batal';

  @override
  String get help => 'Bantuan';

  @override
  String get helpTitle => 'BANTUAN';

  @override
  String get next => 'Berikutnya';

  @override
  String get cardBasicsTitle => 'Cara bermain';

  @override
  String get cardBasicsText =>
      'Ketuk kepingan untuk memutar busur dan bawa setiap warna dari panah ke tanda bintangnya.';

  @override
  String get cardStartTitle => 'Putar panah';

  @override
  String get cardStartText =>
      'Ketuk panah untuk mengubah arah keluarnya warna.';

  @override
  String get cardWrapTitle => 'Tepi saling terhubung';

  @override
  String get cardWrapText =>
      'Yang keluar dari satu sisi papan masuk lagi dari sisi seberangnya.';

  @override
  String get cardMeetTitle => 'Satu warna per busur';

  @override
  String get cardMeetText =>
      'Dua warna tidak bisa berbagi busur: saat bertemu, keduanya berhenti di situ.';

  @override
  String get videoUnavailable =>
      'Video belum tersedia. Coba lagi sebentar lagi.';

  @override
  String get victory => 'MENANG';

  @override
  String get defeat => 'KALAH';

  @override
  String watchForMoves(int n) {
    return 'Tonton dan dapat +$n langkah';
  }

  @override
  String get pause => 'JEDA';

  @override
  String get sound => 'Suara';

  @override
  String get music => 'Musik';

  @override
  String get colorSymbols => 'Warna';

  @override
  String get restart => 'Ulangi';

  @override
  String get mapLabel => 'Peta';

  @override
  String get play => 'Main';

  @override
  String get trophyRoomTitle => 'TROFI';

  @override
  String get moves => 'LANGKAH';

  @override
  String get objective => 'TARGET';

  @override
  String movesLeftA11y(int n) {
    return 'Sisa $n langkah';
  }
}
