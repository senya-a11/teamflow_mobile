# 🚀 Запуск TeamFlow Mobile в Android Studio

## ✅ У вас уже установлено:
- Flutter SDK
- Android Studio

Отлично! Теперь пошагово запустим приложение.

---

## Шаг 1: Проверка установки Flutter

Откройте терминал (Command Prompt на Windows, Terminal на macOS/Linux) и выполните:

```bash
flutter doctor
```

**Должно быть примерно так:**
```
Doctor summary (to see all details, run flutter doctor -v):
[✓] Flutter (Channel stable, 3.x.x)
[✓] Android toolchain - develop for Android devices (Android SDK version 33.0.0)
[✓] Android Studio (version 2023.x)
[✓] Connected device (1 available)
[✓] Network resources
```

**Если есть ошибки:**
- ❌ Android licenses → выполните: `flutter doctor --android-licenses` и нажимайте `y`
- ❌ Android Studio plugin → установим в следующем шаге

---

## Шаг 2: Установка плагинов Flutter в Android Studio

1. **Откройте Android Studio**

2. **Перейдите в настройки:**
   - Windows/Linux: `File` → `Settings`
   - macOS: `Android Studio` → `Preferences`

3. **Установите плагины:**
   - В левом меню: `Plugins`
   - Вкладка: `Marketplace`
   - В поиске введите: `Flutter`
   - Нажмите `Install` на плагине **Flutter** (это автоматически установит и Dart)
   - Нажмите `Apply`
   - Нажмите `OK`

4. **Перезапустите Android Studio**

---

## Шаг 3: Распаковка и открытие проекта

### 3.1 Распакуйте архив

**Windows:**
```cmd
# Скачайте WinRAR или 7-Zip если ещё нет
# Правый клик на TeamFlow_Mobile_App.tar.gz → Extract Here
# Или через командную строку (если установлен tar):
tar -xzf TeamFlow_Mobile_App.tar.gz
```

**macOS/Linux:**
```bash
tar -xzf TeamFlow_Mobile_App.tar.gz
```

У вас появится папка `teamflow_mobile`

### 3.2 Откройте проект в Android Studio

1. **Запустите Android Studio**

2. **Откройте проект:**
   - Если видите Welcome screen: нажмите `Open`
   - Если уже в проекте: `File` → `Open`

3. **Выберите папку:**
   - Перейдите в папку `teamflow_mobile`
   - Выберите её (не заходите внутрь!)
   - Нажмите `OK` или `Open`

4. **Подождите индексации:**
   - Android Studio проанализирует проект (внизу покажется прогресс)
   - Это займёт 1-2 минуты при первом открытии

5. **Установите зависимости:**
   - Вверху экрана может появиться баннер: "Packages get has not been run"
   - Нажмите `Get dependencies` или `Pub get`
   - Или откройте терминал в Android Studio и выполните:
     ```bash
     flutter pub get
     ```

---

## Шаг 4: Создание виртуального устройства (эмулятора)

### 4.1 Откройте Device Manager

В Android Studio:
- Вверху справа найдите иконку 📱 `Device Manager`
- Или `Tools` → `Device Manager`

### 4.2 Создайте виртуальное устройство

1. Нажмите `Create Device` (или `+` если уже есть устройства)

2. **Выберите устройство:**
   - Категория: `Phone`
   - Выберите: `Pixel 5` или `Pixel 6`
   - Нажмите `Next`

3. **Выберите системный образ:**
   - Вкладка: `Recommended`
   - Выберите последнюю версию Android (например, `Tiramisu` / API 33)
   - Если рядом есть кнопка `Download` - нажмите и дождитесь загрузки
   - Нажмите `Next`

4. **Настройте эмулятор:**
   - AVD Name: `Pixel_5_API_33` (или оставьте по умолчанию)
   - Startup orientation: `Portrait`
   - Нажмите `Finish`

### 4.3 Запустите эмулятор

