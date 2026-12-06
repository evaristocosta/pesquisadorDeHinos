import 'package:pesquisadorhinos/database/consultaBanco.dart';
import 'package:pesquisadorhinos/core/logging/app_logger.dart';
import 'package:pesquisadorhinos/model/Hino.dart';

class ProcessaHinos {
  List<Hino> hinos = [];
  late ConsultaBanco consultaBanco;

  preencher(String pesquisa, bool temHtml, [List<Object?>? argumentos]) async {
    consultaBanco = new ConsultaBanco();

    try {
      var resposta = await consultaBanco.pesquisa(pesquisa, argumentos);
      hinos = hinoFromJson(resposta);

      hinos.forEach((hino) {
        hino.nome = hino.nome ?? '';
        hino.categoria = hino.categoria ?? '';
        hino.coletanea = hino.coletanea ?? '';
        hino.indicador = hino.numero == null ? 's/n' : 'nº ';
        temHtml
            ? hino.texto = (hino.texto ?? '')
                  .replaceAll("\\n\\n", "<br /><br />")
                  .replaceAll("\\n", "<br />")
            : hino.texto = (hino.texto ?? '')
                  .replaceAll("\\n\\n", "\\n")
                  .replaceAll("\\n", " ");
      });

      return hinos;
    } catch (e) {
      AppLogger.error('Error while processing hymns', e);
    }
  }
}
