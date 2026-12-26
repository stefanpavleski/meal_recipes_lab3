# Рецепти — Лабораториска вежба 3

Надградба на апликацијата од Лабораториска вежба 2: Flutter апликација за
рецепти со API од [TheMealDB](https://www.themealdb.com/api.php), со омилени
рецепти, Firebase и нотификации.

## Ново во оваа вежба

1. **Омилени рецепти**
   - Копче (срце) на секоја картичка со јадење и на деталниот рецепт.
   - Нов екран „Омилени рецепти", достапен од копчето во AppBar на почетниот
     екран.
   - Омилените се чуваат локално на уредот (`shared_preferences`).
2. **Firebase**
   - Проектот е регистриран на Firebase конзолата и поврзан со апликацијата
     за Android и web (`lib/firebase_options.dart`,
     `android/app/google-services.json`).
3. **Нотификации**
   - Екран „Потсетник" (ѕвонче во AppBar): вклучување на дневен потсетник,
     избор на време и тест нотификација.
   - Локална нотификација секој ден во избраното време (стандардно 12:00)
     што потсетува да се види рандом рецептот на денот. Клик на
     нотификацијата го отвора рандом рецептот.
   - Firebase Cloud Messaging: уредот се претплатува на темата
     `daily_recipe`, па push порака испратена од Firebase конзолата исто така
     го отвора рецептот на денот.
   - Во browser нема закажани нотификации, па таму потсетникот се прикажува
     само додека апликацијата е отворена.

## Од претходната вежба

- Листа од категории со пребарување (`categories.php`)
- Јадења по категорија во grid, со пребарување (`filter.php`, `search.php`)
- Детален рецепт со состојки, инструкции и YouTube линк (`lookup.php`)
- Рандом рецепт на денот од AppBar (`random.php`)

## Структура на кодот

```
lib/
├── main.dart
├── firebase_options.dart
├── models/
│   ├── category.dart
│   ├── meal.dart
│   ├── meal_detail.dart
│   └── reminder_settings.dart
├── services/
│   ├── api_service.dart
│   ├── favorites_service.dart
│   ├── navigation_service.dart
│   ├── notification_service.dart
│   └── push_service.dart
├── screens/
│   ├── categories_screen.dart
│   ├── favorites_screen.dart
│   ├── meal_detail_screen.dart
│   ├── meals_screen.dart
│   └── reminder_screen.dart
└── widgets/
    ├── app_network_image.dart
    ├── category_card.dart
    ├── favorite_button.dart
    ├── ingredients_list.dart
    ├── meal_grid_item.dart
    ├── meals_grid.dart
    ├── search_field.dart
    └── status_views.dart
```

## Стартување

```
flutter pub get
flutter run
```

## Screenshots

| Почетен екран | Копчиња за омилени | Омилени рецепти |
| --- | --- | --- |
| ![Категории](screenshots/01_categories.jpg) | ![Копчиња за омилени](screenshots/02_favorite_buttons.jpg) | ![Омилени рецепти](screenshots/03_favorites_screen.jpg) |

| Рецепт означен како омилен | Потсетник |
| --- | --- |
| ![Рецепт](screenshots/04_recipe_detail_favorite.jpg) | ![Потсетник](screenshots/05_reminder_screen.jpg) |

Вклучен потсетник (web верзија):

![Вклучен потсетник](screenshots/06_reminder_enabled.png)

Нотификацијата „Рецепт на денот":

![Нотификација](screenshots/07_notification.png)

### Android (емулатор, API 34)

Снимени автоматски со GitHub Actions (`.github/workflows/android.yml`), кој
ја компајлира апликацијата и ја пушта на Android емулатор.

| Почетен екран | Вклучен потсетник | Нотификација | Клик на нотификацијата |
| --- | --- | --- | --- |
| ![Почетен екран](screenshots/android_01_home.png) | ![Вклучен потсетник](screenshots/android_02_reminder_enabled.png) | ![Нотификација](screenshots/android_03_notification.png) | ![Рецепт на денот](screenshots/android_04_recipe_from_notification.png) |
