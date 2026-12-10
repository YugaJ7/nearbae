import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/legal/domain/legal_document.dart';
import 'package:nearbae/features/legal/presentation/pages/legal_document_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _FakeAssetBundle extends CachingAssetBundle {
  new(this.assets);

  final Map<String, String> assets;

  @override
  Future<ByteData> load(String key) async {
    final value = assets[key];
    if (value == null) {
      throw FlutterError('Asset not found: $key');
    }
    final bytes = Uint8List.fromList(utf8.encode(value));
    return ByteData.sublistView(bytes);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final value = assets[key];
    if (value == null) {
      throw FlutterError('Asset not found: $key');
    }
    return value;
  }
}

const _samplePrivacyMarkdown = '''
---
title: Nearbae Privacy Policy
version: 1.0
effective_date: "10th December, 2026"
---

# Nearbae Privacy Policy

## 1. Data we collect

| Data | Purpose |
| --- | --- |
| **Email** | Account creation |
''';

Widget _wrapDocumentPage({
  required LegalDocument document,
  required AssetBundle bundle,
  ThemeData? theme,
}) {
  return MaterialApp(
    theme: theme ?? NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child!,
    ),
    home: LegalDocumentPage(document: document, bundle: bundle),
  );
}

void main() {
  testWidgets('renders title, version label, heading, and table cell', (
    tester,
  ) async {
    final bundle = _FakeAssetBundle({
      LegalDocument.privacy.assetPath: _samplePrivacyMarkdown,
    });

    await tester.pumpWidget(
      _wrapDocumentPage(document: LegalDocument.privacy, bundle: bundle),
    );
    await tester.pumpAndSettle();

    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(
      find.text('Version 1.0 · effective 10th December, 2026'),
      findsOneWidget,
    );
    expect(find.text('1. Data we collect'), findsOneWidget);
    expect(find.text('Account creation'), findsOneWidget);
    expect(find.text('Nearbae Privacy Policy'), findsNothing);
  });

  testWidgets('renders error StateScreen when asset fails to load', (
    tester,
  ) async {
    final bundle = _FakeAssetBundle(const {});

    await tester.pumpWidget(
      _wrapDocumentPage(document: LegalDocument.terms, bundle: bundle),
    );
    await tester.pumpAndSettle();

    expect(find.byType(StateScreen), findsOneWidget);
    expect(find.text('Terms & Conditions'), findsNWidgets(2));
  });

  for (final entry in <String, ThemeData>{
    'light': NbTheme.light(),
    'dark': NbTheme.dark(),
  }.entries) {
    testWidgets(
      'does not overflow at 360x640 with 1.3x text scale (${entry.key})',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final bundle = _FakeAssetBundle({
          LegalDocument.privacy.assetPath: _samplePrivacyMarkdown,
        });

        await tester.pumpWidget(
          _wrapDocumentPage(
            document: LegalDocument.privacy,
            bundle: bundle,
            theme: entry.value,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );
  }
}
