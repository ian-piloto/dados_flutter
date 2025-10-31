// Importa a biblioteca para trabalhar com números aleatórios(para o dado)
import 'dart:math';
// Importa o pacote principal do flutter (widget, design...etc)
import 'package:flutter/material.dart';

// 1. Estrutura base do App
//A função principal que inicia o app
void main() => runApp(
  const AplicativoJogodeDados()
);

//Raiz (base) do app. Devinir o tema e o fluxo inicial
class AplicativoJogodeDados extends StatelessWidget {
  const AplicativoJogodeDados({super.key});


@override
Widget build(BuildContext){
  //Fazer um return do MaterialApp, que dá o visual ao projeto
  return MaterialApp(
    title: 'Jogo de Dados', //Título que aparece no gerenciador
    theme: ThemeData(
      primarySwatch: Colors.blue,
    ),
    home: const TelaConfiguracaoJogadores(),
  );
 }
}
// 2. Tela de Configuração de jogadores 
//Primeira tela do app. Coletar os nomes dos jogadores 
class TelaConfiguracaoJogadores extends StatefulWidget {
  const TelaConfiguracaoJogadores({super.key});

  @override
  //Cria o objeto de estado que vai gerenciar o formulário do jogador
  State<TelaConfiguracaoJogadores> createState() => _EstadoTelaConfiguracaoJogadores();
}

class _EstadoTelaConfiguracaoJogadores extends State<TelaConfiguracaoJogadores>{
  //Chave Global para identificar e validar o widget
  //final é uma palavra chave do dart para criar uma variável que só recebe valor uma vez 
  //FormState é um estado interno desse formulário, é a parte que sabe o que está digitado e consegue validar os campos
  final _chaveFormulario = GlobalKey<FormState>();
  //Controladores para pegar o texto digitado nos campos
  final TextEditingController _controladorJogador1 = TextEditingController();
  final TextEditingController _controladorJogador2 = TextEditingController();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Configuração dos Jogadores"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16), //Espaçamento interno 
        child: Form(
          key: _chaveFormulario, //associando a chave GlobalKey ao formulário
          child: Column(
            children: [
              //Campo de texto para o jogador n°1
              TextFormField(
                controller: _controladorJogador1,//Liga o input ao controlador
                decoration: const InputDecoration(labelText: "Nome Jogador 1"),
                validator: (valor) => valor!.isEmpty ? "Digite um nome" : null,
                //condição ? valor_se_verdadeiro : valor_se_falso
              ),
              const SizedBox(height: 16),
              //Campo de texto para o jogador n°2
              TextFormField(
                controller: _controladorJogador2,//Liga o input ao controlador
                decoration: const InputDecoration(labelText: "Nome Jogador 2"),
                validator: (valor) => valor!.isEmpty ? "Digite um nome" : null,
                //condição ? valor_se_verdadeiro : valor_se_falso
              ),
              const Spacer(), //ocupar o espaço vertical disponível, empurrando o botão para baixo
              //fazer um botão para iniciar o jogo
              ElevatedButton(
                onPressed: (){
                  //Checar se o formulário está valido(se os campos foram preenchidos)
                  if (_chaveFormulario.currentState!.validate()){
                    //Navega para a próxima tela
                    Navigator.push(
                    context,
                    MaterialPageRoute(
                      //Cria a tela do jogo, Passando os nomes digitados como parâmetro.
                      builder: (context) => TelaJogodeDados(
                        nomeJogador1: _controladorJogador1.text,
                        nomeJogador2: _controladorJogador2.text,
                      )
                    )
                    );
                  }
                },
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                //Botão de largura total.
                child: const Text("Iniciar o Jogo"),
                )
            ],
          ),
        ),
      )
    );
  }
}

//3. Tela Principal do Jogo

//Aqui vou receber os nomes como Propriedades

class TelaJogodeDados extends StatefulWidget{
  //Variáveis finais que armazenam os nomes recebidos na tela anterior
  final String nomeJogador1;
  final String nomeJogador2;
//TelaJogoDeDados é o corpo de um robô
  const TelaJogodeDados ({
    super.key,
    //O required garante que esses valores devem ser passados 
    required this.nomeJogador1,
    required this.nomeJogador2,
    });

