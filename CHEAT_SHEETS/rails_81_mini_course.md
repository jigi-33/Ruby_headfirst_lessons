# Ruby on Rails 8.1: мини-курс с нуля

Продолжение курса по Ruby. Формат прежний: лаконично → полный рабочий пример → рекомендации «чем расширить».

Основа: **Ruby 3.4** и **Rails 8.1** (актуальная серия; поддерживает Ruby 3.2+, но 3.4 — лучший выбор).

База данных — **SQLite3**, в Rails 8 она продакшн-годна и ставится по умолчанию, поэтому весь курс работает без установки PostgreSQL.

## Содержание

- [0. Подготовка](#0-подготовка) — установка, архитектура MVC, карты каталогов
- Уроки 1–5: приложение, маршруты, контроллеры, шаблоны ERB, параметры запроса
- Уроки 6–12: модели, миграции, CRUD, формы, валидации
- Уроки 13–15: resources, связи таблиц, запросы ActiveRecord
- Уроки 16–19: сессии, аутентификация Rails 8, JSON-API, тесты
- Урок 20: итоговое приложение «Заметки» — сборка всего курса
- [21. Чек-лист, словарь команд, что дальше](#21-чек-лист-и-типичные-ошибки)

---

## 0. Подготовка среды

### 0.1. Установка

**Нужны: Ruby 3.4, SQLite3 с заголовками, компилятор. На ALT Linux:**

```bash
sudo apt-get install ruby ruby-devel gcc make libsqlite3-devel
gem install rails
rails -v          # должно показать Rails 8.1.x (если выдал старое — см. примечание ниже)
ruby -v           # Ruby 3.4.x
```

**Если `rails -v` показывает устаревшую версию:** в PATH попал старый исполняемый файл. Проверьте `gem list rails` и вызывайте точечно (`~/.gem/ruby/3.4.0/bin/rails`) или обновите PATH под свою схему установки гемов (системной, `~/.gem/ruby/3.4.0/bin` или rvm — см. отдельную памятку по ALT Linux).

**Заголовки SQLite обязательны:** при `bundle install` гем `sqlite3` компилируется из исходников.

### 0.2. Архитектура MVC и конвенции

**Rails устроен по принципу MVC: запрос идёт в маршрутизатор → маршрутизатор вызывает действие контроллера → контроллер общается с моделью (данные) → контроллер рендерит шаблон (представление). Названия файлов подбираются автоматически по конвенциям — класс `Note` и таблица `notes`, контроллер `NotesController` и шаблоны `app/views/notes/*` связываются без единой строчки «конфигурации».**

| Каталог | Что там |
|---|---|
| `app/models` | модели: таблицы и бизнес-правила |
| `app/controllers` | контроллеры: обработка запроса |
| `app/views` | шаблоны ERB — HTML с вставками Ruby |
| `app/helpers` | вспомогательные методы для шаблонов |
| `config/routes.rb` | маршруты: какой URL в какое действие |
| `db/migrate` | миграции — история изменения схемы БД |
| `db/schema.rb` | текущая схема БД (пересобирается из миграций) |
| `db/*.sqlite3` | сами базы SQLite (в dev — `db/development.sqlite3`) |
| `log/development.log` | журнал запросов — читайте его постоянно |
| `Gemfile` | список гемов проекта (аналог package.json) |

### 0.3. Три команды на весь курс

```bash
bin/rails server     # веб-сервер на http://localhost:3000
bin/rails console    # интерактивная консоль с загруженным приложением
bin/rails routes     # распечатать все маршруты (с префиксами-хелперами)
```

**Всё генерируемое — через `bin/rails generate`, изменения схемы — через `bin/rails db:migrate`. Сервер можно не перезапускать при правках кода: в режиме разработки Rails перечитывает файлы сам.**

---

## Урок 1. Новое приложение и сервер

**Каждое приложение Rails — генерируется командой `rails new`. Сразу после генерации в нём уже работает страница по адресу `/up` (панель «Rails is running»).**

```bash
rails new blog          # ~1–2 минуты: генерирует каркас и ставит гемы
cd blog
bin/rails server        # или короче: bin/rails s
```

Откройте в браузере `http://localhost:3000/up` — увидите служебную страницу с номером версии Rails.

**Что внутри сгенерированного каркаса (главное):**

```text
blog/
├── app/               # ваш код: модели, контроллеры, вьюхи
├── config/routes.rb   # маршруты — первый файл, который мы будем менять
├── db/                # миграции и схема
├── Gemfile            # зависимости проекта
└── log/               # журналы; tail -f log/development.log очень полезен
```

**Примечание о фронтенде:** Rails 8 по умолчанию использует Tailwind CSS и «no-build» стек (без Webpack и Node.js). Полная сборка фронтенда идёт командой `bin/dev`; для этого мини-курса она не нужна — базовый CSS уже подключён, свои стили добавим в уроке 4.

Что расширить: посмотрите `bin/rails --help` — список всех команд (вместо запоминания).

## Урок 2. Первый маршрут и контроллер

**Маршрут — соответствие «URL → действие контроллера». Контроллер — класс Ruby, каждое публичное действие — метод. Это сердце Rails: всё остальное вокруг этого.**

```bash
bin/rails generate controller Pages hello
```

Генератор создаст контроллер, шаблон и (не)нужное — нам важны два файла.

**1) `config/routes.rb` — добавьте одну строку:**

```ruby
Rails.application.routes.draw do
  get "/hello", to: "pages#hello"    # GET /hello → PagesController#hello
  get "/up",    to: "rails/health#show"   # служебный маршрут Rails 8 (уже есть)
end
```

**2) `app/controllers/pages_controller.rb` — самый простой ответ без шаблона:**

