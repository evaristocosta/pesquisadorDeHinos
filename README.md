# Qual é o hino?

![versão](https://img.shields.io/github/v/release/evaristocosta/pesquisadorDeHinos) ![linguagem](https://img.shields.io/github/languages/top/evaristocosta/pesquisadorDeHinos) ![licença](https://img.shields.io/github/license/evaristocosta/pesquisadorDeHinos)[![SourceLevel](https://app.sourcelevel.io/github/evaristocosta/-/pesquisadorDeHinos.svg)](https://app.sourcelevel.io/github/evaristocosta/-/pesquisadorDeHinos)

O aplicativo Pesquisador de Hinos, com marca "Qual é o hino?", tem por objetivo facilitar a pesquisa em hinários evangélicos específicos. Surge da necessidade de agilidade para pesquisa de canções disponíveis nos diversos hinários utilizados
por cantores e instrumentistas em igrejas.

![tela inicial](https://i.postimg.cc/GtYR6hSD/inicio-Tela.png)

Para esta versão, estão previstas as seguintes funcionalidades:

- Pesquisa pelo número do hino, independente do hinário;
- Pesquisa por nome real ou conhecido;
- Pesquisa com parte da letra ou palavras-chave;
- Seleção de hinos por categoria, alfabeto, coletânea, cultos especiais e sugestões;
- Exibição da letra do hino na íntegra.

## Documentação e Planos

A documentação técnica e os planos de evolução do projeto estão estruturados na pasta **[documentation/](documentation/)**:

- **[documentation/README.md](documentation/README.md)**: Visão geral da organização de documentação interna.
- **[documentation/follow-ups/](documentation/follow-ups/)**: Planos, auditorias e propostas técnicas pendentes ou em andamento.
- **[documentation/plans/](documentation/plans/)**: Planos e intervenções já concluídos, arquivados com data no nome do arquivo (ex.: `YYYY-MM-DD-<titulo>.md`).
- **[docs/](docs/)**: Landing page institucional e políticas de privacidade publicadas via GitHub Pages.
- **[AGENTS.md](AGENTS.md)**: Guia e diretrizes de arquitetura, ferramentas e restrições para agentes de IA e desenvolvedores.

## Banco de Dados

O [banco de dados](assets/pesquisadorHinos_v2.db) da aplicação foi construído com base no disponibilizado no projeto [projection-html5-icm](https://github.com/italozaina/projection-html5-icm/) de @italozaina, e nos slides oficiais disponibilizados pelo [Departamento de Louvor da ICM](https://louvoricm.org.br/).
