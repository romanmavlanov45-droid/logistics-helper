# Окружения Flutter (dev / production)

## Файлы

| Файл | Назначение |
|------|------------|
| `.env` | Локальная разработка (LAN / эмулятор) |
| `.env.production` | Сборка для продакшена (HTTPS API) |

Оба файла подключены в `pubspec.yaml` → `flutter.assets`.

Приоритет URL API:
1. `--dart-define=API_BASE_URL=...` (самый высокий)
2. файл окружения (`.env` или `.env.production`)
3. fallback `http://10.0.2.2:3000`

## Локальная сборка / запуск

```powershell
cd C:\Users\USER\Desktop\app1_repo
# использует .env
flutter run
# или
flutter build apk --release
```

Пример `.env` для LAN:

```env
API_BASE_URL=http://192.168.0.8:3001/api/v1
```

## Production-сборка

Вариант A — через файл `.env.production`:

```powershell
cd C:\Users\USER\Desktop\app1_repo
flutter build apk --release --dart-define=APP_ENV=production
```

Вариант B — без файла, только dart-define:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://ваш-домен.ru/api/v1
```

Перед релизом отредактируйте `.env.production`: замените `ваш-домен.ru` на реальный домен.

## Codemagic / CI

В workflow задайте:

```yaml
--dart-define=APP_ENV=production
--dart-define=API_BASE_URL=https://ваш-домен.ru/api/v1
```
