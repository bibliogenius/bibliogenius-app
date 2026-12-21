import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'config/platform_init.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'services/auth_service.dart';
import 'services/api_service.dart';
import 'services/account_sync_scheduler.dart';
import 'services/backup_scheduler_service.dart';
import 'services/cover_enrichment_coordinator.dart';
import 'services/device_service.dart';
import 'services/sync_service.dart';
import 'services/translation_service.dart';
import 'services/mdns_service.dart';
import 'services/ffi_service.dart';
import 'services/network_use_signals_reader.dart';
import 'services/online_services_consent.dart';
import 'services/restore_sign_out_notice.dart';
import 'services/avatar_sync_service.dart';
import 'services/curated_lists_service.dart';
import 'src/rust/api/frb.dart' as frb;
import 'utils/app_constants.dart';
import 'utils/import_actions.dart';
import 'utils/invite_payload.dart';
import 'utils/language_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/theme_provider.dart';
import 'providers/book_refresh_notifier.dart';
import 'providers/pending_peers_provider.dart';
import 'audio/audio_module.dart'; // Audio module (decoupled)
import 'providers/account_sync_provider.dart';
import 'providers/memory_game_provider.dart';
import 'providers/book_completion_provider.dart';
import 'providers/metadata_fill_provider.dart';
import 'providers/operation_log_provider.dart';
import 'providers/sliding_puzzle_provider.dart';
import 'providers/hangman_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/recommendation_provider.dart';
import 'data/repositories/book_repository.dart';
import 'data/repositories/tag_repository.dart';
import 'data/repositories/contact_repository.dart';
import 'data/repositories/collection_repository.dart';
import 'data/repositories/copy_repository.dart';
import 'data/repositories/loan_repository.dart';
import 'data/repositories/recommendation_repository.dart';
import 'data/repositories_impl/book_repository_impl.dart';
import 'data/repositories_impl/tag_repository_impl.dart';
import 'data/repositories_impl/contact_repository_impl.dart';
import 'data/repositories_impl/collection_repository_impl.dart';
import 'data/repositories_impl/copy_repository_impl.dart';
import 'data/repositories_impl/loan_repository_impl.dart';
import 'data/repositories_impl/recommendation_repository_impl.dart';

import 'screens/organize_shelves_screen.dart';
import 'screens/login_screen.dart';
import 'screens/add_book_screen.dart';
import 'screens/author_screen.dart';
import 'screens/book_copies_screen.dart';
import 'screens/book_browser_screen.dart';
import 'screens/book_details_screen.dart';
import 'screens/book_notes_screen.dart';
import 'screens/edit_book_screen.dart';
import 'screens/add_contact_screen.dart';
import 'screens/contact_details_screen.dart';
import 'models/book.dart';
import 'models/book_sequence.dart';
import 'models/contact.dart';
import 'screens/account_add_device_screen.dart';
import 'screens/account_join_screen.dart';
import 'screens/account_scan_qr_screen.dart';
import 'screens/account_signup_screen.dart';
import 'screens/account_change_passphrase_screen.dart';
import 'screens/account_sync_screen.dart';
import 'screens/scan_screen.dart';
import 'screens/scan_qr_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/publisher_screen.dart';

import 'screens/peer_book_list_screen.dart';
import 'screens/peer_detail_screen.dart';
import 'models/library_relation.dart';
import 'screens/search_peer_screen.dart';
import 'screens/memory_game_screen.dart';
import 'screens/duplicate_books_screen.dart';
import 'screens/metadata_fill_screen.dart';
import 'screens/operation_log_screen.dart';
import 'screens/peer_view_screen.dart';
import 'screens/recommendations_screen.dart';
import 'screens/sliding_puzzle_screen.dart';
import 'screens/hangman_screen.dart';
import 'screens/games_hub_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/help_screen.dart';
import 'screens/animations_test_screen.dart';
import 'screens/onboarding_tour_screen.dart';
import 'screens/network_screen.dart';
import 'screens/borrow_requests_screen.dart';
import 'screens/library_screen.dart';
import 'screens/feedback_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/settings/settings_scope.dart';
import 'screens/settings/settings_section_screen.dart';
import 'screens/migration_wizard_screen.dart';

import 'screens/external_search_screen.dart';
import 'screens/invite_acceptance_screen.dart';
import 'screens/library_catalog_screen.dart';
import 'screens/notifications_screen.dart';
import 'providers/book_note_provider.dart';
import 'providers/hub_directory_provider.dart';
import 'providers/flash_message_provider.dart';
import 'providers/household_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/sort_preference_provider.dart';
import 'providers/ownership_preference_provider.dart';
import 'providers/app_rating_provider.dart';
import 'providers/update_check_provider.dart';
import 'package:app_links/app_links.dart';

import 'services/wizard_service.dart';
import 'widgets/cached_book_cover.dart';
import 'widgets/identity_recovery_dialog.dart';
import 'widgets/peer_book_cover_cache_manager.dart';
import 'widgets/scaffold_with_nav.dart';

import 'package:flutter/gestures.dart';

import 'screens/collection/collection_detail_screen.dart';
import 'models/collection.dart';
import 'widgets/online_services_consent_dialog.dart';
import 'widgets/rate_app_card.dart';
import 'widgets/update_check_flashes.dart';

/// Lets a mouse drag scroll lists on desktop, on top of the SDK's default
/// drag devices.
///
/// Extend the default set, never replace it: it holds the trackpad (since
/// Flutter 3.3 a two-finger swipe arrives as pan/zoom events that scrollables
/// only honour for drag devices), the stylus and its eraser end, and the
/// unknown kind Android VoiceAccess sends. A hand-written list dropped them
/// and stopped those devices from scrolling any screen.
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    ...super.dragDevices,
    PointerDeviceKind.mouse,
  };
}

/// Set when init_identity_ffi fails with `IdentityError::DecryptionFailed`.
/// Consumed by `_AppRouterState`'s first post-frame callback to surface a
/// blocking recovery dialog (Réessayer / Régénérer). Replaces the silent wipe
/// previously hidden in `identity_service.rs`.
String? _pendingIdentityRecoveryUuid;

/// Set by `_AppRouterState.initState`, cleared in `dispose`. Used by
/// `ReleaseErrorScreen` to navigate home when the user taps "Réessayer" from
/// an error widget that lives in its own MaterialApp (no GoRouter ancestor).
GoRouter? _globalRouter;

/// Sober fallback shown by `ErrorWidget.builder` in release builds.
/// Public so `test/widget_test.dart` can render it directly without
/// having to fake `kReleaseMode`. Renders no exception text or stack.
class ReleaseErrorScreen extends StatelessWidget {
  const ReleaseErrorScreen({super.key, this.router});

  /// App router to navigate with. Defaults to [_globalRouter]; injectable so
  /// tests can register one without building the whole app.
  final GoRouter? router;

