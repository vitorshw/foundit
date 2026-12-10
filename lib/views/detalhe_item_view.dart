import 'package:material_ui/material_ui.dart';

import '../controllers/item_controller.dart';
import '../models/item.dart';
import '../models/usuario.dart';
import '../utils/constantes.dart';
import '../utils/formatadores.dart';
import 'cartao_item.dart';
import 'item_form_view.dart';

class DetalheItemView extends StatefulWidget {
  final Item item;
  final Usuario usuario;
  final ItemController itemController;
  final bool permitirEdicao;
  final VoidCallback onAbrirMapa;

  const DetalheItemView({
    super.key,
    required this.item,
    required this.usuario,
    required this.itemController,
    this.permitirEdicao = false,
    required this.onAbrirMapa,
  });

  @override
  State<DetalheItemView> createState() => _DetalheItemViewState();
}

class _DetalheItemViewState extends State<DetalheItemView> {
  late Item _item;
  bool _solicitou = false;
  bool _carregandoSolicitacao = false;
  bool _processando = false;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
    _carregarSolicitacao();
  }

  Future<void> _carregarSolicitacao() async {
    if (_item.status != 'achado' || _item.id == null) {
      return;
    }
    setState(() {
      _carregandoSolicitacao = true;
    });
    final existe = await widget.itemController.existeSolicitacao(
      _item.id!,
      widget.usuario.id!,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _solicitou = existe;
      _carregandoSolicitacao = false;
    });
  }

  Future<void> _solicitar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Solicitar devolução?'),
          content: Text(
            'Você confirma a solicitação de devolução de "${_item.nome}"? '
            'O pedido ficará registrado para o administrador.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Voltar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Sim, solicitar'),
            ),
          ],
        );
      },
    );
    if (confirmar != true) {
      return;
    }
    setState(() {
      _processando = true;
    });
    final erro = await widget.itemController.solicitar(
      _item.id!,
      widget.usuario.id!,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _processando = false;
    });
    if (erro != null) {
      _mostrarMensagem(erro);
      return;
    }
    setState(() {
      _solicitou = true;
    });
    _mostrarMensagem('Solicitação registrada!');
  }

  Future<void> _cancelarSolicitacao() async {
    setState(() {
      _processando = true;
    });
    final erro = await widget.itemController.cancelarSolicitacao(
      _item.id!,
      widget.usuario.id!,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _processando = false;
    });
    if (erro != null) {
      _mostrarMensagem(erro);
      return;
    }
    setState(() {
      _solicitou = false;
    });
    _mostrarMensagem('Solicitação cancelada.');
  }

  Future<void> _editar() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemFormView(
          item: _item,
          usuario: widget.usuario,
          itemController: widget.itemController,
        ),
      ),
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _excluir() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir este item?'),
          content: const Text('Essa ação não pode ser desfeita.'),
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
    setState(() {
      _processando = true;
    });
    final erro = await widget.itemController.excluir(_item);
    if (!mounted) {
      return;
    }
    if (erro != null) {
      setState(() {
        _processando = false;
      });
      _mostrarMensagem(erro);
      return;
    }
    Navigator.of(context).pop();
  }

  void _irParaMapa() {
    widget.onAbrirMapa();
    Navigator.of(context).pop();
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final podeEditar = widget.permitirEdicao &&
        _item.registradoPor == widget.usuario.id &&
        _item.status == 'perdido';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do item'),
      ),
      body: SafeArea(
        child: _processando
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE1E7EA)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SeloStatus(status: _item.status),
                          const SizedBox(height: 10),
                          Text(
                            _item.nome,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_item.tipo} • ${_item.local}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE1E7EA)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _linha(
                            'Tipo de registro',
                            Formatadores.statusRotulo(_item.tipoRegistro),
                          ),
                          _linha('Descrição', _item.descricao),
                          _linha('Local', _item.local),
                          _linha('Data', Formatadores.dataBr(_item.data)),
                          _linha('Horário', _item.horario),
                          _linha(
                            'Data do registro',
                            Formatadores.dataBr(_item.dataRegistro),
                          ),
                          if (_item.dataDevolucao != null)
                            _linha(
                              'Data da devolução',
                              Formatadores.dataBr(_item.dataDevolucao!),
                            ),
                        ],
                      ),
                    ),
                    if (_item.status == 'achado') ...[
                      const SizedBox(height: 12),
                      _construirSolicitacao(),
                    ],
                    if (podeEditar) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _processando ? null : _editar,
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Editar'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _processando ? null : _excluir,
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Excluir'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: corPerdido,
                                side: const BorderSide(color: corPerdido),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  Widget _construirSolicitacao() {
    if (_carregandoSolicitacao) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (!_solicitou) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: corAchado.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: corAchado.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Text(
                  'Este item foi encontrado',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Se o item é seu, registre uma solicitação de devolução. O administrador verá o pedido e você receberá as orientações de retirada.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _processando ? null : _solicitar,
              child: const Text('Solicitar devolução'),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _construirRetirada(),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _processando ? null : _cancelarSolicitacao,
          style: OutlinedButton.styleFrom(
            foregroundColor: corPerdido,
            side: const BorderSide(color: corPerdido),
          ),
          child: const Text('Cancelar solicitação'),
        ),
      ],
    );
  }

  Widget _construirRetirada() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: corDestaque.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corDestaque.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text(
                'Como retirar',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _item.nome,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text('$empresaRetirada - $setorRetirada'),
          const SizedBox(height: 2),
          Text(enderecoRetirada),
          const SizedBox(height: 2),
          Text(horarioRetirada),
          const SizedBox(height: 6),
          Text(
            orientacoesRetirada,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _irParaMapa,
            child: const Text('Ver no mapa'),
          ),
        ],
      ),
    );
  }

  Widget _linha(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 11, color: Colors.black45),
          ),
          const SizedBox(height: 2),
          Text(valor, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
