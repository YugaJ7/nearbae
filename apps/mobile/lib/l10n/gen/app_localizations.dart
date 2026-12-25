import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// Application name shown in OS task switcher and logo semantic label.
  ///
  /// In en, this message translates to:
  /// **'Nearbae'**
  String get app_title;

  /// Non-blocking banner shown when the backend is waking up from cold start.
  ///
  /// In en, this message translates to:
  /// **'Connecting to Nearbae…'**
  String get app_connecting_banner;

  /// Headline on the Phase 1 placeholder home screen.
  ///
  /// In en, this message translates to:
  /// **'Nearbae is getting ready'**
  String get home_placeholder_title;

  /// Supporting copy on the Phase 1 placeholder home screen.
  ///
  /// In en, this message translates to:
  /// **'Pool quick-commerce orders with neighbours in your hostel, PG or flat.'**
  String get home_placeholder_body;

  /// Section label above the theme mode selector chips.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get home_placeholder_theme_label;

  /// Option to follow the device system theme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settings_theme_system;

  /// Option to force light theme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settings_theme_light;

  /// Option to force dark theme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settings_theme_dark;

  /// Tagline shown beneath the Nearbae logo on the splash screen.
  ///
  /// In en, this message translates to:
  /// **'Your ₹50 craving, without the ₹30 fee.'**
  String get splash_tagline;

  /// Primary call-to-action button on the splash screen.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get splash_get_started;

  /// Screen-reader semantic label for the Nearbae logo on the splash screen.
  ///
  /// In en, this message translates to:
  /// **'Nearbae logo'**
  String get splash_logo_label;

  /// Progress counter showing the current onboarding page out of total pages.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String onboarding_step_counter(int current, int total);

  /// Button to skip the remaining onboarding pages and go to sign in.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboarding_skip;

  /// Button to advance to the next onboarding page.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboarding_next;

  /// Primary button on the final onboarding page to proceed to sign in.
  ///
  /// In en, this message translates to:
  /// **'Continue to sign in'**
  String get onboarding_continue_to_sign_in;

  /// Headline on the first onboarding page about saving delivery fees.
  ///
  /// In en, this message translates to:
  /// **'Skip the delivery fee.'**
  String get onboarding_fee_title;

  /// Body copy on the first onboarding page explaining how pooling orders avoids delivery fees.
  ///
  /// In en, this message translates to:
  /// **'Add your small order to a neighbour’s and reach the free-delivery minimum together.'**
  String get onboarding_fee_body;

  /// Example savings badge shown on the first onboarding page.
  ///
  /// In en, this message translates to:
  /// **'₹50 snack · ₹30 fee saved'**
  String get onboarding_fee_hint;

  /// Screen-reader label for the receipt illustration on the first onboarding page.
  ///
  /// In en, this message translates to:
  /// **'A receipt with an extra item added'**
  String get onboarding_fee_illustration_label;

  /// Headline on the second onboarding page about discovering nearby neighbours.
  ///
  /// In en, this message translates to:
  /// **'Find someone nearby.'**
  String get onboarding_neighbours_title;

  /// Body copy on the second onboarding page explaining how to join a neighbour's live order.
  ///
  /// In en, this message translates to:
  /// **'See verified neighbours with a live order. Tap to ask if they can add your item.'**
  String get onboarding_neighbours_body;

  /// Hint text below the map illustration on the second onboarding page.
  ///
  /// In en, this message translates to:
  /// **'Closest neighbours appear first'**
  String get onboarding_neighbours_hint;

  /// Marker label representing the current user on the second onboarding page illustration.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get onboarding_neighbours_you;

  /// Sample neighbour name shown on the second onboarding page illustration.
  ///
  /// In en, this message translates to:
  /// **'Riya'**
  String get onboarding_neighbours_sample_name_one;

  /// Second sample neighbour name shown on the second onboarding page illustration.
  ///
  /// In en, this message translates to:
  /// **'Kunal'**
  String get onboarding_neighbours_sample_name_two;

  /// Screen-reader label for the nearby neighbours map illustration on the second onboarding page.
  ///
  /// In en, this message translates to:
  /// **'A map showing you and two neighbours close by'**
  String get onboarding_neighbours_illustration_label;

  /// Headline on the third onboarding page about safety and trust.
  ///
  /// In en, this message translates to:
  /// **'Pool orders safely.'**
  String get onboarding_safely_title;

  /// Body copy on the third onboarding page explaining safe pooling practices.
  ///
  /// In en, this message translates to:
  /// **'Join a verified circle. Agree on payment first and meet at a shared spot.'**
  String get onboarding_safely_body;

  /// Clarifying note on the third onboarding page that actual orders happen in external delivery apps.
  ///
  /// In en, this message translates to:
  /// **'Users order in the official apps. Nearbae helps you find each other.'**
  String get onboarding_safely_hint;

  /// Screen-reader label for the safety shield illustration on the third onboarding page.
  ///
  /// In en, this message translates to:
  /// **'A shield with a check mark'**
  String get onboarding_safely_illustration_label;

  /// Headline on the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Nearbae'**
  String get auth_signin_title;

  /// Supporting copy on the sign-in screen explaining passwordless sign-in options.
  ///
  /// In en, this message translates to:
  /// **'Use your Google account or get a sign-in link by email. No password needed.'**
  String get auth_signin_body;

  /// Button label to sign in using Google.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get auth_signin_google;

  /// Button label to sign in using an email link.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get auth_signin_email;

  /// Minimum age notice shown on the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Nearbae is only for people aged 18 or older.'**
  String get auth_signin_age_note;

  /// Error message shown when Google sign-in fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t sign in with Google. Please try again.'**
  String get auth_signin_google_failed;

  /// Loading status message shown while completing sign-in.
  ///
  /// In en, this message translates to:
  /// **'Signing you in…'**
  String get auth_signing_in;

  /// Headline on the Enter email screen.
  ///
  /// In en, this message translates to:
  /// **'What’s your email?'**
  String get auth_email_title;

  /// Supporting copy on the Enter email screen.
  ///
  /// In en, this message translates to:
  /// **'We’ll send you a link to sign in. No password needed.'**
  String get auth_email_body;

  /// Label for the email input field on the Enter email screen.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get auth_email_field_label;

  /// Placeholder hint inside the email input field.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get auth_email_field_hint;

  /// Validation error shown when the entered email address is invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get auth_email_invalid;

  /// Submit button on the Enter email screen to send the sign-in link.
  ///
  /// In en, this message translates to:
  /// **'Send sign-in link'**
  String get auth_email_send;

  /// Headline on the Check your email screen after requesting a sign-in link.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get auth_check_title;

  /// Body on the Check your email screen; {email} is the address the link was sent to.
  ///
  /// In en, this message translates to:
  /// **'We sent a sign-in link to {email}. Open it on this phone to continue.'**
  String auth_check_body(String email);

  /// Button on the Check your email screen to launch the device's default email app.
  ///
  /// In en, this message translates to:
  /// **'Open mail app'**
  String get auth_check_open_mail;

  /// Message shown when no email app can be opened from the Check your email screen.
  ///
  /// In en, this message translates to:
  /// **'No email app found. Open your email to find the link.'**
  String get auth_check_no_mail_app;

  /// Button on the Check your email screen to request another sign-in link.
  ///
  /// In en, this message translates to:
  /// **'Resend link'**
  String get auth_check_resend;

  /// Disabled resend button label showing the cooldown countdown in seconds.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds} s'**
  String auth_check_resend_in(int seconds);

  /// Confirmation message shown after resending the sign-in link.
  ///
  /// In en, this message translates to:
  /// **'New link sent.'**
  String get auth_check_resent;

  /// Secondary button on the Check your email screen to return and enter another email address.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get auth_check_change_email;

  /// Headline on the screen shown when an email sign-in link has expired or is invalid.
  ///
  /// In en, this message translates to:
  /// **'Link expired or invalid'**
  String get auth_link_invalid_title;

  /// Explanation shown when an email sign-in link cannot be used.
  ///
  /// In en, this message translates to:
  /// **'Sign-in links work once and expire after a while. Ask for a new one.'**
  String get auth_link_invalid_body;

  /// Button to request a fresh sign-in link after an expired or invalid link error.
  ///
  /// In en, this message translates to:
  /// **'Send a new link'**
  String get auth_link_invalid_resend;

  /// Headline on the screen shown when a sign-in link is opened on a different device.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get auth_link_confirm_title;

  /// Instructions asking the user to re-enter their email address to complete sign-in on another device.
  ///
  /// In en, this message translates to:
  /// **'This link was opened on a different device. Enter the email you used to request it.'**
  String get auth_link_confirm_body;

  /// Submit button on the Confirm your email screen.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get auth_link_confirm_submit;

  /// Headline on the legal acceptance screen for new users.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get legal_accept_title;

  /// Introductory copy on the legal acceptance screen.
  ///
  /// In en, this message translates to:
  /// **'Nearbae is only for people aged 18 or older. Please confirm and review our terms.'**
  String get legal_accept_body;

  /// Checkbox label confirming the user is at least 18 years old.
  ///
  /// In en, this message translates to:
  /// **'I’m 18 years or older'**
  String get legal_accept_age;

  /// Checkbox label for accepting terms and privacy policy; the app inserts legal_terms_link_text and legal_privacy_link_text as tappable links.
  ///
  /// In en, this message translates to:
  /// **'I agree to the {termsLink} and {privacyLink}'**
  String legal_accept_terms(String termsLink, String privacyLink);

  /// Tappable link text for Terms inserted into legal_accept_terms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get legal_terms_link_text;

  /// Tappable link text for Privacy Policy inserted into legal_accept_terms.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legal_privacy_link_text;

  /// Primary button on the legal acceptance screen to proceed after checking the required boxes.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get legal_accept_continue;

  /// Headline on the legal re-acceptance screen when terms have been updated.
  ///
  /// In en, this message translates to:
  /// **'We’ve updated our terms'**
  String get legal_reaccept_title;

  /// Supporting copy on the legal re-acceptance screen.
  ///
  /// In en, this message translates to:
  /// **'Please review and accept the updated Terms and Privacy Policy to keep using Nearbae.'**
  String get legal_reaccept_body;

  /// App bar title on the Terms & Conditions viewer screen.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get legal_terms_title;

  /// App bar title on the Privacy Policy viewer screen.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legal_privacy_title;

  /// Version and effective date label shown in the legal document viewer.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · effective {date}'**
  String legal_version_label(String version, String date);

  /// Header bar title shown at the top of the profile setup screen.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get profile_setup_header_title;

  /// Section heading for selecting an avatar background colour on profile setup.
  ///
  /// In en, this message translates to:
  /// **'Choose a colour'**
  String get profile_setup_avatar_title;

  /// Helper text under the avatar colour heading.
  ///
  /// In en, this message translates to:
  /// **'Your initial is shown on it'**
  String get profile_setup_avatar_subtitle;

  /// Name of the blue avatar colour option.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get profile_avatar_colour_blue;

  /// Name of the amber avatar colour option.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get profile_avatar_colour_amber;

  /// Name of the teal avatar colour option.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get profile_avatar_colour_teal;

  /// Name of the coral avatar colour option.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get profile_avatar_colour_coral;

  /// Name of the neutral grey avatar colour option.
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get profile_avatar_colour_neutral;

  /// Screen-reader label announcing the currently selected avatar colour.
  ///
  /// In en, this message translates to:
  /// **'{colour}, selected'**
  String profile_avatar_colour_selected(String colour);

  /// Label for the display name field on profile setup.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profile_setup_name_label;

  /// Placeholder hint inside the display name field on profile setup.
  ///
  /// In en, this message translates to:
  /// **'e.g. Aman Kumar'**
  String get profile_setup_name_hint;

  /// Validation error shown when the name field is left empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get profile_setup_name_required;

  /// Validation error shown when the entered name exceeds 40 characters.
  ///
  /// In en, this message translates to:
  /// **'Use 40 characters or fewer.'**
  String get profile_setup_name_too_long;

  /// Label above the gender selection options on profile setup.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get profile_setup_gender_label;

  /// Gender option for Woman on profile setup.
  ///
  /// In en, this message translates to:
  /// **'Woman'**
  String get profile_setup_gender_woman;

  /// Gender option for Man on profile setup.
  ///
  /// In en, this message translates to:
  /// **'Man'**
  String get profile_setup_gender_man;

  /// Gender option for Other on profile setup.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get profile_setup_gender_other;

  /// Gender option for Prefer not to say on profile setup.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get profile_setup_gender_prefer_not;

  /// Validation error shown when no gender option is selected.
  ///
  /// In en, this message translates to:
  /// **'Choose an option.'**
  String get profile_setup_gender_required;

  /// Helper text explaining why gender is asked on profile setup.
  ///
  /// In en, this message translates to:
  /// **'Helps keep your profile complete. You can choose Prefer not to say.'**
  String get profile_setup_gender_help;

  /// Label for the optional UPI ID field on profile setup.
  ///
  /// In en, this message translates to:
  /// **'UPI ID · Optional'**
  String get profile_setup_upi_label;

  /// Placeholder hint inside the UPI ID field on profile setup.
  ///
  /// In en, this message translates to:
  /// **'e.g. aman@upi'**
  String get profile_setup_upi_hint;

  /// Validation error shown when the entered UPI ID format is invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid UPI ID, like name@bank.'**
  String get profile_setup_upi_invalid;

  /// Helper text explaining how UPI IDs are used for direct payments.
  ///
  /// In en, this message translates to:
  /// **'Payments go directly to the host in your chosen UPI app.'**
  String get profile_setup_upi_help;

  /// Submit button on the profile setup screen.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get profile_setup_continue;

  /// Temporary log out button on the placeholder home screen.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get home_placeholder_logout;

  /// Title of the confirmation dialog shown before signing the user out.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get home_logout_confirm_title;

  /// Body message in the confirmation dialog shown before signing the user out.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to access Nearbae.'**
  String get home_logout_confirm_body;

  /// Confirm button label inside the log out confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get home_logout_confirm_action;

  /// Headline on the home screen prompt encouraging unverified users to join a circle.
  ///
  /// In en, this message translates to:
  /// **'Join a circle to get verified'**
  String get home_join_circle_title;

  /// Supporting copy on the home screen prompt encouraging unverified users to join a circle.
  ///
  /// In en, this message translates to:
  /// **'Pool orders with neighbours in your hostel, PG or society.'**
  String get home_join_circle_body;

  /// Action button on the home screen prompt to open the circle selection flow.
  ///
  /// In en, this message translates to:
  /// **'Join a circle'**
  String get home_join_circle_action;

  /// Header bar title on the Choose a circle screen.
  ///
  /// In en, this message translates to:
  /// **'Your circle'**
  String get circles_choose_header;

  /// Headline on the Choose a circle screen.
  ///
  /// In en, this message translates to:
  /// **'Find your people.'**
  String get circles_choose_title;

  /// Supporting copy on the Choose a circle screen.
  ///
  /// In en, this message translates to:
  /// **'Choose a hostel, PG or society to pool orders with verified neighbours.'**
  String get circles_choose_body;

  /// Label above the search input on the Choose a circle screen.
  ///
  /// In en, this message translates to:
  /// **'Search circles'**
  String get circles_choose_search_label;

  /// Placeholder hint inside the circle search input.
  ///
  /// In en, this message translates to:
  /// **'Hostel C'**
  String get circles_choose_search_hint;

  /// Subtitle on a circle search result tile showing its city and verified member count.
  ///
  /// In en, this message translates to:
  /// **'{city} · {count, plural, =1{1 verified member} other{{count} verified members}}'**
  String circles_choose_tile_subtitle(String city, int count);

  /// Badge shown on a circle tile when the current user is already a member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get circles_choose_member_badge;

  /// Privacy note shown below the circle list on the Choose a circle screen.
  ///
  /// In en, this message translates to:
  /// **'Your exact address stays private before a match.'**
  String get circles_choose_privacy_note;

  /// Secondary button to skip joining a circle and continue using location only.
  ///
  /// In en, this message translates to:
  /// **'Skip, use location only'**
  String get circles_choose_skip;

  /// Link or button to open the Request a new circle screen.
  ///
  /// In en, this message translates to:
  /// **'Can’t find your circle? Request one'**
  String get circles_choose_request_cta;

  /// Headline shown when a circle search returns no matching circles.
  ///
  /// In en, this message translates to:
  /// **'No circles found'**
  String get circles_choose_empty_title;

  /// Supporting copy shown when a circle search returns no matching circles.
  ///
  /// In en, this message translates to:
  /// **'Try another name or request a new circle for your place.'**
  String get circles_choose_empty_body;

  /// Approximate distance label shown on a circle search result tile.
  ///
  /// In en, this message translates to:
  /// **'~{meters} m away'**
  String circles_choose_distance(int meters);

  /// Header bar title on the Request a new circle screen.
  ///
  /// In en, this message translates to:
  /// **'Your circle'**
  String get circles_request_header;

  /// Headline on the Request a new circle screen.
  ///
  /// In en, this message translates to:
  /// **'Can’t find your circle?'**
  String get circles_request_title;

  /// Supporting copy on the Request a new circle screen.
  ///
  /// In en, this message translates to:
  /// **'Add your hostel, PG or society. You’ll be its first admin and can invite neighbours with a code.'**
  String get circles_request_body;

  /// Label for the circle name input field on the Request a new circle screen.
  ///
  /// In en, this message translates to:
  /// **'Circle name'**
  String get circles_request_name_label;

  /// Placeholder hint inside the circle name input field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sunrise PG, Sector 62'**
  String get circles_request_name_hint;

  /// Label for the circle type selector on the Request a new circle screen.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get circles_request_type_label;

  /// Circle type option for a student hostel.
  ///
  /// In en, this message translates to:
  /// **'Hostel'**
  String get circles_request_type_hostel;

  /// Circle type option for a paying guest accommodation.
  ///
  /// In en, this message translates to:
  /// **'PG'**
  String get circles_request_type_pg;

  /// Circle type option for a residential society.
  ///
  /// In en, this message translates to:
  /// **'Society'**
  String get circles_request_type_society;

  /// Circle type option for a flat or apartment.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get circles_request_type_flat;

  /// Circle type option for an office or workplace.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get circles_request_type_office;

  /// Label for the city input field on the Request a new circle screen.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get circles_request_city_label;

  /// Placeholder hint inside the city input field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Noida'**
  String get circles_request_city_hint;

  /// Label for the optional landmark input field on the Request a new circle screen.
  ///
  /// In en, this message translates to:
  /// **'Landmark · Optional'**
  String get circles_request_landmark_label;

  /// Placeholder hint inside the optional landmark input field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Gate 2, main road'**
  String get circles_request_landmark_hint;

  /// Button label to capture the device's current location for the new circle.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get circles_request_use_location;

  /// Privacy note explaining who can join a newly created circle.
  ///
  /// In en, this message translates to:
  /// **'Only people with your invite code can join.'**
  String get circles_request_privacy_note;

  /// Primary submit button on the Request a new circle screen.
  ///
  /// In en, this message translates to:
  /// **'Create circle'**
  String get circles_request_submit;

  /// Confirmation message shown after successfully creating a new circle.
  ///
  /// In en, this message translates to:
  /// **'Circle created'**
  String get circles_request_success;

  /// Header bar title on the Verify your circle screen.
  ///
  /// In en, this message translates to:
  /// **'Verify your circle'**
  String get circles_verify_header;

  /// Headline on the Verify your circle screen naming the circle to join.
  ///
  /// In en, this message translates to:
  /// **'Join {circleName}'**
  String circles_verify_title(String circleName);

  /// Supporting copy on the Verify your circle screen explaining how to obtain an invite code.
  ///
  /// In en, this message translates to:
  /// **'Ask a resident or circle admin for an invite code.'**
  String get circles_verify_body;

  /// Label for the invite code input field on the Verify your circle screen.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get circles_verify_code_label;

  /// Placeholder hint showing an example 8-character Crockford base32 invite code.
  ///
  /// In en, this message translates to:
  /// **'e.g. 7KQ2M9XR'**
  String get circles_verify_code_hint;

  /// Info line explaining that joining a circle grants a verified badge.
  ///
  /// In en, this message translates to:
  /// **'You’ll get a verified badge after joining.'**
  String get circles_verify_badge_info;

  /// Clarifying note explaining that the verified badge indicates circle membership rather than an identity check.
  ///
  /// In en, this message translates to:
  /// **'Verified means you’re a member of a circle, not an identity check.'**
  String get circles_verify_badge_note;

  /// Primary submit button on the Verify your circle screen.
  ///
  /// In en, this message translates to:
  /// **'Verify & join'**
  String get circles_verify_submit;

  /// Headline on the Invite neighbours screen or sheet.
  ///
  /// In en, this message translates to:
  /// **'Invite neighbours'**
  String get circles_invite_title;

  /// Supporting copy explaining how to invite neighbours to a circle.
  ///
  /// In en, this message translates to:
  /// **'Share this code or link with people in your circle so they can join and pool orders.'**
  String get circles_invite_body;

  /// Primary button to share the circle invite link via the system share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share invite link'**
  String get circles_invite_share;

  /// Button to copy the circle invite code to the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get circles_invite_copy_code;

  /// Confirmation message shown after copying the circle invite code.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get circles_invite_code_copied;

  /// Message shared when inviting neighbours to a circle.
  ///
  /// In en, this message translates to:
  /// **'Join {circleName} on Nearbae: {url}'**
  String circles_invite_share_message(String circleName, String url);

  /// Header bar title on the Set your location screen.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get location_set_header;

  /// Headline on the Set your location screen.
  ///
  /// In en, this message translates to:
  /// **'Where are you ordering from?'**
  String get location_set_title;

  /// Supporting copy on the Set your location screen.
  ///
  /// In en, this message translates to:
  /// **'Set a location once to find neighbours nearby.'**
  String get location_set_body;

  /// Label for the nearby landmark input field on the Set your location screen.
  ///
  /// In en, this message translates to:
  /// **'Nearby landmark'**
  String get location_set_landmark_label;

  /// Placeholder hint inside the nearby landmark input field.
  ///
  /// In en, this message translates to:
  /// **'Hostel C, main entrance'**
  String get location_set_landmark_hint;

  /// Privacy note explaining that location is stored on-device and only shared approximately during search.
  ///
  /// In en, this message translates to:
  /// **'Your location stays on this phone and is only shared, approximately, while you search.'**
  String get location_set_privacy_note;

  /// Primary submit button on the Set your location screen.
  ///
  /// In en, this message translates to:
  /// **'Use this location'**
  String get location_set_submit;

  /// Loading label shown while the app fetches the device's current location.
  ///
  /// In en, this message translates to:
  /// **'Locating…'**
  String get location_set_locating;

  /// Rationale text explaining why Nearbae requests location permission.
  ///
  /// In en, this message translates to:
  /// **'Nearbae uses your location to find nearby circles and neighbours while you search.'**
  String get location_set_permission_rationale;

  /// Headline shown when device location services or permission are turned off.
  ///
  /// In en, this message translates to:
  /// **'Location is off'**
  String get location_off_title;

  /// Supporting copy shown when location services or permission are turned off.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to find circles and neighbours near you.'**
  String get location_off_body;

  /// Button to request location permission or prompt turning on location services.
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get location_off_enable;

  /// Button to open app settings when location permission is permanently denied.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get location_off_open_settings;

  /// Error message shown when fetching the device's location times out.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t get your location in time. Please try again.'**
  String get location_off_timeout;

  /// Secondary button on the location off view allowing the user to skip setting location and continue to Home.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get location_off_skip;

  /// Generic cancel button label to dismiss a dialog without taking action.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// Generic retry button label.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get common_retry;

  /// Screen-reader label for back navigation buttons.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get common_back;

  /// Screen-reader label announced for loading placeholder views.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get common_loading_label;

  /// Title of a full-screen state shown while the free-tier server starts up (any screen).
  ///
  /// In en, this message translates to:
  /// **'Nearbae is waking up'**
  String get common_server_waking_title;

  /// Error message when the user's authentication session has expired or is missing.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Please sign in again.'**
  String get error_unauthenticated;

  /// Error message when the user's email address is not yet verified.
  ///
  /// In en, this message translates to:
  /// **'Verify your email address to continue.'**
  String get error_email_not_verified;

  /// Error message when Firebase App Check verification fails.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t verify this copy of the app. Update Nearbae and try again.'**
  String get error_app_check_failed;

  /// Error message shown when the user's account is suspended; {email} is the support email address.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended. Contact {email} for help.'**
  String error_account_suspended(String email);

  /// Error message shown when the user's account has been deleted.
  ///
  /// In en, this message translates to:
  /// **'This account has been deleted.'**
  String get error_account_deleted;

  /// Error message when the backend requires legal terms acceptance before proceeding.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms and Privacy Policy to continue.'**
  String get error_legal_acceptance_required;

  /// Error message when the user's accepted legal version is outdated.
  ///
  /// In en, this message translates to:
  /// **'The terms were just updated. Please review them again.'**
  String get error_legal_version_outdated;

  /// Error message when age confirmation is required by the backend.
  ///
  /// In en, this message translates to:
  /// **'You must be 18 or older to use Nearbae.'**
  String get error_age_confirmation_required;

  /// Error message when the server rejects a UPI ID as invalid.
  ///
  /// In en, this message translates to:
  /// **'That UPI ID doesn’t look right.'**
  String get error_invalid_upi_id;

  /// Generic form validation error message when the server returns a validation failure.
  ///
  /// In en, this message translates to:
  /// **'Please check the highlighted fields.'**
  String get error_validation_failed;

  /// Error message when requests are rate-limited.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Try again later.'**
  String get error_throttled;

  /// Error message when the entered circle invite code is invalid or expired.
  ///
  /// In en, this message translates to:
  /// **'That invite code didn’t work. Check it and try again.'**
  String get error_circle_code_invalid;

  /// Error message when invite code verification is temporarily locked after too many failed attempts.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Try again later.'**
  String get error_invite_attempts_locked;

  /// Error message when the user tries to join a circle they already belong to.
  ///
  /// In en, this message translates to:
  /// **'You’re already a member of this circle.'**
  String get error_circle_already_member;

  /// Error message when joining a circle by email domain finds no matching circle.
  ///
  /// In en, this message translates to:
  /// **'Your email domain doesn’t match a circle yet.'**
  String get error_email_domain_no_match;

  /// Error message when the last remaining admin attempts to leave a circle.
  ///
  /// In en, this message translates to:
  /// **'You’re the last admin of this circle. Add another admin before leaving.'**
  String get error_last_admin;

  /// Error message when an action requires membership in the circle.
  ///
  /// In en, this message translates to:
  /// **'You aren’t a member of this circle.'**
  String get error_not_circle_member;

  /// Error message when the app version is no longer supported and must be updated.
  ///
  /// In en, this message translates to:
  /// **'Please update Nearbae to continue.'**
  String get error_update_required;

  /// Error message when a request fails due to lack of network connectivity.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get error_network;

  /// Message shown when the backend is cold-starting and taking longer than usual to respond.
  ///
  /// In en, this message translates to:
  /// **'Nearbae is waking up. This can take up to a minute.'**
  String get error_server_waking;

  /// Fallback error message for unexpected failures.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get error_unknown;

  /// Error message when Nearby is accessed without an active intent.
  ///
  /// In en, this message translates to:
  /// **'Post what you need first to see neighbours nearby.'**
  String get error_intent_required;

  /// Error message when creating an intent while one is already active.
  ///
  /// In en, this message translates to:
  /// **'You already have an active post.'**
  String get error_intent_already_active;

  /// Error message when acting on an intent that has already ended.
  ///
  /// In en, this message translates to:
  /// **'This post is no longer active.'**
  String get error_intent_not_active;

  /// Error message when the user must complete onboarding before using the feature.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up your profile first.'**
  String get error_onboarding_incomplete;

  /// Approximate distance in metres shown on neighbour list rows.
  ///
  /// In en, this message translates to:
  /// **'~{meters} m'**
  String nearby_distance_approx(int meters);

  /// Approximate distance in metres shown on radar blip tags; the tilde marks it as rounded (§13).
  ///
  /// In en, this message translates to:
  /// **'~{meters} m away'**
  String nearby_distance_away(int meters);

  /// Badge label showing the current Nearby search radius in metres.
  ///
  /// In en, this message translates to:
  /// **'Within {meters} m'**
  String nearby_range_within(int meters);

  /// Distance chip label in metres on the intent sheet.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String nearby_range_step(int meters);

  /// Remaining live time label in minutes on the live intent strip.
  ///
  /// In en, this message translates to:
  /// **'Live for {minutes} more min'**
  String nearby_time_left_minutes(int minutes);

  /// Remaining live time label when less than one minute remains.
  ///
  /// In en, this message translates to:
  /// **'Live for < 1 min'**
  String get nearby_time_left_less_than_minute;

  /// Formatted Indian rupee amount.
  ///
  /// In en, this message translates to:
  /// **'₹{amount}'**
  String nearby_amount_inr(int amount);

  /// Remaining amount needed to reach free delivery on a neighbour's cart.
  ///
  /// In en, this message translates to:
  /// **'₹{amount} to go'**
  String nearby_free_delivery_gap(int amount);

  /// Title of the bottom sheet for creating a new live intent.
  ///
  /// In en, this message translates to:
  /// **'What do you need?'**
  String get intent_sheet_title;

  /// Title of the bottom sheet when editing an existing live intent.
  ///
  /// In en, this message translates to:
  /// **'Edit your post'**
  String get intent_sheet_edit_title;

  /// Helper note under the intent sheet title explaining the 30-minute visibility window.
  ///
  /// In en, this message translates to:
  /// **'Visible nearby for 30 minutes.'**
  String get intent_sheet_ttl_note;

  /// Section label above the Need an item / I'm ordering selector.
  ///
  /// In en, this message translates to:
  /// **'What are you doing?'**
  String get intent_sheet_mode_label;

  /// Intent mode chip label when the user needs an item.
  ///
  /// In en, this message translates to:
  /// **'Need an item'**
  String get intent_sheet_mode_need_item;

  /// Intent mode chip label when the user is placing an order.
  ///
  /// In en, this message translates to:
  /// **'I’m ordering'**
  String get intent_sheet_mode_ordering;

  /// Section label above the delivery platform chips.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get intent_sheet_platform_label;

  /// Delivery platform name for Blinkit.
  ///
  /// In en, this message translates to:
  /// **'Blinkit'**
  String get intent_sheet_platform_blinkit;

  /// Delivery platform name for Zepto.
  ///
  /// In en, this message translates to:
  /// **'Zepto'**
  String get intent_sheet_platform_zepto;

  /// Delivery platform name for Swiggy Instamart.
  ///
  /// In en, this message translates to:
  /// **'Instamart'**
  String get intent_sheet_platform_instamart;

  /// Delivery platform name for Flipkart Minutes.
  ///
  /// In en, this message translates to:
  /// **'Flipkart Minutes'**
  String get intent_sheet_platform_flipkart_minutes;

  /// Delivery platform name for bigbasket.
  ///
  /// In en, this message translates to:
  /// **'bigbasket'**
  String get intent_sheet_platform_bigbasket;

  /// Delivery platform name for Amazon Now.
  ///
  /// In en, this message translates to:
  /// **'Amazon Now'**
  String get intent_sheet_platform_amazon_now;

  /// Label for the item name text field on the intent sheet.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get intent_sheet_item_label;

  /// Placeholder hint inside the item name text field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Cold coffee'**
  String get intent_sheet_item_hint;

  /// Validation error shown when the item name is empty or too long.
  ///
  /// In en, this message translates to:
  /// **'Enter what you need (up to 60 characters).'**
  String get intent_sheet_item_error;

  /// Label for the approximate item share amount field.
  ///
  /// In en, this message translates to:
  /// **'Your share (approx.)'**
  String get intent_sheet_amount_label;

  /// Placeholder hint inside the approximate amount field.
  ///
  /// In en, this message translates to:
  /// **'e.g. 58'**
  String get intent_sheet_amount_hint;

  /// Validation error shown when the item amount is missing or out of range.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount between ₹1 and ₹1,00,000.'**
  String get intent_sheet_amount_error;

  /// Label for the optional current cart value field when ordering.
  ///
  /// In en, this message translates to:
  /// **'Current cart · Optional'**
  String get intent_sheet_cart_value_label;

  /// Placeholder hint inside the optional current cart value field.
  ///
  /// In en, this message translates to:
  /// **'e.g. 140'**
  String get intent_sheet_cart_value_hint;

  /// Validation error shown when an optional INR amount field is negative.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount.'**
  String get intent_sheet_cart_value_error;

  /// Label for the optional free-delivery threshold field.
  ///
  /// In en, this message translates to:
  /// **'Free delivery at · Optional'**
  String get intent_sheet_threshold_label;

  /// Placeholder hint inside the optional free-delivery threshold field.
  ///
  /// In en, this message translates to:
  /// **'e.g. 199'**
  String get intent_sheet_threshold_hint;

  /// Label for the optional delivery fee field.
  ///
  /// In en, this message translates to:
  /// **'Delivery fee · Optional'**
  String get intent_sheet_delivery_fee_label;

  /// Placeholder hint inside the optional delivery fee field.
  ///
  /// In en, this message translates to:
  /// **'e.g. 30'**
  String get intent_sheet_delivery_fee_hint;

  /// Label for the optional landmark field on the intent sheet.
  ///
  /// In en, this message translates to:
  /// **'Landmark · Optional'**
  String get intent_sheet_landmark_label;

  /// Placeholder hint inside the optional landmark field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Main gate'**
  String get intent_sheet_landmark_hint;

  /// Section label above the scan distance chips on the intent sheet.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get intent_sheet_radius_label;

  /// Toggle label when editing an intent to also refresh device location.
  ///
  /// In en, this message translates to:
  /// **'Update my location'**
  String get intent_sheet_move_location_label;

  /// Helper subtitle for the update my location toggle.
  ///
  /// In en, this message translates to:
  /// **'Use your current spot for this post'**
  String get intent_sheet_move_location_subtitle;

  /// Primary submit button label when posting a new intent.
  ///
  /// In en, this message translates to:
  /// **'Find neighbours'**
  String get intent_sheet_submit_create;

  /// Primary submit button label when editing an active intent.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get intent_sheet_submit_edit;

  /// Status message shown while obtaining a fresh location fix before posting.
  ///
  /// In en, this message translates to:
  /// **'Getting your location…'**
  String get intent_sheet_fixing_location;

  /// Status message shown while submitting the intent to the server.
  ///
  /// In en, this message translates to:
  /// **'Posting…'**
  String get intent_sheet_submitting;

  /// Rate-limit notice showing remaining wait time in seconds.
  ///
  /// In en, this message translates to:
  /// **'Try again in {seconds} s'**
  String intent_sheet_throttled_seconds(int seconds);

  /// Rate-limit notice showing remaining wait time in minutes.
  ///
  /// In en, this message translates to:
  /// **'Try again in {minutes} min'**
  String intent_sheet_throttled_minutes(int minutes);

  /// Title of the saved-location fallback prompt when fresh GPS fix fails.
  ///
  /// In en, this message translates to:
  /// **'Use your saved place?'**
  String get intent_sheet_fallback_title;

  /// Body of the saved-location fallback prompt naming the saved landmark.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t get a fresh GPS fix. Post using {landmark}?'**
  String intent_sheet_fallback_body(String landmark);

  /// Body of the saved-location fallback prompt when no landmark label is saved.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t get a fresh GPS fix. Post using your last saved place?'**
  String get intent_sheet_fallback_body_no_landmark;

  /// Confirm button label on the saved-location fallback prompt.
  ///
  /// In en, this message translates to:
  /// **'Use saved place'**
  String get intent_sheet_fallback_confirm;

  /// Title of the location failure banner/card on the intent sheet.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t get your location'**
  String get intent_sheet_location_failed_title;

  /// Explanation when device location services are disabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on device location services and try again.'**
  String get intent_sheet_location_failed_service_off;

  /// Explanation when location permission was denied.
  ///
  /// In en, this message translates to:
  /// **'Allow location permission to find neighbours near you.'**
  String get intent_sheet_location_failed_denied;

  /// Explanation when location permission is permanently denied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is off. Open settings to allow it.'**
  String get intent_sheet_location_failed_denied_forever;

  /// Explanation when obtaining a fresh location fix timed out.
  ///
  /// In en, this message translates to:
  /// **'Location took too long. Check your signal and try again.'**
  String get intent_sheet_location_failed_timeout;

  /// Message shown when the user cannot post because they are already in an active group.
  ///
  /// In en, this message translates to:
  /// **'You’re already in an active group.'**
  String get intent_sheet_blocked_already_in_group;

  /// Headline on the live intent strip when the user needs an item.
  ///
  /// In en, this message translates to:
  /// **'You need {itemName} · {amount}'**
  String intent_strip_need_item(String itemName, String amount);

  /// Headline on the live intent strip when the user is ordering.
  ///
  /// In en, this message translates to:
  /// **'You’re ordering {itemName} · {amount}'**
  String intent_strip_ordering(String itemName, String amount);

  /// Subtitle on the live intent strip combining platform and time left.
  ///
  /// In en, this message translates to:
  /// **'{platform} · {timeLeft}'**
  String intent_strip_platform_line(String platform, String timeLeft);

  /// Badge text when the live intent is expiring soon.
  ///
  /// In en, this message translates to:
  /// **'Expiring in {minutes} min'**
  String intent_strip_expiring_soon(int minutes);

  /// Action button on the live intent strip to edit the active post.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get intent_strip_edit;

  /// Action button on the live intent strip to stop the active post.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get intent_strip_stop;

  /// Confirmation dialog title when stopping a live intent.
  ///
  /// In en, this message translates to:
  /// **'Stop searching?'**
  String get intent_strip_stop_confirm_title;

  /// Confirmation dialog body when stopping a live intent.
  ///
  /// In en, this message translates to:
  /// **'Neighbours nearby will no longer see your post.'**
  String get intent_strip_stop_confirm_body;

  /// Destructive confirm button label in the stop-intent dialog.
  ///
  /// In en, this message translates to:
  /// **'Stop post'**
  String get intent_strip_stop_confirm_action;

  /// Button label to renew an expired or expiring live intent.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get intent_strip_renew;

  /// Main header title on the Nearby screen.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get nearby_page_title;

  /// Center pill label on the Nearby radar representing the current user.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get nearby_radar_you;

  /// Screen-reader label for the Nearby radar.
  ///
  /// In en, this message translates to:
  /// **'Radar showing {count} neighbours within {meters} metres'**
  String nearby_radar_semantic(int count, int meters);

  /// Helper label shown above the Nearby radar.
  ///
  /// In en, this message translates to:
  /// **'Tap a name to send a request'**
  String get nearby_radar_hint;

  /// Badge on the Nearby radar reminding users that locations are approximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate locations'**
  String get nearby_radar_approx_badge;

  /// Heading showing how many neighbours are visible nearby.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 neighbour} other{{count} neighbours}}'**
  String nearby_results_count(int count);

  /// Label indicating the Nearby neighbour list is sorted closest first.
  ///
  /// In en, this message translates to:
  /// **'Closest first'**
  String get nearby_results_sort;

  /// Subtitle on a neighbour tile when that neighbour is ordering.
  ///
  /// In en, this message translates to:
  /// **'Ordering on {platform}'**
  String nearby_person_ordering_on(String platform);

  /// Subtitle on a neighbour tile when that neighbour needs an item.
  ///
  /// In en, this message translates to:
  /// **'Needs on {platform}'**
  String nearby_person_needs_on(String platform);

  /// Headline on the Nearby scanning state while auto-widening.
  ///
  /// In en, this message translates to:
  /// **'Looking within {meters} m…'**
  String nearby_scanning_title(int meters);

  /// Supporting copy on the Nearby scanning state.
  ///
  /// In en, this message translates to:
  /// **'We’ll widen the range automatically if nobody is nearby yet.'**
  String get nearby_scanning_body;

  /// Status label next to the range indicator while auto-widening is active.
  ///
  /// In en, this message translates to:
  /// **'Widening automatically'**
  String get nearby_scanning_widening;

  /// Secondary action allowing the user to return to Home while their intent stays live.
  ///
  /// In en, this message translates to:
  /// **'Wait in background'**
  String get nearby_wait_in_background;

  /// Headline when scanning reached 500 m with nobody nearby.
  ///
  /// In en, this message translates to:
  /// **'Nobody nearby right now'**
  String get nearby_nobody_title;

  /// Supporting copy when scanning reached 500 m with nobody nearby.
  ///
  /// In en, this message translates to:
  /// **'We’ve widened to 500 m and will keep listening for new neighbours.'**
  String get nearby_nobody_body;

  /// Headline when the user opens Nearby without an active intent.
  ///
  /// In en, this message translates to:
  /// **'Post what you need first'**
  String get nearby_intent_required_title;

  /// Supporting copy when the user opens Nearby without an active intent.
  ///
  /// In en, this message translates to:
  /// **'Share what you’re ordering or need so neighbours nearby can find you.'**
  String get nearby_intent_required_body;

  /// Primary button label on the intent-required state to open the intent sheet.
  ///
  /// In en, this message translates to:
  /// **'What do you need?'**
  String get nearby_intent_required_cta;

  /// Headline when the user's active intent has expired.
  ///
  /// In en, this message translates to:
  /// **'Your post expired'**
  String get nearby_intent_expired_title;

  /// Supporting copy when the user's active intent has expired.
  ///
  /// In en, this message translates to:
  /// **'Post again to stay visible nearby for another 30 minutes.'**
  String get nearby_intent_expired_body;

  /// Primary button label on the expired intent view to post a fresh intent prefilled from the previous one.
  ///
  /// In en, this message translates to:
  /// **'Post again'**
  String get nearby_ended_post_again;

  /// Headline when the user's active intent was stopped.
  ///
  /// In en, this message translates to:
  /// **'Your post ended'**
  String get nearby_intent_cancelled_title;

  /// Supporting copy when the user's active intent was stopped.
  ///
  /// In en, this message translates to:
  /// **'Start a new post whenever you’re ready to pool an order.'**
  String get nearby_intent_cancelled_body;

  /// Headline when the user's active intent matched into a group.
  ///
  /// In en, this message translates to:
  /// **'You’re matched!'**
  String get nearby_intent_matched_title;

  /// Supporting copy when the user's active intent matched into a group.
  ///
  /// In en, this message translates to:
  /// **'Your post matched with a neighbour.'**
  String get nearby_intent_matched_body;

  /// Headline on the Nearby offline state screen.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get nearby_offline_title;

  /// Supporting copy on the Nearby offline state screen.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get nearby_offline_body;

  /// Headline on the Nearby server-waking state screen.
  ///
  /// In en, this message translates to:
  /// **'Nearbae is waking up'**
  String get nearby_server_waking_title;

  /// Headline on the Nearby blocked state screen.
  ///
  /// In en, this message translates to:
  /// **'Can’t open Nearby right now'**
  String get nearby_blocked_title;

  /// Temporary snackbar shown when tapping a neighbour before Phase 5 requests ship.
  ///
  /// In en, this message translates to:
  /// **'Requests arrive in Phase 5'**
  String get nearby_requests_phase5_stub;

  /// Main header title on the Home screen.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home_title;

  /// Supporting prompt above the Start searching button on Home.
  ///
  /// In en, this message translates to:
  /// **'Need an item or placing an order? Pool with neighbours nearby.'**
  String get home_subtitle;

  /// Primary CTA button label on Home to start searching for neighbours.
  ///
  /// In en, this message translates to:
  /// **'Start searching'**
  String get home_start_searching_cta;

  /// Screen-reader label for tapping the live-intent strip on Home to open Nearby.
  ///
  /// In en, this message translates to:
  /// **'Open Nearby'**
  String get home_live_strip_open_nearby;

  /// Header title on the debug/profile-only developer menu.
  ///
  /// In en, this message translates to:
  /// **'Developer menu'**
  String get dev_menu_title;

  /// Button opening the state gallery for Nearby and IntentSheet.
  ///
  /// In en, this message translates to:
  /// **'Nearby & intent state gallery'**
  String get dev_menu_gallery_button;

  /// Section heading for API URL and socket connection status in the developer menu.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get dev_menu_env_section;

  /// Label for the read-only API base URL row in the developer menu.
  ///
  /// In en, this message translates to:
  /// **'API base URL'**
  String get dev_menu_api_url_label;

  /// Label for the realtime socket status row in the developer menu.
  ///
  /// In en, this message translates to:
  /// **'Socket status'**
  String get dev_menu_socket_status_label;

  /// Socket status value when the realtime client is connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get dev_menu_socket_connected;

  /// Socket status value when the realtime client is connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get dev_menu_socket_connecting;

  /// Socket status value when the realtime client is disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get dev_menu_socket_disconnected;

  /// Section heading for the debug/profile location override in the developer menu.
  ///
  /// In en, this message translates to:
  /// **'Location override'**
  String get dev_menu_override_section;

  /// Status copy when a fixed location override is active.
  ///
  /// In en, this message translates to:
  /// **'Override active (used instead of GPS)'**
  String get dev_menu_override_active;

  /// Status copy when no location override is set.
  ///
  /// In en, this message translates to:
  /// **'Using device GPS'**
  String get dev_menu_override_inactive;

  /// Input hint for the latitude field in the developer menu.
  ///
  /// In en, this message translates to:
  /// **'Latitude (-90 to 90)'**
  String get dev_menu_override_lat_hint;

  /// Input hint for the longitude field in the developer menu.
  ///
  /// In en, this message translates to:
  /// **'Longitude (-180 to 180)'**
  String get dev_menu_override_lng_hint;

  /// Button label to save the entered coordinates as a location override.
  ///
  /// In en, this message translates to:
  /// **'Set location override'**
  String get dev_menu_override_set_button;

  /// Button label to clear the active location override.
  ///
  /// In en, this message translates to:
  /// **'Clear location override'**
  String get dev_menu_override_clear_button;

  /// Snackbar confirmation after saving a location override.
  ///
  /// In en, this message translates to:
  /// **'Location override saved'**
  String get dev_menu_override_saved;

  /// Snackbar confirmation after clearing the location override.
  ///
  /// In en, this message translates to:
  /// **'Location override cleared'**
  String get dev_menu_override_cleared;

  /// Snackbar error when the entered latitude or longitude is invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter valid latitude and longitude coordinates'**
  String get dev_menu_override_invalid;

  /// Section heading for local server seed actions in the developer menu.
  ///
  /// In en, this message translates to:
  /// **'Local seed data'**
  String get dev_menu_seed_section;

  /// Button label to seed 5 fake neighbours around the current location.
  ///
  /// In en, this message translates to:
  /// **'Seed 5 people around me'**
  String get dev_menu_seed_button;

  /// Button label to clear all seeded neighbours on the local server.
  ///
  /// In en, this message translates to:
  /// **'Clear seed'**
  String get dev_menu_clear_seed_button;

  /// Snackbar confirmation after seeding fake neighbours.
  ///
  /// In en, this message translates to:
  /// **'Seeded {count} people nearby'**
  String dev_menu_seed_success(int count);

  /// Snackbar confirmation after clearing seeded neighbours.
  ///
  /// In en, this message translates to:
  /// **'Cleared seeded people'**
  String get dev_menu_clear_seed_success;

  /// Snackbar error when seeding fails because no location fix or override is available.
  ///
  /// In en, this message translates to:
  /// **'Set a location override or enable GPS first'**
  String get dev_menu_seed_no_location;

  /// Snackbar error when the seed endpoint returns HTTP 403.
  ///
  /// In en, this message translates to:
  /// **'Needs admin + ENABLE_DEV_ROUTES on a local server'**
  String get dev_menu_seed_forbidden;

  /// Header title on the developer state gallery page.
  ///
  /// In en, this message translates to:
  /// **'State gallery'**
  String get dev_gallery_title;

  /// Section heading for NearbyPage state previews in the developer gallery.
  ///
  /// In en, this message translates to:
  /// **'Nearby states'**
  String get dev_gallery_nearby_section;

  /// Section heading for IntentSheet status previews in the developer gallery.
  ///
  /// In en, this message translates to:
  /// **'Intent sheet statuses'**
  String get dev_gallery_sheet_section;

  /// Android notification channel name for nearby order alerts.
  ///
  /// In en, this message translates to:
  /// **'Nearby orders'**
  String get notif_channel_nearby_orders_name;

  /// Android notification channel description for nearby order alerts.
  ///
  /// In en, this message translates to:
  /// **'Someone nearby is ordering, or your search is ending'**
  String get notif_channel_nearby_orders_description;

  /// Android notification channel name for join requests and answers.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get notif_channel_requests_name;

  /// Android notification channel description for join requests and answers.
  ///
  /// In en, this message translates to:
  /// **'Requests to join an order and their answers'**
  String get notif_channel_requests_description;

  /// Android notification channel name for order and payment updates.
  ///
  /// In en, this message translates to:
  /// **'Order updates'**
  String get notif_channel_order_updates_name;

  /// Android notification channel description for order and payment updates.
  ///
  /// In en, this message translates to:
  /// **'Payments, order placed and delivery'**
  String get notif_channel_order_updates_description;

  /// Android notification channel name for scheduled order run reminders.
  ///
  /// In en, this message translates to:
  /// **'Order runs'**
  String get notif_channel_order_runs_name;

  /// Android notification channel description for scheduled order run reminders.
  ///
  /// In en, this message translates to:
  /// **'Scheduled order run reminders'**
  String get notif_channel_order_runs_description;

  /// Android notification channel name for group chat messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get notif_channel_messages_name;

  /// Android notification channel description for group chat messages.
  ///
  /// In en, this message translates to:
  /// **'Group chat messages'**
  String get notif_channel_messages_description;

  /// Android notification channel name for important account notices.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get notif_channel_system_name;

  /// Android notification channel description for important account notices.
  ///
  /// In en, this message translates to:
  /// **'Important account notices'**
  String get notif_channel_system_description;

  /// Generic lock-screen public notification text when private details are hidden.
  ///
  /// In en, this message translates to:
  /// **'New activity on Nearbae'**
  String get notif_public_generic;

  /// Title on the notification permission rationale screen.
  ///
  /// In en, this message translates to:
  /// **'Know when someone says yes'**
  String get push_permission_title;

  /// Body copy on the notification permission rationale screen.
  ///
  /// In en, this message translates to:
  /// **'We\'ll notify you when someone nearby wants to join your order or accepts yours. You can change this anytime.'**
  String get push_permission_body;

  /// Primary button label to grant notification permission.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get push_permission_allow;

  /// Secondary button label to defer notification permission.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get push_permission_not_now;

  /// Button label to ask a nearby person to join an order.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get requests_ask_button;

  /// Accessibility label for the Ask button on a nearby person card.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} to join'**
  String requests_ask_semantic(String name);

  /// Title shown on an outgoing pending request sheet.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get requests_sent_title;

  /// Status text while waiting for a neighbour to answer a request.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}…'**
  String requests_sent_waiting(String name);

  /// Button label to cancel an outgoing pending request.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get requests_sent_cancel;

  /// Countdown label showing seconds remaining on a pending request.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s left'**
  String requests_sent_seconds_left(int seconds);

  /// Message shown when the user already has 3 outgoing pending requests.
  ///
  /// In en, this message translates to:
  /// **'You can ask up to 3 people at a time'**
  String get requests_slots_full;

  /// Toast shown when an outgoing request is declined.
  ///
  /// In en, this message translates to:
  /// **'{name} couldn\'t take it. Still searching nearby…'**
  String requests_declined_toast(String name);

  /// Toast shown when an outgoing request expires without an answer.
  ///
  /// In en, this message translates to:
  /// **'{name} didn\'t answer in time. Still searching nearby…'**
  String requests_expired_toast(String name);

  /// Title on the incoming join request screen.
  ///
  /// In en, this message translates to:
  /// **'Request to join'**
  String get requests_incoming_title;

  /// Body text when someone asks to add an item to the user's active order.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to add 1 item ({amount}) to your order'**
  String requests_incoming_add_body(String name, String amount);

  /// Body text when two users needing items can order together on a platform.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to order together on {platform}'**
  String requests_incoming_together_body(String name, String platform);

  /// Cart value preview showing before and after amounts when accepting a request.
  ///
  /// In en, this message translates to:
  /// **'Your cart: {before} → {after}'**
  String requests_incoming_cart(String before, String after);

  /// Badge text showing how much the combined cart exceeds the free delivery threshold.
  ///
  /// In en, this message translates to:
  /// **'{amount} over free delivery'**
  String requests_incoming_over_free_delivery(String amount);

  /// Primary button label to accept an incoming join request.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get requests_incoming_accept;

  /// Secondary button label to decline an incoming join request.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get requests_incoming_decline;

  /// Toast shown when tapping an expired incoming request notification.
  ///
  /// In en, this message translates to:
  /// **'This request has expired'**
  String get requests_incoming_expired_toast;

  /// Error message when the user tries to send a fourth concurrent request.
  ///
  /// In en, this message translates to:
  /// **'You already have 3 requests waiting'**
  String get requests_error_limit;

  /// Error message when request sending is rate-limited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again in {minutes} min'**
  String requests_error_rate(int minutes);

  /// Error message when the target person's intent is no longer active.
  ///
  /// In en, this message translates to:
  /// **'This person is no longer available'**
  String get requests_error_not_available;

  /// Error message when a user already in a group tries to send or accept a request.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in a group'**
  String get requests_error_in_group;

  /// Error message when the target group has reached maximum capacity.
  ///
  /// In en, this message translates to:
  /// **'That group is full'**
  String get requests_error_group_full;

  /// Error message when acting on an expired request.
  ///
  /// In en, this message translates to:
  /// **'This request has expired'**
  String get requests_error_expired;

  /// Error message when the user already has a pending request to the same person.
  ///
  /// In en, this message translates to:
  /// **'You already asked this person'**
  String get requests_error_already_pending;

  /// Headline on the match celebration screen.
  ///
  /// In en, this message translates to:
  /// **'Match found!'**
  String get match_title;

  /// Subtitle on the match celebration screen.
  ///
  /// In en, this message translates to:
  /// **'You and {name} can order together'**
  String match_body(String name);

  /// Summary line showing platform and each person's share on the match screen.
  ///
  /// In en, this message translates to:
  /// **'{platform} · you {mine} · {name} {theirs}'**
  String match_amounts(
    String platform,
    String mine,
    String name,
    String theirs,
  );

  /// Primary button label on the match screen to open the group.
  ///
  /// In en, this message translates to:
  /// **'Open group'**
  String get match_open_group;

  /// Accessibility announcement for the match celebration screen.
  ///
  /// In en, this message translates to:
  /// **'Match found with {name}'**
  String match_semantic(String name);

  /// Thumbs-up rating count shown on a matched member's card.
  ///
  /// In en, this message translates to:
  /// **'👍 {count}'**
  String match_member_rating_up(int count);

  /// Screen-reader label for the thumbs-up rating count on a matched member's card.
  ///
  /// In en, this message translates to:
  /// **'{count} thumbs up'**
  String match_member_rating_up_semantic(int count);

  /// Label above the cart-value field in the post sheet (ADR 0033).
  ///
  /// In en, this message translates to:
  /// **'Cart value'**
  String get intent_sheet_cart_label;

  /// Hint in the cart-value field.
  ///
  /// In en, this message translates to:
  /// **'e.g. 140'**
  String get intent_sheet_cart_hint;

  /// Error under the cart-value field.
  ///
  /// In en, this message translates to:
  /// **'Enter your cart value (₹1–₹20,000).'**
  String get intent_sheet_cart_error;

  /// Muted note right of the cart-value field.
  ///
  /// In en, this message translates to:
  /// **'In your cart'**
  String get intent_sheet_cart_aside;

  /// Label above the field for the amount still needed to reach free delivery.
  ///
  /// In en, this message translates to:
  /// **'Needed for free delivery'**
  String get intent_sheet_gap_label;

  /// Hint in the needed-for-free-delivery field.
  ///
  /// In en, this message translates to:
  /// **'e.g. 59'**
  String get intent_sheet_gap_hint;

  /// Error under the needed-for-free-delivery field.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount from ₹0 to ₹2,000.'**
  String get intent_sheet_gap_error;

  /// Muted note right of the needed-for-free-delivery field.
  ///
  /// In en, this message translates to:
  /// **'More to add'**
  String get intent_sheet_gap_aside;

  /// Live intent strip summary line.
  ///
  /// In en, this message translates to:
  /// **'{platform} · cart {cart} · needs {gap}'**
  String intent_strip_cart_summary(String platform, String cart, String gap);

  /// Cart value of a nearby person or group.
  ///
  /// In en, this message translates to:
  /// **'Cart {amount}'**
  String nearby_person_cart(String amount);

  /// Amount a nearby person or group still needs for free delivery.
  ///
  /// In en, this message translates to:
  /// **'{amount} to free delivery'**
  String nearby_person_gap(String amount);

  /// Shown when a nearby person or group needs nothing more.
  ///
  /// In en, this message translates to:
  /// **'Free delivery reached'**
  String get nearby_person_gap_done;

  /// Badge on a nearby entry whose cart covers the amount you still need.
  ///
  /// In en, this message translates to:
  /// **'Closes your gap'**
  String get nearby_person_closes_gap;

  /// Name of an open group on the radar and list: first member plus the number of others.
  ///
  /// In en, this message translates to:
  /// **'{name} + {count}'**
  String nearby_group_name(String name, int count);

  /// Member count of an open group.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}} in group'**
  String nearby_group_members(int count);

  /// Button on an open group entry to join or ask to join it.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get nearby_group_join;

  /// Screen-reader label of an open group entry.
  ///
  /// In en, this message translates to:
  /// **'Group of {count} on {platform}, cart {amount}, about {meters} metres away'**
  String nearby_group_semantic(
    int count,
    String platform,
    String amount,
    int meters,
  );

  /// Sort note above the nearby list (entries that close your gap first).
  ///
  /// In en, this message translates to:
  /// **'Best fit first'**
  String get nearby_results_best_fit;

  /// Body of an incoming request (ADR 0033).
  ///
  /// In en, this message translates to:
  /// **'{name} wants to order together on {platform}. Their cart is {cart} and needs {gap} more.'**
  String requests_incoming_cart_body(
    String name,
    String platform,
    String cart,
    String gap,
  );

  /// Toast after joining a hostless group immediately.
  ///
  /// In en, this message translates to:
  /// **'You joined the group'**
  String get requests_joined_group_toast;

  /// Combined cart line on the match screen.
  ///
  /// In en, this message translates to:
  /// **'Together {amount} on {platform}'**
  String match_together_total(String amount, String platform);

  /// Cart value of a member on the match screen.
  ///
  /// In en, this message translates to:
  /// **'Cart {amount}'**
  String match_member_cart(String amount);

  /// Bottom navigation tab: Home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get nav_home;

  /// Bottom navigation tab: Nearby
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get nav_nearby;

  /// Bottom navigation tab: Profile
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get nav_profile;

  /// Home greeting before noon
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}.'**
  String home_greeting_morning(String name);

  /// Home greeting from noon to 5 pm
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}.'**
  String home_greeting_afternoon(String name);

  /// Home greeting after 5 pm
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}.'**
  String home_greeting_evening(String name);

  /// Name used in the Home greeting when the user has no display name
  ///
  /// In en, this message translates to:
  /// **'there'**
  String get home_greeting_name_fallback;

  /// Overline above the total delivery fees the user saved
  ///
  /// In en, this message translates to:
  /// **'Delivery fees saved'**
  String get home_savings_overline;

  /// Caption under the savings total
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pooled orders yet} =1{Across 1 pooled order} other{Across {count} pooled orders}}'**
  String home_savings_caption(int count);

  /// Screen-reader label for the savings total
  ///
  /// In en, this message translates to:
  /// **'Delivery fees saved: {amount}'**
  String home_savings_semantic(String amount);

  /// Profile tab title
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get profile_title;

  /// Section label for the theme choice on Profile
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profile_appearance_label;

  /// Section label for account details on Profile
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profile_account_label;

  /// Log out button on Profile
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profile_logout;

  /// Banner after the user's request was declined or expired
  ///
  /// In en, this message translates to:
  /// **'Request ended. Still searching nearby…'**
  String get nearby_request_ended_banner;

  /// Headline after a request ended
  ///
  /// In en, this message translates to:
  /// **'Looking for the next order'**
  String get nearby_request_ended_title;

  /// Body text after a request ended
  ///
  /// In en, this message translates to:
  /// **'We\'ll show neighbours here as soon as someone nearby posts.'**
  String get nearby_request_ended_body;

  /// Button that returns to the Nearby list after a request ended
  ///
  /// In en, this message translates to:
  /// **'Back to Nearby'**
  String get nearby_request_ended_back;

  /// Muted aside next to the item field in the intent sheet
  ///
  /// In en, this message translates to:
  /// **'1 item'**
  String get intent_sheet_item_aside;

  /// Muted aside next to the share amount in the intent sheet
  ///
  /// In en, this message translates to:
  /// **'Estimated amount'**
  String get intent_sheet_share_aside;

  /// Group chat app bar title.
  ///
  /// In en, this message translates to:
  /// **'{platform} group'**
  String group_title(String platform);

  /// Member count under the group title.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String group_members_count(int count);

  /// Status line while the group has no host.
  ///
  /// In en, this message translates to:
  /// **'Pick a host to start'**
  String get group_status_host_needed;

  /// Status line while the group is open.
  ///
  /// In en, this message translates to:
  /// **'Settle payments, then the host orders'**
  String get group_status_open;

  /// Status line after the order is placed.
  ///
  /// In en, this message translates to:
  /// **'Ordered · waiting for delivery'**
  String get group_status_ordered;

  /// Button to become the host of the group.
  ///
  /// In en, this message translates to:
  /// **'I\'ll order'**
  String get group_become_host;

  /// Accessibility label for the become-host button.
  ///
  /// In en, this message translates to:
  /// **'Become the host and place the order'**
  String get group_become_host_semantic;

  /// Button to close a group that has no host.
  ///
  /// In en, this message translates to:
  /// **'Close group'**
  String get group_close;

  /// Confirm dialog title for closing a hostless group.
  ///
  /// In en, this message translates to:
  /// **'Close this group?'**
  String get group_close_confirm_title;

  /// Confirm dialog body for closing a hostless group.
  ///
  /// In en, this message translates to:
  /// **'Everyone leaves and the chat is deleted.'**
  String get group_close_confirm_body;

  /// Menu action and button to leave the group.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get group_leave;

  /// Confirm dialog title for leaving the group.
  ///
  /// In en, this message translates to:
  /// **'Leave this group?'**
  String get group_leave_confirm_title;

  /// Confirm dialog body for leaving; refunds happen outside the app.
  ///
  /// In en, this message translates to:
  /// **'If you already paid, ask the host to refund you outside the app.'**
  String get group_leave_confirm_body;

  /// Confirm dialog body when the host leaves; refunds happen outside the app.
  ///
  /// In en, this message translates to:
  /// **'If anyone already paid you, refund them outside the app.'**
  String get group_leave_confirm_host_body;

  /// Shown when leaving is not allowed after ordering.
  ///
  /// In en, this message translates to:
  /// **'You can\'t leave after the order is placed.'**
  String get group_leave_ordered_blocked;

  /// Button to post the intent again so more people can join.
  ///
  /// In en, this message translates to:
  /// **'Find more people'**
  String get group_find_more;

  /// Label shown when the group has 4 members.
  ///
  /// In en, this message translates to:
  /// **'Group is full (4 people)'**
  String get group_full;

  /// Badge next to the host's name.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get group_host_label;

  /// Badge next to the current user's name.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get group_you_label;

  /// Banner title when the group has no host.
  ///
  /// In en, this message translates to:
  /// **'No host yet'**
  String get group_host_needed_title;

  /// Banner body when the group has no host.
  ///
  /// In en, this message translates to:
  /// **'Someone needs to place the order. The group closes in {minutes} min without a host.'**
  String group_host_needed_body(int minutes);

  /// Banner title when the host dropped out.
  ///
  /// In en, this message translates to:
  /// **'The host left'**
  String get group_host_left_title;

  /// Shown when the group no longer exists (404).
  ///
  /// In en, this message translates to:
  /// **'This group has ended'**
  String get group_deleted;

  /// Section title for the user's own items.
  ///
  /// In en, this message translates to:
  /// **'Your items'**
  String get group_items_title;

  /// Button to add an item.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get group_items_add;

  /// Field label for the item name.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get group_items_name_label;

  /// Field label for the item quantity.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get group_items_quantity_label;

  /// Field label for the optional item price.
  ///
  /// In en, this message translates to:
  /// **'Price (optional)'**
  String get group_items_amount_label;

  /// Accessibility label for removing an item.
  ///
  /// In en, this message translates to:
  /// **'Remove {item}'**
  String group_items_remove(String item);

  /// Empty state for the user's item list.
  ///
  /// In en, this message translates to:
  /// **'Add what you want from {platform}'**
  String group_items_empty(String platform);

  /// Button to save the item list.
  ///
  /// In en, this message translates to:
  /// **'Save items'**
  String get group_items_save;

  /// Label for the amount the joiner pays the host.
  ///
  /// In en, this message translates to:
  /// **'Your share'**
  String get group_share_label;

  /// Button to override the share amount.
  ///
  /// In en, this message translates to:
  /// **'Edit share'**
  String get group_share_edit;

  /// Helper text under the share field.
  ///
  /// In en, this message translates to:
  /// **'What you\'ll pay the host for your items'**
  String get group_share_hint;

  /// Quantity suffix on an item row.
  ///
  /// In en, this message translates to:
  /// **'×{quantity}'**
  String group_quantity_times(int quantity);

  /// Pay sheet title.
  ///
  /// In en, this message translates to:
  /// **'Pay {host}'**
  String group_pay_title(String host);

  /// Amount to pay, in rupees.
  ///
  /// In en, this message translates to:
  /// **'₹{amount}'**
  String group_pay_amount(int amount);

  /// Button to pay the host with a UPI app.
  ///
  /// In en, this message translates to:
  /// **'Pay with UPI'**
  String get group_pay_upi;

  /// Button to choose cash on handover.
  ///
  /// In en, this message translates to:
  /// **'Pay in cash'**
  String get group_pay_cash;

  /// Shown when the host has no UPI ID.
  ///
  /// In en, this message translates to:
  /// **'{host} has no UPI ID. Pay in cash at handover.'**
  String group_pay_no_upi(String host);

  /// Shown when the share is 0 and payment is not possible.
  ///
  /// In en, this message translates to:
  /// **'Add your items and share first'**
  String get group_pay_share_required;

  /// Sheet title after returning from the UPI app.
  ///
  /// In en, this message translates to:
  /// **'Did your payment go through?'**
  String get group_pay_did_it_go_through;

  /// Confirms the UPI payment was sent.
  ///
  /// In en, this message translates to:
  /// **'Yes, I paid'**
  String get group_pay_yes_paid;

  /// Payment did not go through.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get group_pay_not_yet;

  /// Fallback title when no UPI app opened.
  ///
  /// In en, this message translates to:
  /// **'Pay manually'**
  String get group_pay_fallback_title;

  /// Fallback body when no UPI app handles the link.
  ///
  /// In en, this message translates to:
  /// **'Copy the UPI ID and amount into any UPI app.'**
  String get group_pay_fallback_body;

  /// Button to copy the host's UPI ID.
  ///
  /// In en, this message translates to:
  /// **'Copy UPI ID'**
  String get group_pay_copy_upi;

  /// Button to copy the amount.
  ///
  /// In en, this message translates to:
  /// **'Copy amount'**
  String get group_pay_copy_amount;

  /// Toast after copying.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get group_pay_copied;

  /// Payment status: not paid yet.
  ///
  /// In en, this message translates to:
  /// **'Payment pending'**
  String get group_payment_pending;

  /// Payment status: joiner said they paid.
  ///
  /// In en, this message translates to:
  /// **'Sent · waiting for host'**
  String get group_payment_sent;

  /// Payment status: host confirmed.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get group_payment_confirmed;

  /// Payment status: joiner chose cash.
  ///
  /// In en, this message translates to:
  /// **'Cash · waiting for host'**
  String get group_payment_cash_proposed;

  /// Payment status: host agreed to cash.
  ///
  /// In en, this message translates to:
  /// **'Cash agreed'**
  String get group_payment_cash_agreed;

  /// Note that the app never claims a payment succeeded.
  ///
  /// In en, this message translates to:
  /// **'Only the host can confirm a payment.'**
  String get group_payment_never_claim;

  /// Host confirm-payment prompt.
  ///
  /// In en, this message translates to:
  /// **'Did you receive ₹{amount} from {name}?'**
  String group_host_confirm_title(int amount, String name);

  /// Host confirms the payment.
  ///
  /// In en, this message translates to:
  /// **'Yes, received'**
  String get group_host_confirm_yes;

  /// Host says the payment did not arrive.
  ///
  /// In en, this message translates to:
  /// **'Not received'**
  String get group_host_confirm_no;

  /// Host agrees to cash on handover.
  ///
  /// In en, this message translates to:
  /// **'Agree to cash'**
  String get group_host_agree_cash;

  /// Host rejects cash.
  ///
  /// In en, this message translates to:
  /// **'Ask for UPI'**
  String get group_host_reject_cash;

  /// Host reminds a joiner to pay.
  ///
  /// In en, this message translates to:
  /// **'Remind'**
  String get group_host_remind;

  /// Toast after a payment reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder sent'**
  String get group_host_reminded;

  /// Shown when reminding again within 5 minutes.
  ///
  /// In en, this message translates to:
  /// **'You reminded them a moment ago'**
  String get group_host_remind_too_soon;

  /// Host screen title for placing the order.
  ///
  /// In en, this message translates to:
  /// **'Place the order'**
  String get group_place_title;

  /// Section title listing everyone's items.
  ///
  /// In en, this message translates to:
  /// **'Items to add'**
  String get group_place_items_to_add;

  /// Button that opens the platform app.
  ///
  /// In en, this message translates to:
  /// **'Open {platform}'**
  String group_place_open_app(String platform);

  /// Host button after ordering in the platform app.
  ///
  /// In en, this message translates to:
  /// **'Mark order placed'**
  String get group_place_mark_placed;

  /// Shown when the order can't be placed yet.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payments and items'**
  String get group_place_not_ready;

  /// Host action and badge for an unavailable item.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get group_place_out_of_stock;

  /// Joiner banner when the host marked their item unavailable.
  ///
  /// In en, this message translates to:
  /// **'{item} is out of stock'**
  String group_item_unavailable_title(String item);

  /// Joiner guidance for an unavailable item.
  ///
  /// In en, this message translates to:
  /// **'Pick a replacement or leave. The host refunds you outside the app.'**
  String get group_item_unavailable_body;

  /// Button to edit items after an unavailable item.
  ///
  /// In en, this message translates to:
  /// **'Choose a replacement'**
  String get group_item_unavailable_replace;

  /// Chat system message when a joiner who already paid the host leaves; name is the joiner's first name.
  ///
  /// In en, this message translates to:
  /// **'{name} left after paying. Host, please refund them outside the app.'**
  String group_system_refund_due(String name);

  /// Status title after the host placed the order.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get group_ordered_title;

  /// Label for the public meeting point.
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get group_meeting_point_label;

  /// Hint for the meeting point field.
  ///
  /// In en, this message translates to:
  /// **'A public place, e.g. hostel gate'**
  String get group_meeting_point_hint;

  /// Button to set the meeting point.
  ///
  /// In en, this message translates to:
  /// **'Set meeting point'**
  String get group_meeting_point_set;

  /// Quick reply chip.
  ///
  /// In en, this message translates to:
  /// **'On my way'**
  String get group_quick_on_my_way;

  /// Quick reply chip.
  ///
  /// In en, this message translates to:
  /// **'I\'m at the gate'**
  String get group_quick_at_gate;

  /// Quick reply chip.
  ///
  /// In en, this message translates to:
  /// **'Order arrived'**
  String get group_quick_arrived;

  /// Button to mark items received.
  ///
  /// In en, this message translates to:
  /// **'I got my items'**
  String get group_mark_received;

  /// Shown after marking received.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {count, plural, =1{1 person} other{{count} people}} to mark received'**
  String group_received_waiting(int count);

  /// Badge for a member who marked received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get group_received_done;

  /// Chat composer hint.
  ///
  /// In en, this message translates to:
  /// **'Message the group…'**
  String get group_chat_hint;

  /// Accessibility label of the send button.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get group_chat_send;

  /// Shown under a message that failed to send.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Tap to retry'**
  String get group_chat_failed;

  /// Shown under a message waiting in the outbox.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get group_chat_pending;

  /// Empty chat hint.
  ///
  /// In en, this message translates to:
  /// **'Say hi and agree who orders'**
  String get group_chat_empty;

  /// Shown when the chat rate limit is hit.
  ///
  /// In en, this message translates to:
  /// **'Slow down a little'**
  String get group_chat_too_fast;

  /// System message: group created.
  ///
  /// In en, this message translates to:
  /// **'Group created. Pick a host and add your items.'**
  String get group_system_group_created;

  /// System message: host changed.
  ///
  /// In en, this message translates to:
  /// **'{name} is the host now'**
  String group_system_host_changed(String name);

  /// System message: member joined.
  ///
  /// In en, this message translates to:
  /// **'{name} joined'**
  String group_system_member_joined(String name);

  /// System message: member left.
  ///
  /// In en, this message translates to:
  /// **'{name} left'**
  String group_system_member_left(String name);

  /// System message: order placed.
  ///
  /// In en, this message translates to:
  /// **'{name} placed the order'**
  String group_system_order_placed(String name);

  /// System message: share changed.
  ///
  /// In en, this message translates to:
  /// **'{name} changed their share. Check the split and settle any difference.'**
  String group_system_share_changed(String name);

  /// System message: item unavailable.
  ///
  /// In en, this message translates to:
  /// **'An item of {name}\'s is out of stock'**
  String group_system_item_unavailable(String name);

  /// Chat system message when the host sets the meeting point; label is the place name the host typed.
  ///
  /// In en, this message translates to:
  /// **'Meeting point: {label}'**
  String group_system_meeting_point_set(String label);

  /// Chat system message when the host confirms a member's UPI or cash payment; name is that member's first name.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s payment is confirmed'**
  String group_system_payment_confirmed(String name);

  /// Chat system message when a host who already received payments leaves; name is the departed host's first name.
  ///
  /// In en, this message translates to:
  /// **'{name} left after being paid. Ask them to refund you outside the app.'**
  String group_system_refund_reminder(String name);

  /// Chat system message after the host marks a paid joiner's item out of stock; name is the joiner's first name.
  ///
  /// In en, this message translates to:
  /// **'{name} already paid. If they swap or drop the item, settle the difference outside the app.'**
  String group_system_refund_item_unavailable(String name);

  /// Fallback for an unknown system message.
  ///
  /// In en, this message translates to:
  /// **'Group updated'**
  String get group_system_unknown;

  /// Error: payments not settled.
  ///
  /// In en, this message translates to:
  /// **'Every payment must be confirmed first'**
  String get group_error_not_settled;

  /// Error: a joiner has no items.
  ///
  /// In en, this message translates to:
  /// **'Everyone needs to add their items'**
  String get group_error_items_missing;

  /// Error: host change locked.
  ///
  /// In en, this message translates to:
  /// **'Someone already paid this host, so the host can\'t change'**
  String get group_error_host_locked;

  /// Generic group action error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get group_error_generic;

  /// Top bar title of the group screen
  ///
  /// In en, this message translates to:
  /// **'Order group'**
  String get group_page_title;

  /// Screen reader label for the group overflow menu button
  ///
  /// In en, this message translates to:
  /// **'More group options'**
  String get group_menu_semantic;

  /// Status stepper step: a host is picked
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get group_step_host;

  /// Status stepper step: everyone paid
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get group_step_paid;

  /// Status stepper step: order placed
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get group_step_ordered;

  /// Status stepper step: items received
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get group_step_received;

  /// Group subtitle for the host
  ///
  /// In en, this message translates to:
  /// **'You\'re hosting · {count} of {max} people'**
  String group_subtitle_hosting(int count, int max);

  /// Overline of the per-member split card
  ///
  /// In en, this message translates to:
  /// **'Order split'**
  String get group_split_overline;

  /// Member count badge on the split card, e.g. 2 of 4
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String group_split_count(int count, int max);

  /// Role label of a member who is not the host
  ///
  /// In en, this message translates to:
  /// **'Joiner'**
  String get group_role_joiner;

  /// Split row subtitle: role and the member's item names
  ///
  /// In en, this message translates to:
  /// **'{role} · {items}'**
  String group_member_detail(String role, String items);

  /// Payment badge: not paid yet
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get group_badge_unpaid;

  /// Payment badge: joiner says they paid, host has not confirmed
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get group_badge_sent;

  /// Payment badge: host confirmed
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get group_badge_paid;

  /// Payment badge: paying in cash
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get group_badge_cash;

  /// Overline of the host's items-to-add card
  ///
  /// In en, this message translates to:
  /// **'Add to your {platform} cart'**
  String group_cart_overline(String platform);

  /// Who an item block in the host's cart list belongs to
  ///
  /// In en, this message translates to:
  /// **'for {name}'**
  String group_cart_for(String name);

  /// Button opening the item editor
  ///
  /// In en, this message translates to:
  /// **'Edit items'**
  String get group_items_edit;

  /// Button in the items sheet that drops the typed share override and goes back to the automatic sum of item prices.
  ///
  /// In en, this message translates to:
  /// **'Use item total'**
  String get group_items_use_total;

  /// Item name validation error
  ///
  /// In en, this message translates to:
  /// **'Enter 1–60 characters'**
  String get group_items_name_invalid;

  /// Item quantity validation error
  ///
  /// In en, this message translates to:
  /// **'1–99'**
  String get group_items_quantity_invalid;

  /// Item price validation error
  ///
  /// In en, this message translates to:
  /// **'Whole rupees, up to 20000'**
  String get group_items_amount_invalid;

  /// Shown when the item limit is reached
  ///
  /// In en, this message translates to:
  /// **'You can add up to 50 items'**
  String get group_items_limit;

  /// Share override validation error
  ///
  /// In en, this message translates to:
  /// **'Enter ₹1 to ₹20,000'**
  String get group_share_invalid;

  /// Explains the default share
  ///
  /// In en, this message translates to:
  /// **'Total of your item prices: ₹{amount}'**
  String group_share_auto(int amount);

  /// Shown when the host has not set a meeting point
  ///
  /// In en, this message translates to:
  /// **'No meeting point yet'**
  String get group_meeting_point_none;

  /// Label of the optional meeting point note field
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get group_meeting_point_note_label;

  /// Meeting point validation error
  ///
  /// In en, this message translates to:
  /// **'Enter 1–60 characters'**
  String get group_meeting_point_invalid;

  /// Generic save button in group sheets
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get group_save;

  /// Primary pay button for a joiner
  ///
  /// In en, this message translates to:
  /// **'Pay {host} ₹{amount} via UPI'**
  String group_pay_upi_cta(String host, int amount);

  /// Transaction note sent to the UPI app with a group payment (shown to payer and payee in their UPI history).
  ///
  /// In en, this message translates to:
  /// **'Nearbae order'**
  String get group_upi_note;

  /// Hint above the host's order buttons when ready
  ///
  /// In en, this message translates to:
  /// **'Everyone has paid. Place the order in {platform} first.'**
  String group_place_ready(String platform);

  /// Shown when the delivery app cannot be opened
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open {platform}'**
  String group_place_open_failed(String platform);

  /// Confirmation after Find more people
  ///
  /// In en, this message translates to:
  /// **'Looking for more people nearby'**
  String get group_find_more_posted;

  /// Shown when Find more needs location
  ///
  /// In en, this message translates to:
  /// **'Turn on location to find more people'**
  String get group_location_required;

  /// Group action failed because the device is offline
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Try again when you\'re back online.'**
  String get group_offline;

  /// Group action failed because the server is starting
  ///
  /// In en, this message translates to:
  /// **'The server is waking up. Try again in a moment.'**
  String get group_server_waking;

  /// Overline of the handover card after ordering
  ///
  /// In en, this message translates to:
  /// **'Your items'**
  String get group_handover_title;

  /// Handover instructions with a meeting point
  ///
  /// In en, this message translates to:
  /// **'Pick them up from {host} at {place}. Mark them received after the handover.'**
  String group_handover_body(String host, String place);

  /// Handover instructions without a meeting point
  ///
  /// In en, this message translates to:
  /// **'Pick them up from {host}. Mark them received after the handover.'**
  String group_handover_body_no_place(String host);

  /// Group ended because everyone received
  ///
  /// In en, this message translates to:
  /// **'Order complete. Thanks for pooling!'**
  String get group_ended_completed;

  /// Group ended because too few members remained
  ///
  /// In en, this message translates to:
  /// **'Everyone else left, so the group closed.'**
  String get group_ended_not_enough;

  /// Shown after the user leaves
  ///
  /// In en, this message translates to:
  /// **'You left the group.'**
  String get group_ended_left;

  /// Button on the group-ended screen
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get group_ended_home;

  /// Loads older chat messages
  ///
  /// In en, this message translates to:
  /// **'Show earlier messages'**
  String get group_chat_load_older;

  /// Chat bubble header: sender and time
  ///
  /// In en, this message translates to:
  /// **'{name} · {time}'**
  String group_chat_sender_time(String name, String time);

  /// Screen reader label for a member row the host can act on
  ///
  /// In en, this message translates to:
  /// **'Actions for {name}'**
  String group_member_actions_semantic(String name);

  /// Host action for a member's item
  ///
  /// In en, this message translates to:
  /// **'Mark item out of stock'**
  String get group_mark_out_of_stock;

  /// Rating screen title.
  ///
  /// In en, this message translates to:
  /// **'Rate your order'**
  String get rating_title;

  /// Rating screen subtitle.
  ///
  /// In en, this message translates to:
  /// **'How was ordering with them?'**
  String get rating_subtitle;

  /// Thumbs up label.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get rating_thumbs_up;

  /// Thumbs down label.
  ///
  /// In en, this message translates to:
  /// **'Not good'**
  String get rating_thumbs_down;

  /// Rating tag.
  ///
  /// In en, this message translates to:
  /// **'Paid on time'**
  String get rating_tag_paid_on_time;

  /// Rating tag.
  ///
  /// In en, this message translates to:
  /// **'Easy handover'**
  String get rating_tag_easy_handover;

  /// Rating tag.
  ///
  /// In en, this message translates to:
  /// **'Friendly'**
  String get rating_tag_friendly;

  /// Submit ratings button.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get rating_submit;

  /// Skip rating button.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get rating_skip;

  /// Toast after submitting ratings.
  ///
  /// In en, this message translates to:
  /// **'Thanks for rating'**
  String get rating_thanks;

  /// Shown when the prompt no longer exists.
  ///
  /// In en, this message translates to:
  /// **'This rating has expired'**
  String get rating_expired;

  /// Accessibility label for a member rating row.
  ///
  /// In en, this message translates to:
  /// **'Rate {name}'**
  String rating_semantic_member(String name);

  /// Order history screen title.
  ///
  /// In en, this message translates to:
  /// **'Order history'**
  String get orders_title;

  /// Empty order history.
  ///
  /// In en, this message translates to:
  /// **'Your pooled orders will show up here'**
  String get orders_empty;

  /// Fee saved on an order.
  ///
  /// In en, this message translates to:
  /// **'Saved ₹{amount}'**
  String orders_saved(int amount);

  /// Co-members on a past order.
  ///
  /// In en, this message translates to:
  /// **'With {names}'**
  String orders_with(String names);

  /// Role label: host.
  ///
  /// In en, this message translates to:
  /// **'You ordered'**
  String get orders_role_host;

  /// Role label: joiner.
  ///
  /// In en, this message translates to:
  /// **'You joined'**
  String get orders_role_joiner;

  /// The user's share on a past order.
  ///
  /// In en, this message translates to:
  /// **'Your share ₹{amount}'**
  String orders_share(int amount);

  /// Group size on a past order.
  ///
  /// In en, this message translates to:
  /// **'{count} people'**
  String orders_group_size(int count);

  /// Button on Home and on 'already in a group' states that opens the user's current group.
  ///
  /// In en, this message translates to:
  /// **'Open your group'**
  String get group_open_active;

  /// Text button for a joiner who paid by UPI earlier but has not marked it yet.
  ///
  /// In en, this message translates to:
  /// **'I\'ve already paid'**
  String get group_pay_already_paid;

  /// Snack when a UPI payment cannot be marked because the host or the amount changed meanwhile.
  ///
  /// In en, this message translates to:
  /// **'The host or your share changed. Check who and how much to pay.'**
  String get group_pay_changed;

  /// Snack when a host action targets a member who just left.
  ///
  /// In en, this message translates to:
  /// **'That person has left the group'**
  String get group_member_gone;

  /// Error when the item prices add up to more than the allowed share.
  ///
  /// In en, this message translates to:
  /// **'Your total can\'t be more than ₹20,000'**
  String get group_share_total_invalid;

  /// Screen reader label of the bell button on Home.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Notifications} =1{Notifications, 1 unread} other{Notifications, {count} unread}}'**
  String home_notifications_semantic(int count);

  /// Profile row that opens the notification settings.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get profile_notifications_row;

  /// Title of the notification inbox.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get inbox_title;

  /// Line under the inbox title.
  ///
  /// In en, this message translates to:
  /// **'Requests, payments and order updates.'**
  String get inbox_subtitle;

  /// Title when the inbox is empty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get inbox_empty_title;

  /// Text when the inbox is empty.
  ///
  /// In en, this message translates to:
  /// **'Requests, payments and order updates will show up here.'**
  String get inbox_empty_body;

  /// Heading above today's notifications.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get inbox_day_today;

  /// Heading above yesterday's notifications.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get inbox_day_yesterday;

  /// Age of a notification less than a minute old.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get inbox_time_now;

  /// Age of a notification less than an hour old.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String inbox_time_minutes(int count);

  /// Screen reader text for a notification that was not read before.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get inbox_item_unread;

  /// Title of the notification settings screen.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notification_settings_title;

  /// Line under the notification settings title.
  ///
  /// In en, this message translates to:
  /// **'Choose which updates you want to receive.'**
  String get notification_settings_subtitle;

  /// Note under the notification switches.
  ///
  /// In en, this message translates to:
  /// **'Updates you turn off still show in your notifications list.'**
  String get notification_settings_note;

  /// Button that loads older notifications.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get inbox_load_more;

  /// Error when the person to report or block no longer exists.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t find that person. Their account may be gone.'**
  String get report_person_gone;

  /// Shown when no app could open a web link.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the link.'**
  String get common_open_failed;

  /// Title of the edit profile screen, and of the profile row that opens it.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profile_edit_title;

  /// Line under the edit profile title.
  ///
  /// In en, this message translates to:
  /// **'Hosts need a UPI ID so neighbours can pay their share.'**
  String get profile_edit_subtitle;

  /// Privacy note under the UPI field when editing the profile.
  ///
  /// In en, this message translates to:
  /// **'Your UPI ID is shown only to people in your order group.'**
  String get profile_edit_upi_note;

  /// Button that saves the edited profile.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profile_edit_save;

  /// Message after the profile was saved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved.'**
  String get profile_edit_saved;

  /// Line under the Edit profile row.
  ///
  /// In en, this message translates to:
  /// **'Name, colour and UPI ID'**
  String get profile_edit_row_subtitle;

  /// Caption of the total delivery fees saved.
  ///
  /// In en, this message translates to:
  /// **'Fees saved'**
  String get profile_stat_saved;

  /// Caption of the number of shared orders.
  ///
  /// In en, this message translates to:
  /// **'Orders pooled'**
  String get profile_stat_orders;

  /// Caption of the share of positive ratings.
  ///
  /// In en, this message translates to:
  /// **'Positive'**
  String get profile_stat_positive;

  /// Share of positive ratings.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String profile_stat_positive_value(int percent);

  /// Shown instead of a percentage before the first rating.
  ///
  /// In en, this message translates to:
  /// **'–'**
  String get profile_stat_no_ratings_value;

  /// Screen reader text before the first rating.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get profile_stat_no_ratings_semantic;

  /// Heading above notification and blocking rows on Profile.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profile_section_preferences;

  /// Heading above the help and legal rows on Profile.
  ///
  /// In en, this message translates to:
  /// **'Help and about'**
  String get profile_section_about;

  /// Line under the Notification settings row.
  ///
  /// In en, this message translates to:
  /// **'Nearby orders, requests and messages'**
  String get profile_notifications_row_subtitle;

  /// Line under the Blocked users row.
  ///
  /// In en, this message translates to:
  /// **'Manage who can see you'**
  String get profile_blocked_row_subtitle;

  /// Line under the Order history row.
  ///
  /// In en, this message translates to:
  /// **'Your past pooled orders'**
  String get profile_orders_row_subtitle;

  /// Line under the Help & safety row.
  ///
  /// In en, this message translates to:
  /// **'Tips for safe handovers'**
  String get profile_help_row_subtitle;

  /// Line under the Open source row.
  ///
  /// In en, this message translates to:
  /// **'Free and open source'**
  String get profile_open_source_row_subtitle;

  /// Line under the Log out row.
  ///
  /// In en, this message translates to:
  /// **'Sign out of this device'**
  String get profile_logout_row_subtitle;

  /// Profile row that opens account deletion.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profile_delete_row;

  /// Line under the Delete account row.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove your data'**
  String get profile_delete_row_subtitle;

  /// Title of the blocked users list and of the row that opens it.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get blocked_title;

  /// Line under the blocked users title.
  ///
  /// In en, this message translates to:
  /// **'People you block can’t send you requests or see you in Nearby.'**
  String get blocked_subtitle;

  /// Shown when nobody is blocked.
  ///
  /// In en, this message translates to:
  /// **'No blocked users.'**
  String get blocked_empty;

  /// Button that unblocks a person.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get blocked_unblock;

  /// Screen reader label of the unblock button.
  ///
  /// In en, this message translates to:
  /// **'Unblock {name}'**
  String blocked_unblock_semantic(String name);

  /// Message after unblocking someone.
  ///
  /// In en, this message translates to:
  /// **'{name} is unblocked.'**
  String blocked_unblocked(String name);

  /// Title of the report sheet and of the entries that open it.
  ///
  /// In en, this message translates to:
  /// **'Report or block'**
  String get report_title;

  /// Line under the report sheet title.
  ///
  /// In en, this message translates to:
  /// **'Tell us what {name} did. They won’t see your report.'**
  String report_intro(String name);

  /// Heading above the report reasons.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get report_reason_label;

  /// Report reason.
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get report_reason_harassment;

  /// Report reason.
  ///
  /// In en, this message translates to:
  /// **'Unsafe behaviour'**
  String get report_reason_unsafe;

  /// Report reason.
  ///
  /// In en, this message translates to:
  /// **'Didn’t show up'**
  String get report_reason_no_show;

  /// Report reason.
  ///
  /// In en, this message translates to:
  /// **'Payment issue'**
  String get report_reason_payment;

  /// Report reason.
  ///
  /// In en, this message translates to:
  /// **'Fake profile'**
  String get report_reason_fake;

  /// Report reason.
  ///
  /// In en, this message translates to:
  /// **'Under 18'**
  String get report_reason_underage;

  /// Report reason.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get report_reason_spam;

  /// Report reason.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get report_reason_other;

  /// Error when reporting without a reason.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason.'**
  String get report_reason_required;

  /// Heading above the free text of a report.
  ///
  /// In en, this message translates to:
  /// **'Optional details'**
  String get report_details_label;

  /// Placeholder of the free text of a report.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get report_details_hint;

  /// Explains what blocking does.
  ///
  /// In en, this message translates to:
  /// **'Blocking hides both of you from each other in Nearby.'**
  String get report_block_note;

  /// Shown when reporting from a group.
  ///
  /// In en, this message translates to:
  /// **'The latest messages of your group chat are sent with the report.'**
  String get report_chat_note;

  /// Button that sends the report.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get report_submit;

  /// Button that blocks the person.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String report_block(String name);

  /// Sheet title after a report was sent.
  ///
  /// In en, this message translates to:
  /// **'Report sent'**
  String get report_sent_title;

  /// Sheet text after a report was sent.
  ///
  /// In en, this message translates to:
  /// **'Thanks for telling us. We’ll look into it.'**
  String get report_sent_body;

  /// Sheet title when an open report exists.
  ///
  /// In en, this message translates to:
  /// **'Already reported'**
  String get report_already_title;

  /// Sheet text when an open report exists.
  ///
  /// In en, this message translates to:
  /// **'You’ve already reported {name}. We’re looking into it.'**
  String report_already_body(String name);

  /// Closes the sheet after a report.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get report_done;

  /// Message after blocking someone.
  ///
  /// In en, this message translates to:
  /// **'{name} is blocked.'**
  String report_blocked(String name);

  /// Message after blocking someone from a shared group.
  ///
  /// In en, this message translates to:
  /// **'{name} is blocked. You both stay in this group until it ends.'**
  String report_blocked_in_group(String name);

  /// Title when choosing which group member to report.
  ///
  /// In en, this message translates to:
  /// **'Who is it about?'**
  String get report_pick_title;

  /// Screen reader label of a report button.
  ///
  /// In en, this message translates to:
  /// **'Report or block {name}'**
  String report_person_semantic(String name);

  /// Title of the account deletion screen.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get delete_account_title;

  /// Explains account deletion.
  ///
  /// In en, this message translates to:
  /// **'Your profile, ratings and order history will be permanently deleted. This can’t be undone.'**
  String get delete_account_body;

  /// When the last data is erased after deleting the account.
  ///
  /// In en, this message translates to:
  /// **'Messages you sent and the rest of your data are erased within 7 days.'**
  String get delete_account_timing;

  /// Warning when deleting during an active order.
  ///
  /// In en, this message translates to:
  /// **'You’re in an active order. Settle your payment with the group before you delete.'**
  String get delete_account_active_group;

  /// Row label on the account deletion screen.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get delete_account_name;

  /// Row label on the account deletion screen.
  ///
  /// In en, this message translates to:
  /// **'Fees saved'**
  String get delete_account_saved;

  /// Button that leaves the account deletion screen.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get delete_account_keep;

  /// Button that deletes the account.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get delete_account_confirm;

  /// Title of the last confirmation before deleting.
  ///
  /// In en, this message translates to:
  /// **'Delete it for good?'**
  String get delete_account_dialog_title;

  /// Text of the last confirmation before deleting.
  ///
  /// In en, this message translates to:
  /// **'You’ll be signed out and your account can’t be restored.'**
  String get delete_account_dialog_body;

  /// Message after the account was deleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get delete_account_done;

  /// Title of the help screen and of the row that opens it.
  ///
  /// In en, this message translates to:
  /// **'Help & safety'**
  String get help_title;

  /// Heading of the help screen.
  ///
  /// In en, this message translates to:
  /// **'Stay safe when you share an order.'**
  String get help_heading;

  /// Safety tip title.
  ///
  /// In en, this message translates to:
  /// **'Meet in a public spot'**
  String get help_tip_meet_title;

  /// Safety tip text.
  ///
  /// In en, this message translates to:
  /// **'Hand over at the gate, reception or a shop, not inside a room.'**
  String get help_tip_meet_body;

  /// Safety tip title.
  ///
  /// In en, this message translates to:
  /// **'Pay only inside your group'**
  String get help_tip_pay_title;

  /// Safety tip text.
  ///
  /// In en, this message translates to:
  /// **'Use the host’s UPI ID shown in the group. Nearbae never asks for a PIN, OTP or card details.'**
  String get help_tip_pay_body;

  /// Safety tip title.
  ///
  /// In en, this message translates to:
  /// **'Keep personal details private'**
  String get help_tip_privacy_title;

  /// Safety tip text.
  ///
  /// In en, this message translates to:
  /// **'People only see your first name and a rough distance. Don’t share your room number in chat.'**
  String get help_tip_privacy_body;

  /// Safety tip title.
  ///
  /// In en, this message translates to:
  /// **'Report or block anyone'**
  String get help_tip_report_title;

  /// Safety tip text.
  ///
  /// In en, this message translates to:
  /// **'Use the menu in a group, on a request or on the rating screen.'**
  String get help_tip_report_body;

  /// Emergency number for India.
  ///
  /// In en, this message translates to:
  /// **'In danger? Call 112 right away.'**
  String get help_emergency;

  /// Button that starts an email to support.
  ///
  /// In en, this message translates to:
  /// **'Email support'**
  String get help_contact;

  /// Subject of the support email.
  ///
  /// In en, this message translates to:
  /// **'Nearbae help'**
  String get help_contact_subject;

  /// Shown when no email app could be opened.
  ///
  /// In en, this message translates to:
  /// **'No email app found. Write to {email}.'**
  String help_no_mail_app(String email);

  /// Title of the open source screen and of the row that opens it.
  ///
  /// In en, this message translates to:
  /// **'Open source'**
  String get open_source_title;

  /// Heading of the open source screen.
  ///
  /// In en, this message translates to:
  /// **'Built in the open.'**
  String get open_source_heading;

  /// Text of the open source screen.
  ///
  /// In en, this message translates to:
  /// **'Nearbae is free and open source. Read the code, report a bug or send a fix.'**
  String get open_source_body;

  /// Row that opens the repository.
  ///
  /// In en, this message translates to:
  /// **'View project on GitHub'**
  String get open_source_github;

  /// Line under the repository row.
  ///
  /// In en, this message translates to:
  /// **'MIT licence'**
  String get open_source_github_subtitle;

  /// Row that lists the licences of bundled packages.
  ///
  /// In en, this message translates to:
  /// **'Third-party licences'**
  String get open_source_licences;

  /// Line under the licences row.
  ///
  /// In en, this message translates to:
  /// **'Packages Nearbae is built with'**
  String get open_source_licences_subtitle;

  /// Title when this app version is too old.
  ///
  /// In en, this message translates to:
  /// **'Time to update'**
  String get update_required_title;

  /// Text when this app version is too old.
  ///
  /// In en, this message translates to:
  /// **'This version of Nearbae no longer works. Update to keep sharing orders.'**
  String get update_required_body;

  /// Button that opens the store listing.
  ///
  /// In en, this message translates to:
  /// **'Update Nearbae'**
  String get update_required_action;

  /// Shown when the store listing could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the Play Store. Search there for Nearbae.'**
  String get update_required_failed;

  /// Title shown to a suspended user.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended'**
  String get suspended_title;

  /// Text shown to a suspended user.
  ///
  /// In en, this message translates to:
  /// **'You can’t use Nearbae for now. If you think this is a mistake, write to {email}.'**
  String suspended_body(String email);

  /// Subject of the email a suspended user sends.
  ///
  /// In en, this message translates to:
  /// **'Suspended account'**
  String get suspended_subject;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