  /// Navigates on the app router, staying inert if it is gone or in a bad
  /// state rather than crashing again.
  void _goTo(String location) {
    try {
      (router ?? _globalRouter)?.go(location);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final lang = PlatformDispatcher.instance.locale.languageCode;
    final title = TranslationService.translateByLocale(
      lang,
      'error_unexpected_title',
    );
    final message = TranslationService.translateByLocale(
      lang,
      'error_unexpected_message',
    );
    final retryLabel = TranslationService.translateByLocale(lang, 'retry');
    final reportLabel = TranslationService.translateByLocale(
      lang,
      'help_report_problem',
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    style: const TextStyle(fontSize: 14, color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => _goTo('/'),
                    icon: const Icon(Icons.refresh),
                    label: Text(retryLabel),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _goTo('/feedback'),
                    icon: const Icon(Icons.bug_report_outlined),
                    label: Text(reportLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown by the GoRouter `errorBuilder` when no route matches. Public so
/// tests can mount it under a minimal router.
class PageNotFoundScreen extends StatelessWidget {
  const PageNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 64),
              const SizedBox(height: 16),
              Text(
                TranslationService.translate(context, 'page_not_found_title'),
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                TranslationService.translate(context, 'page_not_found_message'),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => context.go('/books'),
                icon: const Icon(Icons.home),
                label: Text(
                  TranslationService.translate(context, 'back_to_library'),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                // `push` is a no-op from the router error state, which
                // has no matched route stack to push onto.
                onPressed: () => context.go('/feedback'),
                icon: const Icon(Icons.bug_report_outlined),
                label: Text(
                  TranslationService.translate(context, 'help_report_problem'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pre-warm all leaderboard caches in background (fire-and-forget).
/// Skips Phase 1 direct HTTP on cellular where LAN peers are unreachable.
void _prewarmLeaderboards() {
  Connectivity()
      .checkConnectivity()
      .then((connectivity) {
        final isWifi =
            connectivity.contains(ConnectivityResult.wifi) ||
            connectivity.contains(ConnectivityResult.ethernet);
        frb.refreshAllLeaderboards(skipDirect: !isWifi).catchError((e) {
          debugPrint('Leaderboard pre-warm failed (non-fatal): $e');
        });
      })
      .catchError((e) {
        // Connectivity check failed; try with skip_direct=true (safe default)
        frb.refreshAllLeaderboards(skipDirect: true).catchError((e2) {
          debugPrint('Leaderboard pre-warm failed (non-fatal): $e2');
        });
      });
}

/// Get device name for library name fallback.
/// Returns a human-friendly name like "iPhone de Federico" or "MacBook Pro".
Future<String?> _getDeviceName() async {
  try {
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      final ios = await deviceInfo.iosInfo;
      return ios.name; // e.g. "iPhone de Federico"
    } else if (Platform.isAndroid) {
      final android = await deviceInfo.androidInfo;
      return android.model; // e.g. "Pixel 7"
    } else if (Platform.isMacOS) {
      final macos = await deviceInfo.macOsInfo;
      final name = macos.computerName;
      if (name.isNotEmpty) return name;
      // Fallback to hostname if computerName is empty
      return Platform.localHostname;
    } else if (Platform.isLinux) {
      return DeviceService.linuxDeviceName(); // e.g. "Ubuntu 22.04"
    } else if (Platform.isWindows) {
      final windows = await deviceInfo.windowsInfo;
      return windows.productName; // e.g. "Windows 11"
    }
  } catch (e) {
    debugPrint('_getDeviceName error: $e');
    // Fallback to hostname on any platform
    try {
      final hostname = Platform.localHostname;
      if (hostname.isNotEmpty) return hostname;
    } catch (_) {}
  }
  return null;
}

// Guards the one-time purge of the removed local app-lock password hash so it
// runs at most once per app launch (the redirect fires on every navigation).
bool _legacyPasswordPurged = false;

void main([List<String>? args]) {
  // runZonedGuarded catches async errors that escape both Flutter's
  // framework path and PlatformDispatcher.onError. ensureInitialized must
  // run inside the same zone as runApp, otherwise async errors from the
  // engine bypass this handler.
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Framework errors (build, layout, paint). presentError dumps to the
      // console in debug; in release it's effectively a no-op.
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
      };

      // Uncaught Dart errors at the engine level (platform channels, some
      // async paths). Returning true tells the engine we handled it, so
      // the app keeps running instead of being killed.
      PlatformDispatcher.instance.onError = (error, stack) {
        debugPrint('Uncaught platform error: $error\n$stack');
        return true;
      };

      // Cap decoded-image RAM. Book covers are decoded at thumbnail size
      // (see CachedBookCover memCacheWidth), so 75 MB holds ~250 covers hot.
      PaintingBinding.instance.imageCache.maximumSizeBytes = 75 << 20;

      // Release: sober screen, no stack trace exposed.
      // Debug: verbose red screen for fast diagnosis.
      ErrorWidget.builder = (FlutterErrorDetails details) {
        if (kReleaseMode) {
          return const ReleaseErrorScreen();
        }
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: Colors.red.shade50,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '⚠️ Error',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      details.exception.toString(),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      details.stack?.toString() ?? 'No stack trace',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.black54,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      };

      await _runApp();
    },
    (error, stack) {
      debugPrint('Uncaught zone error: $error\n$stack');
    },
  );
}

Future<void> _runApp() async {
  Map<String, String> envConfig = {};
  try {
    await dotenv.load(fileName: ".env");
    envConfig = dotenv.env;
  } catch (e) {
    debugPrint('No .env file found, using default configuration');
  }
  await TranslationService.loadFromCache();
  await TranslationService.loadTranslations();
  final themeProvider = ThemeProvider();

  // Load settings early so library name is available for mDNS
  try {
    await themeProvider.loadSettings();
    // Apply the peer cover cache cap read from prefs before any peer
    // screen has a chance to render. Also triggers the startup sweep that
    // recovers from a real disk footprint exceeding the saved cap.
    await PeerBookCoverCacheManager.configure(
      capMb: themeProvider.peerCoverCacheCapMb,
    );
    // Reclaim the bytes of covers that flutter_cache_manager dropped from its
    // index but failed to delete from disk. Best-effort and non-throwing, and
    // nothing downstream depends on it, so it must not delay the first frame:
    // on a heavily leaked cache the sweep stats thousands of files.
    unawaited(
      BookCoverCacheManager.sweepOrphanFiles().then((reclaimedCoverBytes) {
        if (reclaimedCoverBytes > 0) {
          debugPrint(
            'Reclaimed '
            '${(reclaimedCoverBytes / (1024 * 1024)).toStringAsFixed(1)} '
            'MB of orphaned cover files',
          );
        }
      }),
    );
    // Auto-initialize defaults if first launch (skip setup wizard)
    final authService = AuthService();
    if (!themeProvider.isSetupComplete) {
      await themeProvider.initializeDefaults();
      // Auto-login user on first launch (no password required by default)
      await authService.saveUsername('admin');
      await authService.saveToken(
        'local-auto-token-${DateTime.now().millisecondsSinceEpoch}',
      );
      debugPrint('✅ First launch: auto-logged in as admin');
    } else {
      // Fallback: auto-login for existing installs without a token
      final isLoggedIn = await authService.isLoggedIn();
      if (!isLoggedIn) {
        await authService.saveUsername('admin');
        await authService.saveToken(
          'local-auto-token-${DateTime.now().millisecondsSinceEpoch}',
        );
        debugPrint('✅ Existing install: auto-logged in as admin');
      }
    }
    // Initialize feature flags
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('enableHierarchicalTags')) {
      AppConstants.enableHierarchicalTags =
          prefs.getBool('enableHierarchicalTags') ?? true;
    }
  } catch (e) {
    debugPrint('Error loading settings early: $e');
  }

  // Initialize FFI for native platforms using conditional imports (Web friendly)
  bool useFfi = await initializePlatform();

  if (useFfi) {
    // If library name hasn't been customized, set from device name
    debugPrint(
      'Library name: customized=${themeProvider.libraryNameCustomized}, '
      'current="${themeProvider.libraryName}"',
    );
    if (!themeProvider.libraryNameCustomized) {
      try {
        final deviceName = await _getDeviceName();
        debugPrint('Device name result: "$deviceName"');
        if (deviceName != null && deviceName.isNotEmpty) {
          final localizedName = themeProvider.buildDefaultLibraryName(
            deviceName: deviceName,
          );
          await themeProvider.setLibraryName(localizedName);
          debugPrint('Library name set from device: $localizedName');
        }
      } catch (e) {
        debugPrint('Device name fallback (non-fatal): $e');
      }
    }

    // Always sync library name to Rust backend (fixes SharedPrefs ↔ SQLite desync)
    try {
      await FfiService().updateLibraryName(themeProvider.libraryName);
    } catch (e) {
      debugPrint('Startup library name sync (non-fatal): $e');
    }

    int httpPort = ApiService.defaultHttpPort;
    try {
      final startedPort = await FfiService().startServer(
        ApiService.defaultHttpPort,
      );
      if (startedPort != null) {
        httpPort = startedPort;
        ApiService.setHttpPort(httpPort); // Store the actual port globally
        debugPrint('FFI: HTTP server confirmed running on port $httpPort');
        // Identify the occupant before the UI can warn about it: only a foreign
        // application makes the warning true, and the answer must be in before
        // the first frame evaluates the port-conflict flash. Costs nothing when
        // the preferred port was obtained, which is the normal case.
        await ApiService.refreshPortConflictDiagnosis();
      }
    } catch (e) {
      debugPrint('FFI: Failed to start HTTP server: $e');
    }

    // Now that the FFI HTTP server is up, push current module flags to
    // the backend. Fixes legacy installs where installation_profile's
    // enabled_modules was never synced (empty list → bundle endpoint
    // returns null for every game and gamification sharing).
    // Fire-and-forget: a failure shouldn't block startup.
    unawaited(themeProvider.syncEnabledModulesToBackend());

    // Initialize E2EE identity if any network feature is active
    // (local discovery OR remote reachable via relay).
    // Identity is required for both mDNS key exchange and relay E2EE.
    String? ed25519Key;
    String? x25519Key;
    String? libraryUuid;

    if (themeProvider.networkDiscoveryEnabled ||
        themeProvider.remoteReachableEnabled) {
      try {
        final authService = AuthService();
        libraryUuid = await authService.getOrCreateLibraryUuid();

        await frb.initIdentityFfi(libraryUuid: libraryUuid);
        final keysJson = await frb.getPublicKeysFfi();
        final keys = Map<String, dynamic>.from(
          const JsonDecoder().convert(keysJson) as Map,
        );
        ed25519Key = keys['ed25519'] as String?;
        x25519Key = keys['x25519'] as String?;
        debugPrint(
          'E2EE: Identity initialized (hasKeys=${ed25519Key != null})',
        );
      } catch (e) {
        if (isIdentityDecryptFailure(e) && libraryUuid != null) {
          // Stored crypto_keys cannot be decrypted with the current
          // library_uuid — typically a Keychain ↔ NSUserDefaults swing on
          // macOS. Defer recovery to a blocking dialog after first frame
          // instead of silently wiping the row. mDNS/Relay below will start
          // without keys for this run; the user is expected to either
          // recover (Réessayer) or regenerate, then restart the app.
          _pendingIdentityRecoveryUuid = libraryUuid;
          debugPrint(
            'E2EE: Identity decryption failed; recovery dialog will be shown',
          );
        } else {
          debugPrint('E2EE: Identity init failed (non-blocking): $e');
        }
      }
    }

    // Auto-initialize mDNS for local network discovery (Native Bonjour)
    // This makes the app discoverable on the local WiFi network
    // Only start if user has enabled network discovery in settings
    if (themeProvider.networkDiscoveryEnabled) {
      try {
        if (libraryUuid == null) {
          final authService = AuthService();
          libraryUuid = await authService.getOrCreateLibraryUuid();
        }

        // Use clean library name for mDNS (no hostname suffix).
        // Disambiguation is handled by short library_id in the UI.
        final libraryName = themeProvider.libraryName;
        await MdnsService.startAnnouncing(
          libraryName,
          httpPort,
          libraryId: libraryUuid,
          ed25519PublicKey: ed25519Key,
          x25519PublicKey: x25519Key,
        );
        await MdnsService.startDiscovery();
      } catch (mdnsError) {
        debugPrint('mDNS: Init failed (non-blocking): $mdnsError');
      }
    } else {
      debugPrint('mDNS: Disabled by user preference');
    }

    // Auto-setup relay hub for WAN communication (if not already configured)
    // Relay is independent of mDNS: it enables connectivity via the hub
    // even without local network discovery (e.g. on cellular/different WiFi)
    //
    // Creating the mailbox registers this installation on the hub, so it
    // waits for the online services consent (ADR-073): an installation
    // that shares nothing never gets one.
    final onlineServices = OnlineServicesConsent(
      readSignals: deviceNetworkUseReader(
        getPeers: () => Dio(
          BaseOptions(
            baseUrl: 'http://localhost:$httpPort',
            connectTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 5),
          ),
        ).get('/api/peers', queryParameters: const {'strict': 'true'}),
        ffi: FfiService(),
      ),
    );
    // The Rust core keeps its hub gate closed until it is told the answer
    // (the relay poller, the nudge listener and the mailbox creation below
    // all wait for it). Told here, before the first frame, a consenting
    // installation reads its mailbox without waiting for the provider.
    final startupDecision = await onlineServices.decide();
    if (startupDecision != OnlineServicesDecision.unknown) {
      FfiService().setHubContactAllowed(
        startupDecision == OnlineServicesDecision.allowed,
      );
    }
    if (themeProvider.remoteReachableEnabled &&
        startupDecision == OnlineServicesDecision.allowed) {
      try {
        final localDio = Dio(
          BaseOptions(baseUrl: 'http://localhost:$httpPort'),
        );
        bool needsSetup = true;
        try {
          final configRes = await localDio.get('/api/peers/relay/config');
          if (configRes.statusCode == 200 &&
              configRes.data is Map &&
              configRes.data['relay_url'] != null) {
            needsSetup = false;
            if (kDebugMode) debugPrint('Relay: Already configured');
          }
        } on DioException {
          // 404 = no config yet - needs setup
        }
        if (needsSetup) {
          await localDio.post(
            '/api/peers/relay/setup',
            data: {'relay_url': ApiService.hubUrl},
          );
          // Verify config is persisted in SQLite before continuing
          // (prevents race condition with hub registration reading it too early)
          for (var i = 0; i < 3; i++) {
            try {
              final verifyRes = await localDio.get('/api/peers/relay/config');
              if (verifyRes.statusCode == 200 &&
                  verifyRes.data is Map &&
                  verifyRes.data['relay_url'] != null) {
                if (kDebugMode) debugPrint('Relay: Auto-configured');
                break;
              }
            } catch (_) {}
            if (i < 2) await Future.delayed(const Duration(milliseconds: 300));
          }
        }
      } catch (e) {
        debugPrint('Relay: Auto-setup failed (non-blocking): $e');
      }
    }
  }

  // Settings already loaded earlier, no need to call again

  // ADR-037 §6 auto-backup scheduler: instantiated here so it lives the
  // whole app lifetime, fed real FFI (latestUserDataChangeAtFfi +
  // writeBackupFfi). FFI mode only -- HTTP backend has no local DB to
  // back up. `initialize` registers the lifecycle observer + periodic
  // timer + runs a catch-up tick when enabled (toggle defaults to off).
  final backupScheduler = BackupSchedulerService.production(
    prefs: await SharedPreferences.getInstance(),
    authService: AuthService(),
  );
  if (useFfi) {
    unawaited(backupScheduler.initialize());
  }

  runApp(
    MyApp(
      themeProvider: themeProvider,
      useFfi: useFfi,
      envConfig: envConfig,
      backupScheduler: backupScheduler,
    ),
  );
}

class MyApp extends StatelessWidget {
  final ThemeProvider themeProvider;
  final bool useFfi;
  final Map<String, String> envConfig;
  final BackupSchedulerService backupScheduler;

  const MyApp({
    super.key,
    required this.themeProvider,
    required this.useFfi,
    required this.envConfig,
    required this.backupScheduler,
  });

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    // Determine base URL for HTTP mode (web or fallback)
    String baseUrl = envConfig['API_BASE_URL'] ?? '';

    if (useFfi) {
      // FFI mode: no HTTP needed for local operations
      baseUrl = 'ffi://local'; // Placeholder, ApiService will detect FFI mode
      debugPrint('Using FFI mode for local database operations');
    } else if (baseUrl.isNotEmpty) {
      debugPrint('Using API_BASE_URL from .env: $baseUrl');
    } else {
      baseUrl = ApiService.defaultBaseUrl;
      debugPrint('Using Default Backend URL: $baseUrl');
    }

    final apiService = ApiService(
      authService,
      baseUrl: baseUrl,
      useFfi: useFfi,
    );

    // Run TTL cleanup for peer_books cache (privacy: auto-delete entries older than 30 days)
    // Run async, don't block app startup
    apiService.cleanupStalePeerBooksCache();

    // Readers of the account, loaded at start; reloaded after a sync cycle
    // that may have brought other devices' changes (see AccountSyncProvider
    // below).
    final householdProvider = HouseholdProvider()..load();

    // Enrich missing covers in background (async, don't block startup)
    final bookRefreshNotifier = BookRefreshNotifier();
    // The directory provider is created with the first frame, after this
    // sweep has started. A sweep that ends before it exists loses nothing:
    // the provider is born with its catalog marked dirty and pushes at
    // startup, covers included.
    HubDirectoryProvider? hubDirectory;
    final coverEnrichment = CoverEnrichmentCoordinator(
      enrich: apiService.enrichMissingCovers,
      onCoversFound: () {
        bookRefreshNotifier.refresh();
        // Found covers are part of the published catalog: without this they
        // only reached the hub with the next hand edit or keep-alive push.
        hubDirectory?.markCatalogDirty();
      },
      onPublishTick: () => hubDirectory?.markCatalogDirty(),
    );
    unawaited(coverEnrichment.run());

    // Pre-warm leaderboard caches in background so scores are fresh when
    // the user opens a game leaderboard. Skip direct HTTP on cellular.
    if (useFfi) {
      _prewarmLeaderboards();
    }

    // ADR-025: app-level avatar sync. Subscribes to the Rust
    // `profile_changed` stream and pulls fresh avatars from peers over
    // E2EE when they edit their profile.
    final avatarSyncService = AvatarSyncService();
    if (useFfi) {
      avatarSyncService.start();
    }

    Widget app = MultiProvider(
      providers: [
        Provider<AvatarSyncService>.value(value: avatarSyncService),
        ChangeNotifierProvider<BackupSchedulerService>.value(
          value: backupScheduler,
        ),
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<BookRefreshNotifier>.value(
          value: bookRefreshNotifier,
        ),
        Provider<AuthService>.value(value: authService),
        Provider<ApiService>.value(value: apiService),
        Provider<BookRepository>.value(value: BookRepositoryImpl(apiService)),
        Provider<TagRepository>.value(value: TagRepositoryImpl(apiService)),
        Provider<ContactRepository>.value(
          value: ContactRepositoryImpl(apiService),
        ),
        Provider<CollectionRepository>.value(
          value: CollectionRepositoryImpl(FfiService()),
        ),
        Provider<CopyRepository>.value(value: CopyRepositoryImpl(apiService)),
        Provider<LoanRepository>.value(value: LoanRepositoryImpl(apiService)),
        Provider<RecommendationRepository>.value(
          value: RecommendationRepositoryImpl(FfiService()),
        ),
        ChangeNotifierProvider<RecommendationProvider>(
          create: (context) => RecommendationProvider(
            context.read<RecommendationRepository>(),
            bookRefreshNotifier,
            // Editorial affinity tier (ADR-066): the bundled corpus, read
            // through its service so withdrawn lists stay withdrawn, and
            // the library for the reader's own cover art.
            curatedCorpusLoader: CuratedListsService.instance.loadAllLists,
            bookRepository: context.read<BookRepository>(),
          ),
        ),
        ChangeNotifierProvider<FavoritesProvider>(
          create: (context) => FavoritesProvider(
            context.read<CollectionRepository>(),
            bookRefreshNotifier,
          ),
        ),
        Provider<SyncService>(
          create: (_) => SyncService(
            apiService,
            isLanEnabled: () => themeProvider.networkDiscoveryEnabled,
            isPeerDiscovered: (url) => MdnsService.isUrlDiscovered(url),
          ),
        ),
        // Audio module (decoupled, can be removed without breaking the app)
        ChangeNotifierProvider<AudioProvider>(create: (_) => AudioProvider()),
        ChangeNotifierProvider<PendingPeersProvider>(
          create: (_) => PendingPeersProvider(apiService),
        ),
        ChangeNotifierProvider<MemoryGameProvider>(
          create: (_) => MemoryGameProvider(),
        ),
        ChangeNotifierProvider<SlidingPuzzleProvider>(
          create: (_) => SlidingPuzzleProvider(),
        ),
        ChangeNotifierProvider<HangmanProvider>(
          create: (_) => HangmanProvider(),
        ),
        ChangeNotifierProvider<BookNoteProvider>(
          create: (_) => BookNoteProvider(),
        ),
        ChangeNotifierProvider<OperationLogProvider>(
          create: (_) => OperationLogProvider(),
        ),
        ChangeNotifierProvider<MetadataFillProvider>(
          create: (_) => MetadataFillProvider(),
        ),
        ChangeNotifierProvider<BookCompletionProvider>(
          create: (_) => BookCompletionProvider(
            onBookChanged: () {
              bookRefreshNotifier.refresh();
              // What a fill adds (summary, cover) is part of the published
              // catalog, as for the cover sweep above.
              hubDirectory?.markCatalogDirty();
            },
          ),
        ),
        ChangeNotifierProvider<AccountSyncProvider>(
          create: (_) {
            final provider = AccountSyncProvider(
              // A cycle that brought other devices' changes, or failed after
              // bringing some: reload what was read once at start. On a newly
              // joined device, the readers only arrive with the first cycle,
              // after the household was loaded.
              onLocalDataMayHaveChanged: () {
                unawaited(householdProvider.load());
                bookRefreshNotifier.refresh();
              },
            );
            // Another device of the account can ask this one to pull over the
            // local network: nobody taps here, so the engine says when it did.
            if (useFfi) provider.listenToLanPulls();
            return provider;
          },
        ),
        // Automatic account-sync triggers (periodic + on-resume). Eager
        // (`lazy: false`) so it boots with the app; it probes the build
        // capability and stays fully inert on default builds. FFI mode only.
        Provider<AccountSyncScheduler>(
          lazy: false,
          create: (ctx) {
            final accountProvider = ctx.read<AccountSyncProvider>();
            final scheduler = AccountSyncScheduler.production(
              capable: accountProvider.accountSyncCapable,
              runSync: accountProvider.autoSyncTick,
              refreshStatus: accountProvider.refreshStatus,
            );
            if (useFfi) unawaited(scheduler.initialize());
            return scheduler;
          },
          dispose: (_, s) => s.dispose(),
        ),
        ChangeNotifierProvider<HubDirectoryProvider>(
          create: (_) =>
              hubDirectory = HubDirectoryProvider(apiService: apiService)
                // A hub borrow request was accepted and its loan recorded
                // (ADR-078): the book lists show it at once.
                ..onLoanRecorded = bookRefreshNotifier.refresh
                ..loadHubEnabled()
                ..loadContactInfo()
                ..loadCustomFollowNames()
                ..loadKnownFollowNames(),
        ),
        Provider<CoverEnrichmentCoordinator>.value(value: coverEnrichment),
        ChangeNotifierProvider<FlashMessageProvider>(
          create: (_) => FlashMessageProvider(),
        ),
        ChangeNotifierProvider<UpdateCheckProvider>(
          create: (_) => UpdateCheckProvider(),
        ),
        ChangeNotifierProvider<AppRatingProvider>(
          create: (_) => AppRatingProvider(),
        ),
        // Readers of the account (FFI only; the load leaves the list empty
        // elsewhere). Loaded at start so the "pick your reader" flash can
        // show on a device the other devices' readers reached first.
        ChangeNotifierProvider<HouseholdProvider>.value(
          value: householdProvider,
        ),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider()..init(),
        ),
        ChangeNotifierProvider<SortPreferenceProvider>(
          create: (_) => SortPreferenceProvider()..load(),
        ),
        ChangeNotifierProvider<OwnershipPreferenceProvider>(
          create: (_) => OwnershipPreferenceProvider()..load(),
        ),
        // Shared by the settings list and the section pages stacked on it.
        ChangeNotifierProvider<SettingsData>(create: (_) => SettingsData()),
      ],
      child: const AppRouter(),
    );

    return app;
  }
}

class AppRouter extends StatefulWidget {
  const AppRouter({super.key});

  @override
  State<AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends State<AppRouter> with WidgetsBindingObserver {
  late final GoRouter _router;
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  String? _lastHandledDeepLink;
  Timer? _deepLinkTimer;
  Timer? _discoveryWarmUpTimer;
  // Lets us reach a Navigator-aware context from this state, which lives
  // above MaterialApp.router (e.g. to show the identity recovery dialog).
  final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    // Hub catalog: auto-register + push at startup (post-frame to avoid
    // notifyListeners during build)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HubDirectoryProvider>().initAndSyncCatalog();
      _maybeShowIdentityRecovery();
      _scheduleDiscoveryWarmUp();
    });

    _router = GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/books',
      refreshListenable: themeProvider,
      errorBuilder: (context, state) {
        debugPrint(
          'GoRouter error: no route for uri=${state.uri} path=${state.uri.path} scheme=${state.uri.scheme} host=${state.uri.host} query=${state.uri.query}',
        );
        return const PageNotFoundScreen();
      },
      redirect: (context, state) async {
        // Handle custom scheme deep links (bibliogenius://invite?d=...).
        // On cold start, GoRouter receives the custom scheme URL as the
        // initial route. Since the path is empty (host=invite, path=""),
        // no route matches and the error page shows. Intercept here and
        // redirect to the proper /invite path with the query parameter.
        if (state.uri.scheme == 'bibliogenius' && state.uri.host == 'invite') {
          final d = state.uri.queryParameters['d'];
          debugPrint(
            'GoRouter redirect: intercepted custom scheme invite (d=${d != null ? "present" : "missing"})',
          );
          if (d != null) return '/invite?d=$d';
          return '/books';
        }
        // Fallback: GoRouter may strip the scheme, leaving empty path + d param
        if (state.uri.path.isEmpty &&
            state.uri.queryParameters.containsKey('d')) {
          return '/invite?d=${state.uri.queryParameters['d']}';
        }

        final isOnboardingRoute = state.uri.path == '/onboarding';
        final isLoginRoute = state.uri.path == '/login';
        final isInviteRoute = state.uri.path == '/invite';
        final authService = Provider.of<AuthService>(context, listen: false);

        // One-time cleanup of the removed local app-lock password hash.
        if (!_legacyPasswordPurged) {
          _legacyPasswordPurged = true;
          try {
            await authService.purgeLegacyLocalPassword();
          } catch (_) {
            // Secure storage may be unavailable; the stale key is harmless.
          }
        }

        // Never redirect away from invite screen
        if (isInviteRoute) return null;

        try {
          // Auto-init if setup not complete (e.g., after resetSetup)
          if (!themeProvider.isSetupComplete) {
            await themeProvider.initializeDefaults();
            // Re-apply device name (resetSetup clears libraryNameCustomized)
            if (!themeProvider.libraryNameCustomized) {
              try {
                final deviceName = await _getDeviceName();
                if (deviceName != null && deviceName.isNotEmpty) {
                  await themeProvider.setLibraryName(
                    themeProvider.buildDefaultLibraryName(
                      deviceName: deviceName,
                    ),
                  );
                }
              } catch (e) {
                debugPrint('Redirect device name fallback: $e');
              }
            }
            await authService.saveUsername('admin');
            await authService.saveToken(
              'local-auto-token-${DateTime.now().millisecondsSinceEpoch}',
            );
            debugPrint('✅ Redirect: auto-initialized and logged in');
          }

          // Auth check
          var isLoggedIn = await authService.isLoggedIn();

          if (!isLoggedIn) {
            // Perform auto-login for a seamless local experience
            await authService.saveUsername('admin');
            await authService.saveToken(
              'local-auto-token-${DateTime.now().millisecondsSinceEpoch}',
            );
            isLoggedIn = true;
            debugPrint('✅ Redirect: auto-logged in');
          }

          // Logged in user trying to access login
          if (isLoggedIn && isLoginRoute) {
            return '/books';
          }

          // Onboarding check (only if logged in)
          if (isLoggedIn && state.uri.path == '/books') {
            final hasSeenTour = await WizardService.hasSeenOnboardingTour();
            if (!hasSeenTour) return '/onboarding';
          }
        } catch (e) {
          // Secure storage unavailable (e.g., missing keyring on Linux,
          // or Android Keystore wiped after reinstall with backup restore)
          debugPrint(
            '⚠️ Redirect: secure storage error ($e), performing auto-login',
          );
          try {
            await authService.saveUsername('admin');
            await authService.saveToken(
              'local-auto-token-${DateTime.now().millisecondsSinceEpoch}',
            );
            debugPrint('✅ Redirect: recovery auto-login succeeded');
          } catch (e2) {
            debugPrint('⚠️ Redirect: recovery auto-login also failed ($e2)');
          }
          if (isLoginRoute) return null;
          return '/books';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingTourScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/shelves-management',
          pageBuilder: (context, state) => MaterialPage<void>(
            key: state.pageKey,
            fullscreenDialog: true,
            child: const OrganizeShelvesScreen(),
          ),
        ),
        GoRoute(
          path: '/invite',
          builder: (context, state) {
            var payload = state.extra as Map<String, dynamic>?;
            // Also decode d= query parameter (from GoRouter redirect on cold
            // start via custom scheme, or from long-format invite URL).
            if (payload == null) {
              final d = state.uri.queryParameters['d'];
              if (d != null) {
                try {
                  final decoded = base64Url.decode(base64Url.normalize(d));
                  final jsonStr = utf8.decode(decoded);
                  final raw = jsonDecode(jsonStr) as Map<String, dynamic>;
                  payload = normalizeInvitePayload(raw);
                } catch (e) {
                  debugPrint('Invite query param decode error: $e');
                }
              }
            }
            if (payload == null) return const LibraryScreen(initialIndex: 0);
            return InviteAcceptanceScreen(payload: payload);
          },
        ),
        // Top-level (root navigator) so it opens full-screen: mobile_scanner's
        // macOS camera texture renders blank inside the shell's nested
        // navigator. Must NOT live under the ShellRoute for the same reason.
        GoRoute(
          path: '/scan-qr',
          builder: (context, state) => const ScanQrScreen(),
        ),
        // Duplicate merge (ADR-070): the repair for a library that joined an
        // account from a device that already held its own copies.
        //
        // Top-level (root navigator), and it MUST stay here: it is opened from
        // /account-sync, which is itself top-level. go_router derives a page's
        // key from the route object (`match.dart`: ValueKey(route.hashCode)),
        // so pushing a route nested under the ShellRoute from outside that
        // shell re-enters it while a shell page is already on the stack, and
        // the root Navigator then holds two pages with the same key
        // (!keyReservation.contains(key)). The screen carries its own AppBar
        // and wants no bottom nav, so it loses nothing by living out here.
        GoRoute(
          path: '/duplicate-books',
          builder: (context, state) => const DuplicateBooksScreen(),
        ),
        // Multi-device account sync. Top-level (root navigator)
        // so the pairing scan child renders the macOS camera texture correctly,
        // like /scan-qr above. Child screens are added as each slice ships.
        GoRoute(
          path: '/account-sync',
          // `intent=share` marks arrival through the "Partager l'accès"
          // entry: same screen, but the title and caption acknowledge the
          // share intent.
          builder: (context, state) => AccountSyncScreen(
            shareIntent: state.uri.queryParameters['intent'] == 'share',
          ),
          routes: [
            GoRoute(
              path: 'create',
              builder: (context, state) => const AccountSignupScreen(),
            ),
            GoRoute(
              path: 'join',
              builder: (context, state) {
                final extra = state.extra as Map<String, dynamic>?;
                return AccountJoinScreen(
                  initialEmail: extra?['email'] as String?,
                );
              },
            ),
            // Passphrase change from a signed-in device (ADR-042 lot B).
            GoRoute(
              path: 'change-passphrase',
              builder: (context, state) =>
                  const AccountChangePassphraseScreen(),
            ),
            // Authorizer role (this device is signed in, adding another).
            GoRoute(
              path: 'add-device',
              builder: (context, state) => const AccountAddDeviceScreen(
                role: AccountPairingRole.authorizer,
              ),
            ),
            // New-device role (this device is signed out, joining via pairing).
            GoRoute(
              path: 'pair',
              builder: (context, state) => const AccountAddDeviceScreen(
                role: AccountPairingRole.newDevice,
              ),
            ),
            // Pairing scanner. Child of /account-sync (root navigator) so the
            // macOS camera texture renders, like /scan-qr.
            GoRoute(
              path: 'scan',
              builder: (context, state) {
                final extra = state.extra as Map<String, dynamic>? ?? const {};
                return AccountScanQrScreen(
                  title: (extra['title'] as String?) ?? '',
                  instruction: (extra['instruction'] as String?) ?? '',
                  expectedToken: (extra['token'] as String?) ?? '',
                );
              },
            ),
          ],
        ),
        ShellRoute(
          builder: (context, state, child) {
            return ScaffoldWithNav(child: child);
          },
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (context, state) {
                final tab =
                    int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0;
                return DashboardScreen(initialTab: tab);
              },
            ),
            GoRoute(
              path: '/games',
              redirect: (context, state) {
                final themeProvider = Provider.of<ThemeProvider>(
                  context,
                  listen: false,
                );
                if (!themeProvider.gamesEnabled) return '/dashboard';
                return null;
              },
              builder: (context, state) => const GamesHubScreen(),
            ),
            GoRoute(
              path: '/memory-game',
              redirect: (context, state) {
                final themeProvider = Provider.of<ThemeProvider>(
                  context,
                  listen: false,
                );
                if (!themeProvider.memoryGameEnabled) return '/games';
                return null;
              },
              builder: (context, state) => const MemoryGameScreen(),
            ),
            GoRoute(
              path: '/sliding-puzzle',
              redirect: (context, state) {
                final themeProvider = Provider.of<ThemeProvider>(
                  context,
                  listen: false,
                );
                if (!themeProvider.slidingPuzzleEnabled) return '/games';
                return null;
              },
              builder: (context, state) => const SlidingPuzzleScreen(),
            ),
            GoRoute(
              path: '/hangman',
              redirect: (context, state) {
                final themeProvider = Provider.of<ThemeProvider>(
                  context,
                  listen: false,
                );
                if (!themeProvider.hangmanEnabled) return '/games';
                return null;
              },
              builder: (context, state) => const HangmanScreen(),
            ),
            GoRoute(
              path: '/operation-log',
              redirect: (context, state) {
                final tp = Provider.of<ThemeProvider>(context, listen: false);
                if (!tp.operationLogViewerEnabled) return '/settings';
                return null;
              },
              builder: (context, state) => const OperationLogScreen(),
            ),
            GoRoute(
              path: '/library-completeness',
              builder: (context, state) => const MetadataFillScreen(),
            ),
            GoRoute(
              path: '/peer-view',
              builder: (context, state) => const PeerViewScreen(),
            ),
            // Full ranked list behind the dashboard "Suggestions for you"
            // digest (ADR-059 follow-up).
            GoRoute(
              path: '/recommendations',
              builder: (context, state) => const RecommendationsScreen(),
            ),
            // One author: their books on the shelf, then their unowned
            // works from the discovery author lane (ADR-061). The path
            // param is the display name, percent-encoded by the caller;
            // author identity is string-keyed in v1.
            GoRoute(
              path: '/authors/:name',
              builder: (context, state) =>
                  AuthorScreen(authorName: state.pathParameters['name'] ?? ''),
            ),
            // One publisher: the library's own books from it, opened from
            // the book page. Same string-keyed identity as the author page.
            GoRoute(
              path: '/publishers/:name',
              builder: (context, state) => PublisherScreen(
                publisherName: state.pathParameters['name'] ?? '',
              ),
            ),
            GoRoute(
              path: '/books',
              pageBuilder: (context, state) =>
                  NoTransitionPage(child: LibraryScreen(initialIndex: 0)),
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (context, state) {
                    final extra = state.extra as Map<String, dynamic>?;
                    final queryParams = state.uri.queryParameters;

                    final isbn = extra?['isbn'] ?? queryParams['isbn'];

                    final collectionIdStr =
                        extra?['collectionId']?.toString() ??
                        queryParams['collectionId'];
                    final preSelectedCollectionId = collectionIdStr;

                    final preSelectedShelfId =
                        extra?['shelfId'] ?? queryParams['shelfId'];
                    final preSelectedShelfName =
                        extra?['shelfName'] ?? queryParams['shelfName'];
                    final preSelectedCollectionName =
                        extra?['collectionName'] ??
                        queryParams['collectionName'];

                    return AddBookScreen(
                      isbn: isbn,
                      preSelectedCollectionId: preSelectedCollectionId,
                      preSelectedCollectionName: preSelectedCollectionName,
                      preSelectedShelfId: preSelectedShelfId,
                      preSelectedShelfName: preSelectedShelfName,
                    );
                  },
                ),
                GoRoute(
                  path: ':id',
                  builder: (context, state) {
                    // The route param is the book uuid (cross-device identity).
                    final bookRef = state.pathParameters['id'] ?? '';
                    final extra = state.extra;
                    // Opened from a list: the page steps through it.
                    if (extra is BookSequence) {
                      return BookBrowserScreen(sequence: extra);
                    }
                    Book? book;
                    if (state.extra is Book) {
                      book = state.extra as Book;
                    } else if (state.extra is Map<String, dynamic>) {
                      book = Book.fromJson(state.extra as Map<String, dynamic>);
                    }
                    return BookDetailsScreen(bookId: bookRef, book: book);
                  },
                ),
                GoRoute(
                  path: ':id/edit',
                  builder: (context, state) {
                    Book? book;
                    if (state.extra is Book) {
                      book = state.extra as Book;
                    } else if (state.extra is Map<String, dynamic>) {
                      book = Book.fromJson(state.extra as Map<String, dynamic>);
                    }
                    /* WARNING: EditBookScreen currently REQUIRES a Book object. 
                       If deep linking support is needed here, EditBookScreen must also be refactored 
                       to fetch by ID, similar to BookDetailsScreen. 
                       For now, this remains a risk if navigated to directly without extra. */
                    if (book == null) {
                      // Fallback or error screen could be returned here ideally
                      // For now we assume typical navigation flow or let it throw/show error
                      // But to prevent hard crash let's redirect or show details if possible?
                      // Actually EditBookScreen constructor requires 'book'.
                      throw Exception(
                        'Direct navigation to edit not fully supported without object properly passed yet. Please go via details.',
                      );
                    }
                    return EditBookScreen(book: book);
                  },
                ),
                GoRoute(
                  path: ':id/notes',
                  builder: (context, state) {
                    final extra = state.extra as Map<String, dynamic>?;
                    final bookTitle = extra?['bookTitle'] as String? ?? '';
                    final bookAuthor = extra?['bookAuthor'] as String?;
                    // Notes are a book-scoped sub-resource keyed by the book uuid
                    // (the route param).
                    final bookUuid = state.pathParameters['id'] ?? '';
                    return BookNotesScreen(
                      bookId: bookUuid,
                      bookTitle: bookTitle,
                      bookAuthor: bookAuthor,
                    );
                  },
                ),
                GoRoute(
                  path: ':id/copies',
                  builder: (context, state) {
                    final extra = state.extra as Map<String, dynamic>?;
                    final bookTitle = extra?['bookTitle'] as String? ?? '';
                    // Copies are a book-scoped sub-resource keyed by the book uuid
                    // (the route param).
                    final bookUuid = state.pathParameters['id'] ?? '';
                    return BookCopiesScreen(
                      bookId: bookUuid,
                      bookTitle: bookTitle,
                    );
                  },
                ),
              ],
            ),
            // External search - inside ShellRoute for hamburger menu access
            GoRoute(
              path: '/search/external',
              builder: (context, state) => const ExternalSearchScreen(),
            ),
            GoRoute(
              path: '/network',
              redirect: (context, state) {
                // Loans tabs moved to /requests
                final tab = state.uri.queryParameters['tab'];
                if (tab == 'lent' || tab == 'borrowed') {
                  return '/requests?tab=$tab';
                }
                return null;
              },
              builder: (context, state) {
                final tab = state.uri.queryParameters['tab'];
                final initialIndex = tab == 'discover' ? 1 : 0;
                return NetworkScreen(initialIndex: initialIndex);
              },
              routes: [
                GoRoute(
                  path: 'contact/:id',
                  builder: (context, state) {
                    final contact = state.extra as Contact?;
                    if (contact != null) {
                      return ContactDetailsScreen(contact: contact);
                    }
                    return const NetworkScreen();
                  },
                ),
              ],
            ),
            GoRoute(
              path: '/contacts',
              redirect: (context, state) {
                if (state.uri.path == '/contacts') {
                  return '/network';
                }
                return null;
              },
              builder: (context, state) => const NetworkScreen(),
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (context, state) => const AddContactScreen(),
                ),
                GoRoute(
                  path: ':id',
                  builder: (context, state) {
                    final contact = state.extra as Contact?;
                    if (contact != null) {
                      return ContactDetailsScreen(contact: contact);
                    }
                    return const NetworkScreen();
                  },
                ),
              ],
            ),
            GoRoute(
              path: '/scan',
              builder: (context, state) {
                // Safely cast extra to Map
                final extra = state.extra is Map ? state.extra as Map : null;

                // Support batch mode with pre-selected destination
                final shelfId =
                    extra?['shelfId'] as String? ??
                    state.uri.queryParameters['shelfId'];
                final shelfName =
                    extra?['shelfName'] as String? ??
                    state.uri.queryParameters['shelfName'];

                // Handle collectionId (String)
                String? collectionId;
                if (extra != null && extra.containsKey('collectionId')) {
                  collectionId = extra['collectionId']?.toString();
                } else {
                  collectionId = state.uri.queryParameters['collectionId'];
                }

                final collectionName =
                    extra?['collectionName'] as String? ??
                    state.uri.queryParameters['collectionName'];

                // Batch mode check
                bool batch = false;
                if (extra != null && extra.containsKey('batch')) {
                  batch = extra['batch'] == true;
                } else {
                  batch = state.uri.queryParameters['batch'] == 'true';
                }

                return ScanScreen(
                  preSelectedShelfId: shelfId,
                  preSelectedShelfName: shelfName,
                  preSelectedCollectionId: collectionId,
                  preSelectedCollectionName: collectionName,
                  batchMode: batch,
                );
              },
            ),
            GoRoute(path: '/p2p', redirect: (context, state) => '/network'),
            GoRoute(
              path: '/requests',
              builder: (context, state) {
                final tab = state.uri.queryParameters['tab'];
                final status = state.uri.queryParameters['status'];
                final sub = state.uri.queryParameters['sub'];
                return LoansScreen(
                  isTabView: false,
                  initialTab: tab,
                  initialStatusFilter: status,
                  initialSubTab: sub,
                );
              },
            ),
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
            GoRoute(
              path: '/peers',
              builder: (context, state) =>
                  const NetworkScreen(initialIndex: 0), // Fallback to network
              routes: [
                GoRoute(
                  path: ':id/books',
                  builder: (context, state) {
                    final peer = state.extra as Map<String, dynamic>;
                    return PeerBookListScreen(
                      peerId: peer['id'],
                      peerName: peer['name'],
                      peerUrl: peer['url'],
                      hasRelayCredentials:
                          peer['hasRelayCredentials'] as bool? ?? false,
                      nodeId: peer['nodeId'] as String?,
                      caption: peer['caption'] as String?,
                      initialSearch: peer['initialSearch'] as String?,
                    );
                  },
                ),
                GoRoute(
                  path: ':id/details',
                  builder: (context, state) {
                    final relation = state.extra as LibraryRelation;
                    return PeerDetailScreen(relation: relation);
                  },
                ),
                GoRoute(
                  path: 'search',
                  builder: (context, state) => const SearchPeerScreen(),
                ),
              ],
            ),
            GoRoute(
              path: '/statistics',
              builder: (context, state) => const StatisticsScreen(),
            ),
            GoRoute(
              path: '/settings',
              builder: (context, state) => SettingsScreen(
                initialFocus: state.uri.queryParameters['focus'],
              ),
              routes: [
                GoRoute(
                  path: 'migration-wizard',
                  builder: (context, state) => const MigrationWizardScreen(),
                ),
                // After migration-wizard, which it would otherwise match.
                settingsSectionRoute,
              ],
            ),
            GoRoute(
              path: '/directory',
              redirect: (context, state) {
                // DirectoryScreen absorbed into NetworkScreen Discover tab
                if (state.uri.path == '/directory') {
                  return '/network?tab=discover';
                }
                return null;
              },
              builder: (context, state) => const NetworkScreen(initialIndex: 1),
              routes: [
                GoRoute(
                  path: ':nodeId',
                  builder: (context, state) {
                    final nodeId = Uri.decodeComponent(
                      state.pathParameters['nodeId'] ?? '',
                    );
                    return LibraryCatalogScreen(nodeId: nodeId);
                  },
                ),
              ],
            ),
            GoRoute(
              path: '/notifications',
              builder: (context, state) => const NotificationsScreen(),
            ),
            GoRoute(
              path: '/help',
              builder: (context, state) {
                final topicId = state.uri.queryParameters['topic'];
                return HelpScreen(initialTopicId: topicId);
              },
            ),
            GoRoute(
              path: '/animations-test',
              builder: (context, state) => const AnimationsTestScreen(),
            ),
            GoRoute(
              path: '/shelves',
              pageBuilder: (context, state) => NoTransitionPage(
                child: LibraryScreen.forShelvesUri(state.uri),
              ),
            ),
            GoRoute(
              path: '/feedback',
              builder: (context, state) => const FeedbackScreen(),
            ),
            GoRoute(
              path: '/collections',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: LibraryScreen(initialIndex: 2)),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) {
                    final collection = state.extra as Collection;
                    return CollectionDetailScreen(collection: collection);
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );

    // Expose the router so ReleaseErrorScreen's "Réessayer" button can
    // reach it from outside the widget tree.
    _globalRouter = _router;

    _initDeepLinks();
    _registerFlashMessages();
  }

  /// Surface the blocking identity recovery dialog if startup detected a
  /// `DecryptionFailed` error. Consumes the pending request so a hot-reload
  /// or rebuild does not re-trigger it.
  void _maybeShowIdentityRecovery() {
    final pendingUuid = _pendingIdentityRecoveryUuid;
    if (pendingUuid == null) return;
    _pendingIdentityRecoveryUuid = null;

    final navCtx = _rootNavigatorKey.currentContext;
    if (navCtx == null) {
      debugPrint(
        'Identity recovery: navigator not yet mounted, skipping dialog',
      );
      return;
    }
    IdentityRecoveryDialog.show(context: navCtx, libraryUuid: pendingUuid);
  }

  /// Ignite the discovery warm-up once per app session (ADR-061 A5).
  ///
  /// The app opens on the book list, and the dashboard section used to be
  /// the only thing that ever triggered a sweep, so a reader who never
  /// visited the dashboard never got a book-page series card. The provider
  /// owns every gate; this only decides WHEN to knock.
  ///
  /// Deferred rather than immediate: the FFI backend is already initialized
  /// by here (`initializePlatform()` is awaited before `runApp`), so the
  /// delay is purely about keeping a full library pass and a few hub calls
  /// off the first seconds of the app.
  void _scheduleDiscoveryWarmUp() {
    _discoveryWarmUpTimer?.cancel();
    _discoveryWarmUpTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      final theme = context.read<ThemeProvider>();
      final langs = theme.userLanguages;
      // Fire and forget: the provider never throws toward the UI, and a
      // failure simply means no external cards this session.
      unawaited(
        context.read<RecommendationProvider>().warmUpAtStartup(
          langs: langs,
          readerLanguages: resolveReaderLanguages(
            theme.locale.languageCode,
            langs,
          ),
        ),
      );
    });
  }

  void _registerFlashMessages() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final flashProvider = Provider.of<FlashMessageProvider>(
        context,
        listen: false,
      );

      // The update question goes first: while it waits for an answer, the
      // two welcome banners below stay out, so they never pile up with it.
      bool updateQuestionPending(BuildContext ctx) =>
          !flashProvider.isDismissed(kUpdateCheckAskFlashKey) &&
          ctx.select<UpdateCheckProvider, bool>((updates) => updates.shouldAsk);

      // Flash A: Inline library name editor
      // Only shown after the user has added at least one book
      flashProvider.register(
        FlashMessageDefinition(
          key: 'flash_customize_library_name',
          textKey: 'flash_customize_library_name',
          icon: Icons.edit_outlined,
          fullWidthContent: true,
          condition: (ctx) {
            if (!flashProvider.hasBooks) return false;
            if (updateQuestionPending(ctx)) return false;
            final tp = Provider.of<ThemeProvider>(ctx, listen: false);
            return !tp.libraryNameCustomized;
          },
          excludedRoutes: ['/settings', '/onboarding', '/profile'],
          contentBuilder: (ctx, dismiss) =>
              _FlashLibraryNameEditor(onDismiss: dismiss),
        ),
      );

      // Flash B: Inline preset selector chips
      // Only shown after Flash A (library name) has been dismissed or completed
      flashProvider.register(
        FlashMessageDefinition(
          key: 'flash_discover_presets',
          textKey: 'flash_discover_presets',
          icon: Icons.tune,
          fullWidthContent: true,
          condition: (ctx) {
            if (!flashProvider.hasBooks) return false;
            if (updateQuestionPending(ctx)) return false;
            // Show when Flash A is done: either explicitly dismissed,
            // or its purpose already fulfilled (name was customized externally)
            if (flashProvider.isDismissed('flash_customize_library_name')) {
              return true;
            }
            final tp = Provider.of<ThemeProvider>(ctx, listen: false);
            return tp.libraryNameCustomized;
          },
          excludedRoutes: ['/settings', '/onboarding', '/profile'],
          contentBuilder: (ctx, dismiss) =>
              _FlashPresetSelector(onDismiss: dismiss),
        ),
      );

      // Readers exist on the account (created on another device) and this
      // device still shows the shared state: invite to pick one. The
      // condition reads the provider with listen so the bar follows the
      // readers as they load. Session-only dismissal: the choice stays open.
      flashProvider.register(
        FlashMessageDefinition(
          key: 'flash_household_pick_reader',
          textKey: 'household_pick_reader_banner',
          actionTextKey: 'household_pick_reader_action',
          actionRoute: '/account-sync',
          icon: Icons.people_outline,
          persistDismissal: false,
          condition: (ctx) =>
              Provider.of<HouseholdProvider>(ctx).needsReaderChoice,
          excludedRoutes: ['/account-sync', '/onboarding'],
        ),
      );

      // A restore signed this device out of its account, then closed the
      // app: say so on the way back in, with the door to join again. Owed
      // until the device joins an account or the user closes the notice.
      final accountSync = Provider.of<AccountSyncProvider>(
        context,
        listen: false,
      );
      accountSync.addListener(() {
        if (accountSync.signedIn) unawaited(RestoreSignOutNotice.clear());
      });
      flashProvider.register(
        FlashMessageDefinition(
          key: RestoreSignOutNotice.flashKey,
          textKey: 'restore_signed_out_banner',
          actionTextKey: 'restore_signed_out_banner_action',
          actionRoute: '/account-sync',
          icon: Icons.cloud_off_outlined,
          condition: (ctx) =>
              RestoreSignOutNotice.pending &&
              !Provider.of<AccountSyncProvider>(ctx).signedIn,
          excludedRoutes: ['/account-sync', '/onboarding'],
          onDismissed: () => unawaited(RestoreSignOutNotice.clear()),
        ),
      );

      // Diagnostic: a foreign application holds the usual port, so the embedded
      // server slid to the next free one. Peers keep contacting the usual port,
      // where that application answers in our place, so direct reachability is
      // silently broken. Session-only dismissal: the warning must resurface on
      // the next launch if the conflict persists.
      //
      // Deliberately narrow. The app used to accuse "another application" of
      // holding a port it was squatting itself: on Android the activity is
      // destroyed without the process dying, so reopening the app replayed
      // start_server against its own live listener and slid to 8001. That is
      // fixed in the backend (the listener is reused); the two conditions below
      // keep the message honest anyway. A conflict is only shown when the
      // occupant answered as something other than a BiblioGenius backend, and
      // when a network feature is on: with discovery and remote reachability
      // both off, no other library was going to reach this one regardless, and
      // the warning would be pure noise. The diagnosis is logged either way.
      flashProvider.register(
        FlashMessageDefinition(
          key: 'flash_port_conflict',
          textKey: 'flash_port_conflict',
          icon: Icons.lan_outlined,
          persistDismissal: false,
          condition: (ctx) {
            if (!ApiService.shouldWarnAboutPortConflict) return false;
            final tp = Provider.of<ThemeProvider>(ctx, listen: false);
            return tp.networkDiscoveryEnabled || tp.remoteReachableEnabled;
          },
          excludedRoutes: ['/onboarding'],
        ),
      );

      // Diagnostic: the library looks like an import that lost its ISBN column
      // (ADR-071). Two signals are required, and the wording stays in the
      // conditional: a shelf typed in by hand without ISBNs must recognise
      // itself in the sentence and walk away, not be accused of a mistake.
      // Excluded from the completeness screen, which offers the same action in
      // its "no ISBN" strip.
      flashProvider.register(
        FlashMessageDefinition(
          key: 'flash_reimport_to_complete',
          textKey: 'flash_reimport_to_complete',
          icon: Icons.rule_folder_outlined,
          fullWidthContent: true,
          // listen: true on purpose: the signals load asynchronously, and the
          // flash bar only rebuilds for providers it depends on.
          condition: (ctx) =>
              Provider.of<MetadataFillProvider>(ctx).suggestsFailedImport,
          excludedRoutes: ['/onboarding', '/settings', '/library-completeness'],
          contentBuilder: (ctx, dismiss) => const _FlashReimportToComplete(),
        ),
      );

      // Told once, with nothing to do: an installation that already used
      // the network before the question existed is registered on the hub
      // without ever having been asked (ADR-073 D3). Never shown to one
      // that answered the dialog: it has read the same list.
      flashProvider.register(
        FlashMessageDefinition(
          key: kOnlineServicesNoticeFlashKey,
          textKey: 'online_reg_notice_title',
          icon: Icons.cloud_done_outlined,
          // Watched on purpose: the device is read after startup, and the
          // flash bar only rebuilds for providers it depends on.
          condition: (ctx) => ctx.select<HubDirectoryProvider, bool>(
            (hub) => hub.onlineServicesInferred,
          ),
          excludedRoutes: ['/onboarding'],
          contentBuilder: (ctx, dismiss) => const OnlineServicesNotice(),
        ),
      );

      // App updates. Asked once: nothing is fetched until the user says
      // yes, and the switch stays in the advanced settings either way.
      final updateCheck = Provider.of<UpdateCheckProvider>(
        context,
        listen: false,
      );
      flashProvider.register(
        FlashMessageDefinition(
          key: kUpdateCheckAskFlashKey,
          textKey: 'update_check_ask_title',
          icon: Icons.system_update_alt_outlined,
          // Watched on purpose: the choice is read after startup, and the
          // flash bar only rebuilds for providers it depends on.
          condition: (ctx) => ctx.select<UpdateCheckProvider, bool>(
            (updates) => updates.shouldAsk,
          ),
          excludedRoutes: ['/onboarding'],
          contentBuilder: (ctx, dismiss) => const UpdateCheckAsk(),
        ),
      );
      // Closing it is remembered by the provider, per announced version;
      // an unsupported version comes back at the next launch.
      flashProvider.register(
        FlashMessageDefinition(
          key: kUpdateAvailableFlashKey,
          textKey: 'update_available_text',
          icon: Icons.system_update_alt_outlined,
          persistDismissal: false,
          onDismissed: updateCheck.dismissNotice,
          condition: (ctx) => ctx.select<UpdateCheckProvider, bool>(
            (updates) => updates.noticeVisible,
          ),
          excludedRoutes: ['/onboarding'],
          contentBuilder: (ctx, dismiss) => const UpdateAvailableNotice(),
        ),
      );
      updateCheck.load().then((_) => updateCheck.checkIfDue());

      // Rating the app, offered once on Google Play installs after real
      // use. Both buttons close the card for good; the help screen keeps
      // the link. Nothing is sent: the button only opens the store page.
      flashProvider.register(
        FlashMessageDefinition(
          key: kRateAppFlashKey,
          textKey: 'flash_rate_app_text',
          icon: Icons.star_outline_rounded,
          // Watched on purpose: the install source and the library are read
          // after startup, and the flash bar only rebuilds for providers it
          // depends on.
          condition: (ctx) => ctx.select<AppRatingProvider, bool>(
            (rating) => rating.cardDue,
          ),
          excludedRoutes: ['/onboarding'],
          contentBuilder: (ctx, dismiss) => RateAppCard(dismiss: dismiss),
        ),
      );
      Provider.of<AppRatingProvider>(context, listen: false).load();

      // The notice is read first: its banner's condition looks at it.
      RestoreSignOutNotice.load().whenComplete(
        flashProvider.loadDismissedFlags,
      );

      // Both signals come from two local queries; loading them once here keeps
      // the banner out of every screen's build path.
      Provider.of<MetadataFillProvider>(
        context,
        listen: false,
      ).loadImportSignals();

      // Wire incoming peer detection to ephemeral flashes
      final pendingProvider = Provider.of<PendingPeersProvider>(
        context,
        listen: false,
      );
      final hubDirectory = Provider.of<HubDirectoryProvider>(
        context,
        listen: false,
      );
      pendingProvider.onNewPeerDetected = (peer) {
        final isPending = (peer['connection_status'] as String?) == 'pending';
        // First, so that nothing below can keep the covers from being
        // decided again for this peer (ADR-077 D5).
        hubDirectory.peerRowAppeared();
        flashProvider.addEphemeralPeer(
          EphemeralPeerFlash(
            peerId: peer['id'] as int,
            peerName: peer['name'] as String? ?? 'Unknown',
            peerUrl: peer['url'] as String?,
            nodeId: peer['library_uuid'] as String?,
            hasRelayCredentials:
                (peer['relay_url'] as String?)?.isNotEmpty == true &&
                (peer['mailbox_id'] as String?)?.isNotEmpty == true,
            connectedAt: DateTime.now(),
            isPending: isPending,
          ),
          showAccepted: hubDirectory.shouldInviteContactCard,
        );
      };
    });
  }

  void _initDeepLinks() {
    _appLinks = AppLinks();

    // app_links plugin (works on iOS/Android, not reliable on macOS)
    _appLinks.getInitialLink().then((uri) {
      debugPrint(
        'Deep link: getInitialLink returned ${describeLinkForLog(uri?.toString())}',
      );
      if (uri != null) _handleDeepLink(uri);
    });
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      debugPrint(
        'Deep link: uriLinkStream received ${describeLinkForLog(uri.toString())}',
      );
      _handleDeepLink(uri);
    });

    // macOS: AppDelegate stores URL in UserDefaults via Apple Event handler.
    // Poll periodically because app_links doesn't work on macOS debug
    // and didChangeAppLifecycleState doesn't fire reliably on window focus.
    if (Platform.isMacOS) {
      _checkPendingDeepLink();
      _deepLinkTimer = Timer.periodic(const Duration(seconds: 2), (_) {
        _checkPendingDeepLink();
      });
    }
  }

  Map<String, dynamic>? _parseInviteUri(Uri uri) {
    // Custom scheme: bibliogenius://invite?d=... (host=invite, path empty)
    // Hub HTTPS: https://<any-hub>/invite?d=... (path=/invite)
    final isInvite =
        (uri.scheme == 'bibliogenius' && uri.host == 'invite') ||
        (uri.path == '/invite' && uri.queryParameters.containsKey('d'));

    if (!isInvite) return null;

    final b64 = uri.queryParameters['d'];
    if (b64 == null) return null;

    try {
      final decoded = base64Url.decode(base64Url.normalize(b64));
      final jsonStr = utf8.decode(decoded);
      final raw = jsonDecode(jsonStr) as Map<String, dynamic>;
      return normalizeInvitePayload(raw);
    } catch (e) {
      debugPrint('Deep link decode error: $e');
      return null;
    }
  }

  Future<void> _checkPendingDeepLink() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final pendingLink = prefs.getString('pending_deep_link');
      if (pendingLink != null) {
        await prefs.remove('pending_deep_link');
        final uri = Uri.tryParse(pendingLink);
        if (uri != null) _handleDeepLink(uri);
      }
    } catch (_) {}
  }

  void _handleDeepLink(Uri uri) {
    debugPrint(
      'Deep link: _handleDeepLink called with ${describeLinkForLog(uri.toString())}',
    );
    // Dedup: avoid processing the same link twice
    final key = uri.toString();
    if (_lastHandledDeepLink == key) {
      debugPrint('Deep link: skipped (duplicate)');
      return;
    }
    _lastHandledDeepLink = key;

    final payload = _parseInviteUri(uri);
    if (payload == null) {
      debugPrint(
        'Deep link: _parseInviteUri returned null for ${describeLinkForLog(uri.toString())}',
      );
      return;
    }
    debugPrint('Deep link: parsed invite for "${payload['name']}"');

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _router.go('/invite', extra: payload);
      }
    });
  }

  @override
  void dispose() {
    _deepLinkTimer?.cancel();
    _discoveryWarmUpTimer?.cancel();
    _linkSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    if (identical(_globalRouter, _router)) {
      _globalRouter = null;
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When app resumes from background, check if embedded HTTP server is still running
    if (state == AppLifecycleState.resumed) {
      // Check server health asynchronously (don't block the UI)
      ApiService.ensureServerRunning().then((available) {
        if (!available) {
          debugPrint('Server unavailable after app resume');
        }
      });

      // An app left open for days still learns about an update (at most
      // one request a day, and only when the user allowed the check).
      try {
        context.read<UpdateCheckProvider>().checkIfDue();
      } catch (e) {
        debugPrint('Update check on resume skipped: $e');
      }

      // Push catalog to hub if books changed since last sync
      try {
        context.read<HubDirectoryProvider>().syncCatalogIfDirty();
      } catch (e) {
        debugPrint('Catalog sync on resume skipped: $e');
      }

      // A borrow request accepted while the app was in the background:
      // one read records its loan (ADR-078 D4). The provider sends nothing
      // for a library that is not registered or did not allow it.
      try {
        unawaited(
          context.read<HubDirectoryProvider>().refreshOutgoingBorrowRequests(),
        );
      } catch (e) {
        debugPrint('Borrow request refresh on resume skipped: $e');
      }
    } else if (state == AppLifecycleState.detached) {
      // App is detaching. The backend hook is deliberately inert: `detached` does
      // not mean the process is dying on Android (the activity can be destroyed
      // while the process and the Rust pool survive), so nothing here may retire
      // the database. Releasing cr-sqlite's state from here used to wedge every
      // later account-sync merge. The call is kept as the seam for a real backend
      // teardown, should one ever exist. Best-effort, never blocks teardown.
      frb.shutdownBackendFfi().catchError((Object e) {
        debugPrint('Backend detach hook failed: $e');
        return '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp.router(
      // Force complete widget tree rebuild when theme changes to avoid
      // TextStyle.lerp errors with AnimatedDefaultTextStyle during transitions
      key: ValueKey(themeProvider.themeStyle),
      // Window title set by macOS CFBundleName - empty here to avoid
      // VoiceOver reading "BiblioGenius" multiple times in the accessibility tree
      title: '',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.themeData,
      // Disable theme animation to prevent TextStyle.lerp errors when switching between
      // themes with different inherit values (e.g., Dark vs Default)
      themeAnimationDuration: Duration.zero,
      themeAnimationStyle: AnimationStyle.noAnimation,
      locale: themeProvider.locale,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: TranslationService.supportedLocales
          .map((code) => parseLocaleTag(code))
          .toList(),
      scrollBehavior: AppScrollBehavior(),
      builder: (context, child) {
        final appScale = Provider.of<ThemeProvider>(context).textScaleFactor;
        if (appScale == 1.0) return child!;
        final systemScale = MediaQuery.of(context).textScaler.scale(1.0);
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(appScale * systemScale)),
          child: child!,
        );
      },
      routerConfig: _router,
    );
  }
}