```ruby
class PagesController < ApplicationController
  # действие hello: рендерим текст напрямую, без вьюхи
  def hello
    render plain: "Привет, Rails!"
  end
end
```

Запустите сервер и откройте `http://localhost:3000/hello`.

Что расширить: добавьте маршрут `get "/bye", to: "pages#bye"` и действие-тёзку.

## Урок 3. ERB-шаблон и переменные контроллера

**По конвенции действие `hello` автоматически рендерит файл `app/views/pages/hello.html.erb`. Данные передаются во вьюху через переменные экземпляра `@переменная` — они видны в шаблоне без всяких параметров. Шаблон — это ERB: HTML, где Ruby-код вставляется между `<%= %>` (вывести) и `<% %>` (выполнить без вывода).**

```bash
bin/rails generate controller Pages hello   # если ещё не делали
```

**1) `app/controllers/pages_controller.rb`:**

```ruby
class PagesController < ApplicationController
  def hello
    # переменные с @ автоматически становятся доступными в шаблоне
    @title = "Приветствие"
    @items = %w[маршруты контроллеры шаблоны модели]
    # render не нужен: Rails сам найдёт app/views/pages/hello.html.erb
  end
end
```

**2) `app/views/pages/hello.html.erb`:**

```erb
<h1><%= @title %></h1>

<ul>
  <% @items.each do |item| %>        <%# строка кода без вывода %>
    <li><%= item %></li>             <%# вывод со встроенным экранированием %>
  <% end %>
</ul>

<p>Сейчас <%= Time.now.strftime("%H:%M") %>.</p>
```

**Важно про безопасность:** `<%= %>` экранирует HTML автоматически (`<h1>` в строке станет `&lt;h1&gt;`). Для вставки HTML доверенного происхождения — `raw` или `.html_safe`, но новичку лучше их не трогать.

Что расширить: введите во вьюхе `<%= h("<b>жирный</b>") %>` и убедитесь, что скобки выводятся текстом, а не превращаются в HTML.

## Урок 4. Layout и partials — переиспользование разметки

**Каждый шаблон рендерится внутри общего каркаса — `app/views/layouts/application.html.erb` (в нём же подключаются CSS/JS). Повторяемые фрагменты выносятся в partials: файлы с подчёркиванием `_card.html.erb`, вызываются через `render`.**

**1) Посмотрите каркас `app/views/layouts/application.html.erb` — там найдёте:**

```erb
<body>
  <%= yield %>          <%# сюда вставляется содержимое конкретного шаблона %>
</body>
```

Добавьте над `yield` постоянный заголовок сайта:

```erb
<header>
  <h1>Мини-блог</h1>
</header>
<%= yield %>
```

**2) Partial — фрагмент `app/views/pages/_card.html.erb`:**

```erb
<%# локальная переменная item передаётся через locals %>
<div class="card">
  <strong><%= item %></strong>
</div>
```

**3) Использование в `hello.html.erb`:**

```erb
<%= render partial: "card", collection: @items, as: :item %>
```

Строка отрисует `_card.html.erb` для каждого элемента списка.

**4) Свои стили — файл `app/assets/stylesheets/application.css` (в Rails 8 собирается Propshaft'ом, конкатенация без магии):**

```css
.card {
  border: 1px solid #ddd;
  border-radius: 8px;
  padding: 12px;
  margin-bottom: 8px;
}
```

Что расширить: добавьте навигацию `<nav>` с ссылками `link_to "Главная", root_path` — пока маршрут `root_path` не задан (см. урок 13).

## Урок 5. Параметры запроса: из URL и из формы

**Всё, что прислал браузер, попадает в хеш `params`. Два источника: сегменты пути (`/greet/:name`) и строка запроса (`?q=...`). Это фундамент всей работы с вводом пользователя.**

**1) `config/routes.rb` — маршрут с динамическим сегментом:**

```ruby
get "/greet/:name", to: "pages#greet"   # :name — часть URL, попадёт в params
```

**2) `app/controllers/pages_controller.rb`:**

```ruby
class PagesController < ApplicationController
  # ...

  def greet
    # params[:name] — из пути; params[:q] — из строки запроса /greet/Аня?q=дружески
    @name = params[:name]
    @style = params[:q]
  end
end
```

**3) `app/views/pages/greet.html.erb`:**

```erb
<h1>Привет, <%= @name %>!</h1>
<% if @style == "дружески" %>
  <p>Рад тебя видеть 🤝</p>
<% end %>
```

Проверьте: `http://localhost:3000/greet/Аня?q=дружески`.

**Стойкое правило безопасности: всё, что пришло из браузера — ненадёжно. Ничего из `params` не вставляйте в SQL и не выводите через `raw` — экранирование ERB (урок 3) и параметризация запросов ActiveRecord защищают автоматически, но только пока вы их не обходите.**

Что расширить: добавьте `redirect_to "/hello", status: :see_other` при каком-нибудь условии — и понаблюдайте за redirect в `log/development.log`.

## Урок 6. Модель и миграции: первая таблица

