import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Formatteurs de l'application CEG-Suivi (français, FCFA).
class Formatters {
  static bool _initialise = false;

  static void initialiser() {
    if (!_initialise) {
      initializeDateFormatting('fr_FR', null);
      _initialise = true;
    }
  }

  /// Formate un montant en FCFA avec espaces comme séparateurs de milliers.
  static String fcfa(double montant) {
    final f = NumberFormat('#,###', 'fr_FR');
    return '${f.format(montant)} FCFA';
  }

  /// Formate une date au format court français (jj/MM/aaaa).
  static String dateCourt(DateTime? date) {
    if (date == null) return '-';
    final f = DateFormat('dd/MM/yyyy', 'fr_FR');
    return f.format(date);
  }

  /// Formate une date au format long français (jj MMMM aaaa).
  static String dateLong(DateTime? date) {
    if (date == null) return '-';
    final f = DateFormat('dd MMMM yyyy', 'fr_FR');
    return f.format(date);
  }

  /// Formate un montant avec devise configurable.
  static String montant(double valeur, {String devise = 'FCFA'}) {
    final f = NumberFormat('#,###', 'fr_FR');
    return '${f.format(valeur)} $devise';
  }
}
