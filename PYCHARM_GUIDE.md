# 🚀 Разработка TeamFlow Mobile в PyCharm

## Да, можно! PyCharm отлично подходит для Flutter разработки

PyCharm Professional и PyCharm Community Edition поддерживают разработку на Flutter через плагины.

---

## Шаг 1: Установка Flutter SDK

### Windows:

1. **Скачайте Flutter SDK:**
   - Перейдите: https://docs.flutter.dev/get-started/install/windows
   - Скачайте flutter_windows_3.x.x-stable.zip
   - Распакуйте в `C:\src\flutter`

2. **Добавьте в PATH:**
   - Откройте "Системные переменные" → "Переменные среды"
   - В "Path" добавьте: `C:\src\flutter\bin`

3. **Проверьте установку:**
   ```cmd
   flutter doctor
   ```

### macOS:

```bash
# Через Homebrew (рекомендуется)
brew install flutter

# Проверка
flutter doctor
```

### Linux:

```bash
# Через snap
sudo snap install flutter --classic

# Проверка
flutter doctor
```

---

## Шаг 2: Установка Android Studio (для Android SDK)

Даже если вы используете PyCharm, Android Studio нужен для Android SDK:

1. Скачайте: https://developer.android.com/studio
2. Установите Android Studio
3. Запустите и установите Android SDK через SDK Manager

**Путь к SDK (запомните его):**
- Windows: `C:\Users\YourName\AppData\Local\Android\Sdk`
- macOS: `~/Library/Android/sdk`
- Linux: `~/Android/Sdk`

---

## Шаг 3: Настройка PyCharm

### 3.1 Установка плагинов Flutter и Dart

1. Откройте PyCharm
2. `File` → `Settings` (или `Ctrl+Alt+S`)
3. `Plugins` → вкладка `Marketplace`
4. Найдите и установите:
   - **Flutter** (это автоматически установит и Dart плагин)
5. Нажмите `Apply` и `OK`
6. **Перезапустите PyCharm**

### 3.2 Настройка Flutter SDK в PyCharm

1. `File` → `Settings` → `Languages & Frameworks` → `Flutter`
2. Укажите путь к Flutter SDK:
   - Windows: `C:\src\flutter`
   - macOS/Linux: `/usr/local/flutter` или где вы установили

3. PyCharm автоматически найдёт Dart SDK внутри Flutter

---

## Шаг 4: Открытие проекта TeamFlow в PyCharm

### Вариант A: Создать новый Flutter проект и скопировать файлы

1. **Создайте новый Flutter проект:**
   - `File` → `New` → `Project`
   - Выберите `Flutter`
   - Project name: `teamflow_mobile`
   - Flutter SDK path: укажите путь к Flutter
   - Нажмите `Create`

2. **Скопируйте файлы из архива:**
   - Распакуйте `TeamFlow_Mobile_App.tar.gz`
   - Замените файлы в новом проекте:
     - `lib/` → скопируйте всю папку
     - `pubspec.yaml` → замените файл
     - `FlaskApi_Mobile.py` → скопируйте в корень

3. **Установите зависимости:**
   ```bash
   flutter pub get
   ```
   Или в PyCharm: правый клик на `pubspec.yaml` → `Flutter` → `Flutter Pub Get`

### Вариант B: Открыть существующий проект

1. `File` → `Open`
2. Выберите папку `teamflow_mobile` (после распаковки архива)
3. PyCharm автоматически определит Flutter проект
4. Нажмите `Get Dependencies` если появится уведомление

---

## Шаг 5: Настройка эмулятора/устройства

### Настройка Android эмулятора:

1. Откройте Android Studio
2. `Tools` → `Device Manager` (или AVD Manager)
3. `Create Virtual Device`
4. Выберите устройство (например, Pixel 5)
5. Выберите системный образ (например, Android 13)
6. Нажмите `Finish`

### В PyCharm:

1. В правом верхнем углу увидите выпадающий список устройств
2. Запустите эмулятор через этот список
3. Или запустите вручную: `flutter emulators --launch <emulator_id>`

---

## Шаг 6: Настройка API URL

1. В PyCharm откройте: `lib/services/api_service.dart`
2. Измените `baseUrl`:

```dart
class ApiService {
  // Для локальной разработки (Android эмулятор)
  static const String baseUrl = 'http://10.0.2.2:5000';
  
  // Для iOS симулятора
  // static const String baseUrl = 'http://localhost:5000';
  
  // Для реального устройства (укажите IP вашего компьютера)
  // static const String baseUrl = 'http://192.168.1.100:5000';
  
  // Для production
  // static const String baseUrl = 'https://your-app.onrender.com';
}
```