**Модель — класс Ruby, отражающий таблицу БД. Миграция — Ruby-файл, описывающий изменение схемы. Генератор делает и то и то, миграция применяется командой `db:migrate`. С этого урока появляется настоящая база SQLite.**

```bash
bin/rails generate model Note title:string body:text
# создаст: app/models/note.rb, db/migrate/xxx_create_notes.rb,
#          test/models/note_test.rb

bin/rails db:migrate    # выполнить миграцию (создать таблицу notes)
```

**Сгенерированная миграция `db/migrate/xxx_create_notes.rb`:**

```ruby
class CreateNotes < ActiveRecord::Migration[8.1]
  def change
    create_table :notes do |t|
      t.string :title
      t.text   :body

      t.timestamps          # created_at и updated_at — всегда полезны
    end
  end
end
```

**Модель `app/models/note.rb` — пока пустой класс, наследующий ApplicationRecord:**

```ruby
class Note < ApplicationRecord
  # пока ничего — Rails уже знает всё о таблице notes по конвенции
end
```

**Результат виден в `db/schema.rb` — текущей схеме, которую Rails поддерживает из миграций. Полезные команды:**

```bash
bin/rails db:rollback        # откатить последнюю миграцию
bin/rails db:migrate:status  # список: применённые / не применённые
bin/rails dbconsole          # SQL-клиент к базе (SQLite: таблица notes)
```

**Связка с прошлым конспектом:** база — обычный файл `db/development.sqlite3`, тот же SQLite, что мы разбирали раньше (WAL, PRAGMA — всё как там). Здесь Rails управляет схемой через миграции — это и есть аналог Sequel::Migrator из того конспекта.

Что расширить: сгенерируйте вторую миграцию на добавление колонки — `bin/rails generate migration AddAuthorToNotes author:string`, посмотрите содержимое, выполните `db:migrate`.

## Урок 7. CRUD в консоли (ActiveRecord)

**Прежде чем строить интерфейс — научитесь работать с данными через `bin/rails console`. Это безопасно и полезно: все операции CRUD (Create, Read, Update, Delete) пробуются интерактивно.**

```bash
bin/rails console    # коротко: bin/rails c
```

```ruby
# Create — два способа
n = Note.new(title: "Первая заметка", body: "Учусь Rails")
n.save                    # возвращает true/false; при false — n.errors

Note.create(title: "Вторая", body: "Метод create — new+save в один шаг")

# Read
Note.all                  # все записи
Note.count                # количество
Note.find(1)              # по первичному ключу; исключение, если нет
Note.find_by(title: "Первая заметка")   # nil, если нет
Note.where("body LIKE ?", "%Rails%")    # фильтр с параметрами (безопасно!)
Note.order(created_at: :desc).limit(3)  # сортировка + ограничение

# Update
n = Note.find(1)
n.update(title: "Первая (обновлено)")   # save с проверкой валидаций
n.update_column(:title, "Первая!")      # без валидаций — осторожно

# Delete
n.destroy                 # удаляет запись
Note.first.destroy

# Важно: .where возвращает отношение (Relation) — ленивое, цепляемое
Note.where("body LIKE ?", "%Rails%").order(:title).limit(2).each { |x| puts x.title }
```

**Правило параметризации: никогда не вставляйте значения в SQL-строку напрямую (`Note.where("title = '#{x}'")`) — только через `?` или хеш-условия (`Note.where(title: x)`). Rails сам защищает от SQL-инъекций, пока вы не обходите механизм.**

Что расширить: попробуйте `Note.create` без `title` — и увидите, что запись сохранится; в уроке 12 добавим валидации, и такое сохранение перестанет работать.

## Урок 8. Список записей: контроллер + модель + вьюха

**Первая страница на реальных данных: действие `index` выбирает записи, шаблон выводит циклом. Классический «первый экран» любого приложения Rails.**

**1) `app/controllers/notes_controller.rb` (создайте файл вручную — так яснее, что нужно минимуму):**

```ruby
class NotesController < ApplicationController
  def index
    @notes = Note.order(created_at: :desc)   # свежие сверху
  end
end
```

**2) `config/routes.rb`:**

```ruby
get "/notes", to: "notes#index"
```

**3) `app/views/notes/index.html.erb`:**

```erb
<h1>Заметки</h1>

<ul>
  <% @notes.each do |note| %>
    <li><strong><%= note.title %></strong>
        <small><%= note.created_at.strftime("%d.%m.%Y %H:%M") %></small>
    </li>
  <% end %>
</ul>

<p><%= @notes.size %> заметок</p>
```

Откройте `http://localhost:3000/notes` — увидите записи из консоли урока 7.

**Кстати: вместо ручного создания контроллера можно было запустить `bin/rails generate controller Notes index` — генератор сделает то же и добавит тесты-заготовки. В курсе создаём файлы руками, чтобы видеть минимум, а не «магию» генератора.**

Что расширить: пустой список выведет заголовок без ни одной строки — оберните вывод в `<% if @notes.any? %> … <% else %> пока пусто <% end %>`. (Проще всего перенести из сгенерированного scaffold — см. урок 13.)

## Урок 9. Форма создания: form_with и сильные параметры

**Форма строится хелпером `form_with model: @note` — Rails сам построит action и method по состоянию объекта (новый — POST, существующий — PATCH). Данные формы приходят в `params[:note]`, но в модель их можно передать **только после отбора полей** — это «сильные параметры» (strong params), защита от массового присваивания.**

