import 'package:flutter_test/flutter_test.dart';
import 'package:pesquisadorhinos/model/Hino.dart';

void main() {
  test('Hino model parses JSON correctly', () {
    final json = {
      'idhinos': 1,
      'numero': 100,
      'nome': 'Castelo Forte',
      'categoria': 'Louvor',
      'coletanea': 'Geral',
      'texto': 'Castelo forte é nosso Deus...',
    };

    final hino = Hino.fromJson(json);

    expect(hino.idhinos, 1);
    expect(hino.numero, 100);
    expect(hino.nome, 'Castelo Forte');
    expect(hino.categoria, 'Louvor');
    expect(hino.coletanea, 'Geral');
    expect(hino.texto, 'Castelo forte é nosso Deus...');
  });
}
