import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../agent/llm_settings.dart';
import '../agent/openai_connection.dart';
import '../data/intervals_session.dart';
import '../data/sync/sync_scope.dart';
import '../data/sync/sync_service.dart';
import '../data/sync/sync_support.dart';
import '../widgets/sync_progress_line.dart';
import '../l10n/app_localizations.dart';
import '../screens/settings/ai_consent.dart';
import '../widgets/intervals_login.dart';
import '../screens/settings/openai_texts.dart';
import '../screens/settings/privacy_screen.dart';
import '../screens/events/event_editor_screen.dart';
import '../screens/settings/weekly_targets_settings.dart';
import '../screens/settings/year_goals_settings.dart';
import 'onboarding_settings.dart';
import 'setup_checks.dart';
import '../diagnostics/error_log.dart';

part 'onboarding_steps.dart';

/// First-run flow, and the guided setup in Settings: welcome, connect
/// Intervals.icu (and sync this month), sync more history, sports and weekly
/// hours, year goals, races and events, the AI trainer (with its consent),
/// done. Every step can be skipped, and "Skip setup" leaves at once —
/// Today's "Finish setting up" banner then covers what's missing. The
/// choices go to the same settings the Settings screen edits.
///
/// [guided] is the run from Settings: what is already set is filled in (and
/// kept when a step is skipped or left as it is), and it ends back in
/// Settings.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.connect,
    this.syncMonth,
    this.athleteName,
    this.targets,
    this.llm,
    this.settings,
    this.askConsent,
    this.login,
    this.loginAvailable,
    this.guided = false,
    this.isConnected,
    this.yearGoals,
    this.syncData,
    this.addEvent,
    this.findings,
  });

  /// Reads what the first sync shows (Strava stubs, missing thresholds);
  /// default [checkSetup] for the sports picked earlier.
  final Future<SetupFindings> Function(List<String> sports)? findings;

  /// Opened from Settings rather than on a fresh install.
  final bool guided;

  /// Whether Intervals.icu is connected already; default the session.
  final bool Function()? isConnected;
  final YearGoalsSettings? yearGoals;

  /// Syncs [SyncScope]; default [SyncService.syncScope].
  final Future<SyncResult> Function(SyncScope scope)? syncData;

  /// Opens the event editor for a new event of [category] (`null`: the
  /// athlete picks); returns whether one was saved.
  final Future<bool> Function(BuildContext context, String? category)? addEvent;

  /// The browser login (default: Intervals.icu OAuth, then connect), and
  /// whether to offer it (default: where the platform supports it).
  final Future<void> Function()? login;
  final bool? loginAvailable;

  /// Checks and saves the key; default [IntervalsSession.connect].
  final Future<void> Function(String apiKey)? connect;

  /// Syncs the current month and returns how many activities came in.
  final Future<int> Function()? syncMonth;
  final String? Function()? athleteName;
  final WeeklyTargetsSettings? targets;
  final LlmSettings? llm;
  final OnboardingSettings? settings;

  /// Asks for the AI consent; default [askAiConsent].
  final Future<bool> Function(BuildContext context)? askConsent;

  static const steps = 8;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

enum _Sync { idle, connecting, syncing, synced, failed }

