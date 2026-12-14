import 'excecoes.dart';
import 'movimentacao.dart';
import 'resumo_financeiro.dart';
import 'utilitarios.dart';

export 'excecoes.dart';
export 'movimentacao.dart';
export 'resumo_financeiro.dart';
export 'utilitarios.dart';

double somarValores(Iterable<Movimentacao> movimentacoes) {
  var total = 0.0;
  for (final movimentacao in movimentacoes) {
    total += movimentacao.valor;
  }
  return total;
}

class GerenciadorFinanceiro {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  bool get estaVazio => _movimentacoes.isEmpty;

  double get totalReceitas => somarValores(filtrarPorTipo(TipoMovimentacao.receita));

  double get totalDespesas => somarValores(filtrarPorTipo(TipoMovimentacao.despesa));

  double get saldo => totalReceitas - totalDespesas;

  Movimentacao adicionar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    final descricaoLimpa = validarTexto(descricao, 'descrição');
    final categoriaLimpa = validarTexto(categoria, 'categoria');
    validarValor(valor);

    final movimentacao = Movimentacao(
      id: _proximoId,
      descricao: descricaoLimpa,
      valor: valor,
      tipo: tipo,
      categoria: _padronizarCategoria(categoriaLimpa),
    );

    _proximoId++;
    _movimentacoes.add(movimentacao);
    return movimentacao;
  }

  Movimentacao buscarPorId(int id) {
    for (final movimentacao in _movimentacoes) {
      if (movimentacao.id == id) {
        return movimentacao;
      }
    }
    throw MovimentacaoNaoEncontradaException(id);
  }

  Movimentacao remover(int id) {
    final movimentacao = buscarPorId(id);
    _movimentacoes.remove(movimentacao);
    return movimentacao;
  }

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) {
    return _movimentacoes.where((m) => m.tipo == tipo).toList();
  }

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final busca = categoria.trim().toLowerCase();
    return _movimentacoes
        .where((m) => m.categoria.toLowerCase() == busca)
        .toList();
  }

  List<String> listarCategorias() {
    final categorias = <String>{};
    for (final movimentacao in _movimentacoes) {
      categorias.add(movimentacao.categoria);
    }
    return categorias.toList()..sort();
  }

  Map<String, double> calcularGastosPorCategoria() {
    final gastos = <String, double>{};
    for (final movimentacao in _movimentacoes) {
      if (movimentacao.ehDespesa) {
        gastos.update(
          movimentacao.categoria,
          (atual) => atual + movimentacao.valor,
          ifAbsent: () => movimentacao.valor,
        );
      }
    }
    return gastos;
  }

  Future<ResumoFinanceiro> carregarResumo({
    Duration espera = const Duration(seconds: 2),
  }) async {
    await Future.delayed(espera);
    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      gastosPorCategoria: calcularGastosPorCategoria(),
      quantidadeMovimentacoes: _movimentacoes.length,
    );
  }

  String _padronizarCategoria(String categoria) {
    for (final movimentacao in _movimentacoes) {
      if (movimentacao.categoria.toLowerCase() == categoria.toLowerCase()) {
        return movimentacao.categoria;
      }
    }
    return categoria[0].toUpperCase() + categoria.substring(1);
  }
}