**1) `app/controllers/notes_controller.rb`:**

```ruby
class NotesController < ApplicationController
  # ... (index из урока 8)

  def new
    @note = Note.new                     # пустой объект для формы
  end

  def create
    @note = Note.new(note_params)        # безопасный отбор полей

    if @note.save                        # валидации пока не заданы — сохранится
      redirect_to "/notes", notice: "Заметка создана"
    else
      render :new, status: :unprocessable_entity   # повторно показать форму
    end
  end

  private

  # РАЗРЕШЁННЫЕ поля. Всё остальное из params отфильтруется.
  def note_params
    params.require(:note).permit(:title, :body)
  end
end
```

**2) `config/routes.rb`:**

```ruby
get  "/notes/new", to: "notes#new"
post "/notes",     to: "notes#create"
```

**3) `app/views/notes/new.html.erb`:**

```erb
<h1>Новая заметка</h1>

<%= form_with model: @note do |form| %>
  <p>
    <%= form.label :title %>
    <%= form.text_field :title %>
  </p>
  <p>
    <%= form.label :body %>
    <%= form.text_area :body, rows: 6 %>
  </p>
  <%= form.submit "Сохранить" %>
<% end %>
```

**Как это работает по шагам:** форма отправляет POST с полями вида `note[title]` → Rails собирает их в `params[:note]` → `note_params` отбирает разрешённые → модель создаётся и сохраняется → redirect или повторный рендер формы.

**Про CSRF:** внутри `form_with` Rails автоматически вставляет скрытое поле `authenticity_token`, а контроллер проверяет его. Злоумышленник не сможет отправить форму «от чужого имени» — защита включена по умолчанию.

Что расширить: после redirect_to обновите `log/development.log` — увидите тройку: POST → Redirect 303 → GET /notes (HTTP-паттерн Post-Redirect-Get, обязательный для форм).

## Урок 10. Показ и удаление одной записи

**Шаблон `show` отображает конкретную запись по `params[:id]`; удаление — действие `destroy`. В Rails 7+ удаление выполняется формой/кнопкой (`button_to`), а не простой ссылкой — чтобы это был POST-запрос, а не GET (клики по ссылкам в интернете не должны ничего удалять).**

**1) В `notes_controller.rb`:**

```ruby
  # ... (index, new, create)

  def show
    @note = Note.find(params[:id])      # исключение, если нет записи
  end

  def destroy
    @note = Note.find(params[:id])
    @note.destroy
    redirect_to notes_path, notice: "Заметка удалена"
  end
```

**2) В `config/routes.rb`:**

```ruby
get    "/notes/:id",    to: "notes#show"
delete "/notes/:id",    to: "notes#destroy"
```

**3) `app/views/notes/show.html.erb`:**

```erb
<h1><%= @note.title %></h1>
<p><%= simple_format(@note.body) %></p>   <%# переводит \n в <p> и <br> %>

<p><small>Создано: <%= @note.created_at.strftime("%d.%m.%Y") %></small></p>

<%= link_to "К списку", notes_path %>
<%= button_to "Удалить", @note, method: :delete, form: { data: { turbo_confirm: "Удалить навсегда?" } } %>
```

**4) В `app/views/notes/index.html.erb` сделайте заголовок ссылкой на show:**

```erb
<li><%= link_to note.title, note %>   <%# note — хелпер note_path(note) %>
```

**Короткие URL-хелперы:** `notes_path` → `/notes`, `note_path(note)` → `/notes/1`. После подключения `resources` (урок 13) они работают везде — и в контроллерах (`redirect_to @note`), и в шаблонах.

Что расширить: попробуйте открыть несуществующий `/notes/9999` — увидите стандартную ошибку 404. Отлов «RecordNotFound» руками (пока рано) — тема уроков о обработке исключений в контроллерах.

## Урок 11. Редактирование: edit и update

**Редактирование переиспользует форму из урока 9: Rails сам меняет action/method (на PATCH), а `form_with model: @note` заполняет поля текущими значениями. Разница между create и update — всего в паре строк контроллера.**

**1) В `notes_controller.rb`:**

```ruby
  # ... (index, new, create, show, destroy)

  def edit
    @note = Note.find(params[:id])
  end

  def update
    @note = Note.find(params[:id])
    if @note.update(note_params)         # update = assign + save
      redirect_to @note, notice: "Заметка обновлена"
    else
      render :edit, status: :unprocessable_entity
    end
  end
```

**2) В `config/routes.rb`:**

```ruby
get   "/notes/:id/edit", to: "notes#edit"
patch "/notes/:id",      to: "notes#update"
```

**3) `app/views/notes/edit.html.erb` — форма та же, что в new, только переменная другая:**

```erb
<h1>Редактировать</h1>
<%= form_with model: @note do |form| %>
  <p><%= form.label :title %><%= form.text_field :title %></p>
  <p><%= form.label :body %><%= form.text_area :body, rows: 6 %></p>
  <%= form.submit "Сохранить" %>
<% end %>
<%= link_to "К записи", @note %>
```

**4) Ссылки в `index.html.erb` и `show.html.erb`:**

```erb
<%= link_to "Изменить", edit_note_path(@note) %>
```

