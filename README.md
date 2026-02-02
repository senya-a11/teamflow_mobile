# TeamFlow Mobile - Мобильное приложение для управления задачами

Кросс-платформенное мобильное приложение (Android/iOS) для системы управления задачами TeamFlow.

## 🚀 Технологии

- **Flutter** - кросс-платформенный фреймворк
- **Dart** - язык программирования
- **Provider** - управление состоянием
- **HTTP** - работа с REST API
- **PostgreSQL** - база данных (общая с веб-приложением)

## 📋 Требования

- Flutter SDK 3.0+
- Dart 3.0+
- Android Studio / Xcode
- PostgreSQL сервер (та же БД, что у веб-приложения)

## 🛠️ Установка и настройка

### 1. Установка Flutter

#### Windows:
```bash
# Скачайте Flutter SDK с https://flutter.dev/
# Распакуйте и добавьте в PATH
flutter doctor
```

#### macOS:
```bash
brew install flutter
flutter doctor
```

#### Linux:
```bash
snap install flutter --classic
flutter doctor
```

### 2. Клонирование проекта

```bash
cd teamflow_mobile
```

### 3. Установка зависимостей

```bash
flutter pub get
```

### 4. Настройка API

Откройте файл `lib/services/api_service.dart` и укажите URL вашего бэкенда:

```dart
static const String baseUrl = 'https://your-backend-url.com';
// Или для локальной разработки:
// static const String baseUrl = 'http://10.0.2.2:5000'; // Android эмулятор
// static const String baseUrl = 'http://localhost:5000'; // iOS симулятор
```

### 5. Обновление бэкенда

Добавьте API endpoints на ваш Flask сервер. Используйте файл `FlaskApi_Mobile.py` как reference или добавьте эти endpoints в существующий `FlaskApi.py`:

```bash
# Установите flask-cors для поддержки мобильных запросов
pip install flask-cors --break-system-packages
```

Добавьте в ваш Flask app:
```python
from flask_cors import CORS
CORS(app)
```

## 🏃 Запуск приложения

### Android:

1. Подключите Android устройство или запустите эмулятор
2. Проверьте подключение:
```bash
flutter devices
```

3. Запустите приложение:
```bash
flutter run
```

### iOS:

1. Откройте iOS симулятор или подключите iPhone
2. Запустите приложение:
```bash
flutter run
```

## 📦 Сборка APK (Android)

```bash
# Debug версия
flutter build apk

# Release версия
flutter build apk --release

# APK будет в: build/app/outputs/flutter-apk/app-release.apk
```

## 📦 Сборка IPA (iOS)

```bash
# Release версия (требуется macOS и Xcode)
flutter build ios --release

# Или создайте через Xcode:
open ios/Runner.xcworkspace
```

## 🗄️ Структура базы данных

Приложение использует ТУ ЖЕ базу данных PostgreSQL, что и веб-приложение:

### Таблицы:

```sql
-- users: пользователи системы
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- news: задачи
CREATE TABLE news (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    preview TEXT,
    author_id INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- task_info: дополнительная информация о задачах
CREATE TABLE task_info (
    id SERIAL PRIMARY KEY,
    news_id INTEGER REFERENCES news(id),
    assigned_by INTEGER REFERENCES users(id),
    assigned_to INTEGER REFERENCES users(id),
    deadline TIMESTAMP,
    status VARCHAR(50) DEFAULT 'pending'
);
```

## 🌐 API Endpoints

### Аутентификация:
- `POST /api/register` - регистрация
- `POST /api/login` - вход

### Задачи:
- `GET /api/tasks` - получить все задачи
- `POST /api/tasks` - создать задачу
- `POST /api/tasks/<id>/complete` - отметить выполненной

### Пользователи:
- `GET /api/users/crew` - получить список исполнителей

## 📱 Возможности приложения

### Для Team Leader:
- ✅ Просмотр всех задач команды
- ✅ Создание новых задач
- ✅ Назначение задач сотрудникам
- ✅ Установка дедлайнов
- ✅ Отметка задач как выполненных
- ✅ Фильтрация по статусу (все/активные/выполненные)

### Для Crew (Сотрудников):
- ✅ Просмотр своих задач
- ✅ Детальная информация о каждой задаче
- ✅ Отметка задач как выполненных
- ✅ Уведомления о просроченных дедлайнах
- ✅ Фильтрация задач

## 🎨 Особенности UI/UX

- Material Design 3
- Адаптивная верстка
- Темная и светлая темы
- Pull-to-refresh для обновления
- Визуальная индикация статусов задач
- Цветовое выделение просроченных задач

## ⚙️ Конфигурация

### Android:
Минимальная версия SDK в `android/app/build.gradle`:
```gradle
minSdkVersion 21
targetSdkVersion 34
```

### iOS:
Минимальная версия в `ios/Podfile`:
```ruby
platform :ios, '12.0'
```

## 🔐 Безопасность

- Хеширование паролей (bcrypt)
- HTTPS для production
- Проверка прав доступа на бэкенде
- Валидация данных

## 🐛 Отладка

### Проверка подключения к API:
```bash
flutter run --verbose
```

### Логи Android:
```bash
flutter logs
```

### Логи iOS:
```bash
# В Xcode: View > Debug Area > Activate Console
```

## 📝 Известные проблемы

1. **Нет подключения к серверу**:
   - Проверьте URL в `api_service.dart`
   - Для Android эмулятора используйте `10.0.2.2` вместо `localhost`
   - Убедитесь что CORS включен на бэкенде

2. **Ошибка при сборке iOS**:
   - Запустите `cd ios && pod install`
   - Откройте Xcode и обновите настройки проекта

## 📧 Поддержка

При возникновении вопросов:
1. Проверьте логи: `flutter logs`
2. Убедитесь что бэкенд запущен и доступен
3. Проверьте версию Flutter: `flutter --version`

## 🚢 Деплой

### Android (Google Play):
1. Создайте keystore
2. Настройте `android/key.properties`
3. Соберите: `flutter build appbundle --release`
4. Загрузите в Google Play Console

### iOS (App Store):
1. Настройте сертификаты в Apple Developer
2. Обновите Bundle ID в Xcode
3. Соберите через Xcode: Product > Archive
4. Загрузите через App Store Connect

## 📄 Лицензия

Этот проект создан для образовательных целей.
