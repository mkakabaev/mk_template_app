// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get settings => 'Настройки';

  @override
  String get appearance => 'Оформление';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeSystem => 'Системная';

  @override
  String get deviceTag => 'Метка устройства';

  @override
  String get deviceTagHelper => 'Показывается в логах сервера, чтобы отличать это устройство.';

  @override
  String get signIn => 'Войти';

  @override
  String get signUp => 'Регистрация';

  @override
  String get signOut => 'Выйти';

  @override
  String get username => 'Имя пользователя';

  @override
  String get password => 'Пароль';

  @override
  String get requiredField => 'Обязательное поле';

  @override
  String get dontHaveAccount => 'Нет учётной записи?';

  @override
  String get alreadyHaveAccount => 'Уже есть учётная запись?';

  @override
  String get demoCredentialsDescription =>
      'Локальный API создаёт демо-пользователей при первом запуске. Можно использовать следующие данные:';

  @override
  String get insert => 'Вставить';

  @override
  String get reload => 'Обновить';

  @override
  String get loading => 'Загрузка...';

  @override
  String get userProfile => 'Профиль';

  @override
  String get refreshing => 'Обновление...';

  @override
  String get swipeToRefresh => 'Потяните, чтобы обновить данные';

  @override
  String get posts => 'Публикации';

  @override
  String get users => 'Пользователи';

  @override
  String get comments => 'Комментарии';

  @override
  String commentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count комментария',
      many: '$count комментариев',
      few: '$count комментария',
      one: '$count комментарий',
    );
    return '$_temp0';
  }

  @override
  String likesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лайка',
      many: '$count лайков',
      few: '$count лайка',
      one: '$count лайк',
    );
    return '$_temp0';
  }

  @override
  String get noCommentsYet => 'Комментариев пока нет';

  @override
  String get somethingWentWrong => 'Что-то пошло не так';

  @override
  String get retry => 'Повторить';

  @override
  String get oops => 'Ой!';

  @override
  String unableToOpen(String uri) {
    return 'Не удалось открыть $uri';
  }

  @override
  String get goHome => 'На главную';

  @override
  String get noInternet => 'Нет подключения к интернету';

  @override
  String get errorNotFound => 'Не найдено';

  @override
  String get errorServerBusy => 'Сервер перегружен. Попробуйте позже';

  @override
  String get errorNetwork => 'Произошла ошибка сети. Попробуйте ещё раз.';

  @override
  String get errorUnauthenticated => 'Требуется вход';

  @override
  String get errorForbidden => 'Доступ запрещён';

  @override
  String get errorBadRequest => 'Некорректный запрос';

  @override
  String get errorServer => 'Ошибка сервера';

  @override
  String get errorTokenExpired => 'Сессия истекла';

  @override
  String get errorInvalidCredentials => 'Неверное имя пользователя или пароль';

  @override
  String get imageNotFound => 'Изображение не найдено';

  @override
  String get imageNotLoaded => 'Не удалось загрузить изображение';
}