**Как узнать IP вашего компьютера:**
- Windows: `ipconfig` (Wireless LAN adapter IPv4 Address)
- macOS/Linux: `ifconfig` (inet адрес)

---

## Шаг 7: Запуск Flask бэкенда

### В PyCharm (в том же проекте):

1. Откройте `FlaskApi_Mobile.py`
2. Установите зависимости:
   ```bash
   pip install flask flask-cors psycopg2-binary python-dotenv
   ```

3. Создайте `.env` файл в корне проекта:
   ```env
   DB_HOST=localhost
   DB_USER=postgres
   DB_PASSWORD=your_password
   DB_PORT=5432
   DB_NAME=teamflow
   SECRET_KEY=your-secret-key
   ```

4. Запустите Flask:
   - Правый клик на `FlaskApi_Mobile.py` → `Run 'FlaskApi_Mobile'`
   - Или через терминал: `python FlaskApi_Mobile.py`

5. Проверьте что работает: http://localhost:5000/api/tasks

---

## Шаг 8: Запуск Flutter приложения

### Через PyCharm UI:

1. Убедитесь что эмулятор/устройство запущено (видно в списке устройств)
2. Откройте `lib/main.dart`
3. Нажмите зелёную кнопку ▶️ (Run) в правом верхнем углу
4. Или нажмите `Shift+F10`

### Через терминал в PyCharm:

```bash
# Просмотр доступных устройств
flutter devices

# Запуск
flutter run

# Запуск с hot-reload (автоматическая перезагрузка при изменениях)
flutter run --hot
```

---

## Шаг 9: Работа с кодом в PyCharm

### Полезные функции:

1. **Hot Reload:**
   - После изменения кода нажмите `Ctrl+S` (сохранить)
   - В терминале с запущенным приложением нажмите `r`
   - Или кнопка ⚡ в PyCharm

2. **Автодополнение:**
   - PyCharm предложит методы и свойства
   - `Ctrl+Space` для вызова подсказок

3. **Рефакторинг:**
   - `Shift+F6` - переименовать
   - `Ctrl+Alt+M` - извлечь метод
   - `Alt+Enter` - быстрые исправления

4. **Навигация:**
   - `Ctrl+Click` - перейти к определению
   - `Ctrl+B` - перейти к декларации
   - `Alt+F7` - найти использования

5. **Дебаггинг:**
   - Поставьте breakpoint (клик на номер строки)
   - Запустите в режиме отладки: `Shift+F9`
   - Или кнопка 🐛 (Debug)

### Полезные команды Flutter:

```bash
# Очистка проекта
flutter clean

# Обновление зависимостей
flutter pub get

# Обновление всех пакетов
flutter pub upgrade

# Анализ кода
flutter analyze

# Форматирование кода
flutter format lib/

# Просмотр логов
flutter logs
```

---

## Шаг 10: Сборка APK в PyCharm

### Через терминал:

```bash
# Debug APK (для тестирования)
flutter build apk --debug

# Release APK (для установки на телефоны)
flutter build apk --release

# APK будет здесь:
# build/app/outputs/flutter-apk/app-release.apk
```

### Через PyCharm:

1. `Build` → `Flutter` → `Build APK`
2. Или настройте Run Configuration:
   - `Run` → `Edit Configurations`
   - `+` → `Flutter`
   - Name: `Build APK`
   - Additional arguments: `build apk --release`

---

## Структура проекта в PyCharm

```
teamflow_mobile/
├── lib/                    # Dart код
│   ├── main.dart          # Главный файл (точка входа)
│   ├── models/            # Модели данных
│   │   ├── user.dart
│   │   └── task.dart
│   ├── services/          # Бизнес-логика
│   │   ├── api_service.dart
│   │   ├── auth_provider.dart
│   │   └── task_provider.dart
│   ├── screens/           # Экраны UI
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── tasks_screen.dart
│   │   └── create_task_screen.dart
│   └── widgets/           # Переиспользуемые компоненты
│
├── android/               # Android конфигурация
├── ios/                   # iOS конфигурация
├── pubspec.yaml          # Зависимости проекта
├── FlaskApi_Mobile.py    # Flask бэкенд
├── .env                  # Переменные окружения
└── README.md             # Документация
```

---

## Настройка Run Configurations в PyCharm

### Для Flutter приложения:

1. `Run` → `Edit Configurations...`
2. `+` → `Flutter`
3. Настройки:
   - **Name:** `TeamFlow Mobile`
   - **Dart entrypoint:** `lib/main.dart`
   - **Build flavor:** (оставьте пустым)
   - **Additional arguments:** (оставьте пустым или `--hot`)

### Для Flask бэкенда:

