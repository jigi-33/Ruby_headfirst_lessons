# Ruby 3.4 — базовый курс: конспект-шпаргалка

Охват: чистый Ruby, актуальная ветка **Ruby 3.4**.x

## Содержание

1. [Запуск и базовый синтаксис](#1-запуск-и-базовый-синтаксис)
2. [Переменные и константы](#2-переменные-и-константы)
3. [Типы данных и литералы](#3-типы-данных-и-литералы)
4. [Операторы](#4-операторы)
5. [Управляющие конструкции](#5-управляющие-конструкции)
6. [Методы](#6-методы)
7. [Блоки, Proc, lambda](#7-блоки-proc-lambda)
8. [Массивы](#8-массивы)
9. [Хэши](#9-хэши)
10. [Диапазоны и множества](#10-диапазоны-и-множества)
11. [Строки](#11-строки)
12. [Символы](#12-символы)
13. [Enumerable — перечисления](#13-enumerable--перечисления)
14. [Регулярные выражения](#14-регулярные-выражения)
15. [Исключения](#15-исключения)
16. [ООП: классы и объекты](#16-ооп-классы-и-объекты)
17. [Наследование и super](#17-наследование-и-super)
18. [Модули и примеси](#18-модули-и-примеси)
19. [Видимость: public, private, protected](#19-видимость-public-private-protected)
20. [Struct, Data и структурные типы](#20-struct-data-и-структурные-типы)
21. [Сопоставление с образцом (pattern matching)](#21-сопоставление-с-образцом-pattern-matching)
22. [Метапрограммирование](#22-метапрограммирование)
23. [Ввод-вывод и файлы](#23-ввод-вывод-и-файлы)
24. [Время, даты и стандартная библиотека](#24-время-даты-и-стандартная-библиотека)
25. [Новое и важное в Ruby 3.4](#25-новое-и-важное-в-ruby-3-4)
26. [Полезные приёмы](#26-полезные-приёмы)

---

## 1. Запуск и базовый синтаксис

**Ruby — интерпретируемый язык; код выполняется сверху вниз, без компиляции и точки с запятой в конце строк!**

```bash
ruby script.rb          # запуск файла
ruby -e "puts 'hi'"     # запуск кода из командной строки
irb                     # интерактивная консоль (REPL)
ruby -w script.rb       # запуск с предупреждениями
```

**Комментарии:** однострочные — `#`, многострочные — между `=begin` и `=end`.

```ruby
# это однострочный комментарий
=begin
это многострочный
комментарий
=end
```

**Вывод на экран:** `puts` (с переводом строки), `print` (без перевода), `p` (отладочный вывод с кавычками и `inspect`), `pp` (красивый форматированный отладочный вывод).

```ruby
puts "Привет"     # Привет
print "Привет"    # Привет (без \n)
p "Привет"        # "Привет"  — видно, что это строка
pp({a: 1, b: [2, 3]})
```

**Конец выражения и переносы строк:** Ruby сам определяет конец выражения по переводу строки; внутри выражения можно ставить `\` или заканчивать строку оператором (`+`, `,`).

```ruby
sum = 1 +
      2 +   # перенос допустим — строка кончается оператором
      3     # sum == 6
```

## 2. Переменные и константы

**Тип переменной виден по первой букве имени — так Ruby различает области видимости.**

| Префикс | Что это | Пример |
|---|---|---|
| ничего | локальная переменная | `name = "Иван"` |
| `$` | глобальная | `$count = 0` |
| `@` | переменная экземпляра (объекта) | `@name = "Иван"` |
| `@@` | переменная класса | `@@count = 0` |
| заглавная буква | константа | `PI = 3.14` |

```ruby
local_var = 10      # локальная: видна только в текущем контексте
$global_var = 20    # глобальная: видна везде (использовать осторожно)

class User
  @@count = 0       # общая для всех объектов класса
  def initialize
    @name = "Аноним" # своя у каждого объекта
    @@count += 1
  end
end

MAX_SIZE = 100      # константа; изменение даёт предупреждение
```

**Присваивания:** обычное `=`, составные (`+=`, `-=` и т.д.), условное `||=` («присвоить, если пусто/nil/false»), параллельное и обмен значениями.

```ruby
x = 5
x += 2        # 7
y ||= 10      # y == 10, потому что y была nil
a, b = 1, 2   # параллельное: a=1, b=2
a, b = b, a   # обмен: a=2, b=1
a, b = [1, 2] # распаковка массива
```

**Ruby динамически типизирован, «утиная типизация»: тип определяется набором методов объекта, а не объявлением.**

```ruby
x = 42        # Integer
x = "текст"   # теперь String — это нормально
```

## 3. Типы данных и литералы

**Основные классы: `Integer`, `Float`, `Rational`, `Complex`, `String`, `Symbol`, `Array`, `Hash`, `Range`, `Regexp`, `Proc`, `nil`, `true`, `false`. Всё — объекты (даже числа и nil).**

### 3.1. Числа

**Целые — `Integer`, дробные — `Float`. Разделитель разрядов — `_`. Системы счисления: `0x` (шестнадцатеричная), `0b` (двоичная), `0o` (восьмеричная).**

```ruby
1_000_000   # 1000000
0xFF        # 255
0b1010      # 10
3.14        # Float
10 / 3      # 3 (целочисленное деление!)
10 / 3.0    # 3.3333333333333335
10 % 3      # 1 (остаток)
2 ** 10     # 1024 (степень)
10.fdiv(3)  # 3.333... (дробное деление)
3.14.round  # 3
-7 / 2      # -4 (округление вниз)
-7.divmod(2) # [-4, 1]  — частное и остаток
```

**`Rational` (рациональные) и `Complex` (комплексные) — точная арифметика без погрешностей Float.**

```ruby
Rational(1, 3)   # (1/3)
1/3r             # (1/3) — суффикс r
Rational(1,3) + Rational(1,3) # (2/3)
1i               # комплексная единица
(1 + 2i) * (1 - 2i) # (5+0i)
```

**Приведение типов:**

```ruby
"42".to_i      # 42
"3.14".to_f    # 3.14
5.to_s         # "5"
5.to_f         # 5.0
5.0.to_i       # 5 (отбрасывает дробную часть)
5.to_r         # (5/1)
5.to_c         # (5+0i)
"5".to_i       # 5;  Integer("5") # 5 (ошибка при некорректном)
Integer("abc") # ArgumentError — строгое преобразование
```

### 3.2. Логические значения и nil

**`true`, `false`, `nil` — единственные объекты своих классов. `false` и `nil` — «ложные» в условиях, всё остальное (включая `0` и `""`) — истинно.**

```ruby
0 ? "истина" : "ложь"   # "истина" — 0 НЕ ложь!
!!0      # true
!!nil    # false
nil.to_a # []  — безопасное преобразование
nil&.to_s # nil — безопасная навигация (см. раздел 4)
```

### 3.3. Строки и символы (кратко)

**Строка — изменяемая последовательность символов (класс `String`), символ — неизменяемый идентификатор (класс `Symbol`). Подробности в разделах 11 и 12.**

```ruby
name = "Алиса"
greeting = :hello        # Symbol
puts "Привет, #{name}!"  # интерполяция в двойных кавычках
#=> Привет, Алиса!
```

### 3.4. Проверка типа

**Класс объекта — `class`, проверка на класс — `is_a?`/`kind_of?`, точная проверка — `instance_of?`.**

```ruby
1.class            # Integer
1.is_a?(Numeric)   # true (учитывает наследование)
1.instance_of?(Numeric) # false — только сам класс
1.respond_to?(:+)  # true — есть ли метод
"1".respond_to?(:to_i) # true
```

## 4. Операторы

**Арифметические:** `+ - * / % **` (степень). **Сравнение:** `== != < > <= >=`, «космический корабль» `<=>` (−1, 0, 1). **Логические:** `&&` `||` `!` (короткие) и `and` `or` `not` (низкий приоритет — для управления потоком, не в выражениях). **Тернарный:** `условие ? а : б`. **Безопасная навигация:** `&.`. **Диапазоны:** `..` и `...` (см. раздел 10).

```ruby
5 <=> 3      # 1
"a" <=> "b"  # -1
user = nil
user&.name   # nil, без ошибки NoMethodError
user || "по умолчанию"  # "по умолчанию"
true && false # false
!true         # false
```

**Сравнение равенства — три разных метода:**

```ruby
1 == 1.0        # true   — равенство значений
1.equal?(1.0)   # false  — равенство объектов (identity)
Integer === 1   # true   — case-равенство (используется в case/when, классами)
```

**`defined?` — проверка, определено ли имя (возвращает описание или nil).**

```ruby
defined? puts        # "method"
defined? x           # nil, если x не существует
x = 1; defined?(x)   # "local-variable"
```

## 5. Управляющие конструкции

### 5.1. if / elsif / else / unless

**Условие — если значение не `false` и не `nil`. `if` может быть и модификатором в конце строки.**

```ruby
x = 10
if x > 5
  puts "больше"
elsif x == 5
  puts "равно"
else
  puts "меньше"
end

puts "взрослый" if x >= 18        # модификатор
puts "пусто" unless x             # unless = «если НЕ»
```

**Тернарный оператор — компактный if.**

```ruby
status = x >= 18 ? "adult" : "minor"
```

### 5.2. case / when

**Сопоставление через `===`: работает с классами, диапазонами, регулярными выражениями, массивами и любыми объектами со своим `===`.**

```ruby
day = :monday
case day
when :saturday, :sunday then puts "выходной"
when :monday            then puts "начало недели"
else                         puts "рабочий день"
end

n = 42
case n
when Integer then puts "целое"          # проверка класса
when 1..10   then puts "мало"
when 11..100 then puts "много"
end
```

### 5.3. Циклы

**`while` / `until` — с условием; `for` — по коллекции (в Ruby почти всегда используют итераторы `each` вместо `for`).**

```ruby
i = 0
while i < 3
  print i
  i += 1
end

until i >= 5
  print i
  i += 1
end

for item in [1, 2, 3]
  print item
end
```

**Идиоматичный Ruby — итераторы вместо циклов:**

```ruby
3.times { |i| print i }        # 012
(1..3).each { |i| print i }    # 123
[10, 20].each_with_index { |v, i| puts "#{i}: #{v}" }
```

**Управление циклом:** `break` (выйти), `next` (следующая итерация), `redo` (повторить текущую), `retry` (в rescue — повторить блок begin).

```ruby
[1, 2, 3, 4].each do |n|
  next if n == 2
  break if n == 4
  print n   # 13
end
```

### 5.4. begin / end

**`begin` группирует несколько выражений и возвращает значение последнего; используется также с rescue/ensure (раздел 15).**

```ruby
x = begin
  risky_operation
rescue
  0
end
```

### 5.5. Возврат значений из конструкций

**Всё в Ruby — выражение: `if`, `case`, циклы возвращают значение последнего вычисленного выражения.**

```ruby
parity = if n % 2 == 0 then "чёт" else "нечет" end
category = case n when 0..17 then "ребёнок" when 18..64 then "взрослый" else "пенсионер" end
```

## 6. Методы

**Определение — `def имя(параметры) ... end`. Возвращается последнее вычисленное выражение; `return` — досрочный выход (можно без значения).**

```ruby
def greet(name)
  "Привет, #{name}!"
end

greet("Алиса")  # "Привет, Алиса!"
greet "Алиса"   # скобки необязательны (но лучше ставить)
```

### 6.1. Параметры (все виды)

**Порядок: обязательные → со значением по умолчанию → `*args` → ключевые → `**kwargs` → `&block`.**

```ruby
def demo(a, b = 2, *args, key: "default", **kwargs, &block)
  { a: a, b: b, args: args, key: key, kwargs: kwargs, block: block }
end

demo(1, 2, 3, 4, key: "k", other: 5)
#=> {a: 1, b: 2, args: [3, 4], key: "k", kwargs: {other: 5}, block: nil}
```

**Ключевые слова обязательны, если без значения по умолчанию.**

```ruby
def point(x:, y:)
  [x, y]
end
point(x: 1, y: 2)  # [1, 2]; point(x: 1) — ArgumentError
```

**В Ruby 3.4 аргументы можно передавать анонимно (`*`, `**`, `&`) — «передай как есть», без имён.**

```ruby
def wrap(*, **, &)
  inner(*, **, &)
end
```

### 6.2. Восклицательный знак и вопросительный знак

**`!` в конце — «опасная» версия метода (изменяет объект на месте), `?` — метод-вопрос, возвращающий true/false. Это конвенция, не синтаксис.**

```ruby
s = "abc"
s.upcase   # "ABC" — копия
s.upcase!  # изменяет s на месте, возвращает s или nil
"".empty?  # true
5.even?    # false
```

### 6.3. Операторные методы

**Операторы (`+`, `-`, `==` и т.д.) — обычные методы: можно перегружать и вызывать как методы.**

```ruby
class Vector
  attr_reader :x, :y
  def initialize(x, y) = (@x = x; @y = y)
  def +(other) = Vector.new(x + other.x, y + other.y)
  def to_s = "(#{@x}, #{@y})"
end

puts Vector.new(1, 2) + Vector.new(3, 4)  # (4, 6)
1.+(2)   # 3 — «настоящий» вид вызова оператора
```

### 6.4. Методы одной строкой (бесконечные методы)

**С Ruby 3.0 метод можно записать одной строкой через `=`.**

```ruby
def square(x) = x * x
def name = @name
```

### 6.5. Методы класса и вызывающий контекст

**`self` — текущий объект-получатель. Внутри метода экземпляра `self` — объект; на верхнем уровне кода `self` — `main`.**

```ruby
class Counter
  def self.default   # метод класса
    new
  end

  def whoami
    self   # текущий экземпляр
  end
end

Counter.default.whoami  # #<Counter>
```

### 6.6. Динамический вызов и делегирование

**`send` — вызов метода по имени (в том числе приватных — опасно), `public_send` — только публичных. `method(:имя)` получает объект метода.**

```ruby
"hello".send(:upcase)    # "HELLO"
"hello".public_send(:upcase) # "HELLO"
m = "hello".method(:upcase)
m.call                  # "HELLO"
"hello".method(:upcase).to_proc.call # "HELLO"
```

## 7. Блоки, Proc, lambda

**Блок — фрагмент кода, передаваемый методу (`{ }` или `do...end`). Метод выполняет его через `yield`; блоки — не объекты, но их можно превратить в `Proc` через `&`.**

```ruby
def with_logging
  puts "до"
  result = yield
  puts "после"
  result
end

with_logging { puts "работаю" }

def greet(&block)          # & ловит блок как объект Proc
  block.call("мир")
end

greet { |n| "Привет, #{n}!" }  # "Привет, мир!"
block_given?  # true, если методу передали блок
```

**Proc и lambda — объекты-«кусочки кода». Различия:**

```ruby
add  = proc { |a, b| [a, b] }      # proc: прощает лишние/недостающие аргументы
sub  = ->(a, b) { a - b }          # lambda: строгая арность, `return` ведёт себя как метод

add.call(1)        # [1, nil] — недостающий аргумент стал nil
sub.call(1)        # ArgumentError — lambda строго следит за арностью
sub.call(5, 2)     # 3
sub.arity          # 2

# Вызов: .call, .(), .[], .yield — синонимы
add.(2, 3)   # 5
add[2, 3]    # 5
```

**Стрелочная лямбда `->` — предпочтительная запись.**

```ruby
double = ->(x) { x * 2 }
double.call(5)  # 10
```

**Передача методов как блоков через `&:имя_метода` и `&method`.**

```ruby
[1, 2, 3].map(&:to_s)          # ["1", "2", "3"]
[1, 2, 3].map(&2.method(:*))   # [2, 4, 6] — каждый элемент умножить на 2
```

### 7.1. Параметр `it` (Ruby 3.4)

**С Ruby 3.4 `it` — официальное имя первого параметра блока, когда он не указан явно.**

```ruby
[1, 2, 3].map { it * 10 }   # [10, 20, 30]
%w[a b].each { puts it }    # a, b
```

## 8. Массивы

**`Array` — упорядоченная изменяемая коллекция любых значений. Индексация с нуля, отрицательные индексы — с конца.**

```ruby
a = [1, "два", :three, nil, [4, 5]]
empty = []
filled = Array.new(3) { |i| i * 2 }   # [0, 2, 4]
Array.new(3, :x)                      # [:x, :x, :x]
```

### 8.1. Доступ и срезы

```ruby
a = [10, 20, 30, 40]
a[0]      # 10
a[-1]     # 40
a[1, 2]   # [20, 30] — со смещения 1, длина 2
a[1..2]   # [20, 30] — по диапазону
a[0...-1] # [10, 20, 30] — без последнего
a.first   # 10
a.last    # 40
a.take(2) # [10, 20]
a.drop(2) # [30, 40]
a.fetch(9, "нет")  # "нет" — без исключения IndexError
```

### 8.2. Добавление и удаление

```ruby
a = [1, 2]
a.push(3)      # [1, 2, 3] (синоним <<)
a << 4         # [1, 2, 3, 4]
a.unshift(0)   # [0, 1, 2, 3, 4] — в начало
a.pop          # 4 — удалить с конца
a.shift        # 0 — удалить с начала
a.insert(1, :x) # вставить по индексу
a.delete(2)    # удалить значение
a.delete_at(0) # удалить по индексу
a.compact!     # убрать nil (с ! — на месте)
a.uniq         # без дубликатов
a.flatten      # «расплющить» вложенные массивы
a.reverse      # развёрнутая копия
a.sort         # сортировка
a.shuffle      # случайный порядок
a.sample       # случайный элемент
```

### 8.3. Проверки и преобразования

```ruby
a = [1, 2, 3]
a.include?(2)   # true
a.empty?        # false
a.size          # 3
a.join(", ")    # "1, 2, 3"
["a", "b"] * "," # "a,b" — join через умножение
a.max / a.min   # 3 / 1
a.sum           # 6
[1, [2, [3]]].flatten      # [1, 2, 3]
[1, 2, 3].zip(["a", "b"])  # [[1, "a"], [2, "b"]]
[1, 2] + [3]               # [1, 2, 3] — конкатенация
[1, 2, 3] & [2, 3, 4]      # [2, 3] — пересечение
[1, 2, 3] | [3, 4]         # [1, 2, 3, 4] — объединение без дубликатов
[1, 2] - [2]               # [1] — разность
```

### 8.4. Деструктивные методы (`!`) и копии

**Методы с `!` изменяют объект на месте; без `!` — возвращают новую копию. `dup` — поверхностная копия, `clone` — с заморозкой.**

```ruby
a = [3, 1, 2]
b = a.sort     # a не изменилась, b отсортирована
a.sort!        # a теперь [1, 2, 3]
c = a          # та же ссылка!
c << 4         # a тоже изменится — [1, 2, 3, 4]
```

## 9. Хэши

**`Hash` — словарь «ключ → значение». Чаще всего ключи — символы или строки; допустимы любые объекты с определённым `hash` и `eql?`.**

```ruby
h = { name: "Алиса", age: 30 }        # сокращённая запись (символы-ключи)
h = { :name => "Алиса", "age" => 30 } # полная запись (=>)
h = Hash.new(0)                       # со значением по умолчанию для отсутствующих ключей
empty = {}
```

### 9.1. Доступ и изменение

```ruby
h = { name: "Алиса", age: 30 }
h[:name]        # "Алиса"
h[:email]       # nil — не ошибка
h.fetch(:email) # KeyError — строгий доступ
h.fetch(:email, "нет") # "нет"
h[:email] = "a@b.ru"   # добавить/заменить
h.delete(:age)         # удалить ключ, возвращает значение
h.key?(:name)          # true; h.has_key?(:name) — синоним
h.value?(30)           # true
h.keys                 # [:name, :email]
h.values               # ["Алиса", "a@b.ru"]
h.size                 # 2
h.merge(other)         # новый хэш с наложением другого
h.merge!(other)        # на месте
h.invert               # {значение => ключ}
h.to_a                 # [[ключ, значение], ...]
```

### 9.2. Перебор

```ruby
h = { a: 1, b: 2 }
h.each { |k, v| puts "#{k}=#{v}" }
h.map { |k, v| [k, v * 10] }.to_h  # {a: 10, b: 20}
h.transform_values { |v| v * 2 }   # {a: 2, b: 4}
h.transform_keys(&:to_s)           # {"a"=>1, "b"=>2}
h.select { |k, v| v > 1 }          # {b: 2}
h.reject { |k, v| v > 1 }          # {a: 1}
h.find { |k, v| v > 1 }            # [:b, 2]
h.sum { |k, v| v }                 # 3
h.to_h { |k, v| [k.to_s, v] }      # преобразование в новый хэш
```

**Вложенные хэши и безопасная навигация:**

```ruby
user = { profile: { name: "Алиса" } }
user.dig(:profile, :name)   # "Алиса"
user.dig(:settings, :theme) # nil без исключения
user.dig(:x)&.to_s          # nil
user.fetch(:profile)[:name] # "Алиса"
```

## 10. Диапазоны и множества

**`Range` — интервал значений: `a..b` (включительно), `a...b` (без b). Работают с числами, буквами, датами.**

```ruby
(1..5).to_a        # [1, 2, 3, 4, 5]
(1...5).to_a       # [1, 2, 3, 4]
('a'..'e').to_a    # ["a", "b", "c", "d", "e"]
(1..10).step(3).to_a  # [1, 4, 7, 10]
(1..).include?(10**100) # true — бесконечный диапазон
r = 1..10
r.include?(5)  # true; r.cover?(5) — то же для чисел
(1..10).sum    # 55
(1..3).each { |i| print i }  # 123
```

**`Range` в case и как «три точки» в проверках:**

```ruby
age = 25
case age
when 0..17 then "ребёнок"
when 18..65 then "взрослый"
else "старший"
end
```

**`Set` — множество без дубликатов (подключается из stdlib `set`).**

```ruby
require "set"
s = Set.new([1, 2, 2, 3])  # #<Set: {1, 2, 3}>
s << 4
s.include?(2)  # true
s & Set.new([2, 3, 9])  # пересечение: {2, 3}
s | Set.new([9])       # объединение
```

## 11. Строки

**`String` — изменяемая последовательность символов (UTF-8 по умолчанию). Двойные кавычки поддерживают интерполяцию и escape-последовательности, одинарные — нет.**

```ruby
name = "мир"
s1 = "Привет, #{name}!"  # интерполяция
s2 = 'Привет, #{name}!'  # без интерполяции: 'Привет, #{name}!'
"строка\nс новой строкой"
"tab\there"
```

### 11.1. Создание и объединение

```ruby
"a" + "b"        # "ab" — новое
"a" << "b"       # "ab" — на месте
"ab" * 2         # "abab"
"%s has %d items" % ["list", 3]  # "list has 3 items" — форматирование
format("%.2f", 3.14159)          # "3.14"
["a", "b"].join("-")            # "a-b"
```

### 11.2. Основные методы

```ruby
s = "  Hello, World  "
s.strip        # "Hello, World" — обрезать пробелы (с ! — на месте)
s.upcase       # "HELLO, WORLD"
s.downcase     # "  hello, world  "
s.capitalize   # "  hello, world  "
s.sub("l", "L")       # "  HeLlo, World  " — только первая замена
s.gsub("l", "L")      # все замены
s.start_with?("  He") # true
s.end_with?("  ")     # true
s.include?("World")   # true
s.index("World")      # 10 — позиция или nil
s.split(",")          # ["  Hello", " World  "]
s.chars               # массив символов
s.length / s.size     # 17
s.empty?              # false
s.reverse             # "  dlroW ,olleH  "
s[2, 5]               # "Hello" — срез по позиции и длине
s["World"]            # "World" — совпадение или nil
s.tr("lo", "10")      # замена посимвольно
s.scan(/[A-Za-z]+/)   # ["Hello", "World"] — все совпадения regex
s.center(30, ".")     # по центру
"5".rjust(3, "0")     # "005" — дополнить слева
"abc".ljust(5, ".")   # "abc.."
```

### 11.3. Heredoc — многострочные строки

```ruby
text = <<~TEXT          # ~ убирает общий отступ
  Первая строка
  Вторая строка
TEXT

text = <<~SQL.strip
  SELECT * FROM users
  WHERE age > 18
SQL
```

### 11.4. Массивы строк и символов — `%w`, `%i`

```ruby
%w[apple banana cherry]  # ["apple", "banana", "cherry"]
%i[red green blue]       # [:red, :green, :blue]
```

### 11.5. Замороженные строки и кодировка

**В Ruby 3.4 строки без магического комментария «охлаждены» (`chilled`): мутация литерала даёт предупреждение об устаревании. С `frozen_string_literal: true` литералы заморожены — их менять нельзя, только копии.**

```ruby
# frozen_string_literal: true

s = "hello"
s.frozen?       # true — литерал заморожен
s2 = s.dup      # изменяемая копия
s2 << " world"  # ок
s2.frozen?      # false
# s << "x"      # FrozenError — замороженный литерал менять нельзя
```

### 11.6. Приведение и проверка

```ruby
123.to_s        # "123"
"123".to_i      # 123
"abc".to_i      # 0 (мягкое преобразование)
Integer("abc")  # ArgumentError
nil.to_s        # ""
"x".freeze.frozen?  # true
```

## 12. Символы

**`Symbol` — неизменяемый «именованный идентификатор»: одинаковые символы — один и тот же объект в памяти. Используются как ключи хэшей, имена методов, метки.**

```ruby
:name == :name     # true (тот же объект)
:name.object_id == :name.object_id  # true — интернированы
:name.to_s         # "name"
"name".to_sym      # :name
:name.size         # 4
:name.to_proc      # Proc, вызывающий метод name
%w[a b].map(&:upcase)  # идиоматичный Ruby: символ превращается в метод-блок
```

## 13. Enumerable — перечисления

**`Enumerable` — модуль-примесь, дающий `Array`, `Hash`, `Range` и свои коллекциям десятки универсальных методов через реализацию метода `each`.**

### 13.1. Базовые методы

```ruby
a = [1, 2, 3, 4, 5]
a.each { |x| print x }        # итерация — 12345
a.map { |x| x * 2 }           # [2, 4, 6, 8, 10] (синоним collect)
a.select { |x| x.even? }      # [2, 4] (синоним filter)
a.reject { |x| x.even? }      # [1, 3, 5]
a.filter_map { |x| x * 2 if x.even? }  # [4, 8] — map + compact
a.find { |x| x > 2 }          # 3 (синоним detect)
a.find_all { |x| x.even? }    # [2, 4]
a.partition(&:even?)          # [[2, 4], [1, 3, 5]]
a.reduce(:+)                  # 15 (синоним inject)
a.reduce(10) { |acc, x| acc + x }  # 25 — с начальным значением
a.each_with_object([]) { |x, m| m << x * 2 }  # [2, 4, 6, 8, 10]
a.sum                         # 15
a.min / a.max                 # 1 / 5
a.sort                        # [1, 2, 3, 4, 5]
a.sort_by { |x| -x }          # [5, 4, 3, 2, 1]
a.group_by(&:even?)           # {false=>[1, 3, 5], true=>[2, 4]}
a.tally                       # счётчик: {1=>1, ...}
a.uniq                        # без повторов
a.zip([10, 20, 30])           # [[1, 10], [2, 20], [3, 30], [4, nil], [5, nil]]
a.each_slice(2).to_a          # [[1, 2], [3, 4], [5]]
a.each_cons(2).to_a           # [[1, 2], [2, 3], [3, 4], [4, 5]]
a.each_with_index.map { |x, i| "#{i}:#{x}" }  # ["0:1", ...]
a.flat_map { |x| [x, x] }     # [1, 1, 2, 2, ...]
a.any?(&:even?)               # true — хотя бы один
a.all? { |x| x > 0 }          # true — все
a.none?(&:negative?)          # true
a.one? { |x| x == 3 }         # true — ровно один
a.include?(3)                 # true (member?)
a.count(&:even?)              # 2 — можно с блоком
a.first(2) / a.last(2)        # [1, 2] / [4, 5]
a.each_entry { |x| }          # как each
a.each_with_object(Hash.new(0)) { |x, h| h[x % 2] += 1 }  # {1=>3, 0=>2}
a.max_by { |x| -x }           # 1
a.minmax                      # [1, 5]
```

### 13.2. Ленивые вычисления (Enumerator::Lazy)

**`.lazy` включает ленивую цепочку — обрабатывает поток «по элементу», без промежуточных массивов; бесконечные коллекции работают.**

```ruby
(1..Float::INFINITY).lazy
  .map { |x| x * x }
  .select { |x| x.even? }
  .first(3)                   # [4, 16, 36] — не зависнет!
```

### 13.3. Собственные классы с Enumerable

**Подключите модуль и реализуйте `each` — все методы Enumerable заработают.**

```ruby
class Playlist
  include Enumerable

  def initialize(*songs) = (@songs = songs)
  def each(&block) = @songs.each(&block)
end

playlist = Playlist.new("a", "b", "c")
playlist.map(&:upcase)   # ["A", "B", "C"]
playlist.include?("b")   # true
playlist.sort            # ["a", "b", "c"]
```

## 14. Регулярные выражения

**`Regexp` — шаблон для поиска текста. Литералы между `/.../` или `Regexp.new`. Основные методы: `match`, `=~`, `scan`, `gsub`, `split`.**

```ruby
m = /hello/.match("say hello world")
m[0]        # "hello" — совпавший фрагмент
m.pre_match # "say "
m.post_match # " world"

"hello" =~ /ell/  # 1 — индекс совпадения или nil
"HELLO" =~ /hello/i # 0 — модификатор i: без учёта регистра
"abc".match?(/b/)   # true — быстрый boolean-проверка

"2024-12-01" =~ /(\d{4})-(\d{2})-(\d{2})/
Regexp.last_match(1)  # "2024" — группы
m = "2024-12-01".match(/(?<y>\d{4})-(?<m>\d{2})/)
m[:y]  # "2024" — именованные группы
m[:m]  # "12"

"a1b2".scan(/\d/)   # ["1", "2"] — все совпадения
"a1b2".gsub(/\d/) { |d| (d.to_i * 2).to_s }  # "a2b4"
"a,b".split(/,/)    # ["a", "b"]
```

**Основные элементы синтаксиса:**

```ruby
/\d/      # цифра
/\w/      # буква, цифра, подчёркивание
/\s/      # пробельный символ
/. /      # любой символ (кроме \n)
/^a/      # начало строки
/a$/      # конец строки
/[abc]/   # класс символов
/[^abc]/  # НЕ из набора
/a+/      # один и более
/a*/      # ноль и более
/a?/      # ноль или один
/a{2,4}/  # от 2 до 4
/(ab|cd)/ # группа с альтернативой
/\bword\b/ # граница слова
/abc/ixm  # флаги: i — регистр, x — расширенный синтаксис, m — точка = \n
```

## 15. Исключения

**Иерархия: `Exception` → `StandardError` → (`RuntimeError`, `TypeError`, `ArgumentError`, `NoMethodError`, `NameError`, `IOError`, ...). `raise` без класса бросает `RuntimeError`. Ловить следует `StandardError` и его потомков (не `Exception`).**

### 15.1. Базовая конструкция

```ruby
begin
  risky = 10 / 0
rescue ZeroDivisionError => e
  puts "Ошибка: #{e.message}"
  retry   # повторить begin (обычно после исправления состояния)
rescue TypeError, ArgumentError => e   # несколько классов
  puts "Аргументы: #{e.message}"
rescue StandardError => e               # любой стандартный
  puts "Общая ошибка: #{e.message}"
else
  puts "ошибок не было"     # выполняется, если не было исключения
ensure
  puts "всегда"             # всегда, даже при исключении/return
end
```

**`begin...end` можно опускать вокруг тела метода:**

```ruby
def safe_divide(a, b)
  a / b
rescue ZeroDivisionError
  0   # тело метода — уже неявный begin/end
end

safe_divide(10, 0)  # 0
```

### 15.2. Бросание исключений

```ruby
raise "что-то не так"                    # RuntimeError с сообщением
raise ArgumentError, "неверный аргумент" # конкретный класс
raise MyError, "детали", caller           # с бэктрейсом
class MyError < StandardError; end        # свой класс ошибки

def validate(age)
  raise ArgumentError, "age должно быть числом" unless age.is_a?(Integer)
end
```

### 15.3. Класс Exception — методы

```ruby
begin
  raise "ошибка"
rescue => e
  e.message     # "ошибка"
  e.class       # RuntimeError
  e.backtrace   # массив строк стека
  e.cause       # исходное исключение, если это было поверх другого
  e.full_message(highlight: false)  # полный текст с бэктрейсом
end
```

### 15.4. Гарантированное освобождение ресурсов

**`ensure` выполняется всегда — как `finally` в других языках. Для файлов лучше использовать блоковую форму.**

```ruby
file = File.open("data.txt")
begin
  file.read
ensure
  file.close
end

File.open("data.txt") { |f| f.read }  # файл закроется автоматически
File.foreach("data.txt") { |line| puts line }
```

## 16. ООП: классы и объекты

**Всё в Ruby — объект, у каждого объекта есть класс. Класс создаётся через `class`, экземпляр — `Класс.new`. Конструктор — метод `initialize`.**

```ruby
class User
  # конструктор
  def initialize(name, age)
    @name = name   # @name — переменная экземпляра
    @age  = age
  end

  def introduce
    "Меня зовут #{@name}, мне #{@age}"
  end
end

user = User.new("Алиса", 30)
user.introduce   # "Меня зовут Алиса, мне 30"
user.class       # User
user.is_a?(Object)  # true
```

### 16.1. Атрибуты (геттеры и сеттеры)

**`attr_reader` — только чтение, `attr_writer` — только запись, `attr_accessor` — оба. Генерируют методы с именем переменной (без `@`).**

```ruby
class Point
  attr_accessor :x, :y          # и x, и x= для каждого
  # attr_reader :x              # только чтение
  # attr_writer :x              # только запись

  def initialize(x, y)
    @x, @y = x, y
  end
end

p = Point.new(1, 2)
p.x        # 1
p.x = 10   # сеттер
p.x        # 10
```

**Свой `setter` можно определить вручную — с `@x = ...` внутри метода `x=`.**

```ruby
class Point
  def x=(value)
    @x = value.to_f   # логика валидации/преобразования
  end
end
```

### 16.2. Переменные класса и статические члены

**`@@var` — общая для всех экземпляров класса (и его наследников). Методы класса — через `self.имя` или `class << self`. Константы класса — просто `ИМЯ = ...` внутри.**

```ruby
class Counter
  @@total = 0
  DEFAULT_LIMIT = 100

  def self.total     # метод класса (аналог статического)
    @@total
  end

  def initialize
    @@total += 1
  end
end

Counter.new; Counter.new
Counter.total     # 2
Counter::DEFAULT_LIMIT  # 100 — :: доступ к константе
```

### 16.3. Внутреннее состояние и его чтение

```ruby
class User
  def initialize(name)
    @name = name
  end

  def info
    "#{instance_variables} — @name = #{@name.inspect}"  # методы Object для интроспекции
  end

  def get_name
    instance_variable_get(:@name)
  end
end

puts User.new("Bob").info    # [:@name] — @name = "Bob"
puts User.new("Bob").get_name  # Bob
```

### 16.4. Методы объекта и класса: `instance_methods`, `methods`

```ruby
String.instance_methods(false).take(3)   # только свои публичные методы
"x".methods.grep(/up/)  # [:upcase, :upcase!]
String.respond_to?(:new) # true
User.respond_to?(:total) # true, если total — метод класса
```

### 16.5. Сравнение объектов: `==`, `eql?`, `equal?`, `hash`

**Для содержательного сравнения перегружают `==` и `eql?` (и `hash` для хэшей).**

```ruby
class Point
  attr_reader :x, :y
  def initialize(x, y) = (@x, @y = x, y)

  def ==(other)
    other.is_a?(Point) && x == other.x && y == other.y
  end

  alias eql? ==
  def hash = [x, y].hash
end

Point.new(1, 2) == Point.new(1, 2)  # true
```

### 16.6. Строковое представление: `to_s`, `inspect`

**`to_s` — «для пользователя», `inspect` — «для программиста» (используется в `p`, `irb`).**

```ruby
class User
  def initialize(name) = @name = name
  def to_s = "User(#{@name})"
  def inspect = "#<User name=#{@name.inspect}>"
end

u = User.new("Ann")
puts u.to_s     # User(Ann)
p u.inspect     # "#<User name=\"Ann\">"
p u             # #<User name="Ann"> — p использует inspect
```

### 16.7. Дубликаты, заморозка, клонирование

**`dup` — поверхностная копия (заморозка сбрасывается), `clone` — копия с заморозкой. `freeze` делает объект неизменяемым.**

```ruby
s = "hello"
s.frozen?         # false
s2 = s.dup        # копия, не заморожена
s3 = s.freeze.clone  # копия, тоже заморожена
s3.frozen?        # true
s2.frozen?        # false
```

### 16.8. Утиная типизация и respond_to?

**Ruby не проверяет типы классов, а спрашивает «умеет ли объект это?».**

```ruby
def render(obj)
  if obj.respond_to?(:to_str)
    obj.to_str.upcase
  else
    obj.to_s
  end
end

render("text")   # "TEXT"
render(123)      # "123"
```

## 17. Наследование и super

**Один класс наследует другой через `<`; поддерживается только одиночное наследование (множественное — через модули). Все классы — потомки `Object` (а тот — `BasicObject`).**

```ruby
class Animal
  def initialize(name) = @name = name
  attr_reader :name

  def speak = "..."
  def info = "#{name}: #{speak}"
end

class Dog < Animal
  def speak = "Гав!"      # переопределение метода
end

class Cat < Animal
  def speak
    super + " Мяу"       # super — вызов родительской реализации
  end
end

Animal.new("Кто-то").info  # "Кто-то: ..."
Dog.new("Шарик").info      # "Шарик: Гав!"
Cat.new("Мурка").speak     # "... Мяу"

Dog.superclass   # Animal
Dog.ancestors    # [Dog, Animal, Object, Kernel, BasicObject]
```

**`super` (без скобок) передаёт те же аргументы; `super()` — без аргументов; `super(args)` — явно.**

```ruby
class Puppy < Dog
  def initialize(name)
    super   # передаст name в Dog#initialize (и дальше в Animal)
  end
end
```

**Проверка принадлежности к иерархии:**

```ruby
Dog.new("a").is_a?(Animal)  # true
Dog < Animal                # true
Dog.instance_of?(Animal)    # false
```

## 18. Модули и примеси

**Модуль (`module`) — коллекция методов и констант без экземпляров. Три способа подключения:**

- **`include`** — методы модуля становятся методами экземпляра (миксин в цепочку предков).
- **`extend`** — методы модуля становятся методами одного объекта (или методами класса, если extend внутри класса).
- **`prepend`** — методы модуля вставляются ПЕРЕД методами класса (для обёрток).

```ruby
module Greetable
  def greet
    "Привет, #{@name}!"
  end
end

class User
  include Greetable          # экземплярные методы
  def initialize(name) = @name = name
end

User.new("Алиса").greet  # "Привет, Алиса!"

obj = "строка"
obj.extend(Greetable)       # методы только у этого объекта
# obj.greet — ошибка, если @name не определён, но метод доступен

module Wrapper
  def speak
    "<#{super}>"    # с prepend super вызовет метод класса
  end
end

class Loud
  prepend Wrapper
  def speak = "громко"
end

Loud.new.speak  # "<громко>"
```

**Модули как пространства имён:**

```ruby
module Geometry
  PI = 3.14159

  module Shapes
    class Circle
      def area(r) = Geometry::PI * r * r
    end
  end
end

Geometry::PI                 # константа
Geometry::Shapes::Circle.new.area(1)  # ≈ 3.14159
module Geometry::Shapes::Square; end   # вложенное объявление одной строкой
```

**Модульные функции (`module_function`) — методы модуля, доступные и как методы модуля, и как приватные экземплярные методы.**

```ruby
module MathHelper
  module_function

  def square(x)
    x * x
  end
end

MathHelper.square(4)  # 16
```

**Подключение внешних файлов: `require` (по имени библиотеки), `require_relative` (относительно текущего файла), `load` (без кэша).**

```ruby
require "set"               # из stdlib
require_relative "models/user"  # свой файл user.rb рядом
require "./lib/helpers"     # от корня запуска
```

## 19. Видимость: public, private, protected

**`public` — вызов любым объектом (по умолчанию); `private` — только без явного получателя (в Ruby 3.4 — только на self); `protected` — только у объектов того же класса.**

```ruby
class BankAccount
  attr_reader :balance

  def initialize(balance = 0)
    @balance = balance
  end

  def deposit(amount)
    validate_amount!(amount)
    @balance += amount
  end

  protected

  def compare_with(other)
    balance <=> other.balance   # protected: можно у другого экземпляра того же класса
  end

  private

  def validate_amount!(amount)
    raise ArgumentError, "сумма > 0" unless amount.is_a?(Numeric) && amount > 0
  end
end

a = BankAccount.new(100)
b = BankAccount.new(200)
a.deposit(50)         # ок
# a.validate_amount!(10)  # NoMethodError — private
# a.compare_with(b)       # NoMethodError снаружи

a.send(:validate_amount!, 10)  # принудительный вызов приватного — возможно, но так делать не стоит
```

**Явный получатель для private допустим только если это `self`:**

```ruby
private

def helper
  "внутренний"
end

def public_method
  helper       # ок — self неявный
  self.helper  # в Ruby 3.4 ок — self явный
end
```

**Видимость констант и `private_constant`:**

```ruby
class Config
  SECRET = "abc"
  private_constant :SECRET   # доступ снаружи — только через методы класса
end
```

## 20. Struct, Data и структурные типы

**`Struct` — быстрый способ создать класс с набором атрибутов (изменяемый по умолчанию).**

```ruby
Point = Struct.new(:x, :y) do
  def distance
    Math.sqrt(x**2 + y**2)
  end
end

pt = Point.new(3, 4)
pt.x       # 3
pt[:x]     # 3 — доступ по имени
pt.x = 10
pt.to_h    # {x: 10, y: 4}
pt.members # [:x, :y]
pt == Point.new(10, 4)  # true — структурное равенство
```

**`Data` (с Ruby 3.2) — неизменяемая структура значений; новый объект через `with`.**

```ruby
Coordinate = Data.define(:lat, :lon)

c = Coordinate.new(lat: 55.03, lon: 82.92)
c2 = c.with(lon: 83.0)   # новый объект, исходный не изменился
c.lon          # 82.92
c.to_h         # {lat: 55.03, lon: 82.92}
# c.lon = 1    # NoMethodError — неизменяемый
```

**`OpenStruct` (require "ostruct") — гибкий объект с произвольными полями.**

```ruby
require "ostruct"
o = OpenStruct.new(name: "Алиса")
o.age = 30
o.name  # "Алиса"
o.to_h  # {name: "Алиса", age: 30}
```

## 21. Сопоставление с образцом (pattern matching)

**`case ... in` — сопоставление структуры данных (массивы, хэши, вложенности) с деструктуризацией и условиями `if`. Ошибка при непопадании — `NoMatchingPatternError`.**

```ruby
data = { user: { name: "Алиса", roles: [:admin, :editor] } }

case data
in { user: { name:, roles: [first, *rest] } }
  puts "#{name}: первый #{first}, остальные #{rest}"
else
  puts "не подошло"
end
#=> "Алиса: первый admin, остальные [:editor]"

# массив
config = ["dev", 3000]
case config
in [env, port] if port > 1024
  puts "#{env} на порту #{port}"
in [env, Integer => port]
  puts "#{env}: порт #{port}"
end

# однострочный синтаксис — присваивание вправо
config => [env, port]     # сработает, свяжет env и port; иначе NoMatchingPatternError
puts env, port            # dev, 3000

# значение = (выражение in образец) — проверка без исключения, возвращает true/false
result = (42 in Integer)  # true

# деструктуризация с сохранением: Integer => n
{x: 5} in { x: Integer => n }  # true, при этом n = 5

# массив с подстановками: [a, *, b]
[1, 2, 3, 4] in [first, *mid, last]  # first=1, mid=[2, 3], last=4

# альтернативы через |
[1] in [Integer | String]   # true

# простое совпадение по значению — не подошло, вернёт false (без исключения)
{x: 1} in { x: 2 }          # false
```

## 22. Метапрограммирование

**Ruby умеет порождать методы и классы во время выполнения.**

```ruby
class Model
  %i[load save delete].each do |action|
    define_method(action) { "#{action} для #{self.class}" }
  end

  def method_missing(name, *args)
    if name.to_s.start_with?("find_by_")
      "поиск по #{name.to_s.sub("find_by_", "")}: #{args.first}"
    else
      super
    end
  end

  def respond_to_missing?(name, include_private = false)
    name.to_s.start_with?("find_by_") || super
  end
end

Model.new.load       # "load для Model"
Model.new.find_by_name("Ann")  # "поиск по name: Ann"
Model.new.new_method    # NoMethodError — super внутри method_missing пробрасывает дальше
```

**Динамическое создание классов и интроспекция:**

```ruby
klass = Class.new(String) do
  def shout = upcase + "!"
end

klass.new("hi").shout  # "HI!"

User.instance_methods(false)     # методы класса
User.new.singleton_methods       # методы-одиночки объекта

some_obj = Object.new
some_obj.define_singleton_method(:hello) { "hi" }  # метод только у одного объекта
some_obj.hello  # "hi"
```

**Миксины «на лету» (`Module.new`, `Class.new`), а также `define_method` с блоками.**

```ruby
mod = Module.new do
  def custom = "кастомный"
end

String.include(mod)
"x".custom  # "кастомный"
```

## 23. Ввод-вывод и файлы

### 23.1. Консольный ввод

```ruby
name = gets                 # строка с \n
name = gets.chomp           # без перевода строки
print "Имя: "
name = gets.chomp           # классический диалог
age = gets.to_i             # сразу в число

# аргументы командной строки
ARGV.each { |arg| puts arg }
first = ARGV[0]

# «here» ввод через STDIN
STDIN.each_line { |line| puts line.upcase }
```

### 23.2. Работа с файлами

```ruby
# чтение целиком
content = File.read("data.txt")

# построчно (без загрузки в память)
File.foreach("data.txt") { |line| puts line }

# массив строк
lines = File.readlines("data.txt", chomp: true)

# запись (перезаписывает)
File.write("out.txt", "привет\n")

# дописывание
File.open("out.txt", "a") { |f| f.puts "ещё строка" }

# блочная форма — файл закроется сам
File.open("data.txt", "r") do |f|
  f.each_line { |line| puts line.upcase }
end

# проверка существования и типа
File.exist?("data.txt")
File.directory?(".")
File.file?("data.txt")
File.size("data.txt")

# каталоги
Dir.mkdir("new_dir") rescue nil
Dir.glob("*.txt")   # список файлов по шаблону
Dir.pwd             # текущая директория
Dir.chdir("/tmp")

require "fileutils"
FileUtils.cp("a.txt", "b.txt")
FileUtils.mv("a.txt", "c.txt")
FileUtils.rm("b.txt")
FileUtils.mkdir_p("a/b/c")
```

### 23.3. JSON и сериализация

```ruby
require "json"
h = { name: "Алиса", tags: ["ruby", "ai"] }
json_str = JSON.generate(h)      # или h.to_json
JSON.parse(json_str, symbolize_names: true)  # обратно, с символами-ключами
File.write("data.json", JSON.pretty_generate(h))
```

## 24. Время, даты и стандартная библиотека

### 24.1. Time

```ruby
now = Time.now            # текущий момент
now.year; now.month; now.day
now.strftime("%d.%m.%Y %H:%M")  # "06.12.2026 18:21"
now.to_i                  # unix timestamp
Time.at(1700000000)       # из timestamp
Time.parse("2024-01-15")  # require "time"
now + 60 * 60             # на час позже
```

### 24.2. Date и DateTime (require "date")

```ruby
require "date"

Date.today       # #<Date ...>
Date.new(2024, 1, 15)
d = Date.today
d.monday?        # true/false
(Date.today - 7) # 7 дней назад
d.strftime("%Y-%m-%d")
d.next_month; d.prev_year
Date.parse("2024-05-01")
```

### 24.3. Random и вероятности

```ruby
rand             # Float от 0.0 до 1.0
rand(10)         # 0..9
rand(1..6)       # кубик
srand(42)        # фиксированный seed для воспроизводимости
[1, 2, 3].sample 2  # два случайных элемента
[1, 2, 3].shuffle      # перемешанный массив
```

### 24.4. Полезные модули stdlib

```ruby
require "set"        # множества
require "json"       # JSON
require "time"       # Time.parse
require "date"       # Date, DateTime
require "ostruct"    # OpenStruct
require "fileutils"  # файловые операции
require "bigdecimal" # точные деньги

# BigDecimal — деньги без ошибок округления
require "bigdecimal"
BigDecimal("0.1") + BigDecimal("0.2")  # 0.3 (а не 0.30000000000000004)
```

## 25. Новое и важное в Ruby 3.4

**Парсер Prism — по умолчанию.** Синтаксис Ruby 3.4 обрабатывает новый парсер Prism — быстрее и с более понятными сообщениями об ошибках.

**`it` — первый параметр блока.** Официальная фича, работает как `_1`:

```ruby
[1, 2, 3].map { it * 2 }  # [2, 4, 6]
```

**«Охлаждённые» строки (chilled strings).** Литералы строк в файлах без `# frozen_string_literal: true` ещё изменяемы, но мутация выдаёт предупреждение — к следующей мажорной версии строки-литералы станут замороженными:

```ruby
# frozen_string_literal: true
s = "hello"
s.frozen?  # true
```

**Дальше по мелочи:** улучшенный YJIT (компилятор байткода), быстрое преобразование строк, новые методы `String#append_as_bytes`, улучшения `Range#each`, деструктуризация через pattern matching быстрее и точнее.

## 26. Полезные приёмы

### 26.1. Безопасная работа с nil

```ruby
user = nil
user&.name        # nil вместо NoMethodError
user || "гость"   # значение по умолчанию
user&.name || "без имени"
(nil || "x")  # "x"

# tap — побочные эффекты в цепочках
[1, 2, 3].tap { |a| puts "получил #{a}" }.map { |x| x * 2 }

# then (yield_self) — преобразование в цепочке
"text".then { |s| s.upcase }.then { |s| s + "!" }  # "TEXT!"
```

### 26.2. Отладка

```ruby
x = 42
p x            # быстрый вывод
pp x           # красивый вывод структур
puts "x = #{x.inspect}"   # с inspect
binding        # доступ к текущему контексту (для отладчика и irb в коде)
```

### 26.3. Примеры однострочников

```ruby
# сумма всех чётных чисел до 100
(1..100).select(&:even?).sum     # 2550

# частотный словарь букв
"hello".chars.tally              # {"h"=>1, "e"=>1, "l"=>2, "o"=>1}

# группировка
words = %w[apple banana apricot]
words.group_by { |w| w[0] }      # {"a"=>["apple", "apricot"], "b"=>["banana"]}

# выборка без nil и пустых строк
[nil, "a", "", "b"].reject { |x| x.nil? || x.empty? }  # ["a", "b"]

# числа Фибоначчи через reduce
(1..10).reduce([0, 1]) { |(a, b), _| [b, a + b] }.first  # 55

# «транзакция» с гарантированным cleanup
File.open("tmp.txt", "w") { |f| f.puts "x" }  # файл закроется сам
```

### 26.4. Модуль Kernel — всегда доступные методы

```ruby
# puts, print, p, pp, gets, loop, raise, proc, lambda, rand, sleep, format
sleep(0.5)     # пауза
loop do        # бесконечный цикл с условием выхода внутри
  break if rand > 0.9
end
```

### 26.5. Стиль оформления кода (соглашения RuboCop)

```ruby
# 2 пробельные отступы, camelCase для классов/модулей, snake_case для методов/переменных,
# UP_CASE для констант; кавычки одинарные, если нет интерполяции;
# freeze для констант-литералов; map вместо collect; + избегайте верблюжьих локальных имён

class DataProcessor
  MAX_RETRIES = 3

  def process(items)
    items.filter_map { |it| it if valid?(it) }
  end

  private

  def valid?(item) = !item.nil?
end
```

---