// Bağımsız QA test vektörleri (28.11.2026). Beklenenler Python ile ve
// resmî 2026 değerleriyle (GİB tarifesi, TÜİK) bağımsız hesaplandı.
// Bilgi amaçlıdır; yatırım tavsiyesi değildir.
import 'package:finans_motoru/src/core.dart';
import 'package:finans_motoru/src/fold.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tüketici kredisi: %3 aylık + KKDF %15 + BSMV %15, 12 ay', () {
    final l = loan(100000, 0.03, 12, taxRate: 0.30);
    expect(l.payment, closeTo(10593.4846, 1e-3)); // P·r/(1−(1+r)^−n), r = 0,039
    expect(l.rows.last.balance, 0);
    expect(l.total, closeTo(127121.82, 0.05));
  });

  test('taksitli alışveriş etkin aylık faiz (IRR)', () {
    expect(effectiveMonthlyRate(1000, 100, 12), closeTo(0.0292285, 1e-6));
    expect(effectiveMonthlyRate(1200, 100, 12), closeTo(0, 1e-6));
  });

  test('gelir vergisi 2026 (GVK 103)', () {
    expect(TaxTariff.wage2026.taxOn(500000), closeTo(97500, 1e-6));
    expect(TaxTariff.nonWage2026.taxOn(1200000), closeTo(302500, 1e-6));
    expect(TaxTariff.wage2026.taxOn(6000000), closeTo(1977500, 1e-6));
    expect(TaxTariff.wage2026.marginal(190000), 0.15);
    expect(TaxTariff.wage2026.marginal(190001), 0.20);
  });

  test('TÜFE çarpanı 2020→2025', () {
    // 1,3608 × 1,6427 × 1,6477 × 1,4438 × 1,3089
    expect(cpiFactor(2020, 2025), closeTo(6.96056, 1e-4));
    expect(cpiFactor(2025, 2020) * cpiFactor(2020, 2025), closeTo(1, 1e-12));
  });

  test('konut kredisi ve bileşik getiri', () {
    expect(mortgage(1000000, 0.025, 120).payment, closeTo(26361.793, 1e-3));
    expect(grow(10000, 0, 0.12, 12).finalValue, closeTo(11268.2503, 1e-3));
  });

  test('tutar okuma: TR/EN biçimleri, Arapça rakam', () {
    expect(parseCents('1.234,56'), 123456);
    expect(parseCents('1,234.56'), 123456);
    expect(parseCents('1.000'), 100000);
    expect(parseCents('12,5'), 1250);
    expect(parseCents('٣٫٥'), 350);
    expect(parseCents('-5'), isNull);
    expect(parseCents(''), isNull);
  });

  test('tutar biçimi: eksi sıfır yazılmaz', () {
    expect(fmtMoney(1234567.891, 'tr'), '1.234.567,89');
    expect(fmtMoney(1234.5, 'en'), '1,234.50');
    expect(fmtMoney(-0.004, 'tr'), '0,00');
    expect(fmtMoney(-12.5, 'tr'), '-12,50');
  });

  test('KDV, indirim, zekât', () {
    final (net, tax, gross) = vat(120, 20, included: true);
    expect(net, closeTo(100, 1e-9));
    expect(tax, closeTo(20, 1e-9));
    expect(gross, 120);
    expect(discounted(100, [20, 10]), closeTo(72, 1e-9));
    // Nisap 80,18 g: 4.000 ₺/g → 320.720 ₺; 400.000 ₺ net → 10.000 ₺ zekât.
    expect(zakat(cash: 400000, goldGrams: 0, goldPrice: 4000).due, closeTo(10000, 1e-9));
    expect(zakat(cash: 300000, goldGrams: 0, goldPrice: 4000).due, 0);
  });

  test('ürün listesi Türkçe alfabeyle sıralanır', () {
    final l = ['Şeker', 'Çay', 'Un', 'Ekmek', 'İncir', 'Ispanak', 'Zeytin'];
    l.sort((a, b) => compareText(a, b, 'tr'));
    expect(l, ['Çay', 'Ekmek', 'Ispanak', 'İncir', 'Şeker', 'Un', 'Zeytin']);
  });
}
