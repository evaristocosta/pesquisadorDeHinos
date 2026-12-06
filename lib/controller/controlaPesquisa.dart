import 'package:pesquisadorhinos/model/Hino.dart';
import 'package:pesquisadorhinos/controller/processaHinos.dart';

class ControlaPesquisa {
  List<Hino> hinos = [];
  late ProcessaHinos processaHinos;

  int get quantidadeHinos {
    return hinos.length;
  }

  busca(String chave) async {
    processaHinos = new ProcessaHinos();
    var pesquisa;
    List<Object?> argumentos = [];

    if (int.tryParse(chave) != null) {
      pesquisa = """
        SELECT 
          idhinos,
          numero,
          nome,
          SUBSTR(texto, 1, 70) || '...' texto,
          categoria,
          coletanea
        FROM 
          hinos
        WHERE
          numero LIKE ? 
      """;
      argumentos = [chave];
    } else {
      pesquisa = """
        SELECT 
          idhinos,
          numero,
          nome,
          CASE
            WHEN INSTR(texto, ?) > 10 THEN
              '...' || SUBSTR(texto, INSTR(texto, ?) - 10, 70) || '...' 
            ELSE
              SUBSTR(texto, 1, 70) || '...' 
            END texto,
          categoria,
          coletanea
        FROM 
          hinos
        WHERE
          nome LIKE ? OR 
          categoria LIKE ? OR 
          coletanea LIKE ? OR 
          texto LIKE ?
      """;
      argumentos = [
        chave,
        chave,
        '%$chave%',
        '%$chave%',
        '%$chave%',
        '%$chave%',
      ];
    }

    hinos = await processaHinos.preencher(pesquisa, false, argumentos);
  }
}
