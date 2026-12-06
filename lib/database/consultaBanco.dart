import 'dart:convert';
import 'package:pesquisadorhinos/database/databaseProvider.dart';

class ConsultaBanco {
  pesquisa(String pesquisa, [List<Object?>? argumentos]) async {
    final bd = await DatabaseProvider.instancia.banco;
    final resposta = await bd.rawQuery(pesquisa, argumentos);

    return jsonEncode(resposta);
  }
}
