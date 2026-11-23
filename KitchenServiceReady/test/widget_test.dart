import 'package:flutter_test/flutter_test.dart';
import 'package:kitchen_service_ready/l10n/strings.dart';

void main() {
  test('strings exist in ru en hy', () {
    final locale = LocaleController(AppLang.ru);
    S.bind(locale);
    expect(S.t('app_title'), 'КУХНЯ');

    locale.setCode(AppLang.en);
    expect(S.t('app_title'), 'KITCHEN');

    locale.setCode(AppLang.hy);
    expect(S.t('app_title'), 'ԽՈՀԱՆՈՑ');
  });
}
