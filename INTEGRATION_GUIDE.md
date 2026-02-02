# 🔗 Руководство по интеграции TeamFlow Mobile с существующим веб-приложением

## Обзор

Мобильное приложение TeamFlow работает с **той же базой данных PostgreSQL**, что и веб-приложение. Не нужно создавать новую БД - приложение использует существующие таблицы.

## Архитектура

```
┌─────────────────────┐
│   Web Application   │
│     (Flask)         │
└──────────┬──────────┘
           │
           ▼
    ┌──────────────┐
    │  PostgreSQL  │◄────────┐
    │   Database   │         │
    └──────────────┘         │
                             │
                    ┌────────┴─────────┐
                    │ Mobile App API   │
                    │    (Flask)       │
                    └────────┬─────────┘
                             │
                    ┌────────┴─────────┐
                    │  TeamFlow Mobile │
                    │  (Flutter)       │
                    └──────────────────┘
```

## Шаг 1: Проверка структуры БД

Убедитесь, что у вас есть все необходимые таблицы:

```sql
-- Проверка таблиц
\dt

-- Должны быть:
-- users
-- news
-- task_info
```

### Если таблиц нет, создайте их:

```sql
-- Пользователи
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL CHECK (role IN ('team_leader', 'crew')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Задачи (news - историческое название)
CREATE TABLE IF NOT EXISTS news (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    preview TEXT,
    author_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Информация о назначении задач
CREATE TABLE IF NOT EXISTS task_info (
    id SERIAL PRIMARY KEY,
    news_id INTEGER REFERENCES news(id) ON DELETE CASCADE,
    assigned_by INTEGER REFERENCES users(id) ON DELETE SET NULL,
    assigned_to INTEGER REFERENCES users(id) ON DELETE SET NULL,
    deadline TIMESTAMP,
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'completed'))
);

-- Индексы для производительности
CREATE INDEX IF NOT EXISTS idx_news_author ON news(author_id);
CREATE INDEX IF NOT EXISTS idx_task_info_news ON task_info(news_id);
CREATE INDEX IF NOT EXISTS idx_task_info_assigned_to ON task_info(assigned_to);
```

## Шаг 2: Обновление Flask приложения

### Вариант A: Добавить endpoints в существующий FlaskApi.py

Добавьте в начало файла:

```python
from flask_cors import CORS

# После создания app
CORS(app)
```

Затем добавьте API endpoints в конец файла (см. FlaskApi_Mobile.py)

### Вариант B: Запустить отдельный API сервер

Запустите `FlaskApi_Mobile.py` на другом порту:

```python
if __name__ == "__main__":
    app.run(debug=True, host='0.0.0.0', port=5001)  # Другой порт!
```

## Шаг 3: Настройка CORS

Flask-CORS необходим для запросов из мобильного приложения:

```bash
pip install flask-cors --break-system-packages
```

Для production настройте CORS безопасно:

```python
from flask_cors import CORS

# Разрешить запросы только с определённых origin
CORS(app, resources={
    r"/api/*": {
        "origins": ["*"],  # В production укажите конкретные домены
        "methods": ["GET", "POST", "PUT", "DELETE"],
        "allow_headers": ["Content-Type", "Authorization"]
    }
})
```

## Шаг 4: Переменные окружения

Создайте `.env` файл (если ещё нет):

```env
# База данных (та же, что для веб-приложения)
DATABASE_URL=postgresql://user:password@host:5432/dbname

# Или отдельные параметры
DB_HOST=localhost
DB_USER=postgres
DB_PASSWORD=your_password
DB_PORT=5432
DB_NAME=teamflow

# Секретный ключ
SECRET_KEY=your-super-secret-key-here
```

## Шаг 5: Настройка мобильного приложения

Откройте `lib/services/api_service.dart` и укажите URL:

```dart
class ApiService {
  // Для локальной разработки
  static const String baseUrl = 'http://10.0.2.2:5000'; // Android эмулятор
  // static const String baseUrl = 'http://localhost:5000'; // iOS
  
  // Для production
  // static const String baseUrl = 'https://your-app.onrender.com';
}
```

## Шаг 6: Тестирование интеграции

### 1. Проверка бэкенда:

```bash
# Запустите Flask сервер
python FlaskApi.py

# Или отдельный API сервер
python FlaskApi_Mobile.py
```

### 2. Проверка endpoints:

```bash
# Регистрация
curl -X POST http://localhost:5000/api/register \
  -H "Content-Type: application/json" \
  -d '{"username":"test","password":"test123","role":"crew"}'

# Вход
curl -X POST http://localhost:5000/api/login \
  -H "Content-Type: application/json" \
  -d '{"username":"test","password":"test123"}'

# Получение задач
curl http://localhost:5000/api/tasks
```

