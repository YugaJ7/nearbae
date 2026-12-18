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

  /// Title on the Phase 5 group placeholder screen.
  ///
  /// In en, this message translates to:
  /// **'Your group'**
  String get group_placeholder_title;

  /// Body text on the Phase 5 group placeholder screen.
  ///
  /// In en, this message translates to:
  /// **'Chat, payments and order tracking arrive in the next update.'**
  String get group_placeholder_body;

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
  /// **'Profile'**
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
