# 🚀 Быстрый старт TeamFlow Mobile

## Шаг 1: Установка Flutter

### Windows:
1. Скачайте Flutter SDK: https://docs.flutter.dev/get-started/install/windows
2. Распакуйте в `C:\src\flutter`
3. Добавьте в PATH: `C:\src\flutter\bin`
4. Откройте новый терминал и выполните: `flutter doctor`

### macOS:
```bash
# Используя Homebrew
brew install flutter

# Или скачайте с официального сайта
# https://docs.flutter.dev/get-started/install/macos

flutter doctor
```

### Linux:
```bash
snap install flutter --classic
flutter doctor
```

## Шаг 2: Установка дополнительных инструментов

### Android Studio (для Android):
1. Скачайте: https://developer.android.com/studio
2. Установите Android SDK
3. Создайте виртуальное устройство (AVD)

### Xcode (для iOS, только macOS):
```bash
xcode-select --install
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
```

## Шаг 3: Проверка установки

```bash
flutter doctor
```

Должно быть зелёным:
- ✅ Flutter (Channel stable, версия 3.0+)
- ✅ Android toolchain (или Xcode для iOS)
- ✅ Connected device

## Шаг 4: Установка зависимостей проекта

```bash
cd teamflow_mobile
flutter pub get
```

## Шаг 5: Настройка API

Откройте `lib/services/api_service.dart` и измените:

```dart
// ДЛЯ ЛОКАЛЬНОЙ РАЗРАБОТКИ:
static const String baseUrl = 'http://10.0.2.2:5000'; // Android
// или
static const String baseUrl = 'http://localhost:5000'; // iOS

// ДЛЯ PRODUCTION:
static const String baseUrl = 'https://your-app.onrender.com';
```

## Шаг 6: Обновление бэкенда

### Установка flask-cors:
```bash
pip install flask-cors --break-system-packages
```

### Добавьте в FlaskApi.py:
```python
from flask_cors import CORS

app = Flask(__name__)
CORS(app)  # Добавьте эту строку
```

### Запустите бэкенд:
```bash
python FlaskApi.py
```

## Шаг 7: Запуск приложения

### Вариант A: Android эмулятор

1. Откройте Android Studio
2. AVD Manager → Create Virtual Device
3. Выберите Pixel 5 или любое другое устройство
4. Запустите эмулятор

```bash
# Проверьте устройства
flutter devices

# Запустите приложение
flutter run
```

### Вариант B: Физическое Android устройство

1. Включите "Режим разработчика" на телефоне:
   - Настройки → О телефоне → 7 раз нажмите на "Номер сборки"
2. Включите "Отладка по USB"
3. Подключите телефон к компьютеру

```bash
flutter run
```

### Вариант C: iOS симулятор (только macOS)

```bash
open -a Simulator
flutter run
```

## Шаг 8: Сборка APK для установки на Android

```bash
# Release версия
flutter build apk --release

# APK будет здесь:
# build/app/outputs/flutter-apk/app-release.apk
```

### Установка APK на телефон:

#### Способ 1: ADB (если телефон подключен)
```bash
flutter install
```

#### Способ 2: Копирование файла
1. Скопируйте `app-release.apk` на телефон
2. Откройте файл на телефоне
3. Разрешите установку из неизвестных источников
4. Установите

## ⚡ Полезные команды

```bash
# Очистка проекта
flutter clean

# Обновление зависимостей
flutter pub upgrade

# Запуск с hot-reload
flutter run

# Проверка производительности
flutter run --profile

# Просмотр логов
flutter logs
```

## 🐛 Решение проблем

### Ошибка: "Unable to connect to API"

1. Проверьте, что бэкенд запущен:
```bash
curl http://localhost:5000/api/tasks
```

2. Для Android эмулятора используйте `10.0.2.2` вместо `localhost`

3. Проверьте firewall - разрешите порт 5000

### Ошибка: "Gradle build failed"

```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Ошибка: "Pod install failed" (iOS)

```bash
cd ios
pod deintegrate
pod install
cd ..
flutter run
```

## 📱 Тестовые учетные данные

Создайте тестового пользователя через приложение:
- Username: `admin`
- Password: `admin123`
- Role: Team Leader

## ✅ Checklist

- [ ] Flutter установлен (`flutter doctor` без ошибок)
- [ ] Зависимости установлены (`flutter pub get`)
- [ ] API URL настроен в `api_service.dart`
- [ ] Бэкенд запущен и доступен
- [ ] CORS включен на бэкенде
- [ ] База данных PostgreSQL работает
- [ ] Эмулятор/устройство подключено
- [ ] Приложение запущено (`flutter run`)

## 🎉 Готово!

Теперь вы можете:
1. Зарегистрироваться в приложении
2. Войти в систему
3. Создавать задачи (Team Leader)
4. Просматривать и выполнять задачи (Crew)

## 📞 Нужна помощь?

1. Проверьте логи: `flutter logs`
2. Посмотрите ошибки в консоли
3. Убедитесь что все endpoints работают:
   ```bash
   curl http://localhost:5000/api/tasks
   ```
