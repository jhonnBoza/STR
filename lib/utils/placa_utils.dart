import 'package:flutter/services.dart';

class PlacaUtils {
  static final RegExp formatoValido = RegExp(r'^[A-Z]{3}\d{3}$');

  static String normalizar(String placa) =>
      placa.toUpperCase().replaceAll(RegExp(r'[\s\-]'), '');

  static bool esValida(String placa) => formatoValido.hasMatch(normalizar(placa));

  static String formatearDisplay(String placa) {
    final n = normalizar(placa);
    if (n.isEmpty) return '';
    return n.split('').join(' ');
  }

  static String? validar(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingrese la placa';
    }
    if (!esValida(value)) {
      return 'Formato inválido. Ejemplo: AXT700';
    }
    return null;
  }
}

class PlacaInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = PlacaUtils.normalizar(newValue.text);
    final limited = text.length > 6 ? text.substring(0, 6) : text;
    return TextEditingValue(
      text: limited,
      selection: TextSelection.collapsed(offset: limited.length),
    );
  }
}

class TelefonoUtils {
  static String normalizar(String telefono) =>
      telefono.replaceAll(RegExp(r'\D'), '');

  static bool esValido(String telefono) {
    final n = normalizar(telefono);
    return n.length == 9 && n.startsWith('9');
  }

  static String? validar(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingrese su número de celular';
    }
    if (!esValido(value)) {
      return 'Celular inválido. Debe tener 9 dígitos y empezar con 9';
    }
    return null;
  }
}