**Обратите внимание: `form_with model: @note` без единого параметра строит правильную форму и для создания, и для редактирования. Это результат конвенции: у нового объекта Rails вызывает `create`, у сохранённого — `update`.**

Что расширить: один и тот же код формы вынесите в partial `_form.html.erb` и рендерите его из обоих шаблонов через `render "form"`.

## Урок 12. Валидации модели

**Валидации — правила целостности данных, задаваемые в модели. Они срабатывают в `save`/`update`: при нарушении запись не сохраняется, а ошибки попадают в `errors`. Контроллер уже умеет их обрабатывать (ветка else из уроков 9 и 11) — теперь ошибки можно показать пользователю.**

**1) `app/models/note.rb`:**

```ruby
class Note < ApplicationRecord
  validates :title, presence: true, length: { maximum: 100 }
  validates :body,  presence: true
  validates :title, uniqueness: true   # при желании; для обучающего приложения часто лишнее
end
```

**2) Проверка в консоли:**

```ruby
n = Note.new(body: "без заголовка")
n.save           # => false
n.errors.full_messages   # => ["Title can't be blank"]
n.valid?         # => false
```

**3) Показ ошибок в форме — добавьте в начало `new.html.erb` и `edit.html.erb` (или в partial `_form.html.erb`):**

```erb
<% if @note.errors.any? %>
  <div class="errors">
    <h3>Не удалось сохранить:</h3>
    <ul>
      <% @note.errors.full_messages.each do |msg| %>
        <li><%= msg %></li>
      <% end %>
    </ul>
  </div>
<% end %>
```

**Частые валидации, которые пригодятся дальше:**

```ruby
validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
validates :price, numericality: { greater_than_or_equal_to: 0 }
validates :status, inclusion: { in: %w[draft published] }
```

**Два правила:** валидации живут в модели, не в контроллере и не в шаблоне; они защищают от «мусорных» данных, но не заменяют ограничения БД — важные ограничения дублируйте на уровне миграций (например, `null: false`, unique-индексы).

Что расширить: в консоли попробуйте сохранить заметку с длинным заголовком (101 символ) — и убедитесь, что ограничение работает.

## Урок 13. resources: семь действий одним маршрутом

**К настоящему моменту мы вручную описали 7 маршрутов. `resources :notes` заменяет их все одной строкой, а заодно включает привычные URL-хелперы. Это стандарт Rails — так пишут все реальные приложения.**

**Замените маршрут заметок в `config/routes.rb` на:**

```ruby
resources :notes
# эквивалентно строкам из уроков 8–11:
# GET  /notes          → index    notes_path
# GET  /notes/new      → new      new_note_path
# POST /notes          → create   notes_path
# GET  /notes/:id      → show     note_path(note)
# GET  /notes/:id/edit → edit     edit_note_path(note)
# PATCH/notes/:id      → update   note_path(note)
# DELETE /notes/:id    → destroy  note_path(note)
```

**Проверка — команда `bin/rails routes` покажет таблицу маршрутов с префиксами. Также задайте главную страницу:**

```ruby
Rails.application.routes.draw do
  root "notes#index"        # http://localhost:3000 → список заметок
  resources :notes
end
```

**С этого момента во всём коде можно использовать короткие хелперы:**

```erb
<%= link_to "Новая", new_note_path %>
<%= link_to "Изменить", edit_note_path(@note) %>
<%= button_to "Удалить", @note, method: :delete %>
```

**Сокращения в контроллере тоже возможны — `redirect_to @note` вместо `redirect_to note_path(@note)` (Rails развернёт объект модели в путь show).**

Что расширить: ограничьте маршрут по смыслу, если какое-то действие не нужно — `resources :notes, only: [:index, :show]`.

## Урок 14. Связи таблиц: has_many и belongs_to

**Одна заметка — много комментариев. Это классическая связь 1:N: в таблице `comments` внешний ключ `note_id`, а в моделях объявляются `belongs_to` и `has_many` — после чего Rails сам строит все запросы между таблицами.**

```bash
bin/rails generate model Comment note:references body:text
bin/rails db:migrate
```

**`note:references` в генераторе сразу создаёт колонку `note_id` и индекс — проверьте миграцию.**

**1) Модели — свяжите их:**

```ruby
# app/models/note.rb
class Note < ApplicationRecord
  has_many :comments, dependent: :destroy    # удалили заметку → удалились комментарии
  validates :title, presence: true
end

# app/models/comment.rb
class Comment < ApplicationRecord
  belongs_to :note                            # обязателен note_id
  validates :body, presence: true
end
```

**2) Работа в консоли:**

```ruby
note = Note.find(1)
note.comments.create(body: "Отличный урок!")   # создать комментарий
note.comments                                    # все комментарии заметки
note.comments.count
note.comments.where("body LIKE ?", "%Rails%")

comment = note.comments.build(body: "черновик") # создать в памяти без сохранения
comment.save

comment.note            # обратный переход belongs_to
```

**3) Вывод комментариев на странице заметки — в `app/views/notes/show.html.erb`:**

```erb
<h2>Комментарии</h2>
<% @note.comments.each do |comment| %>
  <p><%= comment.body %> <small><%= comment.created_at.strftime("%d.%m.%y") %></small></p>
<% end %>

<%# вложенная форма: comment принадлежит note %>
<%= form_with model: [@note, Comment.new] do |form| %>
  <%= form.text_area :body, rows: 2, placeholder: "Ваш комментарий…" %>
  <%= form.submit "Добавить" %>
<% end %>
```

