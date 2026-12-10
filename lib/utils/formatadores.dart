import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'constantes.dart';

class Formatadores {
  static String dataBr(String dataIso) {
    final data = DateTime.tryParse(dataIso);
    if (data == null) {
      return dataIso;
    }
    return DateFormat('dd/MM/yyyy').format(data);
  }

  static String dataIso(DateTime data) {
    return DateFormat('yyyy-MM-dd').format(data);
  }

  static String statusRotulo(String status) {
    switch (status) {
      case 'perdido':
        return 'Perdido';
      case 'achado':
        return 'Achado';
      case 'entregue':
        return 'Entregue';
      default:
        return status;
    }
  }

  static Color statusCor(String status) {
    switch (status) {
      case 'perdido':
        return corPerdido;
      case 'achado':
        return corAchado;
      case 'entregue':
        return corEntregue;
      default:
        return Colors.grey;
    }
  }
}
