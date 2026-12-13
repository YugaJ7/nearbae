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
  /// **'Join a verified or women-only circle. Agree on payment first and meet at a shared spot.'**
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
  /// **'Gender is used for women-only circle eligibility.'**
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

  /// Title of the women-only circle entry tile on the Choose a circle screen.
  ///
  /// In en, this message translates to:
  /// **'Women-only circle'**
  String get circles_choose_women_title;

  /// Subtitle of the women-only circle entry tile on the Choose a circle screen.
  ///
  /// In en, this message translates to:
  /// **'Visible to verified members only'**
  String get circles_choose_women_subtitle;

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

  /// Toggle label allowing eligible female users to create a women-only circle.
  ///
  /// In en, this message translates to:
  /// **'Women-only circle'**
  String get circles_request_women_only_label;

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

  /// Header bar title on the Women-only circle screen.
  ///
  /// In en, this message translates to:
  /// **'Women-only circle'**
  String get circles_women_header;

  /// Headline on the Women-only circle screen.
  ///
  /// In en, this message translates to:
  /// **'Choose who can see you.'**
  String get circles_women_title;

  /// Supporting copy explaining how women-only search visibility works.
  ///
  /// In en, this message translates to:
  /// **'When women-only mode is on, your intent is visible only to verified women in your circle.'**
  String get circles_women_body;

  /// Label for the women-only search visibility toggle.
  ///
  /// In en, this message translates to:
  /// **'Women-only search'**
  String get circles_women_search_label;

  /// State label shown when women-only search is enabled.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get circles_women_toggle_on;

  /// State label shown when women-only search is disabled.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get circles_women_toggle_off;

  /// Privacy footnote beneath the women-only search toggle.
  ///
  /// In en, this message translates to:
  /// **'Matching never shares your room or exact pin.'**
  String get circles_women_footnote;

  /// Label for the invite code input field on the Women-only circle screen.
  ///
  /// In en, this message translates to:
  /// **'Women-only circle invite code'**
  String get circles_women_code_label;

  /// Placeholder hint showing an example 8-character Crockford base32 invite code for a women-only circle.
  ///
  /// In en, this message translates to:
  /// **'e.g. 7KQ2M9XR'**
  String get circles_women_code_hint;

  /// Primary submit button on the Women-only circle screen.
  ///
  /// In en, this message translates to:
  /// **'Verify & join'**
  String get circles_women_submit;

  /// Note shown explaining who is eligible for women-only circles and search.
  ///
  /// In en, this message translates to:
  /// **'Only available when your profile gender is Woman.'**
  String get circles_women_eligibility_note;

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

  /// Error message when a user ineligible for women-only circles or search attempts to access them.
  ///
  /// In en, this message translates to:
  /// **'Only available when your profile gender is Woman.'**
  String get error_women_only_not_allowed;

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