**4) Действие в `CommentsController` (новый файл):**

```ruby
class CommentsController < ApplicationController
  def create
    @note = Note.find(params[:note_id])
    @comment = @note.comments.create(comment_params)
    redirect_to @note
  end

  private

  def comment_params
    params.require(:comment).permit(:body)
  end
end
```

**5) Маршрут — вложенный ресурс:**

```ruby
resources :notes do
  resources :comments, only: [:create]
end
```

Что расширить: добавьте удаление комментария (`destroy` в том же контроллере и `button_to` под каждым комментарием).

## Урок 15. Запросы и скоупы: где живёт бизнес-логика данных

**Вместо повторения условий запросов в контроллерах — объявляйте их в модели как «скоупы». Это читаемо, тестируемо и повторно используемо.**

**1) `app/models/note.rb`:**

```ruby
class Note < ApplicationRecord
  has_many :comments, dependent: :destroy

  validates :title, presence: true

  # скоуп — именованный запрос, доступный как метод класса
  scope :recent,  -> { order(created_at: :desc).limit(10) }
  scope :titled,  ->(word) { where("title LIKE ?", "%#{word}%") }
end
```

**2) В контроллере — замените прямой запрос:**

```ruby
def index
  if (word = params[:q]).present?
    @notes = Note.titled(word)
  else
    @notes = Note.recent
  end
end
```

**3) Поиск — форма GET в `index.html.erb`:**

```erb
<%= form_with url: notes_path, method: :get do |form| %>
  <%= form.text_field :q, placeholder: "Поиск по заголовку" %>
  <%= form.submit "Найти" %>
<% end %>
```

**Обратите внимание: форма поиска — GET-запрос (данные только читаем), и условия передаются через `params[:q]`. Всё то же самое, что и в уроке 5, только теперь по адресу `/notes?q=слово`.**

**Полезные методы запросов (проверьте в консоли):**

```ruby
Note.where("created_at > ?", 1.week.ago)   # диапазоны времени
Note.where(title: ["Первая!", "Вторая"])   # массив → SQL IN
Note.pluck(:title)                          # только колонка
Note.any?; Note.exists?(5)                  # есть ли записи
Note.joins(:comments).group("notes.id").count  # заметки с числом комментариев
```

Что расширить: скоуп `with_comments` через `where.associated(:comments)` — заметки, у которых есть хотя бы один комментарий.

## Урок 16. Состояние между запросами: сессия и flash

**HTTP сам по себе не помнит пользователя. Rails решает это двумя механизмами: `session` — стойкие данные пользователя (хеш, живёт между запросами, хранится в зашифрованной куке), и `flash` — сообщения ровно на один следующий запрос.**

**1) flash — вы уже пользовались им в `redirect_to ... notice: "..."`. Покажем сообщения в каркасе — `app/views/layouts/application.html.erb`:**

```erb
<% if notice %>
  <p class="flash"><%= notice %></p>
<% end %>
```

**2) session — простейший пример «счётчика визитов» в `PagesController`:**

```ruby
class PagesController < ApplicationController
  def hello
    session[:visits] = session[:visits].to_i + 1
    @visits = session[:visits]        # растёт при каждом заходе с этого браузера
    session.delete(:visits) if @visits > 5   # пример сброса
  end
end
```

**Ключевое различие: `params` живёт один запрос (данные запроса), `flash` — два запроса (сообщение после redirect), `session` — до выхода из браузера/сессии (данные пользователя). Ошибка новичка — хранить в session то, что должно жить в базе, и наоборот.**

Что расширить: выведите в каркасе `session[:visits]` как «вы здесь #{n}-й раз» и посмотрите, как кука перезагружается между перезапусками сервера.

## Урок 17. Аутентификация: встроенный генератор Rails 8

**Начиная с Rails 8, в фреймворке есть штатный генератор аутентификации: он разворачивает модель User, вход по email+паролю, сессии в базе и сброс пароля — без гемов вроде Devise. Для обучения это отличный рабочий минимум; для регистрации (sign-up) код пишете сами — покажем ниже.**

```bash
bin/rails generate authentication    # модели User/Session, контроллеры, concern
bin/rails db:migrate
```

**Что появилось (главное):**

- `app/models/user.rb` — с `has_secure_password` (пароли хранятся только в виде хеша, гем `bcrypt` уже в Gemfile);
- `app/controllers/sessions_controller.rb` — вход/выход (`/session/new` — форма логина);
- `app/controllers/concerns/authentication.rb` — модуль с методами `require_authentication`, `Current.user`, `authenticated?`;
- маршруты `resource :session` и `resources :passwords` уже добавлены.

**1) Создайте первого пользователя в консоли:**

```ruby
User.create!(email_address: "student@example.com", password: "s3cret1234", password_confirmation: "s3cret1234")
```

**2) Простая регистрация — контроллер `RegistrationsController` (Rails её не генерирует):**

```ruby
class RegistrationsController < ApplicationController
  allow_unauthenticated_access

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    if @user.save
      start_new_session_for @user            # метод из concern — сразу залогиниться
      redirect_to root_path, notice: "Добро пожаловать!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:email_address, :password, :password_confirmation)
  end
end
```

**3) Маршрут и форма:**

