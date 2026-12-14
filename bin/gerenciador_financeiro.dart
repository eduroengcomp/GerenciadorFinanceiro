import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';
import 'package:gerenciador_financeiro/terminal.dart';

Future<void> main() async {
  final gerenciador = GerenciadorFinanceiro();
  mostrarBoasVindas();

  try {
    var executando = true;
    while (executando) {
      mostrarMenu(gerenciador);
      final opcao = lerTexto('Escolha uma opção: ');

      try {
        switch (opcao) {
          case '1':
            cadastrarMovimentacao(gerenciador, TipoMovimentacao.receita);
          case '2':
            cadastrarMovimentacao(gerenciador, TipoMovimentacao.despesa);
          case '3':
            listarMovimentacoes(gerenciador);
          case '4':
            filtrarMovimentacoes(gerenciador);
          case '5':
            removerMovimentacao(gerenciador);
          case '6':
            await mostrarResumo(gerenciador);
          case '0':
            executando = false;
          default:
            print('');
            print('Opção inválida! Digite um número de 0 a 6.');
        }
      } on EntradaEncerradaException {
        rethrow;
      } on EntradaInvalidaException catch (e) {
        print('');
        print('Erro: ${e.mensagem}');
      } on MovimentacaoNaoEncontradaException catch (e) {
        print('');
        print('Erro: ${e.mensagem}');
      } catch (e) {
        print('');
        print('Ocorreu um erro inesperado: $e');
      }

      if (executando) {
        pausar();
      }
    }
  } on EntradaEncerradaException {
    print('');
  }

  print('');
  print('Obrigado. Até a próxima!');
}
