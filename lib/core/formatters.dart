const _diasDaSemana = ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'];
const _meses = ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'];

String _twoDigits(int value) => value.toString().padLeft(2, '0');

// Horário da Jolpica e do banco vêm em UTC; a tela sempre mostra no fuso do aparelho.
String formatRaceDate(DateTime moment) {
  final localDate = moment.toLocal();
  return '${_diasDaSemana[localDate.weekday - 1]}, ${localDate.day} ${_meses[localDate.month - 1]} · '
      '${_twoDigits(localDate.hour)}:${_twoDigits(localDate.minute)}';
}

String formatShortDate(DateTime moment) {
  final localDate = moment.toLocal();
  return '${localDate.day} ${_meses[localDate.month - 1]}';
}

String formatCountdown(Duration remaining) {
  if (remaining.isNegative) return '0M';

  final days = remaining.inDays;
  final hours = _twoDigits(remaining.inHours % 24);
  final minutes = _twoDigits(remaining.inMinutes % 60);

  return days > 0 ? '${days}D ${hours}H ${minutes}M' : '${hours}H ${minutes}M';
}
