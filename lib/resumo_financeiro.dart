class ResumoFinanceiro {
  final double totalReceitas;
  final double totalDespesas;
  final Map<String, double> gastosPorCategoria;
  final int quantidadeMovimentacoes;

  ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.gastosPorCategoria,
    required this.quantidadeMovimentacoes,
  });

  double get saldo => totalReceitas - totalDespesas;
}