    @override
    //Ei tio Flutter, quando essa tela for criada use essa classe chamada _EstadoTelaJogoDeDados, para guardar e controlar o estado dela
    //estadotelajogodedado é o cérebro do robô que guarda o que está acontecendo.
    //o createstate é o botão que coloca o cérebro dentro do robô
    State<TelaJogodeDados> createState() => _EstadoTelaJogoDeDados();
}

class _EstadoTelaJogoDeDados extends State<TelaJogodeDados>{
  final Random _aleatorio = Random(); //Gerador de números aleatórios
  //lista dos 3 valores de cada jogador.
  List<int> _lancamentosJogador1 = [1,1,1];
  List<int> _lancamentosJogador2 = [1,1,1];
  String _mensagemResultado = ''; //Mensagem de Resultado da rodada.

  //Mapear as associações do número dado referente ao link

  final Map<int, String> imagensDados = {
    1: 'https://i.imgur.com/1xqPfjc.png',
    2: 'https://i.imgur.com/5ClIegB.png',
    3: 'https://i.imgur.com/hjqY13x.png',
    4: 'https://i.imgur.com/CfJnQt0.png',
    5: 'https://i.imgur.com/6oWpSbf.png',
    6: 'https://i.imgur.com/drgfo7s.png',
  };
  //Lógica da pontuação: verifica combinações para aplicar os multiplicadores.
  int _calcularPontuacao(List<int> lancamentos){
    //reduce percorre toda a lista somando tudo
    final soma = lancamentos.reduce((a,b) => a + b);
    // [4,4,1] > 4+4=8 > 8+1 = 9 > soma = 9
    final valoresUnicos = lancamentos.toSet().length;
    //toSet remove repetidos
    if (valoresUnicos == 1) { //Ex: [5,5,5]. Três iguais = 3x soma
      return soma * 3;
    } else if (valoresUnicos == 2) {// Ex:[4,4,1] Dois igual = 2x soma
      return soma * 2;
    } else { //Ex: [1,3,6]. Todos diferentes = soma pura.
      return soma;
    }
  }
  //função chamada pelo botão para laçar os dados
  void _lancarDados() { //eu uso o sublinhado _ significa que ela é privada, só pode ser usada dentro dessa classe
  //comando crucial p/ forçar a atualização da tela
    setState(() {
      _lancamentosJogador1 = List.generate(3, (_) => _aleatorio.nextInt(6) + 1);
      _lancamentosJogador2 = List.generate(3, (_) => _aleatorio.nextInt(6) + 1);

      final pontuacao1 = _calcularPontuacao(_lancamentosJogador1);
      final pontuacao2 = _calcularPontuacao(_lancamentosJogador2);

      if(pontuacao1 > pontuacao2) {
        _mensagemResultado = '${widget.nomeJogador1} Venceu! ($pontuacao1 x $pontuacao2)';
      } else if (pontuacao2 > pontuacao1) {
        _mensagemResultado = '${widget.nomeJogador2} Venceu! ($pontuacao2 x $pontuacao1)';
      } else {
        _mensagemResultado = 'Empate! Joguem novamente.';
      }
    });
  }
  //declara função e devolve um widget: recebe nome jogador, lancamentos: os 3 valores do dado
  Widget _construirColunaJogador(String nome, List<int> lancamentos){
    return Expanded(//Pega todo o espaço disponível dentro de uma row ou column
      child: Column(
        children: [
          Text(nome, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center, //é o justify-content:center do css
            children: lancamentos.map((valor){
              //map transforma o número do dado em um widget de imagem
              return Padding(
                padding: const EdgeInsets.all(4.0),
                child: Image.network(
                  imagensDados[valor]!, //pega url do mapa usando o valor do dado
                  width: 50,
                  height: 50,
                  errorBuilder: (context, erro, StackTrace) => 
                  const Icon(Icons.error, size: 40),
                ),
              );
            }).toList(), //converte o resultado de volta para uma lista de widgets 
          )
        ],
      ),
      );
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: const Text('Jogo de dados')),
      body: Column(
        children: [
          Row(
            children: [
              _construirColunaJogador(widget.nomeJogador1, _lancamentosJogador1),
              _construirColunaJogador(widget.nomeJogador2, _lancamentosJogador2),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _mensagemResultado,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
            ),
            const Spacer(), //Empurra o botão para a parte de baixo da tela.
            ElevatedButton(
              onPressed: _lancarDados,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text('Jogar dados'),              
              )
        ],
      )
    );
  } 

}
