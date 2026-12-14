import 'dart:io';

import 'categorias.dart';
import 'gerenciador_financeiro.dart';

final String _linha = '=' * 64;
final String _linhaFina = '-' * 64;

String lerTexto(String mensagem) {
  stdout.write(mensagem);
  final entrada = stdin.readLineSync();
  if (entrada == null) {
    throw EntradaEncerradaException();
  }
  return entrada.trim();
}

String lerTextoObrigatorio(String mensagem, String campo) {
  while (true) {
    try {
      return validarTexto(lerTexto(mensagem), campo);
    } on EntradaInvalidaException catch (e) {
      print('  ${e.mensagem}');
    }
  }
}

double lerValor(String mensagem) {
  while (true) {
    try {
      return converterValor(lerTexto(mensagem));
    } on EntradaInvalidaException catch (e) {
      print('  ${e.mensagem}');
    }
  }
}

int lerId(String mensagem) {
  final texto = lerTexto(mensagem);
  final id = int.tryParse(texto);
  if (id == null || id <= 0) {
    throw EntradaInvalidaException(
        '"$texto" não é um ID válido. Digite um número inteiro positivo.');
  }
  return id;
}

bool perguntarSimOuNao(String mensagem) {
  while (true) {
    final resposta = lerTexto(mensagem).toUpperCase();
    if (resposta == 'S') {
      return true;
    }
    if (resposta == 'N') {
      return false;
    }
    print('  Responda apenas com S ou N.');
  }
}

void pausar() {
  print('');
  lerTexto('Pressione Enter para voltar ao menu...');
}

void mostrarBoasVindas() {
  print('');
  print(_linha);
  print('Gerenciador Financeiro');
  print(_linha);
  print('Olá! Aqui você registra tudo o que entra e sai do seu bolso');
  print('e acompanha para onde o seu dinheiro está indo.');
  print('');
}

void mostrarMenu(GerenciadorFinanceiro gerenciador) {
  print('');
  print(_linha);
  print('  MENU PRINCIPAL');
  print('  Saldo atual: ${formatarReais(gerenciador.saldo)}');
  print(_linha);
  print('  [1] Cadastrar receita');
  print('  [2] Cadastrar despesa');
  print('  [3] Listar movimentações');
  print('  [4] Filtrar movimentações');
  print('  [5] Remover movimentação');
  print('  [6] Resumo financeiro');
  print('  [0] Sair');
  print(_linhaFina);
}

void mostrarTabela(List<Movimentacao> movimentacoes) {
  if (movimentacoes.isEmpty) {
    print('Nenhuma movimentação encontrada.');
    return;
  }

  print(_linhaFina);
  print('${'ID'.padRight(4)} ${'TIPO'.padRight(8)} ${'CATEGORIA'.padRight(12)} '
      '${'DESCRIÇÃO'.padRight(22)} ${'VALOR'.padLeft(14)}');
  print(_linhaFina);

  for (final m in movimentacoes) {
    final sinal = m.ehReceita ? '+' : '-';
    final valor = '$sinal ${formatarReais(m.valor)}';
    print('${m.id.toString().padRight(4)} ${m.tipo.nome.padRight(8)} '
        '${ajustarTexto(m.categoria, 12)} ${ajustarTexto(m.descricao, 22)} '
        '${valor.padLeft(14)}');
  }

  print(_linhaFina);
}

String escolherCategoria(TipoMovimentacao tipo) {
  final sugestoes = categoriasSugeridas(tipo);
  print('Categorias sugeridas:');
  for (var i = 0; i < sugestoes.length; i++) {
    print('  [${i + 1}] ${sugestoes[i]}');
  }

  while (true) {
    final entrada =
        lerTexto('Escolha o número ou digite o nome de uma nova categoria: ');
    final numero = int.tryParse(entrada);

    if (numero != null) {
      if (numero >= 1 && numero <= sugestoes.length) {
        return sugestoes[numero - 1];
      }
      print('  Número fora da lista. Escolha entre 1 e ${sugestoes.length}.');
    } else if (entrada.isEmpty) {
      print('  O campo categoria não pode ficar vazio.');
    } else {
      return entrada;
    }
  }
}

void cadastrarMovimentacao(
    GerenciadorFinanceiro gerenciador, TipoMovimentacao tipo) {
  print('');
  print('--- Nova ${tipo.nome.toLowerCase()} ---');

  final descricao = lerTextoObrigatorio('Descrição: ', 'descrição');
  final valor = lerValor('Valor (ex: 150,00): R\$ ');
  final categoria = escolherCategoria(tipo);

  final movimentacao = gerenciador.adicionar(
    descricao: descricao,
    valor: valor,
    tipo: tipo,
    categoria: categoria,
  );

  print('');
  print('${tipo.nome} cadastrada com sucesso! ID: ${movimentacao.id}');
}

void listarMovimentacoes(GerenciadorFinanceiro gerenciador) {
  print('');
  print('--- Todas as movimentações ---');
  mostrarTabela(gerenciador.movimentacoes);
  if (!gerenciador.estaVazio) {
    print('Total de registros: ${gerenciador.movimentacoes.length}');
  }
}

