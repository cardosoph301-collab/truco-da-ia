import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const TrucoGameApp());
}

class TrucoGameApp extends StatelessWidget {
  const TrucoGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Truco vs IA Mestre',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B5E20),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const TrucoMesaPage(),
    );
  }
}

// ==========================================
// MODELOS E LÓGICA DO BARALHO DE TRUCO
// ==========================================

enum Naipe { ouros, espadas, copas, paus }

class Carta {
  final String valor;
  final Naipe naipe;

  Carta(this.valor, this.naipe);

  String get simboloNaipe {
    switch (naipe) {
      case Naipe.ouros:
        return '♦';
      case Naipe.espadas:
        return '♠';
      case Naipe.copas:
        return '♥';
      case Naipe.paus:
        return '♣';
    }
  }

  Color get corNaipe =>
      (naipe == Naipe.ouros || naipe == Naipe.copas) ? Colors.red.shade700 : Colors.black87;

  @override
  bool operator ==(Object other) =>
      other is Carta && other.valor == valor && other.naipe == naipe;

  @override
  int get hashCode => valor.hashCode ^ naipe.hashCode;

  @override
  String toString() => '$valor$simboloNaipe';
}

class BaralhoTruco {
  static const List<String> ordemValores = [
    '4', '5', '6', '7', 'Q', 'J', 'K', 'A', '2', '3'
  ];

  static List<Carta> criarBaralhoCompleto() {
    final List<Carta> cartas = [];
    for (var valor in ordemValores) {
      for (var naipe in Naipe.values) {
        cartas.add(Carta(valor, naipe));
      }
    }
    return cartas;
  }

  static List<Carta> criarBaralhoEmbaralhado() {
    final cartas = criarBaralhoCompleto();
    cartas.shuffle(Random());
    return cartas;
  }

  static String descobrirValorManilha(Carta vira) {
    int idx = ordemValores.indexOf(vira.valor);
    return ordemValores[(idx + 1) % ordemValores.length];
  }

  static int calcularForca(Carta carta, String valorManilha) {
    if (carta.valor == valorManilha) {
      switch (carta.naipe) {
        case Naipe.ouros:
          return 100;
        case Naipe.espadas:
          return 101;
        case Naipe.copas:
          return 102;
        case Naipe.paus:
          return 103;
      }
    }
    return ordemValores.indexOf(carta.valor);
  }
}

// ==========================================
// CÉREBRO DA INTELIGÊNCIA ARTIFICIAL
// ==========================================

class InteligenciaArtificialTruco {
  final Random _rng = Random();

  int contarCartasMaisFortesRestantes({
    required Carta carta,
    required String valorManilha,
    required List<Carta> cartasVistas,
    required List<Carta> maoIA,
  }) {
    int minhaForca = BaralhoTruco.calcularForca(carta, valorManilha);
    final todas = BaralhoTruco.criarBaralhoCompleto();

    int ameacas = 0;
    for (var c in todas) {
      if (cartasVistas.contains(c) || maoIA.contains(c)) continue;
      if (BaralhoTruco.calcularForca(c, valorManilha) > minhaForca) {
        ameacas++;
      }
    }
    return ameacas;
  }

