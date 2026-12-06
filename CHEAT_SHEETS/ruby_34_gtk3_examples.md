# Ruby 3.4 + GTK3: 23 учебных примера оконных приложений

Продолжение курса. Инструменты: **Ruby 3.4** и гем **`gtk3`** из набора ruby-gnome (самый зрелый и живой GUI-биндинг для чистого Ruby).

Формат: краткое описание → полный запускаемый пример → комментарии «что добавить, чтоб расширить»

## Содержание
- [0. Подготовка](#0-подготовка) — установка, жизненный цикл приложения, паттерн «сигнал-слот»
- Уроки 1–6: окно, метки, кнопки, контейнеры (Box, Grid), ввод (Entry)
- Уроки 7–12: переключатели, списки, числа, текст, диалоги
- Уроки 13–18: файлы, мини-редактор, вкладки, таблицы, меню, Stack
- Уроки 19–22: рисование (Cairo), таймер, свои сигналы, свои виджеты
- Урок 23: итоговое приложение «Заметки» на GTK3 + SQLite3
- [24. Чек-лист и типичные ошибки](#24-чек-лист-и-типичные-ошибки)

---

## 0. Подготовка

### 0.1. Установка

**Нужны: Ruby 3.4, заголовки GTK3 и сам гем `gtk3`**

```bash
# ALT Linux (ваша система):
sudo apt-get install ruby ruby-devel libgtk+3-devel
gem install gtk3

# Debian/Ubuntu:
sudo apt-get install ruby ruby-dev libgtk-3-dev
gem install gtk3

# Проверка в irb:
# require "gtk3" → true; Gtk::major_version → 3
```

**Запуск примеров — `ruby имя_файла.rb`.** Для GUI нужен графический дисплей: на локальном рабочем столе всё «просто работает»; по SSH добавьте `export DISPLAY=:0` или запустите пример на машине с экраном.

### 0.2. Жизненный цикл приложения GTK3

**Любая программа GTK3 устроена одинаково: создать виджеты → показать их → передать управление событийному циклу `Gtk.main` → выйти через `Gtk.main_quit`.**

```ruby
require "gtk3"

win = Gtk::Window.new            # 1. главное окно
win.set_title("Шаблон")          # 2. настройка
win.set_default_size(320, 200)

win.signal_connect("destroy") do # 3. реакция на закрытие
  Gtk.main_quit                  #    завершить событийный цикл
end

win.show_all                     # 4. показать всё дерево виджетов
Gtk.main                         # 5. цикл событий: программа «живёт» здесь
```

**Этот блок (окно + destroy + show_all + Gtk.main) повторяется в каждом примере ниже — там он опущен, чтобы не повторять код; скопируйте шаблон и вставьте тело урока перед `show_all`.**

### 0.3. Паттерн «сигнал-слот» в GTK3/Ruby

**В GTK3 события называются сигналами (GLib-сигналы), а обработчики — «слотами» (в терминах Qt). Механизм: любой объект-виджет умеет «излучать» (emit) сигналы; код подключает к сигналу обработчик через `signal_connect`, и при возникновении события вызывается этот обработчик. Это и есть реализация паттерна «сигнал-слот» — издатель и подписчик не знают друг о друге.**

Три способа подключить обработчик:

```ruby
# 1) блок — самый частый способ
btn.signal_connect("clicked") do
  puts "нажали"
end

# 2) метод объекта — сигнал передаётся в метод первого аргументом (виджет)
def on_clicked(widget)
  puts "нажали #{widget.label}"
end
btn.signal_connect("clicked", &method(:on_clicked))
# блок-обёртка получит (widget), затем передаст дальше — &method требует,
# чтобы метод принимал как минимум виджет

# 3) данные, передаваемые обработчику (user_data)
btn.signal_connect("clicked", 42) do |widget, data|
  puts "нажали, данные = #{data}"   # 42
end
```

**Основные сигналы, которые встретятся в примерах:**

| Виджет | Сигнал | Когда возникает |
|---|---|---|
| Gtk::Window | `"destroy"` | окно закрывается (система просит выйти) |
| Gtk::Window | `"delete-event"` | пользователь нажал ✕; вернуть `true` — отменить закрытие |
| Gtk::Button | `"clicked"` | клик по кнопке |
| Gtk::Entry | `"activate"` | Enter в поле ввода |
| Gtk::CheckButton, Gtk::Switch | `"toggled"` / `"notify::active"` | переключение |
| Gtk::ComboBoxText | `"changed"` | выбор пункта |
| Gtk::Scale, Gtk::SpinButton | `"value-changed"` | изменение значения |
| Gtk::TextBuffer | `"changed"` | изменение текста |
| Gtk::DrawingArea | `"draw"` | перерисовка области |
| Gtk::TreeSelection | `"changed"` | выбор строки в таблице |

**Малоиспользуемая возможность: излучать сигналы самому — `widget.signal_emit("custom-signal", данные)` — разберём в уроке 21.**

---

## Урок 1. Минимальное окно

**Меньше не бывает: одно окно и завершение по закрытию. Все последующие уроки — расширения этого скелета.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 1: пустое окно")

win.signal_connect("destroy") { Gtk.main_quit }

win.show_all
Gtk.main
```

Что расширить: добавьте `win.set_default_size(400, 300)` — см. урок 2.

## Урок 2. Настройка окна и метка с разметкой

**Окно настраивается свойствами: заголовок, размер по умолчанию, поля (border_width), позиция на экране. Метка умеет рендерить разметку Pango — «мини-HTML» для текста.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 2: метка и разметка")
win.set_default_size(420, 180)
win.set_position(:center)      # окно по центру экрана
win.border_width = 16          # внутренние поля окна

label = Gtk::Label.new
label.set_markup(
  "<big><b>GTK3 + Ruby 3.4</b></big>\n" \
  "<span foreground='steelblue'>Текст с разметкой Pango</span> — " \
  "<i>курсив</i>, <b>жирный</b>, <tt>моноширинный</tt>"
)
label.set_justify(:center)     # выравнивание текста по центру

win.add(label)

win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: попробуйте `label.wrap = true` и изменение размеров окна — текст будет переноситься.

## Урок 3. Кнопка и счётчик кликов

**Базовая связка «виджет + сигнал»: обработчик клика меняет состояние (счётчик) и внешний вид кнопки через свойство `label`.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 3: счётчик кликов")
win.set_default_size(320, 120)
win.border_width = 16

count = 0
btn = Gtk::Button.new(label: "Кликов: 0")

btn.signal_connect("clicked") do
  count += 1
  btn.label = "Кликов: #{count}"      # свойство label — можно менять на лету
end

win.add(btn)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: вторая кнопка «Сброс», обнуляющая `count` и надпись.

## Урок 4. Раскладка: контейнер Gtk::Box

**`Gtk::Box` выкладывает детей в ряд (horizontal) или колонку (vertical). Методы `pack_start` и `pack_end` управляют порядком и растяжением: `expand` (занимать свободное место) и `fill` (растягиваться внутри своей доли).**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 4: Gtk::Box")
win.set_default_size(420, 240)
win.border_width = 12

box = Gtk::Box.new(:vertical, 8)       # вертикально, 8px между детьми

top    = Gtk::Label.new("Сверху")
middle = Gtk::Button.new(label: "Кнопка растягивается по ширине")
bottom = Gtk::Button.new(label: "Внизу")

box.pack_start(top,    expand: false, fill: false, padding: 0)
box.pack_start(middle, expand: true,  fill: true,  padding: 0)  # займёт всё свободное место
box.pack_end(bottom,   expand: false, fill: false, padding: 0)  # прижать к низу

win.add(box)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

**Вложенность — главный приём: комбинацией горизонтальных и вертикальных Box собирается любая разметка.**

```ruby
# строка из трёх кнопок внутри вертикальной раскладки
row = Gtk::Box.new(:horizontal, 6)
["Файл", "Правка", "Справка"].each do |text|
  row.pack_start(Gtk::Button.new(label: text), expand: true, fill: true, padding: 0)
end
box.add(row)
```

Что расширить: замените `:vertical` на `:horizontal` и посмотрите, как меняется раскладка.

## Урок 5. Раскладка: сетка Gtk::Grid

**`Gtk::Grid` — табличная раскладка: `attach(виджет, колонка, строка, ширина_в_колонках, высота_в_строках)`. Идеальна для форм «подпись — поле».**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 5: Gtk::Grid — форма")
win.set_default_size(420, 220)
win.border_width = 12

grid = Gtk::Grid.new
grid.row_spacing    = 8
grid.column_spacing = 8

# (колонка, строка, ширина, высота)
grid.attach(Gtk::Label.new("Имя:"),    0, 0, 1, 1)
grid.attach(Gtk::Entry.new,            1, 0, 1, 1)

grid.attach(Gtk::Label.new("Email:"),  0, 1, 1, 1)
grid.attach(Gtk::Entry.new,            1, 1, 1, 1)

grid.attach(Gtk::Label.new("Комментарий:"), 0, 2, 1, 1)
grid.attach(Gtk::Entry.new,            1, 2, 2, 1)   # растянуть на 2 колонки

submit = Gtk::Button.new(label: "Отправить")
grid.attach(submit,                    1, 3, 2, 1)

submit.signal_connect("clicked") { puts "Форма отправлена" }

win.add(grid)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: объедините ячейки по вертикали (`attach(..., 0, 3, 1, 2)`).

## Урок 6. Однострочный ввод: Gtk::Entry

**`Entry` — поле ввода. Чтение — свойство `text`, сигнал `"activate"` срабатывает на Enter. Два приёма: placeholder и режим «пароля».**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 6: Gtk::Entry")
win.set_default_size(420, 160)
win.border_width = 12

box = Gtk::Box.new(:vertical, 8)

entry = Gtk::Entry.new
entry.placeholder_text = "Введите имя и нажмите Enter"
entry.max_length = 40

entry.signal_connect("activate") do |w|
  win.title = "Здравствуйте, #{w.text}!"   # реакция на Enter
end

secret = Gtk::Entry.new
secret.placeholder_text = "Пароль (символы скрыты)"
secret.visibility = false                  # показывать «звёздочками»

ok = Gtk::Button.new(label: "Прочитать")
ok.signal_connect("clicked") { puts "Введено: #{entry.text.inspect}" }

box.pack_start(entry,  expand: false, fill: true, padding: 0)
box.pack_start(secret, expand: false, fill: true, padding: 0)
box.pack_start(ok,     expand: false, fill: true, padding: 0)

win.add(box)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: очистка поля кнопкой — `entry.text = ""`.

## Урок 7. Переключатели: CheckButton, Switch, RadioButton

**Три вида «вкл/выкл»: чекбокс (`CheckButton`, сигнал `toggled`), красивый выключатель (`Switch`, свойство `active`), и радиокнопки — группа, в которой активна только одна (связываются через `group:`).**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 7: переключатели")
win.set_default_size(360, 260)
win.border_width = 12

box = Gtk::Box.new(:vertical, 10)

check = Gtk::CheckButton.new(label: "Согласен с условиями")
check.signal_connect("toggled") { |w| puts "чекбокс: #{w.active?}" }

switch = Gtk::Switch.new
switch.halign = :center            # выравнивание внутри контейнера
switch.signal_connect("notify::active") { |w| puts "switch: #{w.active?}" }

# Радиогруппа: первую кнопку создаём обычно, остальные — со ссылкой на неё
r1 = Gtk::RadioButton.new(label: "Красный")
r2 = Gtk::RadioButton.new(group: r1, label: "Зелёный")
r3 = Gtk::RadioButton.new(group: r1, label: "Синий")
r1.active = true

[r1, r2, r3].each do |r|
  r.signal_connect("toggled") { |w| puts "выбран: #{w.label}" if w.active? }
end

box.pack_start(check,  expand: false, fill: false, padding: 0)
box.pack_start(switch, expand: false, fill: false, padding: 0)
[r1, r2, r3].each { |r| box.pack_start(r, expand: false, fill: false, padding: 0) }

win.add(box)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: заблокируйте кнопку «Отправить», пока чекбокс не активен: `submit.sensitive = check.active?` внутри `toggled`.

## Урок 8. Выпадающий список: ComboBoxText

**`ComboBoxText` — список текстовых пунктов. Заполнение через `append_text`, выбранное — `active_text` или индекс `active`. Сигнал `changed` приходит при каждом выборе.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 8: ComboBoxText")
win.set_default_size(360, 140)
win.border_width = 12

box = Gtk::Box.new(:vertical, 8)

combo = Gtk::ComboBoxText.new
%w[Малый Средний Крупный].each do |item|
  combo.append_text(item)
end
combo.active = 0                   # предвыбрать первый пункт

combo.signal_connect("changed") do |w|
  puts "выбрано: #{w.active_text} (индекс #{w.active})"
end

box.pack_start(Gtk::Label.new("Размер упаковки:"), expand: false, fill: false, padding: 0)
box.pack_start(combo, expand: false, fill: true, padding: 0)

win.add(box)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: `combo.remove_all` очищает список; для пунктов с id используйте `combo.append("ид", "Текст")` и `combo.active_id`.

## Урок 9. Числа: Scale и SpinButton (общий Adjustment)

**`Gtk::Adjustment` — объект «значение + диапазон + шаг». Если подключить один и тот же Adjustment к слайдеру и счётчику, они синхронизируются автоматически — прекрасная демонстрация модели данных вне виджетов.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 9: слайдер и счётчик")
win.set_default_size(420, 180)
win.border_width = 12

adj = Gtk::Adjustment.new(50, 0, 100, 1, 5, 0)  # значение, мин, макс, шаг, шаг страницы

scale = Gtk::Scale.new(:horizontal, adj)        # слайдер на том же Adjustment
scale.set_digits(0)

spin = Gtk::SpinButton.new(adj, 1, 0)           # счётчик тоже

label = Gtk::Label.new("Значение: 50")

adj.signal_connect("value-changed") do
  label.text = "Значение: #{adj.value.to_i}"
end

box = Gtk::Box.new(:vertical, 10)
box.pack_start(scale, expand: false, fill: true, padding: 0)
box.pack_start(spin,  expand: false, fill: false, padding: 0)
box.pack_start(label, expand: false, fill: false, padding: 0)

win.add(box)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: поставьте `scale.set_digits(2)` и меняйте шаг дроби в `SpinButton.new(adj, 0.01, 2)`.

## Урок 10. Многострочный текст: TextView + ScrolledWindow

**`TextView` показывает `Gtk::TextBuffer` — модель текста. Прокрутку даёт `ScrolledWindow` с политикой `:automatic`/`:automatic`. Текст читается между итераторами начала и конца буфера.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 10: TextView")
win.set_default_size(480, 320)
win.border_width = 10

buffer = Gtk::TextBuffer.new
buffer.text = "Строка 1\nСтрока 2\nВведите свой текст…"

view = Gtk::TextView.new
view.buffer = buffer
view.wrap_mode = :word            # перенос длинных строк по словам

sw = Gtk::ScrolledWindow.new
sw.set_policy(:automatic, :automatic)
sw.add(view)

# Сигнал — на буфере, а не на виджете: меняется модель текста
buffer.signal_connect("changed") do
  win.title = "Урок 10: TextView (#{buffer.line_count} строк)"
end

win.add(sw)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

**Чтение текста целиком (по-настоящему «правильный» способ):**

```ruby
start_iter, end_iter = buffer.bounds
full_text = buffer.get_text(start_iter, end_iter, true)  # true — включая невидимые символы
```

Что расширить: кнопка «Очистить» — `buffer.text = ""`.

## Урок 11. Диалоги MessageDialog и подтверждение закрытия

**`MessageDialog` — быстрое окно-сообщение (информация, вопрос, предупреждение, ошибка). Главный урок здесь — сигнал `delete-event`: если обработчик вернёт `true`, закрытие отменяется. Так делают «вы уверены?» перед выходом.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 11: подтверждение выхода")
win.set_default_size(360, 140)
win.border_width = 12

win.add(Gtk::Label.new("Нажмите крестик, чтобы увидеть диалог"))

win.signal_connect("delete-event") do
  dlg = Gtk::MessageDialog.new(
    win, :destroy_with_parent,   # родитель, флаги
    :question, :ok_cancel,       # тип, набор кнопок
    "Закрыть окно?"
  )
  answer = dlg.run               # блокирующий вызов: ждём ответа
  dlg.destroy
  answer != Gtk::ResponseType::OK   # true = отменить закрытие; false = закрыть
end

win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Другие типы: `:info`, `:warning`, `:error`; другие наборы кнопок: `:ok`, `:yes_no`.

## Урок 12. Свой диалог Gtk::Dialog

**Обычный диалог — окно с областью `content_area` и кнопками, добавленными через `add_button(text, ответ)`. Метод `run` показывает диалог по-модальному и возвращает код нажатой кнопки.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 12: свой диалог")
win.set_default_size(360, 140)
win.border_width = 12

btn = Gtk::Button.new(label: "Открыть настройки")

btn.signal_connect("clicked") do
  dlg = Gtk::Dialog.new("Настройки", win, :modal)
  dlg.add_button("Отмена",    Gtk::ResponseType::CANCEL)
  dlg.add_button("Сохранить", Gtk::ResponseType::OK)

  content = Gtk::Box.new(:vertical, 8)
  content.border_width = 12
  entry = Gtk::Entry.new
  entry.placeholder_text = "Имя пользователя"
  content.pack_start(entry, expand: false, fill: true, padding: 0)
  dlg.content_area.add(content)
  dlg.show_all

  result = dlg.run
  puts "Сохранено: #{entry.text}" if result == Gtk::ResponseType::OK
  dlg.destroy
end

win.add(btn)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: добавьте в диалог чекбокс — как любой виджет в `content_area`.

## Урок 13. Файлы: FileChooserDialog

**Выбор файла — тоже диалог: действие `:open` (выбор для чтения) или `:save`. Кнопки добавляются тем же `add_button`. Выбранный путь — `dialog.filename`.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 13: выбор файла")
win.set_default_size(420, 140)
win.border_width = 12

box = Gtk::Box.new(:horizontal, 6)

open_btn = Gtk::Button.new(label: "Открыть")
open_btn.signal_connect("clicked") do
  dlg = Gtk::FileChooserDialog.new("Открыть файл", win, :open)
  dlg.add_button("Отмена",  Gtk::ResponseType::CANCEL)
  dlg.add_button("Открыть", Gtk::ResponseType::OK)

  if dlg.run == Gtk::ResponseType::OK
    path = dlg.filename
    win.title = "Выбран: #{File.basename(path)}"
    puts File.read(path).lines.first(5)   # показать первые 5 строк
  end
  dlg.destroy
end

save_btn = Gtk::Button.new(label: "Сохранить как")
save_btn.signal_connect("clicked") do
  dlg = Gtk::FileChooserDialog.new("Сохранить файл", win, :save)
  dlg.add_button("Отмена",   Gtk::ResponseType::CANCEL)
  dlg.add_button("Сохранить", Gtk::ResponseType::OK)

  if dlg.run == Gtk::ResponseType::OK
    File.write(dlg.filename, "содержимое\n")
  end
  dlg.destroy
end

box.pack_start(open_btn,  expand: true, fill: true, padding: 0)
box.pack_start(save_btn, expand: true, fill: true, padding: 0)

win.add(box)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: фильтр «только текст»:

```ruby
filter = Gtk::FileFilter.new
filter.name = "Текстовые файлы"
filter.add_pattern("*.txt")
dlg.add_filter(filter)
```

## Урок 14. Мини-редактор текста (сохранение + меню Файл)

**Первое «почти настоящее» приложение: TextView + кнопки Открыть/Сохранить через FileChooserDialog. Здесь же — переключатель `sensitive` (серые кнопки), когда сохранять нечего.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 14: мини-редактор")
win.set_default_size(560, 420)
win.border_width = 8

buffer = Gtk::TextBuffer.new

view = Gtk::TextView.new
view.buffer = buffer
view.wrap_mode = :word

sw = Gtk::ScrolledWindow.new
sw.set_policy(:automatic, :automatic)
sw.add(view)

open_btn  = Gtk::Button.new(label: "Открыть")
save_btn  = Gtk::Button.new(label: "Сохранить")
save_btn.sensitive = false                 # сохранять нечего

current_path = nil                         # куда в последний раз сохраняли/откуда открыли

open_btn.signal_connect("clicked") do
  dlg = Gtk::FileChooserDialog.new("Открыть", win, :open)
  dlg.add_button("Отмена",  Gtk::ResponseType::CANCEL)
  dlg.add_button("Открыть", Gtk::ResponseType::OK)
  if dlg.run == Gtk::ResponseType::OK
    current_path = dlg.filename
    buffer.text = File.read(current_path)
    win.title = "Урок 14: #{File.basename(current_path)}"
    save_btn.sensitive = true
  end
  dlg.destroy
end

save_btn.signal_connect("clicked") do
  dlg = Gtk::FileChooserDialog.new("Сохранить", win, :save)
  dlg.add_button("Отмена",    Gtk::ResponseType::CANCEL)
  dlg.add_button("Сохранить", Gtk::ResponseType::OK)
  if dlg.run == Gtk::ResponseType::OK
    current_path = dlg.filename
    File.write(current_path, buffer.text)
    win.title = "Урок 14: #{File.basename(current_path)} — сохранено"
  end
  dlg.destroy
end

buttons = Gtk::Box.new(:horizontal, 6)
buttons.pack_start(open_btn, expand: true, fill: true, padding: 0)
buttons.pack_start(save_btn, expand: true, fill: true, padding: 0)

layout = Gtk::Box.new(:vertical, 6)
layout.pack_start(buttons, expand: false, fill: true, padding: 0)
layout.pack_start(sw,      expand: true,  fill: true, padding: 0)

win.add(layout)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: флаг `changed?` — если буфер менялся, при выходе показывать подтверждение (сигнал `delete-event`, урок 11).

## Урок 15. Вкладки: Gtk::Notebook

**`Notebook` — вкладки: `append_page(виджет, подпись)`. Классический случай — по TextView на вкладку, независимые буферы.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 15: вкладки")
win.set_default_size(520, 360)
win.border_width = 8

notebook = Gtk::Notebook.new

3.times do |i|
  page = Gtk::TextView.new
  page.buffer.text = "Содержимое вкладки №#{i + 1}"

  sw = Gtk::ScrolledWindow.new
  sw.set_policy(:automatic, :automatic)
  sw.add(page)

  notebook.append_page(sw, Gtk::Label.new("Вкладка #{i + 1}"))
end

notebook.signal_connect("switch-page") do |nb, page, page_num|
  win.title = "Урок 15: активна вкладка №#{page_num + 1}"
end

win.add(notebook)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: закрываемые вкладки — `notebook.set_tab_reorderable(sw, true)` и кнопка удаления `notebook.remove_page(notebook.current_page)`.

## Урок 16. Таблица данных: TreeView + ListStore

**`TreeView` + `Gtk::ListStore` — таблица (и дерево). Сначала описываются колонки-типы в ListStore, затем подключаются рендереры (`CellRendererText`, `CellRendererToggle`) к номерам колонок. Запись — через `iter[i] = значение`.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 16: список задач")
win.set_default_size(480, 360)
win.border_width = 10

# колонки модели: [название (String), выполнено (TrueClass = gboolean)]
store = Gtk::ListStore.new(String, TrueClass)

view = Gtk::TreeView.new(store)
view.set_headers_visible(true)

# колонка «Задача» — текст из колонки 0 модели
text_renderer = Gtk::CellRendererText.new
col_text = Gtk::TreeViewColumn.new("Задача", text_renderer, text: 0)
view.append_column(col_text)

# колонка «Готово» — переключатель из колонки 1 модели
toggle_renderer = Gtk::CellRendererToggle.new
col_toggle = Gtk::TreeViewColumn.new("Готово", toggle_renderer, active: 1)
view.append_column(col_toggle)

# наполнение
["Сделать конспект", "Купить кофе", "Позвонить маме"].each do |title|
  iter = store.append
  iter[0] = title
  iter[1] = false
end

# клик по переключателю в строке
toggle_renderer.signal_connect("toggled") do |_renderer, path|
  iter = store.get_iter(path)      # path — строка вида "3"
  iter[1] = !iter[1]               # инвертировать чекбокс
end

# выделение строки
view.selection.signal_connect("changed") do |_sel|
  if (iter = view.selection.selected)
    puts "выбрана: #{iter[0]}"
  end
end

sw = Gtk::ScrolledWindow.new
sw.set_policy(:automatic, :automatic)
sw.add(view)

win.add(sw)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: кнопка «Удалить выбранное»: `store.remove(view.selection.selected)`.

## Урок 17. Меню, горячие клавиши и AboutDialog

**Меню собирается иерархически: `MenuItem` c `submenu = Gtk::Menu`. Горячие клавиши — `Gtk::AccelGroup`: окно подключает группу, пункт меню регистрирует сочетание. Окно «О программе» — готовый `AboutDialog`.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 17: меню и горячие клавиши")
win.set_default_size(520, 320)
win.border_width = 4

accels = Gtk::AccelGroup.new
win.add_accel_group(accels)

content = Gtk::Label.new("Основная область окна")

# --- Меню «Файл» ---
file_menu = Gtk::Menu.new

quit_item = Gtk::MenuItem.new(label: "Выход")
quit_item.add_accelerator("activate", accels,
  Gdk::keyval_from_name("q"), Gdk::ModifierType::CONTROL_MASK,
  Gtk::AccelFlags::VISIBLE)
quit_item.signal_connect("activate") { Gtk.main_quit }

file_menu.append(quit_item)

file_item = Gtk::MenuItem.new(label: "Файл")
file_item.submenu = file_menu

# --- Меню «Справка» ---
help_menu = Gtk::Menu.new
about_item = Gtk::MenuItem.new(label: "О программе")
about_item.signal_connect("activate") do
  Gtk::AboutDialog.show(
    win,
    name: "Учебное приложение",
    version: "1.0",
    copyright: "© 2026, учебный конспект",
    comments: "Ruby 3.4 + GTK3",
    license_type: Gtk::License::MIT_X11
  )
end
help_menu.append(about_item)

help_item = Gtk::MenuItem.new(label: "Справка")
help_item.submenu = help_menu

menubar = Gtk::MenuBar.new
menubar.append(file_item)
menubar.append(help_item)

layout = Gtk::Box.new(:vertical, 0)
layout.pack_start(menubar,  expand: false, fill: true, padding: 0)
layout.pack_start(content,  expand: true,  fill: true, padding: 0)

win.add(layout)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: пункт «Открыть» — вызов диалога из урока 13 по Ctrl+O.

## Урок 18. Страницы приложения: Gtk::Stack + StackSwitcher

**`Stack` хранит несколько страниц с именами, `StackSwitcher` — переключатель между ними. Это проще, чем Notebook, когда нужны «настройки/главная/отчёт» в одном окне.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 18: Stack")
win.set_default_size(460, 320)
win.border_width = 10

stack = Gtk::Stack.new

# add_titled(виджет, имя_страницы, подпись)
stack.add_titled(Gtk::Label.new("Главная страница"),       "home",      "Главная")
stack.add_titled(Gtk::Label.new("Страница настроек"),      "settings",  "Настройки")
stack.add_titled(Gtk::Label.new("Страница отчёта"),        "report",    "Отчёт")

switcher = Gtk::StackSwitcher.new
switcher.stack = stack

stack.signal_connect("notify::visible-child-name") do |s|
  puts "открыта страница: #{s.visible_child_name}"
end

layout = Gtk::Box.new(:vertical, 8)
layout.pack_start(switcher, expand: false, fill: false, padding: 0)
layout.pack_start(stack,    expand: true,  fill: true,  padding: 0)

win.add(layout)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: переход на страницу из кода — `stack.set_visible_child_name("report")` (например, по кнопке).

## Урок 19. Рисование: DrawingArea + Cairo + события мыши

**`DrawingArea` — «холст». Сигнал `draw` получает контекст Cairo (`cr`): рисуем фигуры в декартовых координатах. Клики мышью — сигнал `button-press-event` (возвращает `true`, чтобы событие не уходило дальше). Всё перерисовывается на каждом `draw` — состояние храним в массиве.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 19: рисование точек по клику")
win.set_default_size(520, 380)
win.border_width = 10

points = []   # массив [x, y] — модель рисунка

area = Gtk::DrawingArea.new

# рисуем всё текущее состояние при каждой перерисовке
area.signal_connect("draw") do |_widget, cr|
  cr.set_source_rgb(1.0, 1.0, 1.0)   # белый фон
  cr.paint

  cr.set_source_rgb(0.85, 0.4, 0.2)  # точки — оранжевые круги
  points.each do |(x, y)|
    cr.arc(x, y, 6, 0, 2 * Math::PI)
    cr.fill
  end
  false   # ничего больше не рисуем
end

# клик левой кнопкой мыши — добавить точку
area.add_events(Gdk::EventMask::BUTTON_PRESS_MASK)
area.signal_connect("button-press-event") do |_widget, event|
  if event.button == 1               # левая кнопка
    points << [event.x, event.y]
    area.queue_draw                  # запросить перерисовку
  end
  true    # true = событие обработано, дальше не передавать
end

win.add(area)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: очистка по правому клику (`event.button == 3` → `points.clear; area.queue_draw`); линии между точками — `cr.move_to`/`cr.line_to`/`cr.stroke`.

## Урок 20. Таймер и прогресс: GLib::Timeout + ProgressBar

**Периодические задачи — `GLib::Timeout.add(мс) { блок }`: блок выполняется в событийном цикле; вернуть `true` — продолжить, `false` — остановить таймер. Плюс `ProgressBar` с двумя режимами: доля `fraction` и неопределённый `pulse`.**

```ruby
require "gtk3"

win = Gtk::Window.new
win.set_title("Урок 20: таймер и прогресс")
win.set_default_size(420, 180)
win.border_width = 12

bar     = Gtk::ProgressBar.new
label   = Gtk::Label.new("0 %")
status  = Gtk::Label.new("Готово к запуску")

bar.fraction = 0.0

start_btn = Gtk::Button.new(label: "Запустить")
stop_btn  = Gtk::Button.new(label: "Остановить")
stop_btn.sensitive = false

timer_id = nil
progress = 0.0

start_btn.signal_connect("clicked") do
  start_btn.sensitive = false
  stop_btn.sensitive = true
  status.text = "Идёт работа…"

  timer_id = GLib::Timeout.add(100) do    # каждые 100 мс
    progress += 0.01
    bar.fraction = progress
    label.text = "#{(progress * 100).to_i} %"

    if progress >= 1.0                    # достигли конца
      status.text = "Готово!"
      start_btn.sensitive = true
      stop_btn.sensitive = false
      false     # остановить таймер
    else
      true      # продолжить тики
    end
  end
end

stop_btn.signal_connect("clicked") do
  GLib::Timeout.remove(timer_id) if timer_id
  timer_id = nil
  start_btn.sensitive = true
  stop_btn.sensitive = false
  status.text = "Остановлено на #{(progress * 100).to_i} %"
end

box = Gtk::Box.new(:vertical, 10)
box.pack_start(bar,     expand: false, fill: true,  padding: 0)
box.pack_start(label,   expand: false, fill: false, padding: 0)
box.pack_start(status,  expand: false, fill: false, padding: 0)

buttons = Gtk::Box.new(:horizontal, 6)
buttons.pack_start(start_btn, expand: true, fill: true, padding: 0)
buttons.pack_start(stop_btn,  expand: true, fill: true, padding: 0)
box.pack_start(buttons, expand: false, fill: true, padding: 0)

win.add(box)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: неопределённый прогресс — вместо `fraction` вызывать `bar.pulse` в каждом тике (полоса «бегает» — уже на грани анимации, но это штатный виджет).

## Урок 21. Сигнал-слот «наизнанку»: свой класс со своими сигналами

**Наследник `GLib::Object` может объявлять собственные сигналы через `signal_new` и излучать их через `signal_emit`. Так проектируют модельный слой: данные не знают о виджетах, а лишь сообщают «я изменился» — классический паттерн наблюдатель поверх сигнал-слот.**

```ruby
require "gtk3"

# Модель с собственным сигналом "counter-changed", передающим Integer
class Counter < GLib::Object
  signal_new("counter-changed",
             GLib::Signal::RUN_FIRST,  # флаги как у обычных GTK-сигналов
             nil,                      # маршаллер (оставить стандартный)
             nil,                      # тип возвращаемого значения
             Integer)                  # типы параметров сигнала

  attr_reader :value

  def initialize
    super
    @value = 0
  end

  def increment
    @value += 1
    signal_emit("counter-changed", @value)   # излучаем сигнал с данными
  end
end

win = Gtk::Window.new
win.set_title("Урок 21: свои сигналы")
win.set_default_size(360, 160)
win.border_width = 12

counter = Counter.new

label = Gtk::Label.new("Счётчик: 0")
counter.signal_connect("counter-changed") do |_sender, value|
  label.text = "Счётчик: #{value}"          # подписчик не знает, кто излучил
end

btn = Gtk::Button.new(label: "+1")
btn.signal_connect("clicked") { counter.increment }   # виджет не знает о label

box = Gtk::Box.new(:vertical, 10)
box.pack_start(label, expand: false, fill: false, padding: 0)
box.pack_start(btn,   expand: false, fill: false, padding: 0)

win.add(box)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Здесь паттерн «сигнал-слот» показан в чистом виде: кнопка инициирует действие модели, модель излучает свой сигнал, а метка — независимый подписчик.

## Урок 22. Свой виджет-компонент: наследование от Gtk::Box

**Повторяемый блок интерфейса (подпись + поле) выносится в класс-наследник существующего виджета. Такой компонент можно клонировать строками формы, он инкапсулирует и раскладку, и доступ к внутренним элементам.**

```ruby
require "gtk3"

# Переиспользуемый компонент: подпись слева, поле ввода справа
class LabeledEntry < Gtk::Box
  attr_reader :entry

  def initialize(label_text)
    super(:horizontal, 6)                 # обязательно вызвать super конструктора
    @label = Gtk::Label.new(label_text)
    @entry = Gtk::Entry.new
    pack_start(@label, expand: false, fill: false, padding: 0)
    pack_start(@entry, expand: true,  fill: true,  padding: 0)
  end

  def value
    @entry.text
  end
end

win = Gtk::Window.new
win.set_title("Урок 22: свой виджет")
win.set_default_size(440, 240)
win.border_width = 12

form = Gtk::Box.new(:vertical, 8)

name_row  = LabeledEntry.new("Имя:")
email_row = LabeledEntry.new("Email:")

submit = Gtk::Button.new(label: "Отправить")
submit.signal_connect("clicked") do
  puts "#{name_row.value} <#{email_row.value}>"
end

form.pack_start(name_row,  expand: false, fill: true, padding: 0)
form.pack_start(email_row, expand: false, fill: true, padding: 0)
form.pack_start(submit,    expand: false, fill: true, padding: 0)

win.add(form)
win.signal_connect("destroy") { Gtk.main_quit }
win.show_all
Gtk.main
```

Что расширить: свой сигнал у компонента — `class LabeledEntry < Gtk::Box` + `signal_new("value-changed", ...)` из урока 21, излучаемый при `activate` внутреннего поля.

## Урок 23. Итог: «Менеджер заметок» — GTK3 + SQLite3

**Синтез всего курса: окно, таблица заметок (TreeView), поля ввода, кнопки — и постоянное хранение в SQLite (из раздела «Базы данных»). Приложение полностью самодостаточно: база создаётся рядом с файлом при первом запуске.**

```ruby
require "gtk3"
require "sqlite3"

# --- Модель: SQLite ---
DB_FILE = File.expand_path("notes.db", __dir__)
db = SQLite3::Database.open(DB_FILE)
db.results_as_hash = true

db.execute_batch <<~SQL
  CREATE TABLE IF NOT EXISTS notes (
    id    INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT    NOT NULL,
    body  TEXT    DEFAULT ''
  );
SQL

# --- Вид ---
win = Gtk::Window.new
win.set_title("Урок 23: заметки")
win.set_default_size(720, 480)
win.border_width = 10

store = Gtk::ListStore.new(Integer, String)     # [id, заголовок]
view  = Gtk::TreeView.new(store)

id_col = Gtk::TreeViewColumn.new("№",
  Gtk::CellRendererText.new, text: 0)
title_col = Gtk::TreeViewColumn.new("Заголовок",
  Gtk::CellRendererText.new, text: 1)
view.append_column(id_col)
view.append_column(title_col)

sw_list = Gtk::ScrolledWindow.new
sw_list.set_policy(:automatic, :automatic)
sw_list.add(view)

title_entry = Gtk::Entry.new
title_entry.placeholder_text = "Заголовок заметки"

body_buffer = Gtk::TextBuffer.new
body_view   = Gtk::TextView.new
body_view.buffer = body_buffer
body_view.wrap_mode = :word
sw_body = Gtk::ScrolledWindow.new
sw_body.set_policy(:automatic, :automatic)
sw_body.add(body_view)

add_btn    = Gtk::Button.new(label: "Добавить")
del_btn    = Gtk::Button.new(label: "Удалить")
del_btn.sensitive = false

selected_id = nil

# --- Логика ---
def reload_list(store, db)                       # перечитать таблицу из БД
  store.clear
  db.execute("SELECT id, title FROM notes ORDER BY id").each do |row|
    iter = store.append
    iter[0] = row["id"]
    iter[1] = row["title"]
  end
end

reload_list(store, db)

view.selection.signal_connect("changed") do
  if (iter = view.selection.selected)
    selected_id = iter[0]
    row = db.get_first_row("SELECT * FROM notes WHERE id = ?", selected_id)
    title_entry.text = row["title"]
    body_buffer.text = row["body"].to_s
    del_btn.sensitive = true
  else
    selected_id = nil
    del_btn.sensitive = false
  end
end

add_btn.signal_connect("clicked") do
  title = title_entry.text.strip
  next if title.empty?                           # пустой заголовок — ничего не делаем
  db.execute("INSERT INTO notes (title, body) VALUES (?, ?)", [title, body_buffer.text])
  title_entry.text = ""
  body_buffer.text = ""
  reload_list(store, db)
end

del_btn.signal_connect("clicked") do
  next unless selected_id
  db.execute("DELETE FROM notes WHERE id = ?", selected_id)
  title_entry.text = ""
  body_buffer.text = ""
  reload_list(store, db)
end

win.signal_connect("destroy") do
  db.close unless db.closed?                     # безопасное закрытие базы (раздел БД)
  Gtk.main_quit
end

# --- Раскладка ---
buttons = Gtk::Box.new(:horizontal, 6)
buttons.pack_start(add_btn, expand: true, fill: true, padding: 0)
buttons.pack_start(del_btn, expand: true, fill: true, padding: 0)

left  = Gtk::Box.new(:vertical, 6)
left.pack_start(sw_list, expand: true, fill: true, padding: 0)
left.pack_start(buttons, expand: false, fill: true, padding: 0)

right = Gtk::Box.new(:vertical, 6)
right.pack_start(title_entry, expand: false, fill: true, padding: 0)
right.pack_start(sw_body,     expand: true,  fill: true, padding: 0)

layout = Gtk::Box.new(:horizontal, 10)
layout.pack_start(left,  expand: false, fill: true, padding: 0)
layout.pack_start(right, expand: true,  fill: true, padding: 0)

win.add(layout)
win.show_all
Gtk.main
```

Что расширить: редактирование (UPDATE по кнопке «Сохранить»), поиск по заголовку (`WHERE title LIKE ?`), экспорт выделенной заметки в файл (урок 13).

## 24. Чек-лист и типичные ошибки

**Перед запуском проверяйте по списку — 90 % «не работает» в GTK3 у новичка выглядит так:**

1. **Пустое окно** — забыт `win.show_all` (или его вызов до добавления детей).
2. **Программа закрывается сразу** — нет `Gtk.main` в конце (или `Gtk.main_quit` вызывается сразу).
3. **Окно не реагирует на ✕** — не подключён `signal_connect("destroy") { Gtk.main_quit }`.
4. **«Вы уверены?» не работает** — обработчик `delete-event` должен возвращать `true` (отменить) или `false` (закрыть); последний выражение в блоке и есть возвращаемое значение.
5. **Сигнал повешен не туда** — для текста сигнал `"changed"` у `Gtk::TextBuffer`, а не у `Gtk::TextView`.
6. **Обновление интерфейса «не видно»** — после изменения модели данных вызывайте `queue_draw` (перерисовка) или обновляйте модель (ListStore), а не наоборот.
7. **GUI трогают из другого потока** — запрещено: всё взаимодействие с виджетами — только в главном потоке (для фоновой работы — `GLib::Timeout.add` или очередь + `GLib.idle_add`).
8. **Разные enum-значения** — передавайте символы (`:horizontal`, `:vertical`, `:center`) или константы (`Gtk::ResponseType::OK`) — не смешивайте и не используйте магические числа.
9. **Забыли `require "sqlite3"`** в приложениях с БД из урока 23 — либо гем не установлен (`gem install sqlite3`).
10. **Один `Gtk.main` на программу** — цикл событий запускается единожды; все окна живут внутри него.

**Рекомендуемый порядок обучения:** уроки 1–6 (окно и раскладка) → 7–10 (виджеты ввода) → 11–13 (диалоги и файлы) → 14 (первое «настоящее» приложение) → 16 (таблицы) → 21–22 (архитектура: сигналы и компоненты) → 23 (итог с БД). Пропустив 21–22, вы рискуете писать «спагетти-код» из замыканий — а это главная слабость новичков в GUI.

---

**Как пользоваться конспектом**

Каждый урок — самостоятельный файл (скопируйте в редактор и запустите). Расширяйте примеры по строке «Что расширить» — это и есть путь от конспекта к собственным приложениям. Ссылки на официальную документацию GTK3: `https://docs.gtk.org/gtk3/` (C API; имена методов в Ruby — snake_case), ruby-gnome: `https://ruby-gnome.github.io/`.