void filtrarMovimentacoes(GerenciadorFinanceiro gerenciador) {
  print('');
  if (gerenciador.estaVazio) {
    print('Ainda não há movimentações cadastradas para filtrar.');
    return;
  }

  print('--- Filtrar movimentações ---');
  print('  [1] Por tipo (receita ou despesa)');
  print('  [2] Por categoria');
  final opcao = lerTexto('Escolha uma opção: ');

  switch (opcao) {
    case '1':
      _filtrarPorTipo(gerenciador);
    case '2':
      _filtrarPorCategoria(gerenciador);
    default:
      throw EntradaInvalidaException(
          'Opção de filtro inválida. Escolha 1 ou 2.');
  }
}

void _filtrarPorTipo(GerenciadorFinanceiro gerenciador) {
  print('');
  print('  [1] Receitas');
  print('  [2] Despesas');
  final opcao = lerTexto('Qual tipo deseja ver? ');

  final tipo = switch (opcao) {
    '1' => TipoMovimentacao.receita,
    '2' => TipoMovimentacao.despesa,
    _ => throw EntradaInvalidaException('Tipo inválido. Escolha 1 ou 2.'),
  };

  final resultado = gerenciador.filtrarPorTipo(tipo);
  print('');
  print('--- ${tipo.nome}s ---');
  mostrarTabela(resultado);
  if (resultado.isNotEmpty) {
    print('${resultado.length} registro(s) | '
        'Total: ${formatarReais(somarValores(resultado))}');
  }
}

void _filtrarPorCategoria(GerenciadorFinanceiro gerenciador) {
  final categorias = gerenciador.listarCategorias();
  print('');
  print('Categorias cadastradas:');
  for (var i = 0; i < categorias.length; i++) {
    print('  [${i + 1}] ${categorias[i]}');
  }

  final entrada = lerTexto('Escolha o número ou digite o nome da categoria: ');
  final numero = int.tryParse(entrada);

  final String categoria;
  if (numero != null) {
    if (numero < 1 || numero > categorias.length) {
      throw EntradaInvalidaException(
          'Número fora da lista. Escolha entre 1 e ${categorias.length}.');
    }
    categoria = categorias[numero - 1];
  } else {
    categoria = validarTexto(entrada, 'categoria');
  }

  final resultado = gerenciador.filtrarPorCategoria(categoria);
  print('');
  print('--- Categoria: $categoria ---');
  mostrarTabela(resultado);
  if (resultado.isNotEmpty) {
    print('${resultado.length} registro(s) encontrado(s).');
  }
}

void removerMovimentacao(GerenciadorFinanceiro gerenciador) {
  print('');
  if (gerenciador.estaVazio) {
    print('Não há movimentações para remover.');
    return;
  }

  print('--- Remover movimentação ---');
  mostrarTabela(gerenciador.movimentacoes);

  final id = lerId('Digite o ID da movimentação que deseja remover: ');
  final movimentacao = gerenciador.buscarPorId(id);

  final confirmou = perguntarSimOuNao(
      'Remover "${movimentacao.descricao}" (${formatarReais(movimentacao.valor)})? (S/N): ');
  if (!confirmou) {
    print('Remoção cancelada.');
    return;
  }

  gerenciador.remover(id);
  print(
      'Movimentação removida! Novo saldo: ${formatarReais(gerenciador.saldo)}');
}

Future<void> mostrarResumo(GerenciadorFinanceiro gerenciador) async {
  print('');
  print('Carregando resumo financeiro...');
  final resumo = await gerenciador.carregarResumo();

  print('');
  print(_linha);
  print('  RESUMO FINANCEIRO');
  print(_linha);
  print('  Movimentações registradas: ${resumo.quantidadeMovimentacoes}');
  print(
      '  Total de receitas: ${formatarReais(resumo.totalReceitas).padLeft(18)}');
  print(
      '  Total de despesas: ${formatarReais(resumo.totalDespesas).padLeft(18)}');
  print('  Saldo:             ${formatarReais(resumo.saldo).padLeft(18)}');
  print(_linhaFina);
  print('  Gastos por categoria:');

  if (resumo.gastosPorCategoria.isEmpty) {
    print('  Nenhuma despesa cadastrada.');
  } else {
    final itens = resumo.gastosPorCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (final item in itens) {
      final percentual = item.value / resumo.totalDespesas * 100;
      final textoPercentual =
          '${percentual.toStringAsFixed(1).replaceAll('.', ',')}%';
      final barra = '#' * (percentual / 5).round();
      print('  ${ajustarTexto(item.key, 12)} '
          '${formatarReais(item.value).padLeft(14)} '
          '${textoPercentual.padLeft(7)}  $barra');
    }
  }

  print(_linhaFina);

  final saldoEmCentavos = (resumo.saldo * 100).round();
  if (resumo.quantidadeMovimentacoes == 0) {
    print('  Cadastre receitas e despesas para acompanhar suas finanças.');
  } else if (saldoEmCentavos < 0) {
    print('  Atenção: suas despesas estão maiores que suas receitas.');
  } else if (saldoEmCentavos == 0) {
    print('  Você gastou exatamente o que recebeu.');
  } else {
    print('  Muito bem! Suas contas estão no azul.');
  }
}
