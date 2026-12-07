# recipe_book (лабораторна робота 3)

Варіант 13 — рецепти й списки покупок. Асинхронний шар поверх моделі ЛР2:
`Future` / `async` / `await`, `Stream`, `Isolate.run`, модульні тести.

## Як запустити

```bash
dart pub get
dart analyze
dart format .
dart test
dart run
```

## Чому така структура

Логіку тримаю в `lib/src/`, у `bin/` лише точка входу. Для ЛР3 додано:
- `async_repository.dart` — `AsyncRecipeRepository`: `save` / `load` / `delete` повертають `Future`; `watchAll` і `events` — `Stream`
- `async_demos.dart` — демонстрації порядку виконання (забутий await, Stopwatch, ParallelWaitError, `runZonedGuarded`, async*, StreamController, broadcast, конвеєр)
- `heavy_compute.dart` — підрахунок простих чисел і `Isolate.run`
- `test/async_repository_test.dart` — тести сховища, потоку подій і ізолята (`group`, `setUp`, `expectLater`)

Доменні типи (`Recipe`, `Ingredient`, `Auditable`) узгоджені з ЛР2: `id` кешу враховує час і склад, у `Ingredient` є `==` / `hashCode`, у документації `Recipe` не називається «повністю незмінним» — змінним лишається лише журнал `_updatedAt`.

## Future і Stream

`Future` — одноразова операція зі сховищем: зберіг, завантажив або видалив рецепт і отримав один результат (або помилку). Так зроблено `save` / `load` / `delete`.

`Stream` — послідовність значень у часі. `watchAll` видає рецепти по одному з інтервалом (`async*`). `events` повідомляє про зміни каталогу (`RecipeAdded` / `RecipeUpdated` / `RecipeRemoved`) через `StreamController`. У демо також є конвеєр `where` / `map` / `take` і порівняння `listen(cancelOnError: false)` з `await for` після помилки в середині потоку.

## Чому Isolate.run саме для простих чисел

Підрахунок простих до двох мільйонів — довге синхронне CPU-обчислення. На головному ізоляті воно блокує цикл подій на сотні мілісекунд, тож `async`/`await` тут не допомагають: затримки немає, є зайнятість нитки. `Isolate.run` виносить роботу в окремий ізолят із власною купою; головний ізолят лишається вільним. Глобальна `sharedCounter` у дочірньому ізоляті не змінює значення в головному — пам’ять ізольована. Легкі `Future.delayed` у сховищі в ізолят не виношу: там немає важкого CPU.

## Залежності

Кожна залежність з pub.dev потрібна в коді. Розглянуті альтернативи:

| Пакет | Розділ | Навіщо | Чому не альтернатива |
| --- | --- | --- | --- |
| `test` | dev_dependencies | Модульні тести `Future`/`Stream`/`Isolate` (`group`, `setUp`, `expectLater`) | Без пакета довелося б писати власний раннер; у runtime застосунку тест не потрібен, тому він не в `dependencies` |
| `lints` | dev_dependencies | База `package:lints/recommended.yaml` плюс `unawaited_futures`, `discarded_futures`, `cancel_subscriptions` | Власний повний набір правил дублює офіційний; без пакета `analysis_options.yaml` ні на що посилатися |

Пакет `path` прибрав: у ЛР3 шляхи не збираються, він лишився б лише зі шаблону `dart create`. Інших залежностей з pub.dev немає — `dart:async` і `dart:isolate` зі стандартної бібліотеки.

## `!`, `late`, `dynamic`

У коді застосунку не використовую. `late` є лише в тестах (`setUp`).