  int escolherMelhorCarta({
    required List<Carta> maoIA,
    required Carta? cartaMesaJogador,
    required String valorManilha,
    required List<String> historicoRodadas,
    required List<Carta> cartasVistas,
  }) {
    if (maoIA.length == 1) return 0;

    List<int> idxOrdenados = List.generate(maoIA.length, (i) => i);
    idxOrdenados.sort((a, b) => BaralhoTruco.calcularForca(maoIA[a], valorManilha)
        .compareTo(BaralhoTruco.calcularForca(maoIA[b], valorManilha)));

    bool iaGanhouPrimeira =
        historicoRodadas.isNotEmpty && historicoRodadas.first == 'IA';
    bool jogadorGanhouPrimeira =
        historicoRodadas.isNotEmpty && historicoRodadas.first == 'J';
    int rodadaAtual = historicoRodadas.length + 1;

    if (cartaMesaJogador != null) {
      int forcaJ = BaralhoTruco.calcularForca(cartaMesaJogador, valorManilha);

      if (iaGanhouPrimeira && rodadaAtual == 2) {
        for (int idx in idxOrdenados) {
          if (BaralhoTruco.calcularForca(maoIA[idx], valorManilha) == forcaJ) {
            return idx;
          }
        }
      }

      for (int idx in idxOrdenados) {
        int forcaC = BaralhoTruco.calcularForca(maoIA[idx], valorManilha);
        if (forcaC > forcaJ) {
          return idx;
        }
      }

      for (int idx in idxOrdenados) {
        if (BaralhoTruco.calcularForca(maoIA[idx], valorManilha) == forcaJ) {
          return idx;
        }
      }

      return idxOrdenados.first;
    }

    if (rodadaAtual == 1) {
      int maisForte = idxOrdenados.last;
      int segundaMaisForte = idxOrdenados[idxOrdenados.length - 2];

      int forcaMax = BaralhoTruco.calcularForca(maoIA[maisForte], valorManilha);
      int forcaSeg = BaralhoTruco.calcularForca(maoIA[segundaMaisForte], valorManilha);

      if (forcaMax >= 102 && forcaSeg >= 8) {
        return segundaMaisForte;
      }
      return maisForte;
    }

    if (rodadaAtual == 2) {
      if (iaGanhouPrimeira) {
        int melhorIdx = idxOrdenados.last;
        int ameacas = contarCartasMaisFortesRestantes(
          carta: maoIA[melhorIdx],
          valorManilha: valorManilha,
          cartasVistas: cartasVistas,
          maoIA: maoIA,
        );
        if (ameacas == 0) return melhorIdx;
        return idxOrdenados.first;
      } else if (jogadorGanhouPrimeira) {
        return idxOrdenados.last;
      } else {
        return idxOrdenados.last;
      }
    }

    return idxOrdenados.last;
  }

  bool querPedirTruco({
    required List<Carta> maoIA,
    required Carta? cartaMesaJogador,
    required String valorManilha,
    required List<String> historicoRodadas,
    required List<Carta> cartasVistas,
    required int pontosIA,
    required int pontosJogador,
  }) {
    bool iaGanhouPrimeira =
        historicoRodadas.isNotEmpty && historicoRodadas.first == 'IA';

    Carta melhorCarta = maoIA.reduce((a, b) =>
        BaralhoTruco.calcularForca(a, valorManilha) >
                BaralhoTruco.calcularForca(b, valorManilha)
            ? a
            : b);

    int ameacas = contarCartasMaisFortesRestantes(
      carta: melhorCarta,
      valorManilha: valorManilha,
      cartasVistas: cartasVistas,
      maoIA: maoIA,
    );
    int forcaMelhor = BaralhoTruco.calcularForca(melhorCarta, valorManilha);

    if (iaGanhouPrimeira && ameacas == 0) {
      return _rng.nextDouble() < 0.85;
    }

    int qtdManilhas = maoIA.where((c) => c.valor == valorManilha).length;
    if (qtdManilhas >= 2) return _rng.nextDouble() < 0.75;
    if (forcaMelhor >= 101 && maoIA.length >= 2) {
      return _rng.nextDouble() < 0.55;
    }

    if (cartaMesaJogador != null) {
      int forcaJ = BaralhoTruco.calcularForca(cartaMesaJogador, valorManilha);
      if (forcaJ <= 2 && _rng.nextDouble() < 0.28) {
        return true;
      }
    }

    if (iaGanhouPrimeira && historicoRodadas.length == 2 && _rng.nextDouble() < 0.25) {
      return true;
    }

    return false;
  }

  bool aceitarTruco({
    required List<Carta> maoIA,
    required Carta? cartaMesaIA,
    required Carta? cartaMesaJogador,
    required String valorManilha,
    required List<String> historicoRodadas,
    required List<Carta> cartasVistas,
    required int valorProposto,
    required int pontosIA,
    required int pontosJogador,
  }) {
    if (pontosJogador + (valorProposto == 3 ? 1 : valorProposto - 3) >= 12) {
      return true;
    }

    List<Carta> cartasDisponiveis = [...maoIA];
    if (cartaMesaIA != null) cartasDisponiveis.add(cartaMesaIA);

    int scoreConfianca = 0;

    if (historicoRodadas.isNotEmpty && historicoRodadas.first == 'IA') {
      scoreConfianca += 35;
    } else if (historicoRodadas.isNotEmpty && historicoRodadas.first == 'J') {
      scoreConfianca -= 25;
    }

    for (var c in cartasDisponiveis) {
      int f = BaralhoTruco.calcularForca(c, valorManilha);
      int ameacas = contarCartasMaisFortesRestantes(
        carta: c,
        valorManilha: valorManilha,
        cartasVistas: cartasVistas,
        maoIA: cartasDisponiveis,
      );

      if (ameacas == 0) {
        scoreConfianca += 55;
      } else if (f >= 100) {
        scoreConfianca += 40;
      } else if (f >= 8) {
        scoreConfianca += 22;
      } else if (f >= 6) {
        scoreConfianca += 10;
      }
    }

    if (cartaMesaJogador != null && cartaMesaIA == null) {
      int forcaJ = BaralhoTruco.calcularForca(cartaMesaJogador, valorManilha);
      bool consegueMatar = cartasDisponiveis
          .any((c) => BaralhoTruco.calcularForca(c, valorManilha) > forcaJ);
      if (consegueMatar) {
        scoreConfianca += 25;
      } else {
        scoreConfianca -= 30;
      }
    }

    int exigencia = valorProposto == 3 ? 40 : (valorProposto == 6 ? 55 : 70);
    scoreConfianca += _rng.nextInt(21) - 10;

    return scoreConfianca >= exigencia;
  }

  /// Decide se a IA vai para o jogo na Mão de Onze dela
  bool aceitarMaoDeOnze(List<Carta> maoIA, String valorManilha) {
    int score = 0;
    for (var c in maoIA) {
      int f = BaralhoTruco.calcularForca(c, valorManilha);
      if (f >= 100) {
        score += 45; // Manilha
      } else if (f >= 8) {
        score += 25; // 2 ou 3
      } else if (f >= 6) {
        score += 10; // K ou A
      }
    }
    // Vai se tiver pelo menos 1 manilha ou um par bom (ex: 3 e 2)
    return score >= 45;
  }
}

// ==========================================
// TELA PRINCIPAL DO JOGO
// ==========================================

class TrucoMesaPage extends StatefulWidget {
  const TrucoMesaPage({super.key});

  @override
  State<TrucoMesaPage> createState() => _TrucoMesaPageState();
}

class _TrucoMesaPageState extends State<TrucoMesaPage> {
  final InteligenciaArtificialTruco _ia = InteligenciaArtificialTruco();

  // Placar da partida atual (até 12)
  int _pontosJogador = 0;
  int _pontosIA = 0;

  // Contador Geral de Partidas Ganhas
  int _partidasGanhasJogador = 0;
  int _partidasGanhasIA = 0;

  late Carta _vira;
  late String _valorManilha;
  List<Carta> _maoJogador = [];
  List<Carta> _maoIA = [];
  List<Carta> _cartasVistas = [];

  Carta? _cartaMesaJogador;
  Carta? _cartaMesaIA;

  List<String> _historicoRodadas = [];
  int _valorMao = 1;
  bool _vezDoJogador = true;
  bool _jogadorComecouAMao = true;
  bool _aguardandoAnimacao = false;
  String _mensagemStatus = 'Sua vez de jogar!';
  String _ultimoAPedirTruco = '';

  @override
  void initState() {
    super.initState();
    _iniciarNovaMao();
  }

