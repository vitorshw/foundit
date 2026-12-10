class Validadores {
  static String? obrigatorio(String? valor, String campo) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Informe $campo.';
    }
    return null;
  }

  static String? email(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Informe o e-mail.';
    }
    if (!valor.contains('@') || !valor.contains('.')) {
      return 'Informe um e-mail válido.';
    }
    return null;
  }

  static String? senha(String? valor) {
    if (valor == null || valor.length < 6) {
      return 'A senha deve ter pelo menos 6 caracteres.';
    }
    return null;
  }

  static String? confirmarSenha(String? valor, String senha) {
    if (valor == null || valor != senha) {
      return 'As senhas não coincidem.';
    }
    return null;
  }
}