- В Device Manager нажмите ▶️ (треугольник) рядом с созданным устройством
- Эмулятор запустится в новом окне (подождите 1-2 минуты)
- Когда увидите Android домашний экран - готово!

---

## Шаг 5: Настройка API (важно!)

### 5.1 Откройте файл конфигурации API

В Android Studio:
1. В левой панели `Project` найдите: `lib` → `services` → `api_service.dart`
2. Двойной клик для открытия

### 5.2 Измените URL бэкенда

Найдите строку (примерно линия 11-12):

```dart
static const String baseUrl = 'YOUR_BACKEND_URL_HERE';
```

**Измените на:**

```dart
// Для локальной разработки (если Flask на вашем компьютере)
static const String baseUrl = 'http://10.0.2.2:5000';

// 10.0.2.2 - это специальный IP для доступа к localhost с эмулятора
```

**Другие варианты:**

```dart
// Если используете реальный телефон (узнайте IP компьютера: ipconfig)
static const String baseUrl = 'http://192.168.1.100:5000';

// Если Flask развёрнут на Render или другом хостинге
static const String baseUrl = 'https://your-app.onrender.com';
```

### 5.3 Сохраните файл

`Ctrl+S` или `Cmd+S`

---

## Шаг 6: Подготовка Flask бэкенда

### 6.1 Установите зависимости Python

Откройте терминал (можно прямо в Android Studio: `View` → `Tool Windows` → `Terminal`):

```bash
pip install flask flask-cors psycopg2-binary python-dotenv werkzeug
```

### 6.2 Создайте .env файл

В корне проекта `teamflow_mobile` создайте файл `.env`:

```env
# Локальная база данных PostgreSQL
DB_HOST=localhost
DB_USER=postgres
DB_PASSWORD=your_password
DB_PORT=5432
DB_NAME=teamflow

# Или используйте DATABASE_URL для облачной БД
# DATABASE_URL=postgresql://user:password@host:5432/dbname

SECRET_KEY=super-secret-key-change-this
```

**Замените** `your_password` на ваш реальный пароль PostgreSQL!

### 6.3 Проверьте базу данных

Убедитесь что PostgreSQL запущен и база данных создана:

```bash
# Windows (в PowerShell или CMD)
psql -U postgres

# В psql выполните:
CREATE DATABASE teamflow;
\c teamflow

# Создайте таблицы (скопируйте из INTEGRATION_GUIDE.md)
```

**Или используйте готовую БД** от веб-приложения - приложение работает с той же базой!

### 6.4 Запустите Flask сервер

```bash
# В терминале в папке teamflow_mobile
python FlaskApi_Mobile.py
```

**Должно появиться:**
```
 * Running on http://127.0.0.1:5000
 * Running on http://0.0.0.0:5000
```

**Проверьте что работает:**
Откройте в браузере: http://localhost:5000/api/tasks

Должен показать `[]` (пустой массив) или список задач.

---

## Шаг 7: Запуск Flutter приложения

### 7.1 Проверьте что эмулятор запущен

Вверху в Android Studio в выпадающем списке должно быть видно:
```
Pixel 5 API 33 (mobile)
```

Если не видно - запустите эмулятор из Device Manager.

### 7.2 Откройте main.dart

В левой панели: `lib` → `main.dart`

### 7.3 Запустите приложение

**Способ 1: Через кнопку Run**
- Вверху справа найдите зелёную кнопку ▶️ `Run`
- Нажмите её
- Или нажмите `Shift+F10`

**Способ 2: Через терминал**
```bash
flutter run
```

### 7.4 Дождитесь сборки

Первый запуск займёт 2-5 минут (Gradle скачает зависимости).

**В терминале увидите:**
```
Launching lib/main.dart on Pixel 5 API 33 in debug mode...
Running Gradle task 'assembleDebug'...
✓ Built build/app/outputs/flutter-apk/app-debug.apk.
Installing build/app/outputs/flutter-apk/app.apk...
```

### 7.5 Готово! 🎉

Приложение откроется на эмуляторе!