```ruby
# config/routes.rb
resource :registration, only: [:new, :create]   # → /registration/new
```

```erb
<%= form_with model: @user, url: registration_path do |form| %>
  <%= form.email_field :email_address, placeholder: "email" %>
  <%= form.password_field :password %>
  <%= form.password_field :password_confirmation %>
  <%= form.submit "Зарегистрироваться" %>
<% end %>
```

**4) Защита страниц: добавьте в `NotesController` одну строку — и всё приложение станет доступно только после входа:**

```ruby
class NotesController < ApplicationController
  require_authentication      # before_action из concern: нет сессии → редирект на /session/new
  # ...
end
```

**Текущий пользователь доступен как `Current.user` (в контроллерах и шаблонах): например, в `index.html.erb` — `<% if authenticated? %>Здравствуйте, <%= Current.user.email_address %><% end %>`.**

Что расширить: свяжите заметки с авторами — миграция `AddUserToNotes user:references`, и показывайте в списке только свои заметки: `Note.where(user: Current.user)`.

## Урок 18. JSON-API за один урок

**Иногда нужен не HTML, а данные для внешнего клиента (мобильного приложения, скрипта). Rails умеет отдавать JSON одной строкой.**

**1) Маршрут (namespace `api` — хорошая привычка):**

```ruby
# config/routes.rb
namespace :api, defaults: { format: :json } do
  resources :notes, only: [:index, :show]
end
```

**2) Контроллер `app/controllers/api/notes_controller.rb`:**

```ruby
module Api
  class NotesController < ApplicationController
    def index
      render json: Note.recent
    end

    def show
      render json: Note.find(params[:id])
    end
  end
end
```

Проверьте: `http://localhost:3000/api/notes` и `/api/notes/1` (в новом окне браузера).

**3) Полезные опции вывода:**

```ruby
render json: Note.recent, only: [:id, :title]                     # убрать лишнее
render json: @note, include: :comments                            # вложенные связи
render json: { error: "не найдено" }, status: :not_found          # ошибка и код
```

**Не путайте: тот же шаблон ERB (HTML) и `render json:` — это разные ответы. API-контроллеры — отдельное дерево каталогов `app/controllers/api/`, это осознанный шаг к полноценному API-приложению.**

Что расширить: создайте `GET /api/notes/:id/comments` — список комментариев одной заметки.

## Урок 19. Тесты: первый проход

**Rails из коробки генерирует тесты (Minitest) и хранит их в `test/`. Для модели — проверяем валидации и методы, для контроллера — код ответа и редиректы. Тесты запускаются командой `bin/rails test` — это ваш «страховочный трос» при каждой правке.**

**1) `test/models/note_test.rb` (файл уже создан генератором модели):**

```ruby
require "test_helper"

class NoteTest < ActiveSupport::TestCase
  test "заметка без заголовка невалидна" do
    note = Note.new(body: "без заголовка")
    assert_not note.valid?
    assert_includes note.errors[:title], "can't be blank"
  end

  test "валидная заметка сохраняется" do
    note = Note.new(title: "тест", body: "содержимое")
    assert note.save
  end
end
```

**2) Запуск:**

```bash
bin/rails test                    # все тесты
bin/rails test test/models       # только модели
bin/rails test -n "валидная"      # по названию теста (подстрока)
```

**3) Простейший тест контроллера — `test/controllers/notes_controller_test.rb`:**

```ruby
require "test_helper"

class NotesControllerTest < ActionDispatch::IntegrationTest
  test "GET /notes отвечает 200" do
    get notes_url
    assert_response :success
  end

  test "создание заметки с валидными данными" do
    assert_difference "Note.count", 1 do
      post notes_url, params: { note: { title: "тест", body: "текст" } }
    end
    assert_redirected_to note_path(Note.last)
  end
end
```

**Правило курса: валидации из урока 12 и маршруты из урока 13 — проверяйте тестами, а не только глазами в браузере. Тестовая база создаётся из миграций автоматически (`test:prepare`).**

Что расширить: добавьте тест «POST с пустым заголовком не увеличивает Note.count» (`assert_no_difference`) — закрепите принцип красный→зелёный.

## Урок 20. Итог: приложение «Заметки» — сборка курса

**К концу 19 уроков у вас на руках маленькое, но законченное приложение. Вот его состав — пройдитесь по списку и убедитесь, что каждый элемент уже сделан в предыдущих уроках:**

| Возможность | Урок |
|---|---|
| Каркас приложения, сервер, структура | 1 |
| Маршруты и контроллеры, MVC | 2, 13 |
| Шаблоны ERB, layout, partials, стили | 3, 4 |
| Ввод через URL и формы, params | 5, 9 |
| Модель Note, миграции, схема БД | 6 |
| CRUD: консоль, список, создание, просмотр, правка, удаление | 7–11 |
| Валидации и показ ошибок | 12 |
| Связи: комментарии к заметкам | 14 |
| Поиск, скоупы, сортировка | 15 |
| Сессии и flash-сообщения | 16 |
| Вход по email/паролю (генератор аутентификации) | 17 |
| JSON-API для внешних клиентов | 18 |
| Тесты модели и контроллера | 19 |

**Итоговая структура проекта, которую вы получили руками:**

