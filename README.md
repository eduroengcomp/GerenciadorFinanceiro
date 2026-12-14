# Pé-de-Meia - Gerenciador Financeiro

Desafio 3 da Trilha de Desenvolvimento Mobile (Trilhas - 3ª edição).

Autor: Eduardo Gabriel Sousa Borges

## Sobre o projeto

O Pé-de-Meia é um gerenciador financeiro feito em Dart que roda no terminal. Nele dá para registrar receitas e despesas, consultar as movimentações, filtrar por tipo ou categoria, remover registros e ver um resumo com o total de receitas, o total de despesas, o saldo e quanto foi gasto em cada categoria.

As movimentações ficam salvas só na memória enquanto o programa está aberto. Não usei banco de dados, Flutter nem APIs externas.

## Funcionalidades

- Cadastro de receitas e despesas com descrição, valor e categoria
- Cada movimentação recebe um ID único
- Listagem de todas as movimentações em forma de tabela
- Filtro por tipo (receita ou despesa) ou por categoria
- Remoção de uma movimentação pelo ID, com confirmação antes de apagar
- Resumo financeiro com receitas, despesas, saldo e gastos por categoria (com a porcentagem de cada uma)
- O resumo tem um carregamento simulado com Future.delayed
- Valores mostrados em reais com duas casas decimais (o saldo pode ficar negativo)

Validações:

- O valor precisa ser numérico, positivo e finito (aceita 150,00 ou 150.00)
- Descrição e categoria não podem ficar vazias
- Opções inválidas do menu e IDs que não existem mostram uma mensagem de erro e o programa continua rodando



## Uso de IA

Usei o Claude (IA da Anthropic) como apoio neste desafio.

Como ajudou: ajudou a organizar o projeto entre as pastas bin e lib, a montar as classes Movimentacao e GerenciadorFinanceiro e a pensar nas validações de entrada.
