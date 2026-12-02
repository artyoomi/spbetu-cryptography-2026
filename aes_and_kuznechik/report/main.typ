#set text(lang: "ru")

// ---------- Settings ----------
#let university = [Санкт-Петербургский государственный электротехнический \
                   университет «ЛЭТИ» им. В.И. Ульянова (Ленина)]
#let lab-number = "3"        // e.g. "3"; none -> blank line to fill in
#let topic      = "Исследование шифров AES и Кузнечик"
#let student    = "Иванов Артём"
#let group      = "3381"
#let supervisor = "Племянников А.К., доцент каф. ИБ"
#let city-year  = "Санкт-Петербург " + str(datetime.today().year())
#let author     = student     // shown in the footer
#let title      = topic       // shown in the footer


#let main-color = rgb("#2b4c7e")   // Beamer "default blue"-ish
#let light-color = main-color.lighten(85%)

// Title bar geometry
#let bar-height = 1.6cm   // height of the slide title bar
#let bar-gap    = 0.6cm   // space between the title bar and the slide content
#let show-continued = true  // add "(продолжение)" on overflow slides

// ---------- Page & text ----------
#set page(
  paper: "presentation-16-9",
  margin: (x: 1.5cm, top: bar-height + bar-gap, bottom: 1.3cm),
  // Header: slide title bar. Taken from the "== Title" on this page,
  // or, if the page is a continuation, from the last title before it.
  header-ascent: bar-gap,
  header: context {
    let pg = here().page()
    let hs = query(heading.where(level: 2))
    let on-page = hs.filter(h => h.location().page() == pg)
    let (body, cont) = if on-page.len() > 0 {
      (on-page.first().body, false)
    } else {
      let before = hs.filter(h => h.location().page() < pg)
      if before.len() > 0 { (before.last().body, true) } else { (none, false) }
    }
    if body != none {
      pad(x: -1.5cm, block(
        width: 100%, height: bar-height, fill: main-color, inset: (x: 1.5cm),
        align(horizon, text(fill: white, size: 22pt, weight: "bold")[
          #body
          #if cont and show-continued {
            text(size: 16pt, weight: "regular")[(продолжение)]
          }
        ]),
      ))
    }
  },
  // Footer: author | title | slide counter (full-width Beamer-style bar)
  footer-descent: 0.5cm,
  footer: context {
    let current = counter(page).get().first()
    let total   = counter(page).final().first()
    set text(size: 12pt, fill: white)
    pad(x: -1.5cm, grid(
      columns: (1fr, 1fr, 1fr),
      block(fill: main-color, width: 100%, height: 0.8cm, inset: (x: 8pt),
        align(center + horizon, author)),
      block(fill: main-color.lighten(20%), width: 100%, height: 0.8cm, inset: (x: 8pt),
        align(center + horizon, title)),
      block(fill: main-color.darken(25%), width: 100%, height: 0.8cm, inset: (x: 12pt),
        align(right + horizon, text(weight: "bold", size: 14pt)[#current / #total])),
    ))
  },
)

#set text(font: "New Computer Modern", size: 18pt)   // LaTeX look
#show math.equation: set text(font: "New Computer Modern Math")
#set par(justify: false, leading: 0.7em)
#set list(marker: text(fill: main-color, sym.triangle.filled.r))
#set enum(numbering: n => text(fill: main-color, weight: "bold", str(n) + "."))

// Each "== Title" starts a new slide; the title bar itself is drawn in the
// page header, so it is repeated automatically when content overflows.
#show heading.where(level: 2): it => {
  pagebreak(weak: true)
  box()   // invisible anchor so the heading is located on the new page
}

// Beamer-style "block" environment
#let bblock(title: none, body) = block(
  width: 100%, radius: 4pt, clip: true, stroke: 0.5pt + main-color,
  stack(
    block(fill: main-color, width: 100%, inset: 8pt,
      text(fill: white, weight: "bold", title)),
    block(fill: light-color, width: 100%, inset: 10pt, body),
  ),
)

#let bblock-title(body) = align(center, block(
  width: 85%, fill: light-color, radius: 5pt, inset: 14pt,
  stroke: 0.8pt + main-color,
  text(size: 28pt, weight: "bold", fill: main-color, body),
))

// ---------- Title slide (LETI layout, Beamer style) ----------
// A blank line for signatures / numbers: text over it if given, else empty
#let blank(width, body: none) = box(
  width: width, stroke: (bottom: 0.8pt + black), outset: (bottom: 2pt),
  align(center, if body == none { h(0pt) } else { body }),
)

#page(margin: (x: 1.5cm, top: 0cm, bottom: 1.3cm))[
  #set par(leading: 0.5em)
  #v(0.8cm)
  #align(center, text(size: 17pt, university))

  #v(1fr)
  #align(center)[Лабораторная № #blank(1.8cm, body: lab-number)]
  #v(0.2em)
  #bblock-title(topic)
  #v(1fr)

  #pad(left: 3.5cm)[
    Студент: #blank(5.5cm) #text(fill: main-color, weight: "bold", student),
    группа #text(fill: main-color, weight: "bold", group)
    #v(0.6em)
    Руководитель: #blank(4.5cm) #supervisor
  ]
  #v(0.6em)
  #align(center, text(size: 14pt, city-year))
  #v(0.2cm)
]

