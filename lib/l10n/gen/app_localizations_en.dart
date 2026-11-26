// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'The Mankind Barber';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to book your next cut';

  @override
  String get signupTitle => 'Create your account';

  @override
  String get signupSubtitle => 'Book cuts and earn rewards';

  @override
  String get nameLabel => 'Full name';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get createAccount => 'Create account';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get signOut => 'Sign out';

  @override
  String passwordResetSent(String email) {
    return 'We sent a reset link to $email';
  }

  @override
  String get enterEmailFirst => 'Enter your email to reset your password';

  @override
  String get fieldRequired => 'Required';

  @override
  String get invalidEmail => 'Invalid email';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get authErrorInvalidCredentials => 'Wrong email or password';

  @override
  String get authErrorEmailInUse => 'This email is already in use';

  @override
  String get authErrorWeakPassword => 'Password is too weak';

  @override
  String get authErrorNetwork => 'No connection. Check your internet.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please wait a moment.';

  @override
  String get authErrorUnknown => 'Couldn\'t sign in. Please try again.';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navFavorites => 'Favourites';

  @override
  String get navProfile => 'Profile';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navSchedule => 'Hours';

  @override
  String get navAdmin => 'Admin';

  @override
  String helloName(String name) {
    return 'Hello, $name';
  }

  @override
  String get roleClient => 'Client';

  @override
  String get roleBarber => 'Barber';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get loading => 'Loading...';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get retry => 'Try again';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String comingSoonPhase(int phase) {
    return 'This screen will be built in phase $phase.';
  }

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMalay => 'Bahasa Melayu';

  @override
  String get demoModeHint => 'DEMO MODE · tap to fill';

  @override
  String get homeSubtitle => 'Ready for a fresh cut?';

  @override
  String get searchHint => 'Search barbers or services';

  @override
  String get ourBarbers => 'Our barbers';

  @override
  String get ourServices => 'Services';

  @override
  String get seeAll => 'See all';

  @override
  String fromPrice(String price) {
    return 'From $price';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String servicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count services',
      one: '1 service',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get noBarbersTitle => 'No barbers yet';

  @override
  String get noBarbersMessage => 'Please check back soon.';

  @override
  String get searchEmptyTitle => 'No results';

  @override
  String get searchEmptyMessage => 'Try another name or service.';

  @override
  String get filterAll => 'All';

  @override
  String get favoritesEmptyTitle => 'No favourites yet';

  @override
  String get favoritesEmptyMessage =>
      'Tap the heart on a barber to save them here.';

  @override
  String get addFavorite => 'Add to favourites';

  @override
  String get removeFavorite => 'Remove from favourites';

  @override
  String get aboutBarber => 'About';

  @override
  String get chooseDate => 'Choose a day';

  @override
  String get today => 'Today';

  @override
  String get closedDay => 'Closed';

  @override
  String get dayOff => 'Day off';

  @override
  String openHours(String start, String end) {
    return 'Open $start – $end';
  }

  @override
  String breakHours(String start, String end) {
    return 'Break $start – $end';
  }

  @override
  String get bookNow => 'Book now';

  @override
  String get barberNotFound => 'Barber not found';

  @override
  String get navBookings => 'Bookings';

  @override
  String get yourCart => 'Your cart';

  @override
  String get clearCart => 'Clear';

  @override
  String get remove => 'Remove';

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptyMessage => 'Pick a service to get started.';

  @override
  String get browseServices => 'Browse services';

  @override
  String get addAnotherService => 'Add another service';

  @override
  String get viewCart => 'View cart';

  @override
  String cartItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String addToCart(String price) {
    return 'Add to cart · $price';
  }

  @override
  String get addedToCartTitle => 'Added to your cart';

  @override
  String addedToCartMessage(String service, String barber, String when) {
    return '$service with $barber, $when';
  }

  @override
  String get continueToCart => 'Go to cart';

  @override
  String get inYourCart => 'in your cart';

  @override
  String get chooseBarber => 'Choose your barber';

  @override
  String get selectBarberHint => 'Select a barber';

  @override
  String get noBarbersForService => 'No barber offers this service right now.';

  @override
  String get chooseTime => 'Choose a time';

  @override
  String get pickBarberFirst => 'Pick a barber to see available times.';

  @override
  String get noSlotsTitle => 'No free times';

  @override
  String get noSlotsMessage => 'Try another day or barber.';

  @override
  String get morning => 'Morning';

  @override
  String get afternoon => 'Afternoon';

  @override
  String get evening => 'Evening';

  @override
  String get backToBack => 'Back-to-back';

  @override
  String get workingHours => 'Working hours';

  @override
  String get upcomingDaysOff => 'Upcoming days off';

  @override
  String get summary => 'Summary';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get total => 'Total';

  @override
  String get totalDuration => 'Total time';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get payAtShop => 'Pay at the shop';

  @override
  String get payAtShopSubtitle => 'Cash when you arrive';

  @override
  String get payOnline => 'Online payment';

  @override
  String get vouchersSoon => 'Vouchers & rewards: coming soon';

  @override
  String confirmBooking(String price) {
    return 'Confirm booking · $price';
  }

  @override
  String get slotTakenError =>
      'Sorry, one of your times was just taken. Please pick a new time.';

  @override
  String get slotPastError =>
      'One of your times has already passed. Please pick a new time.';

  @override
  String get receipt => 'Receipt';

  @override
  String get bookingConfirmed => 'Booking confirmed!';

  @override
  String get receiptCode => 'Booking code';

  @override
  String get showCodeHint =>
      'Show this code at the counter. Please arrive 5 minutes early.';

  @override
  String payCashAmount(String price) {
    return 'Pay $price in cash at the shop';
  }

  @override
  String get codeCopied => 'Code copied';

  @override
  String get orderNotFound => 'Receipt not found';

  @override
  String get viewMyBookings => 'View my bookings';

  @override
  String get backToHome => 'Back to home';

  @override
  String get myBookings => 'My bookings';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get past => 'Past';

  @override
  String get noUpcomingTitle => 'No upcoming bookings';

  @override
  String get noUpcomingMessage => 'Book a service and it will show up here.';

  @override
  String get noPastTitle => 'No past bookings yet';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusNoShow => 'No-show';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String cancelBookingConfirm(String service, String when) {
    return 'Cancel $service on $when?';
  }

  @override
  String get keepBooking => 'Keep it';

  @override
  String get bookingCancelled => 'Booking cancelled';

  @override
  String cancelTooLate(int hours) {
    return 'Can only be cancelled up to $hours h before';
  }

  @override
  String withBarber(String barber) {
    return 'with $barber';
  }

  @override
  String get agendaAllBarbers => 'All barbers';

  @override
  String agendaBookingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bookings',
      one: '1 booking',
    );
    return '$_temp0';
  }

  @override
  String agendaExpected(String price) {
    return 'Expected $price';
  }

  @override
  String get agendaEmptyTitle => 'No bookings this day';

  @override
  String get agendaEmptyMessage => 'New bookings appear here instantly.';

  @override
  String get agendaHint =>
      'Mark each booking completed after the cut. That\'s what counts towards the client\'s loyalty rewards.';

  @override
  String get markCompleted => 'Completed';

  @override
  String get markNoShow => 'No-show';

  @override
  String get confirm => 'Confirm';

  @override
  String confirmNoShow(String client) {
    return 'Mark $client as a no-show?';
  }

  @override
  String confirmShopCancel(String client) {
    return 'Cancel $client\'s booking? The time becomes free again.';
  }

  @override
  String markedCompleted(String client, int count) {
    return 'Done! $client now has $count cuts.';
  }

  @override
  String get rewardEarnedTitle => 'Reward earned!';

  @override
  String rewardEarnedMessage(
    String client,
    int count,
    int percent,
    String code,
  ) {
    return '$client reached $count cuts and got a $percent% voucher ($code).';
  }

  @override
  String get done => 'Done';

  @override
  String get noBarberProfile =>
      'This account isn\'t linked to a barber profile yet.';

  @override
  String get voucherApplied => 'Voucher applied';

  @override
  String get addBreak => 'Break';

  @override
  String get daysOffTitle => 'Days off';

  @override
  String get addDayOff => 'Add day off';

  @override
  String get noDaysOff => 'No days off planned.';

  @override
  String get invalidHours =>
      'Check the times: closing must be after opening, and breaks inside working hours.';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get adminBarbers => 'Barbers';

  @override
  String get adminBarbersSub => 'Profiles, services, app access';

  @override
  String get adminServices => 'Services';

  @override
  String get adminServicesSub => 'Prices, durations, pictures';

  @override
  String get adminClients => 'Clients';

  @override
  String get adminClientsSub => 'Cuts, rewards, vouchers';

  @override
  String get adminStats => 'Statistics';

  @override
  String get adminStatsSub => 'Bookings, revenue, top barber';

  @override
  String get adminSettings => 'Settings & loyalty';

  @override
  String get adminSettingsSub => 'Rewards, booking rules, promo banner';

  @override
  String get kpiBookingsToday => 'Bookings today';

  @override
  String get kpiExpectedToday => 'Expected today';

  @override
  String get newBarber => 'New barber';

  @override
  String get editBarber => 'Edit barber';

  @override
  String get profileSection => 'Details';

  @override
  String get bioLabel => 'Bio';

  @override
  String get photoUrlLabel => 'Photo URL (optional)';

  @override
  String get photoUrlHint =>
      'Paste a link to a photo. Uploads come with the real Firebase project.';

  @override
  String get activeLabel => 'Visible to clients';

  @override
  String get hiddenLabel => 'hidden';

  @override
  String get servicesOffered => 'Services offered';

  @override
  String get pickAtLeastOneService => 'Pick at least one service.';

  @override
  String get editHours => 'Edit working hours';

  @override
  String get appAccess => 'App access';

  @override
  String get accountLinked => 'Has app access (account linked)';

  @override
  String get noAppAccess => 'No app access yet';

  @override
  String invitePending(String email) {
    return 'Invite pending: $email';
  }

  @override
  String get revoke => 'Revoke';

  @override
  String get inviteEmail => 'Barber\'s email';

  @override
  String get inviteHint =>
      'When they sign up with this email they get barber access to their own agenda and hours. No email is sent; just tell them.';

  @override
  String get sendInvite => 'Create invite';

  @override
  String inviteSent(String email) {
    return 'Invite created for $email';
  }

  @override
  String get malayFallbackHint =>
      'Optional: leave empty to show the English text.';

  @override
  String get newService => 'New service';

  @override
  String get editService => 'Edit service';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get priceAndTime => 'Price & time';

  @override
  String get priceLabel => 'Price';

  @override
  String get invalidPrice => 'Enter a valid price';

  @override
  String get durationLabel => 'Duration';

  @override
  String get pictureSection => 'Picture';

  @override
  String get searchClients => 'Search by name, email or phone';

  @override
  String cutsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cuts',
      one: '1 cut',
    );
    return '$_temp0';
  }

  @override
  String nextRewardIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to next reward',
      one: '1 to next reward',
    );
    return '$_temp0';
  }

  @override
  String get giveVoucher => 'Give a voucher';

  @override
  String percentOff(int percent) {
    return '$percent% off';
  }

  @override
  String get validFor => 'Valid for';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String voucherGiven(String code, String client) {
    return 'Voucher $code given to $client';
  }

  @override
  String get noVouchersAdmin => 'No vouchers yet.';

  @override
  String get loyaltySection => 'Loyalty';

  @override
  String get loyaltyEnabled => 'Loyalty rewards';

  @override
  String loyaltyExplain(int cuts, int percent) {
    return 'Every $cuts completed cuts, the client automatically gets $percent% off.';
  }

  @override
  String get cutsPerReward => 'Cuts per reward';

  @override
  String get rewardPercent => 'Reward discount';

  @override
  String get voucherValidity => 'Voucher valid for';

  @override
  String get bookingRules => 'Booking rules';

  @override
  String get cancelNotice => 'Cancel up to (before)';

  @override
  String get leadTime => 'Book at least (ahead)';

  @override
  String get promoSection => 'Promo banner';

  @override
  String get promoActive => 'Show on Home';

  @override
  String get promoTitle => 'Title';

  @override
  String get promoSubtitle => 'Subtitle';

  @override
  String get statsRangeHint =>
      'Includes bookings already made for the coming days.';

  @override
  String get noStatsYet => 'No bookings in this period yet.';

  @override
  String get kpiRevenue => 'Revenue';

  @override
  String get revenueNote =>
      'Completed bookings, after vouchers. Cash is collected at the shop.';

  @override
  String get kpiBookings => 'Bookings';

  @override
  String get kpiCompleted => 'Completed';

  @override
  String get kpiBookedAhead => 'Booked ahead';

  @override
  String get kpiNoShowsCancelled => 'No-shows · cancelled';

  @override
  String get cutsByBarber => 'Completed cuts by barber';

  @override
  String get bookingsByService => 'Bookings by service';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get addPhoneHint => 'Add your phone number';

  @override
  String get loyaltyCardTitle => 'Loyalty';

  @override
  String cutsProgress(int done, int total) {
    return '$done of $total cuts';
  }

  @override
  String rewardRemaining(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more cuts to unlock $percent% off',
      one: '1 more cut to unlock $percent% off',
    );
    return '$_temp0';
  }

  @override
  String get myVouchers => 'Vouchers';

  @override
  String get showHistory => 'History';

  @override
  String get showActive => 'Active';

  @override
  String get noVouchers => 'No vouchers yet. Complete cuts to earn rewards.';

  @override
  String get noVoucherHistory => 'No used or expired vouchers.';

  @override
  String get offLabel => 'OFF';

  @override
  String get loyaltyReward => 'Loyalty reward';

  @override
  String get giftFromShop => 'Gift from the shop';

  @override
  String expiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String get voucherReserved => 'Applied to an upcoming booking';

  @override
  String get voucherUsed => 'Used';

  @override
  String get voucherExpired => 'Expired';

  @override
  String get payOnlineSoonDetail =>
      'Pay by card or FPX in the app. For now, pay at the shop.';

  @override
  String get applyVoucher => 'Apply a voucher';

  @override
  String voucherDiscount(int percent) {
    return 'Voucher ($percent%)';
  }

  @override
  String get noVouchersYetHint => 'Every few cuts you earn a discount voucher.';

  @override
  String get voucherUnavailable => 'That voucher can\'t be used any more.';
}
