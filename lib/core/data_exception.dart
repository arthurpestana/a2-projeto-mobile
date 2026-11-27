// Mensagem pronta para a tela: o ViewModel só a coloca no estado Error.
class DataException implements Exception {
  const DataException(this.message);

  final String message;

  @override
  String toString() => message;
}
