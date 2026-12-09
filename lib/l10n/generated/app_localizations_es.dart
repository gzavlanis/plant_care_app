// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Plant Tracker';

  @override
  String get myPlants => 'Plantas';

  @override
  String get searchHint => 'Buscar por nombre o especie...';

  @override
  String get filterAll => 'Todas';

  @override
  String get filterThirsty => 'Sedientas 💧';

  @override
  String get filterOk => 'Sanas 🌿';

  @override
  String get noPlantsFound => 'No se encontraron plantas.';

  @override
  String get newPlant => 'Nueva planta';

  @override
  String get editPlant => 'Editar planta';

  @override
  String get addPlant => 'Añadir planta';

  @override
  String get savePlant => 'Guardar planta';

  @override
  String get updatePlant => 'Actualizar planta';

  @override
  String get deletePlant => 'Eliminar planta';

  @override
  String confirmDelete(String name) {
    return '¿Seguro que quieres eliminar «$name»?';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get water => 'Regar';

  @override
  String get undo => 'DESHACER';

  @override
  String plantWatered(String name) {
    return '¡La planta «$name» ha sido regada! 💧';
  }

  @override
  String get needsWater => '¡Necesita agua!';

  @override
  String nextWateringIn(int days) {
    return 'Próximo riego en $days días';
  }

  @override
  String get navPlants => 'Plantas';

  @override
  String get navStats => 'Estadísticas';

  @override
  String get sortNeedsWater => 'Más sedientas primero';

  @override
  String get sortName => 'Alfabético (A-Z)';

  @override
  String get sortRecent => 'Regadas recientemente';

  @override
  String get statsTitle => 'Estadísticas de cuidado';

  @override
  String get statsTotal => 'Total';

  @override
  String get statsThirsty => 'Sedientas';

  @override
  String get statsAvgInterval => 'Intervalo prom.';

  @override
  String get hydrationState => 'Estado de hidratación';

  @override
  String get plantsByLocation => 'Plantas por ubicación';

  @override
  String get locBalconySouth => 'Balcón Sur';

  @override
  String get locBalconyNorth => 'Balcón Norte';

  @override
  String get locLivingRoom => 'Salón';

  @override
  String get locOffice => 'Oficina';

  @override
  String get locBedroom => 'Dormitorio';

  @override
  String get locGarden => 'Jardín';

  @override
  String get plantHelichrysum => 'Siempreviva del monte';

  @override
  String get plantBlackPine => 'Pino negro';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get calendarTitle => 'Calendario de riego';

  @override
  String get calendarWatered => 'Regada';

  @override
  String get calendarDue => 'Necesita agua';

  @override
  String get calendarUpcoming => 'Programado';

  @override
  String get calendarNoEvents => 'No hay eventos de riego para este día.';

  @override
  String get calendarToday => 'Hoy';

  @override
  String get accountTitle => 'Gestión de cuenta';

  @override
  String get accountPhotoUpdated => '¡Foto de perfil actualizada!';

  @override
  String accountPhotoError(String error) {
    return 'Error al actualizar la foto: $error';
  }

  @override
  String get accountChooseGallery => 'Elegir de la galería';

  @override
  String get accountTakePhoto => 'Tomar foto';

  @override
  String get accountRemovePhoto => 'Eliminar foto';

  @override
  String get accountDetailsSaved => '¡Datos guardados!';

  @override
  String accountSaveError(String error) {
    return 'Error al guardar los datos: $error';
  }

  @override
  String get accountChangePasswordTitle => 'Cambiar contraseña';

  @override
  String get accountCurrentPassword => 'Contraseña actual';

  @override
  String get accountRequiredField => 'Campo obligatorio';

  @override
  String get accountNewPasswordHint => 'Nueva contraseña (mín. 6 caracteres)';

  @override
  String get accountMinChars => 'Al menos 6 caracteres';

  @override
  String get accountSave => 'Guardar';

  @override
  String get accountPasswordChanged => '¡Contraseña cambiada con éxito!';

  @override
  String get accountWrongCurrentPassword =>
      'La contraseña actual es incorrecta.';

  @override
  String get accountPasswordChangeError => 'Error al cambiar la contraseña.';

  @override
  String get accountDeleteTitle => 'Eliminación permanente de cuenta';

  @override
  String get accountDeleteWarning =>
      'Esta acción es irreversible. Tu cuenta y todas las plantas guardadas en la nube se eliminarán permanentemente.';

  @override
  String get accountConfirmPassword => 'Confirma tu contraseña';

  @override
  String get accountEnterPassword => 'Introduce tu contraseña';

  @override
  String get accountDeletedSuccess =>
      'Tu cuenta ha sido eliminada permanentemente.';

  @override
  String get accountWrongPassword => 'Contraseña incorrecta.';

  @override
  String get accountDeleteFailed => 'No se pudo eliminar la cuenta.';

  @override
  String get accountDeleteConfirmBtn => 'Eliminar permanentemente';

  @override
  String get accountDefaultUser => 'Usuario de Plant Tracker';

  @override
  String get accountPersonalInfo => 'Información personal';

  @override
  String get accountDisplayName => 'Nombre visible';

  @override
  String get accountEmailLabel => 'Correo de la cuenta';

  @override
  String get accountSaveChanges => 'Guardar cambios';

  @override
  String get accountLogout => 'Cerrar sesión';

  @override
  String get accountLogoutSubtitle => 'Volver al modo invitado local';

  @override
  String get accountDeleteBtn => 'Eliminar cuenta';

  @override
  String get authTitle => 'Cuenta y sincronización';

  @override
  String get authConnectedAccount => 'Cuenta conectada';

  @override
  String get authCreateAccountTitle => 'Crear cuenta';

  @override
  String get authSignInTitle => 'Inicia sesión en tu cuenta';

  @override
  String get authCreateAccountSubtitle =>
      'Guarda tus plantas y tu historial de riego en la nube para acceder desde cualquier dispositivo.';

  @override
  String get authSignInSubtitle =>
      'Inicia sesión para restaurar tus plantas guardadas.';

  @override
  String get authDisplayNameOptional => 'Nombre visible (opcional)';

  @override
  String get authEmailLabel => 'Correo electrónico';

  @override
  String get authInvalidEmail => 'Introduce un correo electrónico válido.';

  @override
  String get authPasswordLabel => 'Contraseña';

  @override
  String get authPasswordMinChars => 'Al menos 6 caracteres.';

  @override
  String get authForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String authResetEmailSent(String email) {
    return 'Correo de restablecimiento enviado a $email.';
  }

  @override
  String get authEnterEmailFirst => 'Introduce primero tu correo electrónico.';

  @override
  String get authRegisterAndSyncBtn => 'Registrarse y sincronizar';

  @override
  String get authSignInBtn => 'Iniciar sesión';

  @override
  String get authHaveAccountSignIn => '¿Ya tienes una cuenta? Inicia sesión';

  @override
  String get authNewUserCreateAccount => '¿Usuario nuevo? Crea una cuenta';

  @override
  String get authRegisterSuccess => '¡Cuenta creada y plantas sincronizadas!';

  @override
  String get authSignInSuccess => '¡Sesión iniciada con éxito!';

  @override
  String get authErrorEmailInUse =>
      'Este correo ya está en uso. Prueba a iniciar sesión.';

  @override
  String get authErrorInvalidEmail => 'Dirección de correo inválida.';

  @override
  String get authErrorWeakPassword =>
      'La contraseña debe tener al menos 6 caracteres.';

  @override
  String get authErrorInvalidCredential => 'Correo o contraseña incorrectos.';

  @override
  String get authErrorGeneric => 'Se produjo un error de autenticación.';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get notificationFertilizerTag => '(+ Fertilizante / NPK)';

  @override
  String get aboutTitle => 'Acerca de la app';

  @override
  String get aboutSubtitle =>
      'Gestión inteligente de riego, abonado y microclima para plantas de interior, balcón y jardín.';

  @override
  String get aboutKeyFeatures => 'Características principales';

  @override
  String get aboutFeatureSmartTitle => 'Smart Watering Engine';

  @override
  String get aboutFeatureSmartDesc =>
      'Calcula los intervalos de riego mediante evapotranspiración (ET₀), horas de luz, material/volumen de la maceta, sustrato y latencia estacional.';

  @override
  String get aboutFeatureWeatherTitle => 'Clima en vivo y ajuste por lluvia';

  @override
  String get aboutFeatureWeatherDesc =>
      'Compensa automáticamente los intervalos para plantas exteriores sin techo cuando se pronostica lluvia y alerta ante heladas u olas de calor.';

  @override
  String get aboutFeatureFertilizerTitle =>
      'Motor inteligente de abonado (NPK)';

  @override
  String get aboutFeatureFertilizerDesc =>
      'Controla los ciclos de fertilización por categoría de planta y pausa el abonado durante la latencia o el calor extremo.';

  @override
  String get aboutFeatureCalibrationTitle =>
      'Calibración adaptativa y búsqueda botánica';

  @override
  String get aboutFeatureCalibrationDesc =>
      'Ajusta los intervalos base según tu historial de riego y autocompleta ajustes predefinidos por especie botánica.';

  @override
  String get aboutFeatureSyncTitle =>
      'Sincronización híbrida (Sin conexión + Nube)';

  @override
  String get aboutFeatureSyncDesc =>
      'Caché local instantánea sin conexión con sincronización opcional en la nube entre dispositivos.';

  @override
  String get aboutHowSmartWorks => 'Cómo funciona el Smart Engine';

  @override
  String get aboutOpenSourceLicenses => 'Licencias de código abierto';

  @override
  String detailFertilizerRecorded(String name) {
    return 'Abonado registrado para $name';
  }

  @override
  String get detailSmartCareTitle => 'Smart Care Engine';

  @override
  String get detailHowItWorks => '¿Cómo funciona?';

  @override
  String detailSmartSuggestion(int suggested, int base) {
    return 'Según la estación y la exposición, se sugiere regar cada $suggested días (en lugar de $base).';
  }

  @override
  String get detailEnableSmartMode => 'Activar modo inteligente';

  @override
  String get detailFertilizerAdvisorTitle => 'Asesor de fertilización';

  @override
  String get detailMarkFertilized => 'Marcar como abonada';

  @override
  String get detailStatusNeedsWater => 'Necesita agua ahora';

  @override
  String get detailStatusGood => 'Hidratación óptima';

  @override
  String get detailStatusOverdue => 'La fecha prevista de riego ha pasado.';

  @override
  String detailStatusNextIn(int days) {
    return 'Próximo riego en $days días.';
  }

  @override
  String get detailCareInfoTitle => 'Información de cuidado';

  @override
  String get detailFrequency => 'Frecuencia';

  @override
  String detailFrequencySmart(int effective, int base) {
    return '✨ Cada $effective días (base: $base)';
  }

  @override
  String detailFrequencyManual(int days) {
    return 'Cada $days días';
  }

  @override
  String get detailLastWatered => 'Último riego';

  @override
  String get detailLocation => 'Ubicación';

  @override
  String get detailHistoryTitle => 'Historial de riego';

  @override
  String get detailNoHistory => 'No hay registros de riego anteriores.';

  @override
  String detailRecordNumber(int number) {
    return 'Registro #$number';
  }

  @override
  String get detailMarkWateredToday => 'Marcar como regada hoy';

  @override
  String get statsDaysShort => 'd';

  @override
  String get notifChannelImmediateName => 'Recordatorios de riego';

  @override
  String get notifChannelImmediateDesc =>
      'Notificaciones cuando una planta necesita agua';

  @override
  String get notifChannelScheduledName => 'Riegos programados';

  @override
  String get notifChannelScheduledDesc =>
      'Recordatorios automáticos según el calendario de riego';

  @override
  String get notifTitleWatering => '¡Hora de regar! 💧';

  @override
  String notifBodyScheduled(String name) {
    return 'Tu planta «$name» necesita agua hoy.';
  }

  @override
  String get smartInfoTitle => 'Smart Care Engine';

  @override
  String get smartInfoSeasonTitle => 'Se adapta a la estación y la luz solar';

  @override
  String get smartInfoSeasonBody =>
      'Calcula las horas de luz y la evaporación mensual, espaciando automáticamente los riegos en invierno y aumentándolos en verano.';

  @override
  String get smartInfoPotTitle => 'Tiene en cuenta maceta y sustrato';

  @override
  String get smartInfoPotBody =>
      'Sabe que las macetas de barro al sol o la corteza de orquídea se secan mucho más rápido que las macetas de plástico con sustrato rico en turba.';

  @override
  String get smartInfoFertTitle => 'Recomendaciones inteligentes de abono';

  @override
  String get smartInfoFertBody =>
      'Controla los ciclos de riego, sugiere proporciones NPK y diluciones adecuadas, y pausa el abonado en olas de calor (>33°C) o latencia.';

  @override
  String get smartInfoFooter =>
      'Tu intervalo base personalizado sigue siendo siempre la referencia y puedes volver a la programación manual en cualquier momento.';

  @override
  String get smartInfoGotIt => 'Entendido';

  @override
  String get formCommonNameLabel => 'Nombre común (ej. Poto)';

  @override
  String get formCommonNameRequired => 'Introduce un nombre.';

  @override
  String get formSpeciesLabel => 'Especie / Nombre botánico';

  @override
  String get formBaseIntervalLabel => 'Intervalo base de referencia (días)';

  @override
  String get formManualIntervalLabel => 'Frecuencia de riego (días)';

  @override
  String get formIntervalRequired => 'Introduce los días.';

  @override
  String get formIntervalInvalid => 'Introduce un número válido (> 0).';

  @override
  String get formLocationTitle => 'Ubicación de la planta';

  @override
  String get formSmartEngineTitle => 'Smart Care Engine';

  @override
  String get formSmartEngineSubtitle =>
      'Ajusta dinámicamente los días de riego según la estación, maceta y sustrato, y controla las necesidades de abono.';

  @override
  String formSmartPreviewDays(int days) {
    return 'Intervalo calculado ahora: $days días';
  }

  @override
  String get formPlantCategoryLabel => 'Categoría de planta';

  @override
  String get plantTypeStandard => 'Estándar / Mediterránea';

  @override
  String get plantTypeTropical => 'Tropical / Follaje';

  @override
  String get plantTypeSucculent => 'Suculenta / Cactus';

  @override
  String get plantTypeBulb => 'Bulbo de flor';

  @override
  String get plantTypeWoody => 'Leñosa / Conífera / Bonsái';

  @override
  String get envPot => 'En maceta';

  @override
  String get envGround => 'En suelo';

  @override
  String get formPotMaterialLabel => 'Material de la maceta';

  @override
  String get potPlastic => 'Plástico';

  @override
  String get potTerracotta => 'Terracota (Barro)';

  @override
  String get potGlazedCeramic => 'Cerámica esmaltada';

  @override
  String get potFabric => 'Maceta geotextil';

  @override
  String get formSoilLabel => 'Tierra / Sustrato';

  @override
  String get soilBalanced => 'Sustrato universal equilibrado';

  @override
  String get soilInorganic => 'Mineral / Drenante (Suculentas)';

  @override
  String get soilBarkOrchid => 'Corteza de pino (Orquídeas)';

  @override
  String get soilPeatHeavy => 'Rico en turba (Retiene humedad)';

  @override
  String get soilSandyCoastal => 'Arenoso / Costero';

  @override
  String get soilClayHeavy => 'Arcilloso / Pesado';

  @override
  String get soilRockyChalky => 'Pedregoso / Calcáreo';

  @override
  String formPotVolume(String volume) {
    return 'Volumen de maceta: $volume L';
  }

  @override
  String formRootDepth(int cm) {
    return 'Profundidad de raíz: $cm cm';
  }

  @override
  String get formMulchLabel => 'Acolchado superficial (Mulch) aplicado';

  @override
  String get formShelteredLabel =>
      'Bajo techo / toldo (protegida de la lluvia)';

  @override
  String get formDormantLabel => 'La planta está actualmente en latencia';

  @override
  String get tourTitle => 'Guía rápida';

  @override
  String get tourStep1Title => '1. Añade tus plantas';

  @override
  String get tourStep1Desc =>
      'Pulsa «Nueva planta» abajo a la derecha. Escribe un nombre o especie y la app sugerirá automáticamente el sustrato y los intervalos de riego.';

  @override
  String get tourStep2Title => '2. Riego rápido y gestos';

  @override
  String get tourStep2Desc =>
      'Pulsa el icono de gota en cualquier tarjeta (o desliza a la derecha en la vista de lista) para registrar un riego. Desliza a la izquierda para eliminar.';

  @override
  String get tourStep3Title => '3. Smart Engine y fertilización (NPK)';

  @override
  String get tourStep3Desc =>
      'El motor inteligente considera el clima local (ET₀, lluvia, heladas), el material de la maceta y muestra una insignia «NPK» cuando toca abonar.';

  @override
  String get tourStep4Title => '4. Sin conexión y Nube opcional';

  @override
  String get tourStep4Desc =>
      '¡No necesitas cuenta para empezar! Cuando quieras, pulsa el icono de perfil arriba a la derecha para sincronizar entre dispositivos.';

  @override
  String get tourBack => 'Atrás';

  @override
  String get tourSkip => 'Omitir';

  @override
  String get tourNext => 'Siguiente';

  @override
  String get tourStart => '¡Empezar!';

  @override
  String weatherMetricsLine(int humidity, int wind, String et0) {
    return 'Humedad $humidity% • Viento $wind km/h • ET₀ $et0 mm';
  }

  @override
  String get weatherRefresh => 'Actualizar';

  @override
  String weatherFrostAlertSensitive(int temp, int count) {
    return '¡Riesgo de helada ($temp°C)! Tienes $count plantas exteriores sensibles — protégelas.';
  }

  @override
  String weatherFrostAlertGeneral(int temp) {
    return 'Temperaturas bajas ($temp°C) — revisa las plantas exteriores sensibles.';
  }

  @override
  String weatherHeatwaveAlert(int temp) {
    return 'Ola de calor ($temp°C) — riega a primera hora, da sombra y pausa el abonado.';
  }

  @override
  String weatherRainAlert(String rain) {
    return 'Lluvia prevista (~$rain mm) — revisa las plantas exteriores antes de regar.';
  }

  @override
  String get weatherSelectLocation => 'Seleccionar ubicación';

  @override
  String get weatherSearchCityHint =>
      'Buscar ciudad (ej. Madrid, Barcelona, Atenas)...';

  @override
  String get samplePothosName => 'Poto (Demo)';

  @override
  String get sampleMonsteraName => 'Monstera (Demo)';

  @override
  String get sampleSeaDaffodilName => 'Azucena de mar (Demo)';

  @override
  String wateredMultipleSuccess(int count) {
    return '¡$count plantas regadas!';
  }

  @override
  String get listViewTooltip => 'Vista de lista';

  @override
  String get gridViewTooltip => 'Vista de cuadrícula';

  @override
  String get lightModeTooltip => 'Modo claro';

  @override
  String get darkModeTooltip => 'Modo oscuro';

  @override
  String get sortTooltip => 'Ordenar';

  @override
  String get moreTooltip => 'Más';

  @override
  String get lightModeMenu => 'Modo claro';

  @override
  String get darkModeMenu => 'Modo oscuro';

  @override
  String get languageMenu => 'Idioma';

  @override
  String thirstyCountText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plantas necesitan agua',
      one: '1 planta necesita agua',
    );
    return '$_temp0';
  }

  @override
  String waterAllBtn(int count) {
    return 'Regar todas ($count)';
  }

  @override
  String get welcomeTitle => '¡Bienvenido a Plant Tracker!';

  @override
  String get welcomeSubtitle =>
      'Tu asistente inteligente de riego y fertilización.';

  @override
  String get welcomeStep1 =>
      'Añade una planta (o elige una especie de los ajustes botánicos).';

  @override
  String get welcomeStep2 =>
      'Configura ubicación, maceta y sustrato para programar según el clima.';

  @override
  String get welcomeStep3 =>
      'Recibe recordatorios por la mañana cuando toque regar o abonar (NPK).';

  @override
  String get welcomeAddFirstBtn => 'Añadir tu primera planta';

  @override
  String get welcomeTryDemoBtn => 'Probar con 3 plantas de ejemplo (Demo)';

  @override
  String get fertilizerDueTooltip => '¡Toca abonar!';
}
