// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get appName => 'The Mankind Barber';

  @override
  String get loginTitle => 'Selamat kembali';

  @override
  String get loginSubtitle => 'Log masuk untuk menempah potongan seterusnya';

  @override
  String get signupTitle => 'Cipta akaun anda';

  @override
  String get signupSubtitle => 'Tempah potongan dan kumpul ganjaran';

  @override
  String get nameLabel => 'Nama penuh';

  @override
  String get emailLabel => 'E-mel';

  @override
  String get passwordLabel => 'Kata laluan';

  @override
  String get forgotPassword => 'Lupa kata laluan?';

  @override
  String get signIn => 'Log masuk';

  @override
  String get signUp => 'Daftar';

  @override
  String get orContinueWith => 'atau teruskan dengan';

  @override
  String get continueWithGoogle => 'Teruskan dengan Google';

  @override
  String get noAccount => 'Tiada akaun?';

  @override
  String get createAccount => 'Cipta akaun';

  @override
  String get haveAccount => 'Sudah ada akaun?';

  @override
  String get signOut => 'Log keluar';

  @override
  String passwordResetSent(String email) {
    return 'Kami telah menghantar pautan tetapan semula ke $email';
  }

  @override
  String get enterEmailFirst =>
      'Masukkan e-mel anda untuk menetapkan semula kata laluan';

  @override
  String get fieldRequired => 'Wajib diisi';

  @override
  String get invalidEmail => 'E-mel tidak sah';

  @override
  String get passwordTooShort =>
      'Kata laluan mesti sekurang-kurangnya 6 aksara';

  @override
  String get authErrorInvalidCredentials => 'E-mel atau kata laluan salah';

  @override
  String get authErrorEmailInUse => 'E-mel ini sudah digunakan';

  @override
  String get authErrorWeakPassword => 'Kata laluan terlalu lemah';

  @override
  String get authErrorNetwork => 'Tiada sambungan. Semak internet anda.';

  @override
  String get authErrorTooManyRequests =>
      'Terlalu banyak cubaan. Sila tunggu sebentar.';

  @override
  String get authErrorUnknown => 'Tidak dapat log masuk. Sila cuba lagi.';

  @override
  String get navHome => 'Utama';

  @override
  String get navSearch => 'Cari';

  @override
  String get navFavorites => 'Kegemaran';

  @override
  String get navProfile => 'Profil';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navSchedule => 'Waktu';

  @override
  String get navAdmin => 'Admin';

  @override
  String helloName(String name) {
    return 'Hai, $name';
  }

  @override
  String get roleClient => 'Pelanggan';

  @override
  String get roleBarber => 'Tukang Gunting';

  @override
  String get roleAdmin => 'Pentadbir';

  @override
  String get loading => 'Memuatkan...';

  @override
  String get errorGeneric => 'Ada sesuatu yang tidak kena';

  @override
  String get retry => 'Cuba lagi';

  @override
  String get comingSoon => 'Akan datang';

  @override
  String comingSoonPhase(int phase) {
    return 'Skrin ini akan dibina dalam fasa $phase.';
  }

  @override
  String get language => 'Bahasa';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMalay => 'Bahasa Melayu';

  @override
  String get demoModeHint => 'MOD DEMO · tekan untuk isi';

  @override
  String get homeSubtitle => 'Sedia untuk potongan baharu?';

  @override
  String get searchHint => 'Cari tukang gunting atau servis';

  @override
  String get ourBarbers => 'Tukang gunting kami';

  @override
  String get ourServices => 'Servis';

  @override
  String get seeAll => 'Lihat semua';

  @override
  String fromPrice(String price) {
    return 'Dari $price';
  }

  @override
  String reviewsCount(int count) {
    return '$count ulasan';
  }

  @override
  String servicesCount(int count) {
    return '$count servis';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours) {
    return '$hours jam';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours jam $minutes min';
  }

  @override
  String get noBarbersTitle => 'Belum ada tukang gunting';

  @override
  String get noBarbersMessage => 'Sila semak semula nanti.';

  @override
  String get searchEmptyTitle => 'Tiada hasil';

  @override
  String get searchEmptyMessage => 'Cuba nama atau servis lain.';

  @override
  String get filterAll => 'Semua';

  @override
  String get favoritesEmptyTitle => 'Belum ada kegemaran';

  @override
  String get favoritesEmptyMessage =>
      'Tekan ikon hati pada tukang gunting untuk menyimpannya di sini.';

  @override
  String get addFavorite => 'Tambah ke kegemaran';

  @override
  String get removeFavorite => 'Buang dari kegemaran';

  @override
  String get aboutBarber => 'Tentang';

  @override
  String get chooseDate => 'Pilih hari';

  @override
  String get today => 'Hari ini';

  @override
  String get closedDay => 'Tutup';

  @override
  String get dayOff => 'Cuti';

  @override
  String openHours(String start, String end) {
    return 'Buka $start – $end';
  }

  @override
  String breakHours(String start, String end) {
    return 'Rehat $start – $end';
  }

  @override
  String get bookNow => 'Tempah sekarang';

  @override
  String get barberNotFound => 'Tukang gunting tidak dijumpai';

  @override
  String get navBookings => 'Tempahan';

  @override
  String get yourCart => 'Troli anda';

  @override
  String get clearCart => 'Kosongkan';

  @override
  String get remove => 'Buang';

  @override
  String get cartEmptyTitle => 'Troli anda kosong';

  @override
  String get cartEmptyMessage => 'Pilih servis untuk bermula.';

  @override
  String get browseServices => 'Lihat servis';

  @override
  String get addAnotherService => 'Tambah servis lain';

  @override
  String get viewCart => 'Lihat troli';

  @override
  String cartItemsCount(int count) {
    return '$count item';
  }

  @override
  String addToCart(String price) {
    return 'Tambah ke troli · $price';
  }

  @override
  String get addedToCartTitle => 'Ditambah ke troli';

  @override
  String addedToCartMessage(String service, String barber, String when) {
    return '$service bersama $barber, $when';
  }

  @override
  String get continueToCart => 'Pergi ke troli';

  @override
  String get inYourCart => 'dalam troli anda';

  @override
  String get chooseBarber => 'Pilih tukang gunting';

  @override
  String get selectBarberHint => 'Pilih tukang gunting';

  @override
  String get noBarbersForService =>
      'Tiada tukang gunting yang menawarkan servis ini buat masa ini.';

  @override
  String get chooseTime => 'Pilih masa';

  @override
  String get pickBarberFirst =>
      'Pilih tukang gunting untuk melihat masa tersedia.';

  @override
  String get noSlotsTitle => 'Tiada masa kosong';

  @override
  String get noSlotsMessage => 'Cuba hari atau tukang gunting lain.';

  @override
  String get morning => 'Pagi';

  @override
  String get afternoon => 'Petang';

  @override
  String get evening => 'Malam';

  @override
  String get backToBack => 'Berturutan';

  @override
  String get workingHours => 'Waktu bekerja';

  @override
  String get upcomingDaysOff => 'Cuti akan datang';

  @override
  String get summary => 'Ringkasan';

  @override
  String get subtotal => 'Jumlah kecil';

  @override
  String get total => 'Jumlah';

  @override
  String get totalDuration => 'Jumlah masa';

  @override
  String get paymentMethod => 'Kaedah pembayaran';

  @override
  String get payAtShop => 'Bayar di kedai';

  @override
  String get payAtShopSubtitle => 'Tunai semasa anda tiba';

  @override
  String get payOnline => 'Pembayaran dalam talian';

  @override
  String get vouchersSoon => 'Baucar & ganjaran: akan datang';

  @override
  String confirmBooking(String price) {
    return 'Sahkan tempahan · $price';
  }

  @override
  String get slotTakenError =>
      'Maaf, salah satu masa anda baru sahaja ditempah. Sila pilih masa baharu.';

  @override
  String get slotPastError =>
      'Salah satu masa anda telah berlalu. Sila pilih masa baharu.';

  @override
  String get receipt => 'Resit';

  @override
  String get bookingConfirmed => 'Tempahan disahkan!';

  @override
  String get receiptCode => 'Kod tempahan';

  @override
  String get showCodeHint =>
      'Tunjukkan kod ini di kaunter. Sila tiba 5 minit lebih awal.';

  @override
  String payCashAmount(String price) {
    return 'Bayar $price secara tunai di kedai';
  }

  @override
  String get codeCopied => 'Kod disalin';

  @override
  String get orderNotFound => 'Resit tidak dijumpai';

  @override
  String get viewMyBookings => 'Lihat tempahan saya';

  @override
  String get backToHome => 'Kembali ke utama';

  @override
  String get myBookings => 'Tempahan saya';

  @override
  String get upcoming => 'Akan datang';

  @override
  String get past => 'Lepas';

  @override
  String get noUpcomingTitle => 'Tiada tempahan akan datang';

  @override
  String get noUpcomingMessage =>
      'Tempah servis dan ia akan dipaparkan di sini.';

  @override
  String get noPastTitle => 'Belum ada tempahan lepas';

  @override
  String get statusConfirmed => 'Disahkan';

  @override
  String get statusCompleted => 'Selesai';

  @override
  String get statusCancelled => 'Dibatalkan';

  @override
  String get statusNoShow => 'Tidak hadir';

  @override
  String get cancelBooking => 'Batal tempahan';

  @override
  String cancelBookingConfirm(String service, String when) {
    return 'Batalkan $service pada $when?';
  }

  @override
  String get keepBooking => 'Kekalkan';

  @override
  String get bookingCancelled => 'Tempahan dibatalkan';

  @override
  String cancelTooLate(int hours) {
    return 'Hanya boleh dibatalkan sehingga $hours jam sebelum';
  }

  @override
  String withBarber(String barber) {
    return 'bersama $barber';
  }

  @override
  String get agendaAllBarbers => 'Semua tukang gunting';

  @override
  String agendaBookingsCount(int count) {
    return '$count tempahan';
  }

  @override
  String agendaExpected(String price) {
    return 'Dijangka $price';
  }

  @override
  String get agendaEmptyTitle => 'Tiada tempahan pada hari ini';

  @override
  String get agendaEmptyMessage =>
      'Tempahan baharu akan muncul di sini serta-merta.';

  @override
  String get agendaHint =>
      'Tandakan setiap tempahan selesai selepas potongan. Itulah yang dikira untuk ganjaran kesetiaan pelanggan.';

  @override
  String get markCompleted => 'Selesai';

  @override
  String get markNoShow => 'Tidak hadir';

  @override
  String get confirm => 'Sahkan';

  @override
  String confirmNoShow(String client) {
    return 'Tandakan $client sebagai tidak hadir?';
  }

  @override
  String confirmShopCancel(String client) {
    return 'Batalkan tempahan $client? Masa itu akan kosong semula.';
  }

  @override
  String markedCompleted(String client, int count) {
    return 'Selesai! $client kini ada $count potongan.';
  }

  @override
  String get rewardEarnedTitle => 'Ganjaran diperoleh!';

  @override
  String rewardEarnedMessage(
    String client,
    int count,
    int percent,
    String code,
  ) {
    return '$client mencapai $count potongan dan menerima baucar $percent% ($code).';
  }

  @override
  String get done => 'Selesai';

  @override
  String get noBarberProfile =>
      'Akaun ini belum dipautkan kepada profil tukang gunting.';

  @override
  String get voucherApplied => 'Baucar digunakan';

  @override
  String get addBreak => 'Rehat';

  @override
  String get daysOffTitle => 'Hari cuti';

  @override
  String get addDayOff => 'Tambah cuti';

  @override
  String get noDaysOff => 'Tiada cuti dirancang.';

  @override
  String get invalidHours =>
      'Semak masa: waktu tutup mesti selepas buka, dan rehat dalam waktu bekerja.';

  @override
  String get save => 'Simpan';

  @override
  String get saved => 'Disimpan';

  @override
  String get adminBarbers => 'Tukang gunting';

  @override
  String get adminBarbersSub => 'Profil, servis, akses aplikasi';

  @override
  String get adminServices => 'Servis';

  @override
  String get adminServicesSub => 'Harga, tempoh, gambar';

  @override
  String get adminClients => 'Pelanggan';

  @override
  String get adminClientsSub => 'Potongan, ganjaran, baucar';

  @override
  String get adminStats => 'Statistik';

  @override
  String get adminStatsSub => 'Tempahan, hasil, tukang gunting terbaik';

  @override
  String get adminSettings => 'Tetapan & kesetiaan';

  @override
  String get adminSettingsSub =>
      'Ganjaran, peraturan tempahan, sepanduk promosi';

  @override
  String get kpiBookingsToday => 'Tempahan hari ini';

  @override
  String get kpiExpectedToday => 'Dijangka hari ini';

  @override
  String get newBarber => 'Tukang gunting baharu';

  @override
  String get editBarber => 'Sunting tukang gunting';

  @override
  String get profileSection => 'Butiran';

  @override
  String get bioLabel => 'Bio';

  @override
  String get photoUrlLabel => 'URL foto (pilihan)';

  @override
  String get photoUrlHint =>
      'Tampal pautan foto. Muat naik tersedia dengan projek Firebase sebenar.';

  @override
  String get activeLabel => 'Dipaparkan kepada pelanggan';

  @override
  String get hiddenLabel => 'tersembunyi';

  @override
  String get servicesOffered => 'Servis yang ditawarkan';

  @override
  String get pickAtLeastOneService => 'Pilih sekurang-kurangnya satu servis.';

  @override
  String get editHours => 'Sunting waktu bekerja';

  @override
  String get appAccess => 'Akses aplikasi';

  @override
  String get accountLinked => 'Ada akses aplikasi (akaun dipautkan)';

  @override
  String get noAppAccess => 'Belum ada akses aplikasi';

  @override
  String invitePending(String email) {
    return 'Jemputan menunggu: $email';
  }

  @override
  String get revoke => 'Batalkan';

  @override
  String get inviteEmail => 'E-mel tukang gunting';

  @override
  String get inviteHint =>
      'Apabila mereka mendaftar dengan e-mel ini, mereka mendapat akses tukang gunting ke agenda dan waktu mereka. Tiada e-mel dihantar; beritahu mereka sahaja.';

  @override
  String get sendInvite => 'Cipta jemputan';

  @override
  String inviteSent(String email) {
    return 'Jemputan dicipta untuk $email';
  }

  @override
  String get malayFallbackHint =>
      'Pilihan: biarkan kosong untuk memaparkan teks Inggeris.';

  @override
  String get newService => 'Servis baharu';

  @override
  String get editService => 'Sunting servis';

  @override
  String get descriptionLabel => 'Penerangan';

  @override
  String get priceAndTime => 'Harga & masa';

  @override
  String get priceLabel => 'Harga';

  @override
  String get invalidPrice => 'Masukkan harga yang sah';

  @override
  String get durationLabel => 'Tempoh';

  @override
  String get pictureSection => 'Gambar';

  @override
  String get searchClients => 'Cari mengikut nama, e-mel atau telefon';

  @override
  String cutsCount(int count) {
    return '$count potongan';
  }

  @override
  String nextRewardIn(int count) {
    return '$count lagi ke ganjaran';
  }

  @override
  String get giveVoucher => 'Beri baucar';

  @override
  String percentOff(int percent) {
    return 'Diskaun $percent%';
  }

  @override
  String get validFor => 'Sah selama';

  @override
  String daysCount(int count) {
    return '$count hari';
  }

  @override
  String voucherGiven(String code, String client) {
    return 'Baucar $code diberi kepada $client';
  }

  @override
  String get noVouchersAdmin => 'Belum ada baucar.';

  @override
  String get loyaltySection => 'Kesetiaan';

  @override
  String get loyaltyEnabled => 'Ganjaran kesetiaan';

  @override
  String loyaltyExplain(int cuts, int percent) {
    return 'Setiap $cuts potongan selesai, pelanggan menerima diskaun $percent% secara automatik.';
  }

  @override
  String get cutsPerReward => 'Potongan setiap ganjaran';

  @override
  String get rewardPercent => 'Diskaun ganjaran';

  @override
  String get voucherValidity => 'Baucar sah selama';

  @override
  String get bookingRules => 'Peraturan tempahan';

  @override
  String get cancelNotice => 'Batal sehingga (sebelum)';

  @override
  String get leadTime => 'Tempah sekurang-kurangnya (awal)';

  @override
  String get promoSection => 'Sepanduk promosi';

  @override
  String get promoActive => 'Papar di Utama';

  @override
  String get promoTitle => 'Tajuk';

  @override
  String get promoSubtitle => 'Subtajuk';

  @override
  String get statsRangeHint =>
      'Termasuk tempahan yang telah dibuat untuk hari-hari akan datang.';

  @override
  String get noStatsYet => 'Belum ada tempahan dalam tempoh ini.';

  @override
  String get kpiRevenue => 'Hasil';

  @override
  String get revenueNote =>
      'Tempahan selesai, selepas baucar. Tunai dikutip di kedai.';

  @override
  String get kpiBookings => 'Tempahan';

  @override
  String get kpiCompleted => 'Selesai';

  @override
  String get kpiBookedAhead => 'Ditempah awal';

  @override
  String get kpiNoShowsCancelled => 'Tidak hadir · dibatalkan';

  @override
  String get cutsByBarber => 'Potongan selesai mengikut tukang gunting';

  @override
  String get bookingsByService => 'Tempahan mengikut servis';

  @override
  String get editProfile => 'Sunting profil';

  @override
  String get phoneLabel => 'Telefon';

  @override
  String get addPhoneHint => 'Tambah nombor telefon anda';

  @override
  String get loyaltyCardTitle => 'Kesetiaan';

  @override
  String cutsProgress(int done, int total) {
    return '$done daripada $total potongan';
  }

  @override
  String rewardRemaining(int count, int percent) {
    return '$count potongan lagi untuk diskaun $percent%';
  }

  @override
  String get myVouchers => 'Baucar';

  @override
  String get showHistory => 'Sejarah';

  @override
  String get showActive => 'Aktif';

  @override
  String get noVouchers =>
      'Belum ada baucar. Selesaikan potongan untuk mendapat ganjaran.';

  @override
  String get noVoucherHistory =>
      'Tiada baucar yang digunakan atau tamat tempoh.';

  @override
  String get offLabel => 'DISKAUN';

  @override
  String get loyaltyReward => 'Ganjaran kesetiaan';

  @override
  String get giftFromShop => 'Hadiah daripada kedai';

  @override
  String expiresOn(String date) {
    return 'Tamat $date';
  }

  @override
  String get voucherReserved => 'Digunakan untuk tempahan akan datang';

  @override
  String get voucherUsed => 'Telah digunakan';

  @override
  String get voucherExpired => 'Tamat tempoh';

  @override
  String get payOnlineSoonDetail =>
      'Bayar dengan kad atau FPX dalam aplikasi. Buat masa ini, bayar di kedai.';

  @override
  String get applyVoucher => 'Guna baucar';

  @override
  String voucherDiscount(int percent) {
    return 'Baucar ($percent%)';
  }

  @override
  String get noVouchersYetHint =>
      'Setiap beberapa potongan, anda mendapat baucar diskaun.';

  @override
  String get voucherUnavailable => 'Baucar itu tidak boleh digunakan lagi.';
}
