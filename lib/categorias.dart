import 'movimentacao.dart';

const List<String> categoriasReceita = [
  'Salário',
  'Bolsa',
  'Freelance',
  'Presente',
  'Outros',
];

const List<String> categoriasDespesa = [
  'Alimentação',
  'Transporte',
  'Moradia',
  'Lazer',
  'Saúde',
  'Educação',
  'Outros',
];

List<String> categoriasSugeridas(TipoMovimentacao tipo) {
  return tipo == TipoMovimentacao.receita ? categoriasReceita : categoriasDespesa;
}
