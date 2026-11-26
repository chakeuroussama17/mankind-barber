import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ms.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ms'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'The Mankind Barber'**
  String get appName;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to book your next cut'**
  String get loginSubtitle;

  /// No description provided for @signupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get signupTitle;

  /// No description provided for @signupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Book cuts and earn rewards'**
  String get signupSubtitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get nameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get orContinueWith;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @passwordResetSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a reset link to {email}'**
  String passwordResetSent(String email);

  /// No description provided for @enterEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter your email to reset your password'**
  String get enterEmailFirst;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already in use'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in. Please try again.'**
  String get authErrorUnknown;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get navFavorites;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navAgenda.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get navAgenda;

  /// No description provided for @navSchedule.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get navSchedule;

  /// No description provided for @navAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get navAdmin;

  /// No description provided for @helloName.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloName(String name);

  /// No description provided for @roleClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get roleClient;

  /// No description provided for @roleBarber.
  ///
  /// In en, this message translates to:
  /// **'Barber'**
  String get roleBarber;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneric;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @comingSoonPhase.
  ///
  /// In en, this message translates to:
  /// **'This screen will be built in phase {phase}.'**
  String comingSoonPhase(int phase);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageMalay.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Melayu'**
  String get languageMalay;

  /// No description provided for @demoModeHint.
  ///
  /// In en, this message translates to:
  /// **'DEMO MODE · tap to fill'**
  String get demoModeHint;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ready for a fresh cut?'**
  String get homeSubtitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search barbers or services'**
  String get searchHint;

  /// No description provided for @ourBarbers.
  ///
  /// In en, this message translates to:
  /// **'Our barbers'**
  String get ourBarbers;

  /// No description provided for @ourServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get ourServices;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @fromPrice.
  ///
  /// In en, this message translates to:
  /// **'From {price}'**
  String fromPrice(String price);

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String reviewsCount(int count);

  /// No description provided for @servicesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 service} other{{count} services}}'**
  String servicesCount(int count);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String durationHours(int hours);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @noBarbersTitle.
  ///
  /// In en, this message translates to:
  /// **'No barbers yet'**
  String get noBarbersTitle;

  /// No description provided for @noBarbersMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check back soon.'**
  String get noBarbersMessage;

  /// No description provided for @searchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get searchEmptyTitle;

  /// No description provided for @searchEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another name or service.'**
  String get searchEmptyMessage;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No favourites yet'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a barber to save them here.'**
  String get favoritesEmptyMessage;

  /// No description provided for @addFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get addFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get removeFavorite;

  /// No description provided for @aboutBarber.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutBarber;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a day'**
  String get chooseDate;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @closedDay.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closedDay;

  /// No description provided for @dayOff.
  ///
  /// In en, this message translates to:
  /// **'Day off'**
  String get dayOff;

  /// No description provided for @openHours.
  ///
  /// In en, this message translates to:
  /// **'Open {start} – {end}'**
  String openHours(String start, String end);

  /// No description provided for @breakHours.
  ///
  /// In en, this message translates to:
  /// **'Break {start} – {end}'**
  String breakHours(String start, String end);

  /// No description provided for @bookNow.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get bookNow;

  /// No description provided for @barberNotFound.
  ///
  /// In en, this message translates to:
  /// **'Barber not found'**
  String get barberNotFound;

  /// No description provided for @navBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get navBookings;

  /// No description provided for @yourCart.
  ///
  /// In en, this message translates to:
  /// **'Your cart'**
  String get yourCart;

  /// No description provided for @clearCart.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearCart;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @cartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmptyTitle;

  /// No description provided for @cartEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick a service to get started.'**
  String get cartEmptyMessage;

  /// No description provided for @browseServices.
  ///
  /// In en, this message translates to:
  /// **'Browse services'**
  String get browseServices;

  /// No description provided for @addAnotherService.
  ///
  /// In en, this message translates to:
  /// **'Add another service'**
  String get addAnotherService;

  /// No description provided for @viewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get viewCart;

  /// No description provided for @cartItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String cartItemsCount(int count);

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart · {price}'**
  String addToCart(String price);

  /// No description provided for @addedToCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Added to your cart'**
  String get addedToCartTitle;

  /// No description provided for @addedToCartMessage.
  ///
  /// In en, this message translates to:
  /// **'{service} with {barber}, {when}'**
  String addedToCartMessage(String service, String barber, String when);

  /// No description provided for @continueToCart.
  ///
  /// In en, this message translates to:
  /// **'Go to cart'**
  String get continueToCart;

  /// No description provided for @inYourCart.
  ///
  /// In en, this message translates to:
  /// **'in your cart'**
  String get inYourCart;

  /// No description provided for @chooseBarber.
  ///
  /// In en, this message translates to:
  /// **'Choose your barber'**
  String get chooseBarber;

  /// No description provided for @selectBarberHint.
  ///
  /// In en, this message translates to:
  /// **'Select a barber'**
  String get selectBarberHint;

  /// No description provided for @noBarbersForService.
  ///
  /// In en, this message translates to:
  /// **'No barber offers this service right now.'**
  String get noBarbersForService;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get chooseTime;

  /// No description provided for @pickBarberFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick a barber to see available times.'**
  String get pickBarberFirst;

  /// No description provided for @noSlotsTitle.
  ///
  /// In en, this message translates to:
  /// **'No free times'**
  String get noSlotsTitle;

  /// No description provided for @noSlotsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another day or barber.'**
  String get noSlotsMessage;

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @afternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get afternoon;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @backToBack.
  ///
  /// In en, this message translates to:
  /// **'Back-to-back'**
  String get backToBack;

  /// No description provided for @workingHours.
  ///
  /// In en, this message translates to:
  /// **'Working hours'**
  String get workingHours;

  /// No description provided for @upcomingDaysOff.
  ///
  /// In en, this message translates to:
  /// **'Upcoming days off'**
  String get upcomingDaysOff;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @totalDuration.
  ///
  /// In en, this message translates to:
  /// **'Total time'**
  String get totalDuration;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @payAtShop.
  ///
  /// In en, this message translates to:
  /// **'Pay at the shop'**
  String get payAtShop;

  /// No description provided for @payAtShopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cash when you arrive'**
  String get payAtShopSubtitle;

  /// No description provided for @payOnline.
  ///
  /// In en, this message translates to:
  /// **'Online payment'**
  String get payOnline;

  /// No description provided for @vouchersSoon.
  ///
  /// In en, this message translates to:
  /// **'Vouchers & rewards: coming soon'**
  String get vouchersSoon;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking · {price}'**
  String confirmBooking(String price);

  /// No description provided for @slotTakenError.
  ///
  /// In en, this message translates to:
  /// **'Sorry, one of your times was just taken. Please pick a new time.'**
  String get slotTakenError;

  /// No description provided for @slotPastError.
  ///
  /// In en, this message translates to:
  /// **'One of your times has already passed. Please pick a new time.'**
  String get slotPastError;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @bookingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed!'**
  String get bookingConfirmed;

  /// No description provided for @receiptCode.
  ///
  /// In en, this message translates to:
  /// **'Booking code'**
  String get receiptCode;

  /// No description provided for @showCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Show this code at the counter. Please arrive 5 minutes early.'**
  String get showCodeHint;

  /// No description provided for @payCashAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {price} in cash at the shop'**
  String payCashAmount(String price);

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get codeCopied;

  /// No description provided for @orderNotFound.
  ///
  /// In en, this message translates to:
  /// **'Receipt not found'**
  String get orderNotFound;

  /// No description provided for @viewMyBookings.
  ///
  /// In en, this message translates to:
  /// **'View my bookings'**
  String get viewMyBookings;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get myBookings;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @past.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get past;

  /// No description provided for @noUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'No upcoming bookings'**
  String get noUpcomingTitle;

  /// No description provided for @noUpcomingMessage.
  ///
  /// In en, this message translates to:
  /// **'Book a service and it will show up here.'**
  String get noUpcomingMessage;

  /// No description provided for @noPastTitle.
  ///
  /// In en, this message translates to:
  /// **'No past bookings yet'**
  String get noPastTitle;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusNoShow.
  ///
  /// In en, this message translates to:
  /// **'No-show'**
  String get statusNoShow;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @cancelBookingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel {service} on {when}?'**
  String cancelBookingConfirm(String service, String when);

  /// No description provided for @keepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepBooking;

  /// No description provided for @bookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get bookingCancelled;

  /// No description provided for @cancelTooLate.
  ///
  /// In en, this message translates to:
  /// **'Can only be cancelled up to {hours} h before'**
  String cancelTooLate(int hours);

  /// No description provided for @withBarber.
  ///
  /// In en, this message translates to:
  /// **'with {barber}'**
  String withBarber(String barber);

  /// No description provided for @agendaAllBarbers.
  ///
  /// In en, this message translates to:
  /// **'All barbers'**
  String get agendaAllBarbers;

  /// No description provided for @agendaBookingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 booking} other{{count} bookings}}'**
  String agendaBookingsCount(int count);

  /// No description provided for @agendaExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected {price}'**
  String agendaExpected(String price);

  /// No description provided for @agendaEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No bookings this day'**
  String get agendaEmptyTitle;

  /// No description provided for @agendaEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'New bookings appear here instantly.'**
  String get agendaEmptyMessage;

  /// No description provided for @agendaHint.
  ///
  /// In en, this message translates to:
  /// **'Mark each booking completed after the cut. That\'s what counts towards the client\'s loyalty rewards.'**
  String get agendaHint;

  /// No description provided for @markCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get markCompleted;

  /// No description provided for @markNoShow.
  ///
  /// In en, this message translates to:
  /// **'No-show'**
  String get markNoShow;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @confirmNoShow.
  ///
  /// In en, this message translates to:
  /// **'Mark {client} as a no-show?'**
  String confirmNoShow(String client);

  /// No description provided for @confirmShopCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel {client}\'s booking? The time becomes free again.'**
  String confirmShopCancel(String client);

  /// No description provided for @markedCompleted.
  ///
  /// In en, this message translates to:
  /// **'Done! {client} now has {count} cuts.'**
  String markedCompleted(String client, int count);

  /// No description provided for @rewardEarnedTitle.
  ///
  /// In en, this message translates to:
  /// **'Reward earned!'**
  String get rewardEarnedTitle;

  /// No description provided for @rewardEarnedMessage.
  ///
  /// In en, this message translates to:
  /// **'{client} reached {count} cuts and got a {percent}% voucher ({code}).'**
  String rewardEarnedMessage(
    String client,
    int count,
    int percent,
    String code,
  );

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @noBarberProfile.
  ///
  /// In en, this message translates to:
  /// **'This account isn\'t linked to a barber profile yet.'**
  String get noBarberProfile;

  /// No description provided for @voucherApplied.
  ///
  /// In en, this message translates to:
  /// **'Voucher applied'**
  String get voucherApplied;

  /// No description provided for @addBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get addBreak;

  /// No description provided for @daysOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Days off'**
  String get daysOffTitle;

  /// No description provided for @addDayOff.
  ///
  /// In en, this message translates to:
  /// **'Add day off'**
  String get addDayOff;

  /// No description provided for @noDaysOff.
  ///
  /// In en, this message translates to:
  /// **'No days off planned.'**
  String get noDaysOff;

  /// No description provided for @invalidHours.
  ///
  /// In en, this message translates to:
  /// **'Check the times: closing must be after opening, and breaks inside working hours.'**
  String get invalidHours;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @adminBarbers.
  ///
  /// In en, this message translates to:
  /// **'Barbers'**
  String get adminBarbers;

  /// No description provided for @adminBarbersSub.
  ///
  /// In en, this message translates to:
  /// **'Profiles, services, app access'**
  String get adminBarbersSub;

  /// No description provided for @adminServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get adminServices;

  /// No description provided for @adminServicesSub.
  ///
  /// In en, this message translates to:
  /// **'Prices, durations, pictures'**
  String get adminServicesSub;

  /// No description provided for @adminClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get adminClients;

  /// No description provided for @adminClientsSub.
  ///
  /// In en, this message translates to:
  /// **'Cuts, rewards, vouchers'**
  String get adminClientsSub;

  /// No description provided for @adminStats.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get adminStats;

  /// No description provided for @adminStatsSub.
  ///
  /// In en, this message translates to:
  /// **'Bookings, revenue, top barber'**
  String get adminStatsSub;

  /// No description provided for @adminSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings & loyalty'**
  String get adminSettings;

  /// No description provided for @adminSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Rewards, booking rules, promo banner'**
  String get adminSettingsSub;

  /// No description provided for @kpiBookingsToday.
  ///
  /// In en, this message translates to:
  /// **'Bookings today'**
  String get kpiBookingsToday;

  /// No description provided for @kpiExpectedToday.
  ///
  /// In en, this message translates to:
  /// **'Expected today'**
  String get kpiExpectedToday;

  /// No description provided for @newBarber.
  ///
  /// In en, this message translates to:
  /// **'New barber'**
  String get newBarber;

  /// No description provided for @editBarber.
  ///
  /// In en, this message translates to:
  /// **'Edit barber'**
  String get editBarber;

  /// No description provided for @profileSection.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get profileSection;

  /// No description provided for @bioLabel.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bioLabel;

  /// No description provided for @photoUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo URL (optional)'**
  String get photoUrlLabel;

  /// No description provided for @photoUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a link to a photo. Uploads come with the real Firebase project.'**
  String get photoUrlHint;

  /// No description provided for @activeLabel.
  ///
  /// In en, this message translates to:
  /// **'Visible to clients'**
  String get activeLabel;

  /// No description provided for @hiddenLabel.
  ///
  /// In en, this message translates to:
  /// **'hidden'**
  String get hiddenLabel;

  /// No description provided for @servicesOffered.
  ///
  /// In en, this message translates to:
  /// **'Services offered'**
  String get servicesOffered;

  /// No description provided for @pickAtLeastOneService.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one service.'**
  String get pickAtLeastOneService;

  /// No description provided for @editHours.
  ///
  /// In en, this message translates to:
  /// **'Edit working hours'**
  String get editHours;

  /// No description provided for @appAccess.
  ///
  /// In en, this message translates to:
  /// **'App access'**
  String get appAccess;

  /// No description provided for @accountLinked.
  ///
  /// In en, this message translates to:
  /// **'Has app access (account linked)'**
  String get accountLinked;

  /// No description provided for @noAppAccess.
  ///
  /// In en, this message translates to:
  /// **'No app access yet'**
  String get noAppAccess;

  /// No description provided for @invitePending.
  ///
  /// In en, this message translates to:
  /// **'Invite pending: {email}'**
  String invitePending(String email);

  /// No description provided for @revoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get revoke;

  /// No description provided for @inviteEmail.
  ///
  /// In en, this message translates to:
  /// **'Barber\'s email'**
  String get inviteEmail;

  /// No description provided for @inviteHint.
  ///
  /// In en, this message translates to:
  /// **'When they sign up with this email they get barber access to their own agenda and hours. No email is sent; just tell them.'**
  String get inviteHint;

  /// No description provided for @sendInvite.
  ///
  /// In en, this message translates to:
  /// **'Create invite'**
  String get sendInvite;

  /// No description provided for @inviteSent.
  ///
  /// In en, this message translates to:
  /// **'Invite created for {email}'**
  String inviteSent(String email);

  /// No description provided for @malayFallbackHint.
  ///
  /// In en, this message translates to:
  /// **'Optional: leave empty to show the English text.'**
  String get malayFallbackHint;

  /// No description provided for @newService.
  ///
  /// In en, this message translates to:
  /// **'New service'**
  String get newService;

  /// No description provided for @editService.
  ///
  /// In en, this message translates to:
  /// **'Edit service'**
  String get editService;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @priceAndTime.
  ///
  /// In en, this message translates to:
  /// **'Price & time'**
  String get priceAndTime;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// No description provided for @invalidPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price'**
  String get invalidPrice;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @pictureSection.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get pictureSection;

  /// No description provided for @searchClients.
  ///
  /// In en, this message translates to:
  /// **'Search by name, email or phone'**
  String get searchClients;

  /// No description provided for @cutsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cut} other{{count} cuts}}'**
  String cutsCount(int count);

  /// No description provided for @nextRewardIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to next reward} other{{count} to next reward}}'**
  String nextRewardIn(int count);

  /// No description provided for @giveVoucher.
  ///
  /// In en, this message translates to:
  /// **'Give a voucher'**
  String get giveVoucher;

  /// No description provided for @percentOff.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String percentOff(int percent);

  /// No description provided for @validFor.
  ///
  /// In en, this message translates to:
  /// **'Valid for'**
  String get validFor;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// No description provided for @voucherGiven.
  ///
  /// In en, this message translates to:
  /// **'Voucher {code} given to {client}'**
  String voucherGiven(String code, String client);

  /// No description provided for @noVouchersAdmin.
  ///
  /// In en, this message translates to:
  /// **'No vouchers yet.'**
  String get noVouchersAdmin;

  /// No description provided for @loyaltySection.
  ///
  /// In en, this message translates to:
  /// **'Loyalty'**
  String get loyaltySection;

  /// No description provided for @loyaltyEnabled.
  ///
  /// In en, this message translates to:
  /// **'Loyalty rewards'**
  String get loyaltyEnabled;

  /// No description provided for @loyaltyExplain.
  ///
  /// In en, this message translates to:
  /// **'Every {cuts} completed cuts, the client automatically gets {percent}% off.'**
  String loyaltyExplain(int cuts, int percent);

  /// No description provided for @cutsPerReward.
  ///
  /// In en, this message translates to:
  /// **'Cuts per reward'**
  String get cutsPerReward;

  /// No description provided for @rewardPercent.
  ///
  /// In en, this message translates to:
  /// **'Reward discount'**
  String get rewardPercent;

  /// No description provided for @voucherValidity.
  ///
  /// In en, this message translates to:
  /// **'Voucher valid for'**
  String get voucherValidity;

  /// No description provided for @bookingRules.
  ///
  /// In en, this message translates to:
  /// **'Booking rules'**
  String get bookingRules;

  /// No description provided for @cancelNotice.
  ///
  /// In en, this message translates to:
  /// **'Cancel up to (before)'**
  String get cancelNotice;

  /// No description provided for @leadTime.
  ///
  /// In en, this message translates to:
  /// **'Book at least (ahead)'**
  String get leadTime;

  /// No description provided for @promoSection.
  ///
  /// In en, this message translates to:
  /// **'Promo banner'**
  String get promoSection;

  /// No description provided for @promoActive.
  ///
  /// In en, this message translates to:
  /// **'Show on Home'**
  String get promoActive;

  /// No description provided for @promoTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get promoTitle;

  /// No description provided for @promoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subtitle'**
  String get promoSubtitle;

  /// No description provided for @statsRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Includes bookings already made for the coming days.'**
  String get statsRangeHint;

  /// No description provided for @noStatsYet.
  ///
  /// In en, this message translates to:
  /// **'No bookings in this period yet.'**
  String get noStatsYet;

  /// No description provided for @kpiRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get kpiRevenue;

  /// No description provided for @revenueNote.
  ///
  /// In en, this message translates to:
  /// **'Completed bookings, after vouchers. Cash is collected at the shop.'**
  String get revenueNote;

  /// No description provided for @kpiBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get kpiBookings;

  /// No description provided for @kpiCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get kpiCompleted;

  /// No description provided for @kpiBookedAhead.
  ///
  /// In en, this message translates to:
  /// **'Booked ahead'**
  String get kpiBookedAhead;

  /// No description provided for @kpiNoShowsCancelled.
  ///
  /// In en, this message translates to:
  /// **'No-shows · cancelled'**
  String get kpiNoShowsCancelled;

  /// No description provided for @cutsByBarber.
  ///
  /// In en, this message translates to:
  /// **'Completed cuts by barber'**
  String get cutsByBarber;

  /// No description provided for @bookingsByService.
  ///
  /// In en, this message translates to:
  /// **'Bookings by service'**
  String get bookingsByService;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @addPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Add your phone number'**
  String get addPhoneHint;

  /// No description provided for @loyaltyCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Loyalty'**
  String get loyaltyCardTitle;

  /// No description provided for @cutsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} cuts'**
  String cutsProgress(int done, int total);

  /// No description provided for @rewardRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more cut to unlock {percent}% off} other{{count} more cuts to unlock {percent}% off}}'**
  String rewardRemaining(int count, int percent);

  /// No description provided for @myVouchers.
  ///
  /// In en, this message translates to:
  /// **'Vouchers'**
  String get myVouchers;

  /// No description provided for @showHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get showHistory;

  /// No description provided for @showActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get showActive;

  /// No description provided for @noVouchers.
  ///
  /// In en, this message translates to:
  /// **'No vouchers yet. Complete cuts to earn rewards.'**
  String get noVouchers;

  /// No description provided for @noVoucherHistory.
  ///
  /// In en, this message translates to:
  /// **'No used or expired vouchers.'**
  String get noVoucherHistory;

  /// No description provided for @offLabel.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get offLabel;

  /// No description provided for @loyaltyReward.
  ///
  /// In en, this message translates to:
  /// **'Loyalty reward'**
  String get loyaltyReward;

  /// No description provided for @giftFromShop.
  ///
  /// In en, this message translates to:
  /// **'Gift from the shop'**
  String get giftFromShop;

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String expiresOn(String date);

  /// No description provided for @voucherReserved.
  ///
  /// In en, this message translates to:
  /// **'Applied to an upcoming booking'**
  String get voucherReserved;

  /// No description provided for @voucherUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get voucherUsed;

  /// No description provided for @voucherExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get voucherExpired;

  /// No description provided for @payOnlineSoonDetail.
  ///
  /// In en, this message translates to:
  /// **'Pay by card or FPX in the app. For now, pay at the shop.'**
  String get payOnlineSoonDetail;

  /// No description provided for @applyVoucher.
  ///
  /// In en, this message translates to:
  /// **'Apply a voucher'**
  String get applyVoucher;

  /// No description provided for @voucherDiscount.
  ///
  /// In en, this message translates to:
  /// **'Voucher ({percent}%)'**
  String voucherDiscount(int percent);

  /// No description provided for @noVouchersYetHint.
  ///
  /// In en, this message translates to:
  /// **'Every few cuts you earn a discount voucher.'**
  String get noVouchersYetHint;

  /// No description provided for @voucherUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That voucher can\'t be used any more.'**
  String get voucherUnavailable;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ms'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ms':
      return AppLocalizationsMs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
