// Pruebas unitarias de las validaciones de ModLab.
// Ejecutar con: flutter test
import 'package:flutter_test/flutter_test.dart';
import 'package:modlab/utils/formato.dart';
import 'package:modlab/utils/validadores.dart';

void main() {
  group('Correo', () {
    test('acepta un correo válido', () {
      expect(Validadores.correo('ana@correo.com'), isNull);
    });
    test('rechaza texto sin @', () {
      expect(Validadores.correo('anacorreo.com'), isNotNull);
    });
    test('rechaza correo vacío', () {
      expect(Validadores.correo(''), isNotNull);
    });
  });

  group('Contraseña', () {
    test('rechaza menos de 8 caracteres', () {
      expect(Validadores.contrasena('1234567'), isNotNull);
    });
    test('acepta 8 caracteres o más', () {
      expect(Validadores.contrasena('modlab2026'), isNull);
    });
  });

  group('Texto', () {
    test('rechaza un título demasiado corto', () {
      expect(Validadores.texto('ab', campo: 'El título', min: 3), isNotNull);
    });
    test('rechaza un título de más de 80 caracteres', () {
      expect(Validadores.texto('a' * 81, campo: 'El título', max: 80), isNotNull);
    });
    test('ignora los espacios al inicio y al final', () {
      expect(Validadores.texto('   ', campo: 'El título', min: 3), isNotNull);
    });
    test('acepta descripción vacía cuando es opcional', () {
      expect(Validadores.texto('', campo: 'La descripción', min: 0, max: 500),
          isNull);
    });
  });

  group('Enlace de Discord', () {
    test('acepta enlace vacío (es opcional)', () {
      expect(Validadores.enlaceDiscord(''), isNull);
    });
    test('acepta https://discord.gg/...', () {
      expect(Validadores.enlaceDiscord('https://discord.gg/abc123'), isNull);
    });
    test('rechaza http sin cifrar', () {
      expect(Validadores.enlaceDiscord('http://discord.gg/abc123'), isNotNull);
    });
    test('rechaza otro dominio (posible phishing)', () {
      expect(Validadores.enlaceDiscord('https://discord.gg.evil.com/x'), isNotNull);
    });
    test('rechaza un script en lugar de enlace', () {
      expect(Validadores.enlaceDiscord('javascript:alert(1)'), isNotNull);
    });
  });

  group('Formato de fecha', () {
    test('muestra la hora en formato de 12 horas', () {
      final f = DateTime(2027, 1, 7, 19, 0); // jueves
      expect(fechaTexto(f), 'jueves 7 ene · 7:00 p. m.');
    });
  });
}