1. `Run` → `Edit Configurations...`
2. `+` → `Python`
3. Настройки:
   - **Name:** `Flask Backend`
   - **Script path:** путь к `FlaskApi_Mobile.py`
   - **Environment variables:** добавьте переменные из `.env`

Теперь можно запускать обе части одновременно!

---

## Отладка в PyCharm

### Flutter приложение:

1. Откройте файл, например `lib/screens/tasks_screen.dart`
2. Поставьте breakpoint (клик слева от номера строки)
3. Запустите в режиме Debug: `Shift+F9` или 🐛
4. Когда выполнение остановится:
   - Смотрите переменные в панели `Variables`
   - Выполняйте код построчно: `F8`
   - Заходите в функции: `F7`

### Flask бэкенд:

1. Откройте `FlaskApi_Mobile.py`
2. Поставьте breakpoint в endpoint'е
3. Запустите в режиме Debug
4. Сделайте запрос из мобильного приложения
5. Отладчик остановится на breakpoint

---

## Горячие клавиши PyCharm для Flutter

| Действие | Комбинация |
|----------|------------|
| Запуск приложения | `Shift+F10` |
| Отладка | `Shift+F9` |
| Hot Reload | `Ctrl+\` или `r` в терминале |
| Hot Restart | `Ctrl+Shift+\` или `R` в терминале |
| Остановка | `Ctrl+F2` |
| Найти | `Ctrl+F` |
| Заменить | `Ctrl+R` |
| Перейти к файлу | `Ctrl+Shift+N` |
| Перейти к классу | `Ctrl+N` |
| Форматировать код | `Ctrl+Alt+L` |
| Оптимизировать импорты | `Ctrl+Alt+O` |
| Комментарий | `Ctrl+/` |
| Дублировать строку | `Ctrl+D` |
| Удалить строку | `Ctrl+Y` |

---

## Решение проблем

### Проблема 1: PyCharm не видит Flutter SDK

**Решение:**
1. `File` → `Settings` → `Languages & Frameworks` → `Flutter`
2. Нажмите `...` и укажите путь к Flutter SDK
3. Нажмите `Apply`
4. Перезапустите PyCharm

### Проблема 2: "Dart SDK is not configured"

**Решение:**
- Flutter SDK включает Dart SDK
- `File` → `Settings` → `Languages & Frameworks` → `Dart`
- Включите "Enable Dart support"
- Путь к Dart SDK: `<flutter-sdk>/bin/cache/dart-sdk`

### Проблема 3: Не видны устройства

**Решение:**
```bash
# Проверка
flutter doctor

# Если нет Android SDK
flutter doctor --android-licenses

# Перезапуск ADB
adb kill-server
adb start-server
```

### Проблема 4: "Unable to connect to API"

**Решение:**
1. Убедитесь что Flask запущен: http://localhost:5000/api/tasks
2. Для Android эмулятора используйте `10.0.2.2` вместо `localhost`
3. Для реального устройства используйте IP компьютера в локальной сети

### Проблема 5: Ошибки при `flutter pub get`

**Решение:**
```bash
flutter clean
flutter pub get
```

---

## Полезные плагины для PyCharm

Дополнительные плагины для улучшения разработки:

1. **Flutter** (обязательно) - основной плагин
2. **Dart** (устанавливается автоматически с Flutter)
3. **.ignore** - для работы с .gitignore
4. **Rainbow Brackets** - цветные скобки
5. **Material Theme UI** - красивая тема

Установка: `File` → `Settings` → `Plugins` → `Marketplace`

---

## Продуктивность в PyCharm

### Live Templates (сниппеты):

1. `File` → `Settings` → `Editor` → `Live Templates`
2. Добавьте свои сниппеты для Flutter

Например, для StatelessWidget:
```
stless → создаст базовую структуру StatelessWidget
stful → создаст базовую структуру StatefulWidget
```

### TODO комментарии:

```dart
// TODO: Добавить валидацию
// FIXME: Исправить баг с дедлайном
```

PyCharm покажет их в панели TODO: `View` → `Tool Windows` → `TODO`

---

## Заключение

PyCharm - отличный выбор для Flutter разработки, особенно если вы уже знакомы с IntelliJ-based IDE!

**Преимущества PyCharm для Flutter:**
✅ Мощный редактор кода
✅ Интегрированная отладка
✅ Поддержка Dart и Flutter
✅ Git интеграция
✅ Терминал встроен
✅ Один IDE для Flutter и Flask!

**Workflow:**
1. Откройте проект в PyCharm
2. Запустите Flask бэкенд
3. Запустите Flutter приложение
4. Пишите код, используйте Hot Reload
5. Отлаживайте при необходимости
6. Соберите APK когда готово

Удачи в разработке! 🚀
