/// HTML сторінки демонстрації книги рецептів.
///
/// Сторінка сама ходить на `/items`: окремого шаблонізатора немає.
String buildDemoPage() => _demoPageHtml;

const String _demoPageHtml = r'''
<!DOCTYPE html>
<html lang="uk">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Книга рецептів</title>
<style>
  :root {
    --bg: #07060f;
    --ink: #f4edff;
    --muted: #b7a6d6;
    --line: rgba(196, 132, 252, 0.35);
    --violet: #a855f7;
    --magenta: #e879f9;
    --pink: #f472b6;
    --glass: rgba(18, 12, 36, 0.72);
  }
  * { box-sizing: border-box; }
  body {
    margin: 0;
    color: var(--ink);
    background:
      radial-gradient(900px 420px at 8% -10%, rgba(168, 85, 247, 0.45), transparent 60%),
      radial-gradient(700px 380px at 100% 0%, rgba(232, 121, 249, 0.28), transparent 55%),
      radial-gradient(600px 400px at 70% 110%, rgba(99, 102, 241, 0.25), transparent 50%),
      var(--bg);
    font: 16px/1.45 "Segoe UI", sans-serif;
    min-height: 100vh;
  }
  body::before {
    content: "";
    position: fixed;
    inset: 0;
    pointer-events: none;
    background-image:
      linear-gradient(rgba(168, 85, 247, 0.06) 1px, transparent 1px),
      linear-gradient(90deg, rgba(168, 85, 247, 0.06) 1px, transparent 1px);
    background-size: 48px 48px;
    mask-image: linear-gradient(180deg, #000, transparent 85%);
  }
  header, main { position: relative; width: min(1100px, calc(100% - 32px)); margin: 0 auto; }
  header { padding: 32px 0 8px; }
  .eyebrow {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    margin: 0 0 10px;
    color: var(--magenta);
    letter-spacing: 0.18em;
    text-transform: uppercase;
    font-size: 12px;
    font-weight: 700;
  }
  .eyebrow i {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    background: var(--pink);
    box-shadow: 0 0 12px var(--pink);
  }
  h1 {
    margin: 0;
    font: 700 52px/0.95 "Segoe UI", sans-serif;
    letter-spacing: -0.045em;
  }
  h1 span {
    color: #fff;
    text-shadow: 0 0 18px rgba(168, 85, 247, 0.95), 0 0 42px rgba(232, 121, 249, 0.75);
  }
  .lede { margin: 12px 0 0; color: var(--muted); max-width: 62ch; }
  code {
    color: var(--pink);
    background: rgba(168, 85, 247, 0.16);
    padding: 1px 6px;
    border-radius: 6px;
  }
  .filters { display: flex; flex-wrap: wrap; gap: 8px; margin: 22px 0 8px; }
  button {
    border: 1px solid var(--line);
    background: rgba(12, 8, 24, 0.65);
    color: var(--ink);
    border-radius: 999px;
    padding: 8px 14px;
    font: inherit;
    cursor: pointer;
    transition: box-shadow 0.15s ease, background 0.15s ease, border-color 0.15s ease;
  }
  button:hover { border-color: var(--magenta); box-shadow: 0 0 16px rgba(232, 121, 249, 0.35); }
  button.active {
    background: linear-gradient(90deg, #7c3aed, #d946ef);
    color: white;
    border-color: transparent;
    box-shadow: 0 0 22px rgba(168, 85, 247, 0.75);
  }
  .layout { display: grid; grid-template-columns: 1fr 300px; gap: 18px; align-items: start; margin-top: 18px; }
  .cards { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 14px; }
  article {
    background: var(--glass);
    border: 1px solid var(--line);
    border-radius: 18px;
    padding: 16px 16px 14px;
    min-height: 168px;
    cursor: pointer;
    backdrop-filter: blur(10px);
    box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.03), 0 10px 30px rgba(0, 0, 0, 0.25);
  }
  article:hover { border-color: var(--violet); box-shadow: 0 0 24px rgba(168, 85, 247, 0.28); }
  article.picked {
    border-color: var(--magenta);
    box-shadow: 0 0 0 1px var(--magenta), 0 0 28px rgba(232, 121, 249, 0.45);
  }
  article.easy { box-shadow: inset 3px 0 0 #c4b5fd; }
  article.medium { box-shadow: inset 3px 0 0 var(--magenta); }
  article.hard { box-shadow: inset 3px 0 0 var(--pink); }
  article.picked.easy, article.picked.medium, article.picked.hard {
    box-shadow: 0 0 0 1px var(--magenta), 0 0 28px rgba(232, 121, 249, 0.45);
  }
  article h2 { margin: 0 0 4px; font: 600 22px/1.2 "Segoe UI", sans-serif; }
  .meta { color: var(--muted); font-size: 14px; }
  .ings { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 12px; }
  .ings span {
    background: rgba(168, 85, 247, 0.16);
    border: 1px solid rgba(196, 132, 252, 0.35);
    color: #f5e9ff;
    border-radius: 999px;
    padding: 3px 9px;
    font-size: 13px;
  }
  aside, form.panel {
    background: var(--glass);
    border: 1px solid var(--line);
    border-radius: 18px;
    padding: 16px;
    backdrop-filter: blur(12px);
  }
  aside { position: sticky; top: 12px; box-shadow: 0 0 32px rgba(124, 58, 237, 0.18); }
  aside h2, form h2 {
    margin: 0 0 10px;
    font: 600 20px/1.2 "Segoe UI", sans-serif;
    text-shadow: 0 0 16px rgba(168, 85, 247, 0.7);
  }
  aside ol { margin: 0; padding-left: 18px; }
  aside li { margin: 6px 0; }
  .empty { color: var(--muted); margin: 0; }
  form.panel { margin: 22px 0 40px; display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
  form h2, form .wide, form .error { grid-column: 1 / -1; }
  label { display: grid; gap: 6px; font-size: 13px; color: var(--muted); letter-spacing: 0.02em; }
  input, select, textarea {
    font: inherit;
    color: var(--ink);
    border: 1px solid var(--line);
    background: rgba(6, 4, 16, 0.75);
    border-radius: 12px;
    padding: 10px 12px;
    outline: none;
  }
  input:focus, select:focus, textarea:focus {
    border-color: var(--magenta);
    box-shadow: 0 0 0 3px rgba(232, 121, 249, 0.25);
  }
  textarea { min-height: 84px; resize: vertical; }
  form button {
    justify-self: start;
    border: 0;
    border-radius: 12px;
    padding: 10px 16px;
    background: linear-gradient(90deg, #7c3aed, #d946ef);
    color: white;
    box-shadow: 0 0 22px rgba(168, 85, 247, 0.65);
  }
  .error { color: var(--pink); min-height: 1.2em; margin: 0; }
  @media (max-width: 800px) {
    h1 { font-size: 40px; }
    .layout, form.panel { grid-template-columns: 1fr; }
    aside { position: static; }
  }
</style>
</head>
<body>
<header>
  <p class="eyebrow"><i></i>вечірнє меню</p>
  <h1>Книга <span>рецептів</span></h1>
  <p class="lede">Позначте страви — однойменні інгредієнти складуться в список покупок.</p>
  <div class="filters" id="filters"></div>
</header>
<main>
  <div class="layout">
    <section class="cards" id="cards"></section>
    <aside>
      <h2>Список покупок</h2>
      <p class="empty" id="empty">Позначте один або кілька рецептів.</p>
      <ol id="list"></ol>
    </aside>
  </div>
  <form class="panel" id="form">
    <h2>Новий рецепт</h2>
    <label>Назва<input name="title" required placeholder="Syrnyky"></label>
    <label>Кухня<input name="cuisine" required placeholder="Ukrainian"></label>
    <label>Хвилини<input name="cookMinutes" type="number" min="1" value="25" required></label>
    <label>Складність
      <select name="difficulty">
        <option value="easy">легка</option>
        <option value="medium">середня</option>
        <option value="hard">складна</option>
      </select>
    </label>
    <label class="wide">Інгредієнти, кожен з нового рядка у вигляді назва:кількість
      <textarea name="ingredients" required placeholder="tvorog:400&#10;egg:2"></textarea>
    </label>
    <p class="error" id="error"></p>
    <button type="submit">Додати рецепт</button>
  </form>
</main>
<script>
const difficultyLabel = { easy: "легка", medium: "середня", hard: "складна" };
let recipes = [];
let cuisine = "";
const picked = new Set();

function recipeId(recipe) {
  return recipe.title + "#" + recipe.cuisine;
}

async function load() {
  const response = await fetch("/items");
  recipes = await response.json();
  if (cuisine && !recipes.some((recipe) => recipe.cuisine === cuisine)) {
    cuisine = "";
  }
  render();
}

function renderFilters() {
  const names = [...new Set(recipes.map((recipe) => recipe.cuisine))].sort();
  const host = document.getElementById("filters");
  host.replaceChildren();
  for (const name of ["", ...names]) {
    const button = document.createElement("button");
    button.type = "button";
    button.textContent = name || "Усі кухні";
    button.className = name === cuisine ? "active" : "";
    button.addEventListener("click", () => {
      cuisine = name;
      render();
    });
    host.appendChild(button);
  }
}

function renderCards() {
  const host = document.getElementById("cards");
  host.replaceChildren();
  const visible = recipes.filter((recipe) => !cuisine || recipe.cuisine === cuisine);
  for (const recipe of visible) {
    const card = document.createElement("article");
    card.className = recipe.difficulty + (picked.has(recipeId(recipe)) ? " picked" : "");
    const title = document.createElement("h2");
    title.textContent = recipe.title;
    const meta = document.createElement("p");
    meta.className = "meta";
    meta.textContent = recipe.cuisine + " · " + recipe.cookMinutes + " хв · " +
      (difficultyLabel[recipe.difficulty] || recipe.difficulty);
    const ings = document.createElement("div");
    ings.className = "ings";
    for (const item of recipe.ingredients) {
      const chip = document.createElement("span");
      chip.textContent = item.name + " " + item.amount;
      ings.appendChild(chip);
    }
    card.append(title, meta, ings);
    card.addEventListener("click", () => {
      const id = recipeId(recipe);
      if (picked.has(id)) picked.delete(id); else picked.add(id);
      render();
    });
    host.appendChild(card);
  }
}

function renderList() {
  const totals = new Map();
  for (const recipe of recipes) {
    if (!picked.has(recipeId(recipe))) continue;
    for (const item of recipe.ingredients) {
      totals.set(item.name, (totals.get(item.name) || 0) + item.amount);
    }
  }
  const rows = [...totals.entries()].sort((a, b) => a[0].localeCompare(b[0], "uk"));
  document.getElementById("empty").hidden = rows.length > 0;
  const list = document.getElementById("list");
  list.replaceChildren();
  for (const [name, amount] of rows) {
    const li = document.createElement("li");
    li.textContent = name + " — " + amount;
    list.appendChild(li);
  }
}

function render() {
  renderFilters();
  renderCards();
  renderList();
}

document.getElementById("form").addEventListener("submit", async (event) => {
  event.preventDefault();
  const error = document.getElementById("error");
  error.textContent = "";
  const data = new FormData(event.target);
  const ingredients = [];
  for (const line of String(data.get("ingredients")).split("\n")) {
    const trimmed = line.trim();
    if (!trimmed) continue;
    const parts = trimmed.split(":");
    const amount = parts.length === 2 ? Number(parts[1]) : NaN;
    if (!parts[0].trim() || !Number.isFinite(amount)) {
      error.textContent = "Кожен інгредієнт має бути у вигляді назва:кількість";
      return;
    }
    ingredients.push({ name: parts[0].trim(), amount });
  }
  const response = await fetch("/items", {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({
      title: String(data.get("title")).trim(),
      cuisine: String(data.get("cuisine")).trim(),
      cookMinutes: Number(data.get("cookMinutes")),
      difficulty: data.get("difficulty"),
      ingredients
    })
  });
  if (!response.ok) {
    const body = await response.json();
    error.textContent = response.status + " " + (body.error || "");
    return;
  }
  event.target.reset();
  await load();
});

load();
</script>
</body>
</html>
''';
