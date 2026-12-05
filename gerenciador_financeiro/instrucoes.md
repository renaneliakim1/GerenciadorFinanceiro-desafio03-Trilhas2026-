Sua missão é criar um gerenciador financeiro utilizando Dart, que deverá funcionar no terminal do computador.

Em dupla ou individualmente, vocês deverão desenvolver um sistema que permita ao usuário registrar receitas e despesas, consultar suas movimentações e acompanhar o saldo disponível.

O programa deverá organizar as informações financeiras, realizar cálculos e apresentar um resumo dos gastos por categoria. Utilizem os conhecimentos de Dart, coleções, orientação a objetos e programação assíncrona adquiridos durante a trilha.

ATENÇÃO: além do desenvolvimento do sistema, é obrigatória a gravação e o envio de um vídeo de apresentação, demonstrando o funcionamento do projeto.

1. Criação do Gerenciador Financeiro
O sistema deverá apresentar:

Nome do gerenciador financeiro e uma breve mensagem de boas-vindas.
Menu interativo com as opções de cadastrar, consultar, filtrar e remover movimentações, consultar o resumo financeiro e sair.
Registro de receitas e despesas, contendo identificador único, descrição, valor, tipo e categoria.
Resumo com o total de receitas, o total de despesas, o saldo e os gastos por categoria.
Utilizem a criatividade para personalizar o menu, as categorias e a apresentação das informações no terminal. Para os testes, utilizem dados fictícios.

2. Funcionamento com Dart
Ao executar o programa, o sistema deverá:

Apresentar o menu e receber a opção digitada pelo usuário utilizando stdin.readLineSync().
Permitir o cadastro de receitas e despesas, solicitando descrição, valor e categoria.
Listar todas as movimentações registradas, apresentando seus dados e identificadores.
Filtrar as movimentações por tipo (receita ou despesa) ou categoria.
Remover uma movimentação pelo identificador e atualizar os totais.
Calcular e apresentar o resumo financeiro: receitas, despesas, saldo e gastos por categoria.
Manter o menu em execução até que o usuário escolha sair.
O projeto deverá utilizar os seguintes conceitos de Dart:

Uma classe Movimentacao, com atributos e construtor, e uma classe ou serviço responsável pelas regras financeiras.
Uma List para armazenar as movimentações e um Map para agrupar as despesas por categoria.
Funções, estruturas condicionais e de repetição para controlar o funcionamento do sistema.
Programação assíncrona com Future, async, await e Future.delayed, simulando o carregamento do resumo financeiro.
Validação de dados e tratamento de erros com try/catch, evitando que o programa encerre inesperadamente.
O sistema também deverá:

Aceitar apenas valores numéricos, positivos e finitos.
Impedir o cadastro de descrições ou categorias vazias.
Tratar opções inválidas e identificadores inexistentes.
Exibir os valores em reais, com duas casas decimais. O saldo poderá ser negativo.
Não será necessário utilizar Flutter, banco de dados ou APIs externas. As movimentações devem ser armazenadas em memória durante a execução do programa.

3. Arquivos e documentação
Criem o projeto utilizando o comando dart create e mantenham a estrutura de arquivos gerada pelo Dart. O código principal deverá ficar na pasta bin, enquanto a pasta lib deverá ser utilizada para organizar as classes, os serviços e as demais funções do programa.

O projeto deverá funcionar corretamente por meio do comando dart run, executado dentro da pasta do projeto.

Incluam um README.md com o nome do projeto, dos integrantes e da trilha, uma breve descrição do gerenciador, suas funcionalidades e as instruções de execução.

Se utilizarem IA, expliquem como ajudou, o que vocês adaptaram e como verificaram o resultado.

4. Testes do gerenciador financeiro
Antes de entregar, executem o programa algumas vezes para verificar:

Se receitas e despesas são cadastradas e listadas corretamente.
Se os filtros por tipo e categoria apresentam os registros esperados.
Se a remoção de uma movimentação atualiza os valores do resumo.
Se o saldo e os gastos por categoria correspondem aos valores cadastrados.
Se a consulta assíncrona apresenta uma mensagem de carregamento antes do resultado.
Se entradas inválidas são tratadas sem interromper a execução.