  void _iniciarNovaMao() {
    if (_pontosJogador >= 12 || _pontosIA >= 12) {
      _finalizarPartida();
      return;
    }

    final baralho = BaralhoTruco.criarBaralhoEmbaralhado();
    bool ehMaoDeOnzeJogador = _pontosJogador == 11 && _pontosIA < 11;
    bool ehMaoDeOnzeIA = _pontosIA == 11 && _pontosJogador < 11;
    bool ehMaoDeFerro = _pontosJogador == 11 && _pontosIA == 11;

    setState(() {
      _vira = baralho.removeLast();
      _valorManilha = BaralhoTruco.descobrirValorManilha(_vira);
      _maoJogador = [baralho.removeLast(), baralho.removeLast(), baralho.removeLast()];
      _maoIA = [baralho.removeLast(), baralho.removeLast(), baralho.removeLast()];
      _cartasVistas = [_vira];

      _cartaMesaJogador = null;
      _cartaMesaIA = null;
      _historicoRodadas = [];
      _valorMao = (ehMaoDeOnzeJogador || ehMaoDeOnzeIA || ehMaoDeFerro) ? 3 : 1;
      _ultimoAPedirTruco = '';

      _vezDoJogador = _jogadorComecouAMao;
      _jogadorComecouAMao = !_jogadorComecouAMao;
    });

    // Verifica situações especiais de 11 pontos antes de liberar a jogada
    if (ehMaoDeOnzeJogador) {
      setState(() {
        _aguardandoAnimacao = true;
        _mensagemStatus = 'Mão de Onze! Decida se vai ou corre.';
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mostrarDialogoMaoDeOnzeJogador();
      });
      return;
    }

    if (ehMaoDeOnzeIA) {
      setState(() {
        _aguardandoAnimacao = true;
        _mensagemStatus = 'Mão de Onze da IA! Ela está avaliando as cartas...';
      });
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (!mounted) return;
        bool iaVai = _ia.aceitarMaoDeOnze(_maoIA, _valorManilha);
        if (iaVai) {
          setState(() {
            _aguardandoAnimacao = false;
            _mensagemStatus = _vezDoJogador
                ? 'IA VAI na Mão de Onze (vale 3)! Sua vez.'
                : 'IA VAI na Mão de Onze (vale 3)! Ela começa.';
          });
          if (!_vezDoJogador) _turnoDaIA();
        } else {
          setState(() {
            _pontosJogador += 1;
            _mensagemStatus = 'IA CORREU da Mão de Onze! +1 ponto para você!';
          });
          Future.delayed(const Duration(seconds: 2), _iniciarNovaMao);
        }
      });
      return;
    }

    setState(() {
      _aguardandoAnimacao = false;
      if (ehMaoDeFerro) {
        _mensagemStatus = _vezDoJogador
            ? '🔥 MÃO DE FERRO (11x11)! Sua vez!'
            : '🔥 MÃO DE FERRO (11x11)! IA começa...';
      } else {
        _mensagemStatus = _vezDoJogador ? 'Sua vez de jogar!' : 'IA está analisando o jogo...';
      }
    });

    if (!_vezDoJogador) {
      _turnoDaIA();
    }
  }

  void _mostrarDialogoMaoDeOnzeJogador() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ SUA MÃO DE ONZE!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Vira: $_vira (Manilha: $_valorManilha)'),
            const SizedBox(height: 12),
            const Text('Suas cartas para esta mão:'),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _maoJogador
                  .map((c) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: _buildCartaVisual(c, pequena: true),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Se aceitar, a mão vale 3 pontos.\nSe correr, a IA ganha 1 ponto.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _pontosIA += 1;
                _mensagemStatus = 'Você correu da Mão de Onze (+1 pt para IA).';
              });
              Future.delayed(const Duration(seconds: 2), _iniciarNovaMao);
            },
            child: const Text('Correr (+1 IA)', style: TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _aguardandoAnimacao = false;
                _mensagemStatus = _vezDoJogador
                    ? 'Você aceitou (vale 3)! Sua vez.'
                    : 'Você aceitou (vale 3)! IA começa...';
              });
              if (!_vezDoJogador) _turnoDaIA();
            },
            child: const Text('Ir para o Jogo!'),
          ),
        ],
      ),
    );
  }

  /// Botão para o jogador desistir da rodada/mão atual
  void _desistirDaRodada() {
    if (!_vezDoJogador || _aguardandoAnimacao) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Desistir da mão?'),
        content: Text(
          'Você vai correr desta mão e passar $_valorMao ponto(s) para a IA.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continuar Jogando'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade800),
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _aguardandoAnimacao = true;
                _pontosIA += _valorMao;
                _mensagemStatus = 'Você desistiu! IA ganhou +$_valorMao ponto(s).';
              });
              Future.delayed(const Duration(milliseconds: 1600), _iniciarNovaMao);
            },
            child: const Text('Desistir', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _jogarCartaJogador(int index) {
    if (!_vezDoJogador || _aguardandoAnimacao) return;

    setState(() {
      _cartaMesaJogador = _maoJogador.removeAt(index);
      _cartasVistas.add(_cartaMesaJogador!);
      _vezDoJogador = false;
    });

    if (_cartaMesaIA == null) {
      setState(() => _mensagemStatus = 'IA está pensando...');
      _turnoDaIA();
    } else {
      _avaliarRodada();
    }
  }

  Future<void> _turnoDaIA() async {
    setState(() => _aguardandoAnimacao = true);
    await Future.delayed(const Duration(milliseconds: 950));
    if (!mounted) return;

    if (_podePedirTruco('IA') &&
        _ia.querPedirTruco(
          maoIA: _maoIA,
          cartaMesaJogador: _cartaMesaJogador,
          valorManilha: _valorManilha,
          historicoRodadas: _historicoRodadas,
          cartasVistas: _cartasVistas,
          pontosIA: _pontosIA,
          pontosJogador: _pontosJogador,
        )) {
      setState(() => _aguardandoAnimacao = false);
      _iaPedeTruco();
      return;
    }

    int indiceEscolhido = _ia.escolherMelhorCarta(
      maoIA: _maoIA,
      cartaMesaJogador: _cartaMesaJogador,
      valorManilha: _valorManilha,
      historicoRodadas: _historicoRodadas,
      cartasVistas: _cartasVistas,
    );

    setState(() {
      _cartaMesaIA = _maoIA.removeAt(indiceEscolhido);
      _cartasVistas.add(_cartaMesaIA!);
      _aguardandoAnimacao = false;
    });

    if (_cartaMesaJogador == null) {
      setState(() {
        _vezDoJogador = true;
        _mensagemStatus = 'Sua vez de jogar!';
      });
    } else {
      _avaliarRodada();
    }
  }

  bool _podePedirTruco(String quem) {
    if (_pontosJogador == 11 || _pontosIA == 11) return false;
    if (_valorMao >= 12) return false;
    if (_ultimoAPedirTruco == quem) return false;
    return true;
  }

  int _proximoValorAposta() {
    if (_valorMao == 1) return 3;
    if (_valorMao == 3) return 6;
    if (_valorMao == 6) return 9;
    return 12;
  }

  String _nomeAposta(int valor) {
    switch (valor) {
      case 3:
        return 'TRUCO';
      case 6:
        return 'SEIS';
      case 9:
        return 'NOVE';
      case 12:
        return 'DOZE';
      default:
        return 'TRUCO';
    }
  }

  void _jogadorPedeTruco() {
    if (!_vezDoJogador || _aguardandoAnimacao || !_podePedirTruco('J')) return;

    int novoValor = _proximoValorAposta();
    setState(() {
      _aguardandoAnimacao = true;
      _mensagemStatus = 'Você pediu ${_nomeAposta(novoValor)}! IA avaliando...';
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;

      bool aceita = _ia.aceitarTruco(
        maoIA: _maoIA,
        cartaMesaIA: _cartaMesaIA,
        cartaMesaJogador: _cartaMesaJogador,
        valorManilha: _valorManilha,
        historicoRodadas: _historicoRodadas,
        cartasVistas: _cartasVistas,
        valorProposto: novoValor,
        pontosIA: _pontosIA,
        pontosJogador: _pontosJogador,
      );

      if (aceita) {
        setState(() {
          _valorMao = novoValor;
          _ultimoAPedirTruco = 'J';
          _aguardandoAnimacao = false;
          _mensagemStatus = 'IA ACEITOU! Valendo $_valorMao pontos! Sua vez.';
        });
      } else {
        setState(() {
          _mensagemStatus = 'IA CORREU! Você ganhou +$_valorMao ponto(s)!';
          _pontosJogador += _valorMao;
        });
        Future.delayed(const Duration(seconds: 2), _iniciarNovaMao);
      }
    });
  }

  void _iaPedeTruco() {
    int novoValor = _proximoValorAposta();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('🔥 IA PEDIU ${_nomeAposta(novoValor)}!'),
        content: Text('A mão passará a valer $novoValor pontos. Vai encarar?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _mensagemStatus = 'Você correu! IA ganhou +$_valorMao ponto(s).';
                _pontosIA += _valorMao;
              });
              Future.delayed(const Duration(seconds: 2), _iniciarNovaMao);
            },
            child: const Text('Correr', style: TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _valorMao = novoValor;
                _ultimoAPedirTruco = 'IA';
                _mensagemStatus = 'Você aceitou! Valendo $_valorMao!';
              });
              _turnoDaIA();
            },
            child: const Text('Aceitar!'),
          ),
        ],
      ),
    );
  }

  Future<void> _avaliarRodada() async {
    setState(() => _aguardandoAnimacao = true);

    int forcaJ = BaralhoTruco.calcularForca(_cartaMesaJogador!, _valorManilha);
    int forcaIA = BaralhoTruco.calcularForca(_cartaMesaIA!, _valorManilha);

    String resultadoRodada;
    if (forcaJ > forcaIA) {
      resultadoRodada = 'J';
      _mensagemStatus = 'Você venceu a rodada!';
    } else if (forcaIA > forcaJ) {
      resultadoRodada = 'IA';
      _mensagemStatus = 'IA venceu a rodada!';
    } else {
      resultadoRodada = 'E';
      _mensagemStatus = 'Empachou (Cangou)!';
    }

    setState(() {
      _historicoRodadas.add(resultadoRodada);
    });

    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;

    String? vencedorMao = _verificarVencedorDaMao();

    if (vencedorMao != null) {
      setState(() {
        if (vencedorMao == 'J') {
          _pontosJogador += _valorMao;
          _mensagemStatus = '🎉 Você levou a mão (+$_valorMao pts)!';
        } else if (vencedorMao == 'IA') {
          _pontosIA += _valorMao;
          _mensagemStatus = '🤖 IA levou a mão (+$_valorMao pts)!';
        } else {
          _mensagemStatus = 'Empate total! Ninguém pontua.';
        }
      });

      await Future.delayed(const Duration(seconds: 2));
      if (mounted) _iniciarNovaMao();
    } else {
      setState(() {
        _cartaMesaJogador = null;
        _cartaMesaIA = null;
        _aguardandoAnimacao = false;

        if (resultadoRodada == 'J') {
          _vezDoJogador = true;
        } else if (resultadoRodada == 'IA') {
          _vezDoJogador = false;
        }

        _mensagemStatus = _vezDoJogador ? 'Sua vez de jogar!' : 'IA está pensando...';
      });

      if (!_vezDoJogador) {
        _turnoDaIA();
      }
    }
  }

  String? _verificarVencedorDaMao() {
    int vitoriasJ = _historicoRodadas.where((r) => r == 'J').length;
    int vitoriasIA = _historicoRodadas.where((r) => r == 'IA').length;

    if (vitoriasJ == 2) return 'J';
    if (vitoriasIA == 2) return 'IA';

    if (_historicoRodadas.length == 2) {
      if (_historicoRodadas[0] == 'E' && _historicoRodadas[1] != 'E') {
        return _historicoRodadas[1];
      }
      if (_historicoRodadas[1] == 'E' && _historicoRodadas[0] != 'E') {
        return _historicoRodadas[0];
      }
    }

    if (_historicoRodadas.length == 3) {
      if (_historicoRodadas[2] == 'E') {
        return _historicoRodadas[0] != 'E' ? _historicoRodadas[0] : 'EMPATE_TOTAL';
      }
      if (vitoriasJ > vitoriasIA) return 'J';
      if (vitoriasIA > vitoriasJ) return 'IA';
    }

    return null;
  }

  void _finalizarPartida() {
    bool jogadorVenceu = _pontosJogador >= 12;
    setState(() {
      if (jogadorVenceu) {
        _partidasGanhasJogador++;
      } else {
        _partidasGanhasIA++;
      }
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(jogadorVenceu ? '🏆 VITÓRIA NA PARTIDA!' : '🤖 DERROTA NA PARTIDA!'),
        content: Text(
          jogadorVenceu
              ? 'Parabéns! Você venceu por $_pontosJogador a $_pontosIA!\n\nPlacar Geral: Você $_partidasGanhasJogador x $_partidasGanhasIA IA'
              : 'A IA venceu por $_pontosIA a $_pontosJogador.\n\nPlacar Geral: Você $_partidasGanhasJogador x $_partidasGanhasIA IA',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _pontosJogador = 0;
                _pontosIA = 0;
              });
              _iniciarNovaMao();
            },
            child: const Text('Próxima Partida'),
          ),
        ],
      ),
    );
  }

  void _zerarContadorGeral() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Zerar Placar Geral?'),
        content: const Text('Isso zerará o contador de partidas ganhas e a partida atual.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _partidasGanhasJogador = 0;
                _partidasGanhasIA = 0;
                _pontosJogador = 0;
                _pontosIA = 0;
              });
              _iniciarNovaMao();
            },
            child: const Text('Zerar Tudo'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF144519),
      appBar: AppBar(
        backgroundColor: Colors.black38,
        title: Column(
          children: [
            Text(
              'Você $_pontosJogador  x  $_pontosIA IA',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            Text(
              'Partidas: Você $_partidasGanhasJogador x $_partidasGanhasIA IA',
              style: const TextStyle(fontSize: 12, color: Colors.amberAccent),
            ),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.refresh, size: 22),
          tooltip: 'Zerar Placar Geral',
          onPressed: _zerarContadorGeral,
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: Chip(
                label: Text(
                  'Vale $_valorMao',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                backgroundColor: _valorMao > 1 ? Colors.red.shade800 : Colors.green.shade800,
              ),
            ),
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Cartas da IA
            Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _maoIA.length,
                  (index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0),
                    child: _buildVersoCarta(),
                  ),
                ),
              ),
            ),

            // Bolinhas das 3 rodadas
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                Color corBolinha = Colors.white24;
                if (index < _historicoRodadas.length) {
                  if (_historicoRodadas[index] == 'J') corBolinha = Colors.greenAccent;
                  if (_historicoRodadas[index] == 'IA') corBolinha = Colors.redAccent;
                  if (_historicoRodadas[index] == 'E') corBolinha = Colors.amber;
                }
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: corBolinha),
                );
              }),
            ),

            // Mesa (Vira + Cartas jogadas)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    const Text('VIRA', style: TextStyle(fontSize: 12, color: Colors.white70)),
                    const SizedBox(height: 4),
                    _buildCartaVisual(_vira, pequena: true),
                    const SizedBox(height: 4),
                    Text('Manilha: $_valorManilha',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                Row(
                  children: [
                    Column(
                      children: [
                        const Text('IA', style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 4),
                        _cartaMesaIA != null
                            ? _buildCartaVisual(_cartaMesaIA!)
                            : _buildEspacoVazioCarta(),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Column(
                      children: [
                        const Text('Você', style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 4),
                        _cartaMesaJogador != null
                            ? _buildCartaVisual(_cartaMesaJogador!)
                            : _buildEspacoVazioCarta(),
                      ],
                    ),
                  ],
                ),
              ],
            ),

            // Status
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _mensagemStatus,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),

            // Botões de Ação (Truco + Desistir) e Cartas do Jogador
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: (_vezDoJogador && !_aguardandoAnimacao && _podePedirTruco('J'))
                            ? _jogadorPedeTruco
                            : null,
                        icon: const Icon(Icons.local_fire_department, size: 20),
                        label: Text(
                          _podePedirTruco('J')
                              ? 'PEDIR ${_nomeAposta(_proximoValorAposta())}!'
                              : 'SEM TRUCO',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.amberAccent,
                          side: const BorderSide(color: Colors.amberAccent),
                        ),
                        onPressed: (_vezDoJogador && !_aguardandoAnimacao)
                            ? _desistirDaRodada
                            : null,
                        icon: const Icon(Icons.flag, size: 18),
                        label: Text('Correr (+$_valorMao IA)'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_maoJogador.length, (index) {
                      return GestureDetector(
                        onTap: () => _jogarCartaJogador(index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: _buildCartaVisual(_maoJogador[index]),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartaVisual(Carta carta, {bool pequena = false}) {
    bool ehManilha = carta.valor == _valorManilha;
    double largura = pequena ? 58 : 78;
    double altura = pequena ? 82 : 112;

    return Container(
      width: largura,
      height: altura,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: ehManilha ? Colors.amber.shade600 : Colors.grey.shade400,
          width: ehManilha ? 3 : 1.5,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black45, blurRadius: 4, offset: Offset(2, 2)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            carta.valor,
            style: TextStyle(
              fontSize: pequena ? 20 : 28,
              fontWeight: FontWeight.bold,
              color: carta.corNaipe,
            ),
          ),
          Text(
            carta.simboloNaipe,
            style: TextStyle(
              fontSize: pequena ? 22 : 30,
              color: carta.corNaipe,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVersoCarta() {
    return Container(
      width: 54,
      height: 76,
      decoration: BoxDecoration(
        color: Colors.blue.shade900,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: const Center(
        child: Icon(Icons.style, color: Colors.white54, size: 28),
      ),
    );
  }

  Widget _buildEspacoVazioCarta() {
    return Container(
      width: 78,
      height: 112,
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24, width: 1.5),
      ),
    );
  }
}