/// Converts storage and network exceptions into messages suitable for users.
String mediaErrorMessage(Object error) {
  if (error is FormatException) return error.message;

  final details = error.toString().toLowerCase();
  if (details.contains('socketexception') ||
      details.contains('failed host lookup') ||
      details.contains('clientexception') ||
      details.contains('network is unreachable') ||
      details.contains('connection refused') ||
      details.contains('timed out') ||
      details.contains('timeout')) {
    return 'Немає з’єднання з інтернетом. Фото не завантажено. '
        'Спробуйте ще раз, коли будете онлайн.';
  }

  if (details.contains('401') || details.contains('403') ||
      details.contains('unauthorized') || details.contains('permission')) {
    return 'Сховище відхилило завантаження фото. Перевірте налаштування доступу.';
  }

  if (details.contains('not configured') || details.contains('publishable key')) {
    return 'Завантаження фото ще не налаштоване.';
  }

  return 'Не вдалося завантажити фото. Спробуйте ще раз.';
}
