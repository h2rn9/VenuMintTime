# Mint Time RedBlack 🇺🇦

**A Ukrainian digital watch face for Garmin Venu 3.**
**Український цифровий циферблат для Garmin Venu 3.**

`Monkey C` · `Connect IQ SDK 9.3.0` · `Venu 3` · `v2.3` · `Local data only`

[English](#english) · [Українська](#українська)

<p align="center">
  <img src="preview.png" alt="Mint Time RedBlack on Garmin Venu 3" width="340">
</p>

## English

Mint Time RedBlack combines a large, high-contrast digital clock, essential daily activity information and a Ukrainian-inspired design. The red-and-black fabric background and the stylized Ukrainian trident give the watch face its distinctive appearance, while mint accents highlight battery and step information.

The watch face is designed to work offline, without advertising, analytics, accounts or external services.

### Features

- Large 24-hour digital clock with automatic font fitting.
- Ukrainian weekday and date, with abbreviated month names and a two-digit year.
- Battery percentage and curved battery indicator: mint above 30%, amber from 16% to 30%, red at 15% or below.
- Latest valid heart rate measurement; `--` when no sufficiently recent measurement is available (maximum age: 5 minutes).
- Daily step count with thousands grouping and a daily step goal progress bar.
- Separate, horizontally centered Ukrainian trident emblem.
- Minimalist Always On Display (AOD): dimmed time only, alternating its vertical position each minute.
- Cached display data and local bitmap resources to avoid unnecessary repeated processing.
- No additional Connect IQ permissions or third-party runtime libraries in the reference project.

### Compatibility


| Item                   | Value                   |
| ---------------------- | ----------------------- |
| Target device          | Garmin Venu 3 (`venu3`) |
| Display                | AMOLED, 454 × 454 px   |
| Language               | Monkey C                |
| Connect IQ SDK         | 9.3.0                   |
| Minimum Connect IQ API | 5.0.0                   |
| Watch face language    | Ukrainian               |
| Source version         | 2.3                     |

Other Garmin models are not officially supported by this project. The layout uses coordinates specific to the Venu 3 display.

### Build from source (Windows 11)

1. Install Java 11 or later, [Visual Studio Code](https://code.visualstudio.com/), and the [Garmin Connect IQ SDK Manager](https://developer.garmin.com/connect-iq/sdk/).
2. Install Connect IQ SDK 9.3.0 and the Venu 3 device profile using SDK Manager.
3. Install the official [Monkey C extension](https://marketplace.visualstudio.com/items?itemName=garmin.monkey-c) in VS Code.
4. Clone or download this repository and open the project folder containing `manifest.xml` and `monkey.jungle`.
5. Open the command palette (`Ctrl+Shift+P`) and run `Monkey C: Verify Installation`.
6. Configure your own Garmin developer signing key. If needed, generate one using `Monkey C: Generate a Developer Key`. Never commit or share the private key.
7. Press `F5` and select Venu 3 to test the watch face in the simulator.
8. Run `Monkey C: Build for Device`, select Venu 3 and save the resulting `.prg` file.

See Garmin's [VS Code extension guide](https://developer.garmin.com/connect-iq/reference-guides/visual-studio-code-extension/) for further details.

### Install on the watch

1. Connect your Garmin Venu 3 to your computer using a USB data cable.
2. Copy the compiled `.prg` file into `GARMIN/APPS` on the watch.
3. Safely disconnect the device and select **Mint Time RedBlack** in the watch face menu.

For Connect IQ Store submission, use `Monkey C: Export Project` to create an `.iq` package instead of a `.prg` file. See [Garmin's submission guide](https://developer.garmin.com/connect-iq/submit-an-app/).

### Privacy and security

The watch face reads the time, date, battery level, daily steps, step goal and latest available heart rate through Garmin's local APIs for display on the watch. The reference implementation does not transmit these values to the developer or external servers, access GPS, include advertising or analytics, or persist a separate history of these measurements.

The application manifest declares no additional permissions or barrels. Garmin's operating system and Garmin Connect services remain subject to their own privacy policies. The source is available for inspection; this is not a claim of an independent security audit.

### Project layout

```text
.
├── source/
│   ├── MintTimeApp.mc
│   └── MintTimeView.mc
├── resources/
│   ├── drawables/
│   │   ├── drawables.xml
│   │   ├── background.png
│   │   ├── emblem.png
│   │   └── launcher.png
│   └── strings/
│       └── strings.xml
├── docs/
│   └── preview.png
├── manifest.xml
├── monkey.jungle
└── README.md
```

### Customization

The primary layout and color constants are in `source/MintTimeView.mc`. Replace `resources/drawables/background.png` to change the 454 × 454 background, or replace `emblem.png` to change the emblem. Version 2.3 uses a 78 × 108 px emblem, horizontally centered by the code, with its top edge at `EMBLEM_Y = 294`. If you change its size, check the result with five-digit step counts and the circular display boundary.

The background and emblem are omitted from the AOD rendering path. Keep AOD minimal and verify changes using Garmin's simulator and device tests.

## Українська

**Mint Time RedBlack** — цифровий циферблат для Garmin Venu 3, натхненний українським червоно-чорним прапором і тризубом. Поєднує великі контрастні цифри часу, українську локалізацію та найважливіші щоденні показники. Бірюзові акценти доповнюють червоно-чорне оформлення.

### Можливості

- Великий цифровий годинник у 24-годинному форматі з автоматичним підбором розміру шрифту.
- День тижня українською мовою, скорочена назва місяця та двозначний рік.
- Дуга та відсоток заряду батареї з автоматичною зміною кольору: бірюзовий понад 30%, жовтогарячий від 16% до 30%, червоний до 15% включно.
- Останнє коректне вимірювання пульсу давністю не більше 5 хвилин; за відсутності даних — `--`.
- Кількість кроків за поточну добу та індикатор виконання добової норми.
- Збільшений український тризуб між показниками пульсу та кроків.
- Енергоощадний режим Always On Display: лише приглушений час, вертикальне положення якого чергується щохвилини.
- Кешування даних і завантаження графічних ресурсів під час компонування інтерфейсу.
- Локальна робота без додаткових дозволів, реклами, аналітики та сторонніх бібліотек у вихідному проєкті.

### Системні вимоги та збирання

Цільова модель — Garmin Venu 3, AMOLED 454 × 454 пікселі. Проєкт написаний мовою Monkey C для Connect IQ SDK 9.3.0, мінімальний API — 5.0.0. Інші моделі потребують адаптації та окремого тестування.

1. Встановіть Java 11 або новішу, Visual Studio Code та [Garmin Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/).
2. Через SDK Manager встановіть SDK 9.3.0 та профіль Venu 3.
3. Встановіть офіційне розширення Monkey C у VS Code.
4. Завантажте репозиторій і відкрийте каталог із файлами `manifest.xml` та `monkey.jungle`.
5. Через `Ctrl+Shift+P` виконайте `Monkey C: Verify Installation` та налаштуйте власний ключ розробника.
6. Натисніть `F5` для тестування у симуляторі Venu 3.
7. Виконайте `Monkey C: Build for Device` та збережіть отриманий `.prg`.

### Встановлення

Підключіть годинник до ПК за допомогою USB-кабелю з підтримкою передавання даних. Скопіюйте `.prg` до каталогу `GARMIN/APPS`, безпечно від'єднайте пристрій та активуйте Mint Time RedBlack у меню циферблатів.

Для публікації в Connect IQ Store використовується команда `Monkey C: Export Project`, яка створює пакет `.iq`. Для оновлення власної опублікованої версії зберігайте її UUID та оригінальний ключ підпису.

### Конфіденційність

Час, дата, заряд батареї, кроки, добова норма та останнє доступне вимірювання пульсу обробляються локально для відображення на екрані. Циферблат не передає ці дані розробнику або зовнішнім серверам, не використовує GPS, рекламу чи аналітику та не створює власного сховища історії показників.

Маніфест вихідного проєкту не містить додаткових дозволів або залежностей Monkey Barrels. Сервіси Garmin та Garmin Connect мають власні політики конфіденційності. Вихідний код доступний для перевірки; незалежний аудит безпеки не заявляється.

### Налаштування дизайну

Основні параметри розташовані у `source/MintTimeView.mc`. Фон зберігається у `resources/drawables/background.png`, а герб — в окремому `emblem.png`. У версії 2.3 герб має розмір 78 × 108 пікселів, автоматично центрується по горизонталі та починається на координаті `EMBLEM_Y = 294`.

Змінюючи його розмір або положення, перевіряйте відображення п'ятизначної кількості кроків. У режимі AOD фон та герб не відображаються.

## Contributing / Участь у розвитку

Bug reports, suggestions and pull requests are welcome. When reporting an issue, include the watch model, firmware version, SDK version (if relevant) and steps to reproduce it. Avoid posting private health data or signing keys.

Пропозиції та повідомлення про помилки можна залишати в GitHub Issues. Вказуйте модель годинника, версію прошивки та кроки відтворення проблеми. Не публікуйте персональні медичні дані або приватні ключі.

## License and attribution / Ліцензія та права

This is an independent project, not affiliated with or endorsed by Garmin or any government institution. Garmin and Connect IQ are trademarks of their respective owners. The flag background and trident are stylized visual elements.

Source code and artwork may have different licensing terms. Before redistributing or reusing them, check the applicable license files and the rights to the graphical assets. No blanket permission for reuse is granted by this README.

Незалежний проєкт, який не є офіційною розробкою Garmin або державної установи. Права на код і графіку можуть регулюватися різними ліцензіями. Перед повторним використанням перевіряйте відповідні ліцензії та права на зображення.

---

<p align="center"><strong>Made with love for Ukraine. 🇺🇦<br>Зроблено з любов'ю до України.</strong></p>
