import 'package:material_ui/material_ui.dart';

import '../controllers/autenticacao_controller.dart';
import '../controllers/item_controller.dart';
import '../models/usuario.dart';
import '../utils/constantes.dart';
import 'busca_view.dart';
import 'historico_view.dart';
import 'item_form_view.dart';
import 'login_view.dart';
import 'mapa_view.dart';

class HomeView extends StatefulWidget {
  final Usuario usuario;

  const HomeView({super.key, required this.usuario});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>
    with SingleTickerProviderStateMixin {
  late final AutenticacaoController _authController;
  late final ItemController _itemController;
  late final TabController _tabController;

  int _versao = 0;

  @override
  void initState() {
    super.initState();
    _authController = AutenticacaoController();
    _itemController = ItemController();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_aoMudarAba);
  }

  @override
  void dispose() {
    _tabController.removeListener(_aoMudarAba);
    _tabController.dispose();
    super.dispose();
  }

  void _aoMudarAba() {
    if (mounted) {
      setState(() {});
    }
  }

  void _abrirMapa() {
    _tabController.animateTo(2);
  }

  Future<void> _sair() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sair da conta?'),
          content: const Text(
            'Você precisará entrar novamente para acessar o app.',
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

  Future<void> _abrirCadastro() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemFormView(
          usuario: widget.usuario,
          itemController: _itemController,
        ),
      ),
    );
    if (mounted) {
      setState(() {
        _versao++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: corDestaque,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.search), text: 'Buscar'),
            Tab(icon: Icon(Icons.history), text: 'Histórico'),
            Tab(icon: Icon(Icons.map_outlined), text: 'Mapa'),
          ],
        ),
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: _abrirCadastro,
              icon: const Icon(Icons.add),
              label: const Text('Cadastrar item perdido'),
            )
          : null,
      body: TabBarView(
        key: ValueKey(_versao),
        controller: _tabController,
        children: [
          BuscaView(
            usuario: widget.usuario,
            itemController: _itemController,
            onAbrirMapa: _abrirMapa,
          ),
          HistoricoView(
            usuario: widget.usuario,
            itemController: _itemController,
            onAbrirMapa: _abrirMapa,
          ),
          const MapaView(),
        ],
      ),
    );
  }
}
