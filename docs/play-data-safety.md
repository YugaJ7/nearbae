# Google Play: Data safety and app content answers

Answers for Play Console → **Policy and programs → App content**. They follow what the app
really sends and stores. Update this file with every change to that. Definitions come from
[Google's Data safety help page](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en).

## Fix in the privacy policy before submitting

Google compares these answers with the policy. `web/legal/privacy.md` still differs from the app:

1. **Order history is missing.** The app keeps date, app, group size, role, amounts and the first names of the others
   until the account is deleted.
2. **"First name and initial" before a match is not true.** People nearby see the whole display name. Change the text, or
   ask for the app to show only the first name.
3. **The landmark is missing** from what people see before a match.
4. **Group chats are not always "deleted at once".** A report keeps up to 50 messages until 30 days after it is resolved,
   or up to a year if nobody resolves it.
5. **"At most 30 minutes" for posts is not true**, because a post can be renewed.
6. **Deleted accounts leave something behind for up to a year** when the person was suspended, hidden by reports or had a
   report upheld: the Firebase account ID, the Nearbae user ID and a hash of the email.
7. **"Settings →" does not exist in the app**: it is **Profile → Edit profile** and **Profile → Delete account**. Gender
   cannot be changed there.
8. **Placeholders** `[grievance email]` and `[City, State, India]` are not filled in.

## Overview questions

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **Yes** |
| Is all of the user data collected by your app encrypted in transit? | **Yes** (HTTPS and WSS only) |
| Do you provide a way for users to request that their data is deleted? | **Yes** |
| Delete account URL | `https://nearbae-in.web.app/delete-account` |

**Shared: No, for every type.** Firebase, MongoDB Atlas and Render work for Nearbae as service providers. What group
members see (name, UPI ID, chat) is sent because the user joins a group, which Google does not count as sharing.

**Processed ephemerally: No, for every type.** Even an order post stays in the database for 30 minutes, or longer when it is renewed.

## Data types to tick

| Category | Type | What it is in Nearbae | Required or optional | Purposes |
|---|---|---|---|---|
| Location | **Precise location** | Position of an order post or a nearby search, rounded to about 10 m. Google calls anything under 3 km² precise | Optional | App functionality |
| Location | **Approximate location** | City-level location that Firebase Analytics derives from the IP address | Required | Analytics |
| Personal info | **Name** | Display name | Required | App functionality, Account management |
| Personal info | **Email address** | Sign-in | Required | App functionality, Account management, Fraud prevention, security, and compliance |
| Personal info | **User IDs** | Firebase and Nearbae account IDs | Required | App functionality, Account management, Fraud prevention, security, and compliance |
| Personal info | **Other info** | Gender | Optional | App functionality |
| Financial info | **User payment info** | UPI ID, shown to group members only | Optional | App functionality |
| Financial info | **Purchase history** | Order history: app, date, group size, role, cart value, share, fee saved, and who else was in the group (first name and ID) | Required | App functionality |
| Messages | **Other in-app messages** | Group chat, deleted when the group closes. A report keeps the last 50 messages until 30 days after it is resolved, one year at most | Optional | App functionality, Fraud prevention, security, and compliance |
| App activity | **App interactions** | Events in SPEC §19, without names or IDs of people | Required | Analytics |
| App activity | **Other user-generated content** | Landmark, order items, ratings, report details | Optional | App functionality, Fraud prevention, security, and compliance |
| App info and performance | **Crash logs** | Crashlytics | Required | Analytics |
| App info and performance | **Diagnostics** | Device model, OS version and app state sent with a crash | Required | Analytics |
| Device or other IDs | **Device or other IDs** | Push token and Firebase installation ID. No advertising ID | Required | App functionality, Analytics |

**Do not tick:** phone number, address, contacts, photos, audio, files, calendar, health, web browsing, installed apps, SMS.

## Other App content sections

| Section | Answer |
|---|---|
| Privacy policy | `https://nearbae-in.web.app/privacy` |
| Ads | **No**, the app has no ads |
| Advertising ID | **No** (removed from the manifest, ADR 0037) |
| App access | **All or some functionality is restricted**: add the reviewer's Google account and the steps below |
| Target audience | **18 and over** only |
| Content rating | Users can talk to each other: **yes**. Shares the user's location with others: **only an approximate distance**. Users can report and block. No violence, gambling or sexual content |
| Government, financial features, health | None. UPI payments open the user's own UPI app; Nearbae never handles money |
| Location permission | Used only while the app is open. No background location |

### Steps for Google's reviewers
Enter the account details in Play Console only, never in this repository.

1. Tap **Get started**, then **Skip**, then **Continue with Google**, and use the review account.
2. Tick both boxes and tap **Agree and continue**.
3. Enter any name, choose any option under **Gender**, and tap **Continue**. The UPI ID is optional.
4. On "Where are you ordering from?", tap **Use this location** and allow location.
5. Tap **Not now** on the notification screen, or allow notifications.
6. On Home, tap **Start searching**, fill in **Cart value** and **Needed for free delivery**, and tap **Find neighbours**.
7. Nearby shows other people only when someone else is searching close by, so an empty radar is expected.
8. Account deletion: **Profile → Delete account → Delete account**, then confirm.
