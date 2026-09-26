// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Paperly';

  @override
  String get tagline => 'Todo lo que necesitas para trabajar con documentos.';

  @override
  String get navHome => 'Inicio';

  @override
  String get navFiles => 'Archivos';

  @override
  String get navTools => 'Herramientas';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonDone => 'Listo';

  @override
  String get commonOpen => 'Abrir';

  @override
  String get commonShare => 'Compartir';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonRename => 'Cambiar nombre';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonApply => 'Aplicar';

  @override
  String get commonCopy => 'Copiar';

  @override
  String get commonCopied => 'Copiado al portapapeles';

  @override
  String get commonSeeAll => 'Ver todo';

  @override
  String get commonManage => 'Gestionar';

  @override
  String get commonSearch => 'Buscar';

  @override
  String get commonNext => 'Siguiente';

  @override
  String get commonBack => 'Atrás';

  @override
  String get commonUndo => 'Deshacer';

  @override
  String get commonRedo => 'Rehacer';

  @override
  String get commonSaveToDevice => 'Guardar en el dispositivo';

  @override
  String get commonSavedToDevice => 'Guardado en tu dispositivo';

  @override
  String get commonAllPages => 'Todas las páginas';

  @override
  String commonPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count páginas', one: '1 página');
    return '$_temp0';
  }

  @override
  String commonPageOf(int page, int total) {
    return 'Página $page de $total';
  }

  @override
  String get commonNotAvailable => 'Aún no disponible';

  @override
  String get commonRequiresNetwork => 'Requiere internet';

  @override
  String get commonOnDevice => 'En el dispositivo';

  @override
  String get commonLearnMore => 'Más información';

  @override
  String get commonYes => 'Sí';

  @override
  String get commonNo => 'No';

  @override
  String get commonOptional => 'Opcional';

  @override
  String get commonSelectDocument => 'Elige un documento';

  @override
  String get commonImportFromDevice => 'Importar del dispositivo';

  @override
  String get commonNoDocumentsYet => 'Aún no hay documentos en tu biblioteca';

  @override
  String commonFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count seleccionados', one: '1 seleccionado');
    return '$_temp0';
  }

  @override
  String get profileTooltip => 'Tu Paperly';

  @override
  String get profileTitle => 'Tu Paperly';

  @override
  String get profilePlanFree => 'Plan gratuito';

  @override
  String get profilePlanPremium => 'Paperly Pro';

  @override
  String profileCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Quedan $count operaciones gratis', one: 'Queda 1 operación gratis', zero: 'No quedan operaciones gratis');
    return '$_temp0';
  }

  @override
  String get profileNoAccount => 'No necesitas cuenta. Tus documentos se quedan en este dispositivo salvo que elijas una función en la nube.';

  @override
  String get homeSearchHint => 'Buscar documentos, herramientas, escaneos...';

  @override
  String get homeQuickActions => 'Acciones rápidas';

  @override
  String get homeOnDevice => 'En el dispositivo';

  @override
  String get qaScan => 'Escanear';

  @override
  String get qaOpenPdf => 'Abrir PDF';

  @override
  String get qaSign => 'Firmar';

  @override
  String get qaEdit => 'Editar PDF';

  @override
  String get homeAskTitle => 'Pregunta a tu PDF';

  @override
  String get homeAskBody => 'Resume archivos complejos, localiza cláusulas o haz preguntas sobre cualquier documento.';

  @override
  String get homeAskActions => 'Buscar tareas pendientes';

  @override
  String get homeRecent => 'Documentos recientes';

  @override
  String get homePopularTools => 'Herramientas populares';

  @override
  String get homeUtilitySuite => 'Caja de herramientas';

  @override
  String get homeStorageTitle => 'Biblioteca de Paperly';

  @override
  String homeStorageUsed(String size) {
    return '$size usados en este dispositivo';
  }

  @override
  String get homeEmptyTitle => 'Tu espacio de trabajo está listo';

  @override
  String get homeEmptyBody => 'Abre un PDF o escanea tu primer documento. Todo se queda en este dispositivo.';

  @override
  String get filesTitle => 'Archivos';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count archivos', one: '1 archivo');
    return '$_temp0';
  }

  @override
  String get filesSearchHint => 'Buscar archivos, carpetas, etiquetas…';

  @override
  String filesDeviceStorage(String free) {
    return 'Almacenamiento del dispositivo ($free libres)';
  }

  @override
  String get filesLocalOnly => 'Solo local';

  @override
  String get filterAll => 'Todos';

  @override
  String get filterPdfs => 'PDF';

  @override
  String get filterScans => 'Escaneos';

  @override
  String get filterConverted => 'Convertidos';

  @override
  String get filterSigned => 'Firmados';

  @override
  String get filterFavorites => 'Favoritos';

  @override
  String get filesQuickFolders => 'Carpetas rápidas';

  @override
  String get filesNewFolder => 'Nueva carpeta';

  @override
  String get filesFolderName => 'Nombre de la carpeta';

  @override
  String filesFolderFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count archivos', one: '1 archivo', zero: 'Vacía');
    return '$_temp0';
  }

  @override
  String get filesRecentDocuments => 'Documentos recientes';

  @override
  String get filesAddDocument => 'Añadir documento';

  @override
  String get filesListView => 'Vista de lista';

  @override
  String get filesGridView => 'Vista de cuadrícula';

  @override
  String get filesSort => 'Ordenar';

  @override
  String get sortRecent => 'Abiertos recientemente';

  @override
  String get sortOldest => 'Más antiguos';

  @override
  String get sortNameAz => 'Nombre A–Z';

  @override
  String get sortNameZa => 'Nombre Z–A';

  @override
  String get sortLargest => 'Más grandes';

  @override
  String get sortSmallest => 'Más pequeños';

  @override
  String get filesEmptyTitle => 'Aún no hay archivos';

  @override
  String get filesEmptyBody => 'Importa un PDF desde tu dispositivo o escanea un documento para empezar.';

  @override
  String get filesNoResultsTitle => 'Sin resultados';

  @override
  String filesNoResultsBody(String query) {
    return 'Nada coincide con «$query». Prueba otro nombre, etiqueta o categoría.';
  }

  @override
  String get filesAllFolders => 'Todos los archivos';

  @override
  String get filesDeleteFolder => 'Eliminar carpeta';

  @override
  String get filesDeleteFolderBody => 'Se elimina la carpeta. Los documentos que contiene siguen en tu biblioteca.';

  @override
  String get docActionOpen => 'Abrir';

  @override
  String get docActionRename => 'Cambiar nombre';

  @override
  String get docActionFavorite => 'Añadir a favoritos';

  @override
  String get docActionUnfavorite => 'Quitar de favoritos';

  @override
  String get docActionShare => 'Compartir';

  @override
  String get docActionDuplicate => 'Duplicar';

  @override
  String get docActionMove => 'Mover a carpeta';

  @override
  String get docActionTags => 'Categoría y etiquetas';

  @override
  String get docActionDetails => 'Detalles';

  @override
  String get docActionDelete => 'Eliminar';

  @override
  String get docActionSaveToDevice => 'Guardar una copia en el dispositivo';

  @override
  String get docRenameTitle => 'Cambiar nombre del documento';

  @override
  String get docRenameHint => 'Nombre del documento';

  @override
  String get docDeleteTitle => '¿Eliminar este documento?';

  @override
  String docDeleteBody(String name) {
    return '«$name» se eliminará de Paperly de forma permanente. Las copias guardadas en otros lugares no se ven afectadas.';
  }

  @override
  String get docMoveTitle => 'Mover a carpeta';

  @override
  String get docMoveNone => 'Sin carpeta';

  @override
  String get docDuplicated => 'Copia creada';

  @override
  String get docDetailsTitle => 'Detalles del documento';

  @override
  String get docDetailsName => 'Nombre';

  @override
  String get docDetailsSize => 'Tamaño';

  @override
  String get docDetailsPages => 'Páginas';

  @override
  String get docDetailsType => 'Tipo';

  @override
  String get docDetailsCreated => 'Añadido';

  @override
  String get docDetailsModified => 'Modificado';

  @override
  String get docDetailsOpened => 'Última apertura';

  @override
  String get docDetailsSource => 'Origen';

  @override
  String get docDetailsCategory => 'Categoría';

  @override
  String get docDetailsTags => 'Etiquetas';

  @override
  String get docDetailsLocation => 'Guardado en';

  @override
  String get docDetailsLocationValue => 'Biblioteca privada de Paperly (este dispositivo)';

  @override
  String get docTagsTitle => 'Categoría y etiquetas';

  @override
  String get docTagsHint => 'Añade etiquetas separadas por comas';

  @override
  String get docCategoryNone => 'Sin categoría';

  @override
  String docCategorySuggested(String category) {
    return 'Sugerencia: $category';
  }

  @override
  String get tagEncrypted => 'Cifrado';

  @override
  String get tagSigned => 'Firmado';

  @override
  String get tagOcr => 'OCR listo';

  @override
  String get tagScanned => 'Escaneado';

  @override
  String get tagConverted => 'Convertido';

  @override
  String get tagEdited => 'Editado';

  @override
  String get categoryReceipts => 'Recibos';

  @override
  String get categoryInvoices => 'Facturas';

  @override
  String get categoryContracts => 'Contratos';

  @override
  String get categoryIdDocuments => 'Documentos de identidad';

  @override
  String get categorySchool => 'Estudios';

  @override
  String get categoryWork => 'Trabajo';

  @override
  String get categoryForms => 'Formularios';

  @override
  String get categoryBooks => 'Libros';

  @override
  String get categoryOther => 'Otros';

  @override
  String get sourceImported => 'Importado';

  @override
  String get sourceScan => 'Escaneo';

  @override
  String get sourceConverted => 'Convertido';

  @override
  String get sourceSigned => 'Firmado';

  @override
  String get sourceEdited => 'Editado';

  @override
  String get sourceMerged => 'Unido';

  @override
  String get sourceSplit => 'Dividido';

  @override
  String get sourceCompressed => 'Comprimido';

  @override
  String get sourceOcr => 'OCR';

  @override
  String get sourceRedacted => 'Censurado';

  @override
  String get sourceProtected => 'Protegido';

  @override
  String get toolsTitle => 'Todas las herramientas';

  @override
  String toolsSubtitle(int count) {
    return '$count herramientas de documentos, sin conexión primero';
  }

  @override
  String get toolsProFree => 'PRO Y GRATIS';

  @override
  String get toolsSearchHint => 'Buscar herramientas (p. ej. comprimir, firmar, ocr)';

  @override
  String toolsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count HERRAMIENTAS', one: '1 HERRAMIENTA');
    return '$_temp0';
  }

  @override
  String get toolsNoResults => 'Ninguna herramienta coincide con tu búsqueda';

  @override
  String get toolsRecent => 'Usadas recientemente';

  @override
  String get toolDisabledNeedsBackend => 'Requiere el servicio en la nube de Paperly (no configurado)';

  @override
  String get toolDisabledNotReady => 'Próximamente';

  @override
  String get catRead => 'Leer';

  @override
  String get catCreate => 'Crear y capturar';

  @override
  String get catEdit => 'Editar y marcar';

  @override
  String get catSign => 'Firmar y rellenar';

  @override
  String get catOrganize => 'Organizar páginas';

  @override
  String get catOptimize => 'Optimizar y reparar';

  @override
  String get catConvert => 'Conversión de archivos';

  @override
  String get catSecurity => 'Privacidad y seguridad';

  @override
  String get catDesign => 'Diseño del documento';

  @override
  String get catSmart => 'IA y OCR';

  @override
  String get chipAll => 'Todas';

  @override
  String get chipCreate => 'Crear';

  @override
  String get chipEdit => 'Editar';

  @override
  String get chipConvert => 'Convertir';

  @override
  String get chipOptimize => 'Optimizar';

  @override
  String get chipOrganize => 'Organizar';

  @override
  String get chipSecurity => 'Seguridad';

  @override
  String get chipSmart => 'Inteligente';

  @override
  String get toolReader => 'Lector de PDF';

  @override
  String get toolReaderSub => 'Abre y lee cualquier PDF';

  @override
  String get toolReadAloud => 'Leer en voz alta';

  @override
  String get toolReadAloudSub => 'Escucha un PDF con las voces del dispositivo';

  @override
  String get toolReadingMode => 'Modo lectura';

  @override
  String get toolReadingModeSub => 'Lectura limpia a pantalla completa, con modo nocturno';

  @override
  String get toolScan => 'Escanear a PDF';

  @override
  String get toolScanSub => 'Escanea documentos de varias páginas con la cámara';

  @override
  String get toolHighSpeedScan => 'Escaneo rápido';

  @override
  String get toolHighSpeedScanSub => 'Captura automática de una pila de páginas, sin tocar';

  @override
  String get toolIdScan => 'Escanear identificación';

  @override
  String get toolIdScanSub => 'Ambas caras de un documento de identidad en una página';

  @override
  String get toolReceiptScan => 'Escanear recibo';

  @override
  String get toolReceiptScanSub => 'Captura recibos y extrae los totales';

  @override
  String get toolBookScan => 'Escanear libro';

  @override
  String get toolBookScanSub => 'Escanear libros abiertos y separar las páginas enfrentadas';

  @override
  String get toolImageToPdf => 'Imagen a PDF';

  @override
  String get toolImageToPdfSub => 'Convierte JPG, PNG y WEBP a PDF';

  @override
  String get toolTextToPdf => 'Texto a PDF';

  @override
  String get toolTextToPdfSub => 'Escribe o pega texto en un PDF limpio';

  @override
  String get toolWebToPdf => 'Página web a PDF';

  @override
  String get toolWebToPdfSub => 'Guarda una página web pública como PDF';

  @override
  String get toolEditText => 'Editar PDF';

  @override
  String get toolEditTextSub => 'Cambiar texto, añadir texto e imágenes';

  @override
  String get toolAnnotate => 'Anotar PDF';

  @override
  String get toolAnnotateSub => 'Resaltar, dibujar, notas, formas y sellos';

  @override
  String get toolAddImage => 'Añadir imagen';

  @override
  String get toolAddImageSub => 'Coloca y redimensiona imágenes en las páginas';

  @override
  String get toolWhiteout => 'Corrector blanco';

  @override
  String get toolWhiteoutSub => 'Tapa contenido visualmente (no es una censura segura)';

  @override
  String get toolSign => 'Firmar PDF';

  @override
  String get toolSignSub => 'Dibuja, escribe o importa tu firma';

  @override
  String get toolFillForms => 'Rellenar formularios';

  @override
  String get toolFillFormsSub => 'Completa formularios PDF interactivos';

  @override
  String get toolMerge => 'Unir PDF';

  @override
  String get toolMergeSub => 'Combina varios PDF en uno';

  @override
  String get toolSplit => 'Dividir PDF';

  @override
  String get toolSplitSub => 'Separa por páginas o intervalos';

  @override
  String get toolOrganize => 'Organizar páginas';

  @override
  String get toolOrganizeSub => 'Reordena, gira, duplica o elimina';

  @override
  String get toolExtractPages => 'Extraer páginas';

  @override
  String get toolExtractPagesSub => 'Exporta las páginas elegidas a un nuevo PDF';

  @override
  String get toolCompress => 'Comprimir PDF';

  @override
  String get toolCompressSub => 'Reducir un PDF para enviarlo por correo o subirlo';

  @override
  String get toolFlatten => 'Aplanar PDF';

  @override
  String get toolFlattenSub => 'Integra anotaciones y formularios en las páginas';

  @override
  String get toolRepair => 'Reparar PDF';

  @override
  String get toolRepairSub => 'Reconstruye la estructura de un archivo dañado';

  @override
  String get toolPdfToJpg => 'PDF a JPG';

  @override
  String get toolPdfToJpgSub => 'Exporta las páginas como imágenes JPEG';

  @override
  String get toolPdfToPng => 'PDF a PNG';

  @override
  String get toolPdfToPngSub => 'Exporta las páginas como PNG sin pérdida';

  @override
  String get toolPdfToText => 'PDF a texto';

  @override
  String get toolPdfToTextSub => 'Exporta la capa de texto como TXT';

  @override
  String get toolOfficeToPdf => 'Office a PDF';

  @override
  String get toolOfficeToPdfSub => 'Convertir archivos de Word, Excel y PowerPoint a PDF';

  @override
  String get toolPdfToOffice => 'PDF a Office';

  @override
  String get toolPdfToOfficeSub => 'Convertir un PDF a Word, Excel o PowerPoint editables';

  @override
  String get toolProtect => 'Proteger PDF';

  @override
  String get toolProtectSub => 'Añade cifrado AES-256 con contraseña';

  @override
  String get toolUnlock => 'Desbloquear PDF';

  @override
  String get toolUnlockSub => 'Quita la protección con la contraseña correcta';

  @override
  String get toolRedact => 'Censurar PDF';

  @override
  String get toolRedactSub => 'Tachar y eliminar para siempre el contenido sensible';

  @override
  String get toolMetadata => 'Quitar metadatos';

  @override
  String get toolMetadataSub => 'Ver o quitar autor, título y otras propiedades';

  @override
  String get toolWatermark => 'Marca de agua';

  @override
  String get toolWatermarkSub => 'Añadir CONFIDENCIAL, BORRADOR o tu propio texto';

  @override
  String get toolPageNumbers => 'Números de página';

  @override
  String get toolPageNumbersSub => 'Añadir números de página personalizados en cualquier posición';

  @override
  String get toolHeaderFooter => 'Encabezado y pie';

  @override
  String get toolHeaderFooterSub => 'Añadir texto, logotipos, fechas y números de página a encabezados o pies';

  @override
  String get toolStamp => 'Sellos';

  @override
  String get toolStampSub => 'Poner sellos de aprobación, revisión, borrador o personalizados en tu PDF';

  @override
  String get toolOcr => 'Texto OCR';

  @override
  String get toolOcrSub => 'Extrae texto editable de los escaneos';

  @override
  String get toolSearchable => 'PDF con búsqueda';

  @override
  String get toolSearchableSub => 'Hacer que las páginas escaneadas se puedan buscar y copiar';

  @override
  String get toolTranslate => 'Traducir';

  @override
  String get toolTranslateSub => 'Traducir el texto de un PDF a otro idioma';

  @override
  String get toolAskPdf => 'Preguntar al PDF';

  @override
  String get toolAskPdfSub => 'Haz preguntas y obtén respuestas con referencias de página';

  @override
  String get toolSummarize => 'Resumir PDF';

  @override
  String get toolSummarizeSub => 'Frases clave, fechas e importes con sus páginas';

  @override
  String get toolCompare => 'Comparar PDF';

  @override
  String get toolCompareSub => 'Comparar dos PDF y ver qué cambió';

  @override
  String get toolExtractTables => 'Extraer tablas';

  @override
  String get toolExtractTablesSub => 'Exportar las tablas de un PDF a CSV';

  @override
  String get toolStudy => 'Herramientas de estudio con IA';

  @override
  String get toolStudySub => 'Apuntes, tarjetas, cuestionarios y práctica de examen a partir de un PDF';

  @override
  String get toolMultiAi => 'Preguntar a varios PDF';

  @override
  String get toolMultiAiSub => 'Hacer una pregunta sobre varios PDF';

  @override
  String get toolReceiptExtract => 'Extracción de recibos';

  @override
  String get toolReceiptExtractSub => 'Comercio, fecha, total e impuesto a CSV';

  @override
  String get badgeHd => 'HD';

  @override
  String get badgeEsign => 'FIRMA';

  @override
  String get badgeOnDevice => 'En el dispositivo';

  @override
  String get badgeAes => 'AES-256';

  @override
  String get badgeAi => 'Copiloto IA';

  @override
  String get badgeCloud => 'Nube';

  @override
  String get badgeNew => 'NUEVO';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSubtitle => 'Preferencias, privacidad y procesamiento en el dispositivo';

  @override
  String get settingsPlanFree => 'Gratis';

  @override
  String get settingsPlanPro => 'Miembro Pro';

  @override
  String get settingsStatDocs => 'Documentos';

  @override
  String get settingsStatExports => 'Exportaciones';

  @override
  String get settingsStatCloud => 'Subidas a la nube';

  @override
  String get settingsStatCloudValue => 'Desactivadas';

  @override
  String get settingsStatCloudOn => 'Con permiso';

  @override
  String get settingsUpgrade => 'Mejorar';

  @override
  String get settingsManage => 'Gestionar';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsTheme => 'Tema de la interfaz';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsDocuments => 'Documentos y conversión';

  @override
  String get settingsViewerMode => 'Modo de visualización';

  @override
  String get viewerContinuous => 'Desplazamiento continuo';

  @override
  String get viewerHorizontal => 'Páginas horizontales';

  @override
  String get viewerSingle => 'Una página';

  @override
  String get settingsSaveLocation => 'Ubicación de guardado';

  @override
  String get settingsScanQuality => 'Calidad de captura';

  @override
  String get scanQualityStandard => 'Estándar (150 DPI)';

  @override
  String get scanQualityHigh => 'Alta (200 DPI)';

  @override
  String get scanQualityMax => 'Máxima (300 DPI)';

  @override
  String get settingsCompression => 'Compresión PDF predeterminada';

  @override
  String get compressionLight => 'Ligera';

  @override
  String get compressionBalanced => 'Equilibrada';

  @override
  String get compressionMaximum => 'Máxima';

  @override
  String get settingsOcrLanguage => 'Idioma del OCR';

  @override
  String get ocrAuto => 'Automático';

  @override
  String get langEnglish => 'Inglés';

  @override
  String get langFrench => 'Francés';

  @override
  String get langArabic => 'Árabe';

  @override
  String get langSpanish => 'Español';

  @override
  String get langGerman => 'Alemán';

  @override
  String get langItalian => 'Italiano';

  @override
  String get settingsPrivacy => 'Privacidad y seguridad';

  @override
  String get settingsLocalFirst => 'Local primero';

  @override
  String get settingsCloudProcessing => 'Procesamiento en la nube';

  @override
  String get settingsCloudProcessingSub => 'Permitir IA y conversión en la nube, preguntando cada vez';

  @override
  String get settingsCloudNote =>
      'Los documentos se procesan en este dispositivo. Solo se envía contenido al servicio de Paperly cuando inicias una función de IA o de conversión en la nube y lo confirmas.';

  @override
  String get settingsAutoPurge => 'Borrar archivos temporales';

  @override
  String get settingsAutoPurgeSub => 'Elimina los archivos temporales de Paperly de más de 24 horas al abrir o volver a la app';

  @override
  String get settingsStorage => 'Espacio ocupado';

  @override
  String settingsStorageSub(String size) {
    return '$size de archivos temporales';
  }

  @override
  String get settingsClear => 'Borrar';

  @override
  String settingsCleared(String size) {
    return 'Se liberaron $size';
  }

  @override
  String get settingsSmartCategories => 'Categorías inteligentes';

  @override
  String get settingsSmartCategoriesSub => 'Sugiere categorías en el dispositivo a partir de nombres y texto';

  @override
  String get settingsAdPrivacy => 'Opciones de privacidad de anuncios';

  @override
  String get settingsAdPrivacySub => 'Revisa tu consentimiento publicitario';

  @override
  String get settingsAi => 'Preferencias del copiloto IA';

  @override
  String get settingsAiEngine => 'Motor de IA';

  @override
  String get settingsAiEngineCloud => 'Nube de Paperly (pregunta antes de enviar)';

  @override
  String get settingsAiEngineOff => 'No configurado — solo búsqueda de pasajes en el dispositivo';

  @override
  String get settingsAiRetention => 'Política de retención de datos';

  @override
  String get settingsAiRetentionValue => 'Sin entrenamiento con tus archivos';

  @override
  String get settingsAiConsentReset => 'Restablecer consentimiento de IA';

  @override
  String get settingsGeneral => 'General y legal';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Idioma del sistema';

  @override
  String get settingsHelp => 'Ayuda y soporte';

  @override
  String get settingsPrivacyPolicy => 'Política de privacidad';

  @override
  String get settingsTerms => 'Condiciones del servicio';

  @override
  String get settingsAbout => 'Acerca de Paperly';

  @override
  String get settingsReading => 'Lectura';

  @override
  String get settingsKeepAwake => 'Mantener la pantalla encendida al leer';

  @override
  String get settingsNightReading => 'Filtro de lectura nocturna';

  @override
  String get settingsNightReadingSub => 'Oscurece las páginas en pantalla; los archivos nunca se modifican';

  @override
  String settingsVersion(String version) {
    return 'Paperly para Android • v$version';
  }

  @override
  String get settingsFooter => 'Arquitectura local primero • Tus documentos se quedan en tu dispositivo';

  @override
  String get settingsPremiumState => 'Anuncios y Premium';

  @override
  String get settingsPremiumActive => 'Pro activo — sin anuncios y operaciones ilimitadas';

  @override
  String get settingsDebugPremium => 'Desarrollador: simular Pro';

  @override
  String get aboutTitle => 'Acerca de Paperly';

  @override
  String get aboutBody => 'Paperly es un espacio de trabajo documental local para leer, escanear, editar, firmar y convertir PDF.';

  @override
  String get aboutLicenses => 'Licencias de código abierto';

  @override
  String get helpTitle => 'Ayuda y soporte';

  @override
  String get helpFaqOpen => '¿Cómo abro un PDF desde otra app?';

  @override
  String get helpFaqOpenA => 'Elige «Abrir con» o «Compartir» en cualquier app y selecciona Paperly. El archivo se copia en tu biblioteca privada de Paperly.';

  @override
  String get helpFaqCredits => '¿Qué son las operaciones gratis?';

  @override
  String get helpFaqCreditsA =>
      'Leer, buscar y añadir marcadores siempre es gratis. Crear un documento nuevo (escanear, unir, comprimir…) usa una operación gratis. Empiezas con 3; mira un anuncio corto para desbloquear 2 más o hazte Pro para uso ilimitado.';

  @override
  String get helpFaqPrivacy => '¿Se suben mis documentos?';

  @override
  String get helpFaqPrivacyA => 'No. Todo funciona en tu dispositivo. Solo la IA y la conversión en la nube envían contenido, y únicamente después de que lo confirmes.';

  @override
  String get helpFaqRedact => '¿La censura es permanente?';

  @override
  String get helpFaqRedactA => 'Sí. Las páginas censuradas se reconstruyen como imágenes sin las zonas marcadas y Paperly comprueba que el texto ya no se puede extraer.';

  @override
  String get helpContact => 'Contactar con soporte';

  @override
  String get splashLoading => 'Preparando tu espacio de trabajo';

  @override
  String get onbSkip => 'Omitir';

  @override
  String get onbGetStarted => 'Empezar';

  @override
  String get onbPrivacyTitle => 'Tus documentos son tuyos';

  @override
  String get onbPrivacyBody => 'Paperly funciona en tu dispositivo. No se sube nada salvo que elijas una función en la nube, y antes se te preguntará.';

  @override
  String get onbScanTitle => 'Escanea lo que sea al instante';

  @override
  String get onbScanBody => 'Detecta los bordes, corrige la perspectiva, limpia y exporta PDF nítidos de varias páginas.';

  @override
  String get onbAiTitle => 'Pregunta a tus documentos';

  @override
  String get onbAiBody => 'Encuentra respuestas con número de página, resume archivos largos y estudia mejor.';

  @override
  String get errFileNotFound => 'No se encontró el archivo. Puede que se haya movido o eliminado.';

  @override
  String get errPermissionDenied => 'Paperly no tiene permiso para hacer eso.';

  @override
  String get errUnsupportedFile => 'Este tipo de archivo no es compatible.';

  @override
  String get errCorruptPdf => 'Este PDF parece dañado y no se pudo abrir.';

  @override
  String get errEncryptedPdf => 'Este PDF está protegido con contraseña.';

  @override
  String get errIncorrectPassword => 'La contraseña es incorrecta.';

  @override
  String get errOutOfStorage => 'No hay suficiente espacio en este dispositivo.';

  @override
  String get errFileTooLarge => 'Este archivo es demasiado grande para procesarlo en este dispositivo.';

  @override
  String get errProcessingFailed => 'Algo salió mal durante el procesamiento. Tu archivo original no ha cambiado.';

  @override
  String get errConversionFailed => 'La conversión no se completó. Tu archivo original no ha cambiado.';

  @override
  String get errOcrFailed => 'No se pudo reconocer el texto de este documento.';

  @override
  String get errCameraUnavailable => 'La cámara no está disponible ahora.';

  @override
  String get errAiUnavailable => 'La IA no está disponible. El servicio de Paperly no está configurado o no responde.';

  @override
  String get errAdUnavailable => 'Anuncio no disponible.';

  @override
  String get errNetworkUnavailable => 'Sin conexión a internet.';

  @override
  String get errNotSmaller => 'Este PDF ya está bien optimizado; comprimirlo no lo haría más pequeño. Se conservó tu archivo tal cual.';

  @override
  String get errCancelled => 'Cancelado.';

  @override
  String get errInsufficientCredits => 'Te has quedado sin operaciones gratis.';

  @override
  String get errBillingUnavailable => 'Las suscripciones no están disponibles en este dispositivo ahora mismo.';

  @override
  String get errRedactionVerification => 'No se pudo verificar la censura, así que no se guardó nada.';

  @override
  String get errTitle => 'Algo salió mal';

  @override
  String get permCameraTitle => 'Se necesita acceso a la cámara';

  @override
  String get permCameraBody => 'Paperly usa la cámara solo para escanear documentos. Las fotos se quedan en este dispositivo.';

  @override
  String get permOpenSettings => 'Abrir ajustes';

  @override
  String get permDeniedTitle => 'Permiso denegado';

  @override
  String get pickerTitle => 'Elige un documento';

  @override
  String get pickerTitleMulti => 'Elige documentos';

  @override
  String get pickerLibrary => 'De tu biblioteca';

  @override
  String pickerUseSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count documentos', one: '1 documento');
    return 'Usar $_temp0';
  }

  @override
  String get processingTitle => 'Procesando…';

  @override
  String processingPage(int page, int total) {
    return 'Procesando página $page de $total';
  }

  @override
  String get processingSaving => 'Guardando tu documento…';

  @override
  String get successTitle => '¡Listo!';

  @override
  String get successSavedToLibrary => 'Guardado en tu biblioteca de Paperly';

  @override
  String successFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count archivos creados', one: '1 archivo creado');
    return '$_temp0';
  }

  @override
  String get viewerGoToPage => 'Ir a la página';

  @override
  String get viewerGo => 'Ir';

  @override
  String get viewerPages => 'Páginas';

  @override
  String get viewerBookmarks => 'Marcadores';

  @override
  String get viewerOutline => 'Índice';

  @override
  String get viewerNoBookmarks => 'Aún no hay marcadores';

  @override
  String get viewerNoBookmarksBody => 'Toca el icono de marcador mientras lees para guardar una página.';

  @override
  String get viewerNoOutline => 'Este documento no tiene índice';

  @override
  String get viewerExitReading => 'Salir del modo lectura';

  @override
  String get viewerLockOrientation => 'Bloquear orientación';

  @override
  String get viewerMoreTools => 'Más herramientas';

  @override
  String get viewerPrint => 'Imprimir';

  @override
  String get viewerOpenLink => '¿Abrir enlace externo?';

  @override
  String get viewerReadingProgress => 'Progreso de lectura';

  @override
  String get viewerAddBookmark => 'Marcar esta página';

  @override
  String get viewerRemoveBookmark => 'Quitar marcador';

  @override
  String get viewerMore => 'Más opciones';

  @override
  String get viewerSearchHint => 'Buscar en el documento';

  @override
  String get viewerNoMatches => 'Sin coincidencias';

  @override
  String get viewerPrevMatch => 'Coincidencia anterior';

  @override
  String get viewerNextMatch => 'Coincidencia siguiente';

  @override
  String get viewerAnnotate => 'Anotar';

  @override
  String get viewerAskAi => 'Preguntar a la IA';

  @override
  String get passwordTitle => 'Se requiere contraseña';

  @override
  String get passwordBody => 'Este PDF está protegido. Introduce su contraseña para abrirlo. Paperly nunca la guarda.';

  @override
  String get passwordHint => 'Contraseña';

  @override
  String get passwordShow => 'Mostrar contraseña';

  @override
  String get passwordHide => 'Ocultar contraseña';

  @override
  String get premiumAccess => 'ACCESO PAPERLY PRO';

  @override
  String get premiumHeadline => 'Haz más con tus documentos.';

  @override
  String get premiumSub => 'Operaciones ilimitadas, sin anuncios y con acceso al copiloto IA.';

  @override
  String get premiumBenefitNoAds => 'Sin anuncios, nunca';

  @override
  String get premiumBenefitNoAdsBody => 'Sin desbloqueos con anuncios ni intersticiales: solo tu trabajo.';

  @override
  String get premiumBenefitUnlimited => 'Operaciones ilimitadas';

  @override
  String get premiumBenefitUnlimitedBody => 'Escanea, une, comprime, firma, convierte y exporta tanto como quieras.';

  @override
  String get premiumBenefitAi => 'Copiloto IA';

  @override
  String get premiumBenefitAiBody => 'Resúmenes, preguntas con referencias de página, herramientas de estudio y preguntas sobre varios PDF (con uso razonable).';

  @override
  String get premiumBenefitOcr => 'OCR y PDF con búsqueda';

  @override
  String get premiumBenefitOcrBody => 'Convierte escaneos en documentos con búsqueda y selección, en el dispositivo.';

  @override
  String get premiumBenefitSign => 'Firmas ilimitadas';

  @override
  String get premiumBenefitSignBody => 'Firma, rubrica y pon fecha a todos los documentos que necesites.';

  @override
  String get premiumYearly => 'Anual';

  @override
  String get premiumMonthly => 'Mensual';

  @override
  String premiumPerYear(String price) {
    return '$price / año';
  }

  @override
  String premiumPerMonth(String price) {
    return '$price / mes';
  }

  @override
  String premiumSave(int percent) {
    return 'AHORRA UN $percent %';
  }

  @override
  String get premiumCancelAnytime => 'Cancela cuando quieras en Google Play.';

  @override
  String get premiumSubscribe => 'Suscribirse';

  @override
  String get premiumProcessing => 'Procesando…';

  @override
  String get premiumContinueFree => 'Seguir con la versión gratis';

  @override
  String get premiumRestore => 'Restaurar compras';

  @override
  String get premiumUnavailable => 'Las suscripciones aún no están disponibles en esta versión o dispositivo. Paperly sigue siendo totalmente gratis de usar.';

  @override
  String get premiumWelcome => 'Te damos la bienvenida a Paperly Pro';

  @override
  String get premiumWelcomeBody => 'Se acabaron los anuncios y tus operaciones son ilimitadas.';

  @override
  String get premiumFailed => 'La compra no se completó. No se te ha cobrado.';

  @override
  String get premiumCancelled => 'Compra cancelada.';

  @override
  String get premiumNothingToRestore => 'No se encontró ninguna compra anterior para esta cuenta de Google.';

  @override
  String get rewardTitle => 'Has usado tus operaciones gratis';

  @override
  String rewardBody(int count) {
    return 'Mira un anuncio corto para desbloquear $count operaciones más. Leer, buscar y añadir marcadores sigue siendo gratis.';
  }

  @override
  String rewardWatch(int count) {
    return 'Ver anuncio • desbloquear $count';
  }

  @override
  String get rewardViewPremium => 'Ver Premium';

  @override
  String get rewardFootnote => 'Paperly con anuncios • tu documento sigue abierto y sin cambios';

  @override
  String get rewardLoading => 'Cargando anuncio…';

  @override
  String get rewardLoadingBody => 'El anuncio lo proporciona Google. Su duración y su botón de cierre dependen del anuncio.';

  @override
  String rewardGranted(int count) {
    return '+$count operaciones desbloqueadas';
  }

  @override
  String get rewardGrantedBody => 'Gracias por apoyar a Paperly. Tu exportación continuará ahora.';

  @override
  String get rewardDismissed => 'Anuncio cerrado antes de tiempo';

  @override
  String get rewardDismissedBody => 'El anuncio se cerró antes de terminar, así que no se desbloquearon operaciones.';

  @override
  String get rewardUnavailableBody => 'No se pudo cargar ningún anuncio. Tu documento y tus cambios se conservan: vuelve a intentarlo o hazte Pro para operaciones ilimitadas.';

  @override
  String creditHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usa 1 operación gratis • quedan $count',
      one: 'Usa 1 operación gratis • queda 1',
      zero: 'No quedan operaciones gratis: mira un anuncio para desbloquear más',
    );
    return '$_temp0';
  }

  @override
  String get outputName => 'Nombre del archivo de salida';

  @override
  String get originalsUntouched => 'Tus archivos originales nunca se modifican: Paperly crea un documento nuevo.';

  @override
  String get reorderHandle => 'Arrastra para reordenar';

  @override
  String get selectAll => 'Seleccionar todo';

  @override
  String get selectNone => 'Borrar';

  @override
  String get pagesLabel => 'Páginas';

  @override
  String mergeAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Unir $count archivos', one: 'Añade un archivo más', zero: 'Unir PDF');
    return '$_temp0';
  }

  @override
  String get mergeSuccess => 'PDF unidos';

  @override
  String get mergeFiles => 'Archivos';

  @override
  String get mergeOrder => 'Orden de unión';

  @override
  String get mergeDragHint => 'Arrastra para reordenar';

  @override
  String get mergeEmpty => 'Añade al menos dos PDF';

  @override
  String get mergeEmptyBody => 'Elige documentos de tu biblioteca o impórtalos desde tu dispositivo.';

  @override
  String get mergeRemove => 'Quitar de la unión';

  @override
  String get mergeAddFiles => 'Añadir archivos';

  @override
  String get splitRanges => 'Intervalos de páginas';

  @override
  String get splitEveryN => 'Cada N páginas';

  @override
  String get splitEveryPage => 'Cada página';

  @override
  String get splitSelected => 'Páginas seleccionadas';

  @override
  String get splitRangesLabel => 'Intervalos';

  @override
  String get splitRangesHelp => 'Cada intervalo se convierte en un PDF distinto';

  @override
  String get splitEveryLabel => 'Páginas por archivo';

  @override
  String get splitEveryInvalid => 'Introduce un número igual o mayor que 1';

  @override
  String get splitSelectPages => 'Selecciona al menos una página';

  @override
  String get splitTapPages => 'Toca las páginas para seleccionarlas';

  @override
  String splitPreview(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Se crearán $count archivos', one: 'Se creará 1 archivo');
    return '$_temp0';
  }

  @override
  String splitAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Crear $count PDF', one: 'Crear 1 PDF');
    return '$_temp0';
  }

  @override
  String get rangeSyntax => 'Usa números e intervalos como 1-3, 5, 8-12';

  @override
  String rangeOutOfBounds(int count) {
    return 'Las páginas deben estar entre 1 y $count';
  }

  @override
  String get rangeReversed => 'Un intervalo va de menor a mayor (p. ej. 3-7)';

  @override
  String get organizeHint => 'Toca para seleccionar • mantén pulsado y arrastra para reordenar';

  @override
  String get organizeSave => 'Guardar PDF organizado';

  @override
  String organizeExtract(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Extraer $count páginas', one: 'Extraer 1 página', zero: 'Selecciona páginas para extraer');
    return '$_temp0';
  }

  @override
  String get organizeExtractOnly => 'Exportar solo las páginas seleccionadas';

  @override
  String get organizeKeepOne => 'Un PDF necesita al menos una página.';

  @override
  String get organizeRotateLeft => 'Girar a la izquierda';

  @override
  String get organizeRotateRight => 'Girar a la derecha';

  @override
  String get organizeDuplicate => 'Duplicar';

  @override
  String imgCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count imágenes', one: '1 imagen', zero: 'Sin imágenes');
    return '$_temp0';
  }

  @override
  String get imgCreate => 'Crear PDF';

  @override
  String get imgEmpty => 'Añade imágenes';

  @override
  String get imgEmptyBody => 'Cada imagen JPG, PNG o WEBP se convierte en una página.';

  @override
  String get imgAdd => 'Añadir imágenes';

  @override
  String get imgReorderHint => 'Mantén pulsado y arrastra para reordenar';

  @override
  String get imgPaper => 'Tamaño de papel';

  @override
  String get imgFitImage => 'Ajustar a la imagen';

  @override
  String get imgOrientation => 'Orientación';

  @override
  String get imgAuto => 'Automática';

  @override
  String get imgPortrait => 'Vertical';

  @override
  String get imgLandscape => 'Horizontal';

  @override
  String get imgMargin => 'Margen';

  @override
  String get imgNone => 'Ninguno';

  @override
  String get imgSmall => 'Pequeño';

  @override
  String get imgMedium => 'Mediano';

  @override
  String get imgLarge => 'Grande';

  @override
  String get imgFit => 'Ajuste de imagen';

  @override
  String get imgFitContain => 'Encajar';

  @override
  String get imgFitCover => 'Llenar la página';

  @override
  String get imgFitStretch => 'Estirar';

  @override
  String get imgQuality => 'Calidad';

  @override
  String get imgQualityHigh => 'Alta';

  @override
  String get imgQualityBalanced => 'Equilibrada';

  @override
  String get imgQualitySmall => 'Archivo más pequeño';

  @override
  String get p2iExport => 'Exportar imágenes';

  @override
  String p2iExportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Exportar $count imágenes', one: 'Exportar 1 imagen');
    return '$_temp0';
  }

  @override
  String get p2iFormat => 'Formato';

  @override
  String get p2iPages => 'Páginas';

  @override
  String p2iCurrent(int page) {
    return 'Página actual ($page)';
  }

  @override
  String get p2iResolution => 'Resolución';

  @override
  String get p2iScreen => 'Pantalla';

  @override
  String get p2iStandard => 'Estándar';

  @override
  String get p2iPrint => 'Impresión';

  @override
  String get compressAbout => 'Cómo funciona la compresión';

  @override
  String get compressAboutBody =>
      'Ligera reempaqueta el archivo sin pérdida, así que el texto sigue siendo seleccionable. Recomendada y Máxima vuelven a dibujar cada página como una imagen optimizada: mucho más pequeño, pero el texto ya no se puede seleccionar ni buscar. Siempre ves el tamaño final real y, si un archivo no puede reducirse, se deja intacto.';

  @override
  String get compressAction => 'Comprimir PDF';

  @override
  String get compressSuccess => 'PDF comprimido';

  @override
  String compressOriginal(String size) {
    return 'Original: $size';
  }

  @override
  String get compressMode => 'Elige el modo de compresión';

  @override
  String get compressLight => 'Ligera';

  @override
  String get compressRecommended => 'Recomendada';

  @override
  String get compressMaximum => 'Máxima';

  @override
  String get compressLightBody => 'Reempaquetado sin pérdida. Ideal para imprimir y para documentos en los que aún necesitas buscar o copiar.';

  @override
  String get compressBalancedBody => 'El mejor equilibrio para correo y subidas sin pérdida visible en pantalla.';

  @override
  String get compressMaximumBody => 'Reducción agresiva para límites de subida estrictos y conexiones lentas.';

  @override
  String get compressKeepsText => 'Mantiene el texto';

  @override
  String get compressRasterTag => 'Páginas como imágenes';

  @override
  String get compressLightDetail => 'Compresión máxima de flujos • estructura reconstruida';

  @override
  String get compressBalancedDetail => 'Páginas a 150 DPI • calidad JPEG 70';

  @override
  String get compressMaximumDetail => 'Páginas a 100 DPI • calidad JPEG 50';

  @override
  String get compressRasterWarning =>
      'El texto dejará de ser seleccionable y buscable, y no se conservarán enlaces, marcadores, formularios ni protección con contraseña. Se conserva tu archivo original.';

  @override
  String get compressAdvanced => 'Reglas avanzadas de compresión';

  @override
  String get compressStripMetadata => 'Quitar metadatos';

  @override
  String get compressStripMetadataBody => 'Elimina la información de autor, creador y productor';

  @override
  String compressSavedPct(int pct) {
    return '$pct % ahorrado';
  }

  @override
  String compressFreed(String size, String pct) {
    return '$size liberados ($pct % de reducción)';
  }

  @override
  String get compressNewDoc => 'Documento nuevo';

  @override
  String get compressReclaimed => 'Espacio recuperado';

  @override
  String get protectAction => 'Proteger PDF';

  @override
  String get protectInfo => 'Cifra una copia nueva con AES-256. Quien la abra necesitará la contraseña.';

  @override
  String get protectPassword => 'Contraseña';

  @override
  String get protectMinLength => 'Al menos 6 caracteres';

  @override
  String get protectConfirm => 'Confirmar contraseña';

  @override
  String get protectMismatch => 'Las contraseñas no coinciden';

  @override
  String get protectWeak => 'Débil';

  @override
  String get protectFair => 'Aceptable';

  @override
  String get protectStrong => 'Fuerte';

  @override
  String get protectAllowPrint => 'Permitir imprimir';

  @override
  String get protectAllowCopy => 'Permitir copiar texto';

  @override
  String get protectNoRecovery => 'Paperly nunca guarda esta contraseña y no puede recuperarla. Guárdala en un lugar seguro.';

  @override
  String get unlockAction => 'Quitar contraseña';

  @override
  String get unlockInfo => 'Has introducido la contraseña correcta. Paperly guardará una copia sin protección; se conserva el original protegido.';

  @override
  String get unlockNotProtected => 'Este PDF no está protegido con contraseña';

  @override
  String get unlockNotProtectedBody => 'No hay nada que desbloquear.';

  @override
  String get metaAction => 'Quitar metadatos';

  @override
  String get metaBefore => 'Propiedades actuales';

  @override
  String get metaAfter => 'Propiedades tras la limpieza';

  @override
  String get metaNone => 'No se encontraron propiedades identificativas.';

  @override
  String get metaInfo =>
      'Elimina título, autor, asunto, palabras clave, creador, productor y fecha de modificación de una copia nueva. Algunos visores exigen la fecha de creación, así que puede mantenerse.';

  @override
  String get metaTitle => 'Título';

  @override
  String get metaAuthor => 'Autor';

  @override
  String get metaSubject => 'Asunto';

  @override
  String get metaKeywords => 'Palabras clave';

  @override
  String get metaCreator => 'Creador';

  @override
  String get metaProducer => 'Productor';

  @override
  String get metaCreated => 'Creado';

  @override
  String get metaModified => 'Modificado';

  @override
  String get designApply => 'Aplicar y guardar copia';

  @override
  String get designPageWord => 'Página';

  @override
  String get designPreset => 'Plantilla';

  @override
  String get designCustomText => 'Texto propio';

  @override
  String get designAddDate => 'Añadir la fecha de hoy';

  @override
  String get designColor => 'Color';

  @override
  String get designPosition => 'Posición';

  @override
  String get designOpacity => 'Opacidad';

  @override
  String get designAngle => 'Ángulo';

  @override
  String get designFontSize => 'Tamaño';

  @override
  String get designFormat => 'Formato';

  @override
  String get designStartPage => 'Empezar en la página';

  @override
  String get designStartNumber => 'Primer número';

  @override
  String get designHeader => 'Encabezado';

  @override
  String get designFooter => 'Pie de página';

  @override
  String get designTokenPage => '+ Número de página';

  @override
  String get designTokenTotal => '+ Total de páginas';

  @override
  String get designTokenDate => '+ Fecha';

  @override
  String get designTokenFile => '+ Nombre de archivo';

  @override
  String get designAlignment => 'Alineación';

  @override
  String get alignLeft => 'Izquierda';

  @override
  String get alignCenter => 'Centro';

  @override
  String get alignRight => 'Derecha';

  @override
  String get posTopLeft => 'Arriba a la izquierda';

  @override
  String get posTopCenter => 'Arriba en el centro';

  @override
  String get posTopRight => 'Arriba a la derecha';

  @override
  String get posCenter => 'Centro';

  @override
  String get posBottomLeft => 'Abajo a la izquierda';

  @override
  String get posBottomCenter => 'Abajo en el centro';

  @override
  String get posBottomRight => 'Abajo a la derecha';

  @override
  String get flattenAction => 'Aplanar y guardar copia';

  @override
  String get flattenInfo => 'Integra campos de formulario, anotaciones y firmas en la página para que se vean igual en todas partes y no puedan cambiarse.';

  @override
  String get flattenWarning => 'Aplanar reduce la edición: los campos ya no se pueden rellenar ni las anotaciones editar. Paperly guarda una copia nueva y conserva el original.';

  @override
  String get repairAction => 'Reparar y guardar copia';

  @override
  String get repairInfo =>
      'Paperly vuelve a leer el archivo con un motor PDF tolerante y escribe una estructura nueva y limpia. Así se arreglan muchos archivos dañados (tablas de referencias rotas, guardados incompletos). Los archivos que no se pueden abrir en absoluto no se pueden reparar en el dispositivo.';

  @override
  String get pdfToTextAction => 'Exportar texto';

  @override
  String get pdfToTextInfo => 'Exporta el texto del documento a un archivo .txt, página por página. Las páginas escaneadas se leen con OCR en tu teléfono.';

  @override
  String get textToPdfHint => 'Escribe o pega tu texto…';

  @override
  String get textToPdfPaste => 'Pegar';

  @override
  String get alignJustify => 'Justificar';

  @override
  String get errAlreadySearchable => 'Este documento ya tiene texto seleccionable en las páginas elegidas; no hace falta OCR.';

  @override
  String get errNoTextFound => 'No se encontró texto. Prueba con otro idioma o vuelve a escanear la página con mejor luz.';

  @override
  String get scanModeDocument => 'Documento';

  @override
  String get scanModeBatch => 'Lote / Varias páginas';

  @override
  String get scanModeReceipt => 'Recibo';

  @override
  String get scanModeId => 'Documento de identidad';

  @override
  String get scanModeBook => 'Libro';

  @override
  String get scanModeBusinessCard => 'Tarjeta de visita';

  @override
  String get scanModeWhiteboard => 'Pizarra';

  @override
  String get scanFlashAuto => 'AUTO';

  @override
  String get scanFlashOn => 'SÍ';

  @override
  String get scanFlashOff => 'NO';

  @override
  String get scanAutoScan => 'Escaneo automático';

  @override
  String get scanGrid => 'Cuadrícula';

  @override
  String get scanCapture => 'Capturar página';

  @override
  String get scanImportGallery => 'Importar de la galería';

  @override
  String get scanImportInstead => 'Importar fotos en su lugar';

  @override
  String scanReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Revisar ($count)', one: 'Revisar (1)');
    return '$_temp0';
  }

  @override
  String get scanLookingForEdges => 'Apunta a un documento';

  @override
  String get scanAlign => 'No te muevas…';

  @override
  String scanDocumentDetected(int page) {
    return 'Documento detectado (página $page)';
  }

  @override
  String scanHoldSteadyAuto(int page) {
    return 'No te muevas • capturando la página $page';
  }

  @override
  String get scanIdFront => 'Coloca el ANVERSO de la tarjeta dentro del marco';

  @override
  String get scanIdBack => 'Da la vuelta a la tarjeta: coloca el REVERSO dentro del marco';

  @override
  String get scanIdFrontLabel => 'Anverso';

  @override
  String get scanIdBackLabel => 'Reverso';

  @override
  String get scanDiscardTitle => '¿Descartar este escaneo?';

  @override
  String scanDiscardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Se eliminarán $count páginas capturadas.', one: 'Se eliminará 1 página capturada.');
    return '$_temp0';
  }

  @override
  String get scanDiscard => 'Descartar';

  @override
  String get scanReviewTitle => 'Revisar escaneo';

  @override
  String get scanNoPages => 'Aún no hay páginas';

  @override
  String get scanRetake => 'Repetir';

  @override
  String get scanSmartFilters => 'Filtros inteligentes';

  @override
  String get scanAdjust => 'Ajustar';

  @override
  String get scanBrightness => 'Brillo';

  @override
  String get scanContrast => 'Contraste';

  @override
  String get scanSharpen => 'Enfocar texto';

  @override
  String get scanReset => 'Restablecer';

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterEnhanced => 'Mejorado';

  @override
  String get filterBw => 'Doc. B/N';

  @override
  String get filterGrayscale => 'Escala de grises';

  @override
  String get filterColor => 'Color mágico';

  @override
  String get scanFilterAppliedAll => 'Filtro aplicado a todas las páginas';

  @override
  String get scanCrop => 'Recortar';

  @override
  String get scanRotate => 'Girar';

  @override
  String get scanCleanUp => 'Limpiar';

  @override
  String get scanAddPage => 'Añadir página';

  @override
  String get scanExportPdf => 'Exportar como PDF';

  @override
  String get scanDeletePageTitle => '¿Eliminar esta página?';

  @override
  String get scanDeletePageBody => 'La foto capturada se quitará de este escaneo.';

  @override
  String get scanAutoRectified => 'Enderezado automático';

  @override
  String get scanPinchHint => 'Pellizca o toca dos veces para ampliar';

  @override
  String scanCorner(int n) {
    return 'Esquina $n';
  }

  @override
  String get scanFullPage => 'Página completa';

  @override
  String get scanDetectEdges => 'Detectar bordes';

  @override
  String get scanNoEdges => 'No se encontraron bordes: ajusta las esquinas a mano.';

  @override
  String get scanExportTitle => 'Guardar escaneo';

  @override
  String get scanIdLayout => 'Diseño';

  @override
  String get scanIdOnePage => 'Ambas caras en una página';

  @override
  String get scanIdTwoPages => 'Dos páginas';

  @override
  String get scanIdPrivacy => 'Los escaneos de identidad se quedan en este dispositivo. Paperly nunca sube ni lee datos de identidad de ellos.';

  @override
  String get scanMakeSearchable => 'Hacer buscable (OCR)';

  @override
  String get scanMakeSearchableBody => 'Añade texto oculto y seleccionable para buscar y copiar.';

  @override
  String get scanOcrNotForIdCompose => 'No disponible para el diseño combinado de identidad.';

  @override
  String get scanOnDeviceNote => 'El procesamiento y el reconocimiento de texto se hacen en este dispositivo.';

  @override
  String get scanExtractReceipt => 'Extraer comercio, fecha, total e impuesto';

  @override
  String get ocrRecognizing => 'Reconociendo texto…';

  @override
  String get ocrAddingLayer => 'Añadiendo capa de texto buscable…';

  @override
  String get ocrCreateSearchable => 'Crear PDF con búsqueda';

  @override
  String get ocrExtractText => 'Extraer texto';

  @override
  String get ocrModeText => 'Extraer texto';

  @override
  String get ocrModeSearchable => 'PDF con búsqueda';

  @override
  String get ocrTextInfo => 'Reconoce el texto de cada página y lo guarda en un archivo .txt que puedes copiar, compartir o buscar.';

  @override
  String get ocrSearchableInfo => 'Mantiene cada página tal cual y añade una capa de texto invisible, para que el PDF se pueda buscar y seleccionar. Paperly comprueba el resultado antes de guardar.';

  @override
  String get ocrOnDevice =>
      'Funciona en este dispositivo — no se sube nada. El inglés, francés, español, alemán e italiano los lee el reconocedor de escritura latina de Google ML Kit; el árabe, Tesseract.';

  @override
  String get ocrVerified => 'Búsqueda y selección verificadas';

  @override
  String ocrSummary(int recognized, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(recognized, locale: localeName, other: '$recognized páginas reconocidas', one: '1 página reconocida');
    return '$_temp0 • $skipped ya tenían texto';
  }

  @override
  String get ocrResult => 'Texto reconocido';

  @override
  String get receiptExportCsv => 'Exportar CSV';

  @override
  String get receiptReading => 'Leyendo el recibo…';

  @override
  String get receiptReview => 'Revisa los campos extraídos y corrige lo que no esté bien. Son sugerencias, no datos verificados.';

  @override
  String get receiptNothingFound => 'Paperly no encontró campos de recibo. Puedes escribirlos y exportar igualmente.';

  @override
  String get receiptVendor => 'Comercio';

  @override
  String get receiptDate => 'Fecha';

  @override
  String get receiptTotal => 'Total';

  @override
  String get receiptTax => 'Impuesto';

  @override
  String get receiptCurrency => 'Moneda';

  @override
  String get receiptInvoiceNo => 'N.º de factura';

  @override
  String get annHighlight => 'Resaltar';

  @override
  String get annUnderline => 'Subrayar';

  @override
  String get annStrike => 'Tachar';

  @override
  String get annPen => 'Bolígrafo';

  @override
  String get annMarker => 'Marcador';

  @override
  String get annNote => 'Nota';

  @override
  String get annTextBox => 'Cuadro de texto';

  @override
  String get annRect => 'Rectángulo';

  @override
  String get annCircle => 'Elipse';

  @override
  String get annLine => 'Línea';

  @override
  String get annArrow => 'Flecha';

  @override
  String get annStamp => 'Sello';

  @override
  String get annWidth => 'Grosor';

  @override
  String get annHintMarkup => 'Arrastra sobre el texto para marcarlo. En páginas escaneadas se marca la zona arrastrada.';

  @override
  String get annHintDraw => 'Dibuja con el dedo.';

  @override
  String get annHintTap => 'Toca la página donde quieras colocarlo.';

  @override
  String get annHintWhiteout => 'Arrastra para cubrir una zona de blanco.';

  @override
  String get annHintShape => 'Arrastra sobre la página para dibujar.';

  @override
  String get editTabEditText => 'Editar texto';

  @override
  String get editTabAddText => 'Añadir texto';

  @override
  String get editTabImage => 'Imagen';

  @override
  String get editTabErase => 'Borrar';

  @override
  String get editTabShape => 'Forma';

  @override
  String get editTabSelect => 'Mover';

  @override
  String get editAddTextTitle => 'Añadir texto';

  @override
  String get editTextHint => 'Escribe tu texto';

  @override
  String get editNoteTitle => 'Nota adhesiva';

  @override
  String get editNoteHint => 'Escribe un comentario';

  @override
  String get editExistingTitle => 'Editar texto';

  @override
  String get editExistingBody => 'Los cambios sustituyen este texto en el PDF. Los caracteres que no incluye la fuente original se dibujan con Inter.';

  @override
  String get editDeleteText => 'Eliminar este texto';

  @override
  String get editExistingHint => 'Toca un texto enmarcado para cambiarlo o arrástralo para moverlo.';

  @override
  String get editLoadingText => 'Buscando texto editable…';

  @override
  String get editNoTextObjects => 'No hay texto editable en esta página (puede ser un escaneo). Usa Añadir texto.';

  @override
  String get editWhiteoutWarning => 'El corrector blanco solo tapa el contenido visualmente. Para eliminarlo de verdad, usa Censurar.';

  @override
  String get editSave => 'Guardar como PDF nuevo';

  @override
  String get editSelectionHint => 'Arrastra para mover. Tiradores: tamaño y giro.';

  @override
  String get editTypography => 'Tipografía';

  @override
  String get editEditText => 'Editar';

  @override
  String get editBold => 'Negrita';

  @override
  String get editItalic => 'Cursiva';

  @override
  String get editSmaller => 'Más pequeño';

  @override
  String get editLarger => 'Más grande';

  @override
  String get editPrevPage => 'Página anterior';

  @override
  String get editNextPage => 'Página siguiente';

  @override
  String get formsSave => 'Guardar PDF rellenado';

  @override
  String get formsFlatten => 'Aplanar tras rellenar';

  @override
  String get formsFlattenBody => 'Los campos pasan a formar parte de la página y ya no se pueden editar.';

  @override
  String get formsNoneTitle => 'No hay campos rellenables';

  @override
  String get formsNoneBody => 'Este PDF no tiene campos de formulario. Aun así puedes escribir encima con Añadir texto.';

  @override
  String get formsOther => 'Otros campos';

  @override
  String get formsReadOnly => 'Campo de solo lectura';

  @override
  String formsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count campos rellenables', one: '1 campo rellenable');
    return '$_temp0';
  }

  @override
  String commonPageN(int n) {
    return 'Página $n';
  }

  @override
  String get redactInfo => 'Las zonas marcadas se eliminan para siempre. Las páginas con marcas se reconstruyen como imágenes, así que su texto deja de ser seleccionable.';

  @override
  String get redactSearchHint => 'Texto que censurar (nombre, número…)';

  @override
  String get redactMarkAll => 'Marcar todas las coincidencias';

  @override
  String get redactClearAll => 'Borrar todas las marcas';

  @override
  String get redactHint => 'Arrastra en la página para añadir un recuadro. Tócalo para moverlo, cambiar su tamaño o borrarlo.';

  @override
  String get redactProcessing => 'Censurando páginas…';

  @override
  String get redactVerifying => 'Verificando la censura…';

  @override
  String redactApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Aplicar $count censuras', one: 'Aplicar 1 censura', zero: 'Aplicar censura');
    return '$_temp0';
  }

  @override
  String redactMatches(int count, String term) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count coincidencias de «$term» marcadas', one: '1 coincidencia de «$term» marcada');
    return '$_temp0';
  }

  @override
  String redactNoMatches(String term) {
    return 'Ningún texto seleccionable coincide con «$term». Las páginas escaneadas necesitan OCR primero, o marca la zona a mano.';
  }

  @override
  String get signApply => 'Aplicar y guardar';

  @override
  String get signType => 'Escribir';

  @override
  String get signClear => 'Borrar';

  @override
  String get signUse => 'Colocar en la página';

  @override
  String get signTypeHint => 'Escribe tu nombre';

  @override
  String get signPadLabel => 'Área de firma. Dibuja tu firma con un dedo.';

  @override
  String get signInkColor => 'Color de tinta';

  @override
  String get signKindSignature => 'Firma';

  @override
  String get signKindInitials => 'Iniciales';

  @override
  String get signFieldDate => 'Fecha';

  @override
  String get signFieldText => 'Texto';

  @override
  String get signFieldCheck => 'Marca de verificación';

  @override
  String get signDeleteSaved => '¿Eliminar la firma guardada?';

  @override
  String get signDeleteSavedBody => 'Se elimina de este dispositivo. Los documentos ya firmados no cambian.';

  @override
  String get signAddNew => 'Añadir nueva';

  @override
  String get signAddNewBody => 'Dibujo, texto o foto';

  @override
  String get signNotDigital => 'Firma como imagen, no una firma digital con certificado.';

  @override
  String get editDiscardTitle => '¿Descartar los cambios?';

  @override
  String get editDiscardBody => 'Tus cambios no se han guardado. El PDF original nunca se modifica.';

  @override
  String get readPlay => 'Reproducir';

  @override
  String get readPause => 'Pausa';

  @override
  String get readPrevSentence => 'Frase anterior';

  @override
  String get readNextSentence => 'Frase siguiente';

  @override
  String get readNoText => 'Esta página no tiene capa de texto (puede ser un escaneo). Ejecuta el OCR para poder leerla.';

  @override
  String readNoVoice(String lang) {
    return 'No hay ninguna voz instalada para «$lang». Añade una en Ajustes de Android → Texto a voz.';
  }

  @override
  String readSentenceOf(int n, int total) {
    return 'Frase $n de $total';
  }

  @override
  String get compareOriginal => 'Original';

  @override
  String get compareRevised => 'Revisado';

  @override
  String get compareChoose => 'Elige un PDF';

  @override
  String get compareRun => 'Comparar';

  @override
  String get comparePagesChanged => 'Páginas cambiadas';

  @override
  String get compareWordsAdded => 'Palabras añadidas';

  @override
  String get compareWordsRemoved => 'Palabras eliminadas';

  @override
  String get compareIdentical => 'Sin diferencias de texto';

  @override
  String get compareIdenticalBody => 'El texto de todas las páginas coincide. No se comparan imágenes ni diseño.';

  @override
  String get compareNoTextTitle => 'No hay nada que comparar';

  @override
  String get compareNoTextBody => 'Al menos uno de los PDF no tiene capa de texto (puede ser un escaneo). Ejecuta el OCR primero.';

  @override
  String get compareOnlyOriginal => 'Solo en el original';

  @override
  String get compareOnlyRevised => 'Solo en el revisado';

  @override
  String compareChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count cambios', one: '1 cambio');
    return '$_temp0';
  }

  @override
  String get compareSemantics => 'Diferencias: el texto añadido se resalta en verde y el eliminado aparece tachado en rojo.';

  @override
  String tablesScanning(int n, int total) {
    return 'Buscando tablas… página $n de $total';
  }

  @override
  String tablesExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Exportar $count tablas como CSV', one: 'Exportar 1 tabla como CSV', zero: 'Exportar CSV');
    return '$_temp0';
  }

  @override
  String tablesTableLabel(int page, int rows, int cols) {
    return 'Página $page · $rows filas × $cols columnas';
  }

  @override
  String tablesMoreRows(int count) {
    return '+$count filas más en el CSV';
  }

  @override
  String get tablesHint => 'Las tablas se detectan por la alineación del texto. Revisa la vista previa y toca una tabla para incluirla o excluirla.';

  @override
  String get tablesNoneTitle => 'No se encontraron tablas';

  @override
  String get tablesNoneBody => 'No se detectaron filas ni columnas alineadas en el texto de este PDF.';

  @override
  String get tablesNoTextTitle => 'No hay texto que analizar';

  @override
  String get tablesNoTextBody => 'Este PDF no tiene capa de texto (puede ser un escaneo). Ejecuta el OCR primero y vuelve a intentarlo.';

  @override
  String get aiTitle => 'Pregunta a tu PDF';

  @override
  String get aiSubtitle => 'Busca, cita y resume';

  @override
  String get aiName => 'Paperly Intelligence';

  @override
  String get aiIndexed => 'Texto indexado';

  @override
  String get aiNoTextLayer => 'Sin capa de texto';

  @override
  String aiIndexing(int n, int total) {
    return 'Leyendo páginas… $n de $total';
  }

  @override
  String get aiModeLocal => 'Búsqueda privada en el dispositivo';

  @override
  String get aiModeLocalBody => 'Nada sale de tu teléfono. Las respuestas son pasajes citados del documento con su número de página, no texto generado por IA.';

  @override
  String get aiModeLocalBodyCanEnable => 'Nada sale de tu teléfono. Las respuestas son pasajes citados con su número de página. Activa Paperly AI para obtener respuestas redactadas.';

  @override
  String get aiModeCloud => 'Paperly AI está activado';

  @override
  String get aiModeCloudBody =>
      'Solo se envían al servidor de Paperly los pasajes relevantes para tu pregunta, para redactar una respuesta con citas. No se guardan ni se usan para entrenar. Puedes desactivarlo en Ajustes.';

  @override
  String get aiEnableCloud => 'Activar Paperly AI';

  @override
  String get aiConsentTitle => '¿Enviar pasajes a Paperly AI?';

  @override
  String get aiConsentBody =>
      'Para redactar respuestas, Paperly envía las partes de tu documento que coinciden con tu pregunta (no el archivo completo) al servidor de Paperly, que usa un modelo de IA para responder. No se guarda nada después de devolver la respuesta y nada se usa para entrenar ni para anuncios. Puedes desactivarlo en Ajustes.';

  @override
  String get aiConsentAllow => 'Permitir';

  @override
  String get aiConsentNotNow => 'Ahora no';

  @override
  String get aiInsights => 'Información del documento';

  @override
  String get aiSummarize => 'Resumir';

  @override
  String get aiKeyRisks => 'Riesgos clave';

  @override
  String get aiStudyCards => 'Tarjetas de estudio';

  @override
  String get aiTranslate => 'Traducir';

  @override
  String get aiKeySentences => 'Frases clave';

  @override
  String get aiFindDates => 'Buscar fechas';

  @override
  String get aiFindAmounts => 'Buscar importes';

  @override
  String get aiFindNone => 'No se encontró nada.';

  @override
  String get aiPromptSummary => 'Resume este documento en unos pocos párrafos breves.';

  @override
  String get aiPromptRisks => '¿Cuáles son los principales riesgos, obligaciones y plazos de este documento?';

  @override
  String get aiPromptStudy => 'Crea tarjetas de estudio (pregunta y respuesta) a partir de este documento.';

  @override
  String get aiPromptTranslate => 'Traduce el contenido esencial de este documento.';

  @override
  String get aiInputHint => 'Pregunta lo que quieras sobre este documento';

  @override
  String get aiInputHintLocal => 'Busca en este documento (p. ej. pago atrasado)';

  @override
  String get aiSend => 'Enviar';

  @override
  String get aiTagLocal => 'En el dispositivo';

  @override
  String get aiTagCloud => 'Paperly AI';

  @override
  String get aiPassagesIntro => 'Pasajes más relevantes:';

  @override
  String get aiNoMatches => 'Ningún pasaje contiene esas palabras. Prueba con otros términos.';

  @override
  String get aiNoTextTitle => 'No hay texto que buscar';

  @override
  String get aiNoTextBody => 'No se pudo leer texto de este PDF, ni siquiera con OCR. Prueba el OCR con otro idioma.';

  @override
  String get aiGeneratedNote => 'Generado por IA a partir de las páginas citadas. Comprueba los detalles importantes en el documento.';

  @override
  String get aiListen => 'Escuchar';

  @override
  String aiOpenPage(String label) {
    return 'Abrir $label';
  }

  @override
  String get webConvert => 'Guardar página como PDF';

  @override
  String get webDownloading => 'Descargando y renderizando la página…';

  @override
  String get webInvalidUrl => 'Introduce una dirección web, como example.com/pagina';

  @override
  String get webPrivacy => 'Tu teléfono descarga la página directamente. Los servidores de Paperly no intervienen.';

  @override
  String get webLimits => 'Las páginas que requieren iniciar sesión o crean su contenido con scripts pueden no mostrarse completas. Revisa el resultado antes de compartirlo.';

  @override
  String get convertRun => 'Convertir';

  @override
  String get convertUploading => 'Subiendo y convirtiendo…';

  @override
  String get convertChooseOffice => 'Elige un archivo de Word, Excel o PowerPoint';

  @override
  String get convertConsentTitle => '¿Subir este archivo para convertirlo?';

  @override
  String get convertConsentBody =>
      'La conversión de Office se hace en el servidor de Paperly. El archivo se envía por una conexión cifrada, se convierte, se te devuelve y se elimina del servidor de inmediato. Nunca se usa para nada más.';

  @override
  String get convertPrivacy => 'La conversión se hace en el servidor de Paperly después de que aceptes la subida. Todo lo demás de Paperly se queda en tu teléfono.';

  @override
  String get toolCropPages => 'Recortar páginas';

  @override
  String get toolCropPagesSub => 'Recorta los márgenes de una o todas las páginas';

  @override
  String get cropApply => 'Recortar y guardar copia';

  @override
  String get cropAllPages => 'Todas las páginas';

  @override
  String get cropThisPage => 'Esta página';

  @override
  String get cropInfo => 'Arrastra el marco o sus esquinas. Recortar oculta lo que queda fuera del marco; ese contenido sigue en el archivo.';

  @override
  String get cropReset => 'Página completa';

  @override
  String get settingsAiFeatures => 'Funciones de IA';

  @override
  String get settingsCloudAi => 'IA en la nube';

  @override
  String get settingsNotConfigured => 'Sin configurar';

  @override
  String get settingsConfigured => 'Conectada';

  @override
  String get settingsLocalSearch => 'Búsqueda local';

  @override
  String get settingsAvailable => 'Disponible';

  @override
  String get settingsAiExplain =>
      'La búsqueda local encuentra pasajes, fechas, importes y tareas en tus documentos en este dispositivo. La IA en la nube añade resúmenes redactados, respuestas, traducción y herramientas de estudio.';

  @override
  String get settingsCloudAiInfo =>
      'La IA en la nube solo envía al servidor de Paperly las partes del documento necesarias para tu petición, y solo con tu permiso. Esta versión no tiene un servidor de Paperly configurado, así que las funciones en la nube aparecen como no disponibles. Todo lo que funciona en el dispositivo sigue disponible.';

  @override
  String get topUpgrade => 'MEJORAR';

  @override
  String get topUpgradeSemantics => 'Mejorar a Paperly Premium';

  @override
  String get shapeRoundRect => 'Redondeado';

  @override
  String get shapeTriangle => 'Triángulo';

  @override
  String get shapeCheck => 'Marca';

  @override
  String get shapeCross => 'Cruz';

  @override
  String get editStroke => 'Trazo';

  @override
  String get editFill => 'Relleno';

  @override
  String get editNoFill => 'Sin relleno';

  @override
  String get editBringForward => 'Traer adelante';

  @override
  String get editSendBackward => 'Enviar atrás';

  @override
  String get filterAuto => 'Auto';

  @override
  String get filterDocument => 'Documento';

  @override
  String get scanCapturing => 'Capturando…';

  @override
  String get scanNextSteps => 'Pasos siguientes opcionales';

  @override
  String get scanContactTitle => 'Datos de contacto';

  @override
  String get scanCopyContact => 'Copiar contacto';

  @override
  String get scanContactCopied => 'Contacto copiado. Pégalo en tu app de contactos.';

  @override
  String get scanNoContactFields => 'No se reconocieron datos de contacto en esta tarjeta.';

  @override
  String get errCloudNotConfigured => 'Esto necesita IA en la nube, que aún no está configurada en esta versión de Paperly.';

  @override
  String get toolTasks => 'Tareas y plazos';

  @override
  String get toolTasksSub => 'Enumerar tareas, plazos y responsables';

  @override
  String aiDocType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'invoice': 'Factura',
      'receipt': 'Recibo',
      'contract': 'Contrato',
      'cv': 'Currículum',
      'letter': 'Carta',
      'report': 'Informe',
      'bankStatement': 'Extracto bancario',
      'specification': 'Especificación',
      'meetingNotes': 'Acta de reunión',
      'academic': 'Artículo académico',
      'legal': 'Documento legal',
      'other': 'Documento',
    });
    return '$_temp0';
  }

  @override
  String aiField(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'title': 'Título',
      'docDate': 'Fecha',
      'author': 'Autor',
      'pages': 'Páginas',
      'invoiceNumber': 'N.º de factura',
      'issueDate': 'Fecha de emisión',
      'dueDate': 'Vencimiento',
      'seller': 'Vendedor',
      'buyer': 'Facturado a',
      'subtotal': 'Subtotal',
      'tax': 'Impuesto',
      'total': 'Total',
      'currency': 'Moneda',
      'paymentTerms': 'Condiciones de pago',
      'merchant': 'Comercio',
      'paymentMethod': 'Forma de pago',
      'parties': 'Partes',
      'effectiveDate': 'Fecha de vigencia',
      'term': 'Duración',
      'termination': 'Rescisión',
      'governingLaw': 'Ley aplicable',
      'payment': 'Pago',
      'name': 'Nombre',
      'email': 'Correo',
      'phone': 'Teléfono',
      'role': 'Puesto',
      'skills': 'Habilidades',
      'education': 'Formación',
      'experience': 'Experiencia',
      'sender': 'Remitente',
      'recipient': 'Destinatario',
      'subject': 'Asunto',
      'accountHolder': 'Titular',
      'accountNumber': 'Cuenta',
      'period': 'Período',
      'openingBalance': 'Saldo inicial',
      'closingBalance': 'Saldo final',
      'attendees': 'Asistentes',
      'decisions': 'Decisiones',
      'abstract': 'Resumen',
      'keywords': 'Palabras clave',
      'court': 'Tribunal',
      'caseNumber': 'N.º de expediente',
      'other': 'Campo',
    });
    return '$_temp0';
  }

  @override
  String get aiNotSpecified => 'No especificado';

  @override
  String get aiOverview => 'Resumen general';

  @override
  String get aiKeyFacts => 'Datos clave';

  @override
  String get aiKeyPoints => 'Puntos clave';

  @override
  String get aiFactFound => 'Encontrado en el documento';

  @override
  String get aiTasksNone => 'No se encontraron tareas ni plazos explícitos en este documento.';

  @override
  String aiTasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count tareas encontradas', one: '1 tarea encontrada');
    return '$_temp0';
  }

  @override
  String get aiTaskResponsible => 'Responsable';

  @override
  String get aiTaskDeadline => 'Plazo';

  @override
  String get aiTaskAmount => 'Importe';

  @override
  String get aiTaskSource => 'Fuente';

  @override
  String get aiSummaryLocalNote => 'Leído en tu dispositivo: datos y frases del documento, con sus páginas. Activa Paperly AI para un resumen redactado.';

  @override
  String get aiSummaryLocalNoCloud => 'Leído en tu dispositivo: datos y frases del documento, con sus páginas. Un resumen redactado necesita IA en la nube, que aún no está configurada.';

  @override
  String get aiInputHintMulti => 'Pregunta sobre estos documentos';

  @override
  String get settingsDevKey => 'Clave de desarrollador (no segura)';

  @override
  String get cloudConfigure => 'Configurar';

  @override
  String get cloudLearnMore => 'Más información';

  @override
  String get translateNotConfigured => 'La traducción en la nube aún no está configurada.';

  @override
  String get translateScopeText => 'Texto';

  @override
  String get translateScopePage => 'Página';

  @override
  String get translateScopeDocument => 'Documento completo';

  @override
  String get translateTo => 'Traducir a';

  @override
  String get translateAction => 'Traducir';

  @override
  String get translateHintText => 'Pega o escribe el texto que quieres traducir';

  @override
  String get translateWorking => 'Traduciendo…';

  @override
  String get translateSaveAsPdf => 'Guardar como PDF';

  @override
  String get studyNotConfigured => 'Las herramientas de estudio necesitan IA en la nube, que aún no está configurada.';

  @override
  String get studyNotes => 'Apuntes de estudio';

  @override
  String get studyFlashcards => 'Tarjetas';

  @override
  String get studyQuiz => 'Cuestionario';

  @override
  String get studyQa => 'Preguntas de práctica';

  @override
  String get studyGlossary => 'Glosario';

  @override
  String get studyExplain => 'Explicar fácil';

  @override
  String get studyScopePage => 'Esta página';

  @override
  String get studyScopeRange => 'Rango de páginas';

  @override
  String studyPagesRange(int from, int to) {
    return 'Páginas $from–$to';
  }

  @override
  String get studyGenerate => 'Generar';

  @override
  String get studyFlip => 'Toca para ver la respuesta';

  @override
  String get studyFlipBack => 'Toca para ver la pregunta';

  @override
  String get studyCorrect => 'Correcto';

  @override
  String studyIncorrect(String answer) {
    return 'No exactamente. La respuesta es: $answer';
  }

  @override
  String studyScore(int score, int total) {
    return '$score de $total correctas';
  }

  @override
  String get convertOnDevice => 'En el dispositivo';

  @override
  String get convertCloudHigh => 'Paperly Cloud · alta fidelidad';

  @override
  String get convertNeedsCloud => 'Esta conversión requiere Paperly Cloud.';

  @override
  String get convertFidelityBasic => 'Convertido en tu teléfono: se conservan texto, títulos, listas, tablas e imágenes. Las fuentes y posiciones exactas pueden variar (diseño básico).';

  @override
  String get convertFidelityTables => 'Convertido en tu teléfono: las tablas del PDF se convierten en hojas, con los importes como números. El texto fuera de las tablas no se incluye.';

  @override
  String get convertFidelityHigh => 'Alta fidelidad con Paperly Cloud (Adobe PDF Services): el archivo se sube, se convierte y luego se elimina.';

  @override
  String get convertUnsupported => 'Este tipo de archivo no se puede convertir.';

  @override
  String get convertConverting => 'Convirtiendo…';

  @override
  String get scanDetectingPage => 'Detectando la página…';

  @override
  String get scanProcessing => 'Enderezando y mejorando…';

  @override
  String get scanProcessFailed => 'No pudimos procesar esta página. Ajusta las esquinas e inténtalo de nuevo.';

  @override
  String get scanHoldCompare => 'Mantén pulsado para ver la foto original';

  @override
  String get proTitle => 'Paperly Pro';

  @override
  String get proSubtitle => 'Desbloquea el espacio de trabajo documental completo.';

  @override
  String get proBenefitNoAds => 'Sin anuncios';

  @override
  String get proBenefitOperations => 'Operaciones PDF ilimitadas';

  @override
  String get proBenefitSigning => 'Firmas ilimitadas';

  @override
  String get proBenefitOcr => 'OCR y PDF con búsqueda';

  @override
  String get proBenefitAi => 'Todas las funciones de IA';

  @override
  String get proBenefitTools => 'Herramientas de conversión y edición';

  @override
  String get proPlanLifetime => 'De por vida';

  @override
  String get proBestValue => 'MEJOR VALOR';

  @override
  String get proLaunchOffer => 'OFERTA DE LANZAMIENTO';

  @override
  String proOneTime(String price) {
    return '$price pago único';
  }

  @override
  String proPerMonthEquivalent(String price) {
    return '≈ $price / mes';
  }

  @override
  String get proGet => 'Obtener Paperly Pro';

  @override
  String get proStoreSoon => 'Las compras se abrirán en cuanto Paperly esté en Google Play. Todo lo demás funciona gratis.';

  @override
  String get proUsdNote => 'Precios en dólares estadounidenses; Google Play muestra el precio en tu moneda antes de pagar.';

  @override
  String get proRenewal => 'Los planes mensual y anual se renuevan automáticamente hasta que los canceles en Google Play. De por vida es un pago único.';

  @override
  String get proCompareTitle => 'Gratis o Pro';

  @override
  String get proColFree => 'Gratis';

  @override
  String get proColPro => 'Pro';

  @override
  String get proRowBasics => 'Abrir, leer, buscar, organizar';

  @override
  String get proRowAds => 'Anuncios';

  @override
  String get proRowOperations => 'Operaciones PDF';

  @override
  String get proRowRewarded => 'Anuncios con recompensa para desbloquear más';

  @override
  String get proRowSigning => 'Firma';

  @override
  String get proRowOcr => 'OCR y PDF con búsqueda';

  @override
  String get proRowAi => 'Funciones de IA';

  @override
  String get proRowTools => 'Conversión y edición';

  @override
  String get proRowScanner => 'Escáner y herramientas avanzadas';

  @override
  String get proCellIncluded => 'Incluido';

  @override
  String get proCellShown => 'Sí';

  @override
  String get proCellNone => 'Ninguno';

  @override
  String get proCellLimited => 'Limitado';

  @override
  String get proCellUnlimited => 'Ilimitado';

  @override
  String get proCellRequired => 'Necesarios';

  @override
  String get proCellNever => 'Nunca';

  @override
  String proCellPerDay(int count) {
    return '$count al día';
  }

  @override
  String get proActive => 'Eres Pro';

  @override
  String get proManage => 'Gestionar suscripción';

  @override
  String get aiQuotaTitle => 'Has usado las acciones de IA gratuitas de hoy';

  @override
  String aiQuotaBody(int count) {
    return 'El plan gratuito incluye $count acciones de IA al día (resúmenes, respuestas, traducción, estudio). Paperly Pro elimina el límite; si no, vuelve mañana.';
  }

  @override
  String get aiQuotaSeePro => 'Ver Paperly Pro';

  @override
  String get toolInsertPages => 'Insertar páginas';

  @override
  String get toolInsertPagesSub => 'Páginas en blanco, otro PDF o un escaneo';

  @override
  String get toolRemoveBlank => 'Quitar páginas en blanco';

  @override
  String get toolRemoveBlankSub => 'Buscar y eliminar páginas vacías';

  @override
  String get toolGrayscale => 'Escala de grises / B/N';

  @override
  String get toolGrayscaleSub => 'Copia en gris o en blanco y negro';

  @override
  String get toolResizePages => 'Cambiar tamaño de páginas';

  @override
  String get toolResizePagesSub => 'Ajustar a A4, Carta y más';

  @override
  String get toolExtractImages => 'Extraer imágenes';

  @override
  String get toolExtractImagesSub => 'Guardar las imágenes de un PDF';

  @override
  String get toolToc => 'Índice';

  @override
  String get toolTocSub => 'Añadir, renombrar o reordenar marcadores y capítulos';

  @override
  String get toolLetterhead => 'Membrete / fondo';

  @override
  String get toolLetterheadSub => 'Añadir un membrete, una imagen o un fondo a las páginas del PDF';

  @override
  String get toolPdfA => 'Archivo PDF/A';

  @override
  String get toolPdfASub => 'Guardar una copia PDF/A para archivar';

  @override
  String get toolFindReplace => 'Buscar y reemplazar';

  @override
  String get toolFindReplaceSub => 'Buscar palabras y reemplazarlas en todo el PDF';

  @override
  String get toolCreateForm => 'Crear formulario rellenable';

  @override
  String get toolCreateFormSub => 'Campos de texto, casillas y firmas';

  @override
  String get toolAddLinks => 'Añadir enlace';

  @override
  String get toolAddLinksSub => 'Enlazar texto o zonas a webs, correos o páginas';

  @override
  String get toolDuplexScan => 'Escaneo a doble cara';

  @override
  String get toolDuplexScanSub => 'Escanea los anversos y luego los reversos, en orden';

  @override
  String get scanModeDuplex => 'Doble cara';

  @override
  String get duplexHint => 'Escanea primero todos los anversos';

  @override
  String get duplexScanBacks => '¿Anversos listos? Toca aquí y da la vuelta a la pila';

  @override
  String duplexBacks(int done, int total) {
    return 'Reversos $done de $total';
  }

  @override
  String get bookTwoPages => 'Dos páginas por foto';

  @override
  String get scanRemoveBlank => 'Quitar páginas en blanco';

  @override
  String get scanRemoveBlankBody => 'Omitir caras vacías, como el reverso de una hoja impresa por una cara';

  @override
  String get scanAllBlank => 'Todas las páginas parecen en blanco. Desactiva «Quitar páginas en blanco» para conservarlas.';

  @override
  String get commonAdd => 'Añadir';

  @override
  String get insertAction => 'Insertar páginas';

  @override
  String get insertScanAction => 'Abrir el escáner';

  @override
  String get insertPosition => 'Posición';

  @override
  String get insertAtStart => 'Al principio';

  @override
  String insertAfterPage(int page) {
    return 'Después de la página $page';
  }

  @override
  String get insertWhat => 'Qué insertar';

  @override
  String get insertBlank => 'En blanco';

  @override
  String get insertFromPdf => 'PDF';

  @override
  String get insertScan => 'Escaneo';

  @override
  String insertBlankCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count páginas en blanco', one: '1 página en blanco');
    return '$_temp0';
  }

  @override
  String get insertChoosePdf => 'Elegir un PDF';

  @override
  String get insertWhichPages => 'Páginas a insertar (vacío = todas)';

  @override
  String get insertScanInfo => 'Escanea las páginas nuevas con la cámara. Al exportar, se insertan en este PDF en la posición elegida, en una copia nueva; el original no cambia.';

  @override
  String blankAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Quitar $count páginas', one: 'Quitar 1 página', zero: 'Quitar páginas');
    return '$_temp0';
  }

  @override
  String get blankScanning => 'Buscando páginas en blanco…';

  @override
  String get blankNone => 'No se encontraron páginas en blanco';

  @override
  String blankFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se encontraron $count páginas en blanco. Toca una página para conservarla.',
      one: 'Se encontró 1 página en blanco. Tócala para conservarla.',
    );
    return '$_temp0';
  }

  @override
  String get recolorAction => 'Convertir';

  @override
  String get recolorGray => 'Escala de grises';

  @override
  String get recolorBw => 'Blanco y negro';

  @override
  String get recolorInfo => 'Las páginas se redibujan a 200 ppp en gris o en blanco y negro puro, ideal para imprimir. El texto sigue siendo buscable.';

  @override
  String get resizeAction => 'Cambiar tamaño';

  @override
  String get resizeSize => 'Tamaño de página';

  @override
  String get resizeMargin => 'Margen';

  @override
  String get marginNone => 'Ninguno';

  @override
  String get marginSmall => 'Pequeño (1 cm)';

  @override
  String get marginLarge => 'Grande (2 cm)';

  @override
  String get resizeInfo => 'El contenido de cada página se escala al nuevo tamaño y se centra, sin deformarse.';

  @override
  String get extractImagesAction => 'Extraer imágenes';

  @override
  String get extractImagesInfo => 'Guarda cada imagen incrustada en el PDF como un archivo propio, con su calidad original. Se omiten los duplicados.';

  @override
  String get extractImagesNone => 'Este PDF no tiene imágenes incrustadas.';

  @override
  String get tocAction => 'Guardar índice';

  @override
  String get tocEmpty => 'Este PDF aún no tiene índice. Añade entradas abajo.';

  @override
  String get tocTitle => 'Título';

  @override
  String get tocPage => 'Página';

  @override
  String get tocOutdent => 'Reducir sangría';

  @override
  String get tocIndent => 'Aumentar sangría';

  @override
  String get tocMoveUp => 'Subir';

  @override
  String get tocMoveDown => 'Bajar';

  @override
  String get tocAdd => 'Añadir entrada';

  @override
  String tocNewEntry(int number) {
    return 'Capítulo $number';
  }

  @override
  String get letterheadAction => 'Aplicar membrete';

  @override
  String get letterheadChoosePdf => 'PDF de membrete';

  @override
  String get letterheadChooseImage => '…o una imagen';

  @override
  String get letterheadFirstOnly => 'Solo la primera página';

  @override
  String get letterheadInfo => 'Tu membrete se coloca detrás del contenido de cada página, como un papel preimpreso.';

  @override
  String get pdfaAction => 'Crear PDF/A';

  @override
  String get pdfaInfo => 'Crea una copia de archivo PDF/A-2b: cada página se guarda como imagen con texto invisible y buscable. No se conservan enlaces, formularios ni capas.';

  @override
  String get replaceAction => 'Reemplazar todo';

  @override
  String replaceDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count coincidencias reemplazadas', one: '1 coincidencia reemplazada', zero: 'No se reemplazó nada');
    return '$_temp0';
  }

  @override
  String get findLabel => 'Buscar';

  @override
  String get replaceLabel => 'Reemplazar por';

  @override
  String get matchCase => 'Distinguir mayúsculas';

  @override
  String get findCountAction => 'Contar coincidencias';

  @override
  String get findNone => 'No se encontraron coincidencias';

  @override
  String findCount(int count, int pages) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count coincidencias', one: '1 coincidencia');
    String _temp1 = intl.Intl.pluralLogic(pages, locale: localeName, other: '$pages páginas', one: '1 página');
    return '$_temp0 en $_temp1';
  }

  @override
  String findSplit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coincidencias están divididas en varios fragmentos de texto y no se pueden reemplazar.',
      one: '1 coincidencia está dividida en varios fragmentos de texto y no se puede reemplazar.',
    );
    return '$_temp0';
  }

  @override
  String formAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Crear formulario ($count campos)', one: 'Crear formulario (1 campo)', zero: 'Crear formulario');
    return '$_temp0';
  }

  @override
  String formFieldsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count campos', one: '1 campo');
    return '$_temp0';
  }

  @override
  String get formFieldText => 'Texto';

  @override
  String get formFieldMultiline => 'Párrafo';

  @override
  String get formFieldCheckbox => 'Casilla';

  @override
  String get formFieldSignature => 'Firma';

  @override
  String get formDrawHint => 'Arrastra en la página para dibujar un campo. Toca un campo para moverlo, cambiar su tamaño o borrarlo.';

  @override
  String get linkTargetTitle => 'Enlazar a';

  @override
  String get linkWebsite => 'Sitio web';

  @override
  String get linkEmail => 'Correo';

  @override
  String get linkPhone => 'Teléfono';

  @override
  String get linkPage => 'Página';

  @override
  String linkToPage(int page) {
    return 'Página $page';
  }

  @override
  String linksAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Añadir $count enlaces', one: 'Añadir 1 enlace', zero: 'Añadir enlaces');
    return '$_temp0';
  }

  @override
  String get linkDrawHint => 'Mantén pulsado o toca dos veces un texto para seleccionarlo, o arrastra sobre cualquier zona. Toca un enlace para moverlo, cambiar su tamaño, editarlo o borrarlo.';

  @override
  String get toolTypicalUse => 'Uso típico';

  @override
  String get toolOpen => 'Abrir herramienta';

  @override
  String toolInfoFor(String tool) {
    return 'Acerca de $tool';
  }

  @override
  String toolAbout(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Abre cualquier PDF con zoom fluido, búsqueda, marcadores y miniaturas, y recuerda dónde lo dejaste.',
      'read_aloud': 'Lee el documento en voz alta con las voces del teléfono y resalta cada frase. Elige la voz, la velocidad y la página de inicio.',
      'reading_mode': 'Muestra las páginas a pantalla completa sin barras, con un modo nocturno más cómodo para la vista.',
      'scan': 'Captura documentos en papel con la cámara: Paperly detecta los bordes, endereza la página, limpia el fondo y guarda un PDF.',
      'duplex_scan': 'Escanea todas las caras delanteras de una pila, dale la vuelta y escanea los reversos. Paperly ordena cada página y puede omitir los reversos en blanco.',
      'high_speed_scan': 'Captura una página automáticamente cada vez que sostienes una nueva quieta bajo la cámara, sin tocar la pantalla.',
      'id_scan': 'Escanea el anverso y el reverso de un documento de identidad y los coloca a tamaño real en una página.',
      'receipt_scan': 'Escanea tickets largos y estrechos y lee la tienda, la fecha, el total y el impuesto para tus gastos.',
      'book_scan': 'Escanea libros abiertos, aplana las páginas curvadas y puede separar una doble página en dos.',
      'image_to_pdf': 'Convierte fotos e imágenes (JPG, PNG, WEBP) en un solo PDF con el orden, tamaño y márgenes que elijas.',
      'text_to_pdf': 'Crea un PDF limpio a partir de texto escrito o pegado.',
      'web_to_pdf': 'Guarda una página web pública como PDF con el motor de navegador del teléfono.',
      'edit_text': 'Cambia el texto existente, añade texto nuevo y coloca imágenes directamente en las páginas. Las fuentes se imitan lo más fielmente posible.',
      'annotate': 'Resalta, subraya, dibuja y añade notas, formas y sellos. Las anotaciones siguen siendo editables en otros lectores PDF.',
      'add_image': 'Coloca una imagen, logotipo o foto en cualquier página; muévela, cambia su tamaño y gírala.',
      'whiteout': 'Cubre contenido con recuadros blancos para ocultarlo visualmente. El texto debajo aún se puede encontrar; usa Censurar para eliminarlo de verdad.',
      'find_replace': 'Busca una palabra o frase en el PDF y reemplaza cada coincidencia manteniendo el aspecto del texto.',
      'add_links': 'Convierte texto seleccionado o cualquier zona de la página en un enlace a un sitio web, un correo, un teléfono u otra página. Los enlaces se pueden mover, redimensionar, editar o quitar antes de guardar.',
      'sign': 'Dibuja, escribe o importa tu firma, colócala en la página y ajusta su tamaño, posición y ángulo. Es una firma de imagen, no una firma digital con certificado.',
      'fill_forms': 'Rellena los campos de texto, casillas y listas de formularios PDF interactivos y guarda el formulario completo.',
      'create_form': 'Dibuja campos de texto, casillas y campos de firma rellenables en cualquier PDF.',
      'merge': 'Combina varios PDF en un solo archivo en el orden que elijas.',
      'split': 'Divide un PDF en archivos separados por rangos, página a página o por un número fijo de páginas.',
      'organize': 'Reordena, gira, duplica y elimina páginas con miniaturas.',
      'extract_pages': 'Copia las páginas elegidas en un PDF nuevo sin cambiar el original.',
      'crop_pages': 'Recorta los márgenes de una página o de todas.',
      'insert_pages': 'Añade páginas en blanco, páginas de otro PDF o páginas escaneadas en cualquier posición.',
      'remove_blank': 'Encuentra páginas vacías o casi vacías y te deja revisarlas antes de borrarlas.',
      'resize_pages': 'Ajusta todas las páginas a A4, Carta, Legal, A5 o A3 con el margen que elijas.',
      'toc': 'Crea y edita los marcadores (índice) que muestran los lectores PDF en su panel lateral.',
      'compress': 'Reduce el tamaño del PDF optimizando imágenes y estructura, y muestra el tamaño real antes y después.',
      'flatten': 'Integra anotaciones y campos de formulario en la página para que ya no se puedan cambiar.',
      'repair': 'Reconstruye la estructura interna de un PDF que no se abre o se muestra mal.',
      'grayscale': 'Crea una copia del PDF en escala de grises o en blanco y negro puro, con el texto seleccionable.',
      'pdf_to_jpg': 'Guarda cada página como imagen JPG con la resolución que elijas.',
      'pdf_to_png': 'Guarda cada página como imagen PNG sin pérdida.',
      'pdf_to_text': 'Exporta todo el texto del PDF a un archivo TXT.',
      'extract_images': 'Guarda las imágenes incluidas en un PDF como archivos separados, sin duplicados.',
      'pdfa': 'Crea una copia PDF/A para archivo a largo plazo, con un aspecto que se mantendrá igual en el futuro.',
      'office_to_pdf': 'Convierte archivos de Word, Excel y PowerPoint (DOCX, XLSX, PPTX) a PDF en tu teléfono.',
      'pdf_to_office': 'Convierte un PDF en un documento de Word, una hoja de Excel o una presentación de PowerPoint editables. Antes de convertir ves qué se conservará.',
      'protect': 'Cifra el PDF con una contraseña (AES-256) y puede bloquear la impresión o la copia.',
      'unlock': 'Quita la contraseña de un PDF que tienes permiso para abrir, usando la contraseña correcta.',
      'redact': 'Marca zonas o busca palabras, ajusta los recuadros negros y elimina para siempre el contenido de debajo, sin posibilidad de recuperarlo.',
      'metadata': 'Muestra y elimina propiedades ocultas del documento, como autor, título, aplicación de origen y fechas.',
      'watermark': 'Añade CONFIDENCIAL, BORRADOR, COPIA o tu propio texto en las páginas, con el color, ángulo y opacidad que elijas.',
      'page_numbers': 'Añade números de página en cualquier esquina o en el centro, con el formato, tamaño y número inicial que elijas.',
      'header_footer': 'Crea encabezados y pies con zonas izquierda, centro y derecha para texto, logotipos, fechas, nombre de archivo y números de página, con vista previa en directo.',
      'stamp': 'Coloca un sello enmarcado como APROBADO, RECHAZADO, REVISADO, BORRADOR o tu propio texto, con la fecha de hoy si quieres.',
      'letterhead': 'Coloca tu membrete en PDF o una imagen detrás de cada página, o solo de la primera.',
      'ocr': 'Reconoce el texto de páginas escaneadas y fotos en tu teléfono para que puedas copiarlo y editarlo.',
      'searchable_pdf': 'Añade una capa de texto invisible a las páginas escaneadas para poder buscar y copiar el texto del PDF.',
      'ask_pdf': 'Haz preguntas con tus palabras y recibe respuestas basadas solo en el documento, con las páginas de origen.',
      'summarize': 'Resume el documento y enumera puntos clave, fechas e importes, cada uno enlazado a su página.',
      'tasks': 'Enumera las tareas, obligaciones y plazos de un documento, con el responsable y la página de origen.',
      'compare': 'Compara dos versiones de un PDF y muestra el texto añadido, eliminado y cambiado.',
      'extract_tables': 'Detecta tablas en las páginas y las exporta a CSV para hojas de cálculo.',
      'receipt_extract': 'Lee el comercio, la fecha, el total y el impuesto de los tickets y los exporta a CSV.',
      'translate': 'Traduce el texto del documento a otro idioma y lo guarda en un PDF nuevo.',
      'study': 'Crea material de estudio a partir de un PDF: apuntes, tarjetas, cuestionarios, preguntas de práctica y de examen, glosarios, esquemas y más, cada uno enlazado a su página.',
      'multi_ai': 'Haz una pregunta sobre varios documentos a la vez y obtén una respuesta que indica el documento y la página de cada dato.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String toolUseCase(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Abrir un contrato recibido por correo y buscar «rescisión».',
      'read_aloud': 'Escuchar un informe durante el trayecto.',
      'reading_mode': 'Leer un capítulo largo en la cama por la noche.',
      'scan': 'Escanear un contrato firmado y devolverlo en PDF.',
      'duplex_scan': 'Digitalizar de una vez un montón de cartas a doble cara.',
      'high_speed_scan': 'Escanear unos apuntes de 20 páginas en un minuto.',
      'id_scan': 'Enviar una copia de tu DNI a un casero.',
      'receipt_scan': 'Guardar los tickets de un viaje de trabajo para el reembolso.',
      'book_scan': 'Escanear un capítulo de un libro de la biblioteca.',
      'image_to_pdf': 'Unir las fotos de tus deberes en un solo PDF.',
      'text_to_pdf': 'Convertir una nota rápida en un PDF para compartir.',
      'web_to_pdf': 'Guardar un artículo en línea para leerlo sin conexión.',
      'edit_text': 'Corregir una errata en una factura PDF.',
      'annotate': 'Comentar un borrador para un compañero.',
      'add_image': 'Añadir el logotipo de tu empresa a un presupuesto.',
      'whiteout': 'Ocultar una nota a mano antes de imprimir.',
      'find_replace': 'Cambiar «2025» por «2026» en toda una lista de precios.',
      'add_links': 'Hacer clicable la dirección web de un folleto.',
      'sign': 'Firmar un contrato de alquiler y devolverlo.',
      'fill_forms': 'Rellenar una solicitud de empleo en el teléfono.',
      'create_form': 'Crear un formulario de inscripción que se rellene en el móvil.',
      'merge': 'Unir carta de presentación, CV y certificados en un archivo.',
      'split': 'Separar los capítulos de un manual.',
      'organize': 'Poner en orden páginas escaneadas.',
      'extract_pages': 'Enviar solo la página 3 de un informe largo.',
      'crop_pages': 'Quitar márgenes blancos anchos antes de imprimir.',
      'insert_pages': 'Añadir una página firmada y escaneada a un contrato.',
      'remove_blank': 'Limpiar un escaneo que incluye reversos en blanco.',
      'resize_pages': 'Pasar un documento en tamaño Carta a A4 antes de imprimir.',
      'toc': 'Añadir marcadores de capítulos a una tesis larga.',
      'compress': 'Reducir un escaneo para que quepa como adjunto de correo.',
      'flatten': 'Bloquear un formulario rellenado antes de enviarlo.',
      'repair': 'Recuperar un PDF cuya descarga se cortó.',
      'grayscale': 'Ahorrar tinta al imprimir diapositivas en color.',
      'pdf_to_jpg': 'Publicar una página de un folleto en redes sociales.',
      'pdf_to_png': 'Obtener una imagen nítida de un diagrama.',
      'pdf_to_text': 'Copiar el texto de un informe en una app de notas.',
      'extract_images': 'Sacar las fotos de productos de un catálogo.',
      'pdfa': 'Archivar facturas para tu gestor.',
      'office_to_pdf': 'Convertir un CV de Word en PDF antes de enviar una candidatura.',
      'pdf_to_office': 'Editar en Word el texto de una carta en PDF.',
      'protect': 'Proteger una nómina antes de enviarla por correo.',
      'unlock': 'Quitar la contraseña de un extracto bancario que abres a menudo.',
      'redact': 'Eliminar datos personales antes de compartir un documento.',
      'metadata': 'Quitar tu nombre de un archivo antes de publicarlo.',
      'watermark': 'Marcar una propuesta como BORRADOR.',
      'page_numbers': 'Numerar las páginas de un folleto impreso.',
      'header_footer': 'Poner tu logotipo arriba y «Página 2 de 14» abajo.',
      'stamp': 'Marcar una factura como APROBADA.',
      'letterhead': 'Pasar una carta sencilla al papel con membrete de la empresa.',
      'ocr': 'Copiar un párrafo de la página escaneada de un libro.',
      'searchable_pdf': 'Hacer que un archivo escaneado se pueda buscar.',
      'ask_pdf': 'Preguntar «¿Cuál es el plazo de preaviso?» sobre un contrato.',
      'summarize': 'Captar lo esencial de un informe de 40 páginas.',
      'tasks': 'Ver qué debes hacer, y cuándo, en un contrato de alquiler.',
      'compare': 'Comprobar qué cambió en un contrato revisado.',
      'extract_tables': 'Pasar una tabla de precios a Excel.',
      'receipt_extract': 'Preparar una nota de gastos.',
      'translate': 'Leer en español un contrato escrito en alemán.',
      'study': 'Repasar un tema del curso con tarjetas y un cuestionario de práctica.',
      'multi_ai': 'Comparar los precios de tres presupuestos.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String successSavedTo(String path) {
    return 'Guardado en $path';
  }

  @override
  String saveFolderLost(String folder) {
    return 'Paperly ya no puede escribir en $folder. Vuelve a elegir la carpeta en Ajustes.';
  }

  @override
  String get saveFolderAskTitle => '¿Dónde debe guardar Paperly tus archivos?';

  @override
  String saveFolderAskBody(String folder) {
    return 'Elige una carpeta una sola vez. Tus PDF, escaneos y conversiones se guardarán allí, visibles en tu gestor de archivos. Consejo: crea una carpeta llamada $folder en Documents.';
  }

  @override
  String get saveFolderChoose => 'Elegir carpeta';

  @override
  String get saveFolderNotNow => 'Ahora no';

  @override
  String get settingsSaveLocationDocumentsBody => 'Recomendado. Visible en Archivos y otras apps, ordenado en PDF, Scans, Word, Excel y más.';

  @override
  String get settingsSaveLocationPick => 'Elegir una carpeta…';

  @override
  String settingsSaveLocationChange(String folder) {
    return 'Cambiar carpeta ($folder)';
  }

  @override
  String get settingsSaveLocationPickBody => 'Guardar en una carpeta que elijas, en el teléfono o en una tarjeta SD.';

  @override
  String get settingsSaveLocationAppOnly => 'Solo dentro de Paperly';

  @override
  String get settingsSaveLocationAppOnlyBody => 'Los archivos se quedan en la biblioteca privada de la app. Usa Compartir o Guardar en el dispositivo para copiar uno.';

  @override
  String settingsSaveLocationNow(String path) {
    return 'Los archivos nuevos se guardarán en $path';
  }

  @override
  String get commonEdit => 'Editar';

  @override
  String get linkHighlight => 'Resaltar';

  @override
  String get linkAddLink => 'Añadir enlace';

  @override
  String linksSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Guardar $count cambios', one: 'Guardar 1 cambio', zero: 'Guardar');
    return '$_temp0';
  }

  @override
  String get redactPreviewBanner => 'Vista previa: aún no se elimina nada. Ajusta los recuadros y toca Aplicar para eliminar el contenido para siempre.';

  @override
  String get redactPreviewLabel => 'Vista previa';

  @override
  String get redactDone => 'Censura aplicada';

  @override
  String get signAddSignature => 'Añadir firma';

  @override
  String get signPlacingHint => 'Arrastra para mover · una esquina para redimensionar · el tirador superior gira';

  @override
  String get hfContent => 'Contenido';

  @override
  String get hfBlank => 'Vacío';

  @override
  String get hfText => 'Texto';

  @override
  String get hfPageNumber => 'Número de página';

  @override
  String get hfPageOfTotalLabel => 'Página X de Y';

  @override
  String get hfTotalPages => 'Total de páginas';

  @override
  String get hfDate => 'Fecha';

  @override
  String get hfFileName => 'Nombre del archivo';

  @override
  String get hfImage => 'Imagen / logotipo';

  @override
  String hfPageOfTotal(String page, String total) {
    return 'Página $page de $total';
  }

  @override
  String get hfTextHint => 'p. ej. CONFIDENCIAL o el nombre de un proyecto';

  @override
  String get hfChooseImage => 'Elegir imagen';

  @override
  String get hfChangeImage => 'Cambiar imagen';

  @override
  String get hfImageSize => 'Tamaño del logotipo';

  @override
  String get hfFont => 'Fuente';

  @override
  String get hfMargin => 'Margen';

  @override
  String get hfSkipFirst => 'Primera página diferente';

  @override
  String get hfSkipFirstBody => 'Sin encabezado ni pie en la página 1 (portada)';

  @override
  String get hfMirror => 'Reflejar en páginas pares';

  @override
  String get hfMirrorBody => 'Intercambia izquierda y derecha en las páginas pares, para folletos impresos';

  @override
  String get convertFidelityLayoutDocx =>
      'Convertido en tu teléfono en un documento de Word editable: el texto conserva sus fuentes, tamaños, grosor, colores y su lugar en la página; se mantienen las zonas de color, líneas, bordes de tabla, imágenes (con transparencia) y el encabezado/pie, y las tablas siguen siendo tablas reales. Los gráficos y logotipos dibujados no se redibujan.';

  @override
  String get convertFidelityLayoutPptx =>
      'Convertido en tu teléfono: una diapositiva por página. Imágenes, formas y colores quedan igual, y todo el texto pasa a cuadros de texto editables en su sitio.';

  @override
  String get studyConcepts => 'Conceptos clave';

  @override
  String get studySummary => 'Resumen de sección';

  @override
  String get studyOutline => 'Esquema de estudio';

  @override
  String get studyMindmap => 'Mapa mental';

  @override
  String get studyFormulas => 'Fórmulas';

  @override
  String get studyCompare => 'Comparar conceptos';

  @override
  String get studyExam => 'Modo examen';

  @override
  String get studyLikely => 'Posibles preguntas de examen';

  @override
  String get studyReview => 'Repaso de memoria';

  @override
  String get studyAskMe => 'Pregúntame';

  @override
  String get studyLearn => 'Aprender';

  @override
  String get studyPractise => 'Practicar';

  @override
  String get studyScope => 'De';

  @override
  String get studyCompareHint => 'Qué comparar, p. ej. TCP y UDP';

  @override
  String studySource(int page) {
    return 'Fuente: página $page';
  }

  @override
  String get studyAskMeStart => 'Empezar preguntas';

  @override
  String get studyNothingFound => 'No se encontró nada de este tipo en las páginas elegidas.';

  @override
  String get studyRegenerate => 'Regenerar';

  @override
  String get studySave => 'Guardar serie';

  @override
  String get studySaved => 'Serie guardada en este dispositivo';

  @override
  String get studySavedSets => 'Series guardadas';

  @override
  String get studyNoSavedSets => 'Aún no hay series guardadas para este documento.';

  @override
  String get studyShowAnswer => 'Ver respuesta';

  @override
  String get studyShowAllAnswers => 'Ver todas las respuestas';

  @override
  String get studyHideAllAnswers => 'Ocultar respuestas';

  @override
  String studyReviewProgress(int done, int total) {
    return '$done de $total repasadas';
  }

  @override
  String studyReviewDone(int known, int total) {
    return 'Sabías $known de $total';
  }

  @override
  String get studyReviewAgain => 'Repasar las falladas';

  @override
  String get studyGotIt => 'Lo sabía';

  @override
  String get studyAgain => 'Otra vez';

  @override
  String studyQuestionOf(int n, int total) {
    return 'Pregunta $n de $total';
  }

  @override
  String get studyYourAnswer => 'Tu respuesta';

  @override
  String get studyCheckAnswer => 'Comprobar mi respuesta';

  @override
  String get studyVerdictCorrect => 'Correcto';

  @override
  String get studyVerdictPartly => 'En parte';

  @override
  String get studyVerdictIncorrect => 'No del todo';

  @override
  String get studyMissing => 'Puntos que faltan';

  @override
  String get studyModelAnswer => 'Respuesta esperada';

  @override
  String get studyNextQuestion => 'Siguiente pregunta';

  @override
  String studyAskMeDone(int n) {
    return 'Listo: $n preguntas respondidas';
  }

  @override
  String studyAverageScore(int score) {
    return 'Puntuación media: $score/100';
  }

  @override
  String get commonShowInFolder => 'Mostrar en la carpeta';

  @override
  String showInFolderManual(String folder) {
    return 'Abre tu app Archivos: el archivo está en $folder';
  }

  @override
  String get hfEnterHeaderText => 'Escribe el texto del encabezado';

  @override
  String get hfEnterFooterText => 'Escribe el texto del pie de página';

  @override
  String get hfFontDefault => 'Predeterminada';

  @override
  String hfFontCompatible(String font) {
    return 'Compatible con $font';
  }

  @override
  String get hfBold => 'Negrita';

  @override
  String get aiPeopleOrgs => 'Personas y organizaciones';

  @override
  String get aiTimeline => 'Cronología del documento';

  @override
  String get aiKeyTerms => 'Términos y cláusulas clave';

  @override
  String get aiTypePerson => 'Persona';

  @override
  String get aiTypeOrganization => 'Organización';

  @override
  String get aiTypeClause => 'Cláusula';

  @override
  String get aiTypeTerm => 'Término';

  @override
  String get ocrAutoNote => 'Detecta por sí mismo páginas en árabe, en escritura latina o mixtas árabe/latín.';

  @override
  String get ocrArabicNote => 'Se lee con Tesseract (árabe e inglés en la misma página).';

  @override
  String get ocrLatinNote => 'Inglés, francés, español, alemán e italiano comparten un reconocedor de escritura latina: cualquiera lee los cinco.';

  @override
  String ocrPagesWithoutText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas no tenían texto legible y quedan solo como imagen.',
      one: '1 página no tenía texto legible y queda solo como imagen.',
    );
    return '$_temp0';
  }

  @override
  String get scanNotSearchableTitle => 'Este PDF no admite búsquedas';

  @override
  String get scanOcrNoText => 'No se reconoció texto en las páginas escaneadas, así que el escaneo se guardó sin capa de texto. Vuelve a intentarlo con mejor luz o elige el idioma del documento.';

  @override
  String get scanOcrFailed => 'Se reconoció el texto, pero no se pudo añadir como capa de búsqueda, así que el escaneo se guardó sin ella. Usa PDF con búsqueda sobre él para reintentarlo.';

  @override
  String get qaImportPdf => 'Importar PDF';

  @override
  String get qaScanSub => 'Cámara y OCR';

  @override
  String get qaImportSub => 'Nube y dispositivo';

  @override
  String get qaEditSub => 'Texto y objetos';

  @override
  String get qaToolsSuite => 'Herramientas';

  @override
  String qaToolsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count utilidades', one: '1 utilidad');
    return '$_temp0';
  }

  @override
  String get homeAiStudy => 'Estudio IA';

  @override
  String get categoryTax => 'Impuestos';

  @override
  String get filesViewAll => 'Ver todo';

  @override
  String get filesAllFoldersTitle => 'Todas las carpetas';

  @override
  String get searchFolders => 'Carpetas';

  @override
  String get searchDocuments => 'Documentos';

  @override
  String get settingsAccent => 'Color de acento';

  @override
  String get accentIndigo => 'Índigo Paperly';

  @override
  String get accentViolet => 'Violeta';

  @override
  String get accentEmerald => 'Esmeralda';

  @override
  String get accentBlue => 'Azul';

  @override
  String get accentRose => 'Rosa';

  @override
  String get settingsAppLock => 'Bloqueo biométrico';

  @override
  String get settingsAppLockSub => 'Pide huella o rostro al abrir Paperly. El bloqueo de pantalla sirve de respaldo.';

  @override
  String get settingsAppLockCredential => 'No hay huella ni rostro configurados: Paperly pedirá el bloqueo de pantalla (PIN, patrón o contraseña).';

  @override
  String get settingsAppLockNotEnrolled => 'Configura una huella, un rostro o un bloqueo de pantalla en los ajustes de Android para usarlo.';

  @override
  String get settingsAppLockUnavailable => 'Este dispositivo no tiene sensor biométrico ni bloqueo de pantalla, así que Paperly no se puede bloquear.';

  @override
  String get appLockReason => 'Desbloquear Paperly';

  @override
  String get appLockTitle => 'Paperly está bloqueado';

  @override
  String get appLockBody => 'Desbloquea con tu huella, tu rostro o el bloqueo de pantalla.';

  @override
  String get appLockUnlock => 'Desbloquear';

  @override
  String get hfShowPage => 'Ver la página entera';

  @override
  String get hfZoomHeader => 'Ampliar el encabezado';

  @override
  String get hfZoomFooter => 'Ampliar el pie de página';

  @override
  String get signVault => 'Bóveda';

  @override
  String get signDrawTab => 'Dibujar';

  @override
  String get signImageTab => 'Imagen';

  @override
  String get signImageBody => 'Elige una foto o imagen de tu firma. Paperly recorta los márgenes vacíos.';

  @override
  String get signRemoveBackground => 'Quitar el fondo blanco';

  @override
  String get signRemoveBackgroundBody => 'El papel se vuelve transparente; la tinta conserva su color';

  @override
  String get signChooseImage => 'Elegir imagen';

  @override
  String get signAutoSave => 'Guardar en la bóveda';

  @override
  String get signAutoSaveBody => 'Las firmas nuevas se guardan para reutilizarlas con un toque';

  @override
  String get signDateStamp => 'Incluir la fecha';

  @override
  String get signDateStampBody => 'La fecha de hoy bajo la firma';

  @override
  String get signVaultTitle => 'Firmas guardadas';

  @override
  String get signVaultPrivate => 'En el dispositivo';

  @override
  String get signDefault => 'Predeterminada';

  @override
  String get signSetDefault => 'Usar por defecto';

  @override
  String get adPanelNote => 'Los anuncios mantienen Paperly gratis';
}
