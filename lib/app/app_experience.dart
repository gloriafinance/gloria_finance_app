/// Modo de experiencia activo para la app.
///
/// `main_member.dart` lo pone en `true`. Vive fuera de los stores para que la
/// pantalla de login no dependa de ningún store de la app.
class AppExperience {
  AppExperience._();

  static bool isMemberExperience = false;
}
