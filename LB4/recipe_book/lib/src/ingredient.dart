/// Інгредієнт із кількістю.
// Первинний конструктор не має окремого doc-вузла: опис стоїть на класі.
// ignore: public_member_api_docs
final class Ingredient(
  /// Назва продукту.
  final String name,

  /// Кількість у тих одиницях, у яких продукт записаний у рецепті.
  final double amount,
) {
  @override
  String toString() => '$name:$amount';

  /// Два інгредієнти рівні, якщо збігаються назва і кількість.
  @override
  bool operator ==(Object other) =>
      other is Ingredient && other.name == name && other.amount == amount;

  /// Хеш узгоджений з [operator ==].
  @override
  int get hashCode => Object.hash(name, amount);

  /// JSON-подання.
  Map<String, Object?> toJson() => {'name': name, 'amount': amount};

  /// Створення з JSON.
  ///
  /// Невдале приведення типу (`TypeError`) стає [FormatException].
  static Ingredient fromJson(Map<String, Object?> json) {
    try {
      return Ingredient(
        json['name'] as String,
        (json['amount'] as num).toDouble(),
      );
    } on TypeError catch (error) {
      throw FormatException('некоректний JSON інгредієнта: $error');
    }
  }
}
