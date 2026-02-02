# ⚡ Быстрый старт TeamFlow Mobile в Android Studio

## 📋 Краткая инструкция (5 минут)

### 1️⃣ Проверка Flutter
```bash
flutter doctor
```
Если есть ошибки с лицензиями Android:
```bash
flutter doctor --android-licenses
```
Нажимайте `y` на все вопросы.

---

### 2️⃣ Установка Flutter плагина в Android Studio

1. `File` → `Settings` (или `Preferences` на macOS)
2. `Plugins` → вкладка `Marketplace`
3. Найти `Flutter` → `Install`
4. `Apply` → `OK` → **Перезапустить Android Studio**

---

### 3️⃣ Открытие проекта

1. Распакуйте `TeamFlow_Mobile_App.tar.gz`
2. Android Studio → `File` → `Open`
3. Выберите папку `teamflow_mobile`
4. Подождите индексацию (1-2 минуты)
5. Когда появится баннер "Get dependencies" → нажмите

---

### 4️⃣ Создание эмулятора

1. Вверху справа: иконка 📱 `Device Manager`
2. `Create Device`
3. Выберите `Pixel 5` → `Next`
4. Выберите последнюю версию Android → `Download` (если нужно) → `Next`
5. `Finish`
6. Нажмите ▶️ рядом с устройством для запуска

---

### 5️⃣ Настройка API URL

**Откройте:** `lib/services/api_service.dart`

**Найдите строку 11-12:**
```dart
static const String baseUrl = 'YOUR_BACKEND_URL_HERE';
```

**Замените на:**
```dart
static const String baseUrl = 'http://10.0.2.2:5000';
```

**Сохраните:** `Ctrl+S`

---

### 6️⃣ Запуск Flask бэкенда

**В терминале (внутри Android Studio или отдельно):**

```bash
# Установите зависимости (один раз)
pip install flask flask-cors psycopg2-binary python-dotenv werkzeug

# Создайте .env файл в корне проекта
# (см. пример ниже)

# Запустите Flask
python FlaskApi_Mobile.py
```

**Пример .env файла:**
```env
DB_HOST=localhost
DB_USER=postgres
DB_PASSWORD=ваш_пароль
DB_PORT=5432
DB_NAME=teamflow
SECRET_KEY=change-this-secret-key
```

**Проверьте в браузере:**
http://localhost:5000/api/tasks

---

### 7️⃣ Запуск приложения

1. Убедитесь что эмулятор запущен (видно вверху)
2. Откройте `lib/main.dart`
3. Нажмите зелёную кнопку ▶️ `Run` вверху справа
4. Или нажмите `Shift+F10`
5. Дождитесь сборки (2-5 минут при первом запуске)

**Готово!** Приложение откроется на эмуляторе! 🎉

---

## 🔧 Что делать если не работает?

### Ошибка: "Unable to connect to server"

✅ **Решение:**
1. Проверьте что Flask запущен: `python FlaskApi_Mobile.py`
2. Проверьте в браузере: http://localhost:5000/api/tasks
3. В `api_service.dart` используйте: `http://10.0.2.2:5000`

### Ошибка: "Gradle build failed"

✅ **Решение:**
```bash
flutter clean
flutter pub get
```

### Ошибка: "SDK location not found"

✅ **Решение:**
`File` → `Project Structure` → `SDK Location` → укажите путь к Android SDK

### Эмулятор не запускается

✅ **Решение:**
1. Проверьте виртуализацию в BIOS (VT-x должна быть включена)
2. Попробуйте создать новый эмулятор

---

## 🎯 Первое использование

### 1. Регистрация
- Нажмите "Зарегистрироваться"
- Имя: `admin`
- Пароль: `admin123`
- Роль: `Руководитель (Team Leader)`

### 2. Вход
- Войдите с этими данными

### 3. Создание задачи
- Кнопка "Новая задача" внизу справа
- Заполните название и описание
- Нажмите "Создать задачу"

---

## 🚀 Полезные команды

```bash
# Проверка Flutter
flutter doctor

# Очистка проекта
flutter clean

# Установка зависимостей
flutter pub get

# Запуск приложения
flutter run

# Сборка APK для телефона
flutter build apk --release
```

**APK будет здесь:**
`build/app/outputs/flutter-apk/app-release.apk`

---

## ⚡ Hot Reload (быстрая перезагрузка)

Измените код и:
- Нажмите кнопку ⚡ вверху
- Или в терминале нажмите `r`

Изменения применятся БЕЗ перезапуска приложения!

---

## 📱 Установка на реальный телефон

### Способ 1: Через USB
```bash
# Включите "Отладка по USB" на телефоне
# Подключите телефон
flutter install
```

### Способ 2: Через APK файл
1. Соберите: `flutter build apk --release`
2. Найдите: `build/app/outputs/flutter-apk/app-release.apk`
3. Скопируйте на телефон и установите

---

## 📚 Больше информации

- **Полная инструкция:** `ANDROID_STUDIO_GUIDE.md`
- **Интеграция с веб-приложением:** `INTEGRATION_GUIDE.md`
- **Общая документация:** `README.md`

---

## ✅ Чеклист

- [ ] `flutter doctor` без ошибок
- [ ] Flutter плагин установлен в Android Studio
- [ ] Проект открыт
- [ ] `flutter pub get` выполнен
- [ ] Эмулятор запущен
- [ ] Flask работает (http://localhost:5000/api/tasks)
- [ ] API URL настроен (`http://10.0.2.2:5000`)
- [ ] PostgreSQL запущен
- [ ] Приложение запустилось

---

## 💡 Советы

1. **Используйте Hot Reload** - не перезапускайте приложение после каждого изменения
2. **Смотрите логи** - вкладка `Run` внизу покажет ошибки
3. **Используйте breakpoints** - для отладки (клик слева от номера строки)
4. **Cmd/Ctrl + клик** - перейти к определению функции
5. **Cmd/Ctrl + Space** - автодополнение кода

---

## 🎉 Всё готово!

Теперь у вас работает мобильное приложение TeamFlow!

**Удачи в разработке!** 🚀

---

## 📞 Нужна помощь?

Посмотрите полную инструкцию в `ANDROID_STUDIO_GUIDE.md` - там 40+ страниц с подробными объяснениями, скриншотами и решением всех проблем!
