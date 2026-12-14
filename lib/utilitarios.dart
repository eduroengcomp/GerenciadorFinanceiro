import 'excecoes.dart';

const double valorMaximo = 999999999.99;

String formatarReais(double valor) {
  final texto = valor.abs().toStringAsFixed(2);
  final partes = texto.split('.');
  if (partes.length != 2) {
    return 'R\$ $texto';
  }

  final inteiro = partes[0];
  final buffer = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    if (i > 0 && (inteiro.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(inteiro[i]);
  }

  final sinal = valor < 0 && texto != '0.00' ? '-' : '';
  return '${sinal}R\$ $buffer,${partes[1]}';
}

String validarTexto(String texto, String campo) {
  final limpo = texto.trim();
  if (limpo.isEmpty) {
    throw EntradaInvalidaException('O campo $campo não pode ficar vazio.');
  }
  return limpo;
}

void validarValor(double valor) {
  if (valor.isNaN || valor.isInfinite) {
    throw EntradaInvalidaException('O valor precisa ser um número finito.');
  }
  if (valor <= 0) {
    throw EntradaInvalidaException('O valor precisa ser maior que zero.');
  }
  if (valor > valorMaximo) {
    throw EntradaInvalidaException(
        'O valor máximo permitido é ${formatarReais(valorMaximo)}.');
  }
}

double converterValor(String texto) {
  var limpo = texto.trim().replaceAll('R\$', '').replaceAll(' ', '');
  if (limpo.isEmpty) {
    throw EntradaInvalidaException('Digite um valor.');
  }

  if (limpo.contains(',')) {
    limpo = limpo.replaceAll('.', '').replaceAll(',', '.');
  }

  final valor = double.tryParse(limpo);
  if (valor == null) {
    throw EntradaInvalidaException(
        '"${texto.trim()}" não é um valor numérico válido.');
  }

  validarValor(valor);

  final arredondado = (valor * 100).round() / 100;
  if (arredondado <= 0) {
    throw EntradaInvalidaException('O valor mínimo é R\$ 0,01.');
  }
  return arredondado;
}

String ajustarTexto(String texto, int largura) {
  if (texto.length > largura) {
    return '${texto.substring(0, largura - 3)}...';
  }
  return texto.padRight(largura);
}
