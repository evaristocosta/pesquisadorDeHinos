import 'dart:convert';
import 'package:flutter/services.dart';

import 'package:pesquisadorhinos/model/Hino.dart';
import 'package:pesquisadorhinos/controller/processaHinos.dart';

class ControlaResultadosSelecoes {
  List<Hino> hinos = [];
  late ProcessaHinos processaHinos;

  int get quantidadeHinos {
    return hinos.length;
  }

  busca(String id, String busca) async {
    processaHinos = new ProcessaHinos();
    String coluna = '';
    String pesquisa = '';
    List<Object?> argumentos = [];
    List<dynamic> numerosEscolhidos = [];

    switch (id) {
      case 'tema':
        coluna = 'categoria';
        break;

      case 'alfabeto':
        coluna = 'texto';
        break;

      case 'coletanea':
        coluna = 'coletanea';
        break;

      case 'especiais':
        Map especiais = json.decode(
          await rootBundle.loadString('assets/database/especiais.json'),
        );
        numerosEscolhidos = especiais[busca.toLowerCase()].toList();
        break;

      case 'sugestoes':
        Map sugestoes = json.decode(
          await rootBundle.loadString('assets/database/sugestoes.json'),
        );
        numerosEscolhidos = sugestoes[busca.toLowerCase()].toList();
        break;
    }

    if (['tema', 'alfabeto', 'coletanea'].contains(id)) {
      pesquisa =
          """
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
          $coluna LIKE ? 
      """;
      argumentos = ['$busca%'];
    } else {
      if (numerosEscolhidos.isEmpty) {
        hinos = [];
        return;
      }

      final placeholders = List.filled(numerosEscolhidos.length, '?').join(',');
      pesquisa =
          """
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
          numero IN ($placeholders) AND coletanea=?
        ORDER BY numero
      """;
      argumentos = [...numerosEscolhidos, 'COLETÂNEA'];
    }

    hinos = await processaHinos.preencher(pesquisa, false, argumentos);
  }
}
