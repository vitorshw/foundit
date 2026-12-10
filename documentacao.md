# Found.it - Aplicativo móvel de achados e perdidos

Aplicativo móvel (Android) para registrar, procurar e devolver objetos perdidos.
Pensado para empresas privadas, mas também aplicável a instituições como o
IFPI. Funciona de forma **standalone**, com banco de dados SQLite local, sem
back-end nem API externa.

Projeto Integrador do curso técnico em Desenvolvimento de Sistemas
(Instituto Federal do Piauí - IFPI).

> **Situação do projeto:** completo. O aplicativo Flutter (Dart) e o banco de
> dados SQLite local estão integrados. Não depende de servidores nem de
> autenticação social.

## O problema

Pessoas perdem objetos em ambientes compartilhados e, hoje, a única forma de
recuperá-los é ir pessoalmente aos setores responsáveis. O Found.it centraliza
os itens perdidos e achados em um só lugar, facilita a busca e registra a
devolução ao dono verdadeiro.

## Como o sistema é organizado

```
Dispositivo Android ──► App Flutter ──► SQLite local (foundit_v2.db)
```

O app conversa diretamente com o banco SQLite armazenado no aparelho. Não há
requisições de rede para autenticação ou consulta de itens, exceto o Google
Maps (quando a chave de API estiver configurada) para exibição do mapa e
abertura de rotas.

## Perfis de usuário

| Perfil | O que faz |
|---|---|
| **Usuário** | Cria conta (com pergunta de segurança), recupera a senha se esquecê-la, cadastra itens perdidos, busca itens, vê os detalhes, solicita a devolução de itens achados (com confirmação, e cancela o pedido se quiser), consulta o próprio histórico e edita ou exclui os itens que cadastrou |
| **Administrador** | Cadastra itens achados, consulta o histórico de todos os itens, edita e exclui itens (e marca um item perdido como achado quando ele é encontrado), marca itens como entregues (com nome e e-mail de quem retirou), acompanha e recusa solicitações de devolução e gerencia os tipos de objeto |

## Status dos itens

| Status | Quem define |
|---|---|
| **Perdido** | Cadastrado pelo usuário |
| **Achado** | Cadastrado pelo administrador, ou item perdido que o administrador marcou como achado ao editá-lo (o contrário não é possível). Depois disso, só o administrador altera o item |
| **Entregue** | Definido pelo administrador na devolução. Itens entregues não podem mais ser editados nem excluídos |

## Telas do aplicativo

**Área do usuário**
- Login e criação de conta, com validação de CPF, telefone, confirmação de senha, indicador de força da senha, pergunta de segurança e consentimento (LGPD)
- Recuperar senha: o usuário informa o e-mail, responde à pergunta de segurança escolhida no cadastro e cria uma nova senha
- Busca de itens: filtros por nome, tipo, local e data. Cada resultado traz o selo **Perdido** ou **Achado** e a lista aparece de 10 em 10, com o botão **Mostrar mais**. Nos itens achados, o botão **Solicitar devolução** pede uma confirmação, registra o pedido e mostra como retirar o item (local, horário, o que levar e link do Google Maps). O pedido pode ser cancelado
- Cadastro de item perdido
- Meu histórico: registros de 10 em 10 (**Mostrar mais**), com opções de editar e excluir
- Mapa: exibe os itens no Google Maps

**Área do administrador**
- Login do administrador
- Página inicial: resumo por status (cada quadro leva ao histórico já filtrado). O quadro **Solicitações** fica em destaque só quando há pedidos de devolução pendentes
- Cadastro de item achado
- Histórico: todos os itens, de 10 em 10 (**Mostrar mais**), com filtro (inclusive "Solicitados"), selo "Solicitado", detalhes com a lista de quem pediu o item (com opção de recusar), edição (inclusive marcar um item perdido como **achado**), exclusão e entrega
- Tipos de objeto: adicionar e excluir tipos

## Banco de dados local

O banco `foundit_v2.db` é criado na primeira execução com as tabelas:

- `usuarios` — contas de usuário e administrador (senha e resposta de segurança com hash)
- `tipos` — tipos de objeto cadastrados
- `itens` — itens perdidos e achados (com status, tipo de registro, dados de retirada e devolução)
- `solicitacoes` — pedidos de devolução de usuários


## Operações locais (sem API)

Em vez de rotas REST, o app usa serviços locais:

| Operação | Descrição | Acesso |
|---|---|---|
| cadastro de conta | Cria uma conta de usuário ou administrador | público |
| login | Valida e cria sessão local | público |
| recuperar senha | Confere a pergunta/resposta de segurança e troca a senha | público |
| listar itens | Busca de itens (sem os entregues) | logado |
| meus itens | Histórico de quem está logado | logado |
| detalhe do item | Detalhes de um item | logado |
| cadastrar item | Cadastra item perdido (usuário) ou achado (administrador) | logado |
| editar item | Edita um item. O administrador também pode mudar o status de perdido para achado | dono ou administrador |
| excluir item | Exclui um item | dono ou administrador |
| listar tipos | Lista os tipos de objeto | logado |
| adicionar tipo | Adiciona um tipo | administrador |
| excluir tipo | Exclui um tipo (se não estiver em uso) | administrador |
| todos os itens (admin) | Lista todos os itens | administrador |
| entregar item | Marca como entregue (com nome e e-mail de quem retirou) | administrador |
| solicitar devolução | Registra a solicitação de devolução de um item achado | usuário |
| cancelar solicitação | Cancela a própria solicitação | usuário |
| recusar solicitação | Remove a solicitação de um usuário | administrador |

