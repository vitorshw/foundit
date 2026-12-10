import 'package:material_ui/material_ui.dart';

import '../controllers/item_controller.dart';
import '../models/item.dart';
import '../models/usuario.dart';
import '../utils/constantes.dart';
import 'admin_detalhe_item_view.dart';
import 'cartao_item.dart';
import 'item_form_view.dart';

class AdminHistoricoView extends StatefulWidget {
  final Usuario usuario;
  final String? filtroInicial;

  const AdminHistoricoView({
    super.key,
    required this.usuario,
    this.filtroInicial,
  });

  @override
  State<AdminHistoricoView> createState() => _AdminHistoricoViewState();
}

class _AdminHistoricoViewState extends State<AdminHistoricoView> {
  final _itemController = ItemController();

  List<Item> _itens = [];
  Set<int> _idsSolicitados = {};
  Map<String, int> _resumo = {};
  String _filtro = 'todos';
  int _limite = itensPorPagina;
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    final filtros = ['todos', 'perdido', 'achado', 'entregue', 'solicitado'];
    if (filtros.contains(widget.filtroInicial)) {
      _filtro = widget.filtroInicial!;
    }
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
      _limite = itensPorPagina;
    });
    try {
      final itens = await _itemController.listarTodos();
      final ids = await _itemController.idsComSolicitacoes();
      final resumo = await _itemController.resumo();
      if (!mounted) {
        return;
      }
      setState(() {
        _itens = itens;
        _idsSolicitados = ids;
        _resumo = resumo;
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

  List<Item> get _filtrados {
    switch (_filtro) {
      case 'perdido':
        return _itens.where((item) => item.status == 'perdido').toList();
      case 'achado':
        return _itens.where((item) => item.status == 'achado').toList();
      case 'entregue':
        return _itens.where((item) => item.status == 'entregue').toList();
      case 'solicitado':
        return _itens
            .where(
              (item) =>
                  item.status == 'achado' &&
                  item.id != null &&
                  _idsSolicitados.contains(item.id),
            )
            .toList();
      default:
        return _itens;
    }
  }

  int _quantidade(String filtro) {
    if (filtro == 'todos') {
      return _itens.length;
    }
    if (filtro == 'solicitado') {
      return _resumo['solicitados'] ?? 0;
    }
    return _resumo[filtro] ?? 0;
  }

  void _mudarFiltro(String filtro) {
    setState(() {
      _filtro = filtro;
      _limite = itensPorPagina;
    });
  }

  Future<void> _abrirCadastroAchado() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemFormView(
          usuario: widget.usuario,
          itemController: _itemController,
          achado: true,
        ),
      ),
    );
    _carregar();
  }

  Future<void> _abrirDetalhe(Item item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminDetalheItemView(
          item: item,
          usuario: widget.usuario,
        ),
      ),
    );
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico do administrador'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirCadastroAchado,
        icon: const Icon(Icons.add),
        label: const Text('Cadastrar item achado'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _filtrados.length == 1
                        ? '1 registro'
                        : '${_filtrados.length} registros',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _chip('todos', 'Todos'),
                        const SizedBox(width: 6),
                        _chip('perdido', 'Perdidos'),
                        const SizedBox(width: 6),
                        _chip('achado', 'Achados'),
                        const SizedBox(width: 6),
                        _chip('entregue', 'Entregues'),
                        const SizedBox(width: 6),
                        _chip('solicitado', 'Solicitados'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _construirConteudo()),
          ],
        ),
      ),
    );
  }

  Widget _chip(String valor, String rotulo) {
    return ChoiceChip(
      label: Text('$rotulo (${_quantidade(valor)})'),
      selected: _filtro == valor,
      onSelected: (_) => _mudarFiltro(valor),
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
    final itens = _filtrados;
    if (itens.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.inbox_outlined, size: 64, color: Colors.black26),
              const SizedBox(height: 12),
              Text(
                _filtro == 'todos'
                    ? 'Nenhum registro ainda.'
                    : 'Nenhum registro neste filtro.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _abrirCadastroAchado,
                icon: const Icon(Icons.add),
                label: const Text('Cadastrar item achado'),
              ),
            ],
          ),
        ),
      );
    }

    final visiveis = itens.length > _limite ? _limite : itens.length;
    final restantes = itens.length - visiveis;
    final proximos =
        restantes > itensPorPagina ? itensPorPagina : restantes;
    final temMais = restantes > 0;

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
        itemCount: visiveis + (temMais ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, indice) {
          if (indice < visiveis) {
            final item = itens[indice];
            return CartaoItem(
              item: item,
              mostrarRegistro: true,
              mostrarSolicitado: item.id != null &&
                  _idsSolicitados.contains(item.id),
              onTap: () => _abrirDetalhe(item),
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Text(
                  'Mostrando $visiveis de ${itens.length}',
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
