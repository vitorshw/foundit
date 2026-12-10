import 'package:material_ui/material_ui.dart';

import '../controllers/item_controller.dart';
import '../models/item.dart';
import '../utils/constantes.dart';

class AdminTiposView extends StatefulWidget {
  const AdminTiposView({super.key});

  @override
  State<AdminTiposView> createState() => _AdminTiposViewState();
}

class _AdminTiposViewState extends State<AdminTiposView> {
  final _itemController = ItemController();
  final _nomeController = TextEditingController();

  List<TipoUso> _tipos = [];
  bool _carregando = true;
  bool _salvando = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final tipos = await _itemController.listarTiposComUso();
      if (!mounted) {
        return;
      }
      setState(() {
        _tipos = tipos;
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _carregando = false;
        _erro = 'Não foi possível carregar os tipos.';
      });
    }
  }

  Future<void> _adicionar() async {
    if (_salvando) {
      return;
    }
    setState(() {
      _salvando = true;
    });
    final erro = await _itemController.adicionarTipo(_nomeController.text);
    if (!mounted) {
      return;
    }
    setState(() {
      _salvando = false;
    });
    if (erro != null) {
      _mostrarMensagem(erro);
      return;
    }
    _nomeController.clear();
    _mostrarMensagem('Tipo adicionado com sucesso.');
    await _carregar();
  }

  Future<void> _excluir(TipoUso tipo) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir este tipo?'),
          content: Text('O tipo "${tipo.nome}" será removido das opções.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: corPerdido),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
    if (confirmar != true) {
      return;
    }
    final erro = await _itemController.excluirTipo(tipo.nome);
    if (!mounted) {
      return;
    }
    if (erro != null) {
      _mostrarMensagem(erro);
      return;
    }
    _mostrarMensagem('Tipo excluído com sucesso.');
    await _carregar();
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tipos de objeto'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _carregar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: corPrincipal.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.grid_view, color: corPrincipal),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Gerencie os tipos oferecidos ao cadastrar e buscar itens.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE1E7EA)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Novo tipo',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _nomeController,
                      maxLength: 40,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _adicionar(),
                      decoration: const InputDecoration(
                        labelText: 'Nome do tipo',
                        hintText: 'Ex.: Bolsa, Instrumento musical',
                        prefixIcon: Icon(Icons.grid_view),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _salvando ? null : _adicionar,
                      icon: const Icon(Icons.add),
                      label: const Text('Adicionar tipo'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Tipos cadastrados',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              if (_carregando)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_erro != null)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _erro!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54),
                  ),
                )
              else if (_tipos.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Nenhum tipo cadastrado.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                )
              else
                ..._tipos.map(
                  (tipo) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFE1E7EA),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: corPrincipal.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.grid_view,
                              color: corPrincipal,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tipo.nome,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  tipo.quantidadeItens == 1
                                      ? '1 item neste tipo'
                                      : '${tipo.quantidadeItens} itens neste tipo',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: tipo.quantidadeItens == 0
                                ? () => _excluir(tipo)
                                : null,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: corPerdido,
                              side: BorderSide(
                                color: tipo.quantidadeItens == 0
                                    ? corPerdido
                                    : Colors.black26,
                              ),
                            ),
                            child: const Text('Excluir'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              const Text(
                'Tipos em uso por algum item não podem ser excluídos. É preciso manter pelo menos um tipo.',
                style: TextStyle(fontSize: 12, color: Colors.black45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
