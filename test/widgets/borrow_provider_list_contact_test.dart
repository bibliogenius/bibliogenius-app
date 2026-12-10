import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/models/contact_card.dart';
import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/auth_service.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/src/rust/api/frb.dart' show FrbWishlistProvider;
import 'package:bibliogenius/widgets/borrow_provider_list.dart';

/// ADR-067, amendment of 2026-09-29: the contact card is a library
/// attribute, so the lender rows offer Contact whether or not the directory
/// switch is on.
class _FakeApi extends ApiService {
  _FakeApi() : super(AuthService(), baseUrl: 'http://localhost:0');

  @override
  Future<Response> getOutgoingRequests() async => Response(
    requestOptions: RequestOptions(path: '/api/peers/requests/outgoing'),
    statusCode: 200,
    data: const [],
  );

  @override
  Future<Response> getIncomingRequests() async => Response(
    requestOptions: RequestOptions(path: '/api/peers/requests'),
    statusCode: 200,
    data: const [],
  );
}

/// Directory switch left off (the provider's default).
class _FakeHub extends HubDirectoryProvider {
  final Map<String, ContactCard> cards;
  _FakeHub(this.cards);

  @override
  Future<ContactCard?> loadContactCardFor(String nodeId) async => cards[nodeId];
}

const _isbn = '9782070541270';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TranslationService.setPoTranslationsForTest({
      'en': {'contact_cta': 'Contact', 'borrow': 'Borrow'},
    });
  });

  tearDown(() => TranslationService.setPoTranslationsForTest({}));

  Future<void> pump(WidgetTester tester, _FakeHub hub) async {
    expect(hub.isHubEnabled, isFalse);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ApiService>.value(value: _FakeApi()),
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<HubDirectoryProvider>.value(value: hub),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: BorrowProviderList(
              isbn: _isbn,
              bookTitle: 'Chamber of Secrets',
              providers: [
                FrbWishlistProvider(
                  isbn: _isbn,
                  peerId: 0,
                  nodeId: 'node-1',
                  sourceName: 'Mediatheque suivie',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('directory off: a lender with a card offers Contact, named', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      _FakeHub({'node-1': ContactCard.sanitized(email: 'a@b.co')}),
    );
    expect(find.text('Contact'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Contact : Mediatheque suivie'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('a card that opens no channel offers no Contact', (tester) async {
    await pump(
      tester,
      _FakeHub({'node-1': ContactCard.sanitized(note: 'Ask at the desk')}),
    );
    expect(find.text('Contact'), findsNothing);
  });
}