Вы увидите экран входа TeamFlow:
- Логотип
- Поля ввода имени и пароля
- Кнопка "Войти"
- Ссылка "Зарегистрироваться"

---

## Шаг 8: Тестирование приложения

### 8.1 Создайте тестового пользователя

1. В приложении нажмите "Зарегистрироваться"
2. Заполните:
   - **Имя пользователя:** `admin`
   - **Пароль:** `admin123`
   - **Роль:** выберите `Руководитель (Team Leader)`
3. Нажмите "Зарегистрироваться"
4. Вернитесь назад и войдите с этими данными

### 8.2 Создайте задачу

1. После входа вы окажетесь на экране "Задачи"
2. Внизу справа кнопка "Новая задача" (если вы Team Leader)
3. Заполните:
   - **Название:** `Тестовая задача`
   - **Описание:** `Проверка работы приложения`
   - **Исполнитель:** (выберите из списка если есть crew пользователи)
   - **Дедлайн:** выберите дату и время
4. Нажмите "Создать задачу"

### 8.3 Просмотр задач

- Свайпните вниз для обновления (Pull to refresh)
- Переключайтесь между вкладками: Все / Активные / Выполненные
- Нажмите на задачу для просмотра деталей

---

## Полезные функции Android Studio

### Hot Reload (быстрая перезагрузка)

Измените код (например, текст на кнопке) и:
- Нажмите кнопку ⚡ `Hot Reload` вверху
- Или в терминале нажмите `r`
- Изменения применятся мгновенно без перезапуска!

### Hot Restart (полная перезагрузка)

- Кнопка 🔄 `Hot Restart` вверху
- Или в терминале нажмите `R` (большая)

### Отладка

1. Поставьте точку остановки (breakpoint):
   - Кликните слева от номера строки
   - Появится красный кружок
2. Нажмите 🐛 `Debug` вместо `Run`
3. Когда код дойдёт до breakpoint - выполнение остановится
4. Смотрите значения переменных в панели Debug

### Логи

В нижней панели Android Studio выберите вкладку `Run` или `Logcat`:
- Увидите все print() и ошибки
- Можно фильтровать по уровню: Info, Debug, Error

### Форматирование кода

- `Ctrl+Alt+L` (Windows/Linux)
- `Cmd+Option+L` (macOS)

---

## Структура проекта в Android Studio

```
teamflow_mobile/
├── android/              # Конфигурация Android
├── ios/                  # Конфигурация iOS
├── lib/                  # ⭐ ВАШ КОД ЗДЕСЬ
│   ├── main.dart        # Точка входа
│   ├── models/          # Модели данных
│   ├── services/        # API и бизнес-логика
│   ├── screens/         # Экраны приложения
│   └── widgets/         # UI компоненты
├── test/                 # Тесты
├── pubspec.yaml         # Зависимости (как package.json)
├── FlaskApi_Mobile.py   # Flask бэкенд
├── .env                 # Переменные окружения
└── README.md
```

**Всю работу делаете в папке `lib/`!**

---

## Решение проблем

### ❌ Проблема: "Unable to connect to server"

**Причина:** Приложение не может подключиться к Flask.

**Решение:**
1. Убедитесь что Flask запущен:
   ```bash
   python FlaskApi_Mobile.py
   ```
2. Проверьте в браузере: http://localhost:5000/api/tasks
3. Проверьте URL в `api_service.dart`:
   - Для эмулятора: `http://10.0.2.2:5000`
   - НЕ используйте `localhost` или `127.0.0.1`

### ❌ Проблема: "Gradle build failed"

**Решение:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### ❌ Проблема: "SDK location not found"

**Решение:**
1. В Android Studio: `File` → `Project Structure` → `SDK Location`
2. Укажите путь к Android SDK (обычно: `C:\Users\YourName\AppData\Local\Android\Sdk`)

### ❌ Проблема: Эмулятор не запускается

**Решение:**
1. Проверьте что включена виртуализация в BIOS (VT-x / AMD-V)
2. Windows: отключите Hyper-V если включён
3. Попробуйте создать новый эмулятор

