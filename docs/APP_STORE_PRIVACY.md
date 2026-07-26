# App Privacy (Nutrition Labels) — тексты для App Store Connect

Файл `ios/Runner/PrivacyInfo.xcprivacy` содержит **только коды Apple**.  
Свободный текст пишите здесь — в **App Store Connect → App Privacy**.

## Соответствие

| В PrivacyInfo.xcprivacy | Purpose code | Текст в App Store Connect |
|-------------------------|--------------|---------------------------|
| Precise + Coarse Location | App Functionality | см. ниже «Геопозиция» |
| Phone Number | App Functionality | см. ниже «Номер телефона» |
| Device ID | Analytics | см. ниже «ID устройства» |
| UserDefaults API | CA92.1 | не требует отдельного Nutrition Label |

---

## 1. Геопозиция (Precise Location / Coarse Location)

**Purpose String / объяснение:**

> Для автоматического определения адреса подачи автомобиля курьером и расчета точного времени прибытия заказа.

Не указывайте маркетинг/рекламу.

---

## 2. Идентификаторы устройства (Device ID)

**Объяснение:**

> Для генерации уникального токена технической поддержки, сохранения настроек темной/светлой темы и отслеживания критических сбоев приложения (падений) для их исправления.

---

## 3. Номер телефона (Phone Number)

**Объяснение:**

> Для автоматической подстановки номера телефона пользователя в форму связи с водителем и проверки личности при регистрации аккаунта.

---

## Ловушка: лишние ключи в Info.plist

Перед загрузкой в App Store проверьте `ios/Runner/Info.plist`:

- Нет `NSBluetoothAlwaysUsageDescription` / `NSBluetoothPeripheralUsageDescription`, если Bluetooth не используете.
- Для геолокации должны быть `NSLocationWhenInUseUsageDescription` (уже добавлены).

Карты (MapLibre / WebView) могут тянуть доп. разрешения через плагины — смотрите итоговый merged Info.plist в архиве IPA.
