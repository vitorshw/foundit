class Item {
  final int? id;
  final String nome;
  final String tipo;
  final String descricao;
  final String local;
  final String data;
  final String horario;
  final String status;
  final String tipoRegistro;
  final int? registradoPor;
  final String dataRegistro;
  final String? dataDevolucao;
  final String? retiradoPorNome;
  final String? retiradoPorEmail;

  Item({
    this.id,
    required this.nome,
    required this.tipo,
    required this.descricao,
    required this.local,
    required this.data,
    required this.horario,
    required this.status,
    this.tipoRegistro = 'perdido',
    this.registradoPor,
    required this.dataRegistro,
    this.dataDevolucao,
    this.retiradoPorNome,
    this.retiradoPorEmail,
  });

  Map<String, dynamic> toMap() {
    final mapa = <String, dynamic>{
      'nome': nome,
      'tipo': tipo,
      'descricao': descricao,
      'local': local,
      'data': data,
      'horario': horario,
      'status': status,
      'tipo_registro': tipoRegistro,
      'registrado_por': registradoPor,
      'data_registro': dataRegistro,
      'data_devolucao': dataDevolucao,
      'retirado_por_nome': retiradoPorNome,
      'retirado_por_email': retiradoPorEmail,
    };
    if (id != null) {
      mapa['id'] = id;
    }
    return mapa;
  }

  factory Item.fromMap(Map<String, dynamic> mapa) {
    final status = mapa['status'] as String;
    return Item(
      id: mapa['id'] as int?,
      nome: mapa['nome'] as String,
      tipo: mapa['tipo'] as String,
      descricao: mapa['descricao'] as String,
      local: mapa['local'] as String,
      data: mapa['data'] as String,
      horario: mapa['horario'] as String,
      status: status,
      tipoRegistro: (mapa['tipo_registro'] as String?) ??
          (status == 'achado' ? 'achado' : 'perdido'),
      registradoPor: mapa['registrado_por'] as int?,
      dataRegistro: mapa['data_registro'] as String,
      dataDevolucao: mapa['data_devolucao'] as String?,
      retiradoPorNome: mapa['retirado_por_nome'] as String?,
      retiradoPorEmail: mapa['retirado_por_email'] as String?,
    );
  }
}

class Solicitacao {
  final int? id;
  final int itemId;
  final int usuarioId;
  final String criadaEm;
  final String usuarioNome;
  final String usuarioEmail;

  Solicitacao({
    this.id,
    required this.itemId,
    required this.usuarioId,
    required this.criadaEm,
    this.usuarioNome = '',
    this.usuarioEmail = '',
  });

  factory Solicitacao.fromMap(Map<String, dynamic> mapa) {
    return Solicitacao(
      id: mapa['id'] as int?,
      itemId: mapa['item_id'] as int,
      usuarioId: mapa['usuario_id'] as int,
      criadaEm: mapa['criada_em'] as String,
      usuarioNome: (mapa['usuario_nome'] as String?) ?? '',
      usuarioEmail: (mapa['usuario_email'] as String?) ?? '',
    );
  }
}

class TipoUso {
  final String nome;
  final int quantidadeItens;

  TipoUso({required this.nome, required this.quantidadeItens});
}