### ❌ Проблема: "Packages get failed"

**Решение:**
```bash
flutter clean
flutter pub cache repair
flutter pub get
```

### ❌ Проблема: База данных не подключается

**Решение:**
1. Убедитесь что PostgreSQL запущен
2. Проверьте credentials в `.env`
3. Проверьте подключение:
   ```bash
   psql -U postgres -d teamflow
   ```

---

## Горячие клавиши Android Studio

| Действие | Windows/Linux | macOS |
|----------|--------------|-------|
| Запуск | `Shift+F10` | `Ctrl+R` |
| Отладка | `Shift+F9` | `Ctrl+D` |
| Стоп | `Ctrl+F2` | `Cmd+F2` |
| Hot Reload | `Ctrl+\` | `Cmd+\` |
| Найти | `Ctrl+F` | `Cmd+F` |
| Найти файл | `Ctrl+Shift+N` | `Cmd+Shift+O` |
| Автодополнение | `Ctrl+Space` | `Ctrl+Space` |
| Форматирование | `Ctrl+Alt+L` | `Cmd+Option+L` |
| Комментарий | `Ctrl+/` | `Cmd+/` |

---

## Сборка APK для установки на реальный телефон

### Шаг 1: Соберите APK

В терминале Android Studio:

```bash
flutter build apk --release
```

Подождите 2-3 минуты...

### Шаг 2: Найдите APK

Файл будет здесь:
```
teamflow_mobile/build/app/outputs/flutter-apk/app-release.apk
```

### Шаг 3: Установите на телефон

**Способ 1: Через USB**
1. Подключите телефон к компьютеру
2. Включите "Отладка по USB" на телефоне
3. В терминале:
   ```bash
   flutter install
   ```

**Способ 2: Скопируйте файл**
1. Скопируйте `app-release.apk` на телефон
2. Откройте файл на телефоне
3. Разрешите установку из неизвестных источников
4. Нажмите "Установить"

---

## Чеклист запуска

Используйте этот чеклист:

- [ ] Flutter установлен (`flutter doctor` без ошибок)
- [ ] Android Studio установлен
- [ ] Плагин Flutter установлен в Android Studio
- [ ] Проект открыт в Android Studio
- [ ] Зависимости установлены (`flutter pub get`)
- [ ] Эмулятор создан и запущен
- [ ] Flask бэкенд запущен (`python FlaskApi_Mobile.py`)
- [ ] PostgreSQL запущен и база данных создана
- [ ] API URL настроен в `api_service.dart` (`http://10.0.2.2:5000`)
- [ ] Приложение запущено (`flutter run` или кнопка Run)
- [ ] Регистрация работает
- [ ] Вход работает
- [ ] Задачи отображаются

---

## Что дальше?

После успешного запуска можете:

1. **Изменить дизайн:**
   - Откройте `lib/screens/login_screen.dart`
   - Измените цвета, шрифты, иконки
   - Hot Reload покажет изменения сразу

2. **Добавить функции:**
   - Редактирование задач
   - Уведомления
   - Поиск по задачам
   - Фильтры

3. **Подключить к реальному серверу:**
   - Разверните Flask на Render/Heroku
   - Измените `baseUrl` в `api_service.dart`
   - Соберите release APK

4. **Опубликовать в Google Play:**
   - Настройте подписание приложения
   - Создайте developer аккаунт
   - Загрузите APK/AAB

---

## Поддержка

Если что-то не работает:

1. **Проверьте логи:**
   - Во вкладке `Run` в Android Studio
   - Или: `flutter logs` в терминале

2. **Очистите и пересоберите:**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

3. **Проверьте версии:**
   ```bash
   flutter --version
   flutter doctor -v
   ```

4. **Проверьте что Flask доступен:**
   - Откройте http://localhost:5000/api/tasks в браузере

---

## 🎉 Готово!

Теперь у вас работает мобильное приложение TeamFlow в Android Studio!

**Удачи в разработке!** 🚀
