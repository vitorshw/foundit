import 'package:material_ui/material_ui.dart';

import '../controllers/item_controller.dart';
import '../models/item.dart';
import '../models/usuario.dart';
import '../utils/constantes.dart';
import '../utils/formatadores.dart';
import '../utils/validadores.dart';

class ItemFormView extends StatefulWidget {
  final Item? item;
  final Usuario usuario;
  final ItemController itemController;
  final bool achado;

  const ItemFormView({
    super.key,
    this.item,
    required this.usuario,
    required this.itemController,
    this.achado = false,
  });

  @override
  State<ItemFormView> createState() => _ItemFormViewState();
}

class _ItemFormViewState extends State<ItemFormView> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nomeController;
  late final TextEditingController _descricaoController;
  late final TextEditingController _localController;
  late final TextEditingController _dataController;
  late final TextEditingController _horarioController;

  String? _tipo;
  String? _data;
  String? _horario;
  late String _status;
  List<String> _tipos = [];
  bool _carregandoTipos = true;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nomeController = TextEditingController(text: item?.nome ?? '');
    _descricaoController = TextEditingController(text: item?.descricao ?? '');
    _localController = TextEditingController(text: item?.local ?? '');
    _dataController = TextEditingController(
      text: item == null ? '' : Formatadores.dataBr(item.data),
    );
    _horarioController = TextEditingController(text: item?.horario ?? '');
    _tipo = item?.tipo;
    _tipos = _tipo == null ? [] : [_tipo!];
    _data = item?.data;
    _horario = item?.horario;
    _status = item?.status ?? (widget.achado ? 'achado' : 'perdido');
    _carregarTipos();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    _localController.dispose();
    _dataController.dispose();
    _horarioController.dispose();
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
        if (_tipo != null && !_tipos.contains(_tipo)) {
          _tipos = [..._tipos, _tipo!];
        }
        _carregandoTipos = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _carregandoTipos = false;
      });
    }
  }

  Future<void> _escolherData() async {
    final inicial = _data == null ? DateTime.now() : DateTime.parse(_data!);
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
      _data = Formatadores.dataIso(data);
      _dataController.text = Formatadores.dataBr(_data!);
    });
  }

  Future<void> _escolherHorario() async {
    final partes = _horario?.split(':');
    final inicial = partes != null && partes.length == 2
        ? TimeOfDay(
            hour: int.parse(partes[0]),
            minute: int.parse(partes[1]),
          )
        : TimeOfDay.now();
    final horario = await showTimePicker(
      context: context,
      initialTime: inicial,
    );
    if (horario == null) {
      return;
    }
    setState(() {
      _horario =
          '${horario.hour.toString().padLeft(2, '0')}:${horario.minute.toString().padLeft(2, '0')}';
      _horarioController.text = _horario!;
    });
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_tipo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione o tipo.')),
      );
      return;
    }
    setState(() {
      _salvando = true;
    });
    final item = Item(
      id: widget.item?.id,
      nome: _nomeController.text.trim(),
      tipo: _tipo!,
      descricao: _descricaoController.text.trim(),
      local: _localController.text.trim(),
      data: _data!,
      horario: _horario!,
      status: _status,
      tipoRegistro: _status == 'achado'
          ? 'achado'
          : (widget.item?.tipoRegistro ?? 'perdido'),
      registradoPor: widget.item?.registradoPor ?? widget.usuario.id,
      dataRegistro:
          widget.item?.dataRegistro ?? Formatadores.dataIso(DateTime.now()),
      dataDevolucao: widget.item?.dataDevolucao,
      retiradoPorNome: widget.item?.retiradoPorNome,
      retiradoPorEmail: widget.item?.retiradoPorEmail,
    );
    final erro = widget.item == null
        ? await widget.itemController.cadastrar(item)
        : await widget.itemController.atualizar(item);
    if (!mounted) {
      return;
    }
    if (erro != null) {
      setState(() {
        _salvando = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(erro)),
      );
      return;
    }
    Navigator.of(context).pop();
  }

  String get _titulo {
    if (widget.item != null) {
      return 'Editar item';
    }
    return widget.achado ? 'Cadastrar item achado' : 'Cadastrar item perdido';
  }

  @override
  Widget build(BuildContext context) {
    final achado = _status == 'achado';
    final podeAlterarSituacao =
        widget.usuario.ehAdmin && widget.item?.status == 'perdido';

    return Scaffold(
      appBar: AppBar(
        title: Text(_titulo),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: corPrincipal.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        color: corPrincipal,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.item == null
                                  ? achado
                                      ? 'Informações do item achado'
                                      : 'Informações do objeto'
                                  : 'Editar informações',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Text(
                              'Quanto mais detalhes, mais fácil identificar o objeto.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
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
                    children: [
                      if (podeAlterarSituacao) ...[
                        InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Situação do item',
                            prefixIcon: Icon(Icons.swap_horiz),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: _status,
                              items: const [
                                DropdownMenuItem<String>(
                                  value: 'perdido',
                                  child: Text('Perdido'),
                                ),
                                DropdownMenuItem<String>(
                                  value: 'achado',
                                  child: Text('Achado'),
                                ),
                              ],
                              onChanged: (valor) {
                                setState(() {
                                  _status = valor ?? 'perdido';
                                });
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _nomeController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nome do objeto',
                          prefixIcon: Icon(Icons.label_outline),
                        ),
                        validator: (valor) =>
                            Validadores.obrigatorio(valor, 'o nome do objeto'),
                      ),
                      const SizedBox(height: 12),
                      InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Tipo do objeto',
                          prefixIcon: Icon(Icons.grid_view),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: _tipo,
                            hint: Text(
                              _carregandoTipos
                                  ? 'Carregando tipos...'
                                  : 'Selecione o tipo',
                            ),
                            items: _tipos
                                .map(
                                  (tipo) => DropdownMenuItem<String>(
                                    value: tipo,
                                    child: Text(tipo),
                                  ),
                                )
                                .toList(),
                            onChanged: _carregandoTipos
                                ? null
                                : (valor) {
                                    setState(() {
                                      _tipo = valor;
                                    });
                                  },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descricaoController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Descrição do objeto',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                        validator: (valor) =>
                            Validadores.obrigatorio(valor, 'a descrição'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _localController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: achado
                              ? 'Local onde foi achado'
                              : 'Local onde foi perdido',
                          prefixIcon: const Icon(Icons.place_outlined),
                        ),
                        validator: (valor) =>
                            Validadores.obrigatorio(valor, 'o local'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _dataController,
                              readOnly: true,
                              onTap: _escolherData,
                              decoration: InputDecoration(
                                labelText: achado ? 'Data do achado' : 'Data',
                                prefixIcon: const Icon(
                                  Icons.calendar_today_outlined,
                                ),
                              ),
                              validator: (_) {
                                if (_data == null) {
                                  return 'Selecione a data.';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _horarioController,
                              readOnly: true,
                              onTap: _escolherHorario,
                              decoration: const InputDecoration(
                                labelText: 'Horário',
                                prefixIcon: Icon(Icons.access_time),
                              ),
                              validator: (_) {
                                if (_horario == null) {
                                  return 'Selecione o horário.';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _salvando ? null : _salvar,
                  child: _salvando
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          widget.item == null
                              ? 'Salvar item'
                              : 'Salvar alterações',
                        ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _salvando
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