// ============================================================
//  Slides: every "== Title" starts a new slide
// ============================================================

== Цели и задачи
Цель: изучение и практическое исследование симметричных блочных шифров AES и Кузнечик.

Задачи:
+  Изучить преобразования AES по шаблонной схеме AES Visualisation из CrypTool 2 .  В отчете представить основные характеристики и преобразования  алгоритма зашифрования AES  с примерами скриншотов из демоприложения.
+ Провести исследование криптостойкости AES-128 в режиме CBC с учетом рекомендаций  Методического пособия (Задание на с. 28 , п.п.1-4). В отчете представить график зависимости времени взлома от количества известных байт ключа. Выполнить атаку повторно при максимальном количестве известных байт ключа, варьируя количество  процессорных ядер и фиксируя время взлома. В отчете представить столбчатую диаграмму зависимости времени взлома от количеств процессорных ядер.
+ Изучить действия нарушителя при атаке предсказанием дополнения на режим CBC шифра  AES с учетом рекомендаций Методического пособия (Задание на с. 30 , п.п.1-5 ). В отчете представить инфографику расшифровки в режиме CBC и действия нарушителя в атаке на этот режим.
+ Изучить раундовые преобразования   шифра Кузнечик, используя лекционный материал и статью https://habr.com/ru/articles/459004/. В отчете представить основные характеристики и преобразования  алгоритма зашифрования Кузнечик. Разработать алгоритм и программу упрощенного  преобразования  шифра Кузнечик  для своего варианта ( если вариант № 2, №3 или №4). В отчете представить блок -схему алгоритма  и код программы. Продемонстрировать работоспособность программы.
+ Изучить алгоритм развертывания ключа шифра Кузнечик. Выполнить расчет значения итерационного ключа   в алгоритме развертывания секретного ключа  и результат сравнить с эталоном  из статьи https://habr.com/ru/articles/459004.  В  качестве  материала для итерационного ключа выбрать  константу N+2, где N - две последние цифры в номере студенческого  билета. В отчете  представить фото черновика ручных расчетов итерационного ключа, либо продемонстрировать программу  рачетёта.

== AES
#grid(
  columns: (1fr, 1fr),   // two equal columns
  gutter: 1cm,           // space between the images
  [
    - Блок: 16 байт;
    - Ключ: 16, 24 или 32 байта;
    - Структура: SP-сеть;
    - Количество раундов: 10, 12 или 14 в зависимости от длины ключа.
  ],
  figure(
    image("images/aes.drawio.png", height: 70%),
    caption: [Блок-схема алгоритма зашифрования AES.]
  )
)

== AES (CrypTool 2 AES Visualization Key Schedule)
#figure(
  image("images/image (1).png", width: 96%),
)

#figure(
  image("images/image (3).png", width: 100%),
)

#figure(
  image("images/image (5).png", width: 100%),
)

#figure(
  image("images/image (6).png", width: 100%),
)

#figure(
  image("images/image (7).png", width: 100%),
)

#figure(
  image("images/image (8).png", width: 100%),
)

#figure(
  image("images/image (9).png", width: 100%),
)

#figure(
  image("images/image (10).png", width: 100%),
)

#figure(
  image("images/image (11).png", width: 100%),
)

#figure(
  image("images/image (12).png", width: 100%),
)

#figure(
  image("images/image (13).png", width: 100%),
)

#figure(
  image("images/image (14).png", width: 100%),
)

#figure(
  image("images/image (15).png", width: 100%),
)

#figure(
  image("images/image (16).png", width: 100%),
)

#figure(
  image("images/image (17).png", width: 100%),
)

#figure(
  image("images/image (18).png", width: 100%),
)

== AES (CrypTool 2 AES Visualization Round 1)

#figure(
  image("images/image (20).png", width: 96%),
)

#figure(
  image("images/image (21).png", width: 100%),
)
#figure(
  image("images/image (22).png", width: 100%),
)
#figure(
  image("images/image (24).png", width: 100%),
)
#figure(
  image("images/image (25).png", width: 100%),
)
#figure(
  image("images/image (26).png", width: 100%),
)
#figure(
  image("images/image (27).png", width: 100%),
)
#figure(
  image("images/image (28).png", width: 100%),
)
#figure(
  image("images/image (29).png", width: 100%),
)
#figure(
  image("images/image (30).png", width: 100%),
)
#figure(
  image("images/image (31).png", width: 100%),
)
#figure(
  image("images/image (33).png", width: 100%),
)
#figure(
  image("images/image (34).png", width: 100%),
)
#figure(
  image("images/image (32).png", width: 100%),
)

