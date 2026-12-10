# Found.it Android

Aplicativo Flutter Android do Found.it, sistema de achados e perdidos. O projeto
contém área de administrador, banco SQLite local, MVC e Google Maps.

## Funcionalidades

### Usuário

- Login, cadastro e recuperação de senha com pergunta de segurança.
- Cadastro com nome, e-mail, CPF, telefone, endereço, senha e consentimento
  LGPD, com validação simples de campos obrigatórios.
- Busca de itens por nome, tipo, local e data, ignorando maiúsculas e
  minúsculas.
- Paginação de 10 em 10 com "Mostrar mais".
- Detalhes de itens perdidos e achados.
- Cadastro de item perdido por FAB apenas na aba Buscar.
- Histórico, edição e exclusão dos próprios itens perdidos.
- Solicitação e cancelamento de devolução de itens achados.
- Card de retirada com endereço, horário e botão que leva para a aba Mapa; a
  rota para o Google Maps fica na própria aba Mapa.
- Mapa com marcador do IFPI e localização atual.
- Sessão local para continuar logado.

### Administrador

- Login separado em "Sou administrador".
- Painel com contagens de perdidos, achados, entregues e solicitações.
- Cadastro de item achado por FAB.
- Histórico completo com filtros por status e por solicitações.
- Edição e exclusão de itens não entregues.
- Mudança de item perdido para achado.
- Análise e recusa de solicitações de devolução.
- Entrega de item com nome e e-mail de quem retirou.
- Gerenciamento de tipos de objeto, com bloqueio de tipos em uso e do último
  tipo.
- Regra de item entregue congelado para edição/exclusão.

## Contas demo

| Perfil | E-mail | Senha |
|---|---|---|
| Usuário | `usuario@foundit.com` | `123456` |
| Administrador | `admin@foundit.com` | `admin123` |

A conta de usuário demo usa a resposta de segurança `rex` e a pergunta
`Qual era o nome do seu primeiro animal de estimação?`.

O banco inicia vazio: não há itens de demonstração. As contas e os tipos
iniciais são criados automaticamente. Cadastre um item perdido como usuário e um
item achado como administrador para testar o fluxo completo.

## Estrutura

```text
lib/
  main.dart
  models/
    usuario.dart
    item.dart
  services/
    banco_dados.dart
    autenticacao_service.dart
    item_service.dart
  controllers/
    autenticacao_controller.dart
    item_controller.dart
  views/
    login_view.dart
    admin_login_view.dart
    cadastro_view.dart
    recuperar_senha_view.dart
    home_view.dart
    busca_view.dart
    historico_view.dart
    mapa_view.dart
    item_form_view.dart
    detalhe_item_view.dart
    admin_home_view.dart
    admin_historico_view.dart
    admin_detalhe_item_view.dart
    admin_tipos_view.dart
    cartao_item.dart
  utils/
    constantes.dart
    formatadores.dart
    seguranca.dart
    validadores.dart
assets/images/logo.png
test/
```

- `models`: `Usuario` em `usuario.dart`; `Item`, `Solicitacao` e `TipoUso` em
  `item.dart`.
- `services`: SQLite, autenticação com sessão e um único service de itens,
  solicitações e tipos. A localização fica direto na tela do mapa.
- `controllers`: autenticação e itens/solicitações/tipos.
- `views`: telas de usuário, telas do administrador, um único formulário de item
  e o `CartaoItem` com o `SeloStatus`.
- `utils`: constantes, validadores, formatadores e hash.

Fluxo MVC usado no app:

```text
views -> controllers -> services -> SQLite
models representam os dados
```

A tela chama o controller; o controller chama o service; o service acessa o
banco. As permissões de usuário/admin são garantidas pelas telas separadas e
pelos botões exibidos, sem verificações extras nos controllers.

## Banco de dados

O app usa o arquivo `foundit_v2.db`, criado automaticamente na primeira
execução. O `foundit.db` da versão anterior é ignorado. Para remover o arquivo
antigo, limpe os dados do aplicativo ou desinstale o app.

Tabelas:

- `usuarios`: contas de usuário e administrador, perfil, CPF, telefone e
  endereço.
- `tipos`: tipos de objeto gerenciados pelo administrador.
- `itens`: itens perdidos, achados e entregues, com tipo de registro, dados de
  retirada e data de devolução.
- `solicitacoes`: pedidos de devolução por item e por usuário.

O banco inicia apenas com as duas contas demo e os seis tipos iniciais.

## Dependências

- `sqflite` e `path` para SQLite.
- `shared_preferences` para sessão.
- `google_maps_flutter` para o mapa.
- `geolocator` para localização atual.
- `url_launcher` para abrir a rota no Google Maps.
- `intl` para datas.
- `crypto` para hash de senha e resposta.

## Como executar

```bash
flutter pub get
flutter run
```

Para gerar os APKs de entrega:

```powershell
flutter build apk --release --split-per-abi
```

## Configurar o Google Maps

1. Acesse o Google Cloud Console.
2. Crie ou selecione um projeto e ative o `Maps SDK for Android`.
3. Crie uma chave de API.
4. Restrinja a chave ao app Android com o pacote
   `com.example.flutter_application_1` e o SHA-1 do keystore de debug.
5. Substitua `SUA_CHAVE_AQUI` em
   `android/app/src/main/AndroidManifest.xml` pela chave.

Para obter o SHA-1:

```powershell
cd android
.\gradlew.bat signingReport
```

Sem a chave, o mapa não renderiza. O restante do app, o card de retirada e o
botão de rota continuam funcionando.

