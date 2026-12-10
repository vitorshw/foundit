class Usuario {
  final int? id;
  final String nome;
  final String email;
  final String senhaHash;
  final String perfil;
  final String cpf;
  final String telefone;
  final String endereco;
  final String perguntaSeguranca;
  final String respostaHash;
  final String criadoEm;

  Usuario({
    this.id,
    required this.nome,
    required this.email,
    required this.senhaHash,
    required this.perfil,
    this.cpf = '',
    this.telefone = '',
    this.endereco = '',
    required this.perguntaSeguranca,
    required this.respostaHash,
    required this.criadoEm,
  });

  Map<String, dynamic> toMap() {
    final mapa = <String, dynamic>{
      'nome': nome,
      'email': email,
      'senha_hash': senhaHash,
      'perfil': perfil,
      'cpf': cpf,
      'telefone': telefone,
      'endereco': endereco,
      'pergunta_seguranca': perguntaSeguranca,
      'resposta_hash': respostaHash,
      'criado_em': criadoEm,
    };
    if (id != null) {
      mapa['id'] = id;
    }
    return mapa;
  }

  factory Usuario.fromMap(Map<String, dynamic> mapa) {
    return Usuario(
      id: mapa['id'] as int?,
      nome: mapa['nome'] as String,
      email: mapa['email'] as String,
      senhaHash: mapa['senha_hash'] as String,
      perfil: (mapa['perfil'] as String?) ?? 'usuario',
      cpf: (mapa['cpf'] as String?) ?? '',
      telefone: (mapa['telefone'] as String?) ?? '',
      endereco: (mapa['endereco'] as String?) ?? '',
      perguntaSeguranca: (mapa['pergunta_seguranca'] as String?) ?? '',
      respostaHash: (mapa['resposta_hash'] as String?) ?? '',
      criadoEm: mapa['criado_em'] as String,
    );
  }

  bool get ehAdmin => perfil == 'admin';

  String get primeiroNome {
    final partes = nome.trim().split(' ');
    if (partes.isEmpty || partes.first.isEmpty) {
      return nome;
    }
    return partes.first;
  }
}
