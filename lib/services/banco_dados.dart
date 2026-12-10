import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../utils/constantes.dart';
import '../utils/seguranca.dart';

Future<Database> abrirBanco({String? caminho}) async {
  final caminhoBanco =
      caminho ?? join(await getDatabasesPath(), 'foundit_v2.db');
  return openDatabase(
    caminhoBanco,
    version: 1,
    singleInstance: caminho != ':memory:',
    onConfigure: (db) async {
      await db.execute('PRAGMA foreign_keys = ON');
    },
    onCreate: (db, versao) async {
      await _criarTabelas(db);
      await _inserirContasETipos(db);
    },
  );
}

Future<void> _criarTabelas(Database db) async {
  await db.execute('''
    CREATE TABLE usuarios (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nome TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      senha_hash TEXT NOT NULL,
      perfil TEXT NOT NULL CHECK (perfil IN ('usuario', 'admin')),
      cpf TEXT NOT NULL DEFAULT '',
      telefone TEXT NOT NULL DEFAULT '',
      endereco TEXT NOT NULL DEFAULT '',
      pergunta_seguranca TEXT NOT NULL DEFAULT '',
      resposta_hash TEXT NOT NULL DEFAULT '',
      criado_em TEXT NOT NULL
    )
  ''');

  await db.execute('''
    CREATE TABLE tipos (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nome TEXT NOT NULL UNIQUE
    )
  ''');

  await db.execute('''
    CREATE TABLE itens (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nome TEXT NOT NULL,
      tipo TEXT NOT NULL,
      descricao TEXT NOT NULL,
      local TEXT NOT NULL,
      data TEXT NOT NULL,
      horario TEXT NOT NULL,
      status TEXT NOT NULL CHECK (status IN ('perdido', 'achado', 'entregue')),
      tipo_registro TEXT NOT NULL CHECK (tipo_registro IN ('perdido', 'achado')),
      registrado_por INTEGER,
      data_registro TEXT NOT NULL,
      data_devolucao TEXT,
      retirado_por_nome TEXT,
      retirado_por_email TEXT,
      FOREIGN KEY (registrado_por) REFERENCES usuarios(id)
    )
  ''');

  await db.execute('''
    CREATE TABLE solicitacoes (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      item_id INTEGER NOT NULL,
      usuario_id INTEGER NOT NULL,
      criada_em TEXT NOT NULL,
      UNIQUE (item_id, usuario_id),
      FOREIGN KEY (item_id) REFERENCES itens(id) ON DELETE CASCADE,
      FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    )
  ''');

  await db.execute(
    'CREATE INDEX idx_itens_registrado_por ON itens(registrado_por)',
  );
  await db.execute(
    'CREATE INDEX idx_solicitacoes_item ON solicitacoes(item_id)',
  );
}

Future<void> _inserirContasETipos(Database db) async {
  final hoje = DateTime.now().toIso8601String().substring(0, 10);

  await db.insert('usuarios', {
    'nome': 'Leonardo Vínicius',
    'email': contaDemoEmail,
    'senha_hash': Seguranca.gerarHash(contaDemoSenha),
    'perfil': perfilUsuario,
    'cpf': '',
    'telefone': '',
    'endereco': '',
    'pergunta_seguranca': perguntasSeguranca.first,
    'resposta_hash': Seguranca.gerarHash(
      Seguranca.normalizarResposta('rex'),
    ),
    'criado_em': hoje,
  });

  await db.insert('usuarios', {
    'nome': 'Administrador Found.it',
    'email': adminDemoEmail,
    'senha_hash': Seguranca.gerarHash(adminDemoSenha),
    'perfil': perfilAdmin,
    'cpf': '',
    'telefone': '',
    'endereco': '',
    'pergunta_seguranca': '',
    'resposta_hash': '',
    'criado_em': hoje,
  });

  for (final tipo in tiposObjeto) {
    await db.insert('tipos', {'nome': tipo});
  }
}

class BancoDados {
  BancoDados._();

  static final BancoDados _instancia = BancoDados._();

  factory BancoDados() => _instancia;

  Database? _banco;

  Future<Database> get banco async {
    if (_banco != null) {
      return _banco!;
    }
    _banco = await abrirBanco();
    return _banco!;
  }

  Future<void> fechar() async {
    await _banco?.close();
    _banco = null;
  }
}
