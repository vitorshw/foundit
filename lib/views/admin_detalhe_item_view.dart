import 'package:material_ui/material_ui.dart';

import '../controllers/item_controller.dart';
import '../models/item.dart';
import '../models/usuario.dart';
import '../utils/constantes.dart';
import '../utils/formatadores.dart';
import '../utils/validadores.dart';
import 'cartao_item.dart';
import 'item_form_view.dart';

class AdminDetalheItemView extends StatefulWidget {
  final Item item;
  final Usuario usuario;

  const AdminDetalheItemView({
    super.key,
    required this.item,
    required this.usuario,
  });

  @override
  State<AdminDetalheItemView> createState() => _AdminDetalheItemViewState();
}

class _AdminDetalheItemViewState extends State<AdminDetalheItemView> {
  final _itemController = ItemController();

  late Item _item;
  List<Solicitacao> _solicitacoes = [];
  bool _carregandoSolicitacoes = false;
  bool _processando = false;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
    _carregarSolicitacoes();
  }

  Future<void> _carregarSolicitacoes() async {
    if (_item.status != 'achado' || _item.id == null) {
      return;
    }
    setState(() {
      _carregandoSolicitacoes = true;
    });
    final solicitacoes = await _itemController.listarSolicitacoes(_item.id!);
    if (!mounted) {
      return;
    }
    setState(() {
      _solicitacoes = solicitacoes;
      _carregandoSolicitacoes = false;
    });
  }

  Future<void> _editar() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemFormView(
          item: _item,
          usuario: widget.usuario,
          itemController: _itemController,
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
    final erro = await _itemController.excluir(_item);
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

  Future<void> _marcarEntregue() async {
    final formKey = GlobalKey<FormState>();
    final nomeController = TextEditingController();
    final emailController = TextEditingController();

    final dados = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Marcar como entregue'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nomeController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nome de quem retirou',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (valor) {
                    if (valor == null || valor.trim().length < 3) {
                      return 'Informe o nome completo de quem retirou.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'E-mail de quem retirou',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: Validadores.email,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(dialogContext).pop({
                    'nome': nomeController.text,
                    'email': emailController.text,
                  });
                }
              },
              child: const Text('Entregar'),
            ),
          ],
        );
      },
    );

    nomeController.dispose();
    emailController.dispose();
    if (dados == null) {
      return;
    }
    setState(() {
      _processando = true;
    });
    final erro = await _itemController.marcarEntregue(
      _item.id!,
      dados['nome']!,
      dados['email']!,
    );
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

  Future<void> _recusar(Solicitacao solicitacao) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Recusar solicitação?'),
          content: Text(
            'A solicitação de ${solicitacao.usuarioNome} será removida. '
            'O usuário poderá solicitar novamente.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Voltar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: corPerdido),
              child: const Text('Recusar'),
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
    final erro = await _itemController.recusarSolicitacao(
      _item.id!,
      solicitacao.usuarioId,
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
    await _carregarSolicitacoes();
    _mostrarMensagem('Solicitação recusada.');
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
                          border: Border.all(
                            color: const Color(0xFFE1E7EA),
                          ),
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
                          border: Border.all(
                            color: const Color(0xFFE1E7EA),
                          ),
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
                            if (_item.retiradoPorNome != null)
                              _linha(
                                'Retirado por',
                                '${_item.retiradoPorNome} (${_item.retiradoPorEmail ?? ''})',
                              ),
                          ],
                        ),
                      ),
                      if (_item.status == 'achado') ...[
                        const SizedBox(height: 12),
                        _construirSolicitacoes(),
                      ],
                      if (_item.status == 'entregue') ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: corEntregue.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: corEntregue.withValues(alpha: 0.35),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.check_circle_outline,
                                  color: corEntregue),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Item entregue. Não pode mais ser editado, excluído ou entregue novamente.',
                                  style: TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (_item.status != 'entregue') ...[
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
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _processando ? null : _marcarEntregue,
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Marcar como entregue'),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
    );
  }

  Widget _construirSolicitacoes() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE1E7EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.notifications_active_outlined, color: corDestaque),
              SizedBox(width: 8),
              Text(
                'Solicitações de devolução',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_carregandoSolicitacoes)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_solicitacoes.isEmpty)
            const Text(
              'Nenhuma solicitação registrada para este item.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            )
          else
            ..._solicitacoes.map(
              (solicitacao) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F9FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              solicitacao.usuarioNome,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              solicitacao.usuarioEmail,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                            Text(
                              'Solicitado em ${Formatadores.dataBr(solicitacao.criadaEm)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: _processando
                            ? null
                            : () => _recusar(solicitacao),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: corPerdido,
                          side: const BorderSide(color: corPerdido),
                        ),
                        child: const Text('Recusar'),
                      ),
                    ],
                  ),
                ),
              ),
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