### Segurança

- Senhas guardadas com hash SHA-256, nunca em texto.
- Resposta da pergunta de segurança guardada com hash SHA-256 (ignorando maiúsculas, acentos e espaços extras).
- Sessão mantida localmente com `shared_preferences`; ao encerrar o app a sessão persiste até o logout ou limpeza de dados.
- O perfil (usuário ou administrador) vem do banco local, nunca do cliente.
- Após 5 respostas erradas seguidas à pergunta de segurança, a conta fica bloqueada por 10 minutos.
- Permissões locais: o usuário só altera ou exclui os próprios itens.

## Tecnologias

- **App:** Flutter 3.50.0, Dart 3.14.0
- **Interface:** `material_ui` (Material Design 3)
- **Banco de dados:** `sqflite` (SQLite local)
- **Sessão:** `shared_preferences`
- **Mapa e localização:** `google_maps_flutter`, `geolocator`, `url_launcher`
- **Outros:** `intl` (datas), `crypto` (hashes), `path`
- **Plataforma:** Android apenas (sem configuração de iOS)

## Estrutura do projeto

```
flutter_application_1/
├── lib/
│   ├── main.dart                  # Entrada do app, roteamento por perfil e tema
│   ├── models/
│   │   ├── usuario.dart           # Modelo de usuário e perfil
│   │   └── item.dart              # Modelo de item (unido a tipo e solicitação)
│   ├── services/
│   │   ├── banco_dados.dart       # Conexão SQLite, schema e seed (foundit_v2.db)
│   │   ├── autenticacao_service.dart  # Login, cadastro, recuperação, sessão
│   │   └── item_service.dart      # Itens, solicitações e tipos
│   ├── controllers/
│   │   ├── autenticacao_controller.dart
│   │   └── item_controller.dart   # Regras de negócio e permissões
│   ├── views/
│   │   ├── login_view.dart
│   │   ├── cadastro_view.dart
│   │   ├── recuperar_senha_view.dart
│   │   ├── home_view.dart         # Abas: Buscar / Histórico / Mapa
│   │   ├── busca_view.dart
│   │   ├── historico_view.dart
│   │   ├── mapa_view.dart
│   │   ├── detalhe_item_view.dart
│   │   ├── item_form_view.dart    # Cadastro/edição de item
│   │   ├── cartao_item.dart
│   │   ├── admin_login_view.dart
│   │   ├── admin_home_view.dart   # Resumo por status
│   │   ├── admin_historico_view.dart
│   │   ├── admin_detalhe_item_view.dart
│   │   └── admin_tipos_view.dart
│   └── utils/
│       ├── constantes.dart        # Cores, e-mails de demo, tipos, perguntas
│       ├── seguranca.dart         # Hash e normalização
│       ├── validadores.dart       # CPF, telefone, senha
│       └── formatadores.dart
├── android/
│   └── app/src/main/AndroidManifest.xml  # Permissões e chave do Google Maps
├── assets/
│   └── images/logo.png
├── pubspec.yaml                   # Dependências e assets
└── documentacao.md
```

## Como rodar

Requer **Flutter SDK** e um dispositivo ou emulador Android.

```bash
# 1. entre na pasta do projeto
cd flutter_application_1

# 2. instale as dependências
flutter pub get

# 3. rode em um dispositivo/emulador Android
flutter run
```

O SDK usado neste projeto fica em:
`C:\Users\vitor\Downloads\flutter\bin\flutter.bat`

Na primeira execução, o app cria o banco `foundit_v2.db` com os tipos, as contas
e as contas de demonstração.

Para gerar o APK de release:

```bash
flutter build apk --release --split-per-abi
```

Os APKs ficam em `build\app\outputs\flutter-apk\`.

> **Limitação conhecida:** não foi possível testar em emulador nem em dispositivo
> físico neste ambiente (driver do Hypervisor do emulador ausente e nenhum
> dispositivo detectado). O APK foi gerado com sucesso em modo release.

## Contas de demonstração

| Perfil | E-mail | Senha |
|---|---|---|
| Usuário | `usuario@foundit.com` | `123456` |
| Administrador | `admin@foundit.com` | `admin123` |

Para testar **Esqueci minha senha**, use a conta de usuário. A pergunta é
*"Qual era o nome do seu primeiro animal de estimação?"* e a resposta é `rex`.

O login do administrador é uma tela separada, acessível a partir da tela de login do usuário.

## Equipe

Alunos: João Vitor e Leonardo.
