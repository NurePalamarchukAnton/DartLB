# recipe_book

Книга рецептів, варіант 13. Лабораторна робота 4: JSON-файли, CLI, клієнт
TheMealDB і HTTP-сервіс shelf.

Репозиторій: <https://github.com/NurePalamarchukAnton/DartLB>
Каталог work: `LB4/recipe_book`.

## Як запустити

```bash
dart pub get
dart run recipe_book seed
dart run recipe_book list --cuisine Ukrainian --limit 5
dart run recipe_book fetch --query Arrabiata --limit 3
dart run bin/server.dart
```

Після запуску сервера відкрийте `http://127.0.0.1:8080/`. Це сторінка
демонстрації: картки з `GET /items`, позначки складають список покупок,
форма шле `POST /items`. JSON-маршрути лишаються окремо.

У PowerShell `curl` — це псевдонім `Invoke-WebRequest`. Приклади запитів до
сервера зібрані в `../README.md`.

Перевірки: `dart analyze`, `dart format .`, `dart test`.

## Чому код розкладено так

`bin/recipe_book.dart` і `bin/server.dart` лише запускають застосунок.
Логіка лежить у `lib/src/`, бо файл із `bin/` не імпортується іншими
бібліотеками і його не покрити тестом. Публічний вхід пакета —
`lib/recipe_book.dart`: він робить `export`, а `lib/src/` для чужого пакета
не є стабільним API.

## Залежності

Кожна залежність з pub.dev потрібна в коді. Розглянуті альтернативи:

| Пакет | Розділ | Навіщо | Чому не альтернатива |
| --- | --- | --- | --- |
| `path` | dependencies | `p.join` у `RecipeStore` для `data/recipes.json` і дампу | Склеювання рядків із `\` або `/` ламається при зміні ОС. Пакет використовується, це не залишок `dart create` |
| `args` | dependencies | Команди `seed`, `list`, `fetch` і опції `--cuisine`, `--limit`, `--query`, `--help` | Ручний розбір `arguments` довелося б писати разом із довідкою |
| `http` | dependencies | GET до TheMealDB через `http.Client` | `dart:io` `HttpClient` нижчого рівня і не підміняється `MockClient` у тестах |
| `shelf` | dependencies | Обробник, `Pipeline`, middleware | Власний розбір HTTP на `HttpServer` дублює те, що вже є в пакеті |
| `shelf_router` | dependencies | `GET /items`, `GET /items/<id>`, `POST /items` | Ланцюжок `if` по шляху гірше читається і важче тестується |
| `test` | dev_dependencies | Модульні тести | У робочий застосунок тест не входить, тому його немає в `dependencies` |
| `lints` | dev_dependencies | Набір `package:lints/recommended.yaml` і додаткові правила | Без пакета `analysis_options.yaml` не на що послатися |

`pubspec.lock` комітиться: це застосунок, а не бібліотека, тож збірка має
відтворювати ті самі версії.

Обмеження `^1.9.0` означає `>=1.9.0 <2.0.0`. Для `^0.3.1` верхня межа була б
`<0.4.0`: до першої стабільної версії каретка чіпляється до молодшого розряду.

`dart pub outdated`: прямі залежності актуальні. Транзитивні пакети
(`web` через `http`, аналізатор і coverage через `test`) у lock-файлі
відстають на патч. Окремо їх не піднімав: `pubspec.yaml` їх не фіксує,
поведінка програми від цих патчів не змінюється.

## Модель

`Recipe` незмінний: поля `final`, методу, який перезаписує стан, немає.
Домішка `Auditable` змінює `_updatedAt` у `touch`, тому вона підмішана до
`CatalogEntry`, а не до рецепта. Спадкування тут не підходить: журнал не є
різновидом рецепта, це окремий службовий запис.

`id` лишається `назва#кухня` — це ключ сховища і HTTP. `Recipe.cached` цим
ключем не користується. Ключ кешу включає час, складність і склад, тож два
рядки з однаковою назвою і кухнею, але різним часом, дають два об’єкти.
Повторний виклик із тим самим вмістом повертає вже створений екземпляр.

`Ingredient` реалізує `==` і `hashCode`. `Recipe` звіряє склад через них,
а не порівнянням полів інгредієнта вручну.

## Аналізатор

`analysis_options.yaml` підключає `package:lints/recommended.yaml` і додатково
`public_member_api_docs`, `prefer_final_locals`, `prefer_final_in_for_each`,
`prefer_const_constructors`, `prefer_const_declarations`,
`prefer_const_literals_to_create_immutables`, `unnecessary_lambdas`,
`use_super_parameters`, `directives_ordering`, `unawaited_futures`,
`discarded_futures`.

Первинний конструктор у Dart 3.13 не має окремого вузла документації: опис
стоїть на класі. Для `Recipe`, `Ingredient` і `CatalogEntry` на цьому рядку
стоїть `ignore: public_member_api_docs`, щоб `dart analyze` не вимагав
другого коментаря на той самий опис.

## `!`, `late`, `dynamic`

У `lib/` і `bin/` оператора `!`, слова `late` і типу `dynamic` немає.
`is!` — це перевірка типу, не затвердження `!`.

`late` є лише в `test/recipe_book_test.dart` у полів `repo` і `handler`:
їх заповнює `setUp` перед кожним тестом групи HTTP. У тілі тесту значення
вже є, а оголосити його в `main` не виходить, бо для кожної перевірки
потрібен новий репозиторій.

## Мережа і сервер

`MealDbClient.searchMeals` закриває власний `http.Client` у `finally`.
Три рівні відмов:

1. Немає з’єднання — `SocketException` або `http.ClientException`, назовні
   йде `NetworkException`, CLI пише в stderr і повертає код 1.
2. Статус не 2xx — `HttpException`, той самий код завершення. `await` без
   винятку ще не означає успіх.
3. Тіло не є JSON-об’єктом або `meals` не масив — `FormatException`.

TheMealDB не потребує ключа. Пошук `Arrabiata` повертає одну страву: ліміт
CLI не додає записів, яких немає у відповіді.

Сервер піднімає `Repository` зі JSON на старті. `POST /items` додає рецепт
у цей репозиторій процесу; файл на диску перезаписують команди `seed` і
`fetch`. Відповіді йдуть з `content-type: application/json; charset=utf-8`.
Немає сутності — 404, тіло не об’єкт — 400, створено — 201.
