import 'package:material_ui/material_ui.dart';

import '../controllers/item_controller.dart';
import '../models/item.dart';
import '../models/usuario.dart';
import '../utils/constantes.dart';
import 'cartao_item.dart';
import 'detalhe_item_view.dart';

class HistoricoView extends StatefulWidget {
  final Usuario usuario;
  final ItemController itemController;
  final VoidCallback onAbrirMapa;

  const HistoricoView({
    super.key,
    required this.usuario,
    required this.itemController,
    required this.onAbrirMapa,
  });

  @override
  State<HistoricoView> createState() => _HistoricoViewState();
}

class _HistoricoViewState extends State<HistoricoView> {
  List<Item> _itens = [];
  bool _carregando = true;
  String? _erro;
  int _limite = itensPorPagina;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
      _limite = itensPorPagina;
    });
    try {
      final itens = await widget.itemController.listarMeus(widget.usuario.id!);
      if (!mounted) {
        return;
      }
      setState(() {
        _itens = itens;
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _carregando = false;
        _erro = 'Não foi possível carregar o histórico.';
      });
    }
  }

  Future<void> _abrirDetalhe(Item item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetalheItemView(
          item: item,
          usuario: widget.usuario,
          itemController: widget.itemController,
          permitirEdicao: true,
          onAbrirMapa: widget.onAbrirMapa,
        ),
      ),
    );
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _itens.length == 1
                    ? '1 item registrado'
                    : '${_itens.length} itens registrados',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(child: _construirConteudo()),
        ],
      ),
    );
  }

  Widget _construirConteudo() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _erro!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
        ),
      );
    }
    if (_itens.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.history, size: 64, color: Colors.black26),
              const SizedBox(height: 12),
              const Text(
                'Você ainda não registrou nenhum item.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
      );
    }

    final visiveis = _itens.length > _limite ? _limite : _itens.length;
    final restantes = _itens.length - visiveis;
    final proximos =
        restantes > itensPorPagina ? itensPorPagina : restantes;
    final temMais = restantes > 0;

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        itemCount: visiveis + (temMais ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, indice) {
          if (indice < visiveis) {
            final item = _itens[indice];
            return CartaoItem(
              item: item,
              mostrarRegistro: true,
              onTap: () => _abrirDetalhe(item),
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Text(
                  'Mostrando $visiveis de ${_itens.length}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _limite += itensPorPagina;
                    });
                  },
                  icon: const Icon(Icons.expand_more),
                  label: Text('Mostrar mais $proximos'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