```text
blog/
├── app/controllers/
│   ├── application_controller.rb
│   ├── notes_controller.rb           # CRUD заметок + поиск
│   ├── comments_controller.rb        # добавление/удаление комментариев
│   ├── registrations_controller.rb   # регистрация (урок 17)
│   ├── sessions_controller.rb        # вход/выход (сгенерирован)
│   └── api/notes_controller.rb       # JSON-API
├── app/models/
│   ├── note.rb                       # has_many :comments, валидации, скоупы
│   ├── comment.rb                    # belongs_to :note
│   ├── user.rb, session.rb           # аутентификация (сгенерированы)
│   └── current.rb
├── app/views/notes/                  # index, new, edit, show + partial _form
├── config/routes.rb                  # root, resources :notes (с вложенными comments), api, session, registration
└── db/migrate/                       # notes, comments, users, sessions
```

**Итоговый чек-лист умений:**

1. Создать приложение Rails с нуля и запустить сервер.
2. Связать URL, действие контроллера и шаблон — understand MVC без «магии».
3. Создать таблицу миграцией и менять схему безопасно (с откатом).
4. Писать CRUD-контроллер со strong params и валидациями.
5. Строить формы через form_with и показывать ошибки.
6. Связывать таблицы has_many/belongs_to и делать вложенные ресурсы.
7. Писать запросы и скоупы в моделях, а не в контроллерах.
8. Работать с сессией и flash; включать аутентификацию генератором Rails 8.
9. Отдавать JSON и защищать страницы `require_authentication`.
10. Писать и запускать тесты через `bin/rails test`.

## 21. Чек-лист и типичные ошибки

**Перед запуском проверяйте по списку — 90 % «не работает» у новичка в Rails выглядит так:**

1. **`ActiveRecord::PendingMigrationError`** — миграции не применены: `bin/rails db:migrate` (частая ситуация после `git pull`).
2. **Ошибка генератора/роутера после правки маршрутов** — сервер не всегда видит новые маршруты; перезапустите `bin/rails s`.
3. **`NoMethodError: undefined method 'title'`** в шаблоне — опечатка в названии колонки или в переменной (`note.title` vs `@note.title`); проверьте модель и `db/schema.rb`.
4. **Запись не сохраняется, а ошибок не видно** — это ветка `else` из `create`/`update`; вы забыли показать `@note.errors` в форме (урок 12) или рендерите шаблон без установки `@note`.
5. **`Couldn't find Note with 'id'`** — запись не существует (или в URL передаётся не id); проверьте `params[:id]` в `log/development.log`.
6. **«Форма не сохраняет»** — поля не попали в `note_params` (забыли `permit`), либо после redirect вы смотрите не туда: признак POST 303 → GET в логе.
7. **Ошибка `csrf`/`422 Unprocessable Entity`** при отправке формы — вы строили форму без `form_with` и без токена; используйте хелпер, а не «голый» HTML.
8. **SQLite: `SQLite3::BusyException`** — одновременный доступ из нескольких процессов; закройте второй сервер/консоль.
9. **Правка в модели/миграции «не применилась»** — после изменения миграции нужен `db:migrate`, а не перезапуск сервера; изменённые (уже применённые) миграции редактировать нельзя — только новая миграция.
10. **Всё падает после добавления гема** — после правки Gemfile всегда `bundle install` и перезапуск сервера.

**Словарь команд, на которые вы будете опираться постоянно:**

```bash
bin/rails server              # сервер разработки (http://localhost:3000)
bin/rails console             # REPL с приложением (модели, записи)
bin/rails routes              # таблица маршрутов с хелперами
bin/rails db:migrate          # применить миграции
bin/rails db:rollback         # откатить последнюю миграцию
bin/rails dbconsole           # SQL-клиент к базе
bin/rails generate ...        # каркас модели/контроллера/миграции
bin/rails test                # запустить тесты
bundle install                # установить гемы из Gemfile
```

**Рекомендуемый порядок обучения:** уроки 1–5 (каркас и «пластиковые» страницы) → 6–11 (данные и CRUD — ядро Rails) → 12–13 (надёжность и идиома ресурсов) → 14–15 (связи и запросы) → 16–19 (состояние, вход, API, тесты) → 20 (сборка и ревизия). Пропуск уроков 12 и 19 — самый частый путь к «мусорным данным» и хрупкому коду; не пропускайте их.

**Что дальше, после этого курса:**

- **Hotwire (Turbo + Stimulus)** — стандартный фронтенд Rails 8: страницы без перезагрузки, интерактив без JS-фреймворков;
- **Solid Queue / Solid Cache / Solid Cable** — фоновые задачи, кэш и WebSocket без Redis (всё на SQLite/БД, поставляется по умолчанию);
- **Kamal** — развёртывание на собственный сервер из коробки;
- **PostgreSQL** — когда SQLite перестанет хватать; миграция сводится к смене адаптера в `database.yml` и `gem "pg"`;
- официальный учебник «Getting Started with Rails» — https://guides.rubyonrails.org/getting_started.html — и полный список гайдов: https://guides.rubyonrails.org/;
- справочник API по классам Rails — https://api.rubyonrails.org/.

---

**Как пользоваться конспектом:** каждый урок — самостоятельный шаг. Правило обучения: не просто читайте, а выполняйте команды и расширяйте примеры по строке «Чем расширить»: Rails учится «руками», а не глазами. Если что-то не заработало — первым делом открывайте `log/development.log`: Rails всегда честно пишет, что случилось!

---
