import 'package:bezpiecznik/czat/answer/diacritics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('known words get Polish letters, case kept', () {
    expect(restoreDiacritics('Dzieki, ze mnie wysluchales'), 'Dzięki, ze mnie wysłuchałeś');
    expect(restoreDiacritics('nie chce mi sie zyc'), 'nie chcę mi się żyć');
    expect(restoreDiacritics('BRAK PRADU'), 'BRAK PRĄDU');
  });

  test('a message with any Polish letter is left as typed', () {
    expect(restoreDiacritics('Dzięki, sie'), 'Dzięki, sie');
  });
}
