import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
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
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navStatistics.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navStatistics;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @profileAndSettingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Profile & settings'**
  String get profileAndSettingsTooltip;

  /// No description provided for @titleProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get titleProfile;

  /// No description provided for @titleSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get titleSettings;

  /// No description provided for @titleSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get titleSync;

  /// No description provided for @titleActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get titleActivities;

  /// No description provided for @titleActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get titleActivity;

  /// No description provided for @titleAthlete.
  ///
  /// In en, this message translates to:
  /// **'Athlete'**
  String get titleAthlete;

  /// No description provided for @titlePlannedTraining.
  ///
  /// In en, this message translates to:
  /// **'Planned training'**
  String get titlePlannedTraining;

  /// No description provided for @titleTrainNow.
  ///
  /// In en, this message translates to:
  /// **'Train now'**
  String get titleTrainNow;

  /// No description provided for @refreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshTooltip;

  /// No description provided for @openSettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettingsButton;

  /// No description provided for @openProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Open Profile'**
  String get openProfileButton;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// No description provided for @connectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectedLabel;

  /// No description provided for @syncedWithIntervals.
  ///
  /// In en, this message translates to:
  /// **'Synced with Intervals.icu'**
  String get syncedWithIntervals;

  /// No description provided for @activityFallback.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityFallback;

  /// No description provided for @plannedSessionFallback.
  ///
  /// In en, this message translates to:
  /// **'Planned session'**
  String get plannedSessionFallback;

  /// No description provided for @heroActivitiesStatus.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Ready to train} =1{1 activity logged today} other{{count} activities logged today}}'**
  String heroActivitiesStatus(int count);

  /// No description provided for @notConnectedToIntervals.
  ///
  /// In en, this message translates to:
  /// **'Not connected to Intervals.icu'**
  String get notConnectedToIntervals;

  /// No description provided for @noWorkoutLoggedToday.
  ///
  /// In en, this message translates to:
  /// **'No workout logged today'**
  String get noWorkoutLoggedToday;

  /// No description provided for @finishSettingUp.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up'**
  String get finishSettingUp;

  /// No description provided for @connectIntervalsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Connect your Intervals.icu account to see your training data.'**
  String get connectIntervalsPrompt;

  /// No description provided for @setupLlmPrompt.
  ///
  /// In en, this message translates to:
  /// **'Set up an LLM provider (Claude, Ollama or an OpenAI-compatible server) to chat with the training agent.'**
  String get setupLlmPrompt;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncFailed;

  /// No description provided for @tssToday.
  ///
  /// In en, this message translates to:
  /// **'TSS today'**
  String get tssToday;

  /// No description provided for @tssWeek.
  ///
  /// In en, this message translates to:
  /// **'TSS week'**
  String get tssWeek;

  /// No description provided for @ctlLabel.
  ///
  /// In en, this message translates to:
  /// **'CTL'**
  String get ctlLabel;

  /// No description provided for @atlLabel.
  ///
  /// In en, this message translates to:
  /// **'ATL'**
  String get atlLabel;

  /// No description provided for @todaysActivities.
  ///
  /// In en, this message translates to:
  /// **'Today\'s activities'**
  String get todaysActivities;

  /// No description provided for @todaysTraining.
  ///
  /// In en, this message translates to:
  /// **'Today\'s training'**
  String get todaysTraining;

  /// No description provided for @tomorrowsTraining.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow\'s training'**
  String get tomorrowsTraining;

  /// No description provided for @nothingPlannedToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for today — rest day.'**
  String get nothingPlannedToday;

  /// No description provided for @nothingPlannedTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for tomorrow yet.'**
  String get nothingPlannedTomorrow;

  /// No description provided for @connectToSeePlan.
  ///
  /// In en, this message translates to:
  /// **'Connect your Intervals.icu account to see your plan.'**
  String get connectToSeePlan;

  /// No description provided for @connectInProfile.
  ///
  /// In en, this message translates to:
  /// **'Connect your Intervals.icu account in Profile'**
  String get connectInProfile;

  /// No description provided for @noTargetSet.
  ///
  /// In en, this message translates to:
  /// **'No target set'**
  String get noTargetSet;

  /// No description provided for @sportLabel.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get sportLabel;

  /// No description provided for @sportRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get sportRun;

  /// No description provided for @sportRide.
  ///
  /// In en, this message translates to:
  /// **'Ride'**
  String get sportRide;

  /// No description provided for @sportSwim.
  ///
  /// In en, this message translates to:
  /// **'Swim'**
  String get sportSwim;

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'Duration — {minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @intensityLabel.
  ///
  /// In en, this message translates to:
  /// **'Intensity'**
  String get intensityLabel;

  /// No description provided for @intensityRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get intensityRecovery;

  /// No description provided for @intensityEndurance.
  ///
  /// In en, this message translates to:
  /// **'Endurance'**
  String get intensityEndurance;

  /// No description provided for @intensityIntervals.
  ///
  /// In en, this message translates to:
  /// **'Intervals'**
  String get intensityIntervals;

  /// No description provided for @addCustomInstructions.
  ///
  /// In en, this message translates to:
  /// **'Add custom instructions'**
  String get addCustomInstructions;

  /// No description provided for @customInstructionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom instructions'**
  String get customInstructionsLabel;

  /// No description provided for @removeCustomInstructions.
  ///
  /// In en, this message translates to:
  /// **'Remove custom instructions'**
  String get removeCustomInstructions;

  /// No description provided for @customInstructionsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. \"keep the run flat, I want to save my legs for a race Saturday\"'**
  String get customInstructionsHint;

  /// No description provided for @trainNowEventTitle.
  ///
  /// In en, this message translates to:
  /// **'{intensity} {sport} session'**
  String trainNowEventTitle(String intensity, String sport);

  /// No description provided for @llmNeededForProposal.
  ///
  /// In en, this message translates to:
  /// **'Set up an LLM provider in Settings to get a proposal.'**
  String get llmNeededForProposal;

  /// No description provided for @proposeTraining.
  ///
  /// In en, this message translates to:
  /// **'Propose training'**
  String get proposeTraining;

  /// No description provided for @askAgain.
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get askAgain;

  /// No description provided for @addToGoogleCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to Google Calendar'**
  String get addToGoogleCalendar;

  /// No description provided for @couldNotOpenGoogleCalendar.
  ///
  /// In en, this message translates to:
  /// **'Could not open Google Calendar.'**
  String get couldNotOpenGoogleCalendar;

  /// No description provided for @thinkingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get thinkingEllipsis;

  /// No description provided for @toolFailedSuffix.
  ///
  /// In en, this message translates to:
  /// **'{label} — failed'**
  String toolFailedSuffix(String label);

  /// No description provided for @toolRunningGeneric.
  ///
  /// In en, this message translates to:
  /// **'Running {name}…'**
  String toolRunningGeneric(String name);

  /// No description provided for @trainNowToolChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your profile and cached data…'**
  String get trainNowToolChecking;

  /// No description provided for @trainNowToolDailyLoad.
  ///
  /// In en, this message translates to:
  /// **'Reading your daily load and wellness…'**
  String get trainNowToolDailyLoad;

  /// No description provided for @trainNowToolActivities.
  ///
  /// In en, this message translates to:
  /// **'Reading your recent activities…'**
  String get trainNowToolActivities;

  /// No description provided for @trainNowToolPlanned.
  ///
  /// In en, this message translates to:
  /// **'Reading your planned sessions…'**
  String get trainNowToolPlanned;

  /// No description provided for @trainNowToolSummary.
  ///
  /// In en, this message translates to:
  /// **'Summarising your last 7 days…'**
  String get trainNowToolSummary;

  /// No description provided for @trainNowToolGuidance.
  ///
  /// In en, this message translates to:
  /// **'Consulting the training reference…'**
  String get trainNowToolGuidance;

  /// No description provided for @trainNowToolSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing from Intervals.icu…'**
  String get trainNowToolSyncing;

  /// No description provided for @tssHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'TSS — last 42 days'**
  String get tssHistoryTitle;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @avgPerDay.
  ///
  /// In en, this message translates to:
  /// **'Avg / day'**
  String get avgPerDay;

  /// No description provided for @avgPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Avg / week'**
  String get avgPerWeek;

  /// No description provided for @dailyTss.
  ///
  /// In en, this message translates to:
  /// **'Daily TSS'**
  String get dailyTss;

  /// No description provided for @tapBarForDetails.
  ///
  /// In en, this message translates to:
  /// **'Tap a bar for its date and value.'**
  String get tapBarForDetails;

  /// No description provided for @selectedDayTss.
  ///
  /// In en, this message translates to:
  /// **'{date} · {tss} TSS'**
  String selectedDayTss(String date, int tss);

  /// No description provided for @connectForAthleteDetails.
  ///
  /// In en, this message translates to:
  /// **'Connect your Intervals.icu account in Profile to see your athlete details.'**
  String get connectForAthleteDetails;

  /// No description provided for @athleteIdLine.
  ///
  /// In en, this message translates to:
  /// **'Athlete ID {id} · synced with Intervals.icu'**
  String athleteIdLine(String id);

  /// No description provided for @bodyAndWellness.
  ///
  /// In en, this message translates to:
  /// **'Body & wellness'**
  String get bodyAndWellness;

  /// No description provided for @noWellnessCached.
  ///
  /// In en, this message translates to:
  /// **'No wellness data cached yet.'**
  String get noWellnessCached;

  /// No description provided for @weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weightLabel;

  /// No description provided for @restingHrLabel.
  ///
  /// In en, this message translates to:
  /// **'Resting HR'**
  String get restingHrLabel;

  /// No description provided for @hrvLabel.
  ///
  /// In en, this message translates to:
  /// **'HRV'**
  String get hrvLabel;

  /// No description provided for @thresholdsTitle.
  ///
  /// In en, this message translates to:
  /// **'Thresholds'**
  String get thresholdsTitle;

  /// No description provided for @noActivitiesForThresholds.
  ///
  /// In en, this message translates to:
  /// **'No activities cached yet, so no per-sport thresholds could be read.'**
  String get noActivitiesForThresholds;

  /// No description provided for @thresholdPaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Threshold pace'**
  String get thresholdPaceLabel;

  /// No description provided for @weightAsAnalysedLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight (as analysed)'**
  String get weightAsAnalysedLabel;

  /// No description provided for @asOfDate.
  ///
  /// In en, this message translates to:
  /// **'as of {date}'**
  String asOfDate(String date);

  /// No description provided for @calendarMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarMonth;

  /// No description provided for @calendarWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendarWeek;

  /// No description provided for @todayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayTooltip;

  /// No description provided for @noTrainingData.
  ///
  /// In en, this message translates to:
  /// **'No training data'**
  String get noTrainingData;

  /// No description provided for @nothingPlannedOrLogged.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned or logged this day.'**
  String get nothingPlannedOrLogged;

  /// No description provided for @plannedStatus.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get plannedStatus;

  /// No description provided for @completedStatus.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedStatus;

  /// No description provided for @messageAgentHint.
  ///
  /// In en, this message translates to:
  /// **'Message the training agent…'**
  String get messageAgentHint;

  /// No description provided for @askAboutTraining.
  ///
  /// In en, this message translates to:
  /// **'Ask about your training, progress, or plan'**
  String get askAboutTraining;

  /// No description provided for @pickLlmProviderToChat.
  ///
  /// In en, this message translates to:
  /// **'Pick an LLM provider in Settings to start chatting'**
  String get pickLlmProviderToChat;

  /// No description provided for @noReplyFromModel.
  ///
  /// In en, this message translates to:
  /// **'No reply came back from the model.'**
  String get noReplyFromModel;

  /// No description provided for @chatToolChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your profile and cached data…'**
  String get chatToolChecking;

  /// No description provided for @chatToolDailyLoad.
  ///
  /// In en, this message translates to:
  /// **'Reading your daily load and wellness…'**
  String get chatToolDailyLoad;

  /// No description provided for @chatToolActivities.
  ///
  /// In en, this message translates to:
  /// **'Reading your activities…'**
  String get chatToolActivities;

  /// No description provided for @chatToolPlanned.
  ///
  /// In en, this message translates to:
  /// **'Reading your planned sessions…'**
  String get chatToolPlanned;

  /// No description provided for @chatToolSummary.
  ///
  /// In en, this message translates to:
  /// **'Summarising your training…'**
  String get chatToolSummary;

  /// No description provided for @chatToolGuidance.
  ///
  /// In en, this message translates to:
  /// **'Consulting the training reference…'**
  String get chatToolGuidance;

  /// No description provided for @chatToolSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing from Intervals.icu…'**
  String get chatToolSyncing;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @appearanceDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get appearanceDeveloper;

  /// No description provided for @performanceUpTooltip.
  ///
  /// In en, this message translates to:
  /// **'More efficient than your recent average'**
  String get performanceUpTooltip;

  /// No description provided for @performanceDownTooltip.
  ///
  /// In en, this message translates to:
  /// **'Less efficient than your recent average'**
  String get performanceDownTooltip;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get enableNotifications;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sync completion and training-agent replies'**
  String get notificationsSubtitle;

  /// No description provided for @dailyTrainingReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily training reminder'**
  String get dailyTrainingReminder;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission was denied. Enable it for TriIQ in your device settings to turn this on.'**
  String get notificationPermissionDenied;

  /// No description provided for @reminderNeedsBackground.
  ///
  /// In en, this message translates to:
  /// **'The daily reminder needs the app to stay reachable in the background, which isn\'t available on this platform.'**
  String get reminderNeedsBackground;

  /// No description provided for @syncSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncSectionTitle;

  /// No description provided for @autoSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'Refresh this month automatically while the app is open, no more often than:'**
  String get autoSyncDescription;

  /// No description provided for @autoSyncMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String autoSyncMinutes(int minutes);

  /// No description provided for @autoSyncHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String autoSyncHours(int hours);

  /// No description provided for @backgroundSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep syncing in background'**
  String get backgroundSyncTitle;

  /// No description provided for @backgroundSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'Refresh the current week and your planned sessions even when the app is closed — only with a network connection and when the battery isn\'t low.'**
  String get backgroundSyncDescription;

  /// No description provided for @backgroundSyncNoRun.
  ///
  /// In en, this message translates to:
  /// **'No background run yet.'**
  String get backgroundSyncNoRun;

  /// No description provided for @backgroundSyncLastRun.
  ///
  /// In en, this message translates to:
  /// **'Last run: {when} – {result}'**
  String backgroundSyncLastRun(String when, String result);

  /// No description provided for @backgroundResultSuccess.
  ///
  /// In en, this message translates to:
  /// **'synced'**
  String get backgroundResultSuccess;

  /// No description provided for @backgroundResultSkippedFresh.
  ///
  /// In en, this message translates to:
  /// **'skipped, data was fresh'**
  String get backgroundResultSkippedFresh;

  /// No description provided for @backgroundResultAuthRejected.
  ///
  /// In en, this message translates to:
  /// **'key rejected, reconnect in Profile'**
  String get backgroundResultAuthRejected;

  /// No description provided for @backgroundResultFailed.
  ///
  /// In en, this message translates to:
  /// **'failed, will retry at the next run'**
  String get backgroundResultFailed;

  /// No description provided for @backgroundResultNotConnected.
  ///
  /// In en, this message translates to:
  /// **'not connected'**
  String get backgroundResultNotConnected;

  /// No description provided for @backgroundSyncUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Syncing while the app is closed is not available on this platform — it cannot wake a closed app. Data refreshes while the app is open.'**
  String get backgroundSyncUnsupported;

  /// No description provided for @backgroundSyncIntervalLabel.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get backgroundSyncIntervalLabel;

  /// No description provided for @backgroundInterval15Min.
  ///
  /// In en, this message translates to:
  /// **'Every 15 min'**
  String get backgroundInterval15Min;

  /// No description provided for @backgroundIntervalHourly.
  ///
  /// In en, this message translates to:
  /// **'Hourly'**
  String get backgroundIntervalHourly;

  /// No description provided for @backgroundInterval6Hours.
  ///
  /// In en, this message translates to:
  /// **'Every 6 h'**
  String get backgroundInterval6Hours;

  /// No description provided for @backgroundIntervalNightly.
  ///
  /// In en, this message translates to:
  /// **'Nightly'**
  String get backgroundIntervalNightly;

  /// No description provided for @backgroundSyncNotifyHint.
  ///
  /// In en, this message translates to:
  /// **'With notifications on, you get a notification when new activities or new or changed planned sessions arrive.'**
  String get backgroundSyncNotifyHint;

  /// No description provided for @backgroundSyncBatteryHint.
  ///
  /// In en, this message translates to:
  /// **'Android may delay or skip background runs to save battery. If runs are missed, set TriIQ\'s battery usage to \"Unrestricted\" in the system settings (Apps → TriIQ → Battery).'**
  String get backgroundSyncBatteryHint;

  /// No description provided for @backgroundUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'New in TriIQ'**
  String get backgroundUpdateTitle;

  /// No description provided for @backgroundUpdateActivities.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new activity.} other{{count} new activities.}}'**
  String backgroundUpdateActivities(int count);

  /// No description provided for @backgroundUpdateSessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new or changed planned session.} other{{count} new or changed planned sessions.}}'**
  String backgroundUpdateSessions(int count);

  /// No description provided for @llmProviderTitle.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get llmProviderTitle;

  /// No description provided for @claudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Claude'**
  String get claudeLabel;

  /// No description provided for @ollamaLabel.
  ///
  /// In en, this message translates to:
  /// **'Ollama'**
  String get ollamaLabel;

  /// No description provided for @claudeApiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Claude API key'**
  String get claudeApiKeyLabel;

  /// No description provided for @claudeKeyStoredHint.
  ///
  /// In en, this message translates to:
  /// **'A key is stored — type a new one to replace it'**
  String get claudeKeyStoredHint;

  /// No description provided for @showTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get showTooltip;

  /// No description provided for @hideTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hideTooltip;

  /// No description provided for @saveKeyButton.
  ///
  /// In en, this message translates to:
  /// **'Save key'**
  String get saveKeyButton;

  /// No description provided for @clearButton.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearButton;

  /// No description provided for @claudeModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Claude model'**
  String get claudeModelLabel;

  /// No description provided for @claudeKeySecureHelp.
  ///
  /// In en, this message translates to:
  /// **'The key is stored in your operating system\'s credential vault and sent only to Anthropic. Usage is billed to your own Anthropic account.'**
  String get claudeKeySecureHelp;

  /// No description provided for @claudeKeyInsecureHelp.
  ///
  /// In en, this message translates to:
  /// **'This build cannot store the key securely, so it is kept for this session only and you will re-enter it after a reload.'**
  String get claudeKeyInsecureHelp;

  /// No description provided for @ollamaServerUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Ollama server URL'**
  String get ollamaServerUrlLabel;

  /// No description provided for @ollamaCloudApiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Ollama Cloud API key'**
  String get ollamaCloudApiKeyLabel;

  /// No description provided for @ollamaApiKeyOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Ollama API key (optional)'**
  String get ollamaApiKeyOptionalLabel;

  /// No description provided for @ollamaKeyStoredHint.
  ///
  /// In en, this message translates to:
  /// **'A key is stored — type a new one to replace it'**
  String get ollamaKeyStoredHint;

  /// No description provided for @getAKeyButton.
  ///
  /// In en, this message translates to:
  /// **'Get a key'**
  String get getAKeyButton;

  /// No description provided for @testConnectionButton.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get testConnectionButton;

  /// No description provided for @ollamaModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Ollama model'**
  String get ollamaModelLabel;

  /// No description provided for @ollamaKeySecureHelp.
  ///
  /// In en, this message translates to:
  /// **'The key is stored in your operating system\'s credential vault and sent only to Ollama Cloud.'**
  String get ollamaKeySecureHelp;

  /// No description provided for @ollamaKeyInsecureHelp.
  ///
  /// In en, this message translates to:
  /// **'This build cannot store the key securely, so it is kept for this session only and you will re-enter it after a reload.'**
  String get ollamaKeyInsecureHelp;

  /// No description provided for @ollamaLocalHelp.
  ///
  /// In en, this message translates to:
  /// **'Nothing leaves your network. The model must support tool calling — without it the agent cannot read your training data. On a laptop or small server, Qwen3 (8B or 14B) did best at tool calling in a published 2025 test; Llama 3 models were much weaker.'**
  String get ollamaLocalHelp;

  /// No description provided for @claudeKeySavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Claude API key saved.'**
  String get claudeKeySavedMessage;

  /// No description provided for @claudeKeyRemovedMessage.
  ///
  /// In en, this message translates to:
  /// **'Claude API key removed.'**
  String get claudeKeyRemovedMessage;

  /// No description provided for @ollamaKeyRemovedMessage.
  ///
  /// In en, this message translates to:
  /// **'Ollama API key removed.'**
  String get ollamaKeyRemovedMessage;

  /// No description provided for @couldNotOpenUrl.
  ///
  /// In en, this message translates to:
  /// **'Could not open {url}'**
  String couldNotOpenUrl(String url);

  /// No description provided for @ollamaKeySavedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Ollama API key saved'**
  String get ollamaKeySavedPrefix;

  /// No description provided for @connectedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectedPrefix;

  /// No description provided for @connectedModelsMessage.
  ///
  /// In en, this message translates to:
  /// **'{prefix} — {count, plural, =0{connected, but no models are available on that server yet.} =1{1 model available.} other{{count} models available.}}'**
  String connectedModelsMessage(String prefix, int count);

  /// No description provided for @couldNotConnectKeyNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Could not connect: {error}. Key not saved.'**
  String couldNotConnectKeyNotSaved(String error);

  /// No description provided for @couldNotConnect.
  ///
  /// In en, this message translates to:
  /// **'Could not connect: {error}'**
  String couldNotConnect(String error);

  /// No description provided for @profileHeaderChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking saved connection…'**
  String get profileHeaderChecking;

  /// No description provided for @intervalsConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu connection'**
  String get intervalsConnectionTitle;

  /// No description provided for @checkingForSavedKey.
  ///
  /// In en, this message translates to:
  /// **'Checking for a saved API key…'**
  String get checkingForSavedKey;

  /// No description provided for @disconnectButton.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnectButton;

  /// No description provided for @apiKeyHelpSecure.
  ///
  /// In en, this message translates to:
  /// **'Find your API key under Settings on intervals.icu. It is kept in this device\'s secure credential store.'**
  String get apiKeyHelpSecure;

  /// No description provided for @apiKeyHelpInsecure.
  ///
  /// In en, this message translates to:
  /// **'Find your API key under Settings on intervals.icu. In the browser it is only held for this tab — browsers have no secure place to keep it, so you will re-enter it after a reload.'**
  String get apiKeyHelpInsecure;

  /// No description provided for @intervalsApiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu API key'**
  String get intervalsApiKeyLabel;

  /// No description provided for @connectButton.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectButton;

  /// No description provided for @couldNotConnectGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not connect: {error}'**
  String couldNotConnectGeneric(String error);

  /// No description provided for @moreSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pull training data from Intervals.icu'**
  String get moreSyncSubtitle;

  /// No description provided for @trainingPlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Training plans'**
  String get trainingPlansTitle;

  /// No description provided for @moreKnowledgeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your own coaching documents the agent can search'**
  String get moreKnowledgeSubtitle;

  /// No description provided for @knowledgeLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Knowledge library'**
  String get knowledgeLibraryTitle;

  /// No description provided for @knowledgeImportButton.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get knowledgeImportButton;

  /// No description provided for @knowledgeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get knowledgeEmptyTitle;

  /// No description provided for @knowledgeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Import Markdown or text files with your own coaching notes, swim sets or taper guides. The chat agent searches them alongside the built-in reference — they never change your training plan.'**
  String get knowledgeEmptyBody;

  /// No description provided for @knowledgeSectionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 section} other{{count} sections}}'**
  String knowledgeSectionCount(int count);

  /// No description provided for @knowledgeImportedOn.
  ///
  /// In en, this message translates to:
  /// **'Imported {date}'**
  String knowledgeImportedOn(String date);

  /// No description provided for @knowledgeDisabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get knowledgeDisabledLabel;

  /// No description provided for @knowledgeDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this document?'**
  String get knowledgeDeleteTitle;

  /// No description provided for @knowledgeDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" and its sections will be removed from this device.'**
  String knowledgeDeleteConfirm(String title);

  /// No description provided for @knowledgeDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Already imported'**
  String get knowledgeDuplicateTitle;

  /// No description provided for @knowledgeDuplicateBody.
  ///
  /// In en, this message translates to:
  /// **'A document named \"{fileName}\" already exists.'**
  String knowledgeDuplicateBody(String fileName);

  /// No description provided for @knowledgeReplaceButton.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get knowledgeReplaceButton;

  /// No description provided for @knowledgeKeepBothButton.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get knowledgeKeepBothButton;

  /// No description provided for @knowledgeImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 section imported} other{{count} sections imported}}'**
  String knowledgeImportSuccess(int count);

  /// No description provided for @knowledgeImportIgnoredBlocks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 structured block ignored} other{{count} structured blocks ignored}}'**
  String knowledgeImportIgnoredBlocks(int count);

  /// No description provided for @knowledgeImportRejected.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t import {fileName}: {reason}'**
  String knowledgeImportRejected(String fileName, String reason);

  /// No description provided for @syncNotConnectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get syncNotConnectedTitle;

  /// No description provided for @syncNotConnectedBody.
  ///
  /// In en, this message translates to:
  /// **'Connect your Intervals.icu account in Profile before syncing.'**
  String get syncNotConnectedBody;

  /// No description provided for @localCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Local cache'**
  String get localCacheTitle;

  /// No description provided for @localCacheBody.
  ///
  /// In en, this message translates to:
  /// **'Activities cached from {oldest} to {newest}\nLast synced {lastSynced}'**
  String localCacheBody(String oldest, String newest, String lastSynced);

  /// No description provided for @syncedMessage.
  ///
  /// In en, this message translates to:
  /// **'Synced {activities} activities, {wellness} wellness records.'**
  String syncedMessage(int activities, int wellness);

  /// No description provided for @syncFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {error}'**
  String syncFailedMessage(String error);

  /// No description provided for @syncScopeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get syncScopeToday;

  /// No description provided for @syncScopeMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get syncScopeMonth;

  /// No description provided for @syncScopeYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get syncScopeYear;

  /// No description provided for @syncScopeAll.
  ///
  /// In en, this message translates to:
  /// **'Everything (initial sync)'**
  String get syncScopeAll;

  /// No description provided for @noActivitiesCachedConnected.
  ///
  /// In en, this message translates to:
  /// **'No activities cached yet.'**
  String get noActivitiesCachedConnected;

  /// No description provided for @noActivitiesOfType.
  ///
  /// In en, this message translates to:
  /// **'No {sport} activities cached.'**
  String noActivitiesOfType(String sport);

  /// No description provided for @showAllActivities.
  ///
  /// In en, this message translates to:
  /// **'Show all activities'**
  String get showAllActivities;

  /// No description provided for @tssSuffix.
  ///
  /// In en, this message translates to:
  /// **'TSS'**
  String get tssSuffix;

  /// No description provided for @openInIntervals.
  ///
  /// In en, this message translates to:
  /// **'Open in Intervals.icu'**
  String get openInIntervals;

  /// No description provided for @timeInZone.
  ///
  /// In en, this message translates to:
  /// **'Time in zone'**
  String get timeInZone;

  /// No description provided for @distanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distanceLabel;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @elevationGainLabel.
  ///
  /// In en, this message translates to:
  /// **'Elevation gain'**
  String get elevationGainLabel;

  /// No description provided for @avgHrLabel.
  ///
  /// In en, this message translates to:
  /// **'Avg HR'**
  String get avgHrLabel;

  /// No description provided for @maxHrLabel.
  ///
  /// In en, this message translates to:
  /// **'Max HR'**
  String get maxHrLabel;

  /// No description provided for @avgPowerNpLabel.
  ///
  /// In en, this message translates to:
  /// **'Avg power (NP)'**
  String get avgPowerNpLabel;

  /// No description provided for @avgPowerLabel.
  ///
  /// In en, this message translates to:
  /// **'Avg power'**
  String get avgPowerLabel;

  /// No description provided for @caloriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get caloriesLabel;

  /// No description provided for @plannedTssLabel.
  ///
  /// In en, this message translates to:
  /// **'Planned TSS'**
  String get plannedTssLabel;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @indoorLabel.
  ///
  /// In en, this message translates to:
  /// **'Indoor'**
  String get indoorLabel;

  /// No description provided for @workoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get workoutTitle;

  /// No description provided for @statsNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected to Intervals.icu'**
  String get statsNotConnected;

  /// No description provided for @volumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volumeTitle;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get thisYear;

  /// No description provided for @rangeDaysShort.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String rangeDaysShort(int days);

  /// No description provided for @rangeOneYear.
  ///
  /// In en, this message translates to:
  /// **'1y'**
  String get rangeOneYear;

  /// No description provided for @noDataCachedForRange.
  ///
  /// In en, this message translates to:
  /// **'No data cached for this range yet.'**
  String get noDataCachedForRange;

  /// No description provided for @selectedDayValue.
  ///
  /// In en, this message translates to:
  /// **'{date}: {value}'**
  String selectedDayValue(String date, String value);

  /// No description provided for @tapChartForDay.
  ///
  /// In en, this message translates to:
  /// **'Tap the chart for a single day.'**
  String get tapChartForDay;

  /// No description provided for @currentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentLabel;

  /// No description provided for @changeLabel.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeLabel;

  /// No description provided for @avgLabel.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get avgLabel;

  /// No description provided for @rangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Low – high'**
  String get rangeLabel;

  /// No description provided for @whatThisMeans.
  ///
  /// In en, this message translates to:
  /// **'What this means'**
  String get whatThisMeans;

  /// No description provided for @metricCtlTitle.
  ///
  /// In en, this message translates to:
  /// **'Fitness (CTL)'**
  String get metricCtlTitle;

  /// No description provided for @metricAtlTitle.
  ///
  /// In en, this message translates to:
  /// **'Fatigue (ATL)'**
  String get metricAtlTitle;

  /// No description provided for @metricFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Form (CTL − ATL)'**
  String get metricFormTitle;

  /// No description provided for @metricRampTitle.
  ///
  /// In en, this message translates to:
  /// **'Ramp rate'**
  String get metricRampTitle;

  /// No description provided for @formLabel.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get formLabel;

  /// No description provided for @rampRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Ramp'**
  String get rampRateLabel;

  /// No description provided for @metricCtlExplainer.
  ///
  /// In en, this message translates to:
  /// **'Fitness (CTL) is a 42-day weighted average of your training load: the training you have built up over about six weeks. It measures load, not health, and it can keep rising while you dig yourself into a hole.'**
  String get metricCtlExplainer;

  /// No description provided for @metricAtlExplainer.
  ///
  /// In en, this message translates to:
  /// **'Fatigue (ATL) is the same average over 7 days — the load still sitting in your legs. It rises and falls quickly, and a high ATL inside a hard block is normal rather than a warning on its own.'**
  String get metricAtlExplainer;

  /// No description provided for @metricFormExplainer.
  ///
  /// In en, this message translates to:
  /// **'Form is Fitness minus Fatigue (CTL − ATL). Positive means you are carrying less recent load than usual, negative means recent training is heavy. Negative form is where fitness gets built; it is not a diagnosis.'**
  String get metricFormExplainer;

  /// No description provided for @metricRampExplainer.
  ///
  /// In en, this message translates to:
  /// **'Ramp rate is how fast CTL is changing. There is no universally safe number — judge it against your own history, your running volume, and how you are sleeping and recovering.'**
  String get metricRampExplainer;

  /// No description provided for @ftpValue.
  ///
  /// In en, this message translates to:
  /// **'FTP {watts} W'**
  String ftpValue(int watts);

  /// No description provided for @ofPlanned.
  ///
  /// In en, this message translates to:
  /// **'of {planned}'**
  String ofPlanned(int planned);

  /// No description provided for @weeklyGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {planned} TSS this week · {remaining} to go'**
  String weeklyGoalProgress(int completed, int planned, int remaining);

  /// No description provided for @weeklyGoalReached.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {planned} TSS this week · goal reached'**
  String weeklyGoalReached(int completed, int planned);

  /// No description provided for @weeklyLoadTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly load'**
  String get weeklyLoadTitle;

  /// No description provided for @fourWeekTrend.
  ///
  /// In en, this message translates to:
  /// **'4-week trend'**
  String get fourWeekTrend;

  /// No description provided for @completedVsPlanned.
  ///
  /// In en, this message translates to:
  /// **'Completed vs planned'**
  String get completedVsPlanned;

  /// No description provided for @selectedWeekLoad.
  ///
  /// In en, this message translates to:
  /// **'Week of {week}: {completed} TSS done, {planned} planned'**
  String selectedWeekLoad(String week, int completed, int planned);

  /// No description provided for @tapBarForWeek.
  ///
  /// In en, this message translates to:
  /// **'Tap a bar for one week.'**
  String get tapBarForWeek;

  /// No description provided for @weekSessionsAndTime.
  ///
  /// In en, this message translates to:
  /// **'{sessions} sessions · {time}'**
  String weekSessionsAndTime(int sessions, String time);

  /// No description provided for @completedLegend.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedLegend;

  /// No description provided for @plannedLegend.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get plannedLegend;

  /// No description provided for @fitnessTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Fitness trend'**
  String get fitnessTrendTitle;

  /// No description provided for @bySportTitle.
  ///
  /// In en, this message translates to:
  /// **'By sport'**
  String get bySportTitle;

  /// No description provided for @sessionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String sessionsCount(int count);

  /// No description provided for @indoorFtpLabel.
  ///
  /// In en, this message translates to:
  /// **'Indoor FTP'**
  String get indoorFtpLabel;

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'{years} yrs'**
  String ageYears(int years);

  /// No description provided for @thresholdsFromSettings.
  ///
  /// In en, this message translates to:
  /// **'From your current Intervals.icu sport settings.'**
  String get thresholdsFromSettings;

  /// No description provided for @thresholdsFromActivity.
  ///
  /// In en, this message translates to:
  /// **'Read from your most recent analysed activity.'**
  String get thresholdsFromActivity;

  /// No description provided for @newChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a new chat?'**
  String get newChatTitle;

  /// No description provided for @newChatConfirm.
  ///
  /// In en, this message translates to:
  /// **'This clears the conversation. Chats aren\'t saved anywhere.'**
  String get newChatConfirm;

  /// No description provided for @newChatButton.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get newChatButton;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @createButton.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createButton;

  /// No description provided for @messagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message} other{{count} messages}}'**
  String messagesCount(int count);

  /// No description provided for @chatSuggestionLastWeek.
  ///
  /// In en, this message translates to:
  /// **'How was last week?'**
  String get chatSuggestionLastWeek;

  /// No description provided for @chatSuggestionRecovered.
  ///
  /// In en, this message translates to:
  /// **'Am I recovered enough for intervals?'**
  String get chatSuggestionRecovered;

  /// No description provided for @chatSuggestionIntensity.
  ///
  /// In en, this message translates to:
  /// **'Is my intensity really 80/20?'**
  String get chatSuggestionIntensity;

  /// No description provided for @createInIntervals.
  ///
  /// In en, this message translates to:
  /// **'Create in Intervals.icu'**
  String get createInIntervals;

  /// No description provided for @connectToCreateWorkout.
  ///
  /// In en, this message translates to:
  /// **'Connect Intervals.icu to put this on your calendar.'**
  String get connectToCreateWorkout;

  /// No description provided for @preparingWorkout.
  ///
  /// In en, this message translates to:
  /// **'Preparing the workout…'**
  String get preparingWorkout;

  /// No description provided for @couldNotStructureWorkout.
  ///
  /// In en, this message translates to:
  /// **'The model didn\'t return a workout that could be created. Try asking again.'**
  String get couldNotStructureWorkout;

  /// No description provided for @couldNotCreateWorkout.
  ///
  /// In en, this message translates to:
  /// **'Could not create the workout: {error}'**
  String couldNotCreateWorkout(String error);

  /// No description provided for @workoutCreated.
  ///
  /// In en, this message translates to:
  /// **'“{name}” added to your Intervals.icu calendar.'**
  String workoutCreated(String name);

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// No description provided for @deleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteTooltip;

  /// No description provided for @couldNotDeleteWorkout.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the workout: {error}'**
  String couldNotDeleteWorkout(String error);

  /// No description provided for @workoutParsedByIntervals.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu turns these steps into a structured workout; anything it can\'t parse stays as the description.'**
  String get workoutParsedByIntervals;

  /// No description provided for @morePlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A load curve and weekly calendar toward your goal'**
  String get morePlanSubtitle;

  /// No description provided for @planGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get planGoalTitle;

  /// No description provided for @planNoGoal.
  ///
  /// In en, this message translates to:
  /// **'Set a goal and TriIQ proposes a training block from your recent training.'**
  String get planNoGoal;

  /// No description provided for @planSetGoal.
  ///
  /// In en, this message translates to:
  /// **'Set goal'**
  String get planSetGoal;

  /// No description provided for @planEditGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get planEditGoal;

  /// No description provided for @planGoalSummary.
  ///
  /// In en, this message translates to:
  /// **'{target} · {sport} · {days} days · {hours} h/week'**
  String planGoalSummary(String target, String sport, int days, String hours);

  /// No description provided for @planGoalTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get planGoalTarget;

  /// No description provided for @planGoalSport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get planGoalSport;

  /// No description provided for @planGoalDays.
  ///
  /// In en, this message translates to:
  /// **'Training days'**
  String get planGoalDays;

  /// No description provided for @planGoalHours.
  ///
  /// In en, this message translates to:
  /// **'Weekly hours: {hours}'**
  String planGoalHours(String hours);

  /// No description provided for @planGoalEventDate.
  ///
  /// In en, this message translates to:
  /// **'Event date (optional)'**
  String get planGoalEventDate;

  /// No description provided for @planGoalClearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get planGoalClearDate;

  /// No description provided for @planGoalBaseline.
  ///
  /// In en, this message translates to:
  /// **'Typical weekly load in TSS (optional)'**
  String get planGoalBaseline;

  /// No description provided for @planGoalBaselineHelp.
  ///
  /// In en, this message translates to:
  /// **'Used when there is not enough synced history.'**
  String get planGoalBaselineHelp;

  /// No description provided for @planGoalLimitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ramp limits'**
  String get planGoalLimitsTitle;

  /// No description provided for @planGoalMaxIncrease.
  ///
  /// In en, this message translates to:
  /// **'Max weekly load increase (%)'**
  String get planGoalMaxIncrease;

  /// No description provided for @planGoalMaxRamp.
  ///
  /// In en, this message translates to:
  /// **'Max CTL gain per week'**
  String get planGoalMaxRamp;

  /// No description provided for @planGoalLimitsNote.
  ///
  /// In en, this message translates to:
  /// **'These are starting points, not universally safe values. Adjust them to how you respond.'**
  String get planGoalLimitsNote;

  /// No description provided for @planSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get planSaveButton;

  /// No description provided for @planGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate plan'**
  String get planGenerate;

  /// No description provided for @planRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get planRegenerate;

  /// No description provided for @planRemoveUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Remove upcoming sessions'**
  String get planRemoveUpcoming;

  /// No description provided for @planRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove upcoming sessions?'**
  String get planRemoveTitle;

  /// No description provided for @planRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Sessions from today on are deleted from your Intervals.icu calendar. Completed and past sessions stay.'**
  String get planRemoveBody;

  /// No description provided for @planRemoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sessions to remove} =1{1 session removed} other{{count} sessions removed}}'**
  String planRemoved(int count);

  /// No description provided for @planNeedsBaselineTitle.
  ///
  /// In en, this message translates to:
  /// **'A baseline is needed'**
  String get planNeedsBaselineTitle;

  /// No description provided for @planBaselineDialogField.
  ///
  /// In en, this message translates to:
  /// **'Weekly load (TSS)'**
  String get planBaselineDialogField;

  /// No description provided for @planContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get planContinueButton;

  /// No description provided for @planGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not build a plan: {message}'**
  String planGenerateFailed(String message);

  /// No description provided for @planPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review your plan'**
  String get planPreviewTitle;

  /// No description provided for @planPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved until you take the plan. Tap a date to move a session.'**
  String get planPreviewNote;

  /// No description provided for @planConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Take as plan'**
  String get planConfirmButton;

  /// No description provided for @planCreateCalendarToo.
  ///
  /// In en, this message translates to:
  /// **'Also add to my phone calendar'**
  String get planCreateCalendarToo;

  /// No description provided for @planCreatedAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session created} other{{count} sessions created}}'**
  String planCreatedAll(int count);

  /// No description provided for @planCreatedPartial.
  ///
  /// In en, this message translates to:
  /// **'{created} created, {failed} failed'**
  String planCreatedPartial(int created, int failed);

  /// No description provided for @planRetryFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Retry 1 failed session} other{Retry {count} failed sessions}}'**
  String planRetryFailed(int count);

  /// No description provided for @planNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Connect Intervals.icu in Profile to build from your history and send plans there.'**
  String get planNotConnected;

  /// No description provided for @planWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Week {number} · {phase}'**
  String planWeekLabel(int number, String phase);

  /// No description provided for @planThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get planThisWeek;

  /// No description provided for @planPhaseBuild.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get planPhaseBuild;

  /// No description provided for @planPhaseBuildPlus.
  ///
  /// In en, this message translates to:
  /// **'Build+'**
  String get planPhaseBuildPlus;

  /// No description provided for @planPhasePeak.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get planPhasePeak;

  /// No description provided for @planPhaseRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get planPhaseRecovery;

  /// No description provided for @planTargetVsActual.
  ///
  /// In en, this message translates to:
  /// **'{actual} of {target} TSS'**
  String planTargetVsActual(int actual, int target);

  /// No description provided for @planTargetOnly.
  ///
  /// In en, this message translates to:
  /// **'Target {target} TSS'**
  String planTargetOnly(int target);

  /// No description provided for @planEasyShare.
  ///
  /// In en, this message translates to:
  /// **'{percent}% easy'**
  String planEasyShare(int percent);

  /// No description provided for @planOutside8020.
  ///
  /// In en, this message translates to:
  /// **'Below the 80/20 target'**
  String get planOutside8020;

  /// No description provided for @planLimitedIncrease.
  ///
  /// In en, this message translates to:
  /// **'Held back by the weekly increase limit'**
  String get planLimitedIncrease;

  /// No description provided for @planLimitedCtl.
  ///
  /// In en, this message translates to:
  /// **'Held back by the CTL ramp limit'**
  String get planLimitedCtl;

  /// No description provided for @planLimitedHours.
  ///
  /// In en, this message translates to:
  /// **'Held back by your weekly hours'**
  String get planLimitedHours;

  /// No description provided for @planKnowledgeWarning.
  ///
  /// In en, this message translates to:
  /// **'Some training knowledge could not be read, so built-in defaults were used.'**
  String get planKnowledgeWarning;

  /// No description provided for @planSessionFailed.
  ///
  /// In en, this message translates to:
  /// **'Not created'**
  String get planSessionFailed;

  /// No description provided for @planSessionMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min · {load} TSS'**
  String planSessionMinutes(int minutes, int load);

  /// No description provided for @planAddToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add plan to calendar'**
  String get planAddToCalendar;

  /// No description provided for @planCalendarDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event added to your calendar} other{{count} events added to your calendar}}'**
  String planCalendarDone(int count);

  /// No description provided for @planCalendarDenied.
  ///
  /// In en, this message translates to:
  /// **'Calendar access was denied.'**
  String get planCalendarDenied;

  /// No description provided for @planCalendarPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a calendar'**
  String get planCalendarPickTitle;

  /// No description provided for @planCalendarNone.
  ///
  /// In en, this message translates to:
  /// **'No writable calendar found.'**
  String get planCalendarNone;

  /// No description provided for @planOpenSingle.
  ///
  /// In en, this message translates to:
  /// **'Add to Google Calendar'**
  String get planOpenSingle;

  /// No description provided for @sportTriathlon.
  ///
  /// In en, this message translates to:
  /// **'Triathlon'**
  String get sportTriathlon;

  /// No description provided for @planGoalWeeks.
  ///
  /// In en, this message translates to:
  /// **'Plan length: {weeks} weeks'**
  String planGoalWeeks(int weeks);

  /// No description provided for @planGoalWeeksDefault.
  ///
  /// In en, this message translates to:
  /// **'Default: 8 weeks, or the weeks until your event.'**
  String get planGoalWeeksDefault;

  /// No description provided for @planGoalWeeksAuto.
  ///
  /// In en, this message translates to:
  /// **'Use default'**
  String get planGoalWeeksAuto;

  /// No description provided for @planGoalMixTitle.
  ///
  /// In en, this message translates to:
  /// **'Sport mix (share of weekly load)'**
  String get planGoalMixTitle;

  /// No description provided for @planGoalMixTotal.
  ///
  /// In en, this message translates to:
  /// **'Total {total}%'**
  String planGoalMixTotal(int total);

  /// No description provided for @planGoalMixShare.
  ///
  /// In en, this message translates to:
  /// **'{sport}: {percent}%'**
  String planGoalMixShare(String sport, int percent);

  /// No description provided for @planCurveTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly load'**
  String get planCurveTitle;

  /// No description provided for @planCurveHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a week up or down within its shaded band (80–120% of the proposal). Lower a week by more than 10% for recovery.'**
  String get planCurveHint;

  /// No description provided for @planCurveProposal.
  ///
  /// In en, this message translates to:
  /// **'Dashed line = proposed load from {baseline} TSS, up to +{percent}% a week. A default, not a rule.'**
  String planCurveProposal(int percent, int baseline);

  /// No description provided for @planCurveNeedsBaseline.
  ///
  /// In en, this message translates to:
  /// **'Not enough synced history to propose a load. Enter a typical weekly load in the goal.'**
  String get planCurveNeedsBaseline;

  /// No description provided for @planCurveWeekShort.
  ///
  /// In en, this message translates to:
  /// **'W{week}'**
  String planCurveWeekShort(int week);

  /// No description provided for @planCurveDragLabel.
  ///
  /// In en, this message translates to:
  /// **'Week {week} · {tss} TSS · {percent}%'**
  String planCurveDragLabel(int week, int percent, int tss);

  /// No description provided for @planCurveDelta.
  ///
  /// In en, this message translates to:
  /// **'{delta}% vs. previous week'**
  String planCurveDelta(String delta);

  /// No description provided for @planCurveSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a week to fine-tune it.'**
  String get planCurveSelectHint;

  /// No description provided for @planCurveIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase by 5 TSS'**
  String get planCurveIncrease;

  /// No description provided for @planCurveDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease by 5 TSS'**
  String get planCurveDecrease;

  /// No description provided for @planCurveUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get planCurveUndo;

  /// No description provided for @planCurveReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get planCurveReset;

  /// No description provided for @planCurveResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset the load curve?'**
  String get planCurveResetTitle;

  /// No description provided for @planCurveResetBody.
  ///
  /// In en, this message translates to:
  /// **'Every week goes back to its proposed TSS.'**
  String get planCurveResetBody;

  /// No description provided for @planCurveWeekSemantics.
  ///
  /// In en, this message translates to:
  /// **'Week {week}, {percent}% of proposal'**
  String planCurveWeekSemantics(int week, int percent);

  /// No description provided for @planCurveTssValue.
  ///
  /// In en, this message translates to:
  /// **'{tss} TSS'**
  String planCurveTssValue(int tss);

  /// No description provided for @planWarnRamp.
  ///
  /// In en, this message translates to:
  /// **'More than +{percent}% over the last build week'**
  String planWarnRamp(int percent);

  /// No description provided for @planWarnCtl.
  ///
  /// In en, this message translates to:
  /// **'Above the CTL ramp limit'**
  String get planWarnCtl;

  /// No description provided for @planWarnHours.
  ///
  /// In en, this message translates to:
  /// **'Needs more than your weekly hours'**
  String get planWarnHours;

  /// No description provided for @planWeekBySport.
  ///
  /// In en, this message translates to:
  /// **'{sport} {tss}'**
  String planWeekBySport(String sport, int tss);

  /// No description provided for @planTargetPlanned.
  ///
  /// In en, this message translates to:
  /// **'Target {target} · planned {planned} TSS'**
  String planTargetPlanned(int target, int planned);

  /// No description provided for @planCurveFactor.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of proposal'**
  String planCurveFactor(int percent);

  /// No description provided for @planTakenLocal.
  ///
  /// In en, this message translates to:
  /// **'Plan saved in TriIQ.'**
  String get planTakenLocal;

  /// No description provided for @planTakenNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Plan saved in TriIQ. Connect Intervals.icu to send it there.'**
  String get planTakenNotConnected;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// No description provided for @planSessionSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to Intervals.icu'**
  String get planSessionSent;

  /// No description provided for @planSessionLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Only in TriIQ'**
  String get planSessionLocalOnly;

  /// No description provided for @planSessionBadge.
  ///
  /// In en, this message translates to:
  /// **'TriIQ plan'**
  String get planSessionBadge;

  /// No description provided for @plannedTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Planned today'**
  String get plannedTodayTitle;

  /// No description provided for @plannedSourceIntervals.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu'**
  String get plannedSourceIntervals;

  /// No description provided for @showAllSteps.
  ///
  /// In en, this message translates to:
  /// **'Show all steps'**
  String get showAllSteps;

  /// No description provided for @showLessSteps.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLessSteps;

  /// No description provided for @findAlternative.
  ///
  /// In en, this message translates to:
  /// **'Find alternative'**
  String get findAlternative;

  /// No description provided for @changeTraining.
  ///
  /// In en, this message translates to:
  /// **'Change training'**
  String get changeTraining;

  /// No description provided for @replaceTodaySession.
  ///
  /// In en, this message translates to:
  /// **'Replace today\'s session'**
  String get replaceTodaySession;

  /// No description provided for @addAlongside.
  ///
  /// In en, this message translates to:
  /// **'Add alongside'**
  String get addAlongside;

  /// No description provided for @replacesSession.
  ///
  /// In en, this message translates to:
  /// **'Replaces “{name}”'**
  String replacesSession(String name);

  /// No description provided for @workoutReplaced.
  ///
  /// In en, this message translates to:
  /// **'{name} replaces today\'s session'**
  String workoutReplaced(String name);

  /// No description provided for @workoutReplacedLocal.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan session changed in TriIQ'**
  String get workoutReplacedLocal;

  /// No description provided for @replaceBothExist.
  ///
  /// In en, this message translates to:
  /// **'The new workout was created, but the old one could not be deleted, so both are on your calendar. Delete the old one from the Calendar.'**
  String get replaceBothExist;

  /// No description provided for @replaceRefusedSent.
  ///
  /// In en, this message translates to:
  /// **'This session is in Intervals.icu. Connect and turn on Send plan to Intervals.icu to replace it.'**
  String get replaceRefusedSent;

  /// No description provided for @replaceRefusedOffline.
  ///
  /// In en, this message translates to:
  /// **'Connect Intervals.icu to replace this session.'**
  String get replaceRefusedOffline;

  /// No description provided for @couldNotReplace.
  ///
  /// In en, this message translates to:
  /// **'Could not replace the session: {error}'**
  String couldNotReplace(String error);

  /// No description provided for @planChangeMissing.
  ///
  /// In en, this message translates to:
  /// **'That session is no longer in the plan.'**
  String get planChangeMissing;

  /// No description provided for @planChangePast.
  ///
  /// In en, this message translates to:
  /// **'That session or date is in the past.'**
  String get planChangePast;

  /// No description provided for @planChangeOutsidePlan.
  ///
  /// In en, this message translates to:
  /// **'That date is outside the plan\'s weeks.'**
  String get planChangeOutsidePlan;

  /// No description provided for @planChangeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That change isn\'t valid for the goal.'**
  String get planChangeInvalid;

  /// No description provided for @proposalCurveTitle.
  ///
  /// In en, this message translates to:
  /// **'Load graph change'**
  String get proposalCurveTitle;

  /// No description provided for @proposalPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'New training plan'**
  String get proposalPlanTitle;

  /// No description provided for @proposalMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move a session'**
  String get proposalMoveTitle;

  /// No description provided for @proposalRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove a session'**
  String get proposalRemoveTitle;

  /// No description provided for @proposalApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get proposalApply;

  /// No description provided for @proposalDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get proposalDismiss;

  /// No description provided for @proposalApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get proposalApplied;

  /// No description provided for @proposalDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get proposalDismissed;

  /// No description provided for @proposalStale.
  ///
  /// In en, this message translates to:
  /// **'Out of date: your goal or plan changed since. Ask again.'**
  String get proposalStale;

  /// No description provided for @proposalFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not apply: {error}'**
  String proposalFailed(String error);

  /// No description provided for @proposalPlanHint.
  ///
  /// In en, this message translates to:
  /// **'Apply opens the plan preview, where you take the plan.'**
  String get proposalPlanHint;

  /// No description provided for @chatToolPlanRead.
  ///
  /// In en, this message translates to:
  /// **'Reading your plan…'**
  String get chatToolPlanRead;

  /// No description provided for @chatToolProposing.
  ///
  /// In en, this message translates to:
  /// **'Preparing a proposal…'**
  String get chatToolProposing;

  /// No description provided for @planCurveRampValue.
  ///
  /// In en, this message translates to:
  /// **'Weekly increase: {percent}%'**
  String planCurveRampValue(int percent);

  /// No description provided for @planCurveHold.
  ///
  /// In en, this message translates to:
  /// **'Hold every 4th week'**
  String get planCurveHold;

  /// No description provided for @planCurveHoldHelp.
  ///
  /// In en, this message translates to:
  /// **'Weeks 4, 8, 12… keep the previous week\'s load instead of ramping.'**
  String get planCurveHoldHelp;

  /// No description provided for @planGoalSlotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Session mix (share of each sport\'s load)'**
  String get planGoalSlotsTitle;

  /// No description provided for @slotZ2.
  ///
  /// In en, this message translates to:
  /// **'Z2'**
  String get slotZ2;

  /// No description provided for @slotIntervals.
  ///
  /// In en, this message translates to:
  /// **'Intervals'**
  String get slotIntervals;

  /// No description provided for @slotLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get slotLong;

  /// No description provided for @planGoalSlotsReset.
  ///
  /// In en, this message translates to:
  /// **'Use the goal\'s default mix'**
  String get planGoalSlotsReset;

  /// No description provided for @planGoalPrefsTitle.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get planGoalPrefsTitle;

  /// No description provided for @planGoalLongDay.
  ///
  /// In en, this message translates to:
  /// **'Long {sport} on'**
  String planGoalLongDay(String sport);

  /// No description provided for @planGoalAnyDay.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get planGoalAnyDay;

  /// No description provided for @planGoalIntervalDays.
  ///
  /// In en, this message translates to:
  /// **'Interval days'**
  String get planGoalIntervalDays;

  /// No description provided for @planGoalPerDay.
  ///
  /// In en, this message translates to:
  /// **'Most sessions per day'**
  String get planGoalPerDay;

  /// No description provided for @planNoteLongDay.
  ///
  /// In en, this message translates to:
  /// **'The long {sport} couldn\'t go on its preferred day.'**
  String planNoteLongDay(String sport);

  /// No description provided for @planNoteIntervalDay.
  ///
  /// In en, this message translates to:
  /// **'The intervals couldn\'t go on a preferred interval day.'**
  String get planNoteIntervalDay;

  /// No description provided for @sportStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength & mobility'**
  String get sportStrength;

  /// No description provided for @planGoalStrengthTitle.
  ///
  /// In en, this message translates to:
  /// **'Strength & mobility'**
  String get planGoalStrengthTitle;

  /// No description provided for @planGoalStrengthHelp.
  ///
  /// In en, this message translates to:
  /// **'Sessions per week (WeightTraining). Heavier in build weeks, one maintenance session before the taper, mobility only in recovery and taper weeks, none in race week. Never the day before a key session. Counted apart from the endurance TSS target and the 80/20 share.'**
  String get planGoalStrengthHelp;

  /// No description provided for @planGoalStrengthDays.
  ///
  /// In en, this message translates to:
  /// **'Preferred strength days'**
  String get planGoalStrengthDays;

  /// No description provided for @planNoteStrength.
  ///
  /// In en, this message translates to:
  /// **'A strength session found no suitable day and was left out.'**
  String get planNoteStrength;

  /// No description provided for @planWeekStrength.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 strength & mobility session} other{{count} strength & mobility sessions}} · {minutes} min, outside the TSS target'**
  String planWeekStrength(int count, int minutes);

  /// No description provided for @weeklyStrengthValue.
  ///
  /// In en, this message translates to:
  /// **'Strength & mobility: {done} of {planned} sessions'**
  String weeklyStrengthValue(int done, int planned);

  /// No description provided for @sessionDiagramTitle.
  ///
  /// In en, this message translates to:
  /// **'Over time'**
  String get sessionDiagramTitle;

  /// No description provided for @sessionDiagramNoData.
  ///
  /// In en, this message translates to:
  /// **'This activity has no time-series data (for example a manual entry).'**
  String get sessionDiagramNoData;

  /// No description provided for @sessionIntervalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Intervals'**
  String get sessionIntervalsTitle;

  /// No description provided for @sessionIntervalN.
  ///
  /// In en, this message translates to:
  /// **'Interval {n}'**
  String sessionIntervalN(int n);

  /// No description provided for @streamPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get streamPower;

  /// No description provided for @streamHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get streamHeartRate;

  /// No description provided for @streamSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get streamSpeed;

  /// No description provided for @streamCadence.
  ///
  /// In en, this message translates to:
  /// **'Cadence'**
  String get streamCadence;

  /// No description provided for @streamAltitude.
  ///
  /// In en, this message translates to:
  /// **'Altitude'**
  String get streamAltitude;

  /// No description provided for @sessionEvaluationTitle.
  ///
  /// In en, this message translates to:
  /// **'Evaluation'**
  String get sessionEvaluationTitle;

  /// No description provided for @verdictOnTarget.
  ///
  /// In en, this message translates to:
  /// **'On target'**
  String get verdictOnTarget;

  /// No description provided for @verdictTooHard.
  ///
  /// In en, this message translates to:
  /// **'Too hard'**
  String get verdictTooHard;

  /// No description provided for @verdictTooEasy.
  ///
  /// In en, this message translates to:
  /// **'Too easy'**
  String get verdictTooEasy;

  /// No description provided for @verdictCutShort.
  ///
  /// In en, this message translates to:
  /// **'Cut short'**
  String get verdictCutShort;

  /// No description provided for @evalNoPlan.
  ///
  /// In en, this message translates to:
  /// **'No planned session to compare with.'**
  String get evalNoPlan;

  /// No description provided for @evalReasonShort.
  ///
  /// In en, this message translates to:
  /// **'{actual} of {planned} planned minutes'**
  String evalReasonShort(int actual, int planned);

  /// No description provided for @evalReasonTooIntense.
  ///
  /// In en, this message translates to:
  /// **'Planned easy, but {share} of the time was above the first threshold (limit {limit})'**
  String evalReasonTooIntense(String share, String limit);

  /// No description provided for @evalReasonNotIntense.
  ///
  /// In en, this message translates to:
  /// **'Planned hard, but only {share} of the time was above the first threshold (at least {minimum} expected)'**
  String evalReasonNotIntense(String share, String minimum);

  /// No description provided for @evalReasonLoad.
  ///
  /// In en, this message translates to:
  /// **'{actual} TSS against {planned} planned'**
  String evalReasonLoad(int actual, int planned);

  /// No description provided for @evalPlannedVsActual.
  ///
  /// In en, this message translates to:
  /// **'Planned: {name}'**
  String evalPlannedVsActual(String name);

  /// No description provided for @evalMinutes.
  ///
  /// In en, this message translates to:
  /// **'{actual} of {planned} min ({delta})'**
  String evalMinutes(int actual, int planned, String delta);

  /// No description provided for @evalLoad.
  ///
  /// In en, this message translates to:
  /// **'{actual} of {planned} TSS ({delta})'**
  String evalLoad(int actual, int planned, String delta);

  /// No description provided for @evalSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Intensity split'**
  String get evalSplitTitle;

  /// No description provided for @evalSplitNotAssessable.
  ///
  /// In en, this message translates to:
  /// **'No zone times for this session, so its intensity split cannot be assessed.'**
  String get evalSplitNotAssessable;

  /// No description provided for @domainLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get domainLow;

  /// No description provided for @domainModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get domainModerate;

  /// No description provided for @domainHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get domainHigh;

  /// No description provided for @evalDecoupling.
  ///
  /// In en, this message translates to:
  /// **'Aerobic decoupling: {percent}%'**
  String evalDecoupling(String percent);

  /// No description provided for @evalDecouplingNotAssessable.
  ///
  /// In en, this message translates to:
  /// **'Aerobic decoupling: not assessable (needs a steady session of at least an hour).'**
  String get evalDecouplingNotAssessable;

  /// No description provided for @evalThresholdsNote.
  ///
  /// In en, this message translates to:
  /// **'Thresholds follow the 80/20 rule in the training knowledge.'**
  String get evalThresholdsNote;

  /// No description provided for @askTrainer.
  ///
  /// In en, this message translates to:
  /// **'Ask the trainer'**
  String get askTrainer;

  /// No description provided for @chatAbout.
  ///
  /// In en, this message translates to:
  /// **'About: {title}'**
  String chatAbout(String title);

  /// No description provided for @plannedDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Done: {name}'**
  String plannedDoneTitle(String name);

  /// No description provided for @plannedOpenActivity.
  ///
  /// In en, this message translates to:
  /// **'Open the activity'**
  String get plannedOpenActivity;

  /// No description provided for @weeklyReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get weeklyReviewTitle;

  /// No description provided for @weeklyReviewTopic.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String weeklyReviewTopic(String date);

  /// No description provided for @previousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @weeklyCompliance.
  ///
  /// In en, this message translates to:
  /// **'Plan vs done'**
  String get weeklyCompliance;

  /// No description provided for @weeklyNothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing was planned this week.'**
  String get weeklyNothingPlanned;

  /// No description provided for @weeklyComplianceValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}% done ({done} of {planned} planned sessions)'**
  String weeklyComplianceValue(int percent, int done, int planned);

  /// No description provided for @weeklyLoadValue.
  ///
  /// In en, this message translates to:
  /// **'{load} of {planned} planned TSS'**
  String weeklyLoadValue(int load, int planned);

  /// No description provided for @weeklyMissed.
  ///
  /// In en, this message translates to:
  /// **'✗ missed: {name}'**
  String weeklyMissed(String name);

  /// No description provided for @weeklySplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Intensity (80/20)'**
  String get weeklySplitTitle;

  /// No description provided for @weeklyOutside8020.
  ///
  /// In en, this message translates to:
  /// **'Only {percent}% easy: below the 80/20 tolerance.'**
  String weeklyOutside8020(int percent);

  /// No description provided for @weeklyNoZones.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session has no zone data and is not counted.} other{{count} sessions have no zone data and are not counted.}}'**
  String weeklyNoZones(int count);

  /// No description provided for @weeklyTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Load trend'**
  String get weeklyTrendTitle;

  /// No description provided for @weeklyNoHistory.
  ///
  /// In en, this message translates to:
  /// **'Not enough earlier weeks cached to compare.'**
  String get weeklyNoHistory;

  /// No description provided for @weeklyVsRecent.
  ///
  /// In en, this message translates to:
  /// **'{delta}% against the 4-week average of {average} TSS'**
  String weeklyVsRecent(String delta, int average);

  /// No description provided for @weeklyFitness.
  ///
  /// In en, this message translates to:
  /// **'CTL {ctl}, ATL {atl} over the week; form {form}'**
  String weeklyFitness(String ctl, String atl, String form);

  /// No description provided for @weeklyNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get weeklyNoteTitle;

  /// No description provided for @weeklyNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggested by the trainer from the figures above (an inference, not a measurement).'**
  String get weeklyNoteLabel;

  /// No description provided for @weeklyOpenInChat.
  ///
  /// In en, this message translates to:
  /// **'Discuss in Chat'**
  String get weeklyOpenInChat;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// No description provided for @insightsBests.
  ///
  /// In en, this message translates to:
  /// **'Personal bests'**
  String get insightsBests;

  /// No description provided for @bestPower.
  ///
  /// In en, this message translates to:
  /// **'Best {duration} power {watts} W'**
  String bestPower(String duration, int watts);

  /// No description provided for @bestTime.
  ///
  /// In en, this message translates to:
  /// **'Fastest {distance}: {time}'**
  String bestTime(String distance, String time);

  /// No description provided for @bestOther.
  ///
  /// In en, this message translates to:
  /// **'Best effort {value}'**
  String bestOther(String value);

  /// No description provided for @bestWas.
  ///
  /// In en, this message translates to:
  /// **'{best} (was {previous})'**
  String bestWas(String best, String previous);

  /// No description provided for @insightsEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Aerobic efficiency'**
  String get insightsEfficiency;

  /// No description provided for @insightsEfficiencyChange.
  ///
  /// In en, this message translates to:
  /// **'Efficiency factor {value}: {change}% against your 6-week median ({sessions} easy sessions)'**
  String insightsEfficiencyChange(String value, String change, int sessions);

  /// No description provided for @insightsEfficiencyTooFew.
  ///
  /// In en, this message translates to:
  /// **'Efficiency factor {value}. Not enough history yet (needs {min} easy sessions in 6 weeks).'**
  String insightsEfficiencyTooFew(String value, int min);

  /// No description provided for @insightsRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery (estimate)'**
  String get insightsRecovery;

  /// No description provided for @insightsRecoveryHours.
  ///
  /// In en, this message translates to:
  /// **'About {hours} hours'**
  String insightsRecoveryHours(int hours);

  /// No description provided for @insightsRecoveryRule.
  ///
  /// In en, this message translates to:
  /// **'From {tss} TSS, by the recovery rule in the training knowledge.'**
  String insightsRecoveryRule(int tss);

  /// No description provided for @insightsRecoveryRuleForm.
  ///
  /// In en, this message translates to:
  /// **'From {tss} TSS, plus extra time because your form is {form}, by the recovery rule in the training knowledge.'**
  String insightsRecoveryRuleForm(int tss, String form);

  /// No description provided for @insightsRecoveryConflict.
  ///
  /// In en, this message translates to:
  /// **'That runs into tomorrow\'s {name}. Consider an easier alternative.'**
  String insightsRecoveryConflict(String name);

  /// No description provided for @newTrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'New training'**
  String get newTrainingTitle;

  /// No description provided for @newTrainingOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get newTrainingOk;

  /// No description provided for @newTrainingDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get newTrainingDetails;

  /// No description provided for @insightsPopupSetting.
  ///
  /// In en, this message translates to:
  /// **'Show new training when opening the app'**
  String get insightsPopupSetting;

  /// No description provided for @insightsPopupSettingHelp.
  ///
  /// In en, this message translates to:
  /// **'Today\'s new sessions with their analysis, once each.'**
  String get insightsPopupSettingHelp;

  /// No description provided for @calendarSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarSettingsTitle;

  /// No description provided for @calendarSendPlan.
  ///
  /// In en, this message translates to:
  /// **'Send plan to Intervals.icu'**
  String get calendarSendPlan;

  /// No description provided for @calendarSendPlanHelp.
  ///
  /// In en, this message translates to:
  /// **'Off keeps training plans in TriIQ only.'**
  String get calendarSendPlanHelp;

  /// No description provided for @calendarCopyEvents.
  ///
  /// In en, this message translates to:
  /// **'Copy planned events from Intervals.icu'**
  String get calendarCopyEvents;

  /// No description provided for @calendarCopyEventsHelp.
  ///
  /// In en, this message translates to:
  /// **'Off hides workouts planned in Intervals.icu. Completed activities still sync.'**
  String get calendarCopyEventsHelp;

  /// No description provided for @calendarSendNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Send your plan now?'**
  String get calendarSendNowTitle;

  /// No description provided for @calendarSendNowBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 upcoming plan session is only in TriIQ.} other{{count} upcoming plan sessions are only in TriIQ.}}'**
  String calendarSendNowBody(int count);

  /// No description provided for @calendarSendNow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send 1 session} other{Send {count} sessions}}'**
  String calendarSendNow(int count);

  /// No description provided for @calendarSendLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get calendarSendLater;

  /// No description provided for @planNotEnoughDays.
  ///
  /// In en, this message translates to:
  /// **'Your training days cannot hold this week. Add a day or set a sport to 0%.'**
  String get planNotEnoughDays;

  /// No description provided for @weeklyTargetsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly targets'**
  String get weeklyTargetsSectionTitle;

  /// No description provided for @weeklyTargetsSectionHelp.
  ///
  /// In en, this message translates to:
  /// **'A weekly training-time goal per sport. Leave a field blank for no target.'**
  String get weeklyTargetsSectionHelp;

  /// No description provided for @weeklyTargetHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'{sport} — hours per week'**
  String weeklyTargetHoursLabel(String sport);

  /// No description provided for @weeklyTargetShowOnToday.
  ///
  /// In en, this message translates to:
  /// **'Show on Today'**
  String get weeklyTargetShowOnToday;

  /// No description provided for @weeklyTargetShowOnTodayHelp.
  ///
  /// In en, this message translates to:
  /// **'A progress ring per sport with a target set.'**
  String get weeklyTargetShowOnTodayHelp;

  /// No description provided for @performanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Performance curves'**
  String get performanceTitle;

  /// No description provided for @performanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Best efforts by duration and distance, season against season'**
  String get performanceSubtitle;

  /// No description provided for @curveMetricPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get curveMetricPower;

  /// No description provided for @curveMetricPace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get curveMetricPace;

  /// No description provided for @curveMetricHr.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get curveMetricHr;

  /// No description provided for @curvePeriodThisSeason.
  ///
  /// In en, this message translates to:
  /// **'This season'**
  String get curvePeriodThisSeason;

  /// No description provided for @curvePeriodLastSeason.
  ///
  /// In en, this message translates to:
  /// **'Last season'**
  String get curvePeriodLastSeason;

  /// No description provided for @curvePeriodLast42.
  ///
  /// In en, this message translates to:
  /// **'Last 42 days'**
  String get curvePeriodLast42;

  /// No description provided for @curvePeriodNoData.
  ///
  /// In en, this message translates to:
  /// **'{period}: no data'**
  String curvePeriodNoData(String period);

  /// No description provided for @curvePeriodRange.
  ///
  /// In en, this message translates to:
  /// **'{period} ({from} – {to})'**
  String curvePeriodRange(String period, String from, String to);

  /// No description provided for @curveAxisDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get curveAxisDuration;

  /// No description provided for @curveAxisDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get curveAxisDistance;

  /// No description provided for @curveAxisPower.
  ///
  /// In en, this message translates to:
  /// **'Power (W)'**
  String get curveAxisPower;

  /// No description provided for @curveAxisHr.
  ///
  /// In en, this message translates to:
  /// **'Heart rate (bpm)'**
  String get curveAxisHr;

  /// No description provided for @curveAxisPace.
  ///
  /// In en, this message translates to:
  /// **'Pace ({unit})'**
  String curveAxisPace(String unit);

  /// No description provided for @curveTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap or drag the chart to read a value.'**
  String get curveTapHint;

  /// No description provided for @curveOpenSession.
  ///
  /// In en, this message translates to:
  /// **'Open session'**
  String get curveOpenSession;

  /// No description provided for @curveSessionNotCached.
  ///
  /// In en, this message translates to:
  /// **'That session isn\'t in the local cache yet — sync its date range first.'**
  String get curveSessionNotCached;

  /// No description provided for @curvesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No efforts for this sport and metric yet.'**
  String get curvesEmpty;

  /// No description provided for @keyEffortsTitle.
  ///
  /// In en, this message translates to:
  /// **'Key efforts'**
  String get keyEffortsTitle;

  /// No description provided for @keyEffortsChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get keyEffortsChange;

  /// No description provided for @modelCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Model fit (Intervals.icu)'**
  String get modelCardTitle;

  /// No description provided for @modelNone.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu returned no model fit for this curve.'**
  String get modelNone;

  /// No description provided for @modelSettingsValue.
  ///
  /// In en, this message translates to:
  /// **'In your settings'**
  String get modelSettingsValue;

  /// No description provided for @modelNoSettingsValue.
  ///
  /// In en, this message translates to:
  /// **'Not set in your Intervals.icu settings'**
  String get modelNoSettingsValue;

  /// No description provided for @modelGap.
  ///
  /// In en, this message translates to:
  /// **'Model {model} vs settings {settings}: {diff}'**
  String modelGap(String model, String settings, String diff);

  /// No description provided for @modelCriticalSpeed.
  ///
  /// In en, this message translates to:
  /// **'Critical speed'**
  String get modelCriticalSpeed;

  /// No description provided for @thresholdSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Threshold suggestions'**
  String get thresholdSuggestionsTitle;

  /// No description provided for @thresholdChangeLine.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String thresholdChangeLine(String from, String to);

  /// No description provided for @thresholdBasisRideSeasonModel.
  ///
  /// In en, this message translates to:
  /// **'This season\'s model fit is {percent}% above your current FTP.'**
  String thresholdBasisRideSeasonModel(String percent);

  /// No description provided for @thresholdBasisRideRecentModel.
  ///
  /// In en, this message translates to:
  /// **'The last 42 days\' model fit is {percent}% below your current FTP — likely dropped.'**
  String thresholdBasisRideRecentModel(String percent);

  /// No description provided for @thresholdBasisRunSeason60Min.
  ///
  /// In en, this message translates to:
  /// **'Your season\'s ~60-minute best effort is {percent}% faster than your current threshold pace.'**
  String thresholdBasisRunSeason60Min(String percent);

  /// No description provided for @thresholdBasisRunSeason40MinHeuristic.
  ///
  /// In en, this message translates to:
  /// **'Estimated from your season\'s ~40-minute best effort (heuristic: scaled toward a sustainable 60-minute pace).'**
  String get thresholdBasisRunSeason40MinHeuristic;

  /// No description provided for @thresholdBasisRunRecent60Min.
  ///
  /// In en, this message translates to:
  /// **'Your recent best effort is {percent}% slower than your current threshold pace — likely dropped.'**
  String thresholdBasisRunRecent60Min(String percent);

  /// No description provided for @thresholdBasisRunRecent40MinHeuristic.
  ///
  /// In en, this message translates to:
  /// **'Estimated from your recent ~40-minute best effort (heuristic) — likely dropped.'**
  String get thresholdBasisRunRecent40MinHeuristic;

  /// No description provided for @thresholdBasisSwimSeasonCss.
  ///
  /// In en, this message translates to:
  /// **'CSS from your season\'s 400 m and 200 m bests is {percent}% faster than your current threshold pace.'**
  String thresholdBasisSwimSeasonCss(String percent);

  /// No description provided for @thresholdBasisSwimRecentCss.
  ///
  /// In en, this message translates to:
  /// **'CSS from your recent 400 m / 200 m efforts is {percent}% slower — likely dropped.'**
  String thresholdBasisSwimRecentCss(String percent);

  /// No description provided for @thresholdReviewButton.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get thresholdReviewButton;

  /// No description provided for @thresholdUndoButton.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get thresholdUndoButton;

  /// No description provided for @thresholdConfirmSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Update threshold?'**
  String get thresholdConfirmSheetTitle;

  /// No description provided for @thresholdCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get thresholdCurrentLabel;

  /// No description provided for @thresholdNewLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get thresholdNewLabel;

  /// No description provided for @thresholdZonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Zone ranges'**
  String get thresholdZonesTitle;

  /// No description provided for @thresholdZonesBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get thresholdZonesBefore;

  /// No description provided for @thresholdZonesAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get thresholdZonesAfter;

  /// No description provided for @thresholdRecalcHrZones.
  ///
  /// In en, this message translates to:
  /// **'Also recalculate HR zones'**
  String get thresholdRecalcHrZones;

  /// No description provided for @thresholdPastLoadNote.
  ///
  /// In en, this message translates to:
  /// **'Past activities keep their recorded load — this only changes zones and new sessions going forward.'**
  String get thresholdPastLoadNote;

  /// No description provided for @thresholdIndoorFtpNote.
  ///
  /// In en, this message translates to:
  /// **'Indoor FTP is set separately and won\'t change.'**
  String get thresholdIndoorFtpNote;

  /// No description provided for @thresholdEffortsUsedTitle.
  ///
  /// In en, this message translates to:
  /// **'Efforts used'**
  String get thresholdEffortsUsedTitle;

  /// No description provided for @thresholdUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get thresholdUpdating;

  /// No description provided for @thresholdUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update: {error}'**
  String thresholdUpdateFailed(String error);

  /// No description provided for @thresholdUpdateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get thresholdUpdateSuccess;

  /// No description provided for @thresholdUndoSuccess.
  ///
  /// In en, this message translates to:
  /// **'Restored to the previous value'**
  String get thresholdUndoSuccess;

  /// No description provided for @thresholdUndoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t undo: {error}'**
  String thresholdUndoFailed(String error);

  /// No description provided for @readinessTitle.
  ///
  /// In en, this message translates to:
  /// **'Readiness'**
  String get readinessTitle;

  /// No description provided for @readinessReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get readinessReady;

  /// No description provided for @readinessCaution.
  ///
  /// In en, this message translates to:
  /// **'Caution'**
  String get readinessCaution;

  /// No description provided for @readinessBackOff.
  ///
  /// In en, this message translates to:
  /// **'Back off'**
  String get readinessBackOff;

  /// No description provided for @readinessAllOk.
  ///
  /// In en, this message translates to:
  /// **'All signals in your normal range'**
  String get readinessAllOk;

  /// No description provided for @readinessReasons.
  ///
  /// In en, this message translates to:
  /// **'Lowered by {signals}'**
  String readinessReasons(String signals);

  /// No description provided for @readinessNoData.
  ///
  /// In en, this message translates to:
  /// **'No wellness data'**
  String get readinessNoData;

  /// No description provided for @readinessNoDataHint.
  ///
  /// In en, this message translates to:
  /// **'Connect a watch or HRV app to Intervals.icu to see HRV, resting HR and sleep here.'**
  String get readinessNoDataHint;

  /// No description provided for @readinessWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for today\'s data (last: {date})'**
  String readinessWaiting(String date);

  /// No description provided for @readinessSignalHrv.
  ///
  /// In en, this message translates to:
  /// **'HRV'**
  String get readinessSignalHrv;

  /// No description provided for @readinessSignalRestingHr.
  ///
  /// In en, this message translates to:
  /// **'Resting HR'**
  String get readinessSignalRestingHr;

  /// No description provided for @readinessSignalSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get readinessSignalSleep;

  /// No description provided for @readinessSignalForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get readinessSignalForm;

  /// No description provided for @readinessSignalSubjective.
  ///
  /// In en, this message translates to:
  /// **'Fatigue / soreness'**
  String get readinessSignalSubjective;

  /// No description provided for @readinessRatingOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get readinessRatingOk;

  /// No description provided for @readinessRatingNoBaseline.
  ///
  /// In en, this message translates to:
  /// **'Not enough history yet'**
  String get readinessRatingNoBaseline;

  /// No description provided for @readinessRatingMissing.
  ///
  /// In en, this message translates to:
  /// **'No value today'**
  String get readinessRatingMissing;

  /// No description provided for @readinessRangeHrv.
  ///
  /// In en, this message translates to:
  /// **'Normal from {value} ms (avg {mean} ms)'**
  String readinessRangeHrv(String value, String mean);

  /// No description provided for @readinessRangeRestingHr.
  ///
  /// In en, this message translates to:
  /// **'Normal up to {value} bpm (avg {mean} bpm)'**
  String readinessRangeRestingHr(String value, String mean);

  /// No description provided for @readinessRangeSleep.
  ///
  /// In en, this message translates to:
  /// **'Normal from {value} h'**
  String readinessRangeSleep(String value);

  /// No description provided for @readinessRangeForm.
  ///
  /// In en, this message translates to:
  /// **'Normal from {value}'**
  String readinessRangeForm(String value);

  /// No description provided for @readinessSubjectiveValues.
  ///
  /// In en, this message translates to:
  /// **'Fatigue {fatigue} · soreness {soreness} (1 good, 4 bad)'**
  String readinessSubjectiveValues(String fatigue, String soreness);

  /// No description provided for @readinessDevice.
  ///
  /// In en, this message translates to:
  /// **'Device readiness {value}'**
  String readinessDevice(String value);

  /// No description provided for @readinessTrend.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get readinessTrend;

  /// No description provided for @readinessDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Thresholds are general defaults from the training knowledge, not medical advice.'**
  String get readinessDisclaimer;

  /// No description provided for @readinessHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Consider an easier day'**
  String get readinessHintTitle;

  /// No description provided for @readinessHintBody.
  ///
  /// In en, this message translates to:
  /// **'Readiness is {level} and today\'s plan has {session}.'**
  String readinessHintBody(String level, String session);

  /// No description provided for @readinessTopic.
  ///
  /// In en, this message translates to:
  /// **'Readiness today'**
  String get readinessTopic;

  /// No description provided for @readinessChatDraft.
  ///
  /// In en, this message translates to:
  /// **'My readiness today is {level} ({reasons}). Should I still do {session}?'**
  String readinessChatDraft(String level, String reasons, String session);

  /// No description provided for @proposalSwapTitle.
  ///
  /// In en, this message translates to:
  /// **'Swap two sessions'**
  String get proposalSwapTitle;

  /// No description provided for @proposalLetGoTitle.
  ///
  /// In en, this message translates to:
  /// **'Let it go'**
  String get proposalLetGoTitle;

  /// No description provided for @proposalCatchUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Catch up a missed session'**
  String get proposalCatchUpTitle;

  /// No description provided for @adaptMissedReason.
  ///
  /// In en, this message translates to:
  /// **'Missed on {day}: nothing logged for it.'**
  String adaptMissedReason(String day);

  /// No description provided for @adaptLoadUnderReason.
  ///
  /// In en, this message translates to:
  /// **'Week {week}: {actual} of {target} TSS done. Next week {from} → {to} TSS.'**
  String adaptLoadUnderReason(
    int week,
    int actual,
    int target,
    int from,
    int to,
  );

  /// No description provided for @adaptLoadOverReason.
  ///
  /// In en, this message translates to:
  /// **'Week {week}: {actual} of {target} TSS done, well above plan. Next week {from} → {to} TSS.'**
  String adaptLoadOverReason(
    int week,
    int actual,
    int target,
    int from,
    int to,
  );

  /// No description provided for @adaptLoadFloor.
  ///
  /// In en, this message translates to:
  /// **'Held at 80 % of the proposal; the ramp alone would say {load} TSS.'**
  String adaptLoadFloor(int load);

  /// No description provided for @adaptLoadRegenerate.
  ///
  /// In en, this message translates to:
  /// **'The week\'s sessions follow when you regenerate the plan.'**
  String get adaptLoadRegenerate;

  /// No description provided for @adaptReadinessReason.
  ///
  /// In en, this message translates to:
  /// **'Readiness: {level}.'**
  String adaptReadinessReason(String level);

  /// No description provided for @todayAdjustmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan adjustments'**
  String get todayAdjustmentsTitle;

  /// No description provided for @planPhaseTaper.
  ///
  /// In en, this message translates to:
  /// **'Taper'**
  String get planPhaseTaper;

  /// No description provided for @planPhaseRace.
  ///
  /// In en, this message translates to:
  /// **'Race week'**
  String get planPhaseRace;

  /// No description provided for @planCurveRaceShort.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get planCurveRaceShort;

  /// No description provided for @planEventBeyondPlan.
  ///
  /// In en, this message translates to:
  /// **'Your event is {weeks} weeks away, more than one block: this block builds without a taper. A plan ending with the taper can be generated once the event is at most 16 weeks away.'**
  String planEventBeyondPlan(int weeks);

  /// No description provided for @todayRaceCountdown.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Race tomorrow} other{Race in {days} days}}'**
  String todayRaceCountdown(int days);

  /// No description provided for @todayRaceDay.
  ///
  /// In en, this message translates to:
  /// **'Race day!'**
  String get todayRaceDay;

  /// No description provided for @feelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'How did it feel?'**
  String get feelDialogTitle;

  /// No description provided for @feelScaleHint.
  ///
  /// In en, this message translates to:
  /// **'1 good, 4 bad'**
  String get feelScaleHint;

  /// No description provided for @feelFatigueLabel.
  ///
  /// In en, this message translates to:
  /// **'Fatigue'**
  String get feelFatigueLabel;

  /// No description provided for @feelSorenessLabel.
  ///
  /// In en, this message translates to:
  /// **'Muscle soreness'**
  String get feelSorenessLabel;

  /// No description provided for @feelSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get feelSaveButton;

  /// No description provided for @feelActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Fatigue & soreness'**
  String get feelActionLabel;

  /// No description provided for @feelNotConnectedHint.
  ///
  /// In en, this message translates to:
  /// **'Connect Intervals.icu to set this'**
  String get feelNotConnectedHint;

  /// No description provided for @feelSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Fatigue & soreness'**
  String get feelSettingsTitle;

  /// No description provided for @feelPromptOnNewActivity.
  ///
  /// In en, this message translates to:
  /// **'Prompt for a recent activity'**
  String get feelPromptOnNewActivity;

  /// No description provided for @feelPromptOnNewActivityHelp.
  ///
  /// In en, this message translates to:
  /// **'Ask once, the first time a recent activity\'s detail screen opens, if that day has nothing set yet. Setting it manually on any activity always works, on or off.'**
  String get feelPromptOnNewActivityHelp;

  /// No description provided for @deleteDayTrainingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all trainings of the day?'**
  String get deleteDayTrainingsTitle;

  /// No description provided for @deleteDayTrainingsConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count} planned session(s) are removed from your Intervals.icu calendar. This can\'t be undone.'**
  String deleteDayTrainingsConfirm(int count);

  /// No description provided for @dayTrainingsDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count} session(s) deleted.'**
  String dayTrainingsDeleted(int count);

  /// No description provided for @customizeTodayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Customize Today'**
  String get customizeTodayTooltip;

  /// No description provided for @customizeTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize Today'**
  String get customizeTodayTitle;

  /// No description provided for @customizeTodayHelp.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder. Switch a section off to remove it from Today.'**
  String get customizeTodayHelp;

  /// No description provided for @customizeTodayReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get customizeTodayReset;

  /// No description provided for @todaySectionReadiness.
  ///
  /// In en, this message translates to:
  /// **'Readiness'**
  String get todaySectionReadiness;

  /// No description provided for @todaySectionMetrics.
  ///
  /// In en, this message translates to:
  /// **'Load metrics'**
  String get todaySectionMetrics;

  /// No description provided for @todaySectionThresholds.
  ///
  /// In en, this message translates to:
  /// **'Threshold suggestions'**
  String get todaySectionThresholds;

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsTitle;

  /// No description provided for @moreEventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Races, notes, holidays and more'**
  String get moreEventsSubtitle;

  /// No description provided for @eventsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No events yet. Add a race or a note.'**
  String get eventsEmpty;

  /// No description provided for @eventsUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get eventsUpcoming;

  /// No description provided for @eventsPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get eventsPast;

  /// No description provided for @eventAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add event'**
  String get eventAddTooltip;

  /// No description provided for @eventNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get eventNewTitle;

  /// No description provided for @eventEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get eventEditTitle;

  /// No description provided for @eventCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get eventCategoryLabel;

  /// No description provided for @eventNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get eventNameLabel;

  /// No description provided for @eventDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get eventDateLabel;

  /// No description provided for @eventEndDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Until (optional)'**
  String get eventEndDateLabel;

  /// No description provided for @eventSportLabel.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get eventSportLabel;

  /// No description provided for @eventDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get eventDescriptionLabel;

  /// No description provided for @eventSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get eventSaveButton;

  /// No description provided for @eventNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get eventNameRequired;

  /// No description provided for @eventNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Connect Intervals.icu to add or edit events.'**
  String get eventNotConnected;

  /// No description provided for @eventCouldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save the event: {error}'**
  String eventCouldNotSave(String error);

  /// No description provided for @eventDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is removed from your Intervals.icu calendar. This can\'t be undone.'**
  String eventDeleteConfirm(String name);

  /// No description provided for @eventDeleted.
  ///
  /// In en, this message translates to:
  /// **'“{name}” deleted.'**
  String eventDeleted(String name);

  /// No description provided for @eventCategoryRaceA.
  ///
  /// In en, this message translates to:
  /// **'Race (A)'**
  String get eventCategoryRaceA;

  /// No description provided for @eventCategoryRaceB.
  ///
  /// In en, this message translates to:
  /// **'Race (B)'**
  String get eventCategoryRaceB;

  /// No description provided for @eventCategoryRaceC.
  ///
  /// In en, this message translates to:
  /// **'Race (C)'**
  String get eventCategoryRaceC;

  /// No description provided for @eventCategoryNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get eventCategoryNote;

  /// No description provided for @eventCategoryHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get eventCategoryHoliday;

  /// No description provided for @eventCategorySick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get eventCategorySick;

  /// No description provided for @eventCategoryInjured.
  ///
  /// In en, this message translates to:
  /// **'Injured'**
  String get eventCategoryInjured;

  /// No description provided for @eventCategoryTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get eventCategoryTarget;

  /// No description provided for @eventCategorySeasonStart.
  ///
  /// In en, this message translates to:
  /// **'Season start'**
  String get eventCategorySeasonStart;

  /// No description provided for @chartZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get chartZoomIn;

  /// No description provided for @chartZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get chartZoomOut;

  /// No description provided for @chartZoomReset.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get chartZoomReset;

  /// No description provided for @streamSmoothing.
  ///
  /// In en, this message translates to:
  /// **'Smoothing'**
  String get streamSmoothing;

  /// No description provided for @smoothOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get smoothOff;

  /// No description provided for @zoomToInterval.
  ///
  /// In en, this message translates to:
  /// **'Zoom to interval'**
  String get zoomToInterval;

  /// No description provided for @metricTssTodayExplainer.
  ///
  /// In en, this message translates to:
  /// **'TSS (training stress score) puts one number on how hard today\'s sessions were, from duration and intensity. 100 is roughly an hour at your threshold. Compare it with what was planned, not with other people.'**
  String get metricTssTodayExplainer;

  /// No description provided for @metricTssWeekExplainer.
  ///
  /// In en, this message translates to:
  /// **'The sum of this week\'s TSS (Monday to Sunday) against what the plan asks for — the quickest check on whether you are on track. A single easy or hard day matters less than the week as a whole.'**
  String get metricTssWeekExplainer;

  /// No description provided for @tileShowHistory.
  ///
  /// In en, this message translates to:
  /// **'Show history'**
  String get tileShowHistory;

  /// No description provided for @weekActivitiesThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get weekActivitiesThisWeek;

  /// No description provided for @weekActivitiesAllSports.
  ///
  /// In en, this message translates to:
  /// **'All sports'**
  String get weekActivitiesAllSports;

  /// No description provided for @weekActivitiesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activities this week yet.'**
  String get weekActivitiesEmpty;

  /// No description provided for @yearGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Year goals'**
  String get yearGoalsTitle;

  /// No description provided for @yearGoalsHelp.
  ///
  /// In en, this message translates to:
  /// **'A distance goal per sport for this calendar year. Leave a field blank for no goal. Progress counts the activities cached on this device — sync the year in Settings → Data & privacy → Sync for the full picture.'**
  String get yearGoalsHelp;

  /// No description provided for @yearGoalKmLabel.
  ///
  /// In en, this message translates to:
  /// **'{sport} goal (km per year)'**
  String yearGoalKmLabel(String sport);

  /// No description provided for @yearGoalShowOnToday.
  ///
  /// In en, this message translates to:
  /// **'Show on Today'**
  String get yearGoalShowOnToday;

  /// No description provided for @yearGoalShowOnTodayHelp.
  ///
  /// In en, this message translates to:
  /// **'A progress card for your year goals.'**
  String get yearGoalShowOnTodayHelp;

  /// No description provided for @yearGoalOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get yearGoalOnTrack;

  /// No description provided for @yearGoalAhead.
  ///
  /// In en, this message translates to:
  /// **'{km} km ahead of pace'**
  String yearGoalAhead(String km);

  /// No description provided for @yearGoalBehind.
  ///
  /// In en, this message translates to:
  /// **'{km} km behind pace'**
  String yearGoalBehind(String km);

  /// No description provided for @yearGoalProjection.
  ///
  /// In en, this message translates to:
  /// **'On pace for {km} km'**
  String yearGoalProjection(String km);

  /// No description provided for @todaySectionYearGoals.
  ///
  /// In en, this message translates to:
  /// **'Year goals'**
  String get todaySectionYearGoals;

  /// No description provided for @analysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Metric explorer'**
  String get analysisTitle;

  /// No description provided for @analysisFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get analysisFilters;

  /// No description provided for @analysisPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get analysisPeriod;

  /// No description provided for @analysisRange30d.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get analysisRange30d;

  /// No description provided for @analysisRange90d.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get analysisRange90d;

  /// No description provided for @analysisRange6m.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get analysisRange6m;

  /// No description provided for @analysisRange1y.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get analysisRange1y;

  /// No description provided for @analysisRangeYtd.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get analysisRangeYtd;

  /// No description provided for @analysisRangeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get analysisRangeCustom;

  /// No description provided for @analysisSport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get analysisSport;

  /// No description provided for @analysisSportAll.
  ///
  /// In en, this message translates to:
  /// **'All sports'**
  String get analysisSportAll;

  /// No description provided for @analysisResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get analysisResolution;

  /// No description provided for @analysisDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get analysisDay;

  /// No description provided for @analysisWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get analysisWeek;

  /// No description provided for @analysisRolling.
  ///
  /// In en, this message translates to:
  /// **'Rolling average'**
  String get analysisRolling;

  /// No description provided for @analysisShowExtremes.
  ///
  /// In en, this message translates to:
  /// **'Mark min / max'**
  String get analysisShowExtremes;

  /// No description provided for @analysisShowBand.
  ///
  /// In en, this message translates to:
  /// **'Standard deviation band (±1 σ)'**
  String get analysisShowBand;

  /// No description provided for @analysisMetrics.
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get analysisMetrics;

  /// No description provided for @analysisMetricTss.
  ///
  /// In en, this message translates to:
  /// **'Training load (TSS)'**
  String get analysisMetricTss;

  /// No description provided for @analysisMetricHours.
  ///
  /// In en, this message translates to:
  /// **'Training time (h)'**
  String get analysisMetricHours;

  /// No description provided for @analysisMetricDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance (km)'**
  String get analysisMetricDistance;

  /// No description provided for @analysisMetricSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep (h)'**
  String get analysisMetricSleep;

  /// No description provided for @analysisHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any graph to compare all metrics at that point. Pinch or use + / − to zoom them together.'**
  String get analysisHint;

  /// No description provided for @analysisNoData.
  ///
  /// In en, this message translates to:
  /// **'No data in this period.'**
  String get analysisNoData;

  /// No description provided for @analysisPickMetric.
  ///
  /// In en, this message translates to:
  /// **'Select at least one metric above.'**
  String get analysisPickMetric;

  /// No description provided for @analysisWeekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String analysisWeekOf(String date);

  /// No description provided for @activityChatDraft.
  ///
  /// In en, this message translates to:
  /// **'Please review my session “{name}” from {date}: how did it go, and what should I do differently or next?'**
  String activityChatDraft(String name, String date);

  /// No description provided for @weeklyReviewChatDraft.
  ///
  /// In en, this message translates to:
  /// **'Please review my training week of {date}: what went well, what didn\'t, and what should I focus on next week?'**
  String weeklyReviewChatDraft(String date);

  /// No description provided for @tileChatDraft.
  ///
  /// In en, this message translates to:
  /// **'My {label} is {value} right now. What does that mean for my training, and should I change anything this week?'**
  String tileChatDraft(String label, String value);

  /// No description provided for @analysisChatDraft.
  ///
  /// In en, this message translates to:
  /// **'Here is my analysis for {period}. What stands out, and what should I adjust?'**
  String analysisChatDraft(String period);

  /// No description provided for @seasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get seasonTitle;

  /// No description provided for @moreSeasonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fitness forecast, race calendar, race predictor'**
  String get moreSeasonSubtitle;

  /// No description provided for @seasonNoFitness.
  ///
  /// In en, this message translates to:
  /// **'No fitness data yet. Sync Intervals.icu first.'**
  String get seasonNoFitness;

  /// No description provided for @seasonLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the season: {error}'**
  String seasonLoadError(String error);

  /// No description provided for @forecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Fitness forecast'**
  String get forecastTitle;

  /// No description provided for @forecastSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fitness, fatigue and form projected from your planned sessions. Days without a plan count as rest.'**
  String get forecastSubtitle;

  /// No description provided for @forecastCtl.
  ///
  /// In en, this message translates to:
  /// **'Fitness (CTL)'**
  String get forecastCtl;

  /// No description provided for @forecastAtl.
  ///
  /// In en, this message translates to:
  /// **'Fatigue (ATL)'**
  String get forecastAtl;

  /// No description provided for @forecastForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get forecastForm;

  /// No description provided for @forecastRaceForm.
  ///
  /// In en, this message translates to:
  /// **'Form on race day ({name}): {form}'**
  String forecastRaceForm(String name, String form);

  /// No description provided for @forecastBandLoaded.
  ///
  /// In en, this message translates to:
  /// **'Still carrying fatigue — expect heavy legs.'**
  String get forecastBandLoaded;

  /// No description provided for @forecastBandNeutral.
  ///
  /// In en, this message translates to:
  /// **'Balanced: neither fresh nor tired.'**
  String get forecastBandNeutral;

  /// No description provided for @forecastBandFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh — a good place to race from.'**
  String get forecastBandFresh;

  /// No description provided for @forecastBandDetrained.
  ///
  /// In en, this message translates to:
  /// **'Very fresh: fitness is starting to fade from too much rest.'**
  String get forecastBandDetrained;

  /// No description provided for @forecastPeak.
  ///
  /// In en, this message translates to:
  /// **'Form peaks on {date} at {form}.'**
  String forecastPeak(String date, String form);

  /// No description provided for @forecastPlannedEnd.
  ///
  /// In en, this message translates to:
  /// **'Fitness on {date}: {ctl} (form {form})'**
  String forecastPlannedEnd(String date, String ctl, String form);

  /// No description provided for @seasonTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Season timeline'**
  String get seasonTimelineTitle;

  /// No description provided for @seasonNoRaces.
  ///
  /// In en, this message translates to:
  /// **'No races yet. Add a race (priority A, B or C) under More → Events, or set an event date in your training goal.'**
  String get seasonNoRaces;

  /// No description provided for @seasonRaceLine.
  ///
  /// In en, this message translates to:
  /// **'{priority} race · {name} · {date} ({weeks} wk)'**
  String seasonRaceLine(String priority, String name, String date, int weeks);

  /// No description provided for @blockBase.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get blockBase;

  /// No description provided for @blockBuild.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get blockBuild;

  /// No description provided for @blockTaper.
  ///
  /// In en, this message translates to:
  /// **'Taper'**
  String get blockTaper;

  /// No description provided for @blockRace.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get blockRace;

  /// No description provided for @blockRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get blockRecovery;

  /// No description provided for @conflictsTitle.
  ///
  /// In en, this message translates to:
  /// **'Conflicts'**
  String get conflictsTitle;

  /// No description provided for @conflictNone.
  ///
  /// In en, this message translates to:
  /// **'No conflicts in your race calendar.'**
  String get conflictNone;

  /// No description provided for @conflictTooCloseA.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second} are both A races only {days} days apart. Peaking twice needs about 6 weeks — make one a B race.'**
  String conflictTooCloseA(String first, String second, int days);

  /// No description provided for @conflictInsideTaper.
  ///
  /// In en, this message translates to:
  /// **'{second} falls in the taper for {first}. Treat it as a training race or skip it.'**
  String conflictInsideTaper(String first, String second);

  /// No description provided for @conflictSameDay.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second} are on the same day.'**
  String conflictSameDay(String first, String second);

  /// No description provided for @conflictInsideRecovery.
  ///
  /// In en, this message translates to:
  /// **'{second} comes while you are still recovering from {first}.'**
  String conflictInsideRecovery(String first, String second);

  /// No description provided for @conflictDuringIllness.
  ///
  /// In en, this message translates to:
  /// **'{first} falls in a period you logged as sick or injured.'**
  String conflictDuringIllness(String first);

  /// No description provided for @healthSickTitle.
  ///
  /// In en, this message translates to:
  /// **'You are logged as sick'**
  String get healthSickTitle;

  /// No description provided for @healthInjuredTitle.
  ///
  /// In en, this message translates to:
  /// **'You are logged as injured'**
  String get healthInjuredTitle;

  /// No description provided for @healthReturningTitle.
  ///
  /// In en, this message translates to:
  /// **'Easing back into training'**
  String get healthReturningTitle;

  /// No description provided for @healthSickSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Day {days}. Rest is the plan — hard sessions come off the calendar.'**
  String healthSickSubtitle(int days);

  /// No description provided for @healthInjuredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Day {days}. Affected sessions become easy cross-training.'**
  String healthInjuredSubtitle(int days);

  /// No description provided for @healthReturnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Load builds from 50 % back to normal until {date}.'**
  String healthReturnSubtitle(String date);

  /// No description provided for @healthNoChanges.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned needs to change.'**
  String get healthNoChanges;

  /// No description provided for @healthChangeRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get healthChangeRest;

  /// No description provided for @healthChangeEasier.
  ///
  /// In en, this message translates to:
  /// **'Easy, {minutes} min (about {load} TSS)'**
  String healthChangeEasier(int minutes, int load);

  /// No description provided for @healthChangeCross.
  ///
  /// In en, this message translates to:
  /// **'Easy {sport}, {minutes} min instead'**
  String healthChangeCross(String sport, int minutes);

  /// No description provided for @healthReasonIllness.
  ///
  /// In en, this message translates to:
  /// **'Illness'**
  String get healthReasonIllness;

  /// No description provided for @healthReasonInjury.
  ///
  /// In en, this message translates to:
  /// **'Injury'**
  String get healthReasonInjury;

  /// No description provided for @healthReasonReturn.
  ///
  /// In en, this message translates to:
  /// **'Return ramp'**
  String get healthReasonReturn;

  /// No description provided for @healthApply.
  ///
  /// In en, this message translates to:
  /// **'Apply {count} changes'**
  String healthApply(int count);

  /// No description provided for @healthApplyConfirm.
  ///
  /// In en, this message translates to:
  /// **'This changes your planned sessions on Intervals.icu and in TriIQ.'**
  String get healthApplyConfirm;

  /// No description provided for @healthApplyDone.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions updated.'**
  String healthApplyDone(int count);

  /// No description provided for @healthApplyFailed.
  ///
  /// In en, this message translates to:
  /// **'Stopped after {done}: {error}'**
  String healthApplyFailed(int done, String error);

  /// No description provided for @healthLogHint.
  ///
  /// In en, this message translates to:
  /// **'Sick or injured? Log it as an event and TriIQ will reshape your plan.'**
  String get healthLogHint;

  /// No description provided for @healthLogButton.
  ///
  /// In en, this message translates to:
  /// **'Log illness or injury'**
  String get healthLogButton;

  /// No description provided for @racePredictorTitle.
  ///
  /// In en, this message translates to:
  /// **'Race predictor'**
  String get racePredictorTitle;

  /// No description provided for @racePredictorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Finish time, pacing and fuelling from your power and pace curves, your fitness and your race-day form.'**
  String get racePredictorSubtitle;

  /// No description provided for @raceChoose.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get raceChoose;

  /// No description provided for @raceSpec5k.
  ///
  /// In en, this message translates to:
  /// **'5 km run'**
  String get raceSpec5k;

  /// No description provided for @raceSpec10k.
  ///
  /// In en, this message translates to:
  /// **'10 km run'**
  String get raceSpec10k;

  /// No description provided for @raceSpecHalf.
  ///
  /// In en, this message translates to:
  /// **'Half marathon'**
  String get raceSpecHalf;

  /// No description provided for @raceSpecMarathon.
  ///
  /// In en, this message translates to:
  /// **'Marathon'**
  String get raceSpecMarathon;

  /// No description provided for @raceSpecRide100.
  ///
  /// In en, this message translates to:
  /// **'100 km ride'**
  String get raceSpecRide100;

  /// No description provided for @raceSpecSprint.
  ///
  /// In en, this message translates to:
  /// **'Sprint triathlon'**
  String get raceSpecSprint;

  /// No description provided for @raceSpecOlympic.
  ///
  /// In en, this message translates to:
  /// **'Olympic triathlon'**
  String get raceSpecOlympic;

  /// No description provided for @raceSpec703.
  ///
  /// In en, this message translates to:
  /// **'Half-distance triathlon (70.3)'**
  String get raceSpec703;

  /// No description provided for @raceSpec1406.
  ///
  /// In en, this message translates to:
  /// **'Full-distance triathlon (140.6)'**
  String get raceSpec1406;

  /// No description provided for @raceDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Race day'**
  String get raceDayLabel;

  /// No description provided for @raceDayAuto.
  ///
  /// In en, this message translates to:
  /// **'From my races'**
  String get raceDayAuto;

  /// No description provided for @raceDayNone.
  ///
  /// In en, this message translates to:
  /// **'No date (ignore form)'**
  String get raceDayNone;

  /// No description provided for @raceHot.
  ///
  /// In en, this message translates to:
  /// **'Hot conditions'**
  String get raceHot;

  /// No description provided for @raceTotal.
  ///
  /// In en, this message translates to:
  /// **'Predicted finish'**
  String get raceTotal;

  /// No description provided for @raceTransitions.
  ///
  /// In en, this message translates to:
  /// **'Transitions: T1 {t1}, T2 {t2}'**
  String raceTransitions(String t1, String t2);

  /// No description provided for @raceLegSwim.
  ///
  /// In en, this message translates to:
  /// **'Swim'**
  String get raceLegSwim;

  /// No description provided for @raceLegRide.
  ///
  /// In en, this message translates to:
  /// **'Ride'**
  String get raceLegRide;

  /// No description provided for @raceLegRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get raceLegRun;

  /// No description provided for @raceMissing.
  ///
  /// In en, this message translates to:
  /// **'Not enough data for: {legs}. Some hard efforts in training, then sync, will fix this.'**
  String raceMissing(String legs);

  /// No description provided for @raceSlowdown.
  ///
  /// In en, this message translates to:
  /// **'Includes a {pct} % allowance for fitness (CTL) and race-day form.'**
  String raceSlowdown(String pct);

  /// No description provided for @raceWatts.
  ///
  /// In en, this message translates to:
  /// **'{watts} W ({pct} % FTP)'**
  String raceWatts(int watts, String pct);

  /// No description provided for @raceWattsOnly.
  ///
  /// In en, this message translates to:
  /// **'{watts} W'**
  String raceWattsOnly(int watts);

  /// No description provided for @racePacingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pacing plan'**
  String get racePacingTitle;

  /// No description provided for @pacingStartControlled.
  ///
  /// In en, this message translates to:
  /// **'Start controlled'**
  String get pacingStartControlled;

  /// No description provided for @pacingHoldSteady.
  ///
  /// In en, this message translates to:
  /// **'Hold steady'**
  String get pacingHoldSteady;

  /// No description provided for @pacingFinishStrong.
  ///
  /// In en, this message translates to:
  /// **'Finish strong'**
  String get pacingFinishStrong;

  /// No description provided for @pacingNegativeSplit.
  ///
  /// In en, this message translates to:
  /// **'Settle in, build gently'**
  String get pacingNegativeSplit;

  /// No description provided for @pacingRange.
  ///
  /// In en, this message translates to:
  /// **'{start}–{end} km'**
  String pacingRange(String start, String end);

  /// No description provided for @fuelingTitle.
  ///
  /// In en, this message translates to:
  /// **'Fuelling plan'**
  String get fuelingTitle;

  /// No description provided for @fuelNone.
  ///
  /// In en, this message translates to:
  /// **'Under about 45 minutes water is enough.'**
  String get fuelNone;

  /// No description provided for @fuelCarbsPerHour.
  ///
  /// In en, this message translates to:
  /// **'{g} g carbohydrate per hour'**
  String fuelCarbsPerHour(int g);

  /// No description provided for @fuelFluidPerHour.
  ///
  /// In en, this message translates to:
  /// **'{ml} ml fluid per hour'**
  String fuelFluidPerHour(int ml);

  /// No description provided for @fuelSodiumPerHour.
  ///
  /// In en, this message translates to:
  /// **'{mg} mg sodium per hour'**
  String fuelSodiumPerHour(int mg);

  /// No description provided for @fuelTotals.
  ///
  /// In en, this message translates to:
  /// **'Race total: {carbs} g carbohydrate, {fluid} ml fluid'**
  String fuelTotals(int carbs, int fluid);

  /// No description provided for @fuelDayBefore.
  ///
  /// In en, this message translates to:
  /// **'Day before: about {g} g carbohydrate'**
  String fuelDayBefore(int g);

  /// No description provided for @fuelPreRace.
  ///
  /// In en, this message translates to:
  /// **'1–4 h before the start: about {g} g carbohydrate'**
  String fuelPreRace(int g);

  /// No description provided for @fuelStep.
  ///
  /// In en, this message translates to:
  /// **'{minute} min · {sport}: {carbs} g carbs, {fluid} ml'**
  String fuelStep(int minute, String sport, int carbs, int fluid);

  /// No description provided for @raceRange.
  ///
  /// In en, this message translates to:
  /// **'Likely range: {low}–{high}'**
  String raceRange(String low, String high);

  /// No description provided for @raceConfidenceHigh.
  ///
  /// In en, this message translates to:
  /// **'Good basis: recent race'**
  String get raceConfidenceHigh;

  /// No description provided for @raceConfidenceMedium.
  ///
  /// In en, this message translates to:
  /// **'Fair basis'**
  String get raceConfidenceMedium;

  /// No description provided for @raceConfidenceLow.
  ///
  /// In en, this message translates to:
  /// **'Rough estimate'**
  String get raceConfidenceLow;

  /// No description provided for @raceBasedOn.
  ///
  /// In en, this message translates to:
  /// **'Based on'**
  String get raceBasedOn;

  /// No description provided for @raceEvidenceRace.
  ///
  /// In en, this message translates to:
  /// **'Race {distance} in {time}, {date}'**
  String raceEvidenceRace(String distance, String time, String date);

  /// No description provided for @raceEvidenceTraining.
  ///
  /// In en, this message translates to:
  /// **'Fastest {distance} in training: {time}'**
  String raceEvidenceTraining(String distance, String time);

  /// No description provided for @raceEvidenceCs.
  ///
  /// In en, this message translates to:
  /// **'Critical speed from your pace curve'**
  String get raceEvidenceCs;

  /// No description provided for @raceEvidenceThreshold.
  ///
  /// In en, this message translates to:
  /// **'Your threshold pace setting'**
  String get raceEvidenceThreshold;

  /// No description provided for @raceHintNoRace.
  ///
  /// In en, this message translates to:
  /// **'No recent race found. Mark a run as a race in Intervals.icu, or run an all-out 3 to 5 km, to sharpen this.'**
  String get raceHintNoRace;

  /// No description provided for @raceHintSubmax.
  ///
  /// In en, this message translates to:
  /// **'Your training runs look easier than your threshold suggests, so you may be faster than this.'**
  String get raceHintSubmax;

  /// No description provided for @raceBacktest.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Checked on 1 of your past races: off by {pct} % on average.} other{Checked on {count} of your past races: off by {pct} % on average.}}'**
  String raceBacktest(int count, String pct);

  /// No description provided for @raceDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'A model estimate from your best efforts, not a promise. Course, weather and pacing decide the day.'**
  String get raceDisclaimer;

  /// No description provided for @raceAskTrainer.
  ///
  /// In en, this message translates to:
  /// **'Ask the trainer'**
  String get raceAskTrainer;

  /// No description provided for @raceChatDraft.
  ///
  /// In en, this message translates to:
  /// **'My race predictor says {time} for the {race}. Is that realistic, and what should I work on before race day?'**
  String raceChatDraft(String time, String race);

  /// No description provided for @brickTitleBikeRun.
  ///
  /// In en, this message translates to:
  /// **'Brick: bike → run'**
  String get brickTitleBikeRun;

  /// No description provided for @brickTitleSwimBike.
  ///
  /// In en, this message translates to:
  /// **'Brick: swim → bike'**
  String get brickTitleSwimBike;

  /// No description provided for @brickTransition.
  ///
  /// In en, this message translates to:
  /// **'Transition: {time}'**
  String brickTransition(String time);

  /// No description provided for @brickSettle.
  ///
  /// In en, this message translates to:
  /// **'Legs settled after {time}'**
  String brickSettle(String time);

  /// No description provided for @brickEarly.
  ///
  /// In en, this message translates to:
  /// **'First 10 min at {pct} % of your later speed'**
  String brickEarly(String pct);

  /// No description provided for @brickVerdictGood.
  ///
  /// In en, this message translates to:
  /// **'Strong brick'**
  String get brickVerdictGood;

  /// No description provided for @brickVerdictOk.
  ///
  /// In en, this message translates to:
  /// **'Decent brick'**
  String get brickVerdictOk;

  /// No description provided for @brickVerdictRough.
  ///
  /// In en, this message translates to:
  /// **'Rough start off the bike'**
  String get brickVerdictRough;

  /// No description provided for @brickVerdictUnknown.
  ///
  /// In en, this message translates to:
  /// **'Transition only'**
  String get brickVerdictUnknown;

  /// No description provided for @brickNoteSettledFast.
  ///
  /// In en, this message translates to:
  /// **'Legs came round quickly.'**
  String get brickNoteSettledFast;

  /// No description provided for @brickNoteSettledSlow.
  ///
  /// In en, this message translates to:
  /// **'It took a long time to find your rhythm.'**
  String get brickNoteSettledSlow;

  /// No description provided for @brickNoteSlowStart.
  ///
  /// In en, this message translates to:
  /// **'The opening minutes were much slower than the rest.'**
  String get brickNoteSlowStart;

  /// No description provided for @brickNoteHighEarlyCost.
  ///
  /// In en, this message translates to:
  /// **'Heart rate was high for the speed early on — pace the first 10 minutes by effort, not speed.'**
  String get brickNoteHighEarlyCost;

  /// No description provided for @brickNoteHardFirstLeg.
  ///
  /// In en, this message translates to:
  /// **'The first leg was hard (intensity 85 % or more), which usually costs the next one.'**
  String get brickNoteHardFirstLeg;

  /// No description provided for @brickNoteQuickTransition.
  ///
  /// In en, this message translates to:
  /// **'Quick transition.'**
  String get brickNoteQuickTransition;

  /// No description provided for @brickNoteLongTransition.
  ///
  /// In en, this message translates to:
  /// **'Long transition — fine in training, but practise it before a race.'**
  String get brickNoteLongTransition;

  /// No description provided for @brickNoteNoStream.
  ///
  /// In en, this message translates to:
  /// **'No data stream for the second leg, so only the transition is judged.'**
  String get brickNoteNoStream;

  /// No description provided for @brickSessions.
  ///
  /// In en, this message translates to:
  /// **'{first} + {second}'**
  String brickSessions(String first, String second);

  /// No description provided for @memoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Trainer memory'**
  String get memoryTitle;

  /// No description provided for @moreMemorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'What the trainer remembers about you'**
  String get moreMemorySubtitle;

  /// No description provided for @memoryIntro.
  ///
  /// In en, this message translates to:
  /// **'Standing preferences the trainer follows in every chat, e.g. \"No hard sessions on Fridays\" or \"Swim only in the mornings\". You can add, edit by deleting and re-adding, or remove them here. The trainer only saves one when you ask it to.'**
  String get memoryIntro;

  /// No description provided for @memoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing remembered yet.'**
  String get memoryEmpty;

  /// No description provided for @memoryAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add a preference…'**
  String get memoryAddHint;

  /// No description provided for @memoryAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get memoryAddButton;

  /// No description provided for @memoryFromTrainer.
  ///
  /// In en, this message translates to:
  /// **'saved by the trainer'**
  String get memoryFromTrainer;

  /// No description provided for @memoryDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get memoryDelete;

  /// No description provided for @memoryClear.
  ///
  /// In en, this message translates to:
  /// **'Remove all'**
  String get memoryClear;

  /// No description provided for @memoryClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove everything the trainer remembers?'**
  String get memoryClearConfirm;

  /// No description provided for @memoryFull.
  ///
  /// In en, this message translates to:
  /// **'The memory is full ({max} items). Remove one first.'**
  String memoryFull(int max);

  /// No description provided for @memoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String memoryCount(int count, int max);

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupTitle;

  /// No description provided for @backupIntro.
  ///
  /// In en, this message translates to:
  /// **'Export your synced data, plans, knowledge library and settings as one JSON file, and restore it on another device. Your Intervals.icu and AI keys are not included — reconnect after restoring.'**
  String get backupIntro;

  /// No description provided for @backupIncludeCaches.
  ///
  /// In en, this message translates to:
  /// **'Include chart caches'**
  String get backupIncludeCaches;

  /// No description provided for @backupIncludeCachesHelp.
  ///
  /// In en, this message translates to:
  /// **'Session streams and performance curves. Larger file; they can be fetched again.'**
  String get backupIncludeCachesHelp;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get backupExport;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup…'**
  String get backupRestore;

  /// No description provided for @backupExported.
  ///
  /// In en, this message translates to:
  /// **'Backup saved to {path}'**
  String backupExported(String path);

  /// No description provided for @backupShared.
  ///
  /// In en, this message translates to:
  /// **'Backup ready to share.'**
  String get backupShared;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {error}'**
  String backupFailed(String error);

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'From {date}: {activities} activities, {plans} plans, {total} rows in all, {settings} settings. This replaces the synced data, plans and knowledge library on this device.'**
  String backupRestoreBody(
    String date,
    int activities,
    int plans,
    int total,
    int settings,
  );

  /// No description provided for @backupRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupRestoreConfirm;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored. Restart TriIQ to apply the settings, and reconnect Intervals.icu if needed.'**
  String get backupRestored;

  /// No description provided for @backupUnknownDate.
  ///
  /// In en, this message translates to:
  /// **'an unknown date'**
  String get backupUnknownDate;

  /// No description provided for @forecastAssumed.
  ///
  /// In en, this message translates to:
  /// **'Nothing is planned after {date}, so from then on the forecast assumes you keep training at your current fitness level.'**
  String forecastAssumed(String date);

  /// No description provided for @pendingTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting to sync} other{{count} changes waiting to sync}}'**
  String pendingTitle(int count);

  /// No description provided for @pendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Made while Intervals.icu was out of reach. They are sent automatically when you are back online.'**
  String get pendingSubtitle;

  /// No description provided for @pendingSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get pendingSyncNow;

  /// No description provided for @pendingFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change could not be sent} other{{count} changes could not be sent}}'**
  String pendingFailedTitle(int count);

  /// No description provided for @pendingRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get pendingRetry;

  /// No description provided for @pendingDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get pendingDiscard;

  /// No description provided for @planQueuedOffline.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions will be sent to Intervals.icu when you are back online.'**
  String planQueuedOffline(int count);

  /// No description provided for @replaceQueuedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved here. Intervals.icu can\'t be reached, so the swap will be sent when you are back online.'**
  String get replaceQueuedOffline;

  /// No description provided for @fatigueWatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Fatigue is building'**
  String get fatigueWatchTitle;

  /// No description provided for @fatigueWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Fatigue warning'**
  String get fatigueWarningTitle;

  /// No description provided for @fatigueAdviceWatch.
  ///
  /// In en, this message translates to:
  /// **'Keep the next hard session honest — if it feels bad, cut it short or swap it for an easy one.'**
  String get fatigueAdviceWatch;

  /// No description provided for @fatigueAdviceWarning.
  ///
  /// In en, this message translates to:
  /// **'Several signals have been off for days. Take an easy or rest day and ask the trainer to ease this week.'**
  String get fatigueAdviceWarning;

  /// No description provided for @fatigueSignalHrv.
  ///
  /// In en, this message translates to:
  /// **'HRV below your normal on {bad} of the last {of} days'**
  String fatigueSignalHrv(int bad, int of);

  /// No description provided for @fatigueSignalRestingHr.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate raised on {bad} of the last {of} days'**
  String fatigueSignalRestingHr(int bad, int of);

  /// No description provided for @fatigueSignalSleep.
  ///
  /// In en, this message translates to:
  /// **'Under 6.5 hours of sleep on {bad} of the last {of} nights'**
  String fatigueSignalSleep(int bad, int of);

  /// No description provided for @fatigueSignalForm.
  ///
  /// In en, this message translates to:
  /// **'Form deeply negative on {bad} of the last {of} days'**
  String fatigueSignalForm(int bad, int of);

  /// No description provided for @fatigueSignalRamp.
  ///
  /// In en, this message translates to:
  /// **'Fitness ramping up fast on {bad} of the last {of} days'**
  String fatigueSignalRamp(int bad, int of);

  /// No description provided for @fatigueSignalSubjective.
  ///
  /// In en, this message translates to:
  /// **'You rated fatigue or soreness high on {bad} of the last {of} days'**
  String fatigueSignalSubjective(int bad, int of);

  /// No description provided for @fatigueAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask the trainer'**
  String get fatigueAsk;

  /// No description provided for @fatigueDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get fatigueDismiss;

  /// No description provided for @fatigueChatDraft.
  ///
  /// In en, this message translates to:
  /// **'My fatigue check says: {reasons}. Should I change anything this week?'**
  String fatigueChatDraft(String reasons);

  /// No description provided for @briefingTitle.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String briefingTitle(String date);

  /// No description provided for @briefingNoSession.
  ///
  /// In en, this message translates to:
  /// **'No session planned today.'**
  String get briefingNoSession;

  /// No description provided for @briefingSessions.
  ///
  /// In en, this message translates to:
  /// **'Planned: {sessions}'**
  String briefingSessions(String sessions);

  /// No description provided for @briefingMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String briefingMore(int count);

  /// No description provided for @briefingReadiness.
  ///
  /// In en, this message translates to:
  /// **'Readiness: {level}'**
  String briefingReadiness(String level);

  /// No description provided for @briefingFatigue.
  ///
  /// In en, this message translates to:
  /// **'Fatigue: {level}'**
  String briefingFatigue(String level);

  /// No description provided for @briefingForm.
  ///
  /// In en, this message translates to:
  /// **'Form {form} · CTL {ctl}'**
  String briefingForm(String form, String ctl);

  /// No description provided for @briefingRace.
  ///
  /// In en, this message translates to:
  /// **'{race}'**
  String briefingRace(String race);

  /// No description provided for @briefingHealth.
  ///
  /// In en, this message translates to:
  /// **'You are logged as {kind} — check the Season screen.'**
  String briefingHealth(String kind);

  /// No description provided for @briefingSick.
  ///
  /// In en, this message translates to:
  /// **'sick'**
  String get briefingSick;

  /// No description provided for @briefingInjured.
  ///
  /// In en, this message translates to:
  /// **'injured'**
  String get briefingInjured;

  /// No description provided for @briefingLevelReady.
  ///
  /// In en, this message translates to:
  /// **'ready'**
  String get briefingLevelReady;

  /// No description provided for @briefingLevelCaution.
  ///
  /// In en, this message translates to:
  /// **'caution'**
  String get briefingLevelCaution;

  /// No description provided for @briefingLevelBackOff.
  ///
  /// In en, this message translates to:
  /// **'back off'**
  String get briefingLevelBackOff;

  /// No description provided for @briefingLevelWatch.
  ///
  /// In en, this message translates to:
  /// **'building'**
  String get briefingLevelWatch;

  /// No description provided for @briefingLevelWarning.
  ///
  /// In en, this message translates to:
  /// **'warning'**
  String get briefingLevelWarning;

  /// No description provided for @morningBriefing.
  ///
  /// In en, this message translates to:
  /// **'Morning briefing'**
  String get morningBriefing;

  /// No description provided for @morningBriefingHelp.
  ///
  /// In en, this message translates to:
  /// **'A notification with today\'s session, readiness and form. It is prepared from your last sync, so readiness appears when your watch data is already in.'**
  String get morningBriefingHelp;

  /// No description provided for @weeklyHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'All sports'**
  String get weeklyHoursLabel;

  /// No description provided for @weeklyHoursTotal.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String weeklyHoursTotal(String hours);

  /// No description provided for @weeklyHoursOfTarget.
  ///
  /// In en, this message translates to:
  /// **'{hours} / {target} h'**
  String weeklyHoursOfTarget(String hours, String target);

  /// No description provided for @dayProposeTraining.
  ///
  /// In en, this message translates to:
  /// **'Propose training'**
  String get dayProposeTraining;

  /// No description provided for @dayProposeTrainingHelp.
  ///
  /// In en, this message translates to:
  /// **'Like Train now, but the session is placed on this day.'**
  String get dayProposeTrainingHelp;

  /// No description provided for @readinessFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get readinessFitness;

  /// No description provided for @dayCardToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayCardToday;

  /// No description provided for @dayCardLoadOfPlanned.
  ///
  /// In en, this message translates to:
  /// **'{done} / {planned} TSS'**
  String dayCardLoadOfPlanned(int done, int planned);

  /// No description provided for @dayCardLoadDone.
  ///
  /// In en, this message translates to:
  /// **'{done} TSS'**
  String dayCardLoadDone(int done);

  /// No description provided for @routeTitle.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get routeTitle;

  /// No description provided for @heroSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get heroSyncNow;

  /// No description provided for @heroMoreTooltip.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get heroMoreTooltip;

  /// No description provided for @heroSessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String heroSessions(int count);

  /// No description provided for @ollamaKeyCloudOnly.
  ///
  /// In en, this message translates to:
  /// **'An Ollama API key is only used with Ollama Cloud (https://ollama.com). A self-hosted server needs no key here.'**
  String get ollamaKeyCloudOnly;

  /// No description provided for @ollamaHttpWarning.
  ///
  /// In en, this message translates to:
  /// **'Unencrypted (http): prompts and training data are sent in plain text. Use it only for a server on your own network.'**
  String get ollamaHttpWarning;

  /// No description provided for @dayAddEvent.
  ///
  /// In en, this message translates to:
  /// **'Add event'**
  String get dayAddEvent;

  /// No description provided for @dayAddEventHelp.
  ///
  /// In en, this message translates to:
  /// **'Sick day, injury, holiday, note, race …'**
  String get dayAddEventHelp;

  /// No description provided for @anTitle.
  ///
  /// In en, this message translates to:
  /// **'Training analytics'**
  String get anTitle;

  /// No description provided for @anSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fitness by sport, intensity split, load safety, aerobic base'**
  String get anSubtitle;

  /// No description provided for @anSportSwim.
  ///
  /// In en, this message translates to:
  /// **'Swim'**
  String get anSportSwim;

  /// No description provided for @anSportRide.
  ///
  /// In en, this message translates to:
  /// **'Ride'**
  String get anSportRide;

  /// No description provided for @anSportRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get anSportRun;

  /// No description provided for @anSportOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get anSportOther;

  /// No description provided for @anSportFitnessTitle.
  ///
  /// In en, this message translates to:
  /// **'Fitness by sport'**
  String get anSportFitnessTitle;

  /// No description provided for @anSportFitnessHint.
  ///
  /// In en, this message translates to:
  /// **'Each line is that sport\'s own CTL or ATL, computed from its training load with the same 42/7-day model; together they add up to your total.'**
  String get anSportFitnessHint;

  /// No description provided for @anTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get anTotalLabel;

  /// No description provided for @anLoadSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Where your load comes from'**
  String get anLoadSourceTitle;

  /// No description provided for @anLoadSourceTap.
  ///
  /// In en, this message translates to:
  /// **'Tap a week to see its split.'**
  String get anLoadSourceTap;

  /// No description provided for @anLoadWeekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {week}: {total} TSS'**
  String anLoadWeekOf(String week, int total);

  /// No description provided for @anShareEntry.
  ///
  /// In en, this message translates to:
  /// **'{sport} {percent}%'**
  String anShareEntry(String sport, int percent);

  /// No description provided for @anIntensityTitle.
  ///
  /// In en, this message translates to:
  /// **'Intensity distribution'**
  String get anIntensityTitle;

  /// No description provided for @anWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get anWeekly;

  /// No description provided for @anMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get anMonthly;

  /// No description provided for @anZoneEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get anZoneEasy;

  /// No description provided for @anZoneThreshold.
  ///
  /// In en, this message translates to:
  /// **'Threshold'**
  String get anZoneThreshold;

  /// No description provided for @anZoneHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get anZoneHard;

  /// No description provided for @anIntensityHint.
  ///
  /// In en, this message translates to:
  /// **'Share of zone time. Easy is below the first threshold, threshold is the zones around it, hard is above. Power zones first, then heart rate, then pace.'**
  String get anIntensityHint;

  /// No description provided for @anModelPolarized.
  ///
  /// In en, this message translates to:
  /// **'Polarized'**
  String get anModelPolarized;

  /// No description provided for @anModelPyramidal.
  ///
  /// In en, this message translates to:
  /// **'Pyramidal'**
  String get anModelPyramidal;

  /// No description provided for @anModelThreshold.
  ///
  /// In en, this message translates to:
  /// **'Threshold-heavy'**
  String get anModelThreshold;

  /// No description provided for @anModelHigh.
  ///
  /// In en, this message translates to:
  /// **'High-intensity'**
  String get anModelHigh;

  /// No description provided for @anModelUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not enough zone time'**
  String get anModelUnknown;

  /// No description provided for @anPolarizationIndex.
  ///
  /// In en, this message translates to:
  /// **'Polarization index {value} (above 2 = polarized: mostly easy, some very hard, little in between)'**
  String anPolarizationIndex(String value);

  /// No description provided for @anIntensityPeriod.
  ///
  /// In en, this message translates to:
  /// **'{period}: {model}'**
  String anIntensityPeriod(String period, String model);

  /// No description provided for @anIntensitySplit.
  ///
  /// In en, this message translates to:
  /// **'{easy}% easy · {threshold}% threshold · {hard}% hard'**
  String anIntensitySplit(int easy, int threshold, int hard);

  /// No description provided for @anRangeOverall.
  ///
  /// In en, this message translates to:
  /// **'Whole range'**
  String get anRangeOverall;

  /// No description provided for @anSessionsNoZones.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions without zone data are not counted.'**
  String anSessionsNoZones(int count);

  /// No description provided for @anSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Load safety'**
  String get anSafetyTitle;

  /// No description provided for @anAcwr.
  ///
  /// In en, this message translates to:
  /// **'Acute:chronic'**
  String get anAcwr;

  /// No description provided for @anRamp.
  ///
  /// In en, this message translates to:
  /// **'Ramp rate'**
  String get anRamp;

  /// No description provided for @anMonotony.
  ///
  /// In en, this message translates to:
  /// **'Monotony'**
  String get anMonotony;

  /// No description provided for @anStrain.
  ///
  /// In en, this message translates to:
  /// **'Strain'**
  String get anStrain;

  /// No description provided for @anRiskSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get anRiskSafe;

  /// No description provided for @anRiskRisky.
  ///
  /// In en, this message translates to:
  /// **'Risky'**
  String get anRiskRisky;

  /// No description provided for @anRiskHigh.
  ///
  /// In en, this message translates to:
  /// **'Too fast'**
  String get anRiskHigh;

  /// No description provided for @anRiskHighMonotony.
  ///
  /// In en, this message translates to:
  /// **'Too uniform'**
  String get anRiskHighMonotony;

  /// No description provided for @anAcwrBands.
  ///
  /// In en, this message translates to:
  /// **'7-day load over 28-day load. Safe 0.8–1.3, risky up to 1.5, too fast above. The shaded band is the safe range.'**
  String get anAcwrBands;

  /// No description provided for @anRampBands.
  ///
  /// In en, this message translates to:
  /// **'CTL change over 7 days. Safe up to 5 a week, risky up to 8, too fast above.'**
  String get anRampBands;

  /// No description provided for @anMonotonyBands.
  ///
  /// In en, this message translates to:
  /// **'Mean daily load over its spread across 7 days. Safe up to 1.5, risky up to 2, above that the week is too uniform. Strain is the week\'s load times monotony.'**
  String get anMonotonyBands;

  /// No description provided for @anSafetyNeedHistory.
  ///
  /// In en, this message translates to:
  /// **'The ratio needs 28 days of cached activities.'**
  String get anSafetyNeedHistory;

  /// No description provided for @anAerobicTitle.
  ///
  /// In en, this message translates to:
  /// **'Aerobic base'**
  String get anAerobicTitle;

  /// No description provided for @anAerobicHint.
  ///
  /// In en, this message translates to:
  /// **'Long steady sessions: at least 60 minutes, mostly below the first threshold. Higher efficiency factor and lower decoupling mean a stronger base.'**
  String get anAerobicHint;

  /// No description provided for @anEfTitle.
  ///
  /// In en, this message translates to:
  /// **'Efficiency factor'**
  String get anEfTitle;

  /// No description provided for @anDecouplingTitle.
  ///
  /// In en, this message translates to:
  /// **'Decoupling (Pa:HR)'**
  String get anDecouplingTitle;

  /// No description provided for @anEfTrend.
  ///
  /// In en, this message translates to:
  /// **'EF trend {percent}% per month'**
  String anEfTrend(String percent);

  /// No description provided for @anEfTrendFlat.
  ///
  /// In en, this message translates to:
  /// **'EF trend: flat'**
  String get anEfTrendFlat;

  /// No description provided for @anDecouplingBands.
  ///
  /// In en, this message translates to:
  /// **'Under 5% is solid, 5–10% developing, above 10% the heart rate drifted too far. The shaded band is the solid range.'**
  String get anDecouplingBands;

  /// No description provided for @anAerobicEmpty.
  ///
  /// In en, this message translates to:
  /// **'No long steady sessions with an efficiency factor or decoupling in this range.'**
  String get anAerobicEmpty;

  /// No description provided for @anAerobicSessions.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions'**
  String anAerobicSessions(int count);

  /// No description provided for @anLatestDecoupling.
  ///
  /// In en, this message translates to:
  /// **'Latest decoupling {value}%'**
  String anLatestDecoupling(String value);

  /// No description provided for @cmpTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get cmpTitle;

  /// No description provided for @cmpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Two runs or rides overlaid on their streams and course, or two blocks of training'**
  String get cmpSubtitle;

  /// No description provided for @cmpCompareWith.
  ///
  /// In en, this message translates to:
  /// **'Compare with…'**
  String get cmpCompareWith;

  /// No description provided for @cmpTabActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get cmpTabActivities;

  /// No description provided for @cmpTabPeriods.
  ///
  /// In en, this message translates to:
  /// **'Periods'**
  String get cmpTabPeriods;

  /// No description provided for @cmpPickFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick the first activity'**
  String get cmpPickFirst;

  /// No description provided for @cmpPickSecond.
  ///
  /// In en, this message translates to:
  /// **'Pick the second activity'**
  String get cmpPickSecond;

  /// No description provided for @cmpPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an activity'**
  String get cmpPickTitle;

  /// No description provided for @cmpPickEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cached runs or rides to compare yet.'**
  String get cmpPickEmpty;

  /// No description provided for @cmpChooseTwo.
  ///
  /// In en, this message translates to:
  /// **'Pick two activities of the same sport to overlay them.'**
  String get cmpChooseTwo;

  /// No description provided for @cmpAxisDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get cmpAxisDistance;

  /// No description provided for @cmpAxisTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get cmpAxisTime;

  /// No description provided for @cmpNoDistance.
  ///
  /// In en, this message translates to:
  /// **'One of these has no distance stream, so only the time axis is available.'**
  String get cmpNoDistance;

  /// No description provided for @cmpNoStreams.
  ///
  /// In en, this message translates to:
  /// **'No stream data for these activities. Connect to Intervals.icu and try again.'**
  String get cmpNoStreams;

  /// No description provided for @cmpNoMetric.
  ///
  /// In en, this message translates to:
  /// **'Neither activity recorded this stream.'**
  String get cmpNoMetric;

  /// No description provided for @cmpTrackerHint.
  ///
  /// In en, this message translates to:
  /// **'Touch the chart or tap the map to move the tracker.'**
  String get cmpTrackerHint;

  /// No description provided for @cmpCourseTitle.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get cmpCourseTitle;

  /// No description provided for @cmpCourseOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the map full screen'**
  String get cmpCourseOpen;

  /// No description provided for @cmpStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Side by side'**
  String get cmpStatsTitle;

  /// No description provided for @cmpDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get cmpDistance;

  /// No description provided for @cmpTime.
  ///
  /// In en, this message translates to:
  /// **'Moving time'**
  String get cmpTime;

  /// No description provided for @cmpElevation.
  ///
  /// In en, this message translates to:
  /// **'Elevation'**
  String get cmpElevation;

  /// No description provided for @cmpLoad.
  ///
  /// In en, this message translates to:
  /// **'Load (TSS)'**
  String get cmpLoad;

  /// No description provided for @cmpAvgHr.
  ///
  /// In en, this message translates to:
  /// **'Avg heart rate'**
  String get cmpAvgHr;

  /// No description provided for @cmpAvgPower.
  ///
  /// In en, this message translates to:
  /// **'Avg power'**
  String get cmpAvgPower;

  /// No description provided for @cmpAvgSpeed.
  ///
  /// In en, this message translates to:
  /// **'Avg pace / speed'**
  String get cmpAvgSpeed;

  /// No description provided for @cmpEf.
  ///
  /// In en, this message translates to:
  /// **'Efficiency factor'**
  String get cmpEf;

  /// No description provided for @cmpDecoupling.
  ///
  /// In en, this message translates to:
  /// **'Decoupling'**
  String get cmpDecoupling;

  /// No description provided for @cmpEasyShare.
  ///
  /// In en, this message translates to:
  /// **'Easy share'**
  String get cmpEasyShare;

  /// No description provided for @cmpSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get cmpSessions;

  /// No description provided for @cmpBlockDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String cmpBlockDays(int days);

  /// No description provided for @cmpThisBlock.
  ///
  /// In en, this message translates to:
  /// **'This block'**
  String get cmpThisBlock;

  /// No description provided for @cmpPreviousBlock.
  ///
  /// In en, this message translates to:
  /// **'Previous block'**
  String get cmpPreviousBlock;

  /// No description provided for @cmpBlockLength.
  ///
  /// In en, this message translates to:
  /// **'Block length'**
  String get cmpBlockLength;

  /// No description provided for @cmpBlockRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String cmpBlockRange(String start, String end);

  /// No description provided for @cmpCumulative.
  ///
  /// In en, this message translates to:
  /// **'Cumulative by day'**
  String get cmpCumulative;

  /// No description provided for @cmpDayOfBlock.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String cmpDayOfBlock(int day);

  /// No description provided for @cmpNoBlockActivities.
  ///
  /// In en, this message translates to:
  /// **'No runs or rides in these two blocks.'**
  String get cmpNoBlockActivities;

  /// No description provided for @cmpFirst.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get cmpFirst;

  /// No description provided for @cmpSecond.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get cmpSecond;

  /// No description provided for @chartOptions.
  ///
  /// In en, this message translates to:
  /// **'Chart options'**
  String get chartOptions;

  /// No description provided for @chartOptionsStreams.
  ///
  /// In en, this message translates to:
  /// **'Streams'**
  String get chartOptionsStreams;

  /// No description provided for @chartOptionsAxis.
  ///
  /// In en, this message translates to:
  /// **'X axis'**
  String get chartOptionsAxis;

  /// No description provided for @chartOptionsRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get chartOptionsRange;

  /// No description provided for @chartOptionsView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get chartOptionsView;

  /// No description provided for @chartOptionsSport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get chartOptionsSport;

  /// No description provided for @chartOptionsBlock.
  ///
  /// In en, this message translates to:
  /// **'Block length'**
  String get chartOptionsBlock;

  /// No description provided for @readinessOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Readiness signals'**
  String get readinessOptionsTitle;

  /// No description provided for @readinessOptionsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose which values count toward the score, the status and the trainer\'s advice. Switched-off values are ignored everywhere. At least one must stay on.'**
  String get readinessOptionsHint;

  /// No description provided for @readinessOptionHrv.
  ///
  /// In en, this message translates to:
  /// **'Heart-rate variability against your own 60-day baseline'**
  String get readinessOptionHrv;

  /// No description provided for @readinessOptionRestingHr.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate against your own baseline'**
  String get readinessOptionRestingHr;

  /// No description provided for @readinessOptionSleep.
  ///
  /// In en, this message translates to:
  /// **'Hours slept last night'**
  String get readinessOptionSleep;

  /// No description provided for @readinessOptionForm.
  ///
  /// In en, this message translates to:
  /// **'Form: fitness minus fatigue (CTL − ATL)'**
  String get readinessOptionForm;

  /// No description provided for @readinessOptionSubjective.
  ///
  /// In en, this message translates to:
  /// **'Fatigue and soreness you logged today'**
  String get readinessOptionSubjective;

  /// No description provided for @readinessRatingExcluded.
  ///
  /// In en, this message translates to:
  /// **'Not used'**
  String get readinessRatingExcluded;

  /// No description provided for @readinessRatingBuildingBaseline.
  ///
  /// In en, this message translates to:
  /// **'Building baseline ({count}/{needed} days)'**
  String readinessRatingBuildingBaseline(int count, int needed);

  /// No description provided for @readinessSmoothedDetail.
  ///
  /// In en, this message translates to:
  /// **'{days}-day median {value} vs usual {mean} ± {sd} ({count} days)'**
  String readinessSmoothedDetail(
    int days,
    String value,
    String mean,
    String sd,
    int count,
  );

  /// No description provided for @readinessTodayRaw.
  ///
  /// In en, this message translates to:
  /// **'today {value}'**
  String readinessTodayRaw(String value);

  /// No description provided for @readinessSmoothingTitle.
  ///
  /// In en, this message translates to:
  /// **'HRV and resting HR smoothing'**
  String get readinessSmoothingTitle;

  /// No description provided for @readinessSmoothingHint.
  ///
  /// In en, this message translates to:
  /// **'Rate the median of the last few days with data, so one odd morning doesn\'t flip the status. More days react more slowly.'**
  String get readinessSmoothingHint;

  /// No description provided for @readinessSmoothingDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String readinessSmoothingDays(int days);

  /// No description provided for @readinessOptionsReset.
  ///
  /// In en, this message translates to:
  /// **'Use all signals'**
  String get readinessOptionsReset;

  /// No description provided for @durTitle.
  ///
  /// In en, this message translates to:
  /// **'Durability'**
  String get durTitle;

  /// No description provided for @durSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Power or pace after hours of work, against your fresh best'**
  String get durSubtitle;

  /// No description provided for @durFresh.
  ///
  /// In en, this message translates to:
  /// **'Season best'**
  String get durFresh;

  /// No description provided for @durAfterKj.
  ///
  /// In en, this message translates to:
  /// **'After {kj} kJ'**
  String durAfterKj(int kj);

  /// No description provided for @durAfterKm.
  ///
  /// In en, this message translates to:
  /// **'After {km} km'**
  String durAfterKm(int km);

  /// No description provided for @durRetained.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get durRetained;

  /// No description provided for @durHintRide.
  ///
  /// In en, this message translates to:
  /// **'How much of your fresh power is left once you have already done the work shown. An effort only counts when it starts after that much work, taken from your recent long rides.'**
  String get durHintRide;

  /// No description provided for @durHintRun.
  ///
  /// In en, this message translates to:
  /// **'How fast you can still run once you have already covered the distance shown. An effort only counts when it starts after that distance, taken from your recent long runs.'**
  String get durHintRun;

  /// No description provided for @durBasedOn.
  ///
  /// In en, this message translates to:
  /// **'Based on {analysed} of {candidates} long sessions in the last {days} days.'**
  String durBasedOn(int analysed, int candidates, int days);

  /// No description provided for @durFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions had no usable stream.'**
  String durFailed(int count);

  /// No description provided for @durReading.
  ///
  /// In en, this message translates to:
  /// **'Reading sessions {done}/{total}…'**
  String durReading(int done, int total);

  /// No description provided for @durNoneRide.
  ///
  /// In en, this message translates to:
  /// **'No rides with at least 1,000 kJ of work in this range.'**
  String get durNoneRide;

  /// No description provided for @durNoneRun.
  ///
  /// In en, this message translates to:
  /// **'No runs of at least 10 km in this range.'**
  String get durNoneRun;

  /// No description provided for @durNoData.
  ///
  /// In en, this message translates to:
  /// **'Not enough work in the sessions found to reach these levels.'**
  String get durNoData;

  /// No description provided for @wtTitle.
  ///
  /// In en, this message translates to:
  /// **'Wellness trends'**
  String get wtTitle;

  /// No description provided for @wtSubtitle.
  ///
  /// In en, this message translates to:
  /// **'HRV, resting HR, sleep and weight over time, with a 7-day average and your usual range'**
  String get wtSubtitle;

  /// No description provided for @wtMetricWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get wtMetricWeight;

  /// No description provided for @wtLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get wtLatest;

  /// No description provided for @wtAverage.
  ///
  /// In en, this message translates to:
  /// **'7-day avg'**
  String get wtAverage;

  /// No description provided for @wtWeek.
  ///
  /// In en, this message translates to:
  /// **'vs a week ago'**
  String get wtWeek;

  /// No description provided for @wtBelow.
  ///
  /// In en, this message translates to:
  /// **'Below your usual range'**
  String get wtBelow;

  /// No description provided for @wtWithin.
  ///
  /// In en, this message translates to:
  /// **'In your usual range'**
  String get wtWithin;

  /// No description provided for @wtAbove.
  ///
  /// In en, this message translates to:
  /// **'Above your usual range'**
  String get wtAbove;

  /// No description provided for @wtBandNote.
  ///
  /// In en, this message translates to:
  /// **'Shaded band: your usual range, the median ± one robust spread (MAD) over this period, ignoring outlier days.'**
  String get wtBandNote;

  /// No description provided for @wtNoData.
  ///
  /// In en, this message translates to:
  /// **'No data in this range.'**
  String get wtNoData;

  /// No description provided for @wtLongerTrends.
  ///
  /// In en, this message translates to:
  /// **'Longer trends'**
  String get wtLongerTrends;

  /// No description provided for @wtShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get wtShow;

  /// No description provided for @exTitle.
  ///
  /// In en, this message translates to:
  /// **'Effort profile'**
  String get exTitle;

  /// No description provided for @exVi.
  ///
  /// In en, this message translates to:
  /// **'Variability index'**
  String get exVi;

  /// No description provided for @exViSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get exViSteady;

  /// No description provided for @exViModerate.
  ///
  /// In en, this message translates to:
  /// **'Some surges'**
  String get exViModerate;

  /// No description provided for @exViVariable.
  ///
  /// In en, this message translates to:
  /// **'Very variable'**
  String get exViVariable;

  /// No description provided for @exViHint.
  ///
  /// In en, this message translates to:
  /// **'Normalized over average: 1.00 is perfectly even, above about 1.05 the effort surged or stopped and started.'**
  String get exViHint;

  /// No description provided for @exHistPower.
  ///
  /// In en, this message translates to:
  /// **'Time at power'**
  String get exHistPower;

  /// No description provided for @exHistPace.
  ///
  /// In en, this message translates to:
  /// **'Time at pace'**
  String get exHistPace;

  /// No description provided for @exHistTap.
  ///
  /// In en, this message translates to:
  /// **'Tap a bar for the details.'**
  String get exHistTap;

  /// No description provided for @exHistBand.
  ///
  /// In en, this message translates to:
  /// **'{band}: {minutes} min ({percent}%)'**
  String exHistBand(String band, String minutes, int percent);

  /// No description provided for @exHistZero.
  ///
  /// In en, this message translates to:
  /// **'Not pedalling or stopped: {minutes} min'**
  String exHistZero(String minutes);

  /// No description provided for @exIntervalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Intervals'**
  String get exIntervalsTitle;

  /// No description provided for @exColInterval.
  ///
  /// In en, this message translates to:
  /// **'#'**
  String get exColInterval;

  /// No description provided for @exColTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get exColTime;

  /// No description provided for @exColOutput.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get exColOutput;

  /// No description provided for @exColHr.
  ///
  /// In en, this message translates to:
  /// **'HR'**
  String get exColHr;

  /// No description provided for @exColDrift.
  ///
  /// In en, this message translates to:
  /// **'Drift'**
  String get exColDrift;

  /// No description provided for @exColFade.
  ///
  /// In en, this message translates to:
  /// **'vs 1st'**
  String get exColFade;

  /// No description provided for @exRecovery.
  ///
  /// In en, this message translates to:
  /// **'rec'**
  String get exRecovery;

  /// No description provided for @exIntervalsHint.
  ///
  /// In en, this message translates to:
  /// **'Drift: how much less output per heartbeat the second half of the interval gave than the first (heart-rate decoupling). vs 1st: output against the first work interval. Intervals under 2 minutes show no drift.'**
  String get exIntervalsHint;

  /// No description provided for @hmTitle.
  ///
  /// In en, this message translates to:
  /// **'Load heatmap'**
  String get hmTitle;

  /// No description provided for @hmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A year of training load, day by day'**
  String get hmSubtitle;

  /// No description provided for @hmPeriod12m.
  ///
  /// In en, this message translates to:
  /// **'Last 12 months'**
  String get hmPeriod12m;

  /// No description provided for @hmPeriodYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get hmPeriodYear;

  /// No description provided for @hmPeriodLastYear.
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get hmPeriodLastYear;

  /// No description provided for @hmLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get hmLess;

  /// No description provided for @hmMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get hmMore;

  /// No description provided for @hmTap.
  ///
  /// In en, this message translates to:
  /// **'Tap a day to see its load.'**
  String get hmTap;

  /// No description provided for @hmDay.
  ///
  /// In en, this message translates to:
  /// **'{date}: {tss} TSS · {sessions} sessions'**
  String hmDay(String date, int tss, int sessions);

  /// No description provided for @hmRest.
  ///
  /// In en, this message translates to:
  /// **'{date}: no training'**
  String hmRest(String date);

  /// No description provided for @hmTotal.
  ///
  /// In en, this message translates to:
  /// **'Total load'**
  String get hmTotal;

  /// No description provided for @hmActiveDays.
  ///
  /// In en, this message translates to:
  /// **'Training days'**
  String get hmActiveDays;

  /// No description provided for @hmLongestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get hmLongestStreak;

  /// No description provided for @hmBusiestWeek.
  ///
  /// In en, this message translates to:
  /// **'Busiest week'**
  String get hmBusiestWeek;

  /// No description provided for @hmDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String hmDays(int count);

  /// No description provided for @hmWeekOf.
  ///
  /// In en, this message translates to:
  /// **'{tss} TSS, week of {date}'**
  String hmWeekOf(int tss, String date);

  /// No description provided for @hmNoData.
  ///
  /// In en, this message translates to:
  /// **'No training in this period.'**
  String get hmNoData;

  /// No description provided for @beTitle.
  ///
  /// In en, this message translates to:
  /// **'Best efforts'**
  String get beTitle;

  /// No description provided for @beSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Best 5 s to 20 min power or 1 to 10 km pace over time, against your last 90 days'**
  String get beSubtitle;

  /// No description provided for @beWindowBest.
  ///
  /// In en, this message translates to:
  /// **'30-day best'**
  String get beWindowBest;

  /// No description provided for @beRollingBest.
  ///
  /// In en, this message translates to:
  /// **'Best of 90 days'**
  String get beRollingBest;

  /// No description provided for @beTableTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days against the 90 days before'**
  String get beTableTitle;

  /// No description provided for @beColEffort.
  ///
  /// In en, this message translates to:
  /// **'Effort'**
  String get beColEffort;

  /// No description provided for @beColNow.
  ///
  /// In en, this message translates to:
  /// **'Last 30 d'**
  String get beColNow;

  /// No description provided for @beColBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get beColBefore;

  /// No description provided for @beColChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get beColChange;

  /// No description provided for @beHint.
  ///
  /// In en, this message translates to:
  /// **'Each point is your best effort in a 30-day window; the second line is the best of the 90 days up to it. Change compares your last 30 days with the best of the 90 days before them: green is a better effort, red a worse one.'**
  String get beHint;

  /// No description provided for @beNoData.
  ///
  /// In en, this message translates to:
  /// **'No efforts recorded in the last year.'**
  String get beNoData;

  /// No description provided for @heroTitleCaution.
  ///
  /// In en, this message translates to:
  /// **'Train with care'**
  String get heroTitleCaution;

  /// No description provided for @heroTitleBackOff.
  ///
  /// In en, this message translates to:
  /// **'Take it easy today'**
  String get heroTitleBackOff;

  /// No description provided for @pvTitle.
  ///
  /// In en, this message translates to:
  /// **'Consent & your rights'**
  String get pvTitle;

  /// No description provided for @pvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What TriIQ stores, who sees it, and your choices'**
  String get pvSubtitle;

  /// No description provided for @pvIntro.
  ///
  /// In en, this message translates to:
  /// **'TriIQ has no account, no server and no tracking. Your data stays on this device and goes only to the services you connect yourself.'**
  String get pvIntro;

  /// No description provided for @pvDataTitle.
  ///
  /// In en, this message translates to:
  /// **'What is processed'**
  String get pvDataTitle;

  /// No description provided for @pvDataBody.
  ///
  /// In en, this message translates to:
  /// **'• Activities and routes (GPS tracks) from Intervals.icu\n• Health and wellness data: heart rate, HRV, resting heart rate, sleep, weight and how you feel. This is health data, a special category under the GDPR.\n• Your profile: name, picture, thresholds, goals and plans\n• API keys for the services you connect'**
  String get pvDataBody;

  /// No description provided for @pvStoredTitle.
  ///
  /// In en, this message translates to:
  /// **'Where it is stored'**
  String get pvStoredTitle;

  /// No description provided for @pvStoredBody.
  ///
  /// In en, this message translates to:
  /// **'Only on this device: a local database and app preferences, including the AI trainer chat so it survives a restart (New chat or Delete all data removes it). API keys are kept in the operating system\'s secure storage. Android\'s cloud backup is switched off for the app. TriIQ has no server and receives none of your data.'**
  String get pvStoredBody;

  /// No description provided for @pvRecipientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Who receives data'**
  String get pvRecipientsTitle;

  /// No description provided for @pvRecipientsBody.
  ///
  /// In en, this message translates to:
  /// **'• Intervals.icu: your training data is synced with your account, using your API key.\n• Your AI provider (Claude by Anthropic, Ollama Cloud, an OpenAI-compatible service you configured, or a server on your own network): only when you have allowed it below and use the AI trainer, Train now, the weekly note or AI-written plan content. The conversation and the training and health data it needs are sent.\n• OpenStreetMap tile servers: only when a route map is shown. They see your IP address and the map area.\nNothing else: no analytics, no crash reporting, no advertising.'**
  String get pvRecipientsBody;

  /// No description provided for @pvTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfers outside the EU/EEA'**
  String get pvTransferTitle;

  /// No description provided for @pvTransferBody.
  ///
  /// In en, this message translates to:
  /// **'Some of these services may process data outside the EU/EEA (for example an AI provider in the USA). Their own privacy terms apply to what they receive. A model server on your own network (Ollama, LM Studio…) keeps the data with you; an OpenAI-compatible service on the internet does not.'**
  String get pvTransferBody;

  /// No description provided for @pvBasisTitle.
  ///
  /// In en, this message translates to:
  /// **'Legal basis'**
  String get pvBasisTitle;

  /// No description provided for @pvBasisBody.
  ///
  /// In en, this message translates to:
  /// **'Syncing with Intervals.icu happens because you connected your account. Sending health and training data to an AI provider happens only with your explicit consent (GDPR Art. 6(1)(a) and 9(2)(a)), which you can withdraw at any time below. Map tiles are fetched only to show the map you opened; you can switch that off.'**
  String get pvBasisBody;

  /// No description provided for @pvRetentionTitle.
  ///
  /// In en, this message translates to:
  /// **'How long'**
  String get pvRetentionTitle;

  /// No description provided for @pvRetentionBody.
  ///
  /// In en, this message translates to:
  /// **'Until you delete it: data stays on your device until you erase it here, restore a backup over it or uninstall the app. Data already sent to Intervals.icu or an AI provider is kept by them under their own rules.'**
  String get pvRetentionBody;

  /// No description provided for @pvRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your rights'**
  String get pvRightsTitle;

  /// No description provided for @pvRightsBody.
  ///
  /// In en, this message translates to:
  /// **'• Access and portability: Settings → Data & privacy → Backup exports everything stored here as one file.\n• Rectification: correct your data in Intervals.icu; the next sync updates this device.\n• Erasure: use \"Delete all data\" below. To remove your data at Intervals.icu or an AI provider, use their account tools.\n• Withdraw consent or object: switch the AI off below, or disconnect Intervals.icu in Profile.\n• Complaint: you can complain to your data protection authority.'**
  String get pvRightsBody;

  /// No description provided for @pvControlsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your choices'**
  String get pvControlsTitle;

  /// No description provided for @pvAiConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Send my data to the AI provider'**
  String get pvAiConsentTitle;

  /// No description provided for @pvAiConsentHelp.
  ///
  /// In en, this message translates to:
  /// **'Allows training and health data to be sent to your AI provider when you use the AI trainer. Off: the AI features stay unavailable.'**
  String get pvAiConsentHelp;

  /// No description provided for @pvAiConsentSince.
  ///
  /// In en, this message translates to:
  /// **'Allowed on {date}'**
  String pvAiConsentSince(String date);

  /// No description provided for @pvMapTilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Load map tiles from OpenStreetMap'**
  String get pvMapTilesTitle;

  /// No description provided for @pvMapTilesHelp.
  ///
  /// In en, this message translates to:
  /// **'Route maps need tiles from OpenStreetMap, which sees your IP address and the area shown. Off: routes are drawn without a map.'**
  String get pvMapTilesHelp;

  /// No description provided for @pvEraseTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data on this device'**
  String get pvEraseTitle;

  /// No description provided for @pvEraseHelp.
  ///
  /// In en, this message translates to:
  /// **'Removes activities, wellness, plans, settings, saved keys and the offline queue from this device and disconnects Intervals.icu. It does not delete anything at Intervals.icu or your AI provider.'**
  String get pvEraseHelp;

  /// No description provided for @pvEraseButton.
  ///
  /// In en, this message translates to:
  /// **'Delete all data…'**
  String get pvEraseButton;

  /// No description provided for @pvEraseConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data?'**
  String get pvEraseConfirmTitle;

  /// No description provided for @pvEraseConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Everything TriIQ stores on this device will be removed and the app disconnected. Export a backup first if you want to keep it. This cannot be undone.'**
  String get pvEraseConfirmBody;

  /// No description provided for @pvEraseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get pvEraseConfirm;

  /// No description provided for @pvEraseDone.
  ///
  /// In en, this message translates to:
  /// **'All data on this device was deleted.'**
  String get pvEraseDone;

  /// No description provided for @pvEraseFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete everything: {error}'**
  String pvEraseFailed(String error);

  /// No description provided for @pvOpenWeb.
  ///
  /// In en, this message translates to:
  /// **'Read the full privacy notice'**
  String get pvOpenWeb;

  /// No description provided for @pvContact.
  ///
  /// In en, this message translates to:
  /// **'Questions or requests: open an issue at github.com/uid09552/triiq.'**
  String get pvContact;

  /// No description provided for @pvConsentDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow AI processing?'**
  String get pvConsentDialogTitle;

  /// No description provided for @pvConsentDialogBody.
  ///
  /// In en, this message translates to:
  /// **'To answer, the AI trainer sends your questions together with training and health data (activities, heart rate, HRV, sleep, weight, how you feel) to {provider}. {provider} may process it outside the EU/EEA. You can withdraw this at any time in Settings → Data & privacy → Consent & your rights.'**
  String pvConsentDialogBody(String provider);

  /// No description provided for @pvConsentAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get pvConsentAllow;

  /// No description provided for @pvConsentNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pvConsentNotNow;

  /// No description provided for @pvConsentCardTitle.
  ///
  /// In en, this message translates to:
  /// **'The AI trainer needs your consent'**
  String get pvConsentCardTitle;

  /// No description provided for @pvConsentCardBody.
  ///
  /// In en, this message translates to:
  /// **'Choose whether your training and health data may be sent to {provider}.'**
  String pvConsentCardBody(String provider);

  /// No description provided for @pvProviderClaude.
  ///
  /// In en, this message translates to:
  /// **'Claude (Anthropic)'**
  String get pvProviderClaude;

  /// No description provided for @pvProviderOllamaCloud.
  ///
  /// In en, this message translates to:
  /// **'Ollama Cloud'**
  String get pvProviderOllamaCloud;

  /// No description provided for @pvProviderOllamaServer.
  ///
  /// In en, this message translates to:
  /// **'your Ollama server'**
  String get pvProviderOllamaServer;

  /// No description provided for @syncStatusNow.
  ///
  /// In en, this message translates to:
  /// **'Synced just now'**
  String get syncStatusNow;

  /// No description provided for @syncStatusMinutes.
  ///
  /// In en, this message translates to:
  /// **'Synced {minutes} min ago'**
  String syncStatusMinutes(int minutes);

  /// No description provided for @syncStatusHours.
  ///
  /// In en, this message translates to:
  /// **'Synced {hours} h ago'**
  String syncStatusHours(int hours);

  /// No description provided for @syncStatusDays.
  ///
  /// In en, this message translates to:
  /// **'Synced {days} d ago'**
  String syncStatusDays(int days);

  /// No description provided for @syncStatusNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncStatusNever;

  /// No description provided for @syncStatusNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get syncStatusNotConnected;

  /// No description provided for @syncStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting to send'**
  String syncStatusWaiting(int count);

  /// No description provided for @syncStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} failed to send'**
  String syncStatusFailed(int count);

  /// No description provided for @syncStatusTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open sync'**
  String get syncStatusTooltip;

  /// No description provided for @undoButton.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoButton;

  /// No description provided for @workoutRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored “{name}”'**
  String workoutRestored(String name);

  /// No description provided for @replaceUndone.
  ///
  /// In en, this message translates to:
  /// **'Back to “{name}”'**
  String replaceUndone(String name);

  /// No description provided for @couldNotUndo.
  ///
  /// In en, this message translates to:
  /// **'Could not undo: {error}'**
  String couldNotUndo(String error);

  /// No description provided for @workoutReplacedUndoable.
  ///
  /// In en, this message translates to:
  /// **'{name} replaces the session'**
  String workoutReplacedUndoable(String name);

  /// No description provided for @workoutDeletedUndoable.
  ///
  /// In en, this message translates to:
  /// **'“{name}” deleted'**
  String workoutDeletedUndoable(String name);

  /// No description provided for @moreGroupPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get moreGroupPlan;

  /// No description provided for @moreGroupTrainer.
  ///
  /// In en, this message translates to:
  /// **'Trainer'**
  String get moreGroupTrainer;

  /// No description provided for @moreGroupData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get moreGroupData;

  /// No description provided for @exNoIntervals.
  ///
  /// In en, this message translates to:
  /// **'No intervals in this session.'**
  String get exNoIntervals;

  /// No description provided for @actTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get actTabOverview;

  /// No description provided for @actTabCharts.
  ///
  /// In en, this message translates to:
  /// **'Charts'**
  String get actTabCharts;

  /// No description provided for @actTabIntervals.
  ///
  /// In en, this message translates to:
  /// **'Intervals'**
  String get actTabIntervals;

  /// No description provided for @actTabMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get actTabMap;

  /// No description provided for @actMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get actMoreActions;

  /// No description provided for @actSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get actSearchHint;

  /// No description provided for @actSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get actSearch;

  /// No description provided for @actFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter and sort'**
  String get actFilterTitle;

  /// No description provided for @actFilterSport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get actFilterSport;

  /// No description provided for @actAllSports.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get actAllSports;

  /// No description provided for @actFilterDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get actFilterDate;

  /// No description provided for @actThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get actThisWeek;

  /// No description provided for @actThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get actThisMonth;

  /// No description provided for @actLast3Months.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get actLast3Months;

  /// No description provided for @actCustomRange.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get actCustomRange;

  /// No description provided for @actFilterDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance (km)'**
  String get actFilterDistance;

  /// No description provided for @actFilterDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration (min)'**
  String get actFilterDuration;

  /// No description provided for @actHasPower.
  ///
  /// In en, this message translates to:
  /// **'Has power'**
  String get actHasPower;

  /// No description provided for @actHasGps.
  ///
  /// In en, this message translates to:
  /// **'Has GPS'**
  String get actHasGps;

  /// No description provided for @actSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get actSortBy;

  /// No description provided for @actSortDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get actSortDate;

  /// No description provided for @actSortDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get actSortDistance;

  /// No description provided for @actSortDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get actSortDuration;

  /// No description provided for @actSortLoad.
  ///
  /// In en, this message translates to:
  /// **'Load (TSS)'**
  String get actSortLoad;

  /// No description provided for @actResultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity} other{{count} activities}}'**
  String actResultCount(int count);

  /// No description provided for @actClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get actClearFilters;

  /// No description provided for @actNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No activity matches these filters.'**
  String get actNoMatch;

  /// No description provided for @actAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get actAny;

  /// No description provided for @setGroupTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get setGroupTraining;

  /// No description provided for @setGroupTrainingSub.
  ///
  /// In en, this message translates to:
  /// **'Weekly targets, year goals, how you feel'**
  String get setGroupTrainingSub;

  /// No description provided for @setGroupAi.
  ///
  /// In en, this message translates to:
  /// **'AI trainer'**
  String get setGroupAi;

  /// No description provided for @setGroupAiSub.
  ///
  /// In en, this message translates to:
  /// **'Provider, model, AI consent'**
  String get setGroupAiSub;

  /// No description provided for @setGroupData.
  ///
  /// In en, this message translates to:
  /// **'Data & privacy'**
  String get setGroupData;

  /// No description provided for @setGroupDataSub.
  ///
  /// In en, this message translates to:
  /// **'Sync, calendar, backup, privacy'**
  String get setGroupDataSub;

  /// No description provided for @setGroupApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get setGroupApp;

  /// No description provided for @setGroupAppSub.
  ///
  /// In en, this message translates to:
  /// **'Appearance, language, notifications'**
  String get setGroupAppSub;

  /// No description provided for @setSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get setSearchHint;

  /// No description provided for @setNoResults.
  ///
  /// In en, this message translates to:
  /// **'No setting matches “{query}”.'**
  String setNoResults(String query);

  /// No description provided for @obSkipSetup.
  ///
  /// In en, this message translates to:
  /// **'Skip setup'**
  String get obSkipSetup;

  /// No description provided for @obSkipStep.
  ///
  /// In en, this message translates to:
  /// **'Skip this step'**
  String get obSkipStep;

  /// No description provided for @obNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get obNext;

  /// No description provided for @obBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get obBack;

  /// No description provided for @obWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to TriIQ'**
  String get obWelcomeTitle;

  /// No description provided for @obWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Your training companion for swim, bike and run: readiness each morning, load and fitness at a glance, plans that adapt, and an AI trainer that knows your data.'**
  String get obWelcomeBody;

  /// No description provided for @obWelcomePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this device. TriIQ reads it from Intervals.icu and only sends it to an AI provider if you agree.'**
  String get obWelcomePrivacy;

  /// No description provided for @obGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get obGetStarted;

  /// No description provided for @obConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect Intervals.icu'**
  String get obConnectTitle;

  /// No description provided for @obConnectBody.
  ///
  /// In en, this message translates to:
  /// **'TriIQ reads your activities, wellness and calendar from Intervals.icu. Log in with Intervals.icu, or paste your API key.'**
  String get obConnectBody;

  /// No description provided for @obWhereKey.
  ///
  /// In en, this message translates to:
  /// **'Where do I find it?'**
  String get obWhereKey;

  /// No description provided for @obConnect.
  ///
  /// In en, this message translates to:
  /// **'Test and connect'**
  String get obConnect;

  /// No description provided for @obConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected as {name}'**
  String obConnected(String name);

  /// No description provided for @obSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing this month…'**
  String get obSyncing;

  /// No description provided for @obSynced.
  ///
  /// In en, this message translates to:
  /// **'This month is synced: {count} activities.'**
  String obSynced(int count);

  /// No description provided for @obSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Connected, but the first sync failed. It will retry in the background.'**
  String get obSyncFailed;

  /// No description provided for @obTrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your training'**
  String get obTrainingTitle;

  /// No description provided for @obTrainingBody.
  ///
  /// In en, this message translates to:
  /// **'Which sports do you do, and how many hours a week? Today shows your progress as rings.'**
  String get obTrainingBody;

  /// No description provided for @obHoursPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{sport}: hours per week'**
  String obHoursPerWeek(String sport);

  /// No description provided for @obSwim.
  ///
  /// In en, this message translates to:
  /// **'Swim'**
  String get obSwim;

  /// No description provided for @obRide.
  ///
  /// In en, this message translates to:
  /// **'Ride'**
  String get obRide;

  /// No description provided for @obRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get obRun;

  /// No description provided for @obAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI trainer (optional)'**
  String get obAiTitle;

  /// No description provided for @obAiBody.
  ///
  /// In en, this message translates to:
  /// **'Chat with a trainer that knows your data, and let it write plans. Pick a provider, or skip: you can set it up later in Settings.'**
  String get obAiBody;

  /// No description provided for @obAiNone.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get obAiNone;

  /// No description provided for @obOllamaServer.
  ///
  /// In en, this message translates to:
  /// **'Ollama server'**
  String get obOllamaServer;

  /// No description provided for @obAiSave.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get obAiSave;

  /// No description provided for @obDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re set'**
  String get obDoneTitle;

  /// No description provided for @obDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Today shows your readiness, today\'s training and your load. Everything you chose can be changed in Settings.'**
  String get obDoneBody;

  /// No description provided for @obOpenToday.
  ///
  /// In en, this message translates to:
  /// **'Open Today'**
  String get obOpenToday;

  /// No description provided for @obStep.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String obStep(int n, int total);

  /// No description provided for @smOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get smOfflineTitle;

  /// No description provided for @smOfflineReason.
  ///
  /// In en, this message translates to:
  /// **'Showing what\'s saved on this device. Try again once you\'re online.'**
  String get smOfflineReason;

  /// No description provided for @smRefusedTitle.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu refused the request'**
  String get smRefusedTitle;

  /// No description provided for @smRefusedReason.
  ///
  /// In en, this message translates to:
  /// **'Check your API key in Profile.'**
  String get smRefusedReason;

  /// No description provided for @smNotConnectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get smNotConnectedTitle;

  /// No description provided for @smNotConnectedReason.
  ///
  /// In en, this message translates to:
  /// **'Connect Intervals.icu in Profile to load this.'**
  String get smNotConnectedReason;

  /// No description provided for @smServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu is having trouble'**
  String get smServerTitle;

  /// No description provided for @smServerReason.
  ///
  /// In en, this message translates to:
  /// **'Try again in a few minutes.'**
  String get smServerReason;

  /// No description provided for @smRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Too many requests'**
  String get smRateTitle;

  /// No description provided for @smRateReason.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu asks to slow down. Wait a minute, then try again.'**
  String get smRateReason;

  /// No description provided for @smLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the data on this device'**
  String get smLocalTitle;

  /// No description provided for @smLocalReason.
  ///
  /// In en, this message translates to:
  /// **'Try again. If it keeps failing, a sync rebuilds it.'**
  String get smLocalReason;

  /// No description provided for @smGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get smGenericTitle;

  /// No description provided for @smGenericReason.
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get smGenericReason;

  /// No description provided for @smDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get smDetails;

  /// No description provided for @smOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Open Profile'**
  String get smOpenProfile;

  /// No description provided for @smOpenSync.
  ///
  /// In en, this message translates to:
  /// **'Open Sync'**
  String get smOpenSync;

  /// No description provided for @smNeedHistory.
  ///
  /// In en, this message translates to:
  /// **'This needs synced activities from Intervals.icu. Sync more history to fill it in.'**
  String get smNeedHistory;

  /// No description provided for @wtNoDataReason.
  ///
  /// In en, this message translates to:
  /// **'Wellness comes from your watch or app through Intervals.icu (HRV, resting heart rate, sleep, weight). Sync, or pick a longer range.'**
  String get wtNoDataReason;

  /// No description provided for @sessionDiagramNoDataTitle.
  ///
  /// In en, this message translates to:
  /// **'No time series'**
  String get sessionDiagramNoDataTitle;

  /// No description provided for @a11yChartSeries.
  ///
  /// In en, this message translates to:
  /// **'{series}: latest {value}, {change} over the range'**
  String a11yChartSeries(String series, String value, String change);

  /// No description provided for @a11yChartSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected {label}: {values}'**
  String a11yChartSelected(String label, String values);

  /// No description provided for @a11yChartNoData.
  ///
  /// In en, this message translates to:
  /// **'Chart, no data'**
  String get a11yChartNoData;

  /// No description provided for @a11yBarChart.
  ///
  /// In en, this message translates to:
  /// **'Bar chart, {count} bars. Latest {label}: {value}. Highest {maxLabel}: {max}.'**
  String a11yBarChart(
    int count,
    String label,
    String value,
    String maxLabel,
    String max,
  );

  /// No description provided for @a11yReadinessScore.
  ///
  /// In en, this message translates to:
  /// **'Readiness {score} of 100'**
  String a11yReadinessScore(int score);

  /// No description provided for @a11yReadinessNoScore.
  ///
  /// In en, this message translates to:
  /// **'Readiness, no score yet'**
  String get a11yReadinessNoScore;

  /// No description provided for @a11ySignalOk.
  ///
  /// In en, this message translates to:
  /// **'fine'**
  String get a11ySignalOk;

  /// No description provided for @a11ySignalCaution.
  ///
  /// In en, this message translates to:
  /// **'caution'**
  String get a11ySignalCaution;

  /// No description provided for @a11ySignalBackOff.
  ///
  /// In en, this message translates to:
  /// **'back off'**
  String get a11ySignalBackOff;

  /// No description provided for @a11ySignalNone.
  ///
  /// In en, this message translates to:
  /// **'no rating'**
  String get a11ySignalNone;

  /// No description provided for @a11yHeatmap.
  ///
  /// In en, this message translates to:
  /// **'Load heatmap: {days} days with training, {tss} TSS in total, longest streak {streak} days.'**
  String a11yHeatmap(int days, int tss, int streak);

  /// No description provided for @a11yStreamChart.
  ///
  /// In en, this message translates to:
  /// **'Time-series chart: {series}'**
  String a11yStreamChart(String series);

  /// No description provided for @trainDetailLabel.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get trainDetailLabel;

  /// No description provided for @trainDetailShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get trainDetailShort;

  /// No description provided for @trainDetailDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get trainDetailDetailed;

  /// No description provided for @trainDetailShortHint.
  ///
  /// In en, this message translates to:
  /// **'One compact table: a row per segment.'**
  String get trainDetailShortHint;

  /// No description provided for @trainDetailDetailedHint.
  ///
  /// In en, this message translates to:
  /// **'Named exercises and drills, with sets, reps, rest, targets and a coaching cue for each block.'**
  String get trainDetailDetailedHint;

  /// No description provided for @loginWithIntervals.
  ///
  /// In en, this message translates to:
  /// **'Log in with Intervals.icu'**
  String get loginWithIntervals;

  /// No description provided for @loginHelp.
  ///
  /// In en, this message translates to:
  /// **'Opens Intervals.icu in your browser. TriIQ never sees your password.'**
  String get loginHelp;

  /// No description provided for @loginWaiting.
  ///
  /// In en, this message translates to:
  /// **'Finish logging in in your browser…'**
  String get loginWaiting;

  /// No description provided for @loginOrApiKey.
  ///
  /// In en, this message translates to:
  /// **'or use an API key'**
  String get loginOrApiKey;

  /// No description provided for @loginCancelled.
  ///
  /// In en, this message translates to:
  /// **'Login cancelled.'**
  String get loginCancelled;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not log in: {error}'**
  String loginFailed(String error);

  /// No description provided for @connectedViaOAuth.
  ///
  /// In en, this message translates to:
  /// **'Signed in with Intervals.icu'**
  String get connectedViaOAuth;

  /// No description provided for @connectedViaApiKey.
  ///
  /// In en, this message translates to:
  /// **'Connected with an API key'**
  String get connectedViaApiKey;

  /// No description provided for @readinessSignalLoad.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get readinessSignalLoad;

  /// No description provided for @readinessSignalDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get readinessSignalDevice;

  /// No description provided for @readinessOptionLoad.
  ///
  /// In en, this message translates to:
  /// **'Load: today\'s training so far, and the acute:chronic ratio (ATL ÷ CTL)'**
  String get readinessOptionLoad;

  /// No description provided for @readinessOptionDevice.
  ///
  /// In en, this message translates to:
  /// **'The readiness figure your watch or app writes to Intervals.icu (0–100)'**
  String get readinessOptionDevice;

  /// No description provided for @readinessRangeLoad.
  ///
  /// In en, this message translates to:
  /// **'Normal below {value} ATL ÷ CTL'**
  String readinessRangeLoad(String value);

  /// No description provided for @readinessLoadToday.
  ///
  /// In en, this message translates to:
  /// **'{tss} TSS today'**
  String readinessLoadToday(String tss);

  /// No description provided for @readinessRangeDevice.
  ///
  /// In en, this message translates to:
  /// **'Normal from {value}'**
  String readinessRangeDevice(String value);

  /// No description provided for @insPeekAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Fitness, fatigue and form over time, with load-safety checks.'**
  String get insPeekAnalytics;

  /// No description provided for @insPeekExplorer.
  ///
  /// In en, this message translates to:
  /// **'Any metric over any period, week by week or day by day.'**
  String get insPeekExplorer;

  /// No description provided for @insPeekHeatmap.
  ///
  /// In en, this message translates to:
  /// **'Your training load, day by day, in one grid.'**
  String get insPeekHeatmap;

  /// No description provided for @insPeekCurves.
  ///
  /// In en, this message translates to:
  /// **'Your best power, pace and heart rate for every duration.'**
  String get insPeekCurves;

  /// No description provided for @insPeekBestEfforts.
  ///
  /// In en, this message translates to:
  /// **'Your best efforts lately, against the season.'**
  String get insPeekBestEfforts;

  /// No description provided for @insPeekDurability.
  ///
  /// In en, this message translates to:
  /// **'How much power you keep once you are already fatigued.'**
  String get insPeekDurability;

  /// No description provided for @insPeekWellness.
  ///
  /// In en, this message translates to:
  /// **'Trends in HRV, resting heart rate, sleep and weight.'**
  String get insPeekWellness;

  /// No description provided for @insPeekCompare.
  ///
  /// In en, this message translates to:
  /// **'Two activities, or two training blocks, side by side.'**
  String get insPeekCompare;

  /// No description provided for @insPeekWeeklyReview.
  ///
  /// In en, this message translates to:
  /// **'How last week went, against the week before.'**
  String get insPeekWeeklyReview;

  /// No description provided for @insPeekActivities.
  ///
  /// In en, this message translates to:
  /// **'Every synced session: search, filter, sort.'**
  String get insPeekActivities;

  /// No description provided for @insPeekNoData.
  ///
  /// In en, this message translates to:
  /// **'No data yet. Sync to fill this in.'**
  String get insPeekNoData;

  /// No description provided for @insPeekOpenToLoad.
  ///
  /// In en, this message translates to:
  /// **'Open it once to load your curves.'**
  String get insPeekOpenToLoad;

  /// No description provided for @insPeekTapHint.
  ///
  /// In en, this message translates to:
  /// **'Release to close · tap to open'**
  String get insPeekTapHint;

  /// No description provided for @insPeekThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get insPeekThisWeek;

  /// No description provided for @insPeekAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get insPeekAverage;

  /// No description provided for @insPeekActiveDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get insPeekActiveDays;

  /// No description provided for @insPeekStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get insPeekStreak;

  /// No description provided for @insPeekTss.
  ///
  /// In en, this message translates to:
  /// **'TSS'**
  String get insPeekTss;

  /// No description provided for @insPeekSeason.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get insPeekSeason;

  /// No description provided for @insPeekSixWeeks.
  ///
  /// In en, this message translates to:
  /// **'Last 6 weeks'**
  String get insPeekSixWeeks;

  /// No description provided for @insPeekRides.
  ///
  /// In en, this message translates to:
  /// **'Rides over 1,000 kJ (12 weeks)'**
  String get insPeekRides;

  /// No description provided for @insPeekHrv.
  ///
  /// In en, this message translates to:
  /// **'HRV'**
  String get insPeekHrv;

  /// No description provided for @insPeekRestingHr.
  ///
  /// In en, this message translates to:
  /// **'Resting HR'**
  String get insPeekRestingHr;

  /// No description provided for @insPeekSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get insPeekSleep;

  /// No description provided for @insPeekBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get insPeekBefore;

  /// No description provided for @insPeekLast4.
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks'**
  String get insPeekLast4;

  /// No description provided for @insPeekLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get insPeekLastWeek;

  /// No description provided for @insPeekHours.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get insPeekHours;

  /// No description provided for @insPeekSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get insPeekSessions;

  /// No description provided for @insPeekWeekBefore.
  ///
  /// In en, this message translates to:
  /// **'Week before'**
  String get insPeekWeekBefore;

  /// No description provided for @readinessPeekFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness (CTL): the training load you have built up over the last weeks. The arrow compares it with a week ago.'**
  String get readinessPeekFitness;

  /// No description provided for @readinessPeekToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get readinessPeekToday;

  /// No description provided for @readinessPeekWeekChange.
  ///
  /// In en, this message translates to:
  /// **'vs a week ago'**
  String get readinessPeekWeekChange;

  /// No description provided for @chartOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview: drag to choose the range shown'**
  String get chartOverview;

  /// No description provided for @a11yChartRange.
  ///
  /// In en, this message translates to:
  /// **'Showing {from} to {to}'**
  String a11yChartRange(String from, String to);

  /// No description provided for @chartSeriesShown.
  ///
  /// In en, this message translates to:
  /// **'{series}: shown. Tap to hide.'**
  String chartSeriesShown(String series);

  /// No description provided for @chartSeriesHidden.
  ///
  /// In en, this message translates to:
  /// **'{series}: hidden. Tap to show.'**
  String chartSeriesHidden(String series);

  /// No description provided for @hmStyle.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get hmStyle;

  /// No description provided for @hmStyleGrid.
  ///
  /// In en, this message translates to:
  /// **'Year grid'**
  String get hmStyleGrid;

  /// No description provided for @hmStyleMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get hmStyleMonths;

  /// No description provided for @hmStyleMatrix.
  ///
  /// In en, this message translates to:
  /// **'Week table'**
  String get hmStyleMatrix;

  /// No description provided for @hmScale.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get hmScale;

  /// No description provided for @hmScaleTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get hmScaleTheme;

  /// No description provided for @hmScaleViridis.
  ///
  /// In en, this message translates to:
  /// **'Viridis'**
  String get hmScaleViridis;

  /// No description provided for @hmWeekCol.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get hmWeekCol;

  /// No description provided for @a11yHeatmapMatrix.
  ///
  /// In en, this message translates to:
  /// **'Busiest weekday: {day}, {tss} TSS in total.'**
  String a11yHeatmapMatrix(String day, int tss);

  /// No description provided for @weeklyReviewNotification.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get weeklyReviewNotification;

  /// No description provided for @weeklyReviewNotificationHelp.
  ///
  /// In en, this message translates to:
  /// **'Once a week: your load and sessions against the plan, fitness, readiness and what next week holds. Prepared from your last sync.'**
  String get weeklyReviewNotificationHelp;

  /// No description provided for @weeklyReviewOnStartHelp.
  ///
  /// In en, this message translates to:
  /// **'On this platform it appears the next time you open TriIQ after the chosen time.'**
  String get weeklyReviewOnStartHelp;

  /// No description provided for @weeklyReviewDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get weeklyReviewDayLabel;

  /// No description provided for @weeklyReviewTrainerComment.
  ///
  /// In en, this message translates to:
  /// **'Include trainer comment'**
  String get weeklyReviewTrainerComment;

  /// No description provided for @weeklyReviewTrainerCommentHelp.
  ///
  /// In en, this message translates to:
  /// **'Adds one sentence from your AI provider, based only on the figures. Left out if the provider doesn\'t answer in time.'**
  String get weeklyReviewTrainerCommentHelp;

  /// No description provided for @weeklyReviewNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Your week · {range}'**
  String weeklyReviewNotificationTitle(String range);

  /// No description provided for @weeklyReviewLoad.
  ///
  /// In en, this message translates to:
  /// **'Load {load} TSS'**
  String weeklyReviewLoad(int load);

  /// No description provided for @weeklyReviewLoadOfTarget.
  ///
  /// In en, this message translates to:
  /// **'Load {load} of {target} TSS ({percent}%)'**
  String weeklyReviewLoadOfTarget(int load, int target, int percent);

  /// No description provided for @weeklyReviewSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions {done}/{planned} done'**
  String weeklyReviewSessions(int done, int planned);

  /// No description provided for @weeklyReviewMissed.
  ///
  /// In en, this message translates to:
  /// **'{count} missed'**
  String weeklyReviewMissed(int count);

  /// No description provided for @weeklyReviewKeyHit.
  ///
  /// In en, this message translates to:
  /// **'key session done: {name}'**
  String weeklyReviewKeyHit(String name);

  /// No description provided for @weeklyReviewKeyMissed.
  ///
  /// In en, this message translates to:
  /// **'key session missed: {name}'**
  String weeklyReviewKeyMissed(String name);

  /// No description provided for @weeklyReviewCtl.
  ///
  /// In en, this message translates to:
  /// **'CTL {change} → {ctl}'**
  String weeklyReviewCtl(String change, String ctl);

  /// No description provided for @weeklyReviewForm.
  ///
  /// In en, this message translates to:
  /// **'Form {form}'**
  String weeklyReviewForm(String form);

  /// No description provided for @weeklyReviewRampHigh.
  ///
  /// In en, this message translates to:
  /// **'ramp above usual'**
  String get weeklyReviewRampHigh;

  /// No description provided for @weeklyReviewReadiness.
  ///
  /// In en, this message translates to:
  /// **'Readiness: {ready} ready, {caution} caution, {backOff} back off'**
  String weeklyReviewReadiness(int ready, int caution, int backOff);

  /// No description provided for @weeklyReviewHrv.
  ///
  /// In en, this message translates to:
  /// **'HRV {trend}'**
  String weeklyReviewHrv(String trend);

  /// No description provided for @weeklyReviewRestingHr.
  ///
  /// In en, this message translates to:
  /// **'Resting HR {trend}'**
  String weeklyReviewRestingHr(String trend);

  /// No description provided for @weeklyReviewNext.
  ///
  /// In en, this message translates to:
  /// **'Next week: {details}'**
  String weeklyReviewNext(String details);

  /// No description provided for @weeklyReviewRace.
  ///
  /// In en, this message translates to:
  /// **'Race {name} ({day})'**
  String weeklyReviewRace(String name, String day);

  /// No description provided for @calendarYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get calendarYear;

  /// No description provided for @calendarDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get calendarDay;

  /// No description provided for @calBreadcrumbWeek.
  ///
  /// In en, this message translates to:
  /// **'Week {week}'**
  String calBreadcrumbWeek(int week);

  /// No description provided for @calGoTo.
  ///
  /// In en, this message translates to:
  /// **'Go to {label}'**
  String calGoTo(String label);

  /// No description provided for @calPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get calPrevious;

  /// No description provided for @calNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get calNext;

  /// No description provided for @calFilterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get calFilterTooltip;

  /// No description provided for @calSportOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get calSportOther;

  /// No description provided for @calDensityCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get calDensityCompact;

  /// No description provided for @calSummary.
  ///
  /// In en, this message translates to:
  /// **'{done} / {planned} TSS · {hours} h · {doneCount}/{plannedCount} sessions'**
  String calSummary(
    int done,
    int planned,
    String hours,
    int doneCount,
    int plannedCount,
  );

  /// No description provided for @calSummaryCtl.
  ///
  /// In en, this message translates to:
  /// **'CTL {delta}'**
  String calSummaryCtl(String delta);

  /// No description provided for @calMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to…'**
  String get calMoveTo;

  /// No description provided for @calMoved.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to {day}'**
  String calMoved(String name, String day);

  /// No description provided for @calMovedWarning.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to {day} — note: {warning}'**
  String calMovedWarning(String name, String day, String warning);

  /// No description provided for @calWarnHardBackToBack.
  ///
  /// In en, this message translates to:
  /// **'two hard days in a row'**
  String get calWarnHardBackToBack;

  /// No description provided for @calWarnHardAfterStrength.
  ///
  /// In en, this message translates to:
  /// **'a hard session the day after strength'**
  String get calWarnHardAfterStrength;

  /// No description provided for @calWarnStrengthBeforeHard.
  ///
  /// In en, this message translates to:
  /// **'strength the day before a hard session'**
  String get calWarnStrengthBeforeHard;

  /// No description provided for @calMoveNotWorkout.
  ///
  /// In en, this message translates to:
  /// **'Only planned workouts can be moved; races and other entries stay put.'**
  String get calMoveNotWorkout;

  /// No description provided for @calMoveNotSynced.
  ///
  /// In en, this message translates to:
  /// **'This session is still waiting to reach Intervals.icu and can\'t be moved yet.'**
  String get calMoveNotSynced;

  /// No description provided for @calMoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not move: {error}'**
  String calMoveFailed(String error);

  /// No description provided for @calDayMarkSick.
  ///
  /// In en, this message translates to:
  /// **'Mark as sick'**
  String get calDayMarkSick;

  /// No description provided for @calDayMarkHoliday.
  ///
  /// In en, this message translates to:
  /// **'Mark as holiday'**
  String get calDayMarkHoliday;

  /// No description provided for @calDayAskTrainer.
  ///
  /// In en, this message translates to:
  /// **'Ask the trainer about this day'**
  String get calDayAskTrainer;

  /// No description provided for @calDayAskDraft.
  ///
  /// In en, this message translates to:
  /// **'What do you think about my training on {day}?'**
  String calDayAskDraft(String day);

  /// No description provided for @calWeekOpen.
  ///
  /// In en, this message translates to:
  /// **'Open week'**
  String get calWeekOpen;

  /// No description provided for @calWeekAskTrainer.
  ///
  /// In en, this message translates to:
  /// **'Ask the trainer about this week'**
  String get calWeekAskTrainer;

  /// No description provided for @calWeekAskDraft.
  ///
  /// In en, this message translates to:
  /// **'How does my week {range} look?'**
  String calWeekAskDraft(String range);

  /// No description provided for @calWeekActions.
  ///
  /// In en, this message translates to:
  /// **'Week actions'**
  String get calWeekActions;

  /// No description provided for @calDayActions.
  ///
  /// In en, this message translates to:
  /// **'Day actions'**
  String get calDayActions;

  /// No description provided for @calOpenDay.
  ///
  /// In en, this message translates to:
  /// **'Open day'**
  String get calOpenDay;

  /// No description provided for @calReadiness.
  ///
  /// In en, this message translates to:
  /// **'Readiness: {level}'**
  String calReadiness(String level);

  /// No description provided for @calSemNothing.
  ///
  /// In en, this message translates to:
  /// **'nothing planned or done'**
  String get calSemNothing;

  /// No description provided for @calSemPlanned.
  ///
  /// In en, this message translates to:
  /// **'{count} planned'**
  String calSemPlanned(int count);

  /// No description provided for @calSemDone.
  ///
  /// In en, this message translates to:
  /// **'{count} done'**
  String calSemDone(int count);

  /// No description provided for @calSemKey.
  ///
  /// In en, this message translates to:
  /// **'key session'**
  String get calSemKey;

  /// No description provided for @calSemStrength.
  ///
  /// In en, this message translates to:
  /// **'strength session'**
  String get calSemStrength;

  /// No description provided for @calSemRaces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 race} other{{count} races}}'**
  String calSemRaces(int count);

  /// No description provided for @calRaceInDays.
  ///
  /// In en, this message translates to:
  /// **'race in {days} d'**
  String calRaceInDays(int days);

  /// No description provided for @calMonthSemantics.
  ///
  /// In en, this message translates to:
  /// **'{month}: {tss} TSS, {sessions} sessions done'**
  String calMonthSemantics(String month, int tss, int sessions);

  /// No description provided for @calWeekPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned {tss} TSS · {hours} h'**
  String calWeekPlanned(int tss, String hours);

  /// No description provided for @calWeekDone.
  ///
  /// In en, this message translates to:
  /// **'Done {tss} TSS · {hours} h'**
  String calWeekDone(int tss, String hours);

  /// No description provided for @calWellnessHrv.
  ///
  /// In en, this message translates to:
  /// **'HRV {value} ms'**
  String calWellnessHrv(int value);

  /// No description provided for @calWellnessRhr.
  ///
  /// In en, this message translates to:
  /// **'Resting HR {value} bpm'**
  String calWellnessRhr(int value);

  /// No description provided for @calWellnessSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep {hours} h'**
  String calWellnessSleep(String hours);

  /// No description provided for @calWellnessFeel.
  ///
  /// In en, this message translates to:
  /// **'Fatigue {fatigue} · Soreness {soreness}'**
  String calWellnessFeel(String fatigue, String soreness);

  /// No description provided for @durRadarNoData.
  ///
  /// In en, this message translates to:
  /// **'no data'**
  String get durRadarNoData;

  /// No description provided for @durRadarTitle.
  ///
  /// In en, this message translates to:
  /// **'Share of fresh kept'**
  String get durRadarTitle;

  /// No description provided for @durRadarHint.
  ///
  /// In en, this message translates to:
  /// **'The outer ring is your fresh level (100 %). Tap a point or axis for the value and the session it came from; tap a legend entry to show or hide it.'**
  String get durRadarHint;

  /// No description provided for @durRadarNoFresh.
  ///
  /// In en, this message translates to:
  /// **'The radar compares against your season curve, which isn\'t available right now. The table below shows the raw values.'**
  String get durRadarNoFresh;

  /// No description provided for @durShowTable.
  ///
  /// In en, this message translates to:
  /// **'Show table'**
  String get durShowTable;

  /// No description provided for @durHideTable.
  ///
  /// In en, this message translates to:
  /// **'Hide table'**
  String get durHideTable;

  /// No description provided for @durRadarPart.
  ///
  /// In en, this message translates to:
  /// **'{point} {pct} %'**
  String durRadarPart(String point, String pct);

  /// No description provided for @durRadarSummary.
  ///
  /// In en, this message translates to:
  /// **'{level}: {parts}'**
  String durRadarSummary(String level, String parts);

  /// No description provided for @durRadarSummaryNone.
  ///
  /// In en, this message translates to:
  /// **'{level}: no data'**
  String durRadarSummaryNone(String level);

  /// No description provided for @durRadarTip.
  ///
  /// In en, this message translates to:
  /// **'{point}, {level}: {value}, {pct} % of fresh'**
  String durRadarTip(String point, String level, String value, String pct);

  /// No description provided for @durRadarTipNoData.
  ///
  /// In en, this message translates to:
  /// **'{point}, {level}: no data'**
  String durRadarTipNoData(String point, String level);

  /// No description provided for @durRadarSource.
  ///
  /// In en, this message translates to:
  /// **'Session: {name} ({date})'**
  String durRadarSource(String name, String date);

  /// No description provided for @durRadarOpen.
  ///
  /// In en, this message translates to:
  /// **'Open session'**
  String get durRadarOpen;

  /// No description provided for @todaySectionHero.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan (status, readiness, session)'**
  String get todaySectionHero;

  /// No description provided for @todaySectionWeekRibbon.
  ///
  /// In en, this message translates to:
  /// **'Week ribbon'**
  String get todaySectionWeekRibbon;

  /// No description provided for @todaySectionAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get todaySectionAttention;

  /// No description provided for @todayThisWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get todayThisWeekTitle;

  /// No description provided for @customizeTodayTimeOfDay.
  ///
  /// In en, this message translates to:
  /// **'Order by time of day'**
  String get customizeTodayTimeOfDay;

  /// No description provided for @customizeTodayTimeOfDayHint.
  ///
  /// In en, this message translates to:
  /// **'Morning: today\'s session first. Evening: today\'s result and tomorrow first.'**
  String get customizeTodayTimeOfDayHint;

  /// No description provided for @customizeTodayAllTiles.
  ///
  /// In en, this message translates to:
  /// **'Show all six load tiles'**
  String get customizeTodayAllTiles;

  /// No description provided for @attentionHideToday.
  ///
  /// In en, this message translates to:
  /// **'Hide for today'**
  String get attentionHideToday;

  /// No description provided for @attentionShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get attentionShowLess;

  /// No description provided for @attentionMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+1 more} other{+{count} more}}'**
  String attentionMore(int count);

  /// No description provided for @ribbonDone.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get ribbonDone;

  /// No description provided for @ribbonPlanned.
  ///
  /// In en, this message translates to:
  /// **'planned'**
  String get ribbonPlanned;

  /// No description provided for @ribbonMissed.
  ///
  /// In en, this message translates to:
  /// **'missed'**
  String get ribbonMissed;

  /// No description provided for @ribbonRest.
  ///
  /// In en, this message translates to:
  /// **'rest day'**
  String get ribbonRest;

  /// No description provided for @ribbonDaySemantics.
  ///
  /// In en, this message translates to:
  /// **'{day}: {status}. Open in the calendar.'**
  String ribbonDaySemantics(String day, String status);

  /// No description provided for @todayThisWeekSessions.
  ///
  /// In en, this message translates to:
  /// **'{done} / {planned} sessions'**
  String todayThisWeekSessions(int done, int planned);

  /// No description provided for @todayThisWeekLoad.
  ///
  /// In en, this message translates to:
  /// **'{load} TSS this week'**
  String todayThisWeekLoad(int load);

  /// No description provided for @raceWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Race week'**
  String get raceWeekTitle;

  /// No description provided for @raceWeekFormForecast.
  ///
  /// In en, this message translates to:
  /// **'Race-day form forecast {form}'**
  String raceWeekFormForecast(String form);

  /// No description provided for @todayWaitingForWatch.
  ///
  /// In en, this message translates to:
  /// **'Waiting for watch data'**
  String get todayWaitingForWatch;

  /// No description provided for @readinessExplainScore.
  ///
  /// In en, this message translates to:
  /// **'The score is half the average of the rated signals and half the weakest one, so a single signal that is off shows in the number. Not medical advice.'**
  String get readinessExplainScore;

  /// No description provided for @readinessExplainDetails.
  ///
  /// In en, this message translates to:
  /// **'Details and trends'**
  String get readinessExplainDetails;

  /// No description provided for @heroTomorrowRest.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: rest day'**
  String get heroTomorrowRest;

  /// No description provided for @heroTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {session}'**
  String heroTomorrow(String session);

  /// No description provided for @heroA11yToday.
  ///
  /// In en, this message translates to:
  /// **'Today: {session}'**
  String heroA11yToday(String session);

  /// No description provided for @heroMoveToTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Move to tomorrow'**
  String get heroMoveToTomorrow;

  /// No description provided for @heroActionStart.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get heroActionStart;

  /// No description provided for @heroActionSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap for easier'**
  String get heroActionSwap;

  /// No description provided for @heroActionFeel.
  ///
  /// In en, this message translates to:
  /// **'Log how it felt'**
  String get heroActionFeel;

  /// No description provided for @heroNextKeySession.
  ///
  /// In en, this message translates to:
  /// **'Rest day · next key session: {day}, {name}'**
  String heroNextKeySession(String day, String name);

  /// No description provided for @heroAskTrainer.
  ///
  /// In en, this message translates to:
  /// **'Ask the trainer about today'**
  String get heroAskTrainer;

  /// No description provided for @heroExplainReadiness.
  ///
  /// In en, this message translates to:
  /// **'Explain the readiness score'**
  String get heroExplainReadiness;

  /// No description provided for @heroResultOf.
  ///
  /// In en, this message translates to:
  /// **'{actual} of {planned}'**
  String heroResultOf(String actual, String planned);

  /// No description provided for @heroFeelNotLogged.
  ///
  /// In en, this message translates to:
  /// **'Check-in: how did it feel? Not logged yet.'**
  String get heroFeelNotLogged;

  /// No description provided for @heroFeelLogged.
  ///
  /// In en, this message translates to:
  /// **'Check-in: fatigue {fatigue}/4 · soreness {soreness}/4'**
  String heroFeelLogged(String fatigue, String soreness);

  /// No description provided for @heroAskTrainerTopic.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get heroAskTrainerTopic;

  /// No description provided for @heroAskTrainerDraft.
  ///
  /// In en, this message translates to:
  /// **'What should I do today, and am I fit for it?'**
  String get heroAskTrainerDraft;

  /// No description provided for @todayMoreMetrics.
  ///
  /// In en, this message translates to:
  /// **'More metrics'**
  String get todayMoreMetrics;

  /// No description provided for @todayFewerMetrics.
  ///
  /// In en, this message translates to:
  /// **'Fewer metrics'**
  String get todayFewerMetrics;

  /// No description provided for @appSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search the app'**
  String get appSearchHint;

  /// No description provided for @appSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the app matches “{query}”.'**
  String appSearchNoResults(String query);

  /// No description provided for @appSearchOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Opens this page'**
  String get appSearchOpenHint;

  /// No description provided for @chatToolAppSearch.
  ///
  /// In en, this message translates to:
  /// **'Looking up where that is in the app…'**
  String get chatToolAppSearch;

  /// No description provided for @chatToolOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Preparing a link…'**
  String get chatToolOpenPage;

  /// No description provided for @navCardOpen.
  ///
  /// In en, this message translates to:
  /// **'Open {title}'**
  String navCardOpen(String title);

  /// No description provided for @navCardHint.
  ///
  /// In en, this message translates to:
  /// **'Opens {path}. Nothing happens until you tap.'**
  String navCardHint(String path);

  /// No description provided for @navCardUnknown.
  ///
  /// In en, this message translates to:
  /// **'This page isn\'t available in this version of the app.'**
  String get navCardUnknown;

  /// No description provided for @searchDescToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s session, readiness, this week and your load tiles'**
  String get searchDescToday;

  /// No description provided for @searchDescCalendar.
  ///
  /// In en, this message translates to:
  /// **'Planned and completed sessions by year, month, week or day'**
  String get searchDescCalendar;

  /// No description provided for @searchDescChat.
  ///
  /// In en, this message translates to:
  /// **'Ask the AI trainer about your training'**
  String get searchDescChat;

  /// No description provided for @searchDescInsights.
  ///
  /// In en, this message translates to:
  /// **'Every analysis view, plus fitness trend and volume charts'**
  String get searchDescInsights;

  /// No description provided for @searchDescMore.
  ///
  /// In en, this message translates to:
  /// **'Plan, season, events, trainer memory, knowledge, sync, info'**
  String get searchDescMore;

  /// No description provided for @searchDescProfile.
  ///
  /// In en, this message translates to:
  /// **'Connect or disconnect your Intervals.icu account'**
  String get searchDescProfile;

  /// No description provided for @searchDescSettings.
  ///
  /// In en, this message translates to:
  /// **'Training, AI trainer, data & privacy, app settings'**
  String get searchDescSettings;

  /// No description provided for @searchDescAppearance.
  ///
  /// In en, this message translates to:
  /// **'System, light, dark or developer theme'**
  String get searchDescAppearance;

  /// No description provided for @searchDescLanguage.
  ///
  /// In en, this message translates to:
  /// **'System, English or German'**
  String get searchDescLanguage;

  /// No description provided for @searchDescNotifications.
  ///
  /// In en, this message translates to:
  /// **'Sync and trainer notifications, reminder, briefing, weekly review'**
  String get searchDescNotifications;

  /// No description provided for @searchDescSync.
  ///
  /// In en, this message translates to:
  /// **'How often the app refreshes, and background sync'**
  String get searchDescSync;

  /// No description provided for @searchDescCalendarSettings.
  ///
  /// In en, this message translates to:
  /// **'Send the plan to Intervals.icu, copy planned events from it'**
  String get searchDescCalendarSettings;

  /// No description provided for @searchDescBackup.
  ///
  /// In en, this message translates to:
  /// **'Export or restore your TriIQ data as one file'**
  String get searchDescBackup;

  /// No description provided for @searchDescFeel.
  ///
  /// In en, this message translates to:
  /// **'Ask how a recent session felt (fatigue, soreness)'**
  String get searchDescFeel;

  /// No description provided for @searchDescWeeklyTargets.
  ///
  /// In en, this message translates to:
  /// **'Weekly hours goal for swim, bike and run'**
  String get searchDescWeeklyTargets;

  /// No description provided for @searchDescYearGoals.
  ///
  /// In en, this message translates to:
  /// **'Distance or time goals for the year'**
  String get searchDescYearGoals;

  /// No description provided for @searchDescAi.
  ///
  /// In en, this message translates to:
  /// **'Claude, Ollama or OpenAI-compatible, model, API key and AI consent'**
  String get searchDescAi;

  /// No description provided for @searchDescDailyReminder.
  ///
  /// In en, this message translates to:
  /// **'A daily notification at the time you choose'**
  String get searchDescDailyReminder;

  /// No description provided for @searchDescMorningBriefing.
  ///
  /// In en, this message translates to:
  /// **'Today\'s session, readiness and form as a morning notification'**
  String get searchDescMorningBriefing;

  /// No description provided for @searchDescWeeklyReviewNotification.
  ///
  /// In en, this message translates to:
  /// **'Your week against the plan, once a week as a notification'**
  String get searchDescWeeklyReviewNotification;

  /// No description provided for @openaiLabel.
  ///
  /// In en, this message translates to:
  /// **'OpenAI-compatible'**
  String get openaiLabel;

  /// No description provided for @openaiBaseUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Base URL'**
  String get openaiBaseUrlLabel;

  /// No description provided for @openaiModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Model name'**
  String get openaiModelLabel;

  /// No description provided for @openaiApiKeyOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'API key (optional)'**
  String get openaiApiKeyOptionalLabel;

  /// No description provided for @openaiLoadModelsButton.
  ///
  /// In en, this message translates to:
  /// **'Load models'**
  String get openaiLoadModelsButton;

  /// No description provided for @openaiKeyStoredHint.
  ///
  /// In en, this message translates to:
  /// **'A key is stored — type a new one to replace it'**
  String get openaiKeyStoredHint;

  /// No description provided for @openaiKeySavedMessage.
  ///
  /// In en, this message translates to:
  /// **'API key saved.'**
  String get openaiKeySavedMessage;

  /// No description provided for @openaiKeyRemovedMessage.
  ///
  /// In en, this message translates to:
  /// **'API key removed.'**
  String get openaiKeyRemovedMessage;

  /// No description provided for @openaiKeySecureHelp.
  ///
  /// In en, this message translates to:
  /// **'The key is stored in your operating system\'s credential vault and sent only to the base URL above.'**
  String get openaiKeySecureHelp;

  /// No description provided for @openaiKeyInsecureHelp.
  ///
  /// In en, this message translates to:
  /// **'This build cannot store the key securely, so it is kept for this session only and you will re-enter it after a reload.'**
  String get openaiKeyInsecureHelp;

  /// No description provided for @openaiCloudHelp.
  ///
  /// In en, this message translates to:
  /// **'Your questions and training data are sent to {host}, a third party. Works with OpenAI, OpenRouter, Azure-style proxies, LiteLLM and similar. The model must support tool calling.'**
  String openaiCloudHelp(String host);

  /// No description provided for @openaiLocalHelp.
  ///
  /// In en, this message translates to:
  /// **'This is a server on your own network ({host}); nothing leaves it. Works with LM Studio, vLLM, llama.cpp and similar. The model must support tool calling — without it the agent cannot read your training data.'**
  String openaiLocalHelp(String host);

  /// No description provided for @openaiUrlEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter the server\'s base URL, for example https://api.openai.com/v1.'**
  String get openaiUrlEmpty;

  /// No description provided for @openaiUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'That is not a valid URL. Use the form https://host/v1.'**
  String get openaiUrlInvalid;

  /// No description provided for @openaiUrlCredentials.
  ///
  /// In en, this message translates to:
  /// **'Don\'t put a user name or password in the URL. Use the API key field instead.'**
  String get openaiUrlCredentials;

  /// No description provided for @openaiUrlHttpPublic.
  ///
  /// In en, this message translates to:
  /// **'http:// is only allowed for a server on your own network (localhost, 192.168.x.x, 10.x.x.x, 172.16–31.x.x). Use https:// for {host}.'**
  String openaiUrlHttpPublic(String host);

  /// No description provided for @llmErrUnauthorizedTitle.
  ///
  /// In en, this message translates to:
  /// **'The AI server refused the key'**
  String get llmErrUnauthorizedTitle;

  /// No description provided for @llmErrUnauthorizedReason.
  ///
  /// In en, this message translates to:
  /// **'Check the API key in Settings → AI trainer → Models.'**
  String get llmErrUnauthorizedReason;

  /// No description provided for @llmErrNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'The AI server doesn\'t know that address or model'**
  String get llmErrNotFoundTitle;

  /// No description provided for @llmErrNotFoundReason.
  ///
  /// In en, this message translates to:
  /// **'Check the base URL (it usually ends in /v1) and the model name in Settings → AI trainer → Models.'**
  String get llmErrNotFoundReason;

  /// No description provided for @llmErrRateTitle.
  ///
  /// In en, this message translates to:
  /// **'The AI server asks to slow down'**
  String get llmErrRateTitle;

  /// No description provided for @llmErrRateReason.
  ///
  /// In en, this message translates to:
  /// **'Rate limit or quota reached. Wait a minute, or check your plan.'**
  String get llmErrRateReason;

  /// No description provided for @llmErrServerTitle.
  ///
  /// In en, this message translates to:
  /// **'The AI server is having trouble'**
  String get llmErrServerTitle;

  /// No description provided for @llmErrServerReason.
  ///
  /// In en, this message translates to:
  /// **'Try again in a few minutes.'**
  String get llmErrServerReason;

  /// No description provided for @llmErrToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'This model can\'t use tools'**
  String get llmErrToolsTitle;

  /// No description provided for @llmErrToolsReason.
  ///
  /// In en, this message translates to:
  /// **'The server rejected tool calling, which the agent needs to read your training data. Pick a model or server that supports tools (function calling).'**
  String get llmErrToolsReason;

  /// No description provided for @llmErrUnreachableTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the AI server'**
  String get llmErrUnreachableTitle;

  /// No description provided for @llmErrUnreachableReason.
  ///
  /// In en, this message translates to:
  /// **'Check the base URL and that the server is running and reachable from this device.'**
  String get llmErrUnreachableReason;

  /// No description provided for @llmErrInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Unexpected answer from the AI server'**
  String get llmErrInvalidTitle;

  /// No description provided for @llmErrInvalidReason.
  ///
  /// In en, this message translates to:
  /// **'The server answered, but not like an OpenAI-compatible API. Check the base URL.'**
  String get llmErrInvalidReason;

  /// No description provided for @pvProviderOpenAiCloud.
  ///
  /// In en, this message translates to:
  /// **'{host} (an OpenAI-compatible service)'**
  String pvProviderOpenAiCloud(String host);

  /// No description provided for @pvProviderOpenAiLocal.
  ///
  /// In en, this message translates to:
  /// **'your local model server ({host})'**
  String pvProviderOpenAiLocal(String host);

  /// No description provided for @pvConsentDialogBodyLocal.
  ///
  /// In en, this message translates to:
  /// **'To answer, the AI trainer sends your questions together with training and health data (activities, heart rate, HRV, sleep, weight, how you feel) to {provider}. That server is on your own network, so the data stays with you. You can withdraw this at any time in Settings → Data & privacy → Consent & your rights.'**
  String pvConsentDialogBodyLocal(String provider);

  /// No description provided for @llmErrAllFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'No model answered'**
  String get llmErrAllFailedTitle;

  /// No description provided for @llmErrEntryLine.
  ///
  /// In en, this message translates to:
  /// **'{name}: {reason}'**
  String llmErrEntryLine(String name, String reason);

  /// No description provided for @llmErrNotConfiguredTitle.
  ///
  /// In en, this message translates to:
  /// **'The model is not fully set up'**
  String get llmErrNotConfiguredTitle;

  /// No description provided for @llmErrNotConfiguredReason.
  ///
  /// In en, this message translates to:
  /// **'Add the missing key, server URL or model name in Settings → AI trainer → Models.'**
  String get llmErrNotConfiguredReason;

  /// No description provided for @llmErrNoConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your consent'**
  String get llmErrNoConsentTitle;

  /// No description provided for @llmErrNoConsentReason.
  ///
  /// In en, this message translates to:
  /// **'Allow data to go to this model\'s server first (Settings → AI trainer).'**
  String get llmErrNoConsentReason;

  /// No description provided for @llmErrCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled'**
  String get llmErrCancelledTitle;

  /// No description provided for @llmErrCancelledReason.
  ///
  /// In en, this message translates to:
  /// **'Send the message again when you\'re ready.'**
  String get llmErrCancelledReason;

  /// No description provided for @llmErrRefusedTitle.
  ///
  /// In en, this message translates to:
  /// **'The model declined to answer'**
  String get llmErrRefusedTitle;

  /// No description provided for @llmErrRefusedReason.
  ///
  /// In en, this message translates to:
  /// **'Its content policy blocked the request. Rephrase the question.'**
  String get llmErrRefusedReason;

  /// No description provided for @llmErrContextTitle.
  ///
  /// In en, this message translates to:
  /// **'The conversation is too long for the model'**
  String get llmErrContextTitle;

  /// No description provided for @llmErrContextReason.
  ///
  /// In en, this message translates to:
  /// **'Start a new chat, or ask about a shorter date range.'**
  String get llmErrContextReason;

  /// No description provided for @llmErrBadRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'The AI server rejected the request'**
  String get llmErrBadRequestTitle;

  /// No description provided for @llmErrBadRequestReason.
  ///
  /// In en, this message translates to:
  /// **'Try again, or pick another model in Settings → AI trainer.'**
  String get llmErrBadRequestReason;

  /// No description provided for @pvProviderWithHost.
  ///
  /// In en, this message translates to:
  /// **'{provider} ({host})'**
  String pvProviderWithHost(String provider, String host);

  /// No description provided for @pvProvidersList.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String pvProvidersList(String first, String last);

  /// No description provided for @chatModelSwitched.
  ///
  /// In en, this message translates to:
  /// **'Switched to {to} — {from}: {reason}'**
  String chatModelSwitched(String to, String from, String reason);

  /// No description provided for @chatAskingModel.
  ///
  /// In en, this message translates to:
  /// **'Asking {name}…'**
  String chatAskingModel(String name);

  /// No description provided for @chatAnsweredBy.
  ///
  /// In en, this message translates to:
  /// **'Answered by {name}'**
  String chatAnsweredBy(String name);

  /// No description provided for @llmAddModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Add model'**
  String get llmAddModelTitle;

  /// No description provided for @llmEditModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit model'**
  String get llmEditModelTitle;

  /// No description provided for @llmModelNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get llmModelNameLabel;

  /// No description provided for @llmModelNameHelp.
  ///
  /// In en, this message translates to:
  /// **'How it\'s shown in the list and under replies, e.g. \"Claude Sonnet\" or \"LM Studio local\".'**
  String get llmModelNameHelp;

  /// No description provided for @llmSaveModelButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get llmSaveModelButton;

  /// No description provided for @llmModelMissingModel.
  ///
  /// In en, this message translates to:
  /// **'No model name'**
  String get llmModelMissingModel;

  /// No description provided for @llmModelsIntro.
  ///
  /// In en, this message translates to:
  /// **'The trainer uses the first model that works. If it fails (unreachable, rate limited, server trouble, a key or model refused), the next one answers instead.'**
  String get llmModelsIntro;

  /// No description provided for @llmModelsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No model yet. Add one to use the AI trainer.'**
  String get llmModelsEmpty;

  /// No description provided for @llmAddModelButton.
  ///
  /// In en, this message translates to:
  /// **'Add model'**
  String get llmAddModelButton;

  /// No description provided for @llmStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get llmStatusOff;

  /// No description provided for @llmStatusNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention: {reason}'**
  String llmStatusNeedsAttention(String reason);

  /// No description provided for @llmProblemMissingKey.
  ///
  /// In en, this message translates to:
  /// **'no API key'**
  String get llmProblemMissingKey;

  /// No description provided for @llmProblemInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'server URL not usable'**
  String get llmProblemInvalidUrl;

  /// No description provided for @llmStatusAwaitingConsent.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your consent'**
  String get llmStatusAwaitingConsent;

  /// No description provided for @llmStatusCooling.
  ///
  /// In en, this message translates to:
  /// **'Paused until {time} — {reason}'**
  String llmStatusCooling(String time, String reason);

  /// No description provided for @llmStatusLastFailed.
  ///
  /// In en, this message translates to:
  /// **'Last call failed: {reason}'**
  String llmStatusLastFailed(String reason);

  /// No description provided for @llmStatusOkLastUsed.
  ///
  /// In en, this message translates to:
  /// **'OK · last answered {time}'**
  String llmStatusOkLastUsed(String time);

  /// No description provided for @llmStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get llmStatusReady;

  /// No description provided for @llmDeleteModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete model'**
  String get llmDeleteModelTitle;

  /// No description provided for @llmDeleteModelBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" and its stored API key from this device?'**
  String llmDeleteModelBody(String name);

  /// No description provided for @llmDeleteModelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get llmDeleteModelConfirm;

  /// No description provided for @llmTestOk.
  ///
  /// In en, this message translates to:
  /// **'{name}: {count, plural, =0{connected, no models listed.} =1{connected, 1 model available.} other{connected, {count} models available.}}'**
  String llmTestOk(String name, int count);

  /// No description provided for @llmTestFailed.
  ///
  /// In en, this message translates to:
  /// **'{name}: {reason}'**
  String llmTestFailed(String name, String reason);

  /// No description provided for @llmModelSemantics.
  ///
  /// In en, this message translates to:
  /// **'Model {position} of {count}: {name}'**
  String llmModelSemantics(int position, int count, String name);

  /// No description provided for @llmMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get llmMoveUp;

  /// No description provided for @llmMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get llmMoveDown;

  /// No description provided for @llmDragToReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to change the order'**
  String get llmDragToReorder;

  /// No description provided for @navCustomizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize navigation'**
  String get navCustomizeTitle;

  /// No description provided for @navCustomizeHelp.
  ///
  /// In en, this message translates to:
  /// **'Drag an item to reorder it or to move it between the bottom bar and More — or use its buttons. You can also long-press the bottom bar to get here.'**
  String get navCustomizeHelp;

  /// No description provided for @navCustomizeReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get navCustomizeReset;

  /// No description provided for @navSectionBar.
  ///
  /// In en, this message translates to:
  /// **'In the bottom bar'**
  String get navSectionBar;

  /// No description provided for @navSectionMore.
  ///
  /// In en, this message translates to:
  /// **'In More'**
  String get navSectionMore;

  /// No description provided for @navMoreFixed.
  ///
  /// In en, this message translates to:
  /// **'More — always the last item'**
  String get navMoreFixed;

  /// No description provided for @navBarCount.
  ///
  /// In en, this message translates to:
  /// **'Bottom bar: {count} of {max} places used besides More (at least {min})'**
  String navBarCount(int count, int max, int min);

  /// No description provided for @navBarFull.
  ///
  /// In en, this message translates to:
  /// **'The bottom bar is full ({max} items plus More). Move an item to More first.'**
  String navBarFull(int max);

  /// No description provided for @navBarMinimum.
  ///
  /// In en, this message translates to:
  /// **'The bottom bar needs at least {min} items besides More.'**
  String navBarMinimum(int min);

  /// No description provided for @navMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get navMoveUp;

  /// No description provided for @navMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get navMoveDown;

  /// No description provided for @navMoveToMore.
  ///
  /// In en, this message translates to:
  /// **'Move to More'**
  String get navMoveToMore;

  /// No description provided for @navPinToBar.
  ///
  /// In en, this message translates to:
  /// **'Pin to bar'**
  String get navPinToBar;

  /// No description provided for @navPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Preview of the bottom bar: {items}'**
  String navPreviewLabel(String items);

  /// No description provided for @navItemPosition.
  ///
  /// In en, this message translates to:
  /// **'{title}, {section}, position {position} of {count}'**
  String navItemPosition(String title, String section, int position, int count);

  /// No description provided for @navSettingsCurrent.
  ///
  /// In en, this message translates to:
  /// **'Bottom bar now: {items}'**
  String navSettingsCurrent(String items);

  /// No description provided for @navigationSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get navigationSettingsTitle;

  /// No description provided for @searchDescNavigation.
  ///
  /// In en, this message translates to:
  /// **'Reorder the bottom bar and move pages between it and More'**
  String get searchDescNavigation;

  /// No description provided for @moreGroupMain.
  ///
  /// In en, this message translates to:
  /// **'Main sections'**
  String get moreGroupMain;

  /// No description provided for @navShortPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navShortPlan;

  /// No description provided for @navShortSeason.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get navShortSeason;

  /// No description provided for @navShortEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get navShortEvents;

  /// No description provided for @navShortMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get navShortMemory;

  /// No description provided for @navShortKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navShortKnowledge;

  /// No description provided for @navShortSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get navShortSync;

  /// No description provided for @peekShowPreview.
  ///
  /// In en, this message translates to:
  /// **'Show preview'**
  String get peekShowPreview;

  /// No description provided for @peekClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get peekClose;

  /// No description provided for @dayPeekPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get dayPeekPlanned;

  /// No description provided for @dayPeekCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get dayPeekCompleted;

  /// No description provided for @dayPeekMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String dayPeekMore(int count);

  /// No description provided for @dayPeekEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty day'**
  String get dayPeekEmpty;

  /// No description provided for @dayPeekEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Rest — nothing planned or done.'**
  String get dayPeekEmptyHint;

  /// No description provided for @dayPeekLoad.
  ///
  /// In en, this message translates to:
  /// **'{done} of {planned} TSS'**
  String dayPeekLoad(int done, int planned);

  /// No description provided for @dayPeekLoadDone.
  ///
  /// In en, this message translates to:
  /// **'{done} TSS done'**
  String dayPeekLoadDone(int done);

  /// No description provided for @dayPeekReadiness.
  ///
  /// In en, this message translates to:
  /// **'Readiness: {level}'**
  String dayPeekReadiness(String level);

  /// No description provided for @peekDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get peekDistance;

  /// No description provided for @peekDuration.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get peekDuration;

  /// No description provided for @peekAvgHr.
  ///
  /// In en, this message translates to:
  /// **'Avg HR'**
  String get peekAvgHr;

  /// No description provided for @peekAvgPower.
  ///
  /// In en, this message translates to:
  /// **'Avg power'**
  String get peekAvgPower;

  /// No description provided for @peekClimb.
  ///
  /// In en, this message translates to:
  /// **'Climb'**
  String get peekClimb;

  /// No description provided for @peekNoDetails.
  ///
  /// In en, this message translates to:
  /// **'No further details cached.'**
  String get peekNoDetails;

  /// No description provided for @psYearToDate.
  ///
  /// In en, this message translates to:
  /// **'{year} so far'**
  String psYearToDate(int year);

  /// No description provided for @psYearFull.
  ///
  /// In en, this message translates to:
  /// **'Full year {year}'**
  String psYearFull(int year);

  /// No description provided for @psTssDonePlanned.
  ///
  /// In en, this message translates to:
  /// **'TSS done / planned'**
  String get psTssDonePlanned;

  /// No description provided for @psHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get psHours;

  /// No description provided for @psSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get psSessions;

  /// No description provided for @psCtlChange.
  ///
  /// In en, this message translates to:
  /// **'CTL change'**
  String get psCtlChange;

  /// No description provided for @psTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get psTotal;

  /// No description provided for @psNotInTotal.
  ///
  /// In en, this message translates to:
  /// **'not in total'**
  String get psNotInTotal;

  /// No description provided for @psChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Change in time vs. the same period in {year}'**
  String psChangeNote(int year);

  /// No description provided for @psNoLastYear.
  ///
  /// In en, this message translates to:
  /// **'No comparison: {year} isn\'t fully synced.'**
  String psNoLastYear(int year);

  /// No description provided for @psPartialNote.
  ///
  /// In en, this message translates to:
  /// **'Based on synced data since {date} — sync the year in Settings → Data & privacy → Sync'**
  String psPartialNote(String date);

  /// No description provided for @psNoYearData.
  ///
  /// In en, this message translates to:
  /// **'No training synced for {year}.'**
  String psNoYearData(int year);

  /// No description provided for @psNoMonthData.
  ///
  /// In en, this message translates to:
  /// **'No sessions this month.'**
  String get psNoMonthData;

  /// No description provided for @psSemMonth.
  ///
  /// In en, this message translates to:
  /// **'Month {month}: {summary}'**
  String psSemMonth(String month, String summary);

  /// No description provided for @psSemYear.
  ///
  /// In en, this message translates to:
  /// **'Year {year} per sport: {summary}'**
  String psSemYear(int year, String summary);

  /// No description provided for @psSemSport.
  ///
  /// In en, this message translates to:
  /// **'{sport}: {sessions}, {hours} h, {km} km, {tss} TSS'**
  String psSemSport(
    String sport,
    String sessions,
    String hours,
    String km,
    String tss,
  );

  /// No description provided for @yearCardTitle.
  ///
  /// In en, this message translates to:
  /// **'This year · {sport}'**
  String yearCardTitle(String sport);

  /// No description provided for @yearCardShare.
  ///
  /// In en, this message translates to:
  /// **'This session is {percent} % of your {total}'**
  String yearCardShare(String percent, String total);

  /// No description provided for @yearCardRankDistance.
  ///
  /// In en, this message translates to:
  /// **'No. {rank} of {count} by distance this year'**
  String yearCardRankDistance(int rank, int count);

  /// No description provided for @yearCardRankTss.
  ///
  /// In en, this message translates to:
  /// **'No. {rank} of {count} by TSS this year'**
  String yearCardRankTss(int rank, int count);

  /// No description provided for @yearCardVsLast.
  ///
  /// In en, this message translates to:
  /// **'{change} in time vs. the same date in {year}'**
  String yearCardVsLast(String change, int year);

  /// No description provided for @yearContextLine.
  ///
  /// In en, this message translates to:
  /// **'{sport} this year: {hours} h · {km} km'**
  String yearContextLine(String sport, String hours, String km);

  /// No description provided for @yearContextLineNoDistance.
  ///
  /// In en, this message translates to:
  /// **'{sport} this year: {hours} h'**
  String yearContextLineNoDistance(String sport, String hours);

  /// No description provided for @infoTitle.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get infoTitle;

  /// No description provided for @moreInfoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version, licenses and the software bill of materials'**
  String get moreInfoSubtitle;

  /// No description provided for @navShortInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get navShortInfo;

  /// No description provided for @infoVersionLine.
  ///
  /// In en, this message translates to:
  /// **'TriIQ {version} (build {build})'**
  String infoVersionLine(String version, String build);

  /// No description provided for @infoVersionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'TriIQ (version unavailable)'**
  String get infoVersionUnavailable;

  /// No description provided for @infoFooterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Version and info'**
  String get infoFooterTooltip;

  /// No description provided for @infoAppSection.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get infoAppSection;

  /// No description provided for @infoNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get infoNameLabel;

  /// No description provided for @infoVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get infoVersionLabel;

  /// No description provided for @infoBuildLabel.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get infoBuildLabel;

  /// No description provided for @infoPlatformLabel.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get infoPlatformLabel;

  /// No description provided for @infoOsLabel.
  ///
  /// In en, this message translates to:
  /// **'Operating system'**
  String get infoOsLabel;

  /// No description provided for @infoDartLabel.
  ///
  /// In en, this message translates to:
  /// **'Dart'**
  String get infoDartLabel;

  /// No description provided for @infoLinksSection.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get infoLinksSection;

  /// No description provided for @infoGithub.
  ///
  /// In en, this message translates to:
  /// **'Source code on GitHub'**
  String get infoGithub;

  /// No description provided for @infoReleases.
  ///
  /// In en, this message translates to:
  /// **'Releases'**
  String get infoReleases;

  /// No description provided for @infoLicenseLink.
  ///
  /// In en, this message translates to:
  /// **'TriIQ license'**
  String get infoLicenseLink;

  /// No description provided for @infoLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open {url}'**
  String infoLinkFailed(String url);

  /// No description provided for @infoLicensesSection.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get infoLicensesSection;

  /// No description provided for @infoLicensesBody.
  ///
  /// In en, this message translates to:
  /// **'The licenses of the libraries TriIQ is built from.'**
  String get infoLicensesBody;

  /// No description provided for @infoLicensesButton.
  ///
  /// In en, this message translates to:
  /// **'View licenses'**
  String get infoLicensesButton;

  /// No description provided for @infoSbomSection.
  ///
  /// In en, this message translates to:
  /// **'Software Bill of Materials (SBOM)'**
  String get infoSbomSection;

  /// No description provided for @infoSbomBody.
  ///
  /// In en, this message translates to:
  /// **'Every package this version of TriIQ is built from, as a CycloneDX list for security and licence checks.'**
  String get infoSbomBody;

  /// No description provided for @infoSbomButton.
  ///
  /// In en, this message translates to:
  /// **'Open the SBOM'**
  String get infoSbomButton;

  /// No description provided for @infoCopyButton.
  ///
  /// In en, this message translates to:
  /// **'Copy version info'**
  String get infoCopyButton;

  /// No description provided for @infoCopyHint.
  ///
  /// In en, this message translates to:
  /// **'For bug reports: version, build, platform, language and theme. No personal data.'**
  String get infoCopyHint;

  /// No description provided for @infoCopied.
  ///
  /// In en, this message translates to:
  /// **'Version info copied.'**
  String get infoCopied;

  /// No description provided for @sbomTitle.
  ///
  /// In en, this message translates to:
  /// **'SBOM'**
  String get sbomTitle;

  /// No description provided for @sbomSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} packages: {direct} direct, {dev} dev, {transitive} transitive'**
  String sbomSummary(int count, int direct, int dev, int transitive);

  /// No description provided for @sbomFormatLine.
  ///
  /// In en, this message translates to:
  /// **'Format: CycloneDX {spec} · generated for TriIQ {version}'**
  String sbomFormatLine(String spec, String version);

  /// No description provided for @sbomNotCovered.
  ///
  /// In en, this message translates to:
  /// **'Not covered: native Android (Gradle) libraries and the Flutter engine.'**
  String get sbomNotCovered;

  /// No description provided for @sbomSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search packages'**
  String get sbomSearchHint;

  /// No description provided for @sbomNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No package matches “{query}”.'**
  String sbomNoMatch(String query);

  /// No description provided for @sbomKindDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get sbomKindDirect;

  /// No description provided for @sbomKindDev.
  ///
  /// In en, this message translates to:
  /// **'Dev'**
  String get sbomKindDev;

  /// No description provided for @sbomKindTransitive.
  ///
  /// In en, this message translates to:
  /// **'Transitive'**
  String get sbomKindTransitive;

  /// No description provided for @sbomExport.
  ///
  /// In en, this message translates to:
  /// **'Share / export SBOM (JSON)'**
  String get sbomExport;

  /// No description provided for @sbomExported.
  ///
  /// In en, this message translates to:
  /// **'SBOM saved to {path}.'**
  String sbomExported(String path);

  /// No description provided for @sbomShared.
  ///
  /// In en, this message translates to:
  /// **'SBOM ready to share.'**
  String get sbomShared;

  /// No description provided for @sbomExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String sbomExportFailed(String error);

  /// No description provided for @sbomLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The SBOM could not be loaded: {error}'**
  String sbomLoadFailed(String error);

  /// No description provided for @sbomRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get sbomRetry;

  /// No description provided for @sbomDetailVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get sbomDetailVersion;

  /// No description provided for @sbomDetailKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get sbomDetailKind;

  /// No description provided for @sbomDetailSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get sbomDetailSource;

  /// No description provided for @sbomDetailScope.
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get sbomDetailScope;

  /// No description provided for @sbomDetailPurl.
  ///
  /// In en, this message translates to:
  /// **'Package URL'**
  String get sbomDetailPurl;

  /// No description provided for @sbomDetailHash.
  ///
  /// In en, this message translates to:
  /// **'SHA-256'**
  String get sbomDetailHash;

  /// No description provided for @sbomOpenPubDev.
  ///
  /// In en, this message translates to:
  /// **'Open on pub.dev'**
  String get sbomOpenPubDev;

  /// No description provided for @homeWidgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Home-screen widget'**
  String get homeWidgetTitle;

  /// No description provided for @homeWidgetHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose what the Android widget shows. Layouts that are too small for a block leave it out anyway.'**
  String get homeWidgetHelp;

  /// No description provided for @homeWidgetSessions.
  ///
  /// In en, this message translates to:
  /// **'Today\'s sessions'**
  String get homeWidgetSessions;

  /// No description provided for @homeWidgetDone.
  ///
  /// In en, this message translates to:
  /// **'Completed TSS'**
  String get homeWidgetDone;

  /// No description provided for @homeWidgetForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get homeWidgetForm;

  /// No description provided for @homeWidgetFitness.
  ///
  /// In en, this message translates to:
  /// **'CTL / ATL'**
  String get homeWidgetFitness;

  /// No description provided for @homeWidgetRings.
  ///
  /// In en, this message translates to:
  /// **'Weekly target rings'**
  String get homeWidgetRings;

  /// No description provided for @homeWidgetUpdated.
  ///
  /// In en, this message translates to:
  /// **'Update time'**
  String get homeWidgetUpdated;

  /// No description provided for @searchDescHomeWidget.
  ///
  /// In en, this message translates to:
  /// **'Choose what the Android home-screen widget shows'**
  String get searchDescHomeWidget;

  /// No description provided for @sportStrengthShort.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get sportStrengthShort;

  /// No description provided for @strengthTargetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Strength for'**
  String get strengthTargetsLabel;

  /// No description provided for @strengthBodyweightHint.
  ///
  /// In en, this message translates to:
  /// **'Bodyweight only — no equipment needed.'**
  String get strengthBodyweightHint;

  /// No description provided for @dayAddStrength.
  ///
  /// In en, this message translates to:
  /// **'Add strength training'**
  String get dayAddStrength;

  /// No description provided for @dayAddStrengthHelp.
  ///
  /// In en, this message translates to:
  /// **'Bodyweight exercises for swim, bike or run.'**
  String get dayAddStrengthHelp;

  /// No description provided for @strengthSheetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get strengthSheetAdd;

  /// No description provided for @strengthSheetAskTrainer.
  ///
  /// In en, this message translates to:
  /// **'Let the trainer propose'**
  String get strengthSheetAskTrainer;

  /// No description provided for @strengthPickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one sport.'**
  String get strengthPickOne;

  /// No description provided for @calMonthPeekShare.
  ///
  /// In en, this message translates to:
  /// **'{pct}% of the monthly share ({share})'**
  String calMonthPeekShare(int pct, String share);

  /// No description provided for @calMonthPeekThrough.
  ///
  /// In en, this message translates to:
  /// **'By the end of {month}: {pct}% of the {goal} year goal'**
  String calMonthPeekThrough(String month, int pct, String goal);

  /// No description provided for @calMonthPeekNoGoals.
  ///
  /// In en, this message translates to:
  /// **'Set year goals in Settings to compare against them.'**
  String get calMonthPeekNoGoals;

  /// No description provided for @calMonthPeekNothing.
  ///
  /// In en, this message translates to:
  /// **'No swim, ride or run this month.'**
  String get calMonthPeekNothing;

  /// No description provided for @memoryCareNote.
  ///
  /// In en, this message translates to:
  /// **'Use with care: preferences like these can push your training further than is wise. The trainer can be wrong and cannot guarantee that a plan is safe or correct — watch for signs of overtraining (lasting fatigue, poor sleep, a rising resting heart rate, falling mood or performance) and for any health problem, and talk to a doctor or coach when in doubt.'**
  String get memoryCareNote;

  /// No description provided for @obClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get obClose;

  /// No description provided for @obGuidedTitle.
  ///
  /// In en, this message translates to:
  /// **'Guided setup'**
  String get obGuidedTitle;

  /// No description provided for @obGuidedBody.
  ///
  /// In en, this message translates to:
  /// **'Go through the important settings step by step: Intervals.icu, syncing your data, weekly hours, year goals, races and events, and the AI trainer. What you have set already is filled in — skip a step or leave it as it is to keep it.'**
  String get obGuidedBody;

  /// No description provided for @obGuidedDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Your settings are saved. You can run this guide again any time from Settings.'**
  String get obGuidedDoneBody;

  /// No description provided for @obBackToSettings.
  ///
  /// In en, this message translates to:
  /// **'Back to Settings'**
  String get obBackToSettings;

  /// No description provided for @obAiConfigured.
  ///
  /// In en, this message translates to:
  /// **'An AI trainer is already set up. Leave the key empty to keep it.'**
  String get obAiConfigured;

  /// No description provided for @obSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync your data'**
  String get obSyncTitle;

  /// No description provided for @obSyncBody.
  ///
  /// In en, this message translates to:
  /// **'Bring in more history from Intervals.icu: activities, wellness and your calendar. More history gives better fitness curves, year goals and trainer answers.'**
  String get obSyncBody;

  /// No description provided for @obNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Connect Intervals.icu first (previous step) — or skip this step and come back to it later.'**
  String get obNeedsConnection;

  /// No description provided for @obSyncMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get obSyncMonth;

  /// No description provided for @obSyncYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get obSyncYear;

  /// No description provided for @obSyncAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get obSyncAll;

  /// No description provided for @obSyncHint.
  ///
  /// In en, this message translates to:
  /// **'Everything can take a few minutes on a long history. It keeps running in the background if you go on.'**
  String get obSyncHint;

  /// No description provided for @obSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get obSyncNow;

  /// No description provided for @obSyncDone.
  ///
  /// In en, this message translates to:
  /// **'Synced: {activities} activities, {wellness} wellness days, {events} calendar entries.'**
  String obSyncDone(int activities, int wellness, int events);

  /// No description provided for @obSyncDataFailed.
  ///
  /// In en, this message translates to:
  /// **'The sync failed. It will retry in the background; you can also sync from Settings → Sync.'**
  String get obSyncDataFailed;

  /// No description provided for @obGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Year goals (optional)'**
  String get obGoalsTitle;

  /// No description provided for @obGoalsBody.
  ///
  /// In en, this message translates to:
  /// **'A distance goal for the year per sport. Today and the Calendar show how far along you are and whether you are ahead of an even pace.'**
  String get obGoalsBody;

  /// No description provided for @obGoalKm.
  ///
  /// In en, this message translates to:
  /// **'{sport}: km this year'**
  String obGoalKm(String sport);

  /// No description provided for @obEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Races and events'**
  String get obEventsTitle;

  /// No description provided for @obEventsBody.
  ///
  /// In en, this message translates to:
  /// **'Add your next race and other key dates — holidays, training camps, notes. Plans build towards an A race and taper before it. Events are saved in your Intervals.icu calendar.'**
  String get obEventsBody;

  /// No description provided for @obAddRace.
  ///
  /// In en, this message translates to:
  /// **'Add a race'**
  String get obAddRace;

  /// No description provided for @obAddEvent.
  ///
  /// In en, this message translates to:
  /// **'Add another event'**
  String get obAddEvent;

  /// No description provided for @obEventsAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event added.} other{{count} events added.}}'**
  String obEventsAdded(int count);

  /// No description provided for @setGuidedSetup.
  ///
  /// In en, this message translates to:
  /// **'Guided setup'**
  String get setGuidedSetup;

  /// No description provided for @setGuidedSetupSub.
  ///
  /// In en, this message translates to:
  /// **'Step by step: Intervals.icu, sync, goals, events, AI trainer'**
  String get setGuidedSetupSub;

  /// No description provided for @statPeekHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get statPeekHeartRate;

  /// No description provided for @statPeekPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get statPeekPower;

  /// No description provided for @statPeekSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get statPeekSpeed;

  /// No description provided for @statPeekPace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get statPeekPace;

  /// No description provided for @statPeekMin.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get statPeekMin;

  /// No description provided for @statPeekAvg.
  ///
  /// In en, this message translates to:
  /// **'avg'**
  String get statPeekAvg;

  /// No description provided for @statPeekMax.
  ///
  /// In en, this message translates to:
  /// **'max'**
  String get statPeekMax;

  /// No description provided for @statPeekMostTime.
  ///
  /// In en, this message translates to:
  /// **'Most time at {range} ({share}%)'**
  String statPeekMostTime(String range, int share);

  /// No description provided for @statPeekRecorded.
  ///
  /// In en, this message translates to:
  /// **'{duration} recorded'**
  String statPeekRecorded(String duration);

  /// No description provided for @statPeekNoStream.
  ///
  /// In en, this message translates to:
  /// **'No samples for this activity — the device recorded none, or the streams could not be loaded.'**
  String get statPeekNoStream;

  /// No description provided for @calDayStatsLoad.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get calDayStatsLoad;

  /// No description provided for @calDayStatsTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get calDayStatsTime;

  /// No description provided for @calDayStatsSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get calDayStatsSessions;

  /// No description provided for @calDayStatsWeek.
  ///
  /// In en, this message translates to:
  /// **'Week so far: {done} of {planned} TSS · {hours} h'**
  String calDayStatsWeek(int done, int planned, String hours);

  /// No description provided for @calDayStatsRest.
  ///
  /// In en, this message translates to:
  /// **'Rest day — nothing planned or done.'**
  String get calDayStatsRest;

  /// No description provided for @calDayPeekSports.
  ///
  /// In en, this message translates to:
  /// **'By sport'**
  String get calDayPeekSports;

  /// No description provided for @calDayPeekMinutes.
  ///
  /// In en, this message translates to:
  /// **'{done} of {planned} min'**
  String calDayPeekMinutes(int done, int planned);

  /// No description provided for @calDayPeekPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get calDayPeekPlanned;

  /// No description provided for @calDayPeekDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get calDayPeekDone;

  /// No description provided for @calDayPeekFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get calDayPeekFitness;

  /// No description provided for @calDayPeekForm.
  ///
  /// In en, this message translates to:
  /// **'CTL {ctl} · ATL {atl} · Form {form}'**
  String calDayPeekForm(int ctl, int atl, String form);

  /// No description provided for @calDayPeekRamp.
  ///
  /// In en, this message translates to:
  /// **'Ramp rate {ramp} / week'**
  String calDayPeekRamp(String ramp);

  /// No description provided for @calDayPeekWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get calDayPeekWeek;

  /// No description provided for @calDayPeekWeekLine.
  ///
  /// In en, this message translates to:
  /// **'{done} of {planned} TSS · {hours} of {plannedHours} h · {doneCount} of {plannedCount} sessions'**
  String calDayPeekWeekLine(
    int done,
    int planned,
    String hours,
    String plannedHours,
    int doneCount,
    int plannedCount,
  );

  /// No description provided for @tileFitnessLabel.
  ///
  /// In en, this message translates to:
  /// **'Fitness · CTL'**
  String get tileFitnessLabel;

  /// No description provided for @tileFatigueLabel.
  ///
  /// In en, this message translates to:
  /// **'Fatigue · ATL'**
  String get tileFatigueLabel;

  /// No description provided for @tileFormLabel.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get tileFormLabel;

  /// No description provided for @metricInfoTooltip.
  ///
  /// In en, this message translates to:
  /// **'What does {metric} mean?'**
  String metricInfoTooltip(String metric);

  /// No description provided for @formStateTransition.
  ///
  /// In en, this message translates to:
  /// **'Very fresh'**
  String get formStateTransition;

  /// No description provided for @formStateFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get formStateFresh;

  /// No description provided for @formStateGrey.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get formStateGrey;

  /// No description provided for @formStateOptimal.
  ///
  /// In en, this message translates to:
  /// **'Optimal'**
  String get formStateOptimal;

  /// No description provided for @formStateHighRisk.
  ///
  /// In en, this message translates to:
  /// **'Heavy'**
  String get formStateHighRisk;

  /// No description provided for @formStateHint.
  ///
  /// In en, this message translates to:
  /// **'Form zones follow Intervals.icu: form as a percentage of fitness.'**
  String get formStateHint;

  /// No description provided for @holdTipText.
  ///
  /// In en, this message translates to:
  /// **'Tip: hold a tile, a session icon or a day to preview it.'**
  String get holdTipText;

  /// No description provided for @holdTipGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get holdTipGotIt;

  /// No description provided for @todayPlanThisDay.
  ///
  /// In en, this message translates to:
  /// **'Plan this day…'**
  String get todayPlanThisDay;

  /// No description provided for @chatStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get chatStop;

  /// No description provided for @chatBasedOn.
  ///
  /// In en, this message translates to:
  /// **'Based on: {sources}'**
  String chatBasedOn(String sources);

  /// No description provided for @chatBasedOnNothing.
  ///
  /// In en, this message translates to:
  /// **'Based on nothing from your data: general advice'**
  String get chatBasedOnNothing;

  /// No description provided for @chatDataAsOf.
  ///
  /// In en, this message translates to:
  /// **'Your data was last synced {when}.'**
  String chatDataAsOf(String when);

  /// No description provided for @chatUsageLocal.
  ///
  /// In en, this message translates to:
  /// **'{tokens} tokens · local, free'**
  String chatUsageLocal(String tokens);

  /// No description provided for @chatUsageCost.
  ///
  /// In en, this message translates to:
  /// **'{tokens} tokens · about {cost}'**
  String chatUsageCost(String tokens, String cost);

  /// No description provided for @chatUsageNoPrice.
  ///
  /// In en, this message translates to:
  /// **'{tokens} tokens · price not set'**
  String chatUsageNoPrice(String tokens);

  /// No description provided for @chatStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get chatStopped;

  /// No description provided for @chatSrcAthlete.
  ///
  /// In en, this message translates to:
  /// **'athlete profile'**
  String get chatSrcAthlete;

  /// No description provided for @chatSrcMetrics.
  ///
  /// In en, this message translates to:
  /// **'daily load and wellness'**
  String get chatSrcMetrics;

  /// No description provided for @chatSrcActivities.
  ///
  /// In en, this message translates to:
  /// **'activities'**
  String get chatSrcActivities;

  /// No description provided for @chatSrcPlanned.
  ///
  /// In en, this message translates to:
  /// **'planned workouts'**
  String get chatSrcPlanned;

  /// No description provided for @chatSrcSummary.
  ///
  /// In en, this message translates to:
  /// **'training summary'**
  String get chatSrcSummary;

  /// No description provided for @chatSrcGuidance.
  ///
  /// In en, this message translates to:
  /// **'training knowledge'**
  String get chatSrcGuidance;

  /// No description provided for @chatSrcPlan.
  ///
  /// In en, this message translates to:
  /// **'training plan'**
  String get chatSrcPlan;

  /// No description provided for @chatSrcReadiness.
  ///
  /// In en, this message translates to:
  /// **'readiness'**
  String get chatSrcReadiness;

  /// No description provided for @chatSrcFatigue.
  ///
  /// In en, this message translates to:
  /// **'fatigue warning'**
  String get chatSrcFatigue;

  /// No description provided for @chatSrcForecast.
  ///
  /// In en, this message translates to:
  /// **'fitness forecast'**
  String get chatSrcForecast;

  /// No description provided for @chatSrcHealth.
  ///
  /// In en, this message translates to:
  /// **'health status'**
  String get chatSrcHealth;

  /// No description provided for @chatSrcCurves.
  ///
  /// In en, this message translates to:
  /// **'performance curves'**
  String get chatSrcCurves;

  /// No description provided for @chatSrcAdjust.
  ///
  /// In en, this message translates to:
  /// **'plan adjustments'**
  String get chatSrcAdjust;

  /// No description provided for @chatSrcRace.
  ///
  /// In en, this message translates to:
  /// **'race prediction'**
  String get chatSrcRace;

  /// No description provided for @chatSrcThresholds.
  ///
  /// In en, this message translates to:
  /// **'threshold suggestions'**
  String get chatSrcThresholds;

  /// No description provided for @chatSrcWeekly.
  ///
  /// In en, this message translates to:
  /// **'weekly review'**
  String get chatSrcWeekly;

  /// No description provided for @chatSrcBricks.
  ///
  /// In en, this message translates to:
  /// **'brick sessions'**
  String get chatSrcBricks;

  /// No description provided for @chatSrcTemplate.
  ///
  /// In en, this message translates to:
  /// **'session templates'**
  String get chatSrcTemplate;

  /// No description provided for @usageTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage this month'**
  String get usageTitle;

  /// No description provided for @usageIntro.
  ///
  /// In en, this message translates to:
  /// **'What the AI trainer used this month, on this device only. Estimates from list prices: your provider\'s bill is what counts.'**
  String get usageIntro;

  /// No description provided for @usageNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing used yet this month.'**
  String get usageNothing;

  /// No description provided for @usageTokens.
  ///
  /// In en, this message translates to:
  /// **'{input} in · {output} out'**
  String usageTokens(String input, String output);

  /// No description provided for @usageLocalFree.
  ///
  /// In en, this message translates to:
  /// **'local, free'**
  String get usageLocalFree;

  /// No description provided for @usageSetPrice.
  ///
  /// In en, this message translates to:
  /// **'Set price'**
  String get usageSetPrice;

  /// No description provided for @usageMonthTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated this month'**
  String get usageMonthTotal;

  /// No description provided for @usageAtLeast.
  ///
  /// In en, this message translates to:
  /// **'at least {cost}'**
  String usageAtLeast(String cost);

  /// No description provided for @usageReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get usageReset;

  /// No description provided for @usageResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset this month\'s usage?'**
  String get usageResetTitle;

  /// No description provided for @usageResetBody.
  ///
  /// In en, this message translates to:
  /// **'This only clears the figures kept on this device.'**
  String get usageResetBody;

  /// No description provided for @usageNote.
  ///
  /// In en, this message translates to:
  /// **'A reply you stop is still billed for what was generated. A model with no price shows tokens only until you set one.'**
  String get usageNote;

  /// No description provided for @usagePriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Price of {model}'**
  String usagePriceTitle(String model);

  /// No description provided for @usagePriceHelp.
  ///
  /// In en, this message translates to:
  /// **'US dollars per million tokens, from your provider\'s price list.'**
  String get usagePriceHelp;

  /// No description provided for @usagePriceInput.
  ///
  /// In en, this message translates to:
  /// **'Input per 1M tokens'**
  String get usagePriceInput;

  /// No description provided for @usagePriceOutput.
  ///
  /// In en, this message translates to:
  /// **'Output per 1M tokens'**
  String get usagePriceOutput;

  /// No description provided for @usagePriceDefault.
  ///
  /// In en, this message translates to:
  /// **'Use default'**
  String get usagePriceDefault;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @proposalDiffWeek.
  ///
  /// In en, this message translates to:
  /// **'Week {week}: {before} → {after} TSS ({delta})'**
  String proposalDiffWeek(int week, int before, int after, String delta);

  /// No description provided for @proposalDiffMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more weeks'**
  String proposalDiffMore(int count);

  /// No description provided for @proposalDiffTotal.
  ///
  /// In en, this message translates to:
  /// **'{delta} TSS over {weeks, plural, =1{1 week} other{{weeks} weeks}}'**
  String proposalDiffTotal(String delta, int weeks);

  /// No description provided for @proposalUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get proposalUndo;

  /// No description provided for @proposalUndone.
  ///
  /// In en, this message translates to:
  /// **'Applied, then undone'**
  String get proposalUndone;

  /// No description provided for @proposalUndoDone.
  ///
  /// In en, this message translates to:
  /// **'Undone: the plan is as it was.'**
  String get proposalUndoDone;

  /// No description provided for @proposalUndoStale.
  ///
  /// In en, this message translates to:
  /// **'Can\'t undo: the plan changed since, and undoing would change more than this.'**
  String get proposalUndoStale;

  /// No description provided for @proposalUndoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not undo: {error}'**
  String proposalUndoFailed(String error);

  /// No description provided for @proposalUndoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This change can\'t be undone.'**
  String get proposalUndoUnavailable;

  /// No description provided for @proposalClampedTitle.
  ///
  /// In en, this message translates to:
  /// **'Limited to what the plan\'s weekly ramp allows:'**
  String get proposalClampedTitle;

  /// No description provided for @proposalClampedHigh.
  ///
  /// In en, this message translates to:
  /// **'Week {week}: asked for {asked} TSS, limited to {limited} (the most allowed).'**
  String proposalClampedHigh(int week, int asked, int limited);

  /// No description provided for @proposalClampedLow.
  ///
  /// In en, this message translates to:
  /// **'Week {week}: asked for {asked} TSS, limited to {limited} (the least allowed).'**
  String proposalClampedLow(int week, int asked, int limited);

  /// No description provided for @redFlagTitle.
  ///
  /// In en, this message translates to:
  /// **'Please get this checked'**
  String get redFlagTitle;

  /// No description provided for @redFlagBody.
  ///
  /// In en, this message translates to:
  /// **'You mention {signs}. That can be serious. Don\'t train until a doctor has looked at it, and if it is sudden or severe, call your local emergency number now. TriIQ is not a doctor and can\'t judge this.'**
  String redFlagBody(String signs);

  /// No description provided for @redFlagChestPain.
  ///
  /// In en, this message translates to:
  /// **'chest pain or pressure'**
  String get redFlagChestPain;

  /// No description provided for @redFlagFainting.
  ///
  /// In en, this message translates to:
  /// **'fainting or collapsing'**
  String get redFlagFainting;

  /// No description provided for @redFlagBreathing.
  ///
  /// In en, this message translates to:
  /// **'trouble breathing'**
  String get redFlagBreathing;

  /// No description provided for @redFlagPalpitations.
  ///
  /// In en, this message translates to:
  /// **'heart palpitations'**
  String get redFlagPalpitations;

  /// No description provided for @calAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add to this day'**
  String get calAddTooltip;

  /// No description provided for @obStravaHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 activity comes from Strava and can\'t be read.} other{{count} activities come from Strava and can\'t be read.}} Intervals.icu may not pass Strava activities on through its API. Connect Garmin, Polar, Suunto or Wahoo to Intervals.icu directly to get them here.'**
  String obStravaHint(int count);

  /// No description provided for @obThresholdHint.
  ///
  /// In en, this message translates to:
  /// **'No threshold set for: {sports}. Without FTP or threshold pace, load and zones are off. Set them in Intervals.icu → Settings → Sport settings.'**
  String obThresholdHint(String sports);

  /// No description provided for @obSetupTrainerTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your trainer'**
  String get obSetupTrainerTitle;

  /// No description provided for @obSetupTrainerBody.
  ///
  /// In en, this message translates to:
  /// **'The trainer is an AI model you connect. Easiest: Claude or OpenAI with an API key. For privacy: Ollama on your own computer.'**
  String get obSetupTrainerBody;

  /// No description provided for @obProviderClaude.
  ///
  /// In en, this message translates to:
  /// **'Claude (recommended)'**
  String get obProviderClaude;

  /// No description provided for @obProviderOpenAI.
  ///
  /// In en, this message translates to:
  /// **'OpenAI'**
  String get obProviderOpenAI;

  /// No description provided for @obProviderOllama.
  ///
  /// In en, this message translates to:
  /// **'Ollama (local)'**
  String get obProviderOllama;

  /// No description provided for @memoryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get memoryEdit;

  /// No description provided for @memoryUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Use memory in chats'**
  String get memoryUseTitle;

  /// No description provided for @memoryUseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Off: the trainer does not see these items. They stay listed here.'**
  String get memoryUseSubtitle;

  /// No description provided for @trainerToneTitle.
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get trainerToneTitle;

  /// No description provided for @trainerCadenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-ins'**
  String get trainerCadenceTitle;

  /// No description provided for @toneBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get toneBalanced;

  /// No description provided for @toneDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get toneDirect;

  /// No description provided for @toneEncouraging.
  ///
  /// In en, this message translates to:
  /// **'Encouraging'**
  String get toneEncouraging;

  /// No description provided for @toneAnalytical.
  ///
  /// In en, this message translates to:
  /// **'Analytical'**
  String get toneAnalytical;

  /// No description provided for @cadenceOnRequest.
  ///
  /// In en, this message translates to:
  /// **'Only when I ask'**
  String get cadenceOnRequest;

  /// No description provided for @cadenceWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get cadenceWeekly;

  /// No description provided for @cadenceAfterSessions.
  ///
  /// In en, this message translates to:
  /// **'After hard sessions'**
  String get cadenceAfterSessions;

  /// No description provided for @starterMissed.
  ///
  /// In en, this message translates to:
  /// **'You missed {day}\'s session. Replan the week?'**
  String starterMissed(String day);

  /// No description provided for @starterForm.
  ///
  /// In en, this message translates to:
  /// **'Form is {form}. Should I back off?'**
  String starterForm(String form);

  /// No description provided for @chipSick.
  ///
  /// In en, this message translates to:
  /// **'I\'m sick'**
  String get chipSick;

  /// No description provided for @chipTravel.
  ///
  /// In en, this message translates to:
  /// **'I\'m travelling'**
  String get chipTravel;

  /// No description provided for @chipShortOnTime.
  ///
  /// In en, this message translates to:
  /// **'Short on time'**
  String get chipShortOnTime;

  /// No description provided for @chipSickText.
  ///
  /// In en, this message translates to:
  /// **'I\'m sick. What should I do with this week\'s training?'**
  String get chipSickText;

  /// No description provided for @chipTravelText.
  ///
  /// In en, this message translates to:
  /// **'I\'m travelling soon. How should I adjust the week?'**
  String get chipTravelText;

  /// No description provided for @chipShortText.
  ///
  /// In en, this message translates to:
  /// **'I\'m short on time this week. What is the most useful minimum?'**
  String get chipShortText;

  /// No description provided for @starterMissedText.
  ///
  /// In en, this message translates to:
  /// **'I missed {day}\'s session. Ask me why before suggesting a replan.'**
  String starterMissedText(String day);

  /// No description provided for @starterFormText.
  ///
  /// In en, this message translates to:
  /// **'My form is {form}. Should I back off?'**
  String starterFormText(String form);

  /// No description provided for @calLegendDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get calLegendDone;

  /// No description provided for @calLegendPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get calLegendPlanned;

  /// No description provided for @calLegendTriiq.
  ///
  /// In en, this message translates to:
  /// **'TriIQ plan'**
  String get calLegendTriiq;

  /// No description provided for @workoutUnparsed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line was not read as a step and is shown as plain text.} other{{count} lines were not read as steps and are shown as plain text.}} Intervals.icu may ignore them. Steps start with \"- \", e.g. \"- 10m 70%\".'**
  String workoutUnparsed(int count);

  /// No description provided for @calAgendaTooltip.
  ///
  /// In en, this message translates to:
  /// **'Agenda / grid'**
  String get calAgendaTooltip;

  /// No description provided for @agendaEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sessions this month.'**
  String get agendaEmpty;

  /// No description provided for @energyTitle.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get energyTitle;

  /// No description provided for @insPeekEnergy.
  ///
  /// In en, this message translates to:
  /// **'Calories eaten next to what training burned'**
  String get insPeekEnergy;

  /// No description provided for @energyNoData.
  ///
  /// In en, this message translates to:
  /// **'No calories logged'**
  String get energyNoData;

  /// No description provided for @energyNoDataReason.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu gets what you eat from a connected food app or from wellness entries. Training calories come with your activities.'**
  String get energyNoDataReason;

  /// No description provided for @energySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Averages'**
  String get energySummaryTitle;

  /// No description provided for @energyAvgEaten.
  ///
  /// In en, this message translates to:
  /// **'Eaten per logged day'**
  String get energyAvgEaten;

  /// No description provided for @energyAvgTraining.
  ///
  /// In en, this message translates to:
  /// **'Training per day'**
  String get energyAvgTraining;

  /// No description provided for @energyAvgCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs per logged day'**
  String get energyAvgCarbs;

  /// No description provided for @energyAvgProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein per logged day'**
  String get energyAvgProtein;

  /// No description provided for @energyLoggedDays.
  ///
  /// In en, this message translates to:
  /// **'Intake logged on {logged} of {days} days.'**
  String energyLoggedDays(int logged, int days);

  /// No description provided for @energySessionCarbs.
  ///
  /// In en, this message translates to:
  /// **'In sessions: {used} g carbs used, {taken} g taken in.'**
  String energySessionCarbs(int used, int taken);

  /// No description provided for @energyHeavyBurn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{On 1 day training burned more than half of what you logged eating.} other{On {count} days training burned more than half of what you logged eating.}}'**
  String energyHeavyBurn(int count);

  /// No description provided for @energyDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Per day (eaten / training, kcal)'**
  String get energyDaysTitle;

  /// No description provided for @energyEaten.
  ///
  /// In en, this message translates to:
  /// **'Eaten'**
  String get energyEaten;

  /// No description provided for @energyTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get energyTraining;

  /// No description provided for @energyCareNote.
  ///
  /// In en, this message translates to:
  /// **'Training calories are device estimates, and resting burn is not included, so this is not an energy balance. No targets or diet advice here. For eating questions, see a dietitian or doctor.'**
  String get energyCareNote;

  /// No description provided for @redFlagEating.
  ///
  /// In en, this message translates to:
  /// **'purging, bingeing or not eating'**
  String get redFlagEating;

  /// No description provided for @redFlagPregnancy.
  ///
  /// In en, this message translates to:
  /// **'pregnancy'**
  String get redFlagPregnancy;

  /// No description provided for @redFlagSeverePain.
  ///
  /// In en, this message translates to:
  /// **'severe or worsening pain'**
  String get redFlagSeverePain;

  /// No description provided for @dietNote.
  ///
  /// In en, this message translates to:
  /// **'TriIQ doesn\'t set calorie or weight targets, deficits or fasting, whatever the trainer wrote above. Fuelling your training is fine; for eating or weight goals, please talk to a dietitian or doctor.'**
  String get dietNote;

  /// No description provided for @feelRpeLabel.
  ///
  /// In en, this message translates to:
  /// **'How hard was this session? (RPE)'**
  String get feelRpeLabel;

  /// No description provided for @feelRpeHint.
  ///
  /// In en, this message translates to:
  /// **'1 very easy, 10 maximal. Saved on the activity in Intervals.icu; the trainer uses it to adjust similar sessions.'**
  String get feelRpeHint;

  /// No description provided for @missedWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why was it missed?'**
  String get missedWhyTitle;

  /// No description provided for @missedWhyBody.
  ///
  /// In en, this message translates to:
  /// **'The answer shapes what happens next: illness and injury mean rest, not catching up.'**
  String get missedWhyBody;

  /// No description provided for @missedSick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get missedSick;

  /// No description provided for @missedInjured.
  ///
  /// In en, this message translates to:
  /// **'Injured or niggle'**
  String get missedInjured;

  /// No description provided for @missedTired.
  ///
  /// In en, this message translates to:
  /// **'Too tired'**
  String get missedTired;

  /// No description provided for @missedBusy.
  ///
  /// In en, this message translates to:
  /// **'No time'**
  String get missedBusy;

  /// No description provided for @missedTravelling.
  ///
  /// In en, this message translates to:
  /// **'Travelling'**
  String get missedTravelling;

  /// No description provided for @missedSkipped.
  ///
  /// In en, this message translates to:
  /// **'Just skipped'**
  String get missedSkipped;

  /// No description provided for @missedRestInstead.
  ///
  /// In en, this message translates to:
  /// **'Not while sick or injured: rest instead. Let the session go, and the plan eases back in.'**
  String get missedRestInstead;

  /// No description provided for @dismissWithReason.
  ///
  /// In en, this message translates to:
  /// **'Dismiss with a reason'**
  String get dismissWithReason;

  /// No description provided for @dismissNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get dismissNotNow;

  /// No description provided for @dismissTooHard.
  ///
  /// In en, this message translates to:
  /// **'Too hard'**
  String get dismissTooHard;

  /// No description provided for @dismissTooEasy.
  ///
  /// In en, this message translates to:
  /// **'Too easy'**
  String get dismissTooEasy;

  /// No description provided for @dismissLife.
  ///
  /// In en, this message translates to:
  /// **'Clashes with life'**
  String get dismissLife;

  /// No description provided for @dismissOther.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get dismissOther;

  /// No description provided for @changesTitle.
  ///
  /// In en, this message translates to:
  /// **'Applied changes'**
  String get changesTitle;

  /// No description provided for @changesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing applied yet. Changes you apply from Today, Chat or Plan show up here, each with Revert.'**
  String get changesEmpty;

  /// No description provided for @changesRevert.
  ///
  /// In en, this message translates to:
  /// **'Revert'**
  String get changesRevert;

  /// No description provided for @changesReverted.
  ///
  /// In en, this message translates to:
  /// **'Reverted'**
  String get changesReverted;

  /// No description provided for @changesRevertStale.
  ///
  /// In en, this message translates to:
  /// **'Can\'t revert: the plan changed since. Revert later changes first.'**
  String get changesRevertStale;

  /// No description provided for @changesRevertDone.
  ///
  /// In en, this message translates to:
  /// **'Reverted.'**
  String get changesRevertDone;

  /// No description provided for @changesRevertFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t revert: {error}'**
  String changesRevertFailed(String error);

  /// No description provided for @moreChangesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What was applied, with Revert'**
  String get moreChangesSubtitle;

  /// No description provided for @riskHigh.
  ///
  /// In en, this message translates to:
  /// **'High load ahead'**
  String get riskHigh;

  /// No description provided for @riskCaution.
  ///
  /// In en, this message translates to:
  /// **'Hard days in a row'**
  String get riskCaution;

  /// No description provided for @riskFormLow.
  ///
  /// In en, this message translates to:
  /// **'projected form {form}'**
  String riskFormLow(String form);

  /// No description provided for @riskHardStreak.
  ///
  /// In en, this message translates to:
  /// **'{count} hard days in a row'**
  String riskHardStreak(int count);

  /// No description provided for @healthReasonMode.
  ///
  /// In en, this message translates to:
  /// **'Your chosen mode'**
  String get healthReasonMode;

  /// No description provided for @modeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the next days'**
  String get modeTitle;

  /// No description provided for @modeIntro.
  ///
  /// In en, this message translates to:
  /// **'For a few days when life gets in the way. Only these days change; later weeks stay as planned.'**
  String get modeIntro;

  /// No description provided for @modeUnwell.
  ///
  /// In en, this message translates to:
  /// **'Sick or niggle'**
  String get modeUnwell;

  /// No description provided for @modeTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get modeTravel;

  /// No description provided for @modeTimeCrunched.
  ///
  /// In en, this message translates to:
  /// **'Short on time'**
  String get modeTimeCrunched;

  /// No description provided for @modeWindow.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String modeWindow(String from, String to);

  /// No description provided for @modeEndHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to change the last day (up to 2 weeks)'**
  String get modeEndHint;

  /// No description provided for @modeRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get modeRest;

  /// No description provided for @modeEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy and shorter'**
  String get modeEasy;

  /// No description provided for @modeShorter.
  ///
  /// In en, this message translates to:
  /// **'Max {minutes} min'**
  String modeShorter(int minutes);

  /// No description provided for @modeNothingToChange.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned to change in these days.'**
  String get modeNothingToChange;

  /// No description provided for @modeChangeRest.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min → rest'**
  String modeChangeRest(int minutes);

  /// No description provided for @modeChangeShorter.
  ///
  /// In en, this message translates to:
  /// **'{from} min → {to} min easy'**
  String modeChangeShorter(int from, int to);

  /// No description provided for @modeAfterNote.
  ///
  /// In en, this message translates to:
  /// **'From the day after, the plan carries on as it was. After illness, ease back in gently.'**
  String get modeAfterNote;

  /// No description provided for @modeApply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Apply 1 change} other{Apply {count} changes}}'**
  String modeApply(int count);

  /// No description provided for @modeApplied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session changed.} other{{count} sessions changed.}}'**
  String modeApplied(int count);

  /// No description provided for @modePartlyApplied.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} changed, then: {error}. Try again for the rest.'**
  String modePartlyApplied(int done, int total, String error);

  /// No description provided for @aiCommentLine.
  ///
  /// In en, this message translates to:
  /// **'AI: {text}'**
  String aiCommentLine(String text);

  /// No description provided for @fuellingTitle.
  ///
  /// In en, this message translates to:
  /// **'Fuelling'**
  String get fuellingTitle;

  /// No description provided for @fuellingBody.
  ///
  /// In en, this message translates to:
  /// **'About {low}–{high} g of carbohydrate per hour during this session, starting early and in small amounts. Practise it in training; your gut adapts. A guide for fuelling training, not a diet target.'**
  String fuellingBody(int low, int high);

  /// No description provided for @modelCp.
  ///
  /// In en, this message translates to:
  /// **'CP · critical power'**
  String get modelCp;

  /// No description provided for @modelWPrime.
  ///
  /// In en, this message translates to:
  /// **'W′ · reserve above CP'**
  String get modelWPrime;

  /// No description provided for @modelPmax.
  ///
  /// In en, this message translates to:
  /// **'Pmax · peak power'**
  String get modelPmax;

  /// No description provided for @modelDPrime.
  ///
  /// In en, this message translates to:
  /// **'D′ · distance reserve above CS'**
  String get modelDPrime;

  /// No description provided for @agendaPlannedItem.
  ///
  /// In en, this message translates to:
  /// **'planned {name}'**
  String agendaPlannedItem(String name);

  /// No description provided for @agendaDoneItem.
  ///
  /// In en, this message translates to:
  /// **'done {name}'**
  String agendaDoneItem(String name);

  /// No description provided for @agendaWeekTotals.
  ///
  /// In en, this message translates to:
  /// **'Week {week} · planned {planned} h · done {done} h'**
  String agendaWeekTotals(int week, String planned, String done);

  /// No description provided for @actPickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick an activity on the left.'**
  String get actPickOne;

  /// No description provided for @syncErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu took too long to answer, even after retrying. Check your connection and try again.'**
  String get syncErrorTimeout;

  /// No description provided for @syncErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection to Intervals.icu. Check your network and try again.'**
  String get syncErrorOffline;

  /// No description provided for @syncErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu is limiting requests right now. Wait a minute and try again.'**
  String get syncErrorRateLimited;

  /// No description provided for @syncErrorServer.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu is having problems (server error). Try again later.'**
  String get syncErrorServer;

  /// No description provided for @syncErrorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu rejected your login. Connect again in Settings.'**
  String get syncErrorUnauthorized;

  /// No description provided for @syncErrorNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected to Intervals.icu.'**
  String get syncErrorNotConnected;

  /// No description provided for @syncErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {error}'**
  String syncErrorUnknown(String error);

  /// No description provided for @syncProgress.
  ///
  /// In en, this message translates to:
  /// **'Synced {year} of {from}–{to}'**
  String syncProgress(int year, int from, int to);

  /// No description provided for @diagTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagTitle;

  /// No description provided for @diagBody.
  ///
  /// In en, this message translates to:
  /// **'TriIQ keeps a small error log on this device only. Keys, tokens, AI prompts and health values are removed from it. Share it if you report a problem; nothing is sent unless you do.'**
  String get diagBody;

  /// No description provided for @diagShare.
  ///
  /// In en, this message translates to:
  /// **'Share diagnostics'**
  String get diagShare;

  /// No description provided for @diagShared.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics ready to share.'**
  String get diagShared;

  /// No description provided for @diagSaved.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics saved to {path}'**
  String diagSaved(String path);

  /// No description provided for @diagFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export diagnostics: {error}'**
  String diagFailed(String error);

  /// No description provided for @hlTitle.
  ///
  /// In en, this message translates to:
  /// **'Compared with your usual'**
  String get hlTitle;

  /// No description provided for @hlEfficiencyUp.
  ///
  /// In en, this message translates to:
  /// **'{percent} % more efficient than your last {count} similar sessions'**
  String hlEfficiencyUp(String percent, int count);

  /// No description provided for @hlEfficiencyDown.
  ///
  /// In en, this message translates to:
  /// **'{percent} % less efficient than your last {count} similar sessions'**
  String hlEfficiencyDown(String percent, int count);

  /// No description provided for @hlEfficiencyFlat.
  ///
  /// In en, this message translates to:
  /// **'As efficient as your last {count} similar sessions'**
  String hlEfficiencyFlat(int count);

  /// No description provided for @hlEfficiencyNew.
  ///
  /// In en, this message translates to:
  /// **'Efficiency factor {value} ({unit}) — too few similar sessions to compare yet'**
  String hlEfficiencyNew(String value, String unit);

  /// No description provided for @hlUnitPower.
  ///
  /// In en, this message translates to:
  /// **'W per bpm'**
  String get hlUnitPower;

  /// No description provided for @hlUnitSpeed.
  ///
  /// In en, this message translates to:
  /// **'speed per bpm'**
  String get hlUnitSpeed;

  /// No description provided for @hlRest.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Back to back: no rest day before this session} =1{1 rest day before this session} other{{days} rest days before this session}}'**
  String hlRest(int days);

  /// No description provided for @hlWeekShare.
  ///
  /// In en, this message translates to:
  /// **'of this week\'s load ({load} TSS so far)'**
  String hlWeekShare(int load);

  /// No description provided for @hlRankLongest.
  ///
  /// In en, this message translates to:
  /// **'{rank, plural, =1{Your longest of {count} sessions in 90 days} other{No. {rank} longest of {count} sessions in 90 days}}'**
  String hlRankLongest(int rank, int count);

  /// No description provided for @hlRankLoad.
  ///
  /// In en, this message translates to:
  /// **'{rank, plural, =1{Your hardest of {count} sessions in 90 days} other{No. {rank} hardest of {count} sessions in 90 days}}'**
  String hlRankLoad(int rank, int count);

  /// No description provided for @todayIntensityOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On 80/20'**
  String get todayIntensityOnTrack;

  /// No description provided for @todayIntensityOff.
  ///
  /// In en, this message translates to:
  /// **'Too much above easy'**
  String get todayIntensityOff;

  /// No description provided for @todayShowAllSessions.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} sessions'**
  String todayShowAllSessions(int count);

  /// No description provided for @performanceUpLabel.
  ///
  /// In en, this message translates to:
  /// **'More efficient'**
  String get performanceUpLabel;

  /// No description provided for @performanceDownLabel.
  ///
  /// In en, this message translates to:
  /// **'Less efficient'**
  String get performanceDownLabel;

  /// No description provided for @todayIntensityFourWeeks.
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks'**
  String get todayIntensityFourWeeks;

  /// No description provided for @todayIntensityThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get todayIntensityThisWeek;

  /// No description provided for @todayIntensityNoData.
  ///
  /// In en, this message translates to:
  /// **'No zone data yet: needs a watch or power meter'**
  String get todayIntensityNoData;

  /// No description provided for @feedPaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get feedPaceLabel;

  /// No description provided for @feedSpeedLabel.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get feedSpeedLabel;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @progressAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get progressAll;

  /// No description provided for @progressElevation.
  ///
  /// In en, this message translates to:
  /// **'Elevation'**
  String get progressElevation;

  /// No description provided for @progressLastWeeks.
  ///
  /// In en, this message translates to:
  /// **'Last {weeks} weeks'**
  String progressLastWeeks(int weeks);

  /// No description provided for @progressChartSemantics.
  ///
  /// In en, this message translates to:
  /// **'Weekly progress, selected week {range}'**
  String progressChartSemantics(String range);

  /// No description provided for @todaySectionProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get todaySectionProgress;

  /// No description provided for @plannedIntensityTitle.
  ///
  /// In en, this message translates to:
  /// **'Intensity'**
  String get plannedIntensityTitle;

  /// No description provided for @plannedGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contribution to your goals'**
  String get plannedGoalsTitle;

  /// No description provided for @goalWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get goalWeekLabel;

  /// No description provided for @goalYearLabel.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get goalYearLabel;

  /// No description provided for @goalWithSession.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the goal with this session'**
  String goalWithSession(int percent);

  /// No description provided for @goalWeekPlanned.
  ///
  /// In en, this message translates to:
  /// **'All planned this week: {planned} of {goal}'**
  String goalWeekPlanned(String planned, String goal);

  /// No description provided for @homeWeekGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly goals & progress'**
  String get homeWeekGoalsTitle;

  /// No description provided for @homeWeeklyGoal.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal: {hours} h'**
  String homeWeeklyGoal(String hours);

  /// No description provided for @homeNoWeeklyGoal.
  ///
  /// In en, this message translates to:
  /// **'No weekly goal yet'**
  String get homeNoWeeklyGoal;

  /// No description provided for @homeCompleted.
  ///
  /// In en, this message translates to:
  /// **'{time} completed'**
  String homeCompleted(String time);

  /// No description provided for @homeToGo.
  ///
  /// In en, this message translates to:
  /// **'{time} to go'**
  String homeToGo(String time);

  /// No description provided for @homeGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get homeGoalReached;

  /// No description provided for @homeTrainingDays.
  ///
  /// In en, this message translates to:
  /// **'Training days'**
  String get homeTrainingDays;

  /// No description provided for @homeTargetDays.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} target days'**
  String homeTargetDays(int done, int total);

  /// No description provided for @homePercentReached.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of weekly target reached'**
  String homePercentReached(int percent);

  /// No description provided for @homeOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get homeOnTrack;

  /// No description provided for @homeBehind.
  ///
  /// In en, this message translates to:
  /// **'Behind'**
  String get homeBehind;

  /// No description provided for @homeLatestActivity.
  ///
  /// In en, this message translates to:
  /// **'Latest activity'**
  String get homeLatestActivity;

  /// No description provided for @homeYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get homeYesterday;

  /// No description provided for @homeLoggedToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 activity logged today} other{{count} activities logged today}}'**
  String homeLoggedToday(int count);

  /// No description provided for @homeEffortEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy effort'**
  String get homeEffortEasy;

  /// No description provided for @homeEffortModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate effort'**
  String get homeEffortModerate;

  /// No description provided for @homeEffortHard.
  ///
  /// In en, this message translates to:
  /// **'Hard effort'**
  String get homeEffortHard;

  /// No description provided for @homeViewAnalysis.
  ///
  /// In en, this message translates to:
  /// **'View analysis & splits'**
  String get homeViewAnalysis;

  /// No description provided for @homeTodaysTraining.
  ///
  /// In en, this message translates to:
  /// **'Today\'s training'**
  String get homeTodaysTraining;

  /// No description provided for @homeUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming training'**
  String get homeUpcoming;

  /// No description provided for @homeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get homeTomorrow;

  /// No description provided for @homeNothingUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned in the next 7 days'**
  String get homeNothingUpcoming;

  /// No description provided for @todaySectionWeekGoals.
  ///
  /// In en, this message translates to:
  /// **'Weekly goals & progress'**
  String get todaySectionWeekGoals;

  /// No description provided for @todaySectionLatestActivity.
  ///
  /// In en, this message translates to:
  /// **'Latest activity'**
  String get todaySectionLatestActivity;

  /// No description provided for @todaySectionUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming training'**
  String get todaySectionUpcoming;

  /// No description provided for @planNoteBrick.
  ///
  /// In en, this message translates to:
  /// **'No brick this week: the long-ride day is full.'**
  String get planNoteBrick;

  /// No description provided for @planNoteRace.
  ///
  /// In en, this message translates to:
  /// **'{priority} race {name}, {date}: eased from {load} TSS'**
  String planNoteRace(String priority, String name, String date, int load);

  /// No description provided for @planGoalBrickTitle.
  ///
  /// In en, this message translates to:
  /// **'Brick sessions'**
  String get planGoalBrickTitle;

  /// No description provided for @planGoalBrickOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get planGoalBrickOff;

  /// No description provided for @planGoalBrickSecond.
  ///
  /// In en, this message translates to:
  /// **'Every 2nd week'**
  String get planGoalBrickSecond;

  /// No description provided for @planGoalBrickWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get planGoalBrickWeekly;

  /// No description provided for @planGoalBrickHelp.
  ///
  /// In en, this message translates to:
  /// **'A run straight off the long ride in build weeks. It trains the first minutes off the bike, not extra fitness, and its minutes come out of an easy run.'**
  String get planGoalBrickHelp;

  /// No description provided for @planGoalRaceDistance.
  ///
  /// In en, this message translates to:
  /// **'Race distance'**
  String get planGoalRaceDistance;

  /// No description provided for @planGoalRaceDistanceNone.
  ///
  /// In en, this message translates to:
  /// **'Not set (always 20 min)'**
  String get planGoalRaceDistanceNone;

  /// No description provided for @planGoalBrickDose.
  ///
  /// In en, this message translates to:
  /// **'First {a} min easy, then {b} min, close to the race {c} min with race effort.'**
  String planGoalBrickDose(int a, int b, int c);

  /// No description provided for @planGoalBrickNeedsTwo.
  ///
  /// In en, this message translates to:
  /// **'Bricks need two sessions a day.'**
  String get planGoalBrickNeedsTwo;

  /// No description provided for @planGoalBricksOn.
  ///
  /// In en, this message translates to:
  /// **'Bricks: {rhythm} · {distance}'**
  String planGoalBricksOn(String rhythm, String distance);

  /// No description provided for @planGoalBricksOff.
  ///
  /// In en, this message translates to:
  /// **'No bricks. Edit the goal to add them.'**
  String get planGoalBricksOff;

  /// No description provided for @planWeekBrick.
  ///
  /// In en, this message translates to:
  /// **'Brick: {min} min run off the long ride ({stage})'**
  String planWeekBrick(int min, String stage);

  /// No description provided for @planBrickStageFirst.
  ///
  /// In en, this message translates to:
  /// **'first steps'**
  String get planBrickStageFirst;

  /// No description provided for @planBrickStageBuild.
  ///
  /// In en, this message translates to:
  /// **'build'**
  String get planBrickStageBuild;

  /// No description provided for @planBrickStageSpecific.
  ///
  /// In en, this message translates to:
  /// **'race effort'**
  String get planBrickStageSpecific;

  /// No description provided for @planBrickTipFirst.
  ///
  /// In en, this message translates to:
  /// **'Start within 5 minutes of the ride. Keep it easy: heavy legs in the first minutes are normal.'**
  String get planBrickTipFirst;

  /// No description provided for @planBrickTipBuild.
  ///
  /// In en, this message translates to:
  /// **'Start within 5 minutes. Short, quick steps first, then let the pace come.'**
  String get planBrickTipBuild;

  /// No description provided for @planBrickTipSpecific.
  ///
  /// In en, this message translates to:
  /// **'Rehearse race day: same shoes, same fuel. Hold back for the first 5 minutes.'**
  String get planBrickTipSpecific;

  /// No description provided for @swimLevelTitle.
  ///
  /// In en, this message translates to:
  /// **'Swim technique'**
  String get swimLevelTitle;

  /// No description provided for @swimLevelBasic.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get swimLevelBasic;

  /// No description provided for @swimLevelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get swimLevelAdvanced;

  /// No description provided for @swimLevelSpecialist.
  ///
  /// In en, this message translates to:
  /// **'Specialist'**
  String get swimLevelSpecialist;

  /// No description provided for @swimLevelBasicHelp.
  ///
  /// In en, this message translates to:
  /// **'One simple drill every second week.'**
  String get swimLevelBasicHelp;

  /// No description provided for @swimLevelAdvancedHelp.
  ///
  /// In en, this message translates to:
  /// **'You swim 400 m freestyle without a break. Full technique sets every second week.'**
  String get swimLevelAdvancedHelp;

  /// No description provided for @swimLevelSpecialistHelp.
  ///
  /// In en, this message translates to:
  /// **'You have a swim background and hold about 1:35 per 100 m or faster at threshold. A technique set every build week. Needs healthy shoulders.'**
  String get swimLevelSpecialistHelp;

  /// No description provided for @techniqueSets.
  ///
  /// In en, this message translates to:
  /// **'Technique sets'**
  String get techniqueSets;

  /// No description provided for @techniqueUseSet.
  ///
  /// In en, this message translates to:
  /// **'Use this set'**
  String get techniqueUseSet;

  /// No description provided for @techniqueHow.
  ///
  /// In en, this message translates to:
  /// **'How'**
  String get techniqueHow;

  /// No description provided for @techniqueCue.
  ///
  /// In en, this message translates to:
  /// **'Think'**
  String get techniqueCue;

  /// No description provided for @techniqueFault.
  ///
  /// In en, this message translates to:
  /// **'Common fault'**
  String get techniqueFault;

  /// No description provided for @techniqueNext.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get techniqueNext;

  /// No description provided for @techniqueWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get techniqueWhen;

  /// No description provided for @techniqueEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get techniqueEquipment;

  /// No description provided for @techniqueShoulder.
  ///
  /// In en, this message translates to:
  /// **'Loads the shoulder. Stop if it hurts, and leave paddles, sculling and band out until it is pain-free. See a doctor or physio if pain stays.'**
  String get techniqueShoulder;

  /// No description provided for @equipmentSnorkel.
  ///
  /// In en, this message translates to:
  /// **'snorkel'**
  String get equipmentSnorkel;

  /// No description provided for @equipmentFins.
  ///
  /// In en, this message translates to:
  /// **'fins'**
  String get equipmentFins;

  /// No description provided for @equipmentPaddles.
  ///
  /// In en, this message translates to:
  /// **'paddles'**
  String get equipmentPaddles;

  /// No description provided for @equipmentPullBuoy.
  ///
  /// In en, this message translates to:
  /// **'pull buoy'**
  String get equipmentPullBuoy;

  /// No description provided for @equipmentAnkleBand.
  ///
  /// In en, this message translates to:
  /// **'ankle band'**
  String get equipmentAnkleBand;

  /// No description provided for @equipmentTempoTrainer.
  ///
  /// In en, this message translates to:
  /// **'tempo trainer'**
  String get equipmentTempoTrainer;

  /// No description provided for @chatSrcSwimTechnique.
  ///
  /// In en, this message translates to:
  /// **'swim technique'**
  String get chatSrcSwimTechnique;

  /// No description provided for @planBrickTip.
  ///
  /// In en, this message translates to:
  /// **'Brick: start within 5 minutes of the ride.'**
  String get planBrickTip;

  /// No description provided for @planRacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Other races in this plan'**
  String get planRacesTitle;

  /// No description provided for @planRacesHelp.
  ///
  /// In en, this message translates to:
  /// **'The plan eases off before them and recovers after. Generate again to apply a change.'**
  String get planRacesHelp;

  /// No description provided for @planRaceOpeners.
  ///
  /// In en, this message translates to:
  /// **'Openers the day before'**
  String get planRaceOpeners;

  /// No description provided for @planRaceNoTaper.
  ///
  /// In en, this message translates to:
  /// **'No taper'**
  String get planRaceNoTaper;

  /// No description provided for @planRaceTaperDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String planRaceTaperDays(int days);

  /// No description provided for @gearTitle.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get gearTitle;

  /// No description provided for @gearDescription.
  ///
  /// In en, this message translates to:
  /// **'Bikes, shoes and what is due for service'**
  String get gearDescription;

  /// No description provided for @gearEmpty.
  ///
  /// In en, this message translates to:
  /// **'No gear yet. Add bikes and shoes on Intervals.icu; they appear here.'**
  String get gearEmpty;

  /// No description provided for @gearNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Connect Intervals.icu to see your gear.'**
  String get gearNotConnected;

  /// No description provided for @gearOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Intervals.icu. Showing the last synced gear.'**
  String get gearOffline;

  /// No description provided for @gearRefused.
  ///
  /// In en, this message translates to:
  /// **'Intervals.icu refused the change. Edit the reminder on Intervals.icu.'**
  String get gearRefused;

  /// No description provided for @gearRetired.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get gearRetired;

  /// No description provided for @gearDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get gearDue;

  /// No description provided for @gearSoon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get gearSoon;

  /// No description provided for @gearOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get gearOk;

  /// No description provided for @gearMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get gearMarkDone;

  /// No description provided for @gearSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze 7 days'**
  String get gearSnooze;

  /// No description provided for @gearUsedDistance.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} km'**
  String gearUsedDistance(int used, int limit);

  /// No description provided for @gearUsedHours.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} h'**
  String gearUsedHours(int used, int limit);

  /// No description provided for @gearUsedActivities.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} activities'**
  String gearUsedActivities(int used, int limit);

  /// No description provided for @gearUsedDays.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} days'**
  String gearUsedDays(int used, int limit);

  /// No description provided for @gearKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String gearKm(int km);

  /// No description provided for @gearAttention.
  ///
  /// In en, this message translates to:
  /// **'{name} is due'**
  String gearAttention(String name);

  /// No description provided for @gearReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get gearReview;

  /// No description provided for @segTitle.
  ///
  /// In en, this message translates to:
  /// **'Segments'**
  String get segTitle;

  /// No description provided for @segName.
  ///
  /// In en, this message translates to:
  /// **'Segment {n}'**
  String segName(int n);

  /// No description provided for @segEfforts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 effort} other{{count} efforts}}'**
  String segEfforts(int count);

  /// No description provided for @segBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get segBest;

  /// No description provided for @segLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get segLatest;

  /// No description provided for @segRank.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank} of {count}'**
  String segRank(int rank, int count);

  /// No description provided for @segReading.
  ///
  /// In en, this message translates to:
  /// **'Reading tracks {done}/{total}…'**
  String segReading(int done, int total);

  /// No description provided for @segFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding segments…'**
  String get segFinding;

  /// No description provided for @segNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No segments yet'**
  String get segNoneTitle;

  /// No description provided for @segNoneReason.
  ///
  /// In en, this message translates to:
  /// **'A segment needs two outdoor activities over the same stretch in the same direction.'**
  String get segNoneReason;

  /// No description provided for @segMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track could not be loaded.} other{{count} tracks could not be loaded.}} Check your internet and Intervals.icu connection, then retry.'**
  String segMissing(int count);

  /// No description provided for @segHint.
  ///
  /// In en, this message translates to:
  /// **'From your last 50 outdoor runs and rides. Up to 1 km running and 5 km cycling, at most 2 segments per activity. Found on this device.'**
  String get segHint;

  /// No description provided for @segTimeNote.
  ///
  /// In en, this message translates to:
  /// **'Elapsed time, stops included. GPS accuracy: a few seconds either way.'**
  String get segTimeNote;

  /// No description provided for @segBehindBest.
  ///
  /// In en, this message translates to:
  /// **'{gap} behind best'**
  String segBehindBest(String gap);

  /// No description provided for @segChartPace.
  ///
  /// In en, this message translates to:
  /// **'Pace over time (min/km)'**
  String get segChartPace;

  /// No description provided for @segChartSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed over time (km/h)'**
  String get segChartSpeed;

  /// No description provided for @segChartHint.
  ///
  /// In en, this message translates to:
  /// **'Higher is faster.'**
  String get segChartHint;

  /// No description provided for @segPace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get segPace;

  /// No description provided for @segSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get segSpeed;

  /// No description provided for @segEffortsTitle.
  ///
  /// In en, this message translates to:
  /// **'Efforts'**
  String get segEffortsTitle;

  /// No description provided for @segCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Segments'**
  String get segCardTitle;

  /// No description provided for @segPeekOpen.
  ///
  /// In en, this message translates to:
  /// **'Open it once to find your segments.'**
  String get segPeekOpen;

  /// No description provided for @segPeekMost.
  ///
  /// In en, this message translates to:
  /// **'Most efforts'**
  String get segPeekMost;

  /// No description provided for @insPeekSegments.
  ///
  /// In en, this message translates to:
  /// **'Stretches you repeat, and how fast you were on each.'**
  String get insPeekSegments;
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
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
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