### 3. Тестирование из мобильного приложения:

```bash
flutter run
```

## Шаг 7: Синхронизация данных

### Одна база данных = автоматическая синхронизация

Изменения, сделанные в веб-приложении, сразу видны в мобильном и наоборот:

- Создали задачу в веб → появится в мобильном
- Отметили выполненной в мобильном → статус обновится в веб
- Зарегистрировались в веб → можете войти в мобильное

### Pull-to-refresh

Мобильное приложение поддерживает обновление данных:
- Потяните вниз список задач для обновления

## Шаг 8: Развёртывание

### Production чеклист:

1. **База данных:**
   - ✅ Используйте облачную PostgreSQL (например, на Render)
   - ✅ Включите SSL для соединений
   - ✅ Настройте резервное копирование

2. **Бэкенд:**
   - ✅ Используйте HTTPS (не HTTP!)
   - ✅ Настройте правильные CORS origins
   - ✅ Включите rate limiting
   - ✅ Используйте JWT токены (не simple tokens)

3. **Мобильное приложение:**
   - ✅ Измените baseUrl на production URL
   - ✅ Соберите release версию
   - ✅ Подпишите APK/IPA

## Миграция данных

### Если у вас уже есть данные в веб-приложении:

**Ничего делать не нужно!** Мобильное приложение сразу увидит все существующие:
- Пользователей
- Задачи
- Статусы выполнения

### Если структура БД немного отличается:

```sql
-- Добавьте недостающие поля (если нужно)
ALTER TABLE users ADD COLUMN IF NOT EXISTS created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE task_info ADD COLUMN IF NOT EXISTS status VARCHAR(50) DEFAULT 'pending';
```

## Безопасность

### 1. Аутентификация

В примере используется простая проверка. Для production рекомендуется JWT:

```bash
pip install PyJWT --break-system-packages
```

```python
import jwt
from datetime import datetime, timedelta

def create_token(user_id):
    payload = {
        'user_id': user_id,
        'exp': datetime.utcnow() + timedelta(days=7)
    }
    return jwt.encode(payload, app.secret_key, algorithm='HS256')

def verify_token(token):
    try:
        payload = jwt.decode(token, app.secret_key, algorithms=['HS256'])
        return payload['user_id']
    except:
        return None
```

### 2. HTTPS

В production обязательно используйте HTTPS:

```dart
// api_service.dart
static const String baseUrl = 'https://your-app.onrender.com'; // НЕ http://
```

### 3. Валидация

Всегда проверяйте входные данные на бэкенде:

```python
from flask import request

@app.route("/api/tasks", methods=['POST'])
def create_task():
    data = request.get_json()
    
    # Валидация
    if not data or 'title' not in data:
        return jsonify({'error': 'Invalid data'}), 400
    
    # ...
```

## Troubleshooting

### Проблема: "Unable to connect to server"

**Решение:**
1. Проверьте URL в `api_service.dart`
2. Убедитесь что бэкенд запущен: `curl http://localhost:5000/api/tasks`
3. Для Android эмулятора используйте `10.0.2.2`, не `localhost`
4. Проверьте firewall

### Проблема: "CORS error"

**Решение:**
```python
from flask_cors import CORS
CORS(app)
```

### Проблема: "Database connection failed"

**Решение:**
1. Проверьте DATABASE_URL в `.env`
2. Убедитесь что PostgreSQL запущен
3. Проверьте credentials:
```bash
psql -h localhost -U postgres -d teamflow
```

### Проблема: "Token invalid"

**Решение:**
- Выйдите и войдите заново в приложении
- Проверьте что SECRET_KEY одинаковый на всех серверах

## Производительность

### Индексы БД

Для быстрой работы добавьте индексы:

```sql
CREATE INDEX IF NOT EXISTS idx_news_created_at ON news(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_task_info_status ON task_info(status);
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
```

### Кеширование

Для production рассмотрите Redis кеширование:

```bash
pip install redis --break-system-packages
```

## Мониторинг

### Логирование

Добавьте логирование в Flask:

```python
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

@app.route("/api/tasks")
def get_tasks():
    logger.info(f"Tasks requested")
    # ...
```

### Метрики

Отслеживайте:
- Количество запросов
- Время ответа API
- Ошибки подключения к БД

## Заключение

Теперь у вас есть полностью интегрированная система:
- **Веб-приложение** для работы с компьютера
- **Мобильное приложение** для работы на ходу
- **Общая база данных** для синхронизации
- **API** для коммуникации

Все компоненты работают вместе и используют одни и те же данные!
