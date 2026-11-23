import 'auditable.dart';
import 'entity.dart';

/// Службовий запис збірки, на якому живе журнал змін.
///
/// Домішка [Auditable] підмішана сюди, а не до `Recipe`: `touch` змінює
/// час оновлення, тож рецепт лишається незмінним.
// Первинний конструктор не має окремого doc-вузла: опис стоїть на класі.
// ignore: public_member_api_docs
final class CatalogEntry(
  /// Код запису, він же [id].
  final String code,

  /// Коротка примітка.
  final String note,
) extends Entity with Auditable {
  @override
  String get id => code;

  @override
  String toString() => 'CatalogEntry($code, $note)';
}
