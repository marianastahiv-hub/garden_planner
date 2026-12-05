# Архітектура SproutPlan (лабораторна робота 5)

## Структура

- `lib/screens/` — екрани та віджети представлення.
- `lib/features/auth/bloc/` — події, стани й бізнес-логіка авторизації та профілю.
- `lib/features/garden/bloc/` — завантаження списків зон, рослин і завдань та їхні CRUD-операції.
- `lib/data/` — контракти репозиторіїв та адаптери Firebase/Supabase.
- `lib/models/` — моделі предметної області з перетворенням у/з JSON.
- `lib/core/widgets/` — повторно використовувані елементи інтерфейсу.

## Потік даних

1. Віджет надсилає подію у відповідний BLoC.
2. BLoC викликає абстракцію репозиторію й випромінює новий стан.
3. Репозиторій читає або записує дані у вибране сховище.
4. Віджет перемальовується на основі стану BLoC.

Екрани не залежать від Firebase типів. Наприклад, `AuthRepository` має Firebase-реалізацію та просту in-memory реалізацію для демонстрації. Провайдер вибирається у кореневому файлі `lib/main.dart`; щоб запустити offline-демо, значення `useFirebaseServices` можна перемкнути на `false`.

## Хмарне сховище

`FirebaseGardenRepository` зберігає зони, рослини, завдання й записи галереї у підколекціях Firestore для Firebase UID. `SupabaseMediaStorageRepository` завантажує вибрані фото, а в Firestore зберігається отримане посилання. Новий акаунт починає з `GardenSeedData`, який BLoC записує в Firestore.

Налаштування Firestore Rules і Supabase bucket описані в `CLOUD_SETUP.md`. Фото демо-активів залишаються локальними файлами проєкту; у хмару завантажуються лише фото, вибрані з пристрою.

## Приклади

- Контракт і реалізації: `lib/data/auth_repository.dart`, `firebase_auth_repository.dart`, `in_memory_auth_repository.dart`.
- BLoC авторизації: `lib/features/auth/bloc/auth_bloc.dart`.
- BLoC даних застосунку: `lib/features/garden/bloc/garden_bloc.dart`.
- Репозиторій Firestore: `lib/data/firebase_garden_repository.dart`.
- Сховище медіа: `lib/data/media_storage_repository.dart`.
- Місце підключення репозиторіїв і BLoC: `lib/main.dart`.
- Повторно використовуваний віджет: `lib/core/widgets/garden_add_fab.dart`.
