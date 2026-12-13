import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/legal/domain/legal_markdown.dart';
import 'package:nearbae/features/legal/presentation/cubit/legal_acceptance_cubit.dart';

void main() {
  test('LegalSpan hashCode matches for equal spans', () {
    const a = LegalSpan(
      text: 'Terms',
      bold: true,
      linkUrl: 'https://nearbae.app/terms',
    );
    const b = LegalSpan(
      text: 'Terms',
      bold: true,
      linkUrl: 'https://nearbae.app/terms',
    );
    const c = LegalSpan(text: 'Privacy');

    expect(a, equals(b));
    expect(a.hashCode, equals(b.hashCode));
    expect(a, isNot(equals(c)));
  });

  test('LegalAcceptanceState hashCode matches for equal states', () {
    const a = LegalAcceptanceState(ageConfirmed: true);
    const b = LegalAcceptanceState(ageConfirmed: true);
    const c = LegalAcceptanceState(ageConfirmed: true, termsAccepted: true);

    expect(a, equals(b));
    expect(a.hashCode, equals(b.hashCode));
    expect(a, isNot(equals(c)));
  });
}
