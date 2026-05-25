enum EstadoUnidad {
  operativo,
  detenido,
  falla;

  String get label {
    switch (this) {
      case EstadoUnidad.operativo:
        return 'Operativo';
      case EstadoUnidad.detenido:
        return 'Detenido';
      case EstadoUnidad.falla:
        return 'Falla';
    }
  }

  String get dbValue => name;

  static EstadoUnidad fromDb(String value) {
    switch (value) {
      case 'detenido':
        return EstadoUnidad.detenido;
      case 'falla':
        return EstadoUnidad.falla;
      default:
        return EstadoUnidad.operativo;
    }
  }
}
