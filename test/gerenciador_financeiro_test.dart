import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';
import 'package:test/test.dart';

void main() {
  late GerenciadorFinanceiro gerenciador;

  setUp(() {
    gerenciador = GerenciadorFinanceiro();
    gerenciador.adicionar(
      descricao: 'Salário',
      valor: 2000,
      tipo: TipoMovimentacao.receita,
      categoria: 'Salário',
    );
    gerenciador.adicionar(
      descricao: 'Mercado',
      valor: 300.50,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Alimentação',
    );
    gerenciador.adicionar(
      descricao: 'Lanche',
      valor: 25.50,
      tipo: TipoMovimentacao.despesa,
      categoria: 'alimentação',
    );
    gerenciador.adicionar(
      descricao: 'Ônibus',
      valor: 100,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Transporte',
    );
  });

  test('cadastra movimentações com IDs únicos', () {
    final ids = gerenciador.movimentacoes.map((m) => m.id).toSet();
    expect(ids.length, 4);
  });

  test('calcula receitas, despesas e saldo', () {
    expect(gerenciador.totalReceitas, closeTo(2000, 0.001));
    expect(gerenciador.totalDespesas, closeTo(426, 0.001));
    expect(gerenciador.saldo, closeTo(1574, 0.001));
  });

  test('agrupa os gastos por categoria', () {
    final gastos = gerenciador.calcularGastosPorCategoria();
    expect(gastos.length, 2);
    expect(gastos['Alimentação'], closeTo(326, 0.001));
    expect(gastos['Transporte'], closeTo(100, 0.001));
  });

  test('filtra por tipo e por categoria', () {
    expect(gerenciador.filtrarPorTipo(TipoMovimentacao.receita).length, 1);
    expect(gerenciador.filtrarPorTipo(TipoMovimentacao.despesa).length, 3);
    expect(gerenciador.filtrarPorCategoria('alimentação').length, 2);
  });

  test('remove uma movimentação e atualiza os totais', () {
    gerenciador.remover(4);
    expect(gerenciador.totalDespesas, closeTo(326, 0.001));
    expect(gerenciador.calcularGastosPorCategoria().containsKey('Transporte'),
        isFalse);
  });

  test('não remove ID inexistente', () {
    expect(() => gerenciador.remover(99),
        throwsA(isA<MovimentacaoNaoEncontradaException>()));
  });

  test('impede descrição ou categoria vazia', () {
    expect(
      () => gerenciador.adicionar(
        descricao: '   ',
        valor: 10,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Lazer',
      ),
      throwsA(isA<EntradaInvalidaException>()),
    );
    expect(
      () => gerenciador.adicionar(
        descricao: 'Cinema',
        valor: 10,
        tipo: TipoMovimentacao.despesa,
        categoria: '',
      ),
      throwsA(isA<EntradaInvalidaException>()),
    );
  });

  test('aceita apenas valores numéricos, positivos e finitos', () {
    expect(converterValor('12,50'), closeTo(12.5, 0.001));
    expect(converterValor('1.234,56'), closeTo(1234.56, 0.001));
    expect(converterValor('80.9'), closeTo(80.9, 0.001));
    expect(() => converterValor('abc'), throwsA(isA<EntradaInvalidaException>()));
    expect(() => converterValor('-10'), throwsA(isA<EntradaInvalidaException>()));
    expect(() => converterValor('0'), throwsA(isA<EntradaInvalidaException>()));
    expect(() => converterValor('Infinity'),
        throwsA(isA<EntradaInvalidaException>()));
    expect(() => converterValor('NaN'), throwsA(isA<EntradaInvalidaException>()));
  });

  test('formata valores em reais', () {
    expect(formatarReais(1234.5), 'R\$ 1.234,50');
    expect(formatarReais(-50), '-R\$ 50,00');
    expect(formatarReais(0), 'R\$ 0,00');
  });

  test('carrega o resumo de forma assíncrona', () async {
    final resumo = await gerenciador.carregarResumo(espera: Duration.zero);
    expect(resumo.quantidadeMovimentacoes, 4);
    expect(resumo.saldo, closeTo(1574, 0.001));
  });
}
