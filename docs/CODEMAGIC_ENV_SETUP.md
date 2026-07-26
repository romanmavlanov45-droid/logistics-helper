# Codemagic: подпись через Environment variables (надёжный способ)

Не используйте кнопку **Upload keystore** в UI — часто даёт ошибки прав.  
Передаём ключ как **зашифрованные переменные**.

Файл пайплайна: `codemagic.yaml` в корне репозитория.

---

## Идентификаторы в этом проекте

| Платформа | ID в коде | Куда регистрировать |
|-----------|-----------|---------------------|
| Android | `com.logistics.mobile` | Google Play / RuStore |
| iOS | `com.logistics.logisticsAssistant` | App Store Connect |

Они **разные** — так и задумано в текущем репозитории. В каждом магазине указывайте **свой** ID из таблицы. Не меняйте Android на iOS-идентификатор без крайней необходимости (сломается уже выпущенный пакет).

Локальный keystore: `android/app/upload-keystore.jks`  
Alias при создании: **`upload`**  
Пароли — в `android/key.properties` (не коммитить).

---

## Блок 1. Android — Base64 на вашем ПК

1. Откройте PowerShell или **Git Bash** в папке с `.jks`.
2. Скопируйте keystore под удобным именем (по желанию):

```powershell
copy C:\Users\USER\Desktop\app1_repo\android\app\upload-keystore.jks .\logistics_upload.jks
```

3. Сделайте одну длинную строку Base64:

**Git Bash:**
```bash
base64 -i logistics_upload.jks | tr -d '\n' > keystore.txt
```

**PowerShell:**
```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$PWD\logistics_upload.jks")) | Set-Content -NoNewline keystore.txt
```

4. Откройте `keystore.txt` и скопируйте **весь** текст (без пробелов и переносов).

---

## Блок 2. Codemagic UI — переменные Android

1. Приложение → **Settings** (шестерёнка).
2. Слева: **Environment variables**.
3. Создайте **группу** с именем `store_credentials` (как в `codemagic.yaml` → `groups`).
4. Добавьте 4 переменные **в эту группу**:

| Name | Value | Secure |
|------|--------|--------|
| `CM_KEYSTORE` | длинная строка из `keystore.txt` | ✅ Да |
| `CM_KEYSTORE_PASSWORD` | пароль хранилища | ✅ Да |
| `CM_KEY_ALIAS` | `upload` | можно без Secure |
| `CM_KEY_PASSWORD` | пароль ключа | ✅ Да |

5. **Save**.

В сборке скрипт делает:

```bash
echo "$CM_KEYSTORE" | tr -d '\n\r ' | base64 --decode > android/app/logistics_upload.jks
```

---

## Блок 3. iOS — App Store Connect (.p8)

1. В той же группе `store_credentials` → **Add variable**:
   - Name: `APP_STORE_CONNECT_PRIVATE_KEY`  
     (допустимо также `APP_STORE_CONNECT_API_KEY` — скрипт принимает оба)
   - Value: **Choose file** → ваш `AuthKey_XXXXXXXXXX.p8`
   - Type: File reference  
   - Secure: ✅
2. String-переменные:
   - `APP_STORE_CONNECT_KEY_IDENTIFIER` — ID ключа  
   - `APP_STORE_CONNECT_ISSUER_ID` — ID издателя  
3. В Codemagic также нужны **сертификат и профиль** App Store (Code signing identities / автоматическая подпись), иначе IPA не соберётся. API-ключ нужен для общения с Apple; профили — для подписи бинарника.

---

## Блок 4. Запуск

1. Убедитесь, что в репозитории актуальный `codemagic.yaml`.
2. **Start new build** → workflow **Flutter Android App Bundle** и/или **Flutter iOS IPA**.
3. Если падает на **Set up keystore** — чаще всего лишние пробелы/переносы в Base64. Строка должна быть сплошной.

---

## Порядок действий (кратко)

1. Base64 от `.jks` → `CM_KEYSTORE`  
2. 4 переменные Android + `.p8` + 2 строки iOS в группе `store_credentials`  
3. Save → Start new build  
