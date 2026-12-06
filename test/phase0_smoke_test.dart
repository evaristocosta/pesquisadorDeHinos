import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pesquisadorhinos/controller/controlaSelecoes.dart';
import 'package:pesquisadorhinos/controller/debouncer.dart';

void main() {
  group('Phase 0 smoke tests', () {
    test('selection menu baseline is stable', () {
      final controller = ControlaSelecoes();
      final items = controller.listaSelecoes();

      expect(items.length, 5);
      expect(items.map((item) => item.id).toList(), [
        'tema',
        'alfabeto',
        'coletanea',
        'especiais',
        'sugestoes',
      ]);
    });

    test('debouncer triggers only the latest scheduled callback', () async {
      final debouncer = Debouncer(milliseconds: 40);
      var firstRun = false;
      var secondRun = false;

      debouncer.run(() {
        firstRun = true;
      });

      // Schedule another callback within the debounce window.
      await Future<void>.delayed(const Duration(milliseconds: 10));

      debouncer.run(() {
        secondRun = true;
      });

      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(firstRun, isFalse);
      expect(secondRun, isTrue);
    });
  });
}
