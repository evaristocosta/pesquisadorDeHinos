import 'dart:io';
import 'package:path/path.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

Future<String> conectaBancoDeDados() async {
  var bdCaminho = await getDatabasesPath();
  var caminho = join(bdCaminho, "pesquisadorHinos_v2.db");
  final arquivoBanco = File(caminho);

  // Make sure the parent directory exists
  try {
    await Directory(dirname(caminho)).create(recursive: true);
  } catch (_) {}

  if (!await arquivoBanco.exists()) {
    // Copy from asset on first bootstrap only.
    ByteData data = await rootBundle.load(
      join("assets/database", "pesquisadorHinos_v2.db"),
    );
    List<int> bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );

    // Write and flush the bytes written.
    await arquivoBanco.writeAsBytes(bytes, flush: true);
  }

  return caminho;
}
