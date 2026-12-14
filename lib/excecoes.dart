class EntradaInvalidaException implements Exception {
  final String mensagem;

  EntradaInvalidaException(this.mensagem);

  @override
  String toString() => mensagem;
}

class MovimentacaoNaoEncontradaException implements Exception {
  final int id;

  MovimentacaoNaoEncontradaException(this.id);

  String get mensagem => 'Nenhuma movimentação encontrada com o ID $id.';

  @override
  String toString() => mensagem;
}

class EntradaEncerradaException implements Exception {}
