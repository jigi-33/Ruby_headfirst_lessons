# Ruby 3.4 — работа с БД SQLite3: конспект-шпаргалка

Продолжение базового курса.

Охват: классические инструменты сообщества Ruby для работы с БД, провайдер — **SQLite3**

## Содержание
1. [Три уровня инструментов и соответствия Python/Flask](#1-три-уровня-инструментов-и-соответствия-pythonflask)
2. [Установка](#2-установка)
3. [Уровень 1: гем `sqlite3` — чистый SQL](#3-уровень-1-гем-sqlite3--чистый-sql)
   - 3.1. Подключение к базе данных
   - 3.2. Создание схемы: таблицы и связи
   - 3.3. Запись тестовых данных
   - 3.4. Чтение записи по primary key
   - 3.5. Выборка с фильтрацией по колонке
   - 3.6. Изменение значения по primary key
   - 3.7. Безопасное закрытие соединения
   - 3.8. Очистка таблицы
   - 3.9. Транзакции и подготовленные выражения
4. [Уровень 2: Sequel — ORM и миграции](#4-уровень-2-sequel--orm-и-миграции)
   - 4.1. Подключение
   - 4.2. Схема как код: create_table
   - 4.3. Модели — аналог Flask-Model
   - 4.4. Миграции — аналог Alembic
   - 4.5. Запись данных
   - 4.6. Чтение по primary key
   - 4.7. Фильтрация по полю
   - 4.8. Изменение значения
   - 4.9. Закрытие соединения
   - 4.10. Очистка таблицы
5. [Уровень 3: ActiveRecord — без Rails](#5-уровень-3-activerecord--без-rails)
   - 5.1. Подключение и схема
   - 5.2. Модели и связи
   - 5.3. Все 8 операций
6. [Сводная таблица: 8 операций × 3 инструмента](#6-сводная-таблица-8-операций--3-инструмента)
7. [Практические советы](#7-практические-советы)

---

## 1. Три уровня инструментов и соответствия Python/Flask

**В Ruby нет единого «встроенного» слоя БД — выбор зависит от задачи: голый SQL, лёгкий ORM или полноценный ActiveRecord (доступен и без Rails).**

| Уровень | Инструмент | Аналог в Python/Flask |
|---|---|---|
| Драйвер (голый SQL) | гем `sqlite3` | модуль `sqlite3` из stdlib Python |
| ORM + миграции | `Sequel` | `SQLAlchemy` + `Alembic` |
| ORM + миграции (экосистема Rails) | `ActiveRecord` | Django ORM (стиль), самый популярный в Ruby |

**Аналогия с Flask-моделью и Alembic:**

| Понятие Flask/Alembic | Sequel | ActiveRecord |
|---|---|---|
| Класс-модель (`db.Model`) | `class User < Sequel::Model(:users)` | `class User < ActiveRecord::Base` |
| Колонки/типы | объявление схемы в `create_table` | миграции / `Schema.define` |
| Миграции Alembic (`upgrade/downgrade`) | `Sequel::Migrator` + `Sequel.migration` | `ActiveRecord::Migration` |
| Сессия (`db.session`) | объект `DB` (Database) | `ActiveRecord::Base.connection` |

## 2. Установка

**Гемы ставятся через `gem install`; для проекта принято использовать `bundler` с `Gemfile`.**

```bash
gem install sqlite3        # драйвер SQLite (линейка 2.x, актуальна для Ruby 3.4)
gem install sequel         # ORM + миграции вне Rails
gem install activerecord   # ORM без Rails (сам по себе это гем, не только Rails)
```

```ruby
# Gemfile проекта
source "https://rubygems.org"

gem "sqlite3", "~> 2.1"
gem "sequel"
# gem "activerecord"  # по необходимости
```

```bash
bundle install   # установить из Gemfile
```

## 3. Уровень 1: гем `sqlite3` — чистый SQL

**Драйвер `sqlite3` открывает файл базы и выполняет SQL напрямую. Здесь и дальше считаем, что база — файл `app.db`.**

### 3.1. Подключение к базе данных

**`SQLite3::Database.new(path)` открывает существующую базу или создаёт файл, если его нет. Флаг `results_as_hash` включает возврат строк как хэшей (по имени колонки) вместо массивов.**

```ruby
require "sqlite3"

db = SQLite3::Database.new("app.db")
db.results_as_hash = true   # строки SELECT — хэши {"id" => 1, "name" => "..."}
db.timeout = 5              # ждать освобождения блокировки до 5 секунд
```

**Полезные режимы открытия (через URI): только чтение, только чтение-запись без создания файла.**

```ruby
db = SQLite3::Database.new("file:app.db?mode=ro", uri: true)   # read-only
db = SQLite3::Database.new("file:app.db?mode=rw", uri: true)   # без автосоздания
db = SQLite3::Database.new(":memory:")                         # база в памяти (для тестов)
```

### 3.2. Создание схемы: таблицы и связи

**Структуру задают обычные DDL-команды. Метод `execute` выполняет один запрос, `execute_batch` — несколько сразу. `PRAGMA foreign_keys = ON` включает проверку внешних ключей (в SQLite она по умолчанию выключена).**

```ruby
db.execute_batch <<~SQL
  PRAGMA foreign_keys = ON;

  CREATE TABLE IF NOT EXISTS users (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    name       TEXT    NOT NULL,
    email      TEXT    UNIQUE,
    created_at TEXT    DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS posts (
    id      INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title   TEXT    NOT NULL
  );
SQL
```

**Проверка, что таблица уже создана (без `IF NOT EXISTS`), и миграция «в ручном режиме» — как это делают миграторы.**

```ruby
exists = db.execute(
  "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
  "users"
).any?

db.execute("ALTER TABLE users ADD COLUMN age INTEGER") unless
  db.execute("PRAGMA table_info(users)").any? { |col| col["name"] == "age" }
```

### 3.3. Запись тестовых данных

**Всегда используйте плейсхолдеры `?` (или именованные `:name`) — они защищают от SQL-инъекций. `last_insert_row_id` возвращает id последней вставленной строки.**

```ruby
db.execute(
  "INSERT INTO users (name, email) VALUES (?, ?)",
  ["Алиса", "alisa@example.com"]
)
db.execute(
  "INSERT INTO users (name, email) VALUES (:name, :email)",
  name: "Борис", email: "boris@example.com"
)

new_id = db.last_insert_row_id   # id только что вставленной строки
```

**Сценарий наполнения тестового набора:**

```ruby
test_users = [
  ["Алиса", "alisa@example.com"],
  ["Борис", "boris@example.com"],
  ["Вера",  "vera@example.com"]
]

test_users.each do |name, email|
  db.execute("INSERT INTO users (name, email) VALUES (?, ?)", [name, email])
end
```

### 3.4. Чтение записи по primary key

**Строка по ключу: `execute` с условием `WHERE id = ?`; строка берётся `.first`. Удобные сокращения: `get_first_row` (одна строка) и `get_first_value` (одно значение).**

```ruby
row = db.execute("SELECT * FROM users WHERE id = ?", [1]).first
#=> {"id" => 1, "name" => "Алиса", "email" => "alisa@example.com", ...}

row = db.get_first_row("SELECT * FROM users WHERE id = ?", 1)
email = db.get_first_value("SELECT email FROM users WHERE id = ?", 1)
```

**Вложенное чтение связанных записей (связь users ← posts):**

```ruby
user  = db.get_first_row("SELECT * FROM users WHERE id = ?", 1)
posts = db.execute("SELECT * FROM posts WHERE user_id = ?", user["id"])
```

### 3.5. Выборка с фильтрацией по колонке

**Фильтр — обычный `WHERE` с плейсхолдером. Точное равенство, сравнения и шаблон `LIKE` — всё тем же способом.**

```ruby
exact = db.execute("SELECT * FROM users WHERE name = ?", ["Алиса"])

older = db.execute("SELECT * FROM users WHERE age > ?", [18])

by_part = db.execute(
  "SELECT * FROM users WHERE email LIKE ?",
  ["%example.com"]
)
```

**Сортировка и ограничение выборки — стандартный SQL:**

```ruby
db.execute("SELECT * FROM users ORDER BY name LIMIT 10 OFFSET 20")
```

### 3.6. Изменение значения по primary key

**`UPDATE` по ключу; метод `changes` возвращает число затронутых строк — по нему удобно проверять, что запись действительно нашлась.**

```ruby
db.execute(
  "UPDATE users SET email = ? WHERE id = ?",
  ["new@example.com", 1]
)

updated = db.changes   # 1 — если строка найдена и изменена
```

### 3.7. Безопасное закрытие соединения

**База закрывается через `close`; надёжный способ — блочная форма `SQLite3::Database.open` (закроется сама даже при исключении) или `ensure`.**

```ruby
# блочная форма — гарантированное закрытие
SQLite3::Database.open("app.db") do |db|
  db.results_as_hash = true
  db.execute("SELECT * FROM users WHERE id = ?", 1)
end   # db закрыт

# ручное закрытие с ensure
db = SQLite3::Database.new("app.db")
begin
  # ... работа с базой ...
ensure
  db.close unless db.closed?
end
```

### 3.8. Очистка таблицы

**`DELETE FROM таблица` удаляет все строки, сохраняя структуру и счётчик автоинкремента. Сброс счётчика AUTOINCREMENT — через системную таблицу `sqlite_sequence`.**

```ruby
db.execute("DELETE FROM posts")
db.execute("DELETE FROM users")
db.execute("DELETE FROM sqlite_sequence WHERE name = 'users'")  # сброс AUTOINCREMENT
```

**Полное обнуление базы (структура + данные) — пересоздать файл или выполнить `DROP TABLE`.**

```ruby
db.execute("DROP TABLE IF EXISTS posts")
db.execute("DROP TABLE IF EXISTS users")
```

### 3.9. Транзакции и подготовленные выражения

**Блочная транзакция: внутри блока все изменения фиксируются (`commit`) при успехе и откатываются (`rollback`) при исключении. `prepare` — подготовленное выражение для многократного выполнения.**

```ruby
db.transaction do
  db.execute("INSERT INTO users (name, email) VALUES (?, ?)", ["Алиса", "a@x.com"])
  db.execute("INSERT INTO posts (user_id, title) VALUES (?, ?)", [db.last_insert_row_id, "Первый пост"])
  # при исключении здесь обе вставки откатятся
end

stmt = db.prepare("SELECT * FROM users WHERE name = ?")
stmt.execute("Алиса").to_a   # повторное выполнение — без повторного разбора SQL
```

## 4. Уровень 2: Sequel — ORM и миграции

**Sequel — самый популярный «standalone»-ORM Ruby (без привязки к Rails). Именно он ближе всего к связке SQLAlchemy + Alembic: модель — класс-наследник `Sequel::Model`, схема и её версии — миграции через `Sequel::Migrator`.**

### 4.1. Подключение

**`Sequel.connect` (или короткое `Sequel.sqlite`) возвращает объект базы `DB`. Строка подключения задаёт провайдер и путь: `sqlite://app.db`.**

```ruby
require "sequel"

DB = Sequel.sqlite("app.db")            # файл
DB = Sequel.connect("sqlite://app.db") # то же самое, общий синтаксис для всех СУБД
DB = Sequel.sqlite                       # база в памяти (для тестов)

DB.test_connection

# отладочный лог SQL:
require "logger"
DB.loggers << Logger.new($stdout)
```

### 4.2. Схема как код: create_table

**Схема описывается DSL-ом Ruby: типы колонок (`String`, `Integer`, `DateTime`), ограничения (`null:`, `unique:`, `default:`), связи (`foreign_key`). Суффикс `?` (`create_table?`) добавляет `IF NOT EXISTS`.**

```ruby
DB.create_table? :users do
  primary_key :id
  String :name, null: false
  String :email, unique: true
  DateTime :created_at, default: Sequel::CURRENT_TIMESTAMP
end

DB.create_table? :posts do
  primary_key :id
  foreign_key :user_id, :users   # связь многие-к-одному → users.id
  String :title, null: false
  DateTime :created_at, default: Sequel::CURRENT_TIMESTAMP
end

DB.tables                   # [:users, :posts]
DB.schema(:users)           # структура таблицы
DB[:users].columns          # имена колонок
```

**Изменение существующей схемы (аналог alter в Alembic):**

```ruby
DB.alter_table :users do
  add_column :age, Integer
  add_index :email
  drop_column :created_at
end
```

### 4.3. Модели (аналог Flask Model)

**Модель — класс-наследник `Sequel::Model`, привязанный к таблице. Именование: класс `User` ↔ таблица `users` (по умолчанию). Ассоциации: `one_to_many` и `many_to_one` дают навигацию между связанными записями.**

```ruby
class User < Sequel::Model(:users)
  one_to_many :posts          # user.posts

  def validate                # валидация — аналог validates в Flask
    super
    errors.add(:name, "не может быть пустым") if name.to_s.empty?
  end
end

class Post < Sequel::Model(:posts)
  many_to_one :user           # post.user
end

user = User.create(name: "Алиса", email: "alisa@example.com")
user.add_post(title: "Первый пост")   # вставка связанной записи
user.posts                            # [#<Post @values={:id=>1, ...}>]
Post.first.user.name                  # "Алиса"
```

**Таблица может не совпадать с классом — тогда привязка явно: `Sequel::Model(:users)`. Также можно объявить модель без создания схемы — она подключится к уже существующей таблице.**

```ruby
class LegacyUser < Sequel::Model(:old_users)
  set_primary_key :user_id    # нестандартный primary key
end
```

### 4.4. Миграции — аналог Alembic

**Миграция — файл вида `001_create_users.rb` с методом `change` (или парой `up`/`down`). Применяются командой `sequel -m` или через код `Sequel::Migrator.run`; Sequel хранит таблицу `schema_info` с текущей версией — как Alembic с `alembic_version`.**

```ruby
# db/migrations/001_create_users.rb
Sequel.migration do
  change do
    create_table :users do
      primary_key :id
      String :name, null: false
      String :email, unique: true
    end
  end
end

# db/migrations/002_create_posts.rb
Sequel.migration do
  change do
    create_table :posts do
      primary_key :id
      foreign_key :user_id, :users
      String :title, null: false
    end
  end
end
```

**Применение миграций:**

```bash
sequel -m db/migrations sqlite://app.db        # все неотмеченные вверх
sequel -m db/migrations -M 1 sqlite://app.db   # до версии 1 включительно
sequel -M 0 -m db/migrations sqlite://app.db   # откат всех миграций
```

**То же самое из кода:**

```ruby
Sequel::Migrator.run(DB, "db/migrations")               # вверх до последней
Sequel::Migrator.run(DB, "db/migrations", target: 1)    # до конкретной версии
Sequel::Migrator.run(DB, "db/migrations", target: 0)    # откатить всё
```

**Миграция с явными `up`/`down` (когда `change` не может автоматически откатиться):**

```ruby
Sequel.migration do
  up do
    add_column :users, :age, Integer
  end

  down do
    drop_column :users, :age
  end
end
```

### 4.5. Запись данных

**Три способа: `Model.create` (создаёт и сохраняет), `new` + `save` (можно валидировать перед записью), и низкоуровневый dataset `DB[:users].insert`.**

```ruby
# через модель
User.create(name: "Алиса", email: "alisa@example.com")
u = User.new(name: "Борис", email: "boris@example.com")
u.save                      # INSERT

# через dataset — уровень SQL
DB[:users].insert(name: "Вера", email: "vera@example.com")
DB[:users].insert(["Гена", "gena@example.com"], [:name, :email])

DB[:users].multi_insert([   # пачкой — одна транзакция
  { name: "Алиса", email: "a@example.com" },
  { name: "Борис", email: "b@example.com" }
])

User.count   # 4
```

### 4.6. Чтение по primary key

**`User[id]` возвращает nil при отсутствии, `User.with_pk` бросает ошибку, `User.find(id:)` — тоже nil. Dataset-форма: `DB[:users].where(id: 1).first`.**

```ruby
u = User[1]               # модель или nil
u = User.with_pk(1)       # или Sequel::RecordNotFound
u = User.find(id: 1)      # модель или nil
row = DB[:users].where(id: 1).first   # хэш {id: 1, name: "..."}

u.posts   # связанные записи по one_to_many
```

### 4.7. Фильтрация по полю

**Dataset-фильтры: `where(колонка: значение)` — равенство, `Sequel.like` — шаблон, блочная форма — любые выражения SQL.**

```ruby
User.where(name: "Алиса").all
User.where(Sequel.like(:name, "%лис%")).all     # LIKE %лис%
User.where(Sequel.ilike(:name, "%ЛИС%")).all    # без учёта регистра
User.where { age > 18 }.all                     # блочный синтаксис
User.where { created_at > Date.today - 7 }.all

DB[:users].where(email: "%example.com")
  .where { id > 1 }
  .order(:name)
  .limit(10)
  .all

User.where(name: ["Алиса", "Борис"]).all   # IN (...)
```

### 4.8. Изменение значения

**Два способа: обновить загруженный объект (`update` с валидацией и коллбэками) или обновить набор напрямую через dataset (массовое UPDATE без загрузки строк).**

```ruby
u = User[1]
u.email = "new@example.com"
u.save                  # UPDATE ... WHERE id = 1

# или короче:
User[1].update(email: "new@example.com")

# массовое обновление без загрузки записей:
User.where(id: 1).update(email: "new@example.com")
DB[:users].where(id: 1).update(email: "new@example.com")
```

### 4.9. Закрытие соединения

**`DB.disconnect` закрывает пул соединений. После вилок (fork) соединение в дочернем процессе нужно пересоздавать. В standalone-скриптах Ruby сам разрывает соединение по выходу; явное закрытие — для долгоживущих процессов и тестов.**

```ruby
DB.disconnect

# в тестах — не сохранять состояние между примерами:
DB.transaction(rollback: :always) { User.create(name: "тест") }  # откатится всегда
```

### 4.10. Очистка таблицы

**`delete` на dataset-уровне — обычный `DELETE FROM`; `truncate` — быстрая очистка с обнулением счётчика. Модель позволяет то же через `User.dataset`.**

```ruby
DB[:users].delete          # DELETE FROM users (счётчик id сохраняется)
DB[:users].truncate        # быстрое обнуление, счётчик сброшен
User.dataset.delete        # то же через модель
User.where { id > 0 }.delete
Post.delete                # для модели delete доступен на уровне класса
```

## 5. Новый уровень крутизны: ActiveRecord без Rails

**ActiveRecord — ORM из Rails, но сам по себе это обычный гем: его можно подключить в любой проект. Это самый распространённый способ работы с БД в Ruby-экосистеме.**

### 5.1. Подключение и схема

**Соединение — `establish_connection`. Для standalone-проекта схему проще всего задать через `ActiveRecord::Schema.define` (аналог одноразового «create_all»); для версионирования — миграции в стиле Rails.**

```ruby
require "active_record"

ActiveRecord::Base.establish_connection(
  adapter:  "sqlite3",
  database: "app.db"
)

# Схема как код (аналог create_all)
ActiveRecord::Schema.define do
  create_table :users, if_not_exists: true do |t|
    t.string :name,  null: false
    t.string :email
    t.timestamps              # created_at и updated_at
  end

  create_table :posts, if_not_exists: true do |t|
    t.references :user, null: false, foreign_key: true   # user_id + FK
    t.string :title, null: false
    t.timestamps
  end

  add_index :users, :email, unique: true
end
```

**Миграции (аналог Alembic): файлы в `db/migrate` с классами-наследниками. Запуск — командой `rake db:migrate` (нужен Rakefile) или вызовом `migrate` из кода.**

```ruby
# db/migrate/001_create_users.rb
class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email
      t.timestamps
    end
  end
end

# применение из кода (без rake):
CreateUsers.migrate(:up)
```

### 5.2. Модели и связи

**Модель — класс-наследник `ActiveRecord::Base`; имя класса по умолчанию отображается на таблицу (`User` → `users`). Связи: `has_many`, `belongs_to`, `has_one`, `has_and_belongs_to_many`.**

```ruby
class User < ActiveRecord::Base
  has_many :posts, dependent: :destroy   # при удалении user удалятся его posts
  validates :name, presence: true        # валидации как в Flask-расширениях
end

class Post < ActiveRecord::Base
  belongs_to :user
end

u = User.create!(name: "Алиса", email: "alisa@example.com")
u.posts.create!(title: "Первый пост")
u.posts.first.user.name   # "Алиса"
```

### 5.3. Все 8 операций в ActiveRecord

```ruby
# 3) Запись тестового набора данных
User.create!(name: "Алиса", email: "alisa@example.com")
User.create!([
  { name: "Борис", email: "boris@example.com" },
  { name: "Вера",  email: "vera@example.com"  }
])

# 4) Чтение записи по primary key
u = User.find(1)              # или ActiveRecord::RecordNotFound
u = User.find_by(id: 1)       # nil, если нет
u.posts                       # связанные записи

# 5) Фильтрация по колонке
User.where(name: "Алиса").to_a
User.where("email LIKE ?", "%example.com")
User.where("age > ?", 18).order(:name).limit(10)

# 6) Изменение значения по primary key
u = User.find(1)
u.update!(email: "new@example.com")   # UPDATE с валидациями
User.find(1).update_column(:email, "new@example.com")  # без валидаций/коллбэков

# 7) Безопасное закрытие соединения
ActiveRecord::Base.connection_pool.disconnect!      # закрыть соединения пула
ActiveRecord::Base.clear_active_connections!        # вернуть соединения в пул

# 8) Очистка таблицы
User.delete_all                          # DELETE FROM users без загрузки записей
User.where("age > 18").delete_all        # по условию
ActiveRecord::Base.connection.execute("DELETE FROM sqlite_sequence WHERE name = 'users'")
```

**Транзакции в ActiveRecord — методом `transaction` (в ActiveRecord по умолчанию включена обёртка-транзакция на каждый save/create).**

```ruby
ActiveRecord::Base.transaction do
  User.create!(name: "Алиса")
  Post.create!(user: User.last, title: "Пост")
  # исключение откатит обе записи
end
```

## 6. Сводная таблица: 8 операций × 3 инструмента

| Операция | `sqlite3` (SQL) | Sequel | ActiveRecord |
|---|---|---|---|
| Подключение | `SQLite3::Database.new("app.db")` | `Sequel.sqlite("app.db")` | `establish_connection(adapter: "sqlite3", database: "app.db")` |
| Схема | `CREATE TABLE ...` через `execute_batch` | `DB.create_table` / миграции | `Schema.define` / миграции |
| Запись | `db.execute("INSERT ...", [...])` | `User.create(...)` / `DB[:users].insert(...)` | `User.create!(...)` |
| Чтение по ключу | `db.get_first_row("... WHERE id = ?", 1)` | `User[1]` / `DB[:users].where(id: 1).first` | `User.find(1)` |
| Фильтрация по полю | `SELECT ... WHERE col = ?` | `User.where(col: value)` | `User.where(col: value)` |
| Изменение по ключу | `UPDATE ... WHERE id = ?` | `User[1].update(col: v)` | `User.find(1).update!(col: v)` |
| Закрытие | `db.close` | `DB.disconnect` | `connection_pool.disconnect!` |
| Очистка | `DELETE FROM users` | `DB[:users].truncate` | `User.delete_all` |
| Миграции | вручную | `Sequel::Migrator` | `ActiveRecord::Migration` |

## 7. Практические советы

**Плейсхолдеры вместо конкатенации — применяйте всегда. Это защита от SQL-инъекций и лишних разборов SQL**

```ruby
# ПЛОХО: "SELECT * FROM users WHERE name = '#{name}'"
# ХОРОШО:
db.execute("SELECT * FROM users WHERE name = ?", [name])
```

**Индексы назначайте на колонки, по которым фильтруете и соединяете**

```ruby
# Sequel
DB.create_table? :posts do
  index :user_id
  index [:user_id, :created_at]
end

# ActiveRecord
add_index :posts, [:user_id, :created_at]

# голый SQL
db.execute("CREATE INDEX IF NOT EXISTS idx_posts_user ON posts(user_id)")
```

**Большие вставки не по 1 транзакции: без неё каждый INSERT — отдельная фиксация на диске, что больно**

```ruby
# sqlite3
db.transaction do
  10_000.times { |i| db.execute("INSERT INTO users (name) VALUES (?)", "user_#{i}") }
end

# Sequel
DB.transaction { DB[:users].multi_insert(big_array) }
```

**SQLite-специфика:**

- Включайте `PRAGMA foreign_keys = ON` на каждом соединении — иначе внешние ключи не проверяются.
- `db.timeout = 5` спасает от ошибок «database is locked» при параллельном доступе.
- Для многопроцессного доступа (например, несколько воркеров) используйте WAL-режим: `PRAGMA journal_mode = WAL`.
- SQLite хранит даты как строки/числа — DateTime-типы ORM сериализуют автоматически, но в голом SQL это ваша забота.

**Отладка SQL:**

```ruby
# Sequel — лог запросов
require "logger"
DB.loggers << Logger.new($stdout)

# ActiveRecord — смотреть сгенерированный SQL
User.where(name: "Алиса").to_sql
```

---

**Рекомендации:** начните с уровня 1, чтобы понимать, что делают ORM под капотом; для обычного приложения берите Sequel (лёгкий, полностью управляемый) или ActiveRecord (если планируете переезд в Rails)
