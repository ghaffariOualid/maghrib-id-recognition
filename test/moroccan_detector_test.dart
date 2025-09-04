import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_firebase_ml_kit/features/ktp_ocr/data/mapper/moroccan_detector.dart';

void main() {
  group('Moroccan ID Field Detection Tests', () {
    group('Nom Field Detection', () {
      test('should detect exact nom field labels', () {
        expect(checkNomField('nom'), true);
        expect(checkNomField('nom:'), true);
        expect(checkNomField('Nom'), true);
        expect(checkNomField('NOM'), true);
      });

      test('should detect nom field with OCR errors', () {
        expect(checkNomField('norn'), true);
        expect(checkNomField('norn:'), true);
        expect(checkNomField('noom'), true);
        expect(checkNomField('noin'), true);
        expect(checkNomField('n0m'), true); // OCR confuses 'o' with '0'
        expect(checkNomField('nqm'), true); // OCR confuses 'o' with 'q'
      });

      test('should not detect actual names as nom field', () {
        expect(checkNomField('MOHAMMED'), false);
        expect(checkNomField('HASSAN'), false);
        expect(checkNomField('BENALI'), false);
        expect(checkNomField('EL AMRANI'), false);
      });
    });

    group('Prénom Field Detection', () {
      test('should detect exact prénom field labels', () {
        expect(checkPrenomField('prénom'), true);
        expect(checkPrenomField('prenom'), true);
        expect(checkPrenomField('prénom:'), true);
        expect(checkPrenomField('prenom:'), true);
        expect(checkPrenomField('PRÉNOM'), true);
        expect(checkPrenomField('PRENOM'), true);
      });

      test('should detect prénom field with OCR errors', () {
        expect(checkPrenomField('prenorn'), true);
        expect(checkPrenomField('prénorn'), true);
        expect(checkPrenomField('prenon'), true);
        expect(checkPrenomField('pr6nom'), true); // OCR confuses 'é' with '6'
        expect(checkPrenomField('prénqm'), true); // OCR confuses 'o' with 'q'
      });

      test('should not detect actual names as prénom field', () {
        expect(checkPrenomField('AHMED'), false);
        expect(checkPrenomField('FATIMA'), false);
        expect(checkPrenomField('YOUSSEF'), false);
        expect(checkPrenomField('AICHA'), false);
      });
    });

    group('Date Field Detection', () {
      test('should detect exact date field labels', () {
        expect(checkDateNaissanceField('né'), true);
        expect(checkDateNaissanceField('ne'), true);
        expect(checkDateNaissanceField('né:'), true);
        expect(checkDateNaissanceField('date'), true);
        expect(checkDateNaissanceField('naissance'), true);
      });

      test('should detect date field with OCR errors', () {
        expect(checkDateNaissanceField('n6'), true); // OCR confuses 'é' with '6'
        expect(checkDateNaissanceField('n3'), true); // OCR confuses 'é' with '3'
        expect(checkDateNaissanceField('nê'), true); // OCR confuses 'é' with 'ê'
        expect(checkDateNaissanceField('d\'ate'), true); // OCR error for "date"
        expect(checkDateNaissanceField('oate'), true); // OCR error for "date"
      });
    });

    group('Name Validation', () {
      test('should validate typical Moroccan names', () {
        expect(isValidMoroccanName('MOHAMMED'), true);
        expect(isValidMoroccanName('HASSAN'), true);
        expect(isValidMoroccanName('BENALI'), true);
        expect(isValidMoroccanName('EL AMRANI'), true);
        expect(isValidMoroccanName('FATIMA'), true);
        expect(isValidMoroccanName('AICHA'), true);
        expect(isValidMoroccanName('YOUSSEF'), true);
        expect(isValidMoroccanName('KHADIJA'), true);
      });

      test('should validate names with French characters', () {
        expect(isValidMoroccanName('FRANÇOIS'), true);
        expect(isValidMoroccanName('ANDRÉ'), true);
        expect(isValidMoroccanName('JOSÉ'), true);
        expect(isValidMoroccanName('MARIE-CLAIRE'), true);
      });

      test('should validate names with apostrophes', () {
        expect(isValidMoroccanName('O\'CONNOR'), true);
        expect(isValidMoroccanName('D\'AMICO'), true);
      });

      test('should reject field labels as names', () {
        expect(isValidMoroccanName('nom'), false);
        expect(isValidMoroccanName('prénom'), false);
        expect(isValidMoroccanName('prenom'), false);
        expect(isValidMoroccanName('né'), false);
        expect(isValidMoroccanName('date'), false);
      });

      test('should reject dates and CIN numbers as names', () {
        expect(isValidMoroccanName('29.11.1978'), false);
        expect(isValidMoroccanName('K01234567'), false);
        expect(isValidMoroccanName('123456'), false);
      });

      test('should reject too short text as names', () {
        expect(isValidMoroccanName('A'), false);
        expect(isValidMoroccanName(''), false);
        expect(isValidMoroccanName(' '), false);
      });
    });

    group('Name Normalization', () {
      test('should normalize names correctly', () {
        expect(normalizeMoroccanName('mohammed'), 'Mohammed');
        expect(normalizeMoroccanName('HASSAN'), 'Hassan');
        expect(normalizeMoroccanName('el amrani'), 'El Amrani');
        expect(normalizeMoroccanName('ben ali'), 'Ben Ali');
      });

      test('should remove field labels from names', () {
        expect(normalizeMoroccanName('nom: MOHAMMED'), 'Mohammed');
        expect(normalizeMoroccanName('prénom: FATIMA'), 'Fatima');
        expect(normalizeMoroccanName('prenom: HASSAN'), 'Hassan');
        expect(normalizeMoroccanName('norn: AHMED'), 'Ahmed');
      });

      test('should handle multiple words', () {
        expect(normalizeMoroccanName('mohammed ben ali'), 'Mohammed Ben Ali');
        expect(normalizeMoroccanName('fatima el amrani'), 'Fatima El Amrani');
      });

      test('should return empty for invalid input', () {
        expect(normalizeMoroccanName('123'), '');
        expect(normalizeMoroccanName(''), '');
        expect(normalizeMoroccanName('   '), '');
        expect(normalizeMoroccanName('A'), '');
      });
    });

    group('CIN Detection', () {
      test('should detect valid Moroccan CIN format', () {
        expect(isValidMoroccanCin('K01234567'), true);
        expect(isValidMoroccanCin('A12345678'), true);
        expect(isValidMoroccanCin('Z98765432'), true);
      });

      test('should reject invalid CIN formats', () {
        expect(isValidMoroccanCin('123456789'), false); // No letter
        expect(isValidMoroccanCin('K123'), false); // Too short
        expect(isValidMoroccanCin('KK1234567'), false); // Two letters
        expect(isValidMoroccanCin('K123456789'), false); // Too long
      });

      test('should detect CIN in text', () {
        expect(containsMoroccanCin('K01234567'), true);
        expect(containsMoroccanCin('CIN: A12345678'), true);
        expect(containsMoroccanCin('N° Z98765432'), true);
      });
    });

    group('Date Detection', () {
      test('should detect valid French date formats', () {
        expect(isValidFrenchDate('29.11.1978'), true);
        expect(isValidFrenchDate('01.01.2000'), true);
        expect(isValidFrenchDate('31/12/1999'), true);
        expect(isValidFrenchDate('5.3.1985'), true);
      });

      test('should reject invalid date formats', () {
        expect(isValidFrenchDate('1978.11.29'), false); // Wrong order
        expect(isValidFrenchDate('29-11-1978'), false); // Wrong separator
        expect(isValidFrenchDate('29.11.78'), false); // Two-digit year
        expect(isValidFrenchDate('29.13.1978'), false); // Invalid month
      });

      test('should detect dates in text', () {
        expect(containsFrenchDate('né le 29.11.1978'), true);
        expect(containsFrenchDate('Date: 01/01/2000'), true);
        expect(containsFrenchDate('naissance 31.12.1999'), true);
      });
    });
  });
}
