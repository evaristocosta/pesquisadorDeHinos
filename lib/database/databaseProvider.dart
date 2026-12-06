import 'package:sqflite/sqflite.dart';

import 'package:pesquisadorhinos/database/conectaBancoDeDados.dart';

class DatabaseProvider {
  DatabaseProvider._();

  static final DatabaseProvider instancia = DatabaseProvider._();
  Database? _bd;

  Future<Database> get banco async {
    if (_bd != null && _bd!.isOpen) {
      return _bd!;
    }

    final caminho = await conectaBancoDeDados();
    _bd = await openDatabase(caminho, readOnly: true);
    return _bd!;
  }

  Future<void> fechar() async {
    if (_bd != null && _bd!.isOpen) {
      await _bd!.close();
    }
    _bd = null;
  }
}