== AES-CBC brute force
#figure(
  image("images/bars.png"),
  caption: [
    Тенденция роста времени в зависимости от количества неизвестных байт ключа в виде столбчатой диаграммы.
  ]
)

#figure(
  image("images/trend.png", height: 9cm),
  caption: [
    Тенденция роста времени в зависимости от количества неизвестных байт ключа в виде графика.
  ]
)

Видно, что увеличение количества вычислительных ядер линейно влияет на время перебора линейно, что сходится с теорией.

== AES-CBC (атака предсказанием дополнения)

#figure(
  image("images/padding_oracle.drawio.png", height: 11cm),
)

== Алгоритм зашифрования Кузнечик
#grid(
  columns: (1fr, 1fr),
  gutter: 1cm,
  [
    - Блок: 16 байт;
    - Ключ: 32 байта;
    - Структура: SP-сеть;
    - Количество раундов: 10;
    - Раундовые ключи генерируются с помощью сети Фейстеля.
  ],
  figure(
    image("images/image (2).png", height: 64%),
    caption: [Инфографика алгоритма зашифрования AES.]
  )
)

== Упрощенное преобразование шифра Кузнечик
Программа упрощённого преобразования шифра Кузнечик написана на языке программирования C.

Пример работы:
```
$ ./s_boxes
ABCD
Input:  AB CD
Output: 0B 0D
```

#figure(
  image("images/joy_grasshopper.drawio.png"),
  caption: [Упрощённый шифр.],
)

== Упрощенное преобразование шифра Кузнечик

```C
static const uint8_t s_box[S_BOX_H][S_BOX_W] = {
	{ 0x0, 0x1, 0x2, 0x3 },
	{ 0x4, 0x5, 0x6, 0x7 },
	{ 0x8, 0x9, 0xA, 0xB },
	{ 0xC, 0xD, 0xE, 0xF }
};

static int transform(uint8_t *buffer, size_t buffer_size)
{
	size_t i = 0, j = 0;
	for (size_t k = 0; k < buffer_size; ++k) {
		i = (buffer[k] & 0b11000000) >> 6;
		j = (buffer[k] & 0b00000011);
		buffer[k] = s_box[i][j];
	}
	return 0;
}
```

== Нахождение раундовой константы 14 (пример)
```
$./s_boxes round_const
0E000000000000000000000000000000
Input:  0E 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
Output: 0E D4 34 AC E0 A9 29 A0 9F 89 76 4D F9 C1 13 51
```

== Нахождение раундовой константы 14 (`gf_mul`)
```C
uint8_t gf_mul(uint8_t a, uint8_t b)
{
	const size_t byte_bits = 8;
	const size_t max_degree = 14;
	uint16_t product = 0;
	for (int i = 0; i < byte_bits; ++i) {
		if ((b & (1U << i)) != 0) {
			product ^= (uint16_t)a << i;
		}
	}
	for (int degree = max_degree; degree >= byte_bits; --degree) {
		if ((product & (1U << degree)) != 0) {
			product ^= 0x1C3U << (degree - byte_bits);
		}
	}
	return (uint8_t)product;
}
```

== Нахождение раундовой константы 14 (`round_const`)
```C
static int round_const(uint8_t *buffer, size_t buffer_size)
{
	static uint8_t coefs[] = {
		0x01, 0x94, 0x20, 0x85, 0x10, 0xC2, 0xC0, 0x01,
		0xFB, 0x01, 0xC0, 0xC2, 0x10, 0x85, 0x20, 0x94,
	};
	for (size_t i = 0; i < buffer_size; ++i) {
		uint8_t sum = 0;
		for (size_t j = 0; j < buffer_size; ++j) {
			sum ^= gf_mul(buffer[j], coefs[j]);
		}
		cycle_shift(buffer, buffer_size, -1);
		buffer[buffer_size - 1] = sum;
	}
	return 0;
}
```

== Заключение
+  Рассмотрены основные характеристики и раундовые преобразования AES (SP-сеть, 10/12/14 раундов) с использованием демонстрационной схемы AES Visualization в CrypTool 2.
+  Проведено исследование криптостойкости AES-128 в режиме CBC. Подтверждено, что рост числа ядер примерно линейно сокращает время перебора.
+  Изучены действия нарушителя при атаке предсказанием дополнения (Padding Oracle) на режим CBC шифра AES; составлена инфографика расшифровки и действий атакующего.
+  Рассмотрены раундовые преобразования шифра Кузнечик (SP-сеть, 10 раундов, ключ 32 байта). Разработаны алгоритм и программа упрощённого преобразования шифра, продемонстрирована их работоспособность.
+  Изучен алгоритм развертывания ключа шифра Кузнечик. Выполнен расчёт итерационного ключа с константой 14; полученное значение `0E D4 34 AC E0 A9 29 A0 9F 89 76 4D F9 C1 13 51` совпало с эталоном из статьи.