/// Inline library name editor for Flash A.
/// Shows a compact TextField pre-filled with the current name.
/// An "OK" button appears when the text differs from the current value.
/// Content of the "your import lost its ISBNs" flash: what was observed, then
/// the inference in the conditional, then the one action worth taking.
class _FlashReimportToComplete extends StatelessWidget {
  const _FlashReimportToComplete();

  @override
  Widget build(BuildContext context) {
    final count = context
        .watch<MetadataFillProvider>()
        .noIsbnCluster
        ?.count
        .toInt();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          TranslationService.translate(
            context,
            'flash_reimport_to_complete',
            params: {'count': '${count ?? 0}'},
          ),
          style: const TextStyle(fontSize: 13),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => ImportActions.completeFromFile(context),
            child: Text(
              TranslationService.translate(context, 'reimport_action'),
            ),
          ),
        ),
      ],
    );
  }
}

class _FlashLibraryNameEditor extends StatefulWidget {
  final VoidCallback onDismiss;
  const _FlashLibraryNameEditor({required this.onDismiss});

  @override
  State<_FlashLibraryNameEditor> createState() =>
      _FlashLibraryNameEditorState();
}

class _FlashLibraryNameEditorState extends State<_FlashLibraryNameEditor> {
  late final TextEditingController _controller;
  // Captured early so they remain valid during dispose.
  late final ThemeProvider _tp;
  HubDirectoryProvider? _hubProvider;
  ScaffoldMessengerState? _scaffoldMessenger;
  bool _dirty = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _tp = context.read<ThemeProvider>();
    try {
      _hubProvider = context.read<HubDirectoryProvider>();
    } catch (_) {}
    _controller = TextEditingController(text: _tp.libraryName);
    _controller.addListener(_onChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scaffoldMessenger = ScaffoldMessenger.maybeOf(context);
  }