enum _Data { idle, syncing, done, failed }

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;

  // Connect.
  final _apiKey = TextEditingController();
  _Sync _sync = _Sync.idle;
  String? _connectError;
  int _synced = 0;

  /// Connected before this run started (guided setup).
  bool _wasConnected = false;

  // Sync history.
  SyncScope _scope = SyncScope.year;
  _Data _data = _Data.idle;
  SyncException? _dataError;
  SetupFindings _findings = const SetupFindings();
  SyncResult? _dataResult;

  // Year goals.
  final _goals = {
    'swim': TextEditingController(),
    'ride': TextEditingController(),
    'run': TextEditingController(),
  };

  // Events.
  int _eventsAdded = 0;

  // Training.
  final _sports = {'swim', 'ride', 'run'};
  final _hours = {
    'swim': TextEditingController(text: '2'),
    'ride': TextEditingController(text: '4'),
    'run': TextEditingController(text: '3'),
  };

  // AI.
  LlmProvider? _provider;
  final _aiKey = TextEditingController();
  final _ollamaUrl = TextEditingController(
    text: LlmSettings.defaultOllamaBaseUrl,
  );
  final _openAiUrl = TextEditingController(
    text: LlmSettings.defaultOpenAiBaseUrl,
  );
  final _openAiModel = TextEditingController(
    text: LlmSettings.defaultOpenAiModel,
  );
  bool _savingAi = false;

  WeeklyTargetsSettings get _targets =>
      widget.targets ?? WeeklyTargetsSettings.instance;
  LlmSettings get _llm => widget.llm ?? LlmSettings.instance;
  OnboardingSettings get _settings =>
      widget.settings ?? OnboardingSettings.instance;
  YearGoalsSettings get _yearGoals =>
      widget.yearGoals ?? YearGoalsSettings.instance;

  bool get _connected =>
      (widget.isConnected ?? () => IntervalsSession.instance.isConnected)();

  static const _goalSport = {'swim': 'swim', 'ride': 'cycle', 'run': 'run'};

  static String _number(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toString();

  @override
  void initState() {
    super.initState();
    if (_connected) {
      _wasConnected = true;
      _sync = _Sync.synced;
    }
    // What is set already is the starting point, so a guided run that
    // only clicks through changes nothing.
    if (_targets.hasAnyTarget) {
      final hours = {
        'swim': _targets.swimHours,
        'ride': _targets.cycleHours,
        'run': _targets.runHours,
      };
      _sports
        ..clear()
        ..addAll([
          for (final e in hours.entries)
            if (e.value != null) e.key,
        ]);
      for (final e in hours.entries) {
        if (e.value != null) _hours[e.key]!.text = _number(e.value!);
      }
    }
    for (final e in _goalSport.entries) {
      final km = _yearGoals.goalFor(e.value);
      if (km != null) _goals[e.key]!.text = _number(km);
    }
    if (widget.guided && _llm.isConfigured) {
      _provider = _llm.provider;
      _ollamaUrl.text = _llm.ollamaBaseUrl;
      _openAiUrl.text = _llm.openAiBaseUrl;
      _openAiModel.text = _llm.openAiModel;
    }
  }

  /// The AI step would keep what is configured: same provider, no new key.
  bool get _keepAi =>
      widget.guided &&
      _llm.isConfigured &&
      _provider == _llm.provider &&
      _aiKey.text.trim().isEmpty &&
      (_provider != LlmProvider.ollama ||
          _ollamaUrl.text.trim() == _llm.ollamaBaseUrl) &&
      (_provider != LlmProvider.openai ||
          (_openAiUrl.text.trim() == _llm.openAiBaseUrl &&
              _openAiModel.text.trim() == _llm.openAiModel));

  @override
  void dispose() {
    _apiKey.dispose();
    for (final c in _goals.values) {
      c.dispose();
    }
    for (final c in _hours.values) {
      c.dispose();
    }
    _aiKey.dispose();
    _ollamaUrl.dispose();
    _openAiUrl.dispose();
    _openAiModel.dispose();
    super.dispose();
  }

  void _next() => setState(() => _step++);
  void _back() => setState(() => _step--);

  Future<void> _finish() async {
    await _settings.markDone();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _connect() async {
    final key = _apiKey.text.trim();
    if (key.isEmpty) return;
    setState(() {
      _sync = _Sync.connecting;
      _connectError = null;
    });
    try {
      await (widget.connect ?? IntervalsSession.instance.connect)(key);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sync = _Sync.idle;
        _connectError = AppLocalizations.of(
          context,
        )!.couldNotConnectGeneric(e.toString());
      });
      return;
    }
    await _syncAfterConnect();
  }

  /// Connected (by key or by the browser login): bring this month in.
  Future<void> _syncAfterConnect() async {
    if (!mounted) return;
    setState(() => _sync = _Sync.syncing);
    try {
      final count =
          await (widget.syncMonth ??
              () async => (await SyncService().syncScope(
                SyncScope.month,
              )).activitiesCount)();
      if (!mounted) return;
      setState(() {
        _synced = count;
        _sync = _Sync.synced;
      });
    } catch (caughtError, caughtStack) {
      logCaught('onboarding_screen', caughtError, caughtStack);
      if (mounted) setState(() => _sync = _Sync.failed);
    }
  }

  Future<void> _saveTraining() async {
    double? hours(String sport) => _sports.contains(sport)
        ? double.tryParse(_hours[sport]!.text.replaceAll(',', '.'))
        : null;
    await _targets.setSwimHours(hours('swim'));
    await _targets.setCycleHours(hours('ride'));
    await _targets.setRunHours(hours('run'));
    _next();
  }

  Future<void> _syncData() async {
    setState(() {
      _data = _Data.syncing;
      _dataError = null;
      _dataResult = null;
    });
    try {
      final result =
          await (widget.syncData ?? (s) => SyncService().syncScope(s))(_scope);
      if (!mounted) return;
      SetupFindings found = const SetupFindings();
      try {
        found =
            await (widget.findings ?? (sports) => checkSetup(sports: sports))([
              for (final s in _sports)
                {'swim': 'Swim', 'ride': 'Ride', 'run': 'Run'}[s] ?? s,
            ]);
      } catch (caughtError, caughtStack) {
        logCaught('onboarding_screen', caughtError, caughtStack);
      }
      if (!mounted) return;
      setState(() {
        _dataResult = result;
        _findings = found;
        _data = _Data.done;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _data = _Data.failed;
          _dataError = e is SyncException ? e : SyncException.from(e);
        });
      }
    }
  }

  Future<void> _saveGoals() async {
    double? km(String sport) {
      if (!_sports.contains(sport)) {
        return _yearGoals.goalFor(_goalSport[sport]!);
      }
      final v = double.tryParse(
        _goals[sport]!.text.trim().replaceAll(',', '.'),
      );
      return v == null || v <= 0 ? null : v;
    }

    await _yearGoals.setSwimKm(km('swim'));
    await _yearGoals.setCycleKm(km('ride'));
    await _yearGoals.setRunKm(km('run'));
    _next();
  }

  Future<void> _addEvent(String? category) async {
    final saved =
        await (widget.addEvent ??
            (context, category) async =>
                await Navigator.of(context).push<bool>(
                  MaterialPageRoute<bool>(
                    builder: (_) =>
                        EventEditorScreen(initialCategory: category),
                  ),
                ) ==
                true)(context, category);
    if (saved && mounted) setState(() => _eventsAdded++);
  }

  Future<void> _saveAi() async {
    final provider = _provider;
    if (provider == null || _keepAi) return _next();
    setState(() => _savingAi = true);
    try {
      await _llm.setProvider(provider);
      if (provider == LlmProvider.claude) {
        await _llm.setClaudeApiKey(_aiKey.text);
      } else if (provider == LlmProvider.ollama) {
        await _llm.setOllamaBaseUrl(_ollamaUrl.text);
        if (_aiKey.text.trim().isNotEmpty) {
          await _llm.setOllamaApiKey(_aiKey.text);
        }
      } else {
        await _llm.setOpenAiBaseUrl(_openAiUrl.text);
        await _llm.setOpenAiModel(_openAiModel.text);
        if (_aiKey.text.trim().isNotEmpty) {
          await _llm.setOpenAiApiKey(_aiKey.text);
        }
      }
    } catch (error) {
      // The vault may refuse (no keychain): the in-memory choice stands for
      // this run, and Settings shows what was not saved.
      debugPrint('Onboarding: could not save the AI settings: $error');
    }
    if (!mounted) return;
    await (widget.askConsent ?? (c) => askAiConsent(c, settings: _llm))(
      context,
    );
    if (!mounted) return;
    setState(() => _savingAi = false);
    _next();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final last = _step == OnboardingScreen.steps - 1;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _step > 0 && !last ? _back() : _finish();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: _step > 0 && !last
              ? IconButton(
                  tooltip: l10n.obBack,
                  icon: const BackButtonIcon(),
                  onPressed: _back,
                )
              : null,
          title: Text(l10n.obStep(_step + 1, OnboardingScreen.steps)),
          actions: [
            if (!last)
              TextButton(
                key: const ValueKey('onboarding-skip-all'),
                onPressed: _finish,
                child: Text(widget.guided ? l10n.obClose : l10n.obSkipSetup),
              ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: (_step + 1) / OnboardingScreen.steps,
            ),
          ),
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                key: ValueKey('onboarding-step-$_step'),
                padding: const EdgeInsets.all(24),
                children: switch (_step) {
                  0 => _welcome(context, l10n),
                  1 => _connectStep(context, l10n),
                  2 => _syncStep(context, l10n),
                  3 => _training(context, l10n),
                  4 => _yearGoalsStep(context, l10n),
                  5 => _eventsStep(context, l10n),
                  6 => _ai(context, l10n),
                  _ => _done(context, l10n),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// [setState] for the extensions in the part files, which may not call
  /// the protected member themselves.
  void _update(VoidCallback fn) => setState(fn);
}
