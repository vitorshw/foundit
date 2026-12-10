import 'package:material_ui/material_ui.dart';

import '../controllers/autenticacao_controller.dart';
import '../utils/constantes.dart';
import '../utils/validadores.dart';

class CadastroView extends StatefulWidget {
  const CadastroView({super.key});

  @override
  State<CadastroView> createState() => _CadastroViewState();
}

class _CadastroViewState extends State<CadastroView> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _cpfController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarController = TextEditingController();
  final _respostaController = TextEditingController();

  final _controller = AutenticacaoController();
  String? _pergunta;
  bool _carregando = false;
  bool _mostrarSenha = false;
  bool _consentimento = false;

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _cpfController.dispose();
    _telefoneController.dispose();
    _enderecoController.dispose();
    _senhaController.dispose();
    _confirmarController.dispose();
    _respostaController.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_pergunta == null) {
      _mostrarMensagem('Escolha uma pergunta de segurança.');
      return;
    }
    if (!_consentimento) {
      _mostrarMensagem(
        'É necessário autorizar o uso dos dados para criar a conta.',
      );
      return;
    }
    setState(() {
      _carregando = true;
    });
    final erro = await _controller.cadastrar(
      nome: _nomeController.text,
      email: _emailController.text,
      cpf: _cpfController.text,
      telefone: _telefoneController.text,
      endereco: _enderecoController.text,
      senha: _senhaController.text,
      pergunta: _pergunta!,
      resposta: _respostaController.text,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _carregando = false;
    });
    if (erro != null) {
      _mostrarMensagem(erro);
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Conta criada'),
          content: const Text(
            'Sua conta foi criada com sucesso. Faça login para continuar.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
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
        title: const Text('Criar conta'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Seus dados',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nomeController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nome completo',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (valor) =>
                            Validadores.obrigatorio(valor, 'seu nome'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'E-mail',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: Validadores.email,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _cpfController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'CPF',
                                prefixIcon: Icon(Icons.badge_outlined),
                              ),
                              validator: (valor) =>
                                  Validadores.obrigatorio(valor, 'o CPF'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _telefoneController,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Telefone',
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                              validator: (valor) =>
                                  Validadores.obrigatorio(valor, 'o telefone'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _enderecoController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Endereço completo',
                          prefixIcon: Icon(Icons.home_outlined),
                        ),
                        validator: (valor) =>
                            Validadores.obrigatorio(valor, 'o endereço'),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Acesso',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _senhaController,
                        obscureText: !_mostrarSenha,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Senha',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: _mostrarSenha
                                ? 'Ocultar senha'
                                : 'Mostrar senha',
                            onPressed: () {
                              setState(() {
                                _mostrarSenha = !_mostrarSenha;
                              });
                            },
                            icon: Icon(
                              _mostrarSenha
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                        ),
                        validator: Validadores.senha,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _confirmarController,
                        obscureText: true,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Confirmar senha',
                          prefixIcon: Icon(Icons.lock_reset),
                        ),
                        validator: (valor) => Validadores.confirmarSenha(
                          valor,
                          _senhaController.text,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Recuperação de senha',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Escolha uma pergunta e informe a resposta. Você vai usá-la se esquecer a senha.',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      const SizedBox(height: 12),
                      InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Pergunta de segurança',
                          prefixIcon: Icon(Icons.help_outline),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: _pergunta,
                            hint: const Text('Escolha uma pergunta'),
                            items: perguntasSeguranca
                                .map(
                                  (pergunta) => DropdownMenuItem<String>(
                                    value: pergunta,
                                    child: Text(
                                      pergunta,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (valor) {
                              setState(() {
                                _pergunta = valor;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _respostaController,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Resposta',
                          prefixIcon: Icon(Icons.key_outlined),
                        ),
                        validator: (valor) =>
                            Validadores.obrigatorio(valor, 'a resposta'),
                      ),
                      const SizedBox(height: 12),
                      CheckboxListTile(
                        value: _consentimento,
                        onChanged: (valor) {
                          setState(() {
                            _consentimento = valor ?? false;
                          });
                        },
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text(
                          'Autorizo o uso dos meus dados para criar a conta e registrar os itens do Found.it.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _carregando ? null : _cadastrar,
                        child: _carregando
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Cadastrar'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: _carregando
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text('Voltar ao login'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