  void _onChanged() {
    final dirty =
        _controller.text.trim() != _tp.libraryName &&
        _controller.text.trim().isNotEmpty;
    if (dirty != _dirty) {
      setState(() => _dirty = dirty);
    }
  }

  Future<void> _save({bool showFeedback = false}) async {
    if (_saved) return;
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    _saved = true;

    // Dismiss FIRST so the dismissed state is recorded immediately.
    // This ensures Flash B's condition is satisfied before any async
    // operation can trigger a rebuild that unmounts this widget.
    widget.onDismiss();

    // Background persistence (uses captured refs, safe after unmount).
    try {
      await _tp.setLibraryName(name);
      await _tp.markLibraryNameCustomized();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ffi_library_name', name);

      // Persist to Rust DB (retry once on fresh install)
      bool ffiOk = false;
      for (var attempt = 0; attempt < 2 && !ffiOk; attempt++) {
        try {
          await FfiService().updateLibraryName(name);
          ffiOk = true;
        } catch (e) {
          debugPrint(
            'FFI library name update attempt ${attempt + 1} failed: $e',
          );
          if (attempt == 0) {
            await Future.delayed(const Duration(milliseconds: 500));
          }
        }
      }
      if (!ffiOk) {
        debugPrint(
          'Library name saved to SharedPreferences but NOT to Rust DB',
        );
      }

      // Push the new name to the hub. syncDisplayName handles both cases:
      //  - config already loaded  -> direct UPDATE
      //  - config not yet hydrated -> ensureRegistered + UPDATE, or defer via
      //    a pending flag replayed on the next initAndSyncCatalog.
      if (_hubProvider != null) {
        try {
          await _hubProvider!.syncDisplayName(name);
        } catch (e) {
          debugPrint('Hub name update failed: $e');
        }
      }
    } catch (e) {
      debugPrint('Flash name save failed: $e');
    }

    if (showFeedback && _scaffoldMessenger != null) {
      _scaffoldMessenger!.showSnackBar(
        SnackBar(
          content: Text(
            TranslationService.translateByLocale(
              _tp.locale.languageCode,
              'flash_library_name_saved',
            ),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    // Auto-save if the user modified the name but didn't press Enter
    if (_dirty) {
      _save(showFeedback: true);
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.edit_outlined,
                size: 16,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                TranslationService.translate(
                  context,
                  'flash_customize_library_name',
                ),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 38,
          child: TextField(
            controller: _controller,
            maxLength: 30,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (_dirty) _save();
            },
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              counterText: '',
              isDense: true,
              filled: true,
              fillColor: isDark
                  ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
                  : colorScheme.surface,
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 10, right: 6),
                child: Icon(
                  Icons.auto_stories_outlined,
                  size: 18,
                  color: colorScheme.primary.withValues(alpha: 0.7),
                ),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 34,
                minHeight: 0,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 9,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: colorScheme.outline.withValues(alpha: 0.15),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: colorScheme.outline.withValues(alpha: 0.15),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: colorScheme.primary.withValues(alpha: 0.6),
                  width: 1.5,
                ),
              ),
              hintText: TranslationService.translate(
                context,
                'flash_library_name_hint',
              ),
              hintStyle: TextStyle(
                fontSize: 13,
                color: colorScheme.onSurface.withValues(alpha: 0.35),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Inline preset selector for Flash B.
/// Responsive: vertical list on mobile, horizontal cards on wide screens.
class _FlashPresetSelector extends StatelessWidget {
  final VoidCallback onDismiss;
  const _FlashPresetSelector({required this.onDismiss});

  static const _presets = [
    (key: 'reader', icon: Icons.auto_stories, color: Color(0xFF4CAF50)),
    (key: 'librarian', icon: Icons.account_balance, color: Color(0xFF5C6BC0)),
    (key: 'bookseller', icon: Icons.storefront, color: Color(0xFFFF8F00)),
  ];

  Future<void> _apply(BuildContext context, String key) async {
    final tp = context.read<ThemeProvider>();
    await tp.applyPreset(key);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(TranslationService.translate(context, 'preset_applied')),
      ),
    );
    onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          TranslationService.translate(context, 'flash_discover_presets'),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final useWideLayout = constraints.maxWidth > 400;
            if (useWideLayout) {
              return _buildHorizontalCards(context, colorScheme, isDark);
            }
            return _buildVerticalList(context, colorScheme, isDark);
          },
        ),
      ],
    );
  }

  /// Wide layout: 3 columns with icon + name + legend.
  Widget _buildHorizontalCards(
    BuildContext context,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    return Row(
      children: _presets.map((preset) {
        final label = TranslationService.translate(
          context,
          'preset_${preset.key}',
        );
        final legend = TranslationService.translate(
          context,
          'preset_${preset.key}_legend',
        );
        final accent = isDark
            ? Color.lerp(preset.color, Colors.white, 0.2)!
            : preset.color;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: preset.key != _presets.last.key ? 8 : 0,
            ),
            child: Material(
              color: accent.withValues(alpha: isDark ? 0.12 : 0.07),
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _apply(context, preset.key),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 8,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: isDark ? 0.2 : 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(preset.icon, size: 22, color: accent),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        legend,
                        style: TextStyle(
                          fontSize: 10,
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Mobile layout: vertical list with icon, name, and legend in a row.
  Widget _buildVerticalList(
    BuildContext context,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: _presets.map((preset) {
        final label = TranslationService.translate(
          context,
          'preset_${preset.key}',
        );
        final legend = TranslationService.translate(
          context,
          'preset_${preset.key}_legend',
        );
        final accent = isDark
            ? Color.lerp(preset.color, Colors.white, 0.2)!
            : preset.color;
        return Padding(
          padding: EdgeInsets.only(
            bottom: preset.key != _presets.last.key ? 6 : 0,
          ),
          child: Material(
            color: accent.withValues(alpha: isDark ? 0.12 : 0.07),
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _apply(context, preset.key),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: isDark ? 0.2 : 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(preset.icon, size: 20, color: accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            legend,
                            style: TextStyle(
                              fontSize: 11,
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.55,
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: colorScheme.onSurface.withValues(alpha: 0.3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
