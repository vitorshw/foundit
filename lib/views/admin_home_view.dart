import 'package:material_ui/material_ui.dart';

import '../controllers/autenticacao_controller.dart';
import '../controllers/item_controller.dart';
import '../models/usuario.dart';
import '../utils/constantes.dart';
import 'admin_historico_view.dart';
import 'login_view.dart';
import 'admin_tipos_view.dart';
import 'item_form_view.dart';

class AdminHomeView extends StatefulWidget {
  final Usuario usuario;

  const AdminHomeView({super.key, required this.usuario});

  @override
  State<AdminHomeView> createState() => _AdminHomeViewState();
}

class _AdminHomeViewState extends State<AdminHomeView> {
  final _authController = AutenticacaoController();
  final _itemController = ItemController();

  Map<String, int> _resumo = {};
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarResumo();
  }

  Future<void> _carregarResumo() async {
    setState(() {
      _carregando = true;
    });
    try {
      final resumo = await _itemController.resumo();
      if (!mounted) {
        return;
      }
      setState(() {
        _resumo = resumo;
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _carregando = false;
      });
    }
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
    _carregarResumo();
  }

  Future<void> _abrirHistorico(String? filtro) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminHistoricoView(
          usuario: widget.usuario,
          filtroInicial: filtro,
        ),
      ),
    );
    _carregarResumo();
  }

  Future<void> _abrirTipos() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const AdminTiposView(),
      ),
    );
    _carregarResumo();
  }

  Future<void> _sair() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sair da conta?'),
          content: const Text(
            'Você precisará entrar novamente para acessar o painel.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Sair'),
            ),
          ],
        );
      },
    );
    if (confirmar != true) {
      return;
    }
    await _authController.sair();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginView()),
      (rota) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final perdidos = _resumo['perdido'] ?? 0;
    final achados = _resumo['achado'] ?? 0;
    final entregues = _resumo['entregue'] ?? 0;
    final solicitados = _resumo['solicitados'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Found.it'),
            Text(
              'Olá, ${widget.usuario.primeiroNome}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              _sair();
            },
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirCadastroAchado,
        icon: const Icon(Icons.add),
        label: const Text('Cadastrar item achado'),
      ),
      body: RefreshIndicator(
        onRefresh: _carregarResumo,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            const Text(
              'Painel do administrador',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Gerencie itens achados, solicitações e devoluções do Found.it.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            if (_carregando) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.35,
              children: [
                _resumoTile(
                  titulo: 'Perdidos',
                  quantidade: perdidos,
                  icone: Icons.search,
                  cor: corPerdido,
                  onTap: () => _abrirHistorico('perdido'),
                ),
                _resumoTile(
                  titulo: 'Achados',
                  quantidade: achados,
                  icone: Icons.inventory_2_outlined,
                  cor: corAchado,
                  onTap: () => _abrirHistorico('achado'),
                ),
                _resumoTile(
                  titulo: 'Entregues',
                  quantidade: entregues,
                  icone: Icons.check_circle_outline,
                  cor: corEntregue,
                  onTap: () => _abrirHistorico('entregue'),
                ),
                _resumoTile(
                  titulo: 'Solicitações',
                  quantidade: solicitados,
                  icone: Icons.notifications_active_outlined,
                  cor: corDestaque,
                  destaque: solicitados > 0,
                  onTap: () => _abrirHistorico('solicitado'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Atalhos',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            _acaoCard(
              icone: Icons.add_circle_outline,
              titulo: 'Cadastrar item achado',
              subtitulo:
                  'Registre um objeto encontrado para que o dono consiga localizá-lo.',
              onTap: _abrirCadastroAchado,
            ),
            const SizedBox(height: 8),
            _acaoCard(
              icone: Icons.history,
              titulo: 'Consultar histórico',
              subtitulo:
                  'Veja os itens perdidos e achados registrados no sistema.',
              onTap: () => _abrirHistorico(null),
            ),
            const SizedBox(height: 8),
            _acaoCard(
              icone: Icons.grid_view,
              titulo: 'Tipos de objeto',
              subtitulo:
                  'Adicione ou exclua os tipos usados nos cadastros e na busca.',
              onTap: _abrirTipos,
            ),
          ],
        ),
      ),
    );
  }

  Widget _resumoTile({
    required String titulo,
    required int quantidade,
    required IconData icone,
    required Color cor,
    required VoidCallback onTap,
    bool destaque = false,
  }) {
    return Material(
      color: destaque ? cor.withValues(alpha: 0.12) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: destaque
                  ? cor.withValues(alpha: 0.5)
                  : const Color(0xFFE1E7EA),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icone, color: cor, size: 24),
              const Spacer(),
              Text(
                quantidade.toString(),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: cor,
                ),
              ),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _acaoCard({
    required IconData icone,
    required String titulo,
    required String subtitulo,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE1E7EA)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: corPrincipal.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icone, color: corPrincipal),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitulo,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }
}
