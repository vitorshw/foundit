import 'package:material_ui/material_ui.dart';

import '../controllers/item_controller.dart';
import '../models/item.dart';
import '../models/usuario.dart';
import '../utils/constantes.dart';
import '../utils/formatadores.dart';
import 'cartao_item.dart';
import 'detalhe_item_view.dart';
import 'item_form_view.dart';

class BuscaView extends StatefulWidget {
  final Usuario usuario;
  final ItemController itemController;
  final VoidCallback onAbrirMapa;

  const BuscaView({
    super.key,
    required this.usuario,
    required this.itemController,
    required this.onAbrirMapa,
  });

  @override
  State<BuscaView> createState() => _BuscaViewState();
}

class _BuscaViewState extends State<BuscaView> {
  final _nomeController = TextEditingController();
  final _localController = TextEditingController();
  final _dataController = TextEditingController();

  String? _tipoSelecionado;
  String? _dataSelecionada;
  List<String> _tipos = [];
  List<Item> _itens = [];
  bool _carregando = true;
  String? _erro;
  int _limite = itensPorPagina;

  @override
  void initState() {
    super.initState();
    _carregarTipos();
    _buscar();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _localController.dispose();
    _dataController.dispose();
    super.dispose();
  }

  Future<void> _carregarTipos() async {
    try {
      final tipos = await widget.itemController.listarTipos();
      if (!mounted) {
        return;
      }
      setState(() {
        _tipos = tipos;
        if (_tipoSelecionado != null && !_tipos.contains(_tipoSelecionado)) {
          _tipoSelecionado = null;
        }
      });
    } catch (_) {
      return;
    }
  }

  Future<void> _buscar() async {
    setState(() {
      _carregando = true;
      _erro = null;
      _limite = itensPorPagina;
    });
    try {
      final itens = await widget.itemController.buscar(
        nome: _nomeController.text,
        tipo: _tipoSelecionado,
        local: _localController.text,
        data: _dataSelecionada,
      );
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
        _erro = 'Não foi possível buscar os itens.';
      });
    }
  }

  Future<void> _escolherData() async {
    final inicial = _dataSelecionada == null
        ? DateTime.now()
        : DateTime.parse(_dataSelecionada!);
    final data = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (data == null) {
      return;
    }
    setState(() {
      _dataSelecionada = Formatadores.dataIso(data);
      _dataController.text = Formatadores.dataBr(_dataSelecionada!);
    });
  }

  void _limparData() {
    setState(() {
      _dataSelecionada = null;
      _dataController.clear();
    });
  }

  void _limpar() {
    _nomeController.clear();
    _localController.clear();
    _dataController.clear();
    setState(() {
      _tipoSelecionado = null;
      _dataSelecionada = null;
    });
    _buscar();
  }

  Future<void> _abrirDetalhe(Item item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetalheItemView(
          item: item,
          usuario: widget.usuario,
          itemController: widget.itemController,
          permitirEdicao: false,
          onAbrirMapa: widget.onAbrirMapa,
        ),
      ),
    );
    _buscar();
  }

  Future<void> _abrirCadastro() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemFormView(
          usuario: widget.usuario,
          itemController: widget.itemController,
        ),
      ),
    );
    _carregarTipos();
    _buscar();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _nomeController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _buscar(),
                    decoration: const InputDecoration(
                      labelText: 'Nome do objeto',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Tipo',
                            prefixIcon: Icon(Icons.grid_view),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: _tipoSelecionado ?? 'todos',
                              items: [
                                const DropdownMenuItem<String>(
                                  value: 'todos',
                                  child: Text('Todos'),
                                ),
                                ..._tipos.map(
                                  (tipo) => DropdownMenuItem<String>(
                                    value: tipo,
                                    child: Text(
                                      tipo,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (valor) {
                                setState(() {
                                  _tipoSelecionado =
                                      valor == 'todos' ? null : valor;
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _localController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _buscar(),
                          decoration: const InputDecoration(
                            labelText: 'Local',
                            prefixIcon: Icon(Icons.place_outlined),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _dataController,
                    readOnly: true,
                    onTap: _escolherData,
                    decoration: InputDecoration(
                      labelText: 'Data',
                      prefixIcon: const Icon(Icons.calendar_today_outlined),
                      suffixIcon: _dataSelecionada == null
                          ? null
                          : IconButton(
                              onPressed: _limparData,
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _carregando ? null : _limpar,
                          child: const Text('Limpar'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _carregando ? null : _buscar,
                          child: const Text('Buscar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: _construirResultados()),
        ],
      ),
    );
  }

  Widget _construirResultados() {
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
               const Text(
                'Nenhum item encontrado.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _abrirCadastro,
                icon: const Icon(Icons.add),
                label: const Text('Cadastrar item perdido'),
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
      onRefresh: _buscar,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        itemCount: visiveis + (temMais ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, indice) {
          if (indice < visiveis) {
            final item = _itens[indice];
            return CartaoItem(
              item: item,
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
