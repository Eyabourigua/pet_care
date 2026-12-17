import 'package:pet_care/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('refuse un email vide', () {
      expect(Validators.email(''), "L'adresse email est obligatoire.");
    });
    test('refuse un email mal formé', () {
      expect(Validators.email('eya@'), "L'adresse email n'est pas valide.");
    });
    test('accepte un email valide', () {
      expect(Validators.email('eya@exemple.com'), isNull);
    });
  });

  group('Validators.password', () {
    test('refuse un mot de passe trop court', () {
      expect(Validators.password('123'), contains('trop court'));
    });
    test('accepte 6 caractères', () {
      expect(Validators.password('123456'), isNull);
    });
  });

  test('confirmPassword détecte une différence', () {
    final v = Validators.confirmPassword(() => 'abcdef');
    expect(v('abcdeg'), 'Les mots de passe ne correspondent pas.');
    expect(v('abcdef'), isNull);
  });
}
