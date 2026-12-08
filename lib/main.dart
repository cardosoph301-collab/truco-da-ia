import 'package:flutter/material.dart';

void main() {
  runApp(const TrucoApp());
}

class TrucoApp extends StatelessWidget {
  const TrucoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Marcador de Truco',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B5E20), // Verde mesa de baralho
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const TrucoHomePage(),
    );
  }
}

class TrucoHomePage extends StatefulWidget {
  const TrucoHomePage({super.key});

  @override
  State<TrucoHomePage> createState() => _TrucoHomePageState();
}

class _TrucoHomePageState extends State<TrucoHomePage> {
  String _nomeNos = 'Nós';
  String _nomeEles = 'Eles';

  int _pontosNos = 0;
  int _pontosEles = 0;

  int _vitoriasNos = 0;
  int _vitoriasEles = 0;

  // Valor atual da rodada (1 = Normal, 3 = Truco, 6 = Seis, 9 = Nove, 12 = Doze)
  int _valorRodada = 1;

  void _adicionarPontos(bool isNos, int pontos) {
    setState(() {
      if (isNos) {
        _pontosNos += pontos;
      } else {
        _pontosEles += pontos;
      }
      // Reseta o valor da aposta para 1 após pontuar
      _valorRodada = 1;
      _verificarVencedor();
    });
  }

  void _removerUmPonto(bool isNos) {
    setState(() {
      if (isNos && _pontosNos > 0) {
        _pontosNos--;
      } else if (!isNos && _pontosEles > 0) {
        _pontosEles--;
      }
    });
  }

  void _aumentarAposta() {
    setState(() {
      if (_valorRodada == 1) {
        _valorRodada = 3;
      } else if (_valorRodada == 3) {
        _valorRodada = 6;
      } else if (_valorRodada == 6) {
        _valorRodada = 9;
      } else if (_valorRodada == 9) {
        _valorRodada = 12;
      } else {
        _valorRodada = 1; // Volta para 1 se clicar novamente no 12
      }
    });
  }

  String _textoBotaoTruco() {
    switch (_valorRodada) {
      case 1:
        return 'TRUCO! (+3)';
      case 3:
        return 'SEIS! (+6)';
      case 6:
        return 'NOVE! (+9)';
      case 9:
        return 'DOZE! (+12)';
      default:
        return 'VALENDO 12! (Resetar)';
    }
  }

  void _verificarVencedor() {
    if (_pontosNos >= 12) {
      _vitoriasNos++;
      _mostrarDialogoVitoria(_nomeNos);
    } else if (_pontosEles >= 12) {
      _vitoriasEles++;
      _mostrarDialogoVitoria(_nomeEles);
    }
  }

  void _mostrarDialogoVitoria(String vencedor) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('🏆 Fim de Jogo!'),
        content: Text(
          '$vencedor venceram a partida!',
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _novaPartida();
            },
            child: const Text('Nova Partida'),
          ),
        ],
      ),
    );
  }

  void _novaPartida() {
    setState(() {
      _pontosNos = 0;
      _pontosEles = 0;
      _valorRodada = 1;
    });
  }

  void _zerarTudo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Zerar Placar Geral?'),
        content: const Text('Isso vai zerar os pontos atuais e o histórico de vitórias.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _pontosNos = 0;
                _pontosEles = 0;
                _vitoriasNos = 0;
                _vitoriasEles = 0;
                _valorRodada = 1;
              });
            },
            child: const Text('Zerar'),
          ),
        ],
      ),
    );
  }

  void _editarNome(bool isNos) {
    final controller = TextEditingController(text: isNos ? _nomeNos : _nomeEles);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Alterar nome da dupla'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 12,
          decoration: const InputDecoration(hintText: 'Digite o nome'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() {
                  if (isNos) {
                    _nomeNos = controller.text.trim();
                  } else {
                    _nomeEles = controller.text.trim();
                  }
                });
              }
              Navigator.of(context).pop();
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool maoDeOnze = (_pontosNos == 11 || _pontosEles == 11) &&
        !(_pontosNos == 11 && _pontosEles == 11);
    final bool maoDeFerro = _pontosNos == 11 && _pontosEles == 11;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marcador de Truco'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Zerar tudo',
            onPressed: _zerarTudo,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Aviso de Mão de Onze / Mão de Ferro
              if (maoDeFerro)
                _buildBannerAviso('🔥 MÃO DE FERRO! Cartas no escuro! 🔥', Colors.red.shade900)
              else if (maoDeOnze)
                _buildBannerAviso('⚠️ MÃO DE ONZE! Vale 3 pontos! ⚠️', Colors.amber.shade900),

              const SizedBox(height: 10),

              // Área principal dos placares
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _buildColunaTime(
                        nome: _nomeNos,
                        pontos: _pontosNos,
                        vitorias: _vitoriasNos,
                        isNos: true,
                        corDestaque: Colors.greenAccent.shade400,
                      ),
                    ),
                    const VerticalDivider(width: 24, thickness: 1),
                    Expanded(
                      child: _buildColunaTime(
                        nome: _nomeEles,
                        pontos: _pontosEles,
                        vitorias: _vitoriasEles,
                        isNos: false,
                        corDestaque: Colors.orangeAccent.shade200,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Botão Central de Truco / Seis / Nove / Doze
              SizedBox(
                width: double.infinity,
                height: 64,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _valorRodada > 1 ? Colors.red.shade700 : Colors.green.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: maoDeFerro || maoDeOnze ? null : _aumentarAposta,
                  icon: const Icon(Icons.local_fire_department, size: 28),
                  label: Text(
                    maoDeFerro || maoDeOnze ? 'NÃO PODE TRUCAR' : _textoBotaoTruco(),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBannerAviso(String texto, Color cor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        texto,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
      ),
    );
  }

  Widget _buildColunaTime({
    required String nome,
    required int pontos,
    required int vitorias,
    required bool isNos,
    required Color corDestaque,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Nome do time (clicável para editar) e contador de vitórias
        Column(
          children: [
            InkWell(
              onTap: () => _editarNome(isNos),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        nome,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.edit, size: 16, color: Colors.grey),
                  ],
                ),
              ),
            ),
            Text(
              'Vitórias: $vitorias',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade400),
            ),
          ],
        ),

        // Mostrador Gigante de Pontos
        Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: corDestaque.withOpacity(0.4), width: 2),
          ),
          child: Text(
            '$pontos',
            style: TextStyle(
              fontSize: 84,
              fontWeight: FontWeight.w900,
              color: corDestaque,
            ),
          ),
        ),

        // Botões de +Pontos e -1
        Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 60,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: corDestaque.withOpacity(0.2),
                  foregroundColor: corDestaque,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => _adicionarPontos(isNos, _valorRodada),
                child: Text(
                  '+$_valorRodada',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: pontos > 0 ? () => _removerUmPonto(isNos) : null,
                child: const Text('-1 ponto', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}