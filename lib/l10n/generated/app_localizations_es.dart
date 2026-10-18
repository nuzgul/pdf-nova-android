// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'PDF NOVA';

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
  String get profileTooltip => 'Tu PDF NOVA';

  @override
  String get profileTitle => 'Tu PDF NOVA';

  @override
  String get profilePlanFree => 'Plan gratuito';

  @override
  String get profilePlanPremium => 'PDF NOVA Pro';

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
  String get homeStorageTitle => 'Biblioteca de PDF NOVA';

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
    return '«$name» se eliminará de PDF NOVA de forma permanente. Las copias guardadas en otros lugares no se ven afectadas.';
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
  String get docDetailsLocationValue => 'Biblioteca privada de PDF NOVA (este dispositivo)';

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
  String get toolDisabledNeedsBackend => 'Requiere el servicio en la nube de PDF NOVA (no configurado)';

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
  String get toolReadAloud => 'Lectura en voz alta y audio';

  @override
  String get toolReadAloudSub => 'Escucha un PDF o guárdalo como MP3';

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
  String get toolWhiteoutSub => 'Tapa visualmente (no es seguro)';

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
  String get toolRepair => 'Reparar y reconstruir PDF';

  @override
  String get toolRepairSub => 'Repara un PDF dañado';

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
  String get toolOfficeToPdfSub => 'De Word, Excel y PowerPoint a PDF';

  @override
  String get toolPdfToOffice => 'PDF a Office';

  @override
  String get toolPdfToOfficeSub => 'PDF a Word, Excel o PowerPoint editables';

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
  String get toolRedactSub => 'Elimina para siempre el contenido sensible';

  @override
  String get toolMetadata => 'Quitar metadatos';

  @override
  String get toolMetadataSub => 'Ver o quitar las propiedades del documento';

  @override
  String get toolWatermark => 'Marca de agua';

  @override
  String get toolWatermarkSub => 'Añadir CONFIDENCIAL, BORRADOR o tu propio texto';

  @override
  String get toolPageNumbers => 'Números de página';

  @override
  String get toolPageNumbersSub => 'Añade números de página en cualquier posición';

  @override
  String get toolHeaderFooter => 'Encabezado y pie';

  @override
  String get toolHeaderFooterSub => 'Texto, logotipos, fechas y números de página';

  @override
  String get toolStamp => 'Sellos';

  @override
  String get toolStampSub => 'Sellos de aprobado, borrador o personalizados';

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
  String get toolAskPdfSub => 'Respuestas con referencias de página';

  @override
  String get toolSummarize => 'Resumir PDF';

  @override
  String get toolSummarizeSub => 'Puntos clave, fechas e importes con página';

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
  String get toolStudySub => 'Apuntes, tarjetas y cuestionarios de un PDF';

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
  String get settingsScanQuality => 'Ajuste de calidad de escaneo';

  @override
  String get scanQualityStandard => 'Estándar (150 DPI)';

  @override
  String get scanQualityHigh => 'Alta (200 DPI)';

  @override
  String get scanQualityMax => 'Super HD (300 DPI)';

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
  String get settingsPrivacy => 'Privacidad y procesamiento';

  @override
  String get settingsLocalFirst => 'Local primero';

  @override
  String get settingsCloudProcessing => 'Procesamiento en la nube';

  @override
  String get settingsCloudProcessingSub => 'Confirmar cada tarea de IA o nube';

  @override
  String get settingsCloudNote => 'Se procesa en este dispositivo. El contenido solo se envía a PDF NOVA cuando confirmas una tarea de IA o de nube.';

  @override
  String get settingsAutoPurge => 'Borrar archivos temporales';

  @override
  String get settingsAutoPurgeSub => 'Borra los temporales tras 24 horas';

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
  String get settingsSmartCategoriesSub => 'Según nombres y texto';

  @override
  String get settingsAdPrivacy => 'Opciones de privacidad de anuncios';

  @override
  String get settingsAi => 'Preferencias del copiloto IA';

  @override
  String get settingsAiEngine => 'Motor de IA';

  @override
  String get settingsAiEngineCloud => 'Nube de PDF NOVA (pregunta antes de enviar)';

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
  String get settingsAbout => 'Acerca de PDF NOVA';

  @override
  String get settingsReading => 'Lectura';

  @override
  String get settingsKeepAwake => 'Mantener la pantalla encendida al leer';

  @override
  String get settingsNightReading => 'Filtro de lectura nocturna';

  @override
  String get settingsNightReadingSub => 'Oscurece la pantalla, no los archivos';

  @override
  String settingsVersion(String version) {
    return 'PDF NOVA para Android • v$version';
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
  String get aboutTitle => 'Acerca de PDF NOVA';

  @override
  String get aboutBody => 'PDF NOVA es un espacio de trabajo documental local para leer, escanear, editar, firmar y convertir PDF.';

  @override
  String get aboutLicenses => 'Licencias de código abierto';

  @override
  String get helpTitle => 'Ayuda y soporte';

  @override
  String get helpFaqOpen => '¿Cómo abro un PDF desde otra app?';

  @override
  String get helpFaqOpenA => 'Elige «Abrir con» o «Compartir» en cualquier app y selecciona PDF NOVA. El archivo se copia en tu biblioteca privada de PDF NOVA.';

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
  String get helpFaqRedactA => 'Sí. Las páginas censuradas se reconstruyen como imágenes sin las zonas marcadas y PDF NOVA comprueba que el texto ya no se puede extraer.';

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
  String get onbPrivacyBody => 'PDF NOVA funciona en tu dispositivo. No se sube nada salvo que elijas una función en la nube, y antes se te preguntará.';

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
  String get errPermissionDenied => 'PDF NOVA no tiene permiso para hacer eso.';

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
  String get errAiUnavailable => 'La IA no está disponible. El servicio de PDF NOVA no está configurado o no responde.';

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
  String get permCameraBody => 'PDF NOVA usa la cámara solo para escanear documentos. Las fotos se quedan en este dispositivo.';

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
  String get successSavedToLibrary => 'Guardado en tu biblioteca de PDF NOVA';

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
  String get viewerEditPdf => 'Editar';

  @override
  String get viewerAskAi => 'Preguntar a la IA';

  @override
  String get passwordTitle => 'Se requiere contraseña';

  @override
  String get passwordBody => 'Este PDF está protegido. Introduce su contraseña para abrirlo. PDF NOVA nunca la guarda.';

  @override
  String get passwordHint => 'Contraseña';

  @override
  String get passwordShow => 'Mostrar contraseña';

  @override
  String get passwordHide => 'Ocultar contraseña';

  @override
  String get premiumAccess => 'ACCESO PDFNOVA PRO';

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
  String get premiumUnavailable => 'Las suscripciones aún no están disponibles en esta versión o dispositivo. PDF NOVA sigue siendo totalmente gratis de usar.';

  @override
  String get premiumWelcome => 'Te damos la bienvenida a PDF NOVA Pro';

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
  String rewardWatch(int count) {
    return 'Ver anuncio • desbloquear $count';
  }

  @override
  String get rewardViewPremium => 'Ver Premium';

  @override
  String get rewardFootnote => 'PDF NOVA con anuncios • tu documento sigue abierto y sin cambios';

  @override
  String get rewardLoading => 'Cargando anuncio…';

  @override
  String get rewardLoadingBody => 'El anuncio lo proporciona Google. Su duración y su botón de cierre dependen del anuncio.';

  @override
  String get rewardGrantedBody => 'Gracias por apoyar a PDF NOVA. Tu exportación continuará ahora.';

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
  String get originalsUntouched => 'Tus archivos originales nunca se modifican: PDF NOVA crea un documento nuevo.';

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
  String get organizeHint => 'Toca para seleccionar • mantén pulsado y arrastra para reordenar. Las páginas nuevas van después de la selección.';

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
  String get imgNone => 'Añade una imagen desde la galería, la cámara o tus archivos y arrástrala a su sitio.';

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
  String get protectAction => 'Bloquear y proteger';

  @override
  String get protectInfo => 'Se crea una copia cifrada nueva en este dispositivo. Tu contraseña y tu documento nunca se suben.';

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
  String get protectNoRecovery => 'PDF NOVA nunca guarda esta contraseña y no puede recuperarla. Guárdala en un lugar seguro.';

  @override
  String get unlockAction => 'Quitar contraseña';

  @override
  String get unlockInfo => 'Has introducido la contraseña correcta. PDF NOVA guardará una copia sin protección; se conserva el original protegido.';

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
      'La copia limpia se vuelve a leer y la pantalla de resultado muestra todas las propiedades que quedan. El original no se modifica. El texto oculto, los comentarios y los datos de formularios no son metadatos: usa Censurar o Aplanar.';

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
  String get flattenWarning => 'Aplanar reduce la edición: los campos ya no se pueden rellenar ni las anotaciones editar. PDF NOVA guarda una copia nueva y conserva el original.';

  @override
  String get repairAction => 'Reparar y guardar copia';

  @override
  String get repairInfo =>
      'PDF NOVA vuelve a leer el archivo con un motor PDF tolerante y escribe una estructura nueva y limpia. Así se arreglan muchos archivos dañados (tablas de referencias rotas, guardados incompletos). Los archivos que no se pueden abrir en absoluto no se pueden reparar en el dispositivo.';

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
  String get filterColor => 'Color';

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
  String get scanIdPrivacy => 'Los escaneos de identidad se quedan en este dispositivo. PDF NOVA nunca sube ni lee datos de identidad de ellos.';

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
  String get ocrSearchableInfo => 'Mantiene cada página tal cual y añade una capa de texto invisible, para que el PDF se pueda buscar y seleccionar. PDF NOVA comprueba el resultado antes de guardar.';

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
  String get receiptNothingFound => 'PDF NOVA no encontró campos de recibo. Puedes escribirlos y exportar igualmente.';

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
  String get annHintWhiteout => 'Arrastra para cubrir una zona. Toca una tapa para moverla, redimensionarla, cambiar su color, duplicarla o eliminarla.';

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
  String get editExistingBody => 'Tu texto sustituye a este en el PDF, con la misma fuente, tamaño y color.';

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
  String get editSerif => 'Serifa';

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
  String get compareOriginal => 'Base';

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
  String get compareIdenticalBody => 'El texto de cada página coincide. No se comparan imágenes ni colores.';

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
  String get aiName => 'PDF NOVA Intelligence';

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
  String get aiModeLocalBodyCanEnable => 'Nada sale de tu teléfono. Las respuestas son pasajes citados con su número de página. Activa PDF NOVA AI para obtener respuestas redactadas.';

  @override
  String get aiModeCloud => 'PDF NOVA AI está activado';

  @override
  String get aiModeCloudBody =>
      'Solo se envían al servidor de PDF NOVA los pasajes relevantes para tu pregunta, para redactar una respuesta con citas. No se guardan ni se usan para entrenar. Puedes desactivarlo en Ajustes.';

  @override
  String get aiEnableCloud => 'Activar PDF NOVA AI';

  @override
  String get aiConsentTitle => '¿Enviar pasajes a PDF NOVA AI?';

  @override
  String get aiConsentBody =>
      'Para redactar respuestas, PDF NOVA envía las partes de tu documento que coinciden con tu pregunta (no el archivo completo) al servidor de PDF NOVA, que usa un modelo de IA para responder. No se guarda nada después de devolver la respuesta y nada se usa para entrenar ni para anuncios. Puedes desactivarlo en Ajustes.';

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
  String get aiTagCloud => 'PDF NOVA AI';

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
  String get webPrivacy => 'Tu teléfono descarga la página directamente. Los servidores de PDF NOVA no intervienen.';

  @override
  String get webLimits =>
      'La página se imprime tal como el sitio la muestra en este teléfono. PDF NOVA nunca evita inicios de sesión, muros de pago ni restricciones del sitio, así que esas páginas pueden quedar incompletas. Las páginas creadas con scripts pueden no mostrarse del todo: revisa el resultado antes de compartirlo.';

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
      'La conversión de Office se hace en el servidor de PDF NOVA. El archivo se envía por una conexión cifrada, se convierte, se te devuelve y se elimina del servidor de inmediato. Nunca se usa para nada más.';

  @override
  String get convertPrivacy => 'La conversión se hace en el servidor de PDF NOVA después de que aceptes la subida. Todo lo demás de PDF NOVA se queda en tu teléfono.';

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
  String get settingsAiFeatures => 'Procesamiento e IA';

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
  String get settingsAiExplain => 'Resúmenes, respuestas y traducción';

  @override
  String get topUpgrade => 'MEJORAR';

  @override
  String get topUpgradeSemantics => 'Mejorar a PDF NOVA Premium';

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
  String get filterObject => 'Objeto';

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
  String get errCloudNotConfigured => 'Esto necesita IA en la nube, que aún no está configurada en esta versión de PDF NOVA.';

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
  String get aiTasksNone => 'No se encontraron tareas ni plazos explícitos.';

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
  String get aiSummaryLocalNote => 'Leído en tu dispositivo: datos y frases del documento, con sus páginas. Activa PDF NOVA AI para un resumen redactado.';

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
  String get convertCloudHigh => 'PDF NOVA Cloud · alta fidelidad';

  @override
  String get convertNeedsCloud => 'Esta conversión requiere PDF NOVA Cloud.';

  @override
  String get convertFidelityBasic => 'Convertido en tu teléfono: se conservan texto, títulos, listas, tablas e imágenes. Las fuentes y posiciones exactas pueden variar (diseño básico).';

  @override
  String get convertFidelityTables =>
      'Convertido en tu teléfono: las tablas de cada página se convierten en una hoja con celdas reales. Números, porcentajes y fechas inequívocas se guardan como valores; se conservan negrita, colores, rellenos, bordes y encabezados combinados. El texto fuera de las tablas va a una hoja «Texto». Imágenes y gráficos no se incluyen.';

  @override
  String get convertFidelityHigh => 'Alta fidelidad con PDF NOVA Cloud (Adobe PDF Services): el archivo se sube, se convierte y luego se elimina.';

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
  String get proTitle => 'PDF NOVA Pro';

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
  String get proGet => 'Obtener PDF NOVA Pro';

  @override
  String get proStoreSoon => 'Las compras se abrirán en cuanto PDF NOVA esté en Google Play. Todo lo demás funciona gratis.';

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
  String get proActive => 'Eres Pro';

  @override
  String get proManage => 'Gestionar suscripción';

  @override
  String get aiQuotaSeePro => 'Ver PDF NOVA Pro';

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
  String get toolTocSub => 'Edita marcadores y capítulos';

  @override
  String get toolLetterhead => 'Membrete / fondo';

  @override
  String get toolLetterheadSub => 'Añadir un membrete o un fondo a las páginas';

  @override
  String get toolPdfA => 'Archivo PDF/A';

  @override
  String get toolPdfASub => 'Guardar una copia PDF/A para archivar';

  @override
  String get toolFindReplace => 'Buscar y reemplazar';

  @override
  String get toolFindReplaceSub => 'Reemplaza palabras en todo el PDF';

  @override
  String get toolCreateForm => 'Crear formulario rellenable';

  @override
  String get toolCreateFormSub => 'Campos de texto, casillas y firmas';

  @override
  String get toolAddLinks => 'Añadir enlace';

  @override
  String get toolAddLinksSub => 'Enlaza texto o zonas a webs o páginas';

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
  String get resizeInfo => 'Cada página toma el nuevo tamaño y su contenido se mueve y escala. Comentarios, enlaces y campos de formulario conservan su posición original.';

  @override
  String get extractImagesAction => 'Extraer imágenes';

  @override
  String get extractImagesInfo =>
      'Solo se extraen las imágenes incrustadas en el PDF (fotos, logotipos, páginas escaneadas), con su calidad original; los duplicados se omiten. El texto y los dibujos vectoriales no son imágenes: para capturar páginas enteras tal como se ven, conviértelas a JPG o PNG.';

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
      'read_aloud': 'Lee el documento en voz alta con las voces del teléfono, resaltando cada frase, y puede guardar la lectura en MP3. Elige la voz, la velocidad y las páginas.',
      'reading_mode': 'Muestra las páginas a pantalla completa sin barras, con un modo nocturno más cómodo para la vista.',
      'scan': 'Captura documentos en papel con la cámara: PDF NOVA detecta los bordes, endereza la página, limpia el fondo y guarda un PDF.',
      'duplex_scan': 'Escanea todas las caras delanteras de una pila, dale la vuelta y escanea los reversos. PDF NOVA ordena cada página y puede omitir los reversos en blanco.',
      'high_speed_scan': 'Captura una página automáticamente cada vez que sostienes una nueva quieta bajo la cámara, sin tocar la pantalla.',
      'id_scan': 'Escanea el anverso y el reverso de un documento de identidad y los coloca a tamaño real en una página.',
      'receipt_scan': 'Escanea tickets largos y estrechos y lee la tienda, la fecha, el total y el impuesto para tus gastos.',
      'book_scan': 'Escanea libros abiertos, aplana las páginas curvadas y puede separar una doble página en dos.',
      'image_to_pdf': 'Convierte fotos e imágenes (JPG, PNG, WEBP) en un solo PDF con el orden, tamaño y márgenes que elijas.',
      'text_to_pdf': 'Crea un PDF limpio a partir de texto escrito o pegado.',
      'create_pdf': 'Rellena una plantilla lista (CV, factura, carta, planificador, informe y más) con tus datos y exporta un PDF listo para imprimir.',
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
      'repair': 'Repara un PDF que no se abre o se ve mal y reconstruye su estructura interna conservando todo el contenido posible.',
      'grayscale': 'Crea una copia del PDF en escala de grises o en blanco y negro puro, con el texto seleccionable.',
      'pdf_to_jpg': 'Guarda cada página como imagen JPG con la resolución que elijas.',
      'pdf_to_png': 'Guarda cada página como imagen PNG sin pérdida.',
      'pdf_to_text': 'Exporta todo el texto del PDF a un archivo TXT.',
      'extract_images': 'Guarda las imágenes incluidas en un PDF como archivos separados, sin duplicados.',
      'pdfa': 'Crea una copia PDF/A para archivo a largo plazo, con un aspecto que se mantendrá igual en el futuro.',
      'office_to_pdf': 'Convierte archivos de Word, Excel y PowerPoint (DOCX, XLSX, PPTX) a PDF en tu teléfono.',
      'excel_to_pdf': 'Convierte hojas de Excel (XLSX, XLS, ODS) a PDF en tu teléfono: celdas, columnas y hojas maquetadas en páginas.',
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
      'translate': 'Traduce el texto del documento a otro idioma, en este teléfono con modelos de idioma descargados o con la IA en la nube, y lo guarda como un PDF nuevo.',
      'study': 'Crea material de estudio a partir de un PDF: apuntes, tarjetas, cuestionarios, preguntas de práctica y de examen, glosarios, esquemas y más, cada uno enlazado a su página.',
      'multi_ai': 'Haz una pregunta sobre varios documentos a la vez y obtén una respuesta que indica el documento y la página de cada dato.',
      'cert_sign': 'Firma un PDF digitalmente con tu certificado (.p12 / .pfx). La firma demuestra quién firmó y si el archivo cambió después.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String toolUseCase(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'reader': 'Abrir un contrato recibido por correo y buscar «rescisión».',
      'read_aloud': 'Convertir un informe en MP3 para el trayecto.',
      'reading_mode': 'Leer un capítulo largo en la cama por la noche.',
      'scan': 'Escanear un contrato firmado y devolverlo en PDF.',
      'duplex_scan': 'Digitalizar de una vez un montón de cartas a doble cara.',
      'high_speed_scan': 'Escanear unos apuntes de 20 páginas en un minuto.',
      'id_scan': 'Enviar una copia de tu DNI a un casero.',
      'receipt_scan': 'Guardar los tickets de un viaje de trabajo para el reembolso.',
      'book_scan': 'Escanear un capítulo de un libro de la biblioteca.',
      'image_to_pdf': 'Unir las fotos de tus deberes en un solo PDF.',
      'text_to_pdf': 'Convertir una nota rápida en un PDF para compartir.',
      'create_pdf': 'Hacer una factura limpia para un cliente en dos minutos.',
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
      'excel_to_pdf': 'Enviar una lista de precios o un presupuesto en PDF que cualquiera puede abrir.',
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
      'cert_sign': 'Firmar una licitación con el certificado de tu empresa.',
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
    return 'PDF NOVA ya no puede escribir en $folder. Vuelve a elegir la carpeta en Ajustes.';
  }

  @override
  String get saveFolderAskTitle => '¿Dónde debe guardar PDF NOVA tus archivos?';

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
  String get settingsSaveLocationAppOnly => 'Solo dentro de PDF NOVA';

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
      'Convertido en tu teléfono en un documento Word editable: tamaño de página, texto con su fuente (Word sustituye una fuente no instalada), tamaño, grosor, cursiva, color, alineación, interlineado y posición; listas, columnas de texto, tablas (rellenos, bordes, encabezados combinados), áreas de color, líneas, imágenes (con transparencia) y encabezado/pie. El espaciado entre caracteres, los gráficos, las curvas y los logotipos dibujados no se reproducen.';

  @override
  String get convertFidelityLayoutPptx =>
      'Convertido en tu teléfono: una diapositiva por página, al tamaño de la página. Rectángulos, líneas e imágenes se convierten en formas editables sobre una imagen del resto de gráficos de la página (curvas, diagramas); todo el texto se convierte en cuadros de texto editables en su sitio, con fuentes, tamaños, grosor y colores. Las páginas escaneadas se leen con OCR si está activado.';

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
  String get accentIndigo => 'Índigo PDF NOVA';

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
  String get settingsAppLockCredential => 'Con el bloqueo de pantalla';

  @override
  String get settingsAppLockNotEnrolled => 'Configura antes un bloqueo';

  @override
  String get settingsAppLockUnavailable => 'No disponible en este dispositivo';

  @override
  String get appLockReason => 'Desbloquear PDF NOVA';

  @override
  String get appLockTitle => 'PDF NOVA está bloqueado';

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
  String get signImageBody => 'Elige una foto o imagen de tu firma. PDF NOVA recorta los márgenes vacíos.';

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
  String get adPanelNote => 'Los anuncios mantienen PDF NOVA gratis';

  @override
  String get settingsCloudStorage => 'Nube y almacenamiento';

  @override
  String get settingsVaultSync => 'PDF NOVA Vault Sync';

  @override
  String get settingsVaultSyncSub => 'Sincronización cifrada de extremo a extremo';

  @override
  String get settingsStorageCleaner => 'Limpiador de almacenamiento';

  @override
  String get settingsStorageCleanerSub => 'Caché y archivos temporales';

  @override
  String settingsCleanSize(String size) {
    return 'Limpiar $size';
  }

  @override
  String get settingsNothingToClean => 'Nada que limpiar';

  @override
  String get settingsSecurityBiometrics => 'Seguridad de documentos y biometría';

  @override
  String get settingsCryptoSignatures => 'Firmas criptográficas';

  @override
  String get settingsScanner => 'Escáner';

  @override
  String get settingsAutoRectify => 'Enderezado y perspectiva automáticos';

  @override
  String get settingsAutoRectifySub => 'Bordes, perspectiva y recorte';

  @override
  String get settingsScanQualitySub => 'Más nitidez, más memoria';

  @override
  String get scanQualityFast => 'Rápida (120 DPI)';

  @override
  String get settingsOfflineMode => 'Modo sin conexión';

  @override
  String get settingsOfflineModeSub => 'Todo se procesa en este dispositivo';

  @override
  String get offlineModeBlocked =>
      'El modo sin conexión está activado. Esta herramienta necesita un servicio en la nube, así que no puede funcionar mientras el procesamiento se queda en este dispositivo.';

  @override
  String get offlineModeOpenSettings => 'Ajustes del modo sin conexión';

  @override
  String get settingsVersionBuild => 'Versión y compilación';

  @override
  String settingsVersionValue(String version, String build) {
    return 'PDF NOVA v$version • Compilación $build';
  }

  @override
  String get settingsVersionUpdates => 'Las actualizaciones llegan a través de Google Play.';

  @override
  String get protectLocalTitle => 'Cifrado en este dispositivo';

  @override
  String get protectProtectedTag => 'Protegido con contraseña';

  @override
  String get protectUnprotectedTag => 'Sin proteger';

  @override
  String get protectEncryption => 'Estándar de cifrado';

  @override
  String get protectRecommended => 'Recomendado';

  @override
  String get protectAes256Sub => 'La protección más fuerte, compatible con los lectores de PDF actuales.';

  @override
  String get protectAes128Sub => 'Para lectores de PDF antiguos (Acrobat 7 y anteriores).';

  @override
  String get protectOpenPassword => 'Contraseña de apertura';

  @override
  String get protectOpenPasswordSub => 'Se pide cada vez que se abre el documento.';

  @override
  String protectStrengthDetail(int count, int bits) {
    return '$count caracteres • unos $bits bits';
  }

  @override
  String get protectRestrict => 'Restringir edición y copia';

  @override
  String get protectRestrictSub => 'Elige qué pueden hacer quienes abran el archivo.';

  @override
  String get protectPrintSub => 'Resolución de impresión permitida';

  @override
  String get protectPrintHigh => 'Alta resolución';

  @override
  String get protectPrintLow => 'Baja resolución';

  @override
  String get protectCopy => 'Copia y extracción de contenido';

  @override
  String get protectCopySub => 'Copiar texto e imágenes a otras apps. Los lectores de pantalla siempre mantienen el acceso.';

  @override
  String get protectAnnotations => 'Anotaciones y relleno de formularios';

  @override
  String get protectAnnotationsSub => 'Comentarios, marcas y relleno de campos';

  @override
  String get protectAssembly => 'Reordenar y ensamblar páginas';

  @override
  String get protectAssemblySub => 'Insertar, girar, eliminar o extraer páginas';

  @override
  String get protectOwnerPassword => 'Contraseña de permisos (opcional)';

  @override
  String get protectOwnerPasswordHelp => 'Necesaria para cambiar los permisos más tarde. Sin ella, cualquiera que conozca la contraseña de apertura puede quitar las restricciones.';

  @override
  String get protectOwnerSame => 'Usa una contraseña distinta de la de apertura; si no, cualquiera que abra el archivo puede quitar las restricciones.';

  @override
  String get redactTabAreas => 'Texto / área';

  @override
  String get redactTabFind => 'Buscar';

  @override
  String get redactTabSanitize => 'Limpiar';

  @override
  String redactOnPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count elementos marcados en esta página', one: '1 elemento marcado en esta página', zero: 'Nada marcado en esta página');
    return '$_temp0';
  }

  @override
  String get redactWholePage => 'Censurar página entera';

  @override
  String get redactPiiTitle => 'Detección de datos personales';

  @override
  String get redactPiiSub => 'Encuentra correos, números de tarjeta, IBAN, SSN de EE. UU. y teléfonos por patrón, en este dispositivo. Las páginas escaneadas necesitan OCR primero.';

  @override
  String get redactPiiScan => 'Analizar documento';

  @override
  String get redactPiiNone => 'No se encontraron datos personales en el texto de este documento.';

  @override
  String redactPiiMark(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Marcar $count elementos', one: 'Marcar 1 elemento', zero: 'Elige qué censurar');
    return '$_temp0';
  }

  @override
  String redactPiiMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count áreas marcadas. Revísalas en las páginas antes de aplicar.',
      one: '1 área marcada. Revísala en la página antes de aplicar.',
    );
    return '$_temp0';
  }

  @override
  String get redactPiiEmail => 'Correos electrónicos';

  @override
  String get redactPiiCard => 'Números de tarjeta';

  @override
  String get redactPiiIban => 'IBAN';

  @override
  String get redactPiiSsn => 'SSN de EE. UU.';

  @override
  String get redactPiiPhone => 'Números de teléfono';

  @override
  String get redactSanitizeSub => 'Siempre se hace al aplicar la censura:';

  @override
  String get redactSanitizeMeta => 'Metadatos eliminados';

  @override
  String get redactSanitizeMetaSub => 'El título, el autor, la app de creación y las fechas no se copian al archivo censurado.';

  @override
  String get redactSanitizeOutline => 'Marcadores y adjuntos eliminados';

  @override
  String get redactSanitizeOutlineSub => 'El índice, los marcadores y los archivos incrustados no se copian.';

  @override
  String get redactSanitizePages => 'Contenido oculto bajo las marcas eliminado';

  @override
  String get redactSanitizePagesSub =>
      'Las páginas marcadas se reconstruyen como imágenes: su texto, contenido vectorial, anotaciones y campos de formulario desaparecen. Las demás páginas se copian sin cambios.';

  @override
  String get redactSanitizeVerify => 'Resultado verificado';

  @override
  String get redactSanitizeVerifySub =>
      'El archivo nuevo se vuelve a abrir y se comprueba: las páginas censuradas no tienen texto y los términos buscados desaparecen. No se guarda nada si falla una comprobación.';

  @override
  String organizeApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Aplicar cambios y exportar ($count páginas)', one: 'Aplicar cambios y exportar (1 página)');
    return '$_temp0';
  }

  @override
  String get organizeAddFiles => 'Añadir archivos / combinar';

  @override
  String get organizeInsertBlank => 'Insertar página en blanco';

  @override
  String get organizeRotateAll => 'Girar todo';

  @override
  String organizeSelectedOf(int count, int total) {
    return '$count de $total seleccionadas';
  }

  @override
  String get organizeBlankPage => 'Página en blanco';

  @override
  String get organizeExtractShort => 'Extraer';

  @override
  String get tocOutline => 'Índice del documento';

  @override
  String get tocPageBookmarks => 'Marcadores de página';

  @override
  String get tocOpenPage => 'Abrir esta página';

  @override
  String get tocExpandAll => 'Expandir todo';

  @override
  String get tocCollapseAll => 'Contraer todo';

  @override
  String get tocNoMatch => 'Ninguna entrada coincide con tu búsqueda.';

  @override
  String tocPageChip(int page) {
    return 'P. $page';
  }

  @override
  String get tocBookmarkPage => 'Marcar esta página en PDF NOVA';

  @override
  String get tocNoBookmarks =>
      'Aún no hay marcadores de página. Añádelos mientras lees o con la estrella junto a una entrada del índice. Los marcadores se quedan en PDF NOVA; el índice se guarda en el PDF.';

  @override
  String get tocAddToOutline => 'Añadir al índice';

  @override
  String tocEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count entradas', one: '1 entrada', zero: 'Sin entradas');
    return '$_temp0';
  }

  @override
  String get tocAddShort => 'Entrada';

  @override
  String get tocSearchHint => 'Buscar títulos o marcadores…';

  @override
  String get extractImagesEmbeddedTitle => 'Imágenes incrustadas, no páginas enteras';

  @override
  String get extractImagesWholePages => 'Convertir páginas enteras en imágenes';

  @override
  String get extractImagesZoom => 'Ampliar';

  @override
  String extractImagesPage(int page) {
    return 'Página $page';
  }

  @override
  String extractImagesExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Exportar $count imágenes', one: 'Exportar 1 imagen', zero: 'Selecciona imágenes para exportar');
    return '$_temp0';
  }

  @override
  String extractImagesSelected(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count imágenes seleccionadas • $size', one: '1 imagen seleccionada • $size');
    return '$_temp0';
  }

  @override
  String get extractImagesScanning => 'Buscando imágenes…';

  @override
  String extractImagesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count imágenes encontradas', one: '1 imagen encontrada', zero: 'Sin imágenes');
    return '$_temp0';
  }

  @override
  String get extractImagesNoneBody => 'Sus páginas solo tienen texto y dibujos vectoriales. Para obtener imágenes de las páginas, conviértelas a JPG o PNG.';

  @override
  String extractImagesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count imágenes', one: '1 imagen');
    return '$_temp0';
  }

  @override
  String get extractImagesSettings => 'Ajustes de exportación';

  @override
  String get extractImagesFormat => 'Formato';

  @override
  String get extractImagesOriginal => 'Original';

  @override
  String get extractImagesSkipSmall => 'Omitir imágenes diminutas';

  @override
  String get extractImagesSkipSmallSub => 'Separadores, viñetas e iconos de menos de 100 px';

  @override
  String extractImagesHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ocultas', one: '1 oculta');
    return '$_temp0';
  }

  @override
  String get designScope => 'Aplicar a';

  @override
  String get designSkipFirst => 'Todas menos la portada';

  @override
  String get designFirstOnly => 'Solo la primera página';

  @override
  String get designCustomRange => 'Rango personalizado';

  @override
  String get designType => 'Tipo';

  @override
  String get designTypeText => 'Texto';

  @override
  String get designTypeLogo => 'Logotipo';

  @override
  String get designPickLogo => 'Elegir una imagen de logotipo';

  @override
  String get designPickLogoSub => 'Un PNG con transparencia da el mejor resultado';

  @override
  String get designStampPresets => 'Sellos';

  @override
  String get designNewStamp => 'Texto del nuevo sello';

  @override
  String get designLayout => 'Disposición';

  @override
  String get designSingle => 'Único';

  @override
  String get designTiled => 'En mosaico';

  @override
  String get designOrientation => 'Orientación';

  @override
  String get designDiagonal => 'Diagonal';

  @override
  String get designHorizontal => 'Horizontal';

  @override
  String get designTilt => 'Inclinación';

  @override
  String get letterheadSource => 'Membrete o fondo';

  @override
  String get letterheadPdfSub => 'Primera página de un PDF, detrás de cada página';

  @override
  String get letterheadImageSub => 'Una imagen (PNG o JPEG), detrás de cada página';

  @override
  String get compareActive => 'Comparación activa';

  @override
  String get compareSwap => 'Intercambiar';

  @override
  String get compareExport => 'Exportar informe (PDF / resumen)';

  @override
  String comparePageCounts(int a, int b) {
    return 'Distinto número de páginas: $a frente a $b';
  }

  @override
  String get compareListView => 'Lista';

  @override
  String get comparePageMap => 'Mapa de páginas';

  @override
  String get compareFilterAll => 'Todos';

  @override
  String get compareFilterAdded => 'Añadidos';

  @override
  String get compareFilterRemoved => 'Eliminados';

  @override
  String get compareBoth => 'Ambos';

  @override
  String get compareOnePdfOnly => 'Solo en un PDF';

  @override
  String get compareUnchanged => 'sin cambios';

  @override
  String comparePagesAnalyzed(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count páginas analizadas', one: '1 página analizada');
    return '$_temp0';
  }

  @override
  String get compareScopeTitle => 'Qué se compara';

  @override
  String get compareScopeBody =>
      'El texto de cada página palabra por palabra, las páginas que solo existen en un archivo, los tamaños de página y las propiedades del documento. Con «Ignorar espacios y formato», las palabras cortadas entre líneas y las comillas o guiones tipográficos no cuentan como cambios. No se comparan imágenes ni colores.';

  @override
  String get extractTabReceipts => 'Recibos y facturas';

  @override
  String get extractTabTables => 'Tablas de datos';

  @override
  String get tablesEditCell => 'Editar celda';

  @override
  String get tablesHintEdit => 'Las tablas se detectan por la alineación del texto: revísalas. Toca el título de una tabla para incluirla u omitirla y toca cualquier celda para corregirla.';

  @override
  String get tablesAddRow => 'Añadir fila';

  @override
  String get tablesOutput => 'Formato de salida';

  @override
  String get tablesCsv => 'Valores separados por comas (.csv)';

  @override
  String get tablesCsvSub => 'Un archivo por tabla, se abre en cualquier sitio';

  @override
  String get tablesXlsx => 'Microsoft Excel (.xlsx)';

  @override
  String get tablesXlsxSub => 'Un libro con una hoja por tabla; los importes se guardan como números';

  @override
  String tablesExportXlsx(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Exportar $count tablas a Excel', one: 'Exportar 1 tabla a Excel', zero: 'Selecciona tablas para exportar');
    return '$_temp0';
  }

  @override
  String get receiptExportXlsx => 'Exportar a Excel (.xlsx)';

  @override
  String get receiptExtracted => 'Campos extraídos';

  @override
  String receiptFieldsFound(int count, int total) {
    return '$count de $total campos encontrados';
  }

  @override
  String get repairChecking => 'Comprobando…';

  @override
  String get repairUnreadable => 'Ilegible';

  @override
  String get repairHealthy => 'Sin daños';

  @override
  String get repairIssues => 'Problemas detectados';

  @override
  String get repairDiagnostics => 'Comprobación de estructura';

  @override
  String get repairDiagnosticsSub => 'Lo que PDF NOVA puede leer en este archivo, comprobado en este dispositivo';

  @override
  String get repairHeader => 'Encabezado PDF';

  @override
  String get repairEof => 'Marca de fin de archivo';

  @override
  String get repairEngine => 'Se abre en el motor de reparación';

  @override
  String get repairStrict => 'Analizador estricto';

  @override
  String get repairMissing => 'Falta';

  @override
  String get repairFound => 'Presente';

  @override
  String get repairFailed => 'Error';

  @override
  String get repairOk => 'Legible';

  @override
  String get repairCantTitle => 'Este archivo no se puede reparar aquí';

  @override
  String get repairCantBody =>
      'El motor de PDF NOVA no puede abrirlo en absoluto, así que no hay nada que reconstruir. Puede que el archivo esté truncado, no sea un PDF o esté demasiado dañado para repararlo en el dispositivo. Intenta conseguir una copia nueva.';

  @override
  String get repairHealthyTitle => 'Este PDF parece sano';

  @override
  String get repairHealthyBody => 'No se encontraron daños estructurales. Reconstruirlo de todos modos reescribe su estructura, lo que puede ayudar a apps que aún se niegan a abrirlo.';

  @override
  String get repairMode => 'Modo de reconstrucción';

  @override
  String get repairRebuild => 'Reconstruir estructura';

  @override
  String get repairRebuildSub => 'Reescribe la tabla de referencias y el árbol de páginas en un archivo nuevo. Conserva texto, imágenes y calidad vectorial.';

  @override
  String get repairRaster => 'Reconstruir páginas como imágenes';

  @override
  String get repairRasterSub =>
      'Vuelve a dibujar como imagen cada página que aún se muestra. Para contenido gráfico muy dañado; el texto deja de ser seleccionable y las páginas que fallan se omiten.';

  @override
  String get repairText => 'Recuperar solo el texto';

  @override
  String get repairTextSub => 'Recupera el texto legible en un PDF simple nuevo. Se pierden el diseño y las imágenes.';

  @override
  String get repairVerifying => 'Comprobando el archivo reparado…';

  @override
  String get repairLocal => 'Reparado en este dispositivo; el archivo nunca se sube. El original no se modifica.';

  @override
  String get webAddress => 'Dirección web';

  @override
  String get webLayout => 'Diseño de página';

  @override
  String get webOrientation => 'Orientación';

  @override
  String get webPortrait => 'Vertical';

  @override
  String get webLandscape => 'Horizontal';

  @override
  String get webMargins => 'Márgenes';

  @override
  String get webMarginsSub => 'Unos 1,3 cm alrededor de la página; desactívalo para llegar a los bordes';

  @override
  String get webStampSource => 'Añadir dirección de origen y fecha';

  @override
  String get webStampSourceSub => 'Una línea pequeña al pie de cada página';

  @override
  String get webPrivacyTitle => 'La carga tu teléfono';

  @override
  String get webLimitsTitle => 'Qué se captura';

  @override
  String get convertTabFromPdf => 'PDF a otros formatos';

  @override
  String get convertTabToPdf => 'Documentos a PDF';

  @override
  String convertAccepted(String formats) {
    return 'Admitidos: $formats';
  }

  @override
  String get convertOfficeFormats => 'Formatos de Office';

  @override
  String get convertWord => 'Word (.docx)';

  @override
  String get convertWordSub => 'Texto y diseño, editables en Word';

  @override
  String get convertExcel => 'Excel (.xlsx)';

  @override
  String get convertExcelSub => 'Tablas y texto como celdas de hoja de cálculo';

  @override
  String get convertPowerPoint => 'PowerPoint (.pptx)';

  @override
  String get convertPowerPointSub => 'Cada página como una diapositiva';

  @override
  String get convertOtherTools => 'Más conversiones';

  @override
  String get convertImages => 'Imágenes (JPG / PNG)';

  @override
  String get convertImagesSub => 'Cada página como imagen';

  @override
  String get convertCsv => 'Tablas a CSV / Excel';

  @override
  String get convertCsvSub => 'Tablas detectadas, editables antes de exportar';

  @override
  String get convertPickFirst => 'Elige primero un PDF';

  @override
  String get readPlaying => 'Reproduciendo';

  @override
  String get readPaused => 'En pausa';

  @override
  String readMinutesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aprox. $count min restantes en esta página',
      one: 'Aprox. 1 min restante en esta página',
      zero: 'Menos de un minuto restante en esta página',
    );
    return '$_temp0';
  }

  @override
  String readSleepAt(String time) {
    return 'Se detiene a las $time';
  }

  @override
  String get readTapHint => 'Toca una frase de la página para leer desde ahí';

  @override
  String get readVoice => 'Voz';

  @override
  String get readNoVoices => 'No se encontraron voces para este idioma. Instala una en Ajustes de Android → Texto a voz.';

  @override
  String get readVoiceSpeed => 'Voz y velocidad';

  @override
  String get readPitch => 'Tono';

  @override
  String get readVoiceDefault => 'Voz predeterminada';

  @override
  String get readSleepOff => 'Sin temporizador';

  @override
  String readSleepMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get formsTabFill => 'Rellenar';

  @override
  String get formsTabBuild => 'Creador de formularios';

  @override
  String formsCompleted(int done, int total) {
    return '$done de $total campos completados';
  }

  @override
  String get formsJumpEmpty => 'Siguiente vacío';

  @override
  String get formsSignTitle => 'Firmar este documento';

  @override
  String get formsSignSub => 'Los campos de firma se firman en Firmar PDF (firma dibujada, escrita o en imagen)';

  @override
  String get formFieldDropdown => 'Desplegable';

  @override
  String get formDropdownOptions => 'Opciones del desplegable';

  @override
  String get formDropdownOptionsHint => 'Sí, No, Quizás';

  @override
  String get formRename => 'Renombrar';

  @override
  String get studyReading => 'Leyendo…';

  @override
  String get studyTextReady => 'Texto listo';

  @override
  String get studyHowMany => 'Cuántas';

  @override
  String get studyShuffle => 'Mezclar';

  @override
  String get studyExportAnki => 'Mazo de Anki (CSV)';

  @override
  String get studyExportPdf => 'Exportar PDF';

  @override
  String studyCardsRated(int done, int total) {
    return '$done de $total tarjetas valoradas';
  }

  @override
  String studyMastery(int percent) {
    return 'Dominio $percent %';
  }

  @override
  String get studyHard => 'Difícil';

  @override
  String get studyGood => 'Bien';

  @override
  String get studyMastered => 'Dominada';

  @override
  String get translateSingle => 'Un documento';

  @override
  String get translateAcross => 'Varios documentos';

  @override
  String get translateWhat => 'Qué traducir';

  @override
  String get translateFromAuto => 'Origen: detectado';

  @override
  String get translateOnly => 'Traducción';

  @override
  String get translateSideBySide => 'En paralelo';

  @override
  String get translateOriginal => 'Original';

  @override
  String get translateSaveBilingual => 'Guardar PDF bilingüe';

  @override
  String get translateLayoutNote => 'Los PDF guardados solo contienen el texto; no se conserva el diseño original.';

  @override
  String get findWholeWord => 'Palabra completa';

  @override
  String get replaceCaseAsTyped => 'Como se escribió';

  @override
  String get replaceCaseMatch => 'Mantener mayúsculas';

  @override
  String get replaceCaseUpper => 'MAYÚSCULAS';

  @override
  String get replaceCaseTitle => 'Tipo Título';

  @override
  String get findOptions => 'Parámetros de búsqueda';

  @override
  String get findPagePreview => 'Vista previa de la página';

  @override
  String get findPrev => 'Coincidencia anterior';

  @override
  String get findNext => 'Coincidencia siguiente';

  @override
  String findMatchOf(int n, int total) {
    return 'Coincidencia $n de $total';
  }

  @override
  String get findShowOriginal => 'Original resaltado';

  @override
  String get findShowReplaced => 'Vista reemplazada';

  @override
  String get replaceScope => 'Alcance del reemplazo';

  @override
  String get replaceScopeAll => 'Reemplazar todas las coincidencias';

  @override
  String get replaceScopeCurrent => 'Reemplazar solo la actual';

  @override
  String get replaceScopePages => 'Solo páginas elegidas';

  @override
  String get replaceScopePagesSub => 'Rango personalizado, p. ej. 1-5, 12';

  @override
  String get findByPage => 'Coincidencias por página';

  @override
  String findPageMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count coincidencias', one: '1 coincidencia');
    return '$_temp0';
  }

  @override
  String replaceConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '¿Reemplazar $count coincidencias?', one: '¿Reemplazar 1 coincidencia?');
    return '$_temp0';
  }

  @override
  String replaceConfirmBody(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'En $pages páginas de una copia nueva. El original no cambia.',
      one: 'En 1 página de una copia nueva. El original no cambia.',
    );
    return '$_temp0';
  }

  @override
  String get replaceConfirmAction => 'Reemplazar';

  @override
  String replaceActionAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Reemplazar todo ($count coincidencias)', one: 'Reemplazar 1 coincidencia', zero: 'Nada que reemplazar');
    return '$_temp0';
  }

  @override
  String get replaceActionCurrent => 'Reemplazar esta coincidencia';

  @override
  String replaceActionPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Reemplazar $count coincidencias', one: 'Reemplazar 1 coincidencia', zero: 'Sin coincidencias en estas páginas');
    return '$_temp0';
  }

  @override
  String get insertNew => 'Nuevo';

  @override
  String insertResult(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count páginas insertadas • $total páginas en total', one: '1 página insertada • $total páginas en total');
    return '$_temp0';
  }

  @override
  String get insertResultScan => 'Las páginas que escanees se insertan aquí.';

  @override
  String insertActionN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Insertar $count páginas', one: 'Insertar 1 página', zero: 'Insertar páginas');
    return '$_temp0';
  }

  @override
  String get insertImages => 'Fotos';

  @override
  String get insertChooseImages => 'Elegir fotos';

  @override
  String insertImagesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fotos seleccionadas', one: '1 foto seleccionada');
    return '$_temp0';
  }

  @override
  String get insertImagesSub => 'Cada foto se convierte en una página A4 (JPG, PNG, WEBP; la transparencia queda sobre blanco).';

  @override
  String get insertPlain => 'Lisa';

  @override
  String get insertLined => 'Rayada';

  @override
  String get insertGrid => 'Cuadrícula';

  @override
  String get insertBefore => 'Antes de la página…';

  @override
  String get insertAfter => 'Después de la página…';

  @override
  String get insertAtEnd => 'Al final';

  @override
  String get insertOrder => 'Orden resultante';

  @override
  String blankFoundShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count posibles páginas en blanco', one: '1 posible página en blanco', zero: 'Sin páginas en blanco');
    return '$_temp0';
  }

  @override
  String get blankMarkedRemove => 'Eliminar';

  @override
  String get blankKeep => 'Conservar';

  @override
  String blankInk(String percent) {
    return 'Tinta $percent %';
  }

  @override
  String get blankSensitivity => 'Sensibilidad de detección';

  @override
  String get blankStrict => 'Estricta';

  @override
  String get blankStrictSub => 'Solo páginas sin tinta ni texto.';

  @override
  String get blankSmart => 'Inteligente';

  @override
  String get blankSmartSub => 'Ignora polvo del escáner, agujeros de grapa y transparencias leves del reverso.';

  @override
  String get blankAggressive => 'Agresiva';

  @override
  String get blankAggressiveSub => 'También marca páginas con solo un encabezado, una línea de pie o un número de página.';

  @override
  String get blankCandidates => 'Páginas detectadas';

  @override
  String get blankKeepAll => 'Conservar todas';

  @override
  String get blankRemoveAll => 'Eliminar todas';

  @override
  String get blankReviewHint => 'No se elimina nada hasta aplicar. Toca una página para conservarla o eliminarla.';

  @override
  String get blankImpact => 'Resultado';

  @override
  String blankImpactBody(int removed, int total, int left) {
    return '$removed de $total páginas eliminadas • quedan $left';
  }

  @override
  String get blankSaveRemoved => 'Guardar también las páginas eliminadas';

  @override
  String get blankSaveRemovedSub => 'En un PDF aparte, para tu archivo.';

  @override
  String get recolorPreview => 'Vista previa';

  @override
  String get recolorCompare => 'Comparar con el original';

  @override
  String get recolorMode => 'Modo de conversión';

  @override
  String get recolorGraySub => 'Grises suaves para fotos, gráficos e ilustraciones.';

  @override
  String get recolorBwSub => 'Tinta negra nítida sobre papel blanco. Adaptativo: se conservan textos tenues y firmas.';

  @override
  String get recolorAuto => 'Documento automático';

  @override
  String get recolorAutoSub => 'Blanquea el papel y oscurece la tinta manteniendo los grises. Ideal para escaneos y fotos de páginas.';

  @override
  String get recolorFineTune => 'Ajuste fino';

  @override
  String get recolorReset => 'Restablecer';

  @override
  String get recolorContrast => 'Contraste';

  @override
  String get recolorBrightness => 'Brillo';

  @override
  String get recolorThreshold => 'Umbral blanco y negro';

  @override
  String get recolorLighter => 'Más claro';

  @override
  String get recolorDarker => 'Más oscuro (conserva marcas tenues)';

  @override
  String get recolorBalanced => 'Equilibrado';

  @override
  String get recolorNoteTitle => 'Buscable y listo para imprimir';

  @override
  String get resizeOriginal => 'Tamaño original';

  @override
  String get resizeFrom => 'De';

  @override
  String get resizeTo => 'A';

  @override
  String get resizeCustom => 'Personalizado';

  @override
  String get resizeWidth => 'Ancho';

  @override
  String get resizeHeight => 'Alto';

  @override
  String get resizeCustomRange => 'Entre 20 y 2000 mm';

  @override
  String get resizeAsPage => 'Como cada página';

  @override
  String get resizeScaling => 'Escalado del contenido';

  @override
  String get resizeFit => 'Ajustar';

  @override
  String get resizeFitSub => 'Mantiene las proporciones; márgenes blancos equilibran el resto.';

  @override
  String get resizeFill => 'Estirar para llenar';

  @override
  String get resizeFillSub => 'Llena la hoja de borde a borde; el contenido puede verse estirado.';

  @override
  String get resizeCenter => 'Mantener 100 % y centrar';

  @override
  String get resizeCenterSub => 'Sin escalar: se añade espacio o se recortan los bordes.';

  @override
  String get splitMethod => 'Método de división';

  @override
  String get splitBookmarks => 'En los marcadores de capítulo';

  @override
  String get splitNoChapters => 'No hay capítulos donde dividir';

  @override
  String get splitNoChaptersBody => 'Este PDF tiene menos de dos marcadores de primer nivel. Añádelos en Índice, o divide por rangos de páginas.';

  @override
  String get splitNamePrefix => 'Nombre de los archivos';

  @override
  String get splitPageMap => 'Mapa de páginas';

  @override
  String splitPartShort(int n) {
    return 'Parte $n';
  }

  @override
  String cropApplyN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Recortar $count páginas', one: 'Recortar 1 página', zero: 'Elige páginas para recortar');
    return '$_temp0';
  }

  @override
  String cropConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '¿Recortar $count páginas?', one: '¿Recortar 1 página?');
    return '$_temp0';
  }

  @override
  String get cropNoContent => 'No se encontró contenido en esta página.';

  @override
  String get cropAspect => 'Proporción';

  @override
  String get cropFreeform => 'Libre';

  @override
  String get cropSquare => 'Cuadrado 1:1';

  @override
  String get cropSnap => 'Ajustar al contenido';

  @override
  String get cropMargins => 'Márgenes';

  @override
  String get cropLinked => 'Vinculados';

  @override
  String get cropUnlinked => 'Por lado';

  @override
  String get cropTop => 'Arriba';

  @override
  String get cropBottom => 'Abajo';

  @override
  String get cropLeft => 'Izquierda';

  @override
  String get cropRight => 'Derecha';

  @override
  String get cropScope => 'Aplicar a';

  @override
  String get cropOdd => 'Páginas impares';

  @override
  String get cropEven => 'Páginas pares';

  @override
  String metaExifCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fotos aún tienen datos EXIF', one: '1 foto aún tiene datos EXIF', zero: 'Ninguna foto tiene datos EXIF');
    return '$_temp0';
  }

  @override
  String metaActionN(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Eliminar $count elementos', one: 'Eliminar 1 elemento', zero: 'Nada seleccionado');
    return '$_temp0';
  }

  @override
  String metaFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count elementos encontrados', one: '1 elemento encontrado', zero: 'Nada encontrado');
    return '$_temp0';
  }

  @override
  String get metaPresets => 'Ajustes rápidos';

  @override
  String get metaPresetAll => 'Eliminar todo';

  @override
  String get metaPresetKeepTitle => 'Mantener título y autor';

  @override
  String get metaCreatedNote => 'La fecha de creación de un PDF no se puede borrar; si se marca, se restablece al 1 de enero de 1970.';

  @override
  String get metaExif => 'Datos EXIF de fotos';

  @override
  String get metaExifNone => 'Ninguna foto incrustada tiene datos EXIF.';

  @override
  String metaExifStrip(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Quitar EXIF de $count fotos', one: 'Quitar EXIF de 1 foto');
    return '$_temp0';
  }

  @override
  String get metaExifStripSub => 'Modelo de cámara, posición GPS y hora de captura. Las fotos se vuelven a incrustar sin ellos; el archivo puede crecer.';

  @override
  String get metaVerifyTitle => 'Comprobado tras limpiar';

  @override
  String editPageItems(int count) {
    return 'En esta página ($count)';
  }

  @override
  String get editPageItemsNone => 'Aún no se añadió nada en esta página.';

  @override
  String get editPageItemsTip => 'Elementos de la página';

  @override
  String get annFlattenOnSave => 'Acoplar anotaciones al guardar';

  @override
  String get annFlattenOnSaveSub => 'Se funden con la página: después no se pueden editar ni quitar.';

  @override
  String get editUseRedact => 'Usar Censurar';

  @override
  String get editCoverColor => 'Color de la tapa';

  @override
  String get editSwapImage => 'Reemplazar imagen';

  @override
  String get editImageAspectHint => 'Las esquinas mantienen las proporciones.';

  @override
  String get coverWhite => 'Blanco';

  @override
  String get coverPaper => 'Papel';

  @override
  String get coverGray => 'Gris claro';

  @override
  String get coverBlack => 'Negro';

  @override
  String get linkCantOpen => 'Este enlace no se puede abrir en este teléfono.';

  @override
  String linkPageLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count enlaces en esta página', one: '1 enlace en esta página', zero: 'Sin enlaces en esta página');
    return '$_temp0';
  }

  @override
  String get linkVisibleFrame => 'Marco visible';

  @override
  String get linkNew => 'Nuevo';

  @override
  String get linkEdited => 'Editado';

  @override
  String get linkExisting => 'Ya en el PDF';

  @override
  String get linkTest => 'Probar enlace';

  @override
  String get duplexOrderTitle => '¿Cómo diste la vuelta al montón?';

  @override
  String get duplexOrderBody => 'Los reversos se colocan tras sus anversos automáticamente. Indica cómo giraste el montón para que caigan en las hojas correctas.';

  @override
  String get duplexSameOrder => 'Mismo orden';

  @override
  String get duplexSameOrderSub => 'Girado como una página de libro: la hoja 1 queda arriba, reversos 2, 4, 6…';

  @override
  String get duplexReverseOrder => 'Orden inverso';

  @override
  String get duplexReverseOrderSub => 'Girado de punta a punta: la última hoja queda arriba, reversos …6, 4, 2.';

  @override
  String get duplexReviewHint => 'Anversos y reversos están intercalados. ¿Páginas desordenadas?';

  @override
  String get duplexFixOrder => 'Invertir reversos';

  @override
  String get duplexFixed => 'Los reversos se pusieron en el otro orden.';

  @override
  String get scanSpeedCareful => 'Cuidadoso';

  @override
  String get scanSpeedBalanced => 'Equilibrado';

  @override
  String get scanSpeedFast => 'Rápido';

  @override
  String get scanIdCard => 'Documento de identidad • 2 caras';

  @override
  String get scanIdPassport => 'Página del pasaporte';

  @override
  String get aiSearchAll => 'Buscar en todos los PDF';

  @override
  String get aiSearchAllHint => 'Palabra o frase';

  @override
  String get aiSearchAllAction => 'Buscar';

  @override
  String get aiCompareDocs => 'Comparar documentos';

  @override
  String get aiConflicts => 'Buscar contradicciones';

  @override
  String get aiCommonPoints => 'Puntos en común';

  @override
  String get aiPromptCompare => 'Compara estos documentos: enumera sus principales similitudes y diferencias, citando el documento y la página de cada punto.';

  @override
  String get aiPromptConflicts => '¿En qué se contradicen o difieren estos documentos? Compara obligaciones, límites de responsabilidad, importes, fechas y plazos, e indica qué dice cada documento.';

  @override
  String get aiPromptCommon => '¿Qué tienen en común estos documentos? Enumera los puntos compartidos con referencias de documento y página.';

  @override
  String get aiCorpusTitle => 'Documentos de este chat';

  @override
  String aiCorpusMeta(int docs, int pages) {
    String _temp0 = intl.Intl.pluralLogic(docs, locale: localeName, other: '$docs PDF • $pages páginas', one: '1 PDF • $pages páginas');
    return '$_temp0';
  }

  @override
  String get aiAddPdf => 'Añadir un PDF';

  @override
  String get hfMarginTight => 'Estrecho';

  @override
  String get hfMarginStandard => 'Estándar';

  @override
  String get hfMarginSpacious => 'Amplio';

  @override
  String get hfDividerHeader => 'Línea bajo el encabezado';

  @override
  String get hfDividerFooter => 'Línea sobre el pie de página';

  @override
  String get hfDividerSub => 'Una línea fina del color del texto en cada página con encabezado o pie';

  @override
  String get hfDateFormat => 'Formato de fecha';

  @override
  String get pnTypeface => 'Tipografía';

  @override
  String get pnMargin => 'Distancia al borde';

  @override
  String get p2iJpgSub => 'Archivos más ligeros, ideal para fotos y compartir';

  @override
  String get p2iPngSub => 'Sin pérdida, texto y trazos nítidos';

  @override
  String get p2iScreenSub => 'Móviles y pantallas, archivos más ligeros';

  @override
  String get p2iStandardSub => 'Nítido en cualquier pantalla, tamaño equilibrado';

  @override
  String get p2iPrintSub => 'Calidad de impresión, archivos grandes';

  @override
  String get p2iGray => 'Escala de grises';

  @override
  String get p2iGraySub => 'Imágenes en blanco y negro, archivos más ligeros';

  @override
  String get p2iTapHint => 'O toca las páginas de abajo';

  @override
  String get p2iDestination => 'Destino';

  @override
  String get p2iDestinationSub => 'También en la biblioteca de PDF NOVA. Toca para cambiar la carpeta';

  @override
  String get convertPageScope => 'Páginas a convertir';

  @override
  String get convertEngine => 'Motor de conversión';

  @override
  String get convertEngineLocalSub => 'En este teléfono, no se sube nada. Las páginas escaneadas pasan por OCR en el dispositivo';

  @override
  String get convertEngineLocalNone => 'No disponible en este dispositivo para este formato';

  @override
  String get convertEngineCloudSub => 'Mejor fidelidad de diseño. El archivo se sube tras tu consentimiento';

  @override
  String get convertEngineCloudNone => 'PDF NOVA Cloud no está configurado en esta versión';

  @override
  String get ocrSource => 'Origen';

  @override
  String get ocrPhotos => 'Fotos';

  @override
  String get ocrPhotosSub => 'Elige imágenes JPG o PNG para leerlas en su lugar';

  @override
  String ocrPhotosPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fotos seleccionadas. Toca para cambiar', one: '1 foto seleccionada. Toca para cambiar');
    return '$_temp0';
  }

  @override
  String ocrPhotoN(int n) {
    return 'Foto $n';
  }

  @override
  String ocrTextStats(int words, int parts) {
    String _temp0 = intl.Intl.pluralLogic(parts, locale: localeName, other: '$parts páginas', one: '1 página');
    return '$words palabras de $_temp0';
  }

  @override
  String get ocrSearchHint => 'Buscar en el texto reconocido';

  @override
  String ocrMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count coincidencias', one: '1 coincidencia', zero: 'Sin coincidencias');
    return '$_temp0';
  }

  @override
  String get aiTasksWithDeadline => 'Con plazo';

  @override
  String get aiTasksWithAmount => 'Con importe';

  @override
  String get aiTasksUnassigned => 'Sin responsable';

  @override
  String get aiTasksExportCsv => 'Exportar CSV';

  @override
  String aiTasksExportCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count fechas al calendario (.ics)',
      one: 'Añadir 1 fecha al calendario (.ics)',
      zero: 'Calendario (.ics): sin fechas',
    );
    return '$_temp0';
  }

  @override
  String get aiTasksFileName => 'Tareas';

  @override
  String get aiTaskTask => 'Tarea';

  @override
  String get aiSourcePages => 'Páginas de origen';

  @override
  String get aiSaveAsPdf => 'Guardar como PDF';

  @override
  String get aiSummaryFileName => 'Resumen';

  @override
  String studyAllDocs(int count) {
    return '$count documentos';
  }

  @override
  String get studyAddPdf => 'Añadir PDF';

  @override
  String get studyAskAcross => 'Preguntar a estos';

  @override
  String get studyAskDoc => 'Preguntar a este PDF';

  @override
  String get aiStudyThese => 'Estudiar y test';

  @override
  String get readingPrefs => 'Preferencias de lectura';

  @override
  String get readingPaper => 'Paleta de papel';

  @override
  String get readingDay => 'Día';

  @override
  String get readingSepia => 'Sepia';

  @override
  String get readingDusk => 'Anochecer';

  @override
  String get readingOled => 'OLED';

  @override
  String get readingReflow => 'Texto adaptado';

  @override
  String get readingReflowSub => 'Muestra el texto de la página adaptado a tu pantalla. El PDF no se modifica';

  @override
  String get readingTextSize => 'Tamaño del texto';

  @override
  String get readingLineSpacing => 'Interlineado';

  @override
  String get readingNoText => 'No hay texto en esta página (puede ser un escaneo). Desactiva el texto adaptado para ver la página original.';

  @override
  String get translateScopePages => 'Páginas';

  @override
  String get translateOutputText => 'Esto es texto traducido, no una copia traducida del PDF.';

  @override
  String get editFont => 'Fuente';

  @override
  String get editStyle => 'Estilo';

  @override
  String get editChangeText => 'Editar texto';

  @override
  String get toolCreatePdf => 'Crear PDF';

  @override
  String get toolCreatePdfSub => 'PDF profesionales a partir de plantillas listas';

  @override
  String get settingsBackground => 'Fondo';

  @override
  String get settingsBackgroundSub => 'Solo pantallas de la app, no documentos';

  @override
  String get bgStandard => 'Predeterminado';

  @override
  String get bgLavender => 'Lavanda';

  @override
  String get bgMist => 'Azul bruma';

  @override
  String get bgPearl => 'Perla';

  @override
  String get bgLinen => 'Lino';

  @override
  String get bgBlush => 'Rosa suave';

  @override
  String get bgGradient => 'Crepúsculo';

  @override
  String get tplTitle => 'Plantillas de documentos';

  @override
  String get tplAllTemplates => 'Todas las plantillas';

  @override
  String get tplSubtitle => 'Diseños listos para imprimir que rellenas y exportas en PDF.';

  @override
  String get tplSearchHint => 'Buscar CV, facturas, cartas…';

  @override
  String get tplFreeFilter => 'Gratis';

  @override
  String get tplFree => 'GRATIS';

  @override
  String get tplNoResults => 'No se encontraron plantillas';

  @override
  String get tplNoResultsBody => 'Prueba otra palabra o explora todas las categorías.';

  @override
  String get tplResetFilters => 'Restablecer filtros';

  @override
  String get tplBlank => 'Documento en blanco';

  @override
  String get tplBlankSub => 'Empieza con texto vacío en lugar de una plantilla';

  @override
  String get tplProTitle => 'Plantilla Pro';

  @override
  String get tplProBody => 'Este diseño forma parte de PDF NOVA Pro. Siempre hay plantillas gratis en cada categoría.';

  @override
  String get tplUpgrade => 'Pasar a Pro';

  @override
  String get tplFormatA4 => 'A4 · PDF vectorial';

  @override
  String tplEditableFields(int count) {
    return '$count campos editables';
  }

  @override
  String get tplSampleNote => 'La vista previa muestra contenido de ejemplo. Lo sustituyes campo a campo en el siguiente paso.';

  @override
  String get tplUse => 'Usar plantilla';

  @override
  String get tplProIncluded => 'Incluida con PDF NOVA Pro';

  @override
  String get tplExport => 'Exportar PDF';

  @override
  String get tplHidePreview => 'Ocultar vista previa';

  @override
  String get tplShowPreview => 'Mostrar vista previa';

  @override
  String get tplHintList => 'Un elemento por línea';

  @override
  String get tplHintRows => 'Una línea cada uno: Descripción | Cant. | Precio';

  @override
  String get tplHintFigures => 'Una línea cada uno: Etiqueta | Valor';

  @override
  String get tplHintEntries => 'Línea en blanco entre entradas; la primera línea de cada una es su título';

  @override
  String get tplCatCv => 'CV / Currículum';

  @override
  String get tplCatBusiness => 'Negocios';

  @override
  String get tplCatInvoice => 'Factura';

  @override
  String get tplCatLetter => 'Carta';

  @override
  String get tplCatPlanner => 'Planificador';

  @override
  String get tplCatReport => 'Informe';

  @override
  String get tplCatForms => 'Formularios';

  @override
  String get tplCatEducation => 'Educación';

  @override
  String get tplCatPersonal => 'Personal';

  @override
  String get tplCatChecklist => 'Lista de control';

  @override
  String get tplInvoiceWord => 'FACTURA';

  @override
  String get tplDescription => 'Descripción';

  @override
  String get tplQty => 'Cant.';

  @override
  String get tplPrice => 'Precio';

  @override
  String get tplAmount => 'Importe';

  @override
  String get tplSubtotal => 'Subtotal';

  @override
  String get tplTax => 'Impuesto';

  @override
  String get tplTotal => 'Total a pagar';

  @override
  String get tplPreparedFor => 'Preparado para';

  @override
  String get filesCloudDrives => 'Almacenamiento en la nube';

  @override
  String get cloudManage => 'Gestionar';

  @override
  String get cloudTitle => 'Almacenamiento en la nube';

  @override
  String get cloudSubGoogle => 'Archivos personales y de Workspace';

  @override
  String get cloudSubDropbox => 'Carpetas y enlaces compartidos';

  @override
  String get cloudSubOneDrive => 'Personal y Microsoft 365';

  @override
  String get cloudSubSharePoint => 'Bibliotecas de equipo';

  @override
  String get cloudProTitle => 'La nube es Pro';

  @override
  String get cloudProBody => 'Abre y guarda PDF en Google Drive, Dropbox, OneDrive y SharePoint con PDF NOVA Pro. Tu biblioteca local sigue siendo gratis.';

  @override
  String get cloudNotConfigured => 'Configuración necesaria';

  @override
  String cloudNotConfiguredBody(String drive) {
    return 'Esta versión de PDF NOVA no tiene configurado el inicio de sesión de $drive, así que no puede conectarse. No se envió nada; tus archivos siguen en este dispositivo.';
  }

  @override
  String cloudConnected(String drive, String account) {
    return '$drive conectado: $account';
  }

  @override
  String get cloudConnect => 'Conectar';

  @override
  String get cloudHeroTitle => 'Abre y guarda en cualquier lugar';

  @override
  String get cloudHeroBody => 'Explora tus nubes, abre PDF y guarda los resultados sin descargas manuales.';

  @override
  String get cloudProviders => 'Servicios en la nube';

  @override
  String get cloudLocalFirst => 'Primero lo local';

  @override
  String get cloudLocalFirstBody => 'Tu biblioteca se queda en este dispositivo. La nube solo se usa para los archivos que elijas.';

  @override
  String get tplFieldName => 'Nombre completo';

  @override
  String get tplFieldJobTitle => 'Puesto';

  @override
  String get tplFieldEmail => 'Correo';

  @override
  String get tplFieldPhone => 'Teléfono';

  @override
  String get tplFieldLocation => 'Ubicación';

  @override
  String get tplFieldSummary => 'Resumen ejecutivo';

  @override
  String get tplFieldExperience => 'Experiencia';

  @override
  String get tplFieldEducation => 'Formación';

  @override
  String get tplFieldSkills => 'Habilidades';

  @override
  String get tplFieldLanguages => 'Idiomas';

  @override
  String get tplFieldTitle => 'Título';

  @override
  String get tplFieldCompany => 'Empresa';

  @override
  String get tplFieldClient => 'Cliente';

  @override
  String get tplFieldDate => 'Fecha';

  @override
  String get tplFieldOverview => 'Resumen';

  @override
  String get tplFieldScope => 'Alcance';

  @override
  String get tplFieldPricing => 'Precios';

  @override
  String get tplFieldCurrency => 'Símbolo de moneda';

  @override
  String get tplFieldTerms => 'Condiciones';

  @override
  String get tplFieldContact => 'Contacto';

  @override
  String get tplFieldFrom => 'De';

  @override
  String get tplFieldBillTo => 'Facturar a';

  @override
  String get tplFieldInvoiceNo => 'N.º de factura';

  @override
  String get tplFieldDueDate => 'Vencimiento';

  @override
  String get tplFieldItems => 'Conceptos';

  @override
  String get tplFieldTaxRate => 'Impuesto (%)';

  @override
  String get tplFieldNotes => 'Notas';

  @override
  String get tplFieldTo => 'Para';

  @override
  String get tplFieldSubject => 'Asunto';

  @override
  String get tplFieldBody => 'Carta';

  @override
  String get tplFieldClosing => 'Despedida';

  @override
  String get tplFieldSignature => 'Firma';

  @override
  String get tplFieldPeriod => 'Periodo';

  @override
  String get tplFieldGoals => 'Objetivos';

  @override
  String get tplFieldTasks => 'Tareas';

  @override
  String get tplFieldSubtitle => 'Subtítulo';

  @override
  String get tplFieldAuthor => 'Autor';

  @override
  String get tplFieldFigures => 'Cifras clave';

  @override
  String get tplFieldConclusion => 'Conclusión';

  @override
  String get tplFieldOrganization => 'Organización';

  @override
  String get tplFieldIntro => 'Instrucciones';

  @override
  String get tplFieldFormFields => 'Campos del formulario';

  @override
  String get tplFieldConsent => 'Consentimiento';

  @override
  String get tplFieldCourse => 'Asignatura';

  @override
  String get tplFieldGrade => 'Curso / nivel';

  @override
  String get tplFieldTeacher => 'Docente';

  @override
  String get tplFieldObjectives => 'Objetivos';

  @override
  String get tplFieldQuestions => 'Preguntas';

  @override
  String get tplFieldHighlights => 'Momentos destacados';

  @override
  String get tplFieldOwner => 'Responsable';

  @override
  String get tplFieldChecklist => 'Elementos de la lista';

  @override
  String get tplFieldProfile => 'Perfil';

  @override
  String get settingsSecCloud => 'Almacenamiento en la nube y sincronización';

  @override
  String get settingsCloudDrives => 'Nubes conectadas';

  @override
  String settingsDrivesConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count conectadas', one: '1 conectada', zero: 'Ninguna conectada');
    return '$_temp0';
  }

  @override
  String settingsLibraryUsage(String size, String free) {
    return 'Biblioteca $size · $free libres en este dispositivo';
  }

  @override
  String get settingsSecSecurity => 'Seguridad y privacidad';

  @override
  String get settingsLocalFirstBadge => 'Primero local';

  @override
  String get settingsOnDeviceOcr => 'OCR en el dispositivo';

  @override
  String get settingsPageFormat => 'Formato de página predeterminado';

  @override
  String get settingsPageFormatSub => 'Tamaño de los PDF creados con texto';

  @override
  String get settingsPageA4 => 'ISO A4 (210×297 mm)';

  @override
  String get settingsPageLetter => 'Carta EE. UU. (8,5×11 in)';

  @override
  String get settingsCompressionSub => 'Nivel inicial de la herramienta Comprimir';

  @override
  String get settingsSecSupport => 'Soporte';

  @override
  String get settingsHelpSub => 'Guías y preguntas frecuentes';

  @override
  String get settingsQaBuild => 'Versión QA · Pro desbloqueado';

  @override
  String get settingsStatLocal => 'Local';

  @override
  String get settingsStatCloudMode => 'Nube';

  @override
  String get settingsStatProcessing => 'Procesamiento';

  @override
  String get toolsAllTools => 'Todas las herramientas';

  @override
  String get toolsNoResultsBody => 'Ninguna herramienta coincide. Prueba “comprimir”, “unir” o “escanear”.';

  @override
  String get toolsViewAll => 'Ver todas las herramientas';

  @override
  String get toolsSuggestTitle => '¿No encuentras una herramienta?';

  @override
  String get toolsSuggestBody => 'Dinos qué herramienta o flujo necesitas.';

  @override
  String get toolsSuggest => 'Sugerir';

  @override
  String get findRegexInvalid => 'Expresión regular no válida';

  @override
  String get findSearchParams => 'Parámetros de búsqueda';

  @override
  String get findRegex => 'Expresión regular';

  @override
  String get findIncludeComments => 'Incluir comentarios';

  @override
  String get findCurrentOriginal => 'Actual: original';

  @override
  String get findCurrentReplaced => 'Actual: reemplazado';

  @override
  String get replaceBatch => 'Proceso por lotes';

  @override
  String get replaceRecommended => 'Recomendado';

  @override
  String get findBackupTitle => 'Guardar como copia nueva';

  @override
  String findCommentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count coincidencias en comentarios', one: '1 coincidencia en comentarios');
    return '$_temp0';
  }

  @override
  String get findReviewEach => 'Revisar una a una';

  @override
  String get findIndexed => 'Indexado';

  @override
  String get woStudio => 'Estudio de ocultación';

  @override
  String get woApply => 'Aplicar y guardar';

  @override
  String get woLayerOnly => 'Solo capa visual';

  @override
  String get woLayerBody => 'Las máscaras cubren el contenido en pantalla y al imprimir, pero el texto y los datos debajo no se eliminan.';

  @override
  String get woSwitchRedact => 'Cambiar a censura segura';

  @override
  String get woVector => 'Vectorial';

  @override
  String get woScan => 'Escaneo';

  @override
  String get woShowMasks => 'Mostrar máscaras';

  @override
  String get woHideMasks => 'Ocultar para comparar';

  @override
  String get woMaskingStyle => 'Estilo de máscara';

  @override
  String get woDragToDraw => 'Arrastra sobre la página para dibujar';

  @override
  String get woBox => 'Rectángulo';

  @override
  String get woStrip => 'Franja de texto';

  @override
  String get woFreeform => 'Borrado libre';

  @override
  String get woSurface => 'Color de la máscara';

  @override
  String get woSampled => 'Muestreado';

  @override
  String get woEyedropper => 'Tomar el color de la página';

  @override
  String get woGrain => 'Imitar grano del papel / escaneo';

  @override
  String get woGrainSub => 'Añade un ruido fino para que la máscara se integre en escaneos';

  @override
  String get woFeather => 'Suavizado de bordes';

  @override
  String woActive(int count) {
    return 'Máscaras en la página ($count)';
  }

  @override
  String get woNewMask => 'Nueva máscara';

  @override
  String get woSelected => 'Seleccionada';

  @override
  String get woShowMask => 'Mostrar máscara';

  @override
  String get woHideMask => 'Ocultar (no se aplica)';

  @override
  String get woNoMasks => 'Aún no hay máscaras en esta página. Arrastra sobre la página o añade una máscara.';

  @override
  String get woZoomIn => 'Acercar';

  @override
  String get woZoomOut => 'Alejar';

  @override
  String get woZoomFit => 'Ajustar página';

  @override
  String get annAddNote => 'Añadir una nota a este resaltado';

  @override
  String get annCallout => 'Globo';

  @override
  String get annColAmber => 'Ámbar';

  @override
  String get annColCoral => 'Rosa coral';

  @override
  String get annColGreen => 'Verde';

  @override
  String get annColIndigo => 'Índigo';

  @override
  String get annColInk => 'Negro tinta';

  @override
  String get annColLavender => 'Lavanda';

  @override
  String get annColMint => 'Verde menta';

  @override
  String get annColRed => 'Rojo';

  @override
  String get annColSky => 'Azul cielo';

  @override
  String get annColYellow => 'Amarillo fluorescente';

  @override
  String get annCustomColor => 'Color personalizado';

  @override
  String get annErase => 'Borrar';

  @override
  String get annEraseHint => 'Toca o arrastra sobre una anotación para quitarla. Deshacer la recupera.';

  @override
  String get annFilterAll => 'Todas';

  @override
  String get annFilterMarks => 'Marcas';

  @override
  String get annFilterNotes => 'Notas';

  @override
  String get annFlattenSave => 'Acoplar y guardar';

  @override
  String get annMultiply => 'Modo multiplicar';

  @override
  String get annMultiplySub => 'Los trazos de marcador dejan ver el texto de debajo';

  @override
  String get annPalm => 'Rechazo de palma';

  @override
  String get annPalmSub => 'En cuanto un lápiz toca la página, solo dibuja el lápiz; los dedos desplazan y hacen zoom';

  @override
  String get annSave => 'Guardar anotaciones';

  @override
  String get annShapes => 'Formas';

  @override
  String get annStraighten => 'Enderezar formas';

  @override
  String get annStraightenSub => 'Convierte rectángulos, círculos y líneas a mano alzada en formas limpias';

  @override
  String get annStrokeWidth => 'Grosor del trazo';

  @override
  String get annWidthBold => 'Línea gruesa';

  @override
  String get annWidthFine => 'Línea fina';

  @override
  String get annWidthHair => 'Finísima';

  @override
  String get annWidthStd => 'Línea estándar';

  @override
  String annColorOf(String tool) {
    return 'Color de $tool';
  }

  @override
  String annOnPage(int count, int page) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count anotaciones en la página $page', one: '1 anotación en la página $page');
    return '$_temp0';
  }

  @override
  String get imgCrop => 'Recortar';

  @override
  String imgZoom(int percent) {
    return 'Zoom: $percent %';
  }

  @override
  String get imgResetView => 'Restablecer vista';

  @override
  String get imgStudio => 'Estudio de imágenes';

  @override
  String get imgEmbed => 'Acoplar e incrustar imagen';

  @override
  String get imgDiscard => 'Descartar';

  @override
  String get imgDiscardTitle => '¿Descartar las imágenes?';

  @override
  String get imgDiscardBody => 'Se quitarán las imágenes colocadas. El PDF no cambia.';

  @override
  String imgActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count imágenes activas', one: '1 imagen activa', zero: 'Ninguna imagen en esta página');
    return '$_temp0';
  }

  @override
  String get imgSnapOn => 'Ajuste activado';

  @override
  String get imgSnapOff => 'Ajuste desactivado';

  @override
  String get imgTapToEdit => 'Toca una imagen de la página para editarla.';

  @override
  String get imgSwap => 'Cambiar';

  @override
  String get imgCorners => 'Redondeo de esquinas';

  @override
  String get imgCircle => 'Círculo';

  @override
  String get imgSquare => 'Cuadrado';

  @override
  String imgRounded(int points) {
    return 'Redondeo $points pt';
  }

  @override
  String get imgBorder => 'Borde y trazo';

  @override
  String get imgBorderNone => 'Sin borde';

  @override
  String get imgBlend => 'Modo de fusión';

  @override
  String get imgBlendNormal => 'Normal';

  @override
  String get imgBlendMultiply => 'Multiplicar';

  @override
  String get imgBlendDarken => 'Oscurecer';

  @override
  String get imgBlendScreen => 'Trama';

  @override
  String get imgBlendOverlay => 'Superponer';

  @override
  String get imgArrange => 'Disposición y alineación';

  @override
  String get imgToFront => 'Traer al frente';

  @override
  String get imgToBack => 'Enviar al fondo';

  @override
  String get imgAlignTop => 'Alinear arriba';

  @override
  String get imgAlignMiddle => 'Alinear al centro';

  @override
  String get imgAlignBottom => 'Alinear abajo';

  @override
  String get imgCropReset => 'Imagen completa';

  @override
  String get linkActive => 'Activo';

  @override
  String get linkAppearance => 'Aspecto al exportar';

  @override
  String get linkCanvas => 'Zonas activas y ubicación';

  @override
  String get linkConfig => 'Configuración del enlace';

  @override
  String get linkConfigSub => 'Propiedades de destino de la zona';

  @override
  String get linkDeselect => 'Deseleccionar';

  @override
  String get linkDestType => 'Tipo de destino';

  @override
  String get linkDiscardBody => 'Los enlaces nuevos se quitan y los editados vuelven a como estaban.';

  @override
  String get linkDiscardTitle => '¿Descartar los cambios de enlaces?';

  @override
  String get linkDrawNew => 'Dibujar nueva zona';

  @override
  String get linkExternal => 'Abrir en navegador externo';

  @override
  String get linkExternalSub => 'Probar enlaces web en tu navegador';

  @override
  String get linkHttps => 'HTTPS';

  @override
  String get linkInteractive => 'Modo interactivo';

  @override
  String get linkInternalPage => 'Página interna';

  @override
  String get linkInvalid => 'Revisa la dirección';

  @override
  String get linkLookBox => 'Marco sutil';

  @override
  String get linkLookInvisible => 'Zona invisible';

  @override
  String get linkLookLine => 'Línea sutil';

  @override
  String get linkMoveDown => 'Bajar';

  @override
  String get linkMoveUp => 'Subir';

  @override
  String get linkPageSub => 'Salto de página';

  @override
  String get linkPresentation => 'Presentación de la zona';

  @override
  String get linkPulse => 'Efecto al pulsar';

  @override
  String get linkPulseSub => 'Los lectores PDF muestran el enlace hundido al tocarlo';

  @override
  String get linkReorder => 'Reordenar';

  @override
  String get linkSelectHint => 'Selecciona un enlace o dibuja una zona en la página para elegir su destino.';

  @override
  String get linkTapToResize => 'Toca un marco para moverlo o redimensionarlo';

  @override
  String get linkTargetEmail => 'Correo electrónico';

  @override
  String get linkTargetPage => 'Página de destino';

  @override
  String get linkTargetPhone => 'Número de teléfono';

  @override
  String get linkTargetUrl => 'URL de destino';

  @override
  String get linkValid => 'Dirección válida';

  @override
  String get linkWebSub => 'Sitio externo';

  @override
  String linkActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count enlaces', one: '1 enlace', zero: 'Sin enlaces');
    return '$_temp0';
  }

  @override
  String linkJumpTo(int page) {
    return 'Ir a la página $page';
  }

  @override
  String linkPageList(int page, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Enlaces de la página $page ($count)', zero: 'Enlaces de la página $page');
    return '$_temp0';
  }

  @override
  String linksSaveEmbed(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Guardar $count cambios', one: 'Guardar 1 cambio', zero: 'Guardar e incrustar enlaces');
    return '$_temp0';
  }

  @override
  String get batchAssembly => 'Almacenamiento y ensamblado';

  @override
  String get batchAssemblyCompact => 'Archivo de alta compresión';

  @override
  String get batchAssemblyCompactBadge => 'Web / correo';

  @override
  String get batchAssemblyCompactSub => 'PDF con búsqueda más ligero para compartir';

  @override
  String get batchAssemblyImages => 'Guardar como imágenes';

  @override
  String get batchAssemblyImagesSub => 'Una imagen procesada por página, sin PDF';

  @override
  String get batchAssemblyPdf => 'Ensamblado PDF inmediato';

  @override
  String get batchAssemblyPdfBadge => 'Con búsqueda';

  @override
  String get batchAssemblyPdfSub => 'Tu calidad de escaneo, capa de texto OCR';

  @override
  String get batchBlank => 'Descartar hojas en blanco';

  @override
  String get batchBlankSub => 'Las páginas separadoras vacías no se incluyen';

  @override
  String get batchBurstOff => 'Ráfaga automática desactivada';

  @override
  String get batchBurstOn => 'Ráfaga automática';

  @override
  String get batchEmpty => 'Las páginas capturadas aparecen aquí.';

  @override
  String get batchFeeder => 'Tira de páginas';

  @override
  String get batchHandsFreeOff => 'Manos libres desactivado';

  @override
  String get batchHandsFreeOn => 'Ráfaga manos libres activada';

  @override
  String get batchHaptic => 'Vibración al capturar';

  @override
  String get batchHapticSub => 'Una vibración breve en cada captura';

  @override
  String get batchHeader => 'Alimentación rápida y captura por lotes';

  @override
  String get batchPause => 'Pausa';

  @override
  String get batchResume => 'Reanudar';

  @override
  String get batchSensitivity => 'Tiempo que la página debe estar quieta';

  @override
  String get batchSound => 'Aviso sonoro';

  @override
  String get batchSoundSub => 'Un clic por cada página';

  @override
  String get batchTelemetry => 'Ritmo en directo';

  @override
  String get batchTrigger => 'Disparo por estabilidad';

  @override
  String get duplexAutoCollate => 'Intercalado automático';

  @override
  String get duplexAutoShutter => 'Disparo automático al estabilizar';

  @override
  String get duplexAutoShutterSub => 'Captura la página cuando sus bordes se estabilizan';

  @override
  String get duplexBackToFronts => 'Volver a los anversos';

  @override
  String get duplexBacksCaps => 'Reversos (pares)';

  @override
  String get duplexEngine => 'Procesamiento automático';

  @override
  String get duplexFeedOrder => 'Orden de la pila de reversos';

  @override
  String get duplexFeedOrderSub => 'Cómo se dio la vuelta a la pila decide el orden de los reversos.';

  @override
  String get duplexFronts => 'Anversos (impares)';

  @override
  String get duplexOrientationTip => 'Mantén el papel en el mismo sentido y da la vuelta a toda la pila una vez.';

  @override
  String get duplexOutput => 'Resultado';

  @override
  String get duplexPhase1 => 'Fase 1: anversos';

  @override
  String get duplexPhase1Done => 'Fase 1: anversos completos';

  @override
  String get duplexPhase2 => 'Fase 2: reversos';

  @override
  String get duplexPipeline => 'Intercalado en directo';

  @override
  String get duplexReorderInReview => 'Reordenar';

  @override
  String get duplexRotateBacks => 'Girar reversos al revés';

  @override
  String get duplexRotateBacksSub => 'Gira los reversos 180° (pila volteada de arriba abajo)';

  @override
  String get duplexSkipBlank => 'Omitir páginas en blanco';

  @override
  String get duplexSkipBlankSub => 'Quita los reversos vacíos de hojas de una cara';

  @override
  String get duplexStrip => 'Orden de páginas';

  @override
  String get scanAuto => 'AUTO';

  @override
  String get scanAutoEdge => 'Bordes automáticos';

  @override
  String get scanAutoOff => 'Captura automática desactivada';

  @override
  String get scanAutoOn => 'Captura automática activada';

  @override
  String get scanBookOnly => 'Solo libro';

  @override
  String get scanDeskew => 'Enderezado y perspectiva';

  @override
  String get scanDeskewSub => 'Endereza tomas inclinadas por sus 4 esquinas';

  @override
  String get scanEdgeActive => 'Detección de bordes activa';

  @override
  String get scanLocalOnly => 'Procesado en este dispositivo';

  @override
  String get scanOnDevice => 'En el dispositivo';

  @override
  String get scanOutputLayout => 'Diseño de la página';

  @override
  String get scanOutputProcessing => 'Resultado y procesamiento';

  @override
  String get scanPrintReady => 'Listo para imprimir';

  @override
  String get scanReady => 'Listo';

  @override
  String get scanRetakeFront => 'Repetir anverso';

  @override
  String get scanScanned => 'Escaneado';

  @override
  String get scanScanning => 'Escaneando…';

  @override
  String get scanSeparatePages => '2 páginas separadas';

  @override
  String get scanSeparatePagesSub => 'Una cara por página';

  @override
  String get scanSide1 => 'Cara 1 • Anverso';

  @override
  String get scanSide2 => 'Cara 2 • Reverso';

  @override
  String get scanSingleSheet => 'Hoja única';

  @override
  String get scanSingleSheetSub => 'Anverso y reverso a tamaño real';

  @override
  String get scanSpine => 'Aplanar lomo y curvatura';

  @override
  String get scanSpineSub => 'Endereza las líneas curvas cerca del lomo';

  @override
  String get scanStabilized => 'Captura estabilizada';

  @override
  String get scanStudio => 'Estudio de escaneo';

  @override
  String get scanTabBook => 'Libro abierto';

  @override
  String get scanTabIdCard => 'DNI (2 caras)';

  @override
  String get scanTabPassport => 'Pasaporte';

  @override
  String get scanTipBook => 'Aplana el libro con la punta de los dedos en los bordes; las dos páginas se separan en el lomo.';

  @override
  String get scanTipId => 'Sujeta el móvil a 20–30 cm sobre un fondo oscuro e inclínalo un poco para evitar reflejos.';

  @override
  String get scanTipReceipt => 'Alisa los tiques largos y llena el encuadre; el papel térmico desvaído se lee mejor sin flash.';

  @override
  String get scanTipTitle => '¿Quieres un texto nítido?';

  @override
  String get scanTwoPagesSub => 'Cada foto de un libro abierto da dos páginas';

  @override
  String get scanWaiting => 'En espera';

  @override
  String batchAcquired(int page) {
    return 'Página $page capturada';
  }

  @override
  String batchCached(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count páginas capturadas', one: '1 página capturada', zero: 'Aún no hay páginas');
    return '$_temp0';
  }

  @override
  String batchFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Procesar $count páginas', one: 'Procesar 1 página', zero: 'Terminar y procesar');
    return '$_temp0';
  }

  @override
  String batchItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count elementos', one: '1 elemento');
    return '$_temp0';
  }

  @override
  String batchRate(String seconds, int ppm) {
    return '$seconds s / hoja • $ppm ppm';
  }

  @override
  String duplexBacksSub(String list) {
    return 'Reversos: páginas $list';
  }

  @override
  String duplexCollate(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Intercalar $count páginas', one: 'Intercalar 1 página', zero: 'Intercalar PDF');
    return '$_temp0';
  }

  @override
  String duplexCollated(int percent) {
    return '$percent % intercalado';
  }

  @override
  String duplexFrontsSub(String list) {
    return 'Anversos: páginas $list';
  }

  @override
  String duplexOf(int done, int total) {
    return '$done de $total';
  }

  @override
  String duplexRetakeN(int page) {
    return 'Repetir $page';
  }

  @override
  String duplexScannedCount(int count) {
    return '$count escaneadas';
  }

  @override
  String duplexSheets(int sheets, int pages) {
    return 'Hojas: $sheets • Páginas: $pages';
  }

  @override
  String duplexStitched(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count páginas unidas', one: '1 página unida');
    return '$_temp0';
  }

  @override
  String scanConfidence(int percent) {
    return 'Bordes $percent %';
  }

  @override
  String scanPagesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count páginas escaneadas', one: '1 página escaneada', zero: 'Aún no hay páginas');
    return '$_temp0';
  }

  @override
  String scanReviewCombine(int done) {
    return 'Revisar y combinar ($done/2)';
  }

  @override
  String get duplexStartBacks => 'Anversos listos: escanear reversos';

  @override
  String get metaAudit => 'Generar registro de auditoría (.json, SHA-256)';

  @override
  String get metaDiff => 'Diferencias del diccionario';

  @override
  String get metaDiffHeader => 'Propiedades tras la limpieza';

  @override
  String get metaExifPhotos => 'Fotos con datos de cámara';

  @override
  String get metaExposureHigh => 'Exposición alta';

  @override
  String get metaExposureLow => 'Exposición baja';

  @override
  String get metaFieldControls => 'Elementos detectados y control';

  @override
  String get metaGroupDevice => 'Rastros de software';

  @override
  String get metaGroupExif => 'Geoetiquetas y EXIF';

  @override
  String get metaGroupIdentity => 'Autor y descripción';

  @override
  String get metaGroupTimes => 'Marcas de tiempo';

  @override
  String get metaHideDiff => 'Ocultar';

  @override
  String get metaLevel => 'Nivel de limpieza';

  @override
  String get metaLocal => 'Limpiado en este dispositivo. No se sube nada.';

  @override
  String get metaPreserve => 'El original no se toca (el PDF limpio se guarda como copia nueva)';

  @override
  String get metaPresetComplete => 'Eliminación completa';

  @override
  String get metaPresetCompleteSub => 'Borra todas las propiedades y el EXIF de las fotos; la fecha de creación pasa a 1970-01-01.';

  @override
  String get metaPresetLegal => 'Presentación judicial';

  @override
  String get metaPresetLegalBadge => 'Mantiene título';

  @override
  String get metaPresetLegalSub => 'Mantiene título y asunto; quita autor, software, palabras clave, fechas y EXIF.';

  @override
  String get metaPresetSelective => 'Selectivo';

  @override
  String get metaPresetSelectiveSub => 'Mantiene título y autor; quita rastros de software, palabras clave, fechas y EXIF.';

  @override
  String get metaShowDiff => 'Mostrar';

  @override
  String get metaSpoof => 'Sustituir';

  @override
  String get metaSpoofBody => 'En lugar de vaciarla, la propiedad recibe este valor neutro.';

  @override
  String get metaSpoofClear => 'Eliminar en su lugar';

  @override
  String get metaSpoofHint => 'p. ej. Documento';

  @override
  String get metaSpoofHintAuthor => 'p. ej. Anónimo';

  @override
  String get metaWipeAll => 'Borrar todos los metadatos (1 toque)';

  @override
  String metaApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Aplicar $count cambios', one: 'Aplicar 1 cambio', zero: 'Aplicar cambios');
    return '$_temp0';
  }

  @override
  String metaExposure(String level, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count elementos', one: '1 elemento');
    return '$level • $_temp0';
  }

  @override
  String metaPresetCount(int count) {
    return '$count ajustes';
  }

  @override
  String metaSelectedOf(int selected, int total) {
    return '$selected / $total seleccionados';
  }

  @override
  String metaSpoofTitle(String field) {
    return 'Sustituir $field';
  }

  @override
  String get recolorApplyTo => 'Aplicar a:';

  @override
  String get recolorBleed => 'Eliminar transparencia del reverso';

  @override
  String get recolorBleedSub => 'Blanquea las sombras leves del reverso (escaneos a doble cara).';

  @override
  String get recolorChangeFile => 'Elegir otro documento';

  @override
  String get recolorColorBlind => 'Optimizado para daltonismo';

  @override
  String get recolorColorBlindSub => 'Otros pesos de luminancia para que el rojo y el verde de los gráficos no den el mismo gris.';

  @override
  String get recolorColour => 'Color';

  @override
  String get recolorDarkerEnd => 'Más oscuro (tinta intensa)';

  @override
  String get recolorDither => 'Semitono tramado';

  @override
  String get recolorDitherSub => 'Conserva los medios tonos como puntos finos en blanco y negro, para impresoras térmicas y fax.';

  @override
  String get recolorEstSize => 'Tamaño estimado';

  @override
  String get recolorFit => 'Ajustar';

  @override
  String get recolorFromColour => 'desde color';

  @override
  String get recolorGrayShort => 'Gris';

  @override
  String get recolorInk => 'Cobertura de tinta';

  @override
  String get recolorInkSub => 'esta página';

  @override
  String get recolorInvert => 'Invertir (blanco sobre negro)';

  @override
  String get recolorInvertSub => 'Para leer de noche';

  @override
  String get recolorLighterEnd => 'Más claro (papel limpio)';

  @override
  String get recolorOneBit => '1 bit';

  @override
  String get recolorOriginal => 'Original';

  @override
  String get recolorProof => 'Vista comparativa';

  @override
  String get recolorStamps => 'Mantener sellos oscuros';

  @override
  String get recolorStampsSub => 'Evita que la tinta roja o azul se aclare';

  @override
  String recolorAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Todas las páginas (1–$count)', one: 'Todas las páginas (1)');
    return '$_temp0';
  }

  @override
  String recolorApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Convertir $count páginas', one: 'Convertir 1 página');
    return '$_temp0';
  }

  @override
  String recolorBleedValue(int percent) {
    return '$percent % limpio';
  }

  @override
  String recolorCurrentPage(int page) {
    return 'Esta página ($page)';
  }

  @override
  String recolorLarger(int percent) {
    return '+$percent % más grande';
  }

  @override
  String recolorModesCount(int count) {
    return '$count modos';
  }

  @override
  String recolorOriginalInfo(String size) {
    return 'Original: color • $size';
  }

  @override
  String recolorSaved(int percent) {
    return '−$percent % ahorrado';
  }

  @override
  String get aiActions => 'Acciones';

  @override
  String get aiActiveCorpus => 'Corpus activo';

  @override
  String get aiAddToCalendar => 'Añadir al calendario';

  @override
  String get aiAllTasks => 'Todas las tareas';

  @override
  String get aiAskCopilot => 'Preguntar al Copilot';

  @override
  String get aiCopyText => 'Copiar texto';

  @override
  String get aiCrossDoc => 'Síntesis entre documentos';

  @override
  String get aiDirectRefs => 'Referencias directas:';

  @override
  String get aiDueToday => 'Vence hoy';

  @override
  String get aiEngineCloud => 'PDF NOVA AI (nube)';

  @override
  String get aiEngineCloudSub => 'Se envían los pasajes relevantes';

  @override
  String get aiEngineLocal => 'Motor en el dispositivo';

  @override
  String get aiEngineLocalSub => 'Nada sale del dispositivo';

  @override
  String get aiExportCsvSub => 'Columnas: responsable, plazo, importe y página';

  @override
  String get aiExportIcal => 'Archivo de calendario (.ics)';

  @override
  String get aiExportIntegrations => 'Exportación e integraciones';

  @override
  String get aiExportNote => 'Exportar nota';

  @override
  String get aiExtractionDone => 'Extracción completa';

  @override
  String get aiFigures => 'Cifras financieras';

  @override
  String get aiFilterUpcoming => 'Próximas';

  @override
  String get aiFilterUrgent => 'Urgentes / vencidas';

  @override
  String get aiFollowUps => 'Siguientes pasos sugeridos';

  @override
  String get aiFooterCloud => 'PDF NOVA AI activado • solo se envían los pasajes relevantes';

  @override
  String get aiFooterLocal => 'Búsqueda en el dispositivo • no se sube nada';

  @override
  String get aiGroupDue => 'Fecha';

  @override
  String get aiGroupOwner => 'Responsable';

  @override
  String get aiGroupPage => 'Página';

  @override
  String get aiGroupedView => 'Ordenar por';

  @override
  String get aiKeyDates => 'Fechas clave y plazos';

  @override
  String get aiLenBalanced => 'Equilibrado';

  @override
  String get aiLenConcise => 'Conciso';

  @override
  String get aiLenDeep => 'A fondo';

  @override
  String get aiModeBrief => 'Resumen ejecutivo';

  @override
  String get aiModeBullets => 'Puntos clave y acciones';

  @override
  String get aiNoteFileName => 'Nota';

  @override
  String get aiOverdue => 'Vencida';

  @override
  String get aiPin => 'Fijar';

  @override
  String get aiPinned => 'Fijado';

  @override
  String get aiReadAloud => 'Leer en voz alta';

  @override
  String get aiReading => 'Leyendo…';

  @override
  String get aiReady => 'Listo';

  @override
  String get aiRegenerate => 'Regenerar';

  @override
  String get aiRescan => 'Reanalizar';

  @override
  String get aiSaveBrief => 'Guardar y exportar resumen';

  @override
  String get aiShareList => 'Compartir la lista';

  @override
  String get aiShareListSub => 'Como texto a correo, chat o tu app de tareas';

  @override
  String get aiSummaryCaps => 'Resumen IA';

  @override
  String get aiSummaryCapsLocal => 'Resumen extraído';

  @override
  String get aiSynthesisMode => 'Modo de síntesis';

  @override
  String aiDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(days, locale: localeName, other: 'En $days días', one: 'En 1 día');
    return '$_temp0';
  }

  @override
  String aiExportTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Exportar $count tareas (CSV)', one: 'Exportar 1 tarea (CSV)', zero: 'Exportar tareas (CSV)');
    return '$_temp0';
  }

  @override
  String aiFromDocs(int used, int total) {
    return 'De $used de $total documentos';
  }

  @override
  String aiTookMs(int ms) {
    return '$ms ms';
  }

  @override
  String get cropAutoSnap => 'Autoajuste';

  @override
  String get cropWorkspace => 'Área de trabajo';

  @override
  String get cropPresets => 'Proporciones de recorte';

  @override
  String get cropCustomRatio => 'Proporción personalizada';

  @override
  String get cropRatioWidth => 'Ancho';

  @override
  String get cropRatioHeight => 'Alto';

  @override
  String get cropTrimHeaders => 'Recortar encabezados / pies';

  @override
  String get cropLess => '1 mm menos';

  @override
  String get cropMore => '1 mm más';

  @override
  String get cropScopeEngine => 'Alcance y ajustes';

  @override
  String get cropCenter => 'Centrar el marco en la página';

  @override
  String get cropCenterSub => 'Mantiene márgenes iguales izquierda / derecha y arriba / abajo';

  @override
  String get cropVector => 'Contenido vectorial conservado';

  @override
  String get cropVectorBadge => 'CropBox';

  @override
  String get resizeTagOriginal => 'Cada página conserva su tamaño';

  @override
  String get resizeTagA4 => 'Estándar de impresión global';

  @override
  String get resizeTagPoster => 'Pósteres y desplegables';

  @override
  String get resizeTagPocket => 'Bolsillo y folletos';

  @override
  String get resizeTagJournal => 'Revistas y manuales';

  @override
  String get resizeTagLetter => 'Estándar de EE. UU.';

  @override
  String get resizeTagLegal => 'Contratos y formularios';

  @override
  String get resizeTagMemo => 'Memorandos y cartas';

  @override
  String get resizeTagPlans => 'Dibujos y planos';

  @override
  String get resizeSimulator => 'Simulador de página destino';

  @override
  String get resizeAspectShift => 'Cambio de proporción';

  @override
  String get resizeNoShift => 'Ninguno';

  @override
  String get resizeTargetSize => 'Tamaño destino';

  @override
  String get resizeScaleFactor => 'Factor de escala';

  @override
  String get resizeTargetFormat => 'Formato estándar destino';

  @override
  String get resizeFamilyIso => 'Estándar ISO';

  @override
  String get resizeFamilyNa => 'Norteamérica';

  @override
  String get resizeFamilyArch => 'Arquitectura';

  @override
  String get resizeZoom => 'Zoom manual';

  @override
  String get resizeZoomMin => '50 % (reducir)';

  @override
  String get resizeZoomMax => '200 % (ampliar)';

  @override
  String get resizeAnchor => 'Anclaje y alineación';

  @override
  String get resizeAnchorCenter => 'Anclado al centro';

  @override
  String get resizeAnchorCustom => 'Anclaje personalizado';

  @override
  String get resizeAnchorMiddle => 'Medio';

  @override
  String get resizeAutoCenter => 'Centrado automático';

  @override
  String get resizeAutoCenterSub => 'Espacio igual en cada lado';

  @override
  String get resizeMirror => 'Margen de encuadernación alterno';

  @override
  String get resizeMirrorSub => 'Invierte izquierda / derecha en páginas pares';

  @override
  String get resizeVector => 'Calidad vectorial protegida';

  @override
  String resizeApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Redimensionar $count páginas', one: 'Redimensionar 1 página');
    return '$_temp0';
  }

  @override
  String resizeCurrent(String size) {
    return 'Actual: $size';
  }

  @override
  String blankChars(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count caracteres', one: '1 carácter', zero: 'sin texto');
    return '$_temp0';
  }

  @override
  String get blankMarked => 'Marcada para eliminar';

  @override
  String get blankTag => 'EN BLANCO';

  @override
  String get blankInspect => 'Inspeccionar';

  @override
  String blankSelectAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Seleccionar las $count páginas en blanco', one: 'Seleccionar la página en blanco');
    return '$_temp0';
  }

  @override
  String get blankTolerance => 'Tolerancia a ruido / transparencia';

  @override
  String get blankTolMin => '0 % (escaneo bruto)';

  @override
  String get blankTolMid => '15 % (óptimo)';

  @override
  String get blankTolMax => '40 % (mucha transparencia)';

  @override
  String blankShowing(int shown, int total) {
    return 'Mostrando $shown de $total';
  }

  @override
  String get blankOnlyBlank => 'Solo en blanco';

  @override
  String get blankAllPages => 'Todas las páginas';

  @override
  String get blankPagesCut => 'Páginas eliminadas';

  @override
  String blankCutOf(int removed, int total) {
    return '$removed de $total';
  }

  @override
  String get blankCleanTotal => 'Total limpio';

  @override
  String get blankThreshold => 'Umbral de tinta';

  @override
  String get blankInkWord => 'tinta';

  @override
  String get blankSafety => 'Seguridad de los datos';

  @override
  String get blankSaveCopy => 'Guardar como copia limpia nueva';

  @override
  String get splitAddRange => 'Añadir un intervalo';

  @override
  String splitEditRange(int n) {
    return 'Editar intervalo $n';
  }

  @override
  String get splitSuite => 'Operaciones PDF';

  @override
  String get splitChoose => 'Elige páginas';

  @override
  String get splitReady => 'Listo para dividir';

  @override
  String get splitHeadline => 'Dividir y segmentar el archivo';

  @override
  String get splitSub => 'Intervalos, partes iguales, páginas sueltas o capítulos; las páginas se copian tal cual, sin recomprimir.';

  @override
  String get splitEveryNSub => 'Dividir en partes iguales';

  @override
  String splitEveryPageSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count archivos PDF', one: '1 archivo PDF');
    return '$_temp0';
  }

  @override
  String get splitBookmarksSub => 'Dividir por capítulos';

  @override
  String get splitSelectedSub => 'Un PDF con las páginas que toques';

  @override
  String splitMapShowing(int shown, int total) {
    return '(mostrando $shown de $total)';
  }

  @override
  String splitExpand(int count) {
    return 'Ver las $count';
  }

  @override
  String get splitCollapse => 'Contraer';

  @override
  String get splitTapToCut => 'Toca una página para empezar ahí un intervalo';

  @override
  String splitOutputs(int count) {
    return 'Archivos de salida ($count)';
  }

  @override
  String splitAllAllocated(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Las $count páginas asignadas', one: 'La página está asignada');
    return '$_temp0';
  }

  @override
  String splitAllocated(int used, int total) {
    return '$used de $total páginas';
  }

  @override
  String get splitNaming => 'Regla de nombres';

  @override
  String get splitTokenName => 'Nombre';

  @override
  String get splitTokenRange => 'Intervalo';

  @override
  String get splitTokenDate => 'Fecha';

  @override
  String get splitZip => 'Crear archivo ZIP';

  @override
  String get splitZipSub => 'Empaqueta todos los PDF en un solo archivo';

  @override
  String get splitLossless => 'Las páginas se copian tal cual: sin recompresión; el original no se toca.';

  @override
  String insertAfterN(int page) {
    return 'Tras p. $page';
  }

  @override
  String insertIndex(int index) {
    return 'En el índice $index';
  }

  @override
  String insertSelectedOf(int selected, int total) {
    return '$selected de $total páginas seleccionadas';
  }

  @override
  String get insertChoose => 'Elegir';

  @override
  String get insertChange => 'Cambiar';

  @override
  String get insertBlankPage => 'Página en blanco';

  @override
  String get insertBlankSub => 'Lisa, con líneas, cuadrícula';

  @override
  String get insertFromPdfTitle => 'Desde PDF';

  @override
  String get insertFromPdfSub => 'Páginas de otro archivo';

  @override
  String get insertCameraScan => 'Escaneo con cámara';

  @override
  String get insertCameraScanSub => 'Escanear páginas nuevas';

  @override
  String get insertGallery => 'Galería de fotos';

  @override
  String get insertTrack => 'Posición de inserción';

  @override
  String get insertRules => 'Reglas de integración';

  @override
  String get insertConform => 'Ajustar al tamaño de página del documento';

  @override
  String get insertConformSub => 'Escala las páginas nuevas, manteniendo proporciones, al tamaño de la página anterior';

  @override
  String get insertConformBlank => 'Las páginas en blanco ya toman el tamaño de la página anterior';

  @override
  String get tplPreviewPdf => 'Vista previa PDF';

  @override
  String get tplCurrencyHint => 'Símbolo o código, p. ej. TND';

  @override
  String get tplPickDate => 'Elegir fecha';

  @override
  String get tplRowDescription => 'Descripción';

  @override
  String get tplRowLabel => 'Etiqueta';

  @override
  String get tplRowQty => 'Cant.';

  @override
  String get tplRowRate => 'Precio';

  @override
  String get tplRowValue => 'Valor';

  @override
  String get tplAddLine => 'Añadir línea';

  @override
  String get tplAddRow => 'Añadir fila';

  @override
  String get tplUpdating => 'Actualizando';

  @override
  String get tplUpToDate => 'Al día';

  @override
  String get tplMiniPreview => 'Mini vista previa';

  @override
  String get tplValid => 'Válido';

  @override
  String get tplEmpty => 'Vacío';

  @override
  String get tplSecInfo => 'Información del documento';

  @override
  String get tplSecInfoSub => 'Títulos, números y fechas';

  @override
  String get tplSecPeople => 'Remitente y destinatario';

  @override
  String get tplSecPeopleSub => 'Personas, empresas y contactos';

  @override
  String get tplSecTotals => 'Totales e instrucciones';

  @override
  String get tplSecTotalsSub => 'Calculados a partir de las líneas';

  @override
  String get tplSecContent => 'Contenido';

  @override
  String get tplSecContentSub => 'Texto y listas';

  @override
  String get tplTaxRate => 'Impuesto';

  @override
  String tplRowsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count líneas', one: '1 línea');
    return '$_temp0';
  }

  @override
  String get organizeStudio => 'Estudio de organizar y unir';

  @override
  String get organizeExtractSelected => 'Extraer selección';

  @override
  String get organizeInserted => 'Insertada';

  @override
  String get organizeInsertPosition => 'Posición de inserción';

  @override
  String get tocDetectNone => 'No se encontraron títulos en el texto de este PDF.';

  @override
  String get tocDetectNoNew => 'Todos los títulos encontrados ya están en el esquema.';

  @override
  String tocDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count títulos añadidos', one: '1 título añadido');
    return '$_temp0';
  }

  @override
  String get tocReorder => 'Arrastra para reordenar';

  @override
  String tocChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count capítulos', one: '1 capítulo', zero: 'Sin capítulos');
    return '$_temp0';
  }

  @override
  String get tocOutlineShort => 'Esquema';

  @override
  String get tocDetect => 'Detectar desde los títulos';

  @override
  String get tocDetecting => 'Leyendo títulos…';

  @override
  String get protectTitle => 'Proteger documento';

  @override
  String protectStandard(String name) {
    return 'Estándar $name';
  }

  @override
  String protectChars(int count) {
    return '$count caracteres';
  }

  @override
  String protectEntropy(int bits) {
    return 'Entropía: $bits bits';
  }

  @override
  String get protectPrintNone => 'No permitida';

  @override
  String get compareSide => 'En paralelo';

  @override
  String get compareHeat => 'Mapa de calor';

  @override
  String compareAddedN(int count) {
    return '$count añadidos';
  }

  @override
  String compareDeletedN(int count) {
    return '$count eliminados';
  }

  @override
  String compareReplacedN(int count) {
    return '$count reemplazados';
  }

  @override
  String compareNextChange(int index, int total) {
    return 'Siguiente cambio ($index/$total)';
  }

  @override
  String get compareFilters => 'Filtros de inspección';

  @override
  String get compareEngine => 'Comparación local';

  @override
  String compareFilterAllN(int count) {
    return 'Todos ($count)';
  }

  @override
  String compareFilterText(int count) {
    return 'Solo texto ($count)';
  }

  @override
  String compareFilterLayout(int count) {
    return 'Diseño ($count)';
  }

  @override
  String compareFilterMeta(int count) {
    return 'Metadatos ($count)';
  }

  @override
  String get compareLayout => 'Tamaños de página';

  @override
  String get compareMetadata => 'Propiedades del documento';

  @override
  String get compareNoLayout => 'Todas las páginas tienen el mismo tamaño en ambos archivos.';

  @override
  String get compareNoMeta => 'El título, el autor y las demás propiedades coinciden.';

  @override
  String get compareNoChangesPage => 'Sin cambios en esta página.';

  @override
  String get compareIgnoreFmt => 'Ignorar espacios y formato';

  @override
  String get compareIgnoreFmtSub => 'Evita cambios falsos por saltos de línea';

  @override
  String get compareDistribution => 'Mapa de páginas';

  @override
  String compareCurrent(int page) {
    return 'Actual: página $page';
  }

  @override
  String get compareRemovedFrom => 'Eliminado de la base';

  @override
  String get compareAddedIn => 'Añadido en la revisión';

  @override
  String get compareModified => 'Valor modificado';

  @override
  String get compareExportPdf => 'Informe PDF';

  @override
  String get compareExportTxt => 'Resumen de texto';

  @override
  String get compareShare => 'Compartir informe';

  @override
  String get receiptChangePage => 'Elegir la página que leer';

  @override
  String get receiptKind => 'Recibo y registro';

  @override
  String receiptFirstPages(int count, int total) {
    return 'Páginas 1–$count de $total';
  }

  @override
  String get receiptParserReady => 'Análisis local listo';

  @override
  String get receiptSourceText => 'Capa de texto';

  @override
  String get receiptSourceOcr => 'OCR local';

  @override
  String get receiptCategory => 'Categoría';

  @override
  String get receiptCatTravel => 'Viajes y alojamiento';

  @override
  String get receiptCatMeals => 'Comidas';

  @override
  String get receiptCatFuel => 'Combustible y transporte';

  @override
  String get receiptCatOffice => 'Oficina y software';

  @override
  String get receiptCatUtilities => 'Suministros y telecomunicaciones';

  @override
  String get receiptEditVendor => 'Editar proveedor';

  @override
  String get receiptCompleteness => 'Integridad de la extracción';

  @override
  String get receiptLevelComplete => 'Completa';

  @override
  String get receiptLevelPartial => 'Parcial — revísala';

  @override
  String get receiptLevelLow => 'Baja — completa los campos';

  @override
  String get receiptItems => 'Vista de partidas';

  @override
  String receiptItemsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count partidas detectadas. Toca una celda para editarla.', one: '1 partida detectada. Toca una celda para editarla.');
    return '$_temp0';
  }

  @override
  String get receiptNoItems => 'No se encontraron partidas. Añade filas para detallar el recibo.';

  @override
  String get receiptColDesc => 'Descripción';

  @override
  String get receiptColQty => 'Cant.';

  @override
  String get receiptColPrice => 'Precio';

  @override
  String get receiptColAmount => 'Importe';

  @override
  String get receiptSubtotal => 'Subtotal calculado';

  @override
  String get receiptOutput => 'Formato y destino';

  @override
  String get receiptXlsxSub => 'Campos y partidas en hojas; importes como números';

  @override
  String get receiptCsvSub => 'Tablas de texto que se abren en cualquier sitio';

  @override
  String get receiptSheets => 'Sincronizar con Google Sheets';

  @override
  String get receiptSheetsSub => 'Requiere una cuenta de Google vinculada — no disponible en esta versión';

  @override
  String get receiptAttachImage => 'Adjuntar imagen del recibo';

  @override
  String get receiptAttachImageSub => 'Guarda la página como JPEG junto a la tabla';

  @override
  String get receiptAutoFormat => 'Formatear importes y fechas';

  @override
  String get receiptAutoFormatSub => 'Fechas como AAAA-MM-DD, importes como números';

  @override
  String tablesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count tablas encontradas', one: '1 tabla encontrada', zero: 'Ninguna tabla');
    return '$_temp0';
  }

  @override
  String get tablesDeleteRow => 'Eliminar fila';

  @override
  String get redactUnmarkPage => 'Conservar esta página';

  @override
  String get redactTabPages => 'Páginas';

  @override
  String get redactPagesHint => 'Toca un número para tachar la página entera; tócalo otra vez para conservarla. Mantén pulsado para verla.';

  @override
  String get redactScanReady => 'Listo';

  @override
  String redactPiiFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count encontrados', one: '1 encontrado', zero: 'Ninguno');
    return '$_temp0';
  }

  @override
  String redactPiiCount(String kind, int count) {
    return '$kind ($count)';
  }

  @override
  String get redactMarked => 'marcado';

  @override
  String get redactFlatten => 'Acoplar anotaciones y formularios';

  @override
  String get redactFlattenSub => 'Los comentarios y campos de las demás páginas pasan a formar parte de la página y ya no se pueden editar';

  @override
  String redactMarksTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count áreas marcadas', one: '1 área marcada', zero: 'nada marcado');
    return '$_temp0';
  }

  @override
  String get redactPermanent => 'Eliminación permanente';

  @override
  String get redactMode => 'Modo:';

  @override
  String get redactBlackout => 'Negro';

  @override
  String get redactWhiteout => 'Blanco';

  @override
  String get translateAcrossNeedTwo => 'Añade al menos otro PDF para comparar.';

  @override
  String get translatePreview => 'Vista previa';

  @override
  String translatePagesAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Traducir $count páginas', one: 'Traducir 1 página');
    return '$_temp0';
  }

  @override
  String translateSourceDetectedName(String language) {
    return '$language (origen detectado)';
  }

  @override
  String get translateEngineReady => 'Traducción en la nube lista';

  @override
  String get translateEngineOff => 'Traducción en la nube desactivada';

  @override
  String get translateEncrypted => 'Cifrado en tránsito';

  @override
  String get translateDirection => 'Dirección del idioma';

  @override
  String get translateAutoDetecting => 'Origen detectado automáticamente';

  @override
  String get translateAuto => 'Auto';

  @override
  String get translateSourceDetected => 'Origen detectado';

  @override
  String get translateSwap => 'Traducir al idioma de origen';

  @override
  String get translateTargetLanguage => 'Idioma de destino';

  @override
  String get translateArchitecture => 'Procesamiento';

  @override
  String get translateOnDevice => 'Modelo en el dispositivo';

  @override
  String get translateOnDeviceSub => 'Privado y sin conexión: se traduce en este teléfono.';

  @override
  String get translateCloud => 'IA en la nube';

  @override
  String get translateCloudSub => 'Más preciso: lo traduce en línea la IA de PDF NOVA.';

  @override
  String get translateHighPrecision => 'Alta precisión';

  @override
  String get translateRegister => 'Ámbito y registro';

  @override
  String get translateRegisterGeneral => 'General';

  @override
  String get translateRegisterLegal => 'Legal y contratos';

  @override
  String get translateRegisterBusiness => 'Empresarial formal';

  @override
  String get translateRegisterAcademic => 'Académico';

  @override
  String get translateRegisterTechnical => 'Técnico';

  @override
  String get translateScope => 'Alcance y salida';

  @override
  String translatePagesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count páginas elegidas', one: '1 página elegida');
    return '$_temp0';
  }

  @override
  String translateAllPagesN(int count) {
    return 'Todas (1–$count)';
  }

  @override
  String get translateCustomRange => 'Rango';

  @override
  String get translateKeepLayout => 'Conservar el diseño';

  @override
  String get translateBilingual => 'Salida bilingüe a dos columnas';

  @override
  String get translateBilingualSub => 'El PDF guardado coloca cada párrafo junto a su traducción';

  @override
  String get translateLock => 'Glosario y entidades bloqueados';

  @override
  String get translateLockSub => 'Correos, enlaces, importes y los términos de abajo se mantienen tal cual';

  @override
  String get translateGlossaryHint => 'Marcas, nombres… (separados por comas)';

  @override
  String get translateLivePreview => 'Vista previa';

  @override
  String get translateSourceParagraph => 'Origen';

  @override
  String translateWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count palabras', one: '1 palabra');
    return '$_temp0';
  }

  @override
  String get translateListenSource => 'Escuchar el original';

  @override
  String get translateListenTranslation => 'Escuchar la traducción';

  @override
  String get translatePreviewHint => 'Toca Vista previa para traducir solo esta página.';

  @override
  String get translateAcrossSub => 'Preguntas sobre varios documentos';

  @override
  String get translateAddPdf => 'Añadir PDF';

  @override
  String get translateQueries => 'Preguntas rápidas';

  @override
  String translateConflictsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compara obligaciones, importes y plazos entre $count documentos',
      one: 'Añade otro PDF y compara obligaciones, importes y plazos',
    );
    return '$_temp0';
  }

  @override
  String get aiKeyConflicts => 'Resumir los puntos de conflicto entre estos documentos';

  @override
  String get extractImagesReady => 'Listo';

  @override
  String get extractImagesStatFound => 'Encontradas';

  @override
  String get extractImagesStatVolume => 'Tamaño total';

  @override
  String get extractImagesStatQuality => 'Calidad';

  @override
  String extractImagesAssets(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count imágenes', one: '1 imagen');
    return '$_temp0';
  }

  @override
  String get extractImagesHighRes => 'Alta res.';

  @override
  String get extractImagesStandardRes => 'Estándar';

  @override
  String get extractImagesLowRes => 'Baja res.';

  @override
  String extractImagesAll(int count) {
    return 'Todos ($count)';
  }

  @override
  String extractImagesPhotos(int count) {
    return 'Fotos · JPG ($count)';
  }

  @override
  String extractImagesGraphics(int count) {
    return 'Gráficos · PNG ($count)';
  }

  @override
  String extractImagesLarge(int count) {
    return 'Grandes ≥ 1 MP ($count)';
  }

  @override
  String get extractImagesPreviewAll => 'Ver todo';

  @override
  String get extractImagesLossless => 'Sin pérdida';

  @override
  String get extractImagesReencoded => 'Recodificado a JPG';

  @override
  String get extractImagesAllPng => 'Todo PNG';

  @override
  String get extractImagesAllJpg => 'Todo JPG';

  @override
  String get extractImagesPackaging => 'Empaquetado';

  @override
  String get extractImagesZip => 'Un archivo ZIP';

  @override
  String get extractImagesZipSub => 'Un solo archivo, fácil de compartir o subir a la nube';

  @override
  String get extractImagesSeparate => 'Imágenes por separado';

  @override
  String get extractImagesSeparateSub => 'Cada imagen se guarda por separado en la biblioteca y la carpeta elegida';

  @override
  String get designApplyWatermark => 'Aplicar marca de agua';

  @override
  String get designApplyNumbers => 'Aplicar numeración';

  @override
  String get designBurnIn => 'Incrustar y guardar';

  @override
  String get designPreviewAll => 'Ver todas';

  @override
  String get designNotInScope => 'Fuera del alcance';

  @override
  String get designThisPage => 'Esta página';

  @override
  String designPagesThrough(int count) {
    return 'Páginas 1 a $count';
  }

  @override
  String get designStartsAtTwo => 'Empieza en la página 2';

  @override
  String get designFirstOnlySub => 'Solo la portada';

  @override
  String get designRangeExample => 'p. ej. 1-4, 8, 12-18';

  @override
  String get designWatermarkType => 'Tipo de marca de agua';

  @override
  String get designTextStamp => 'Texto';

  @override
  String get designLogoImage => 'Logo / imagen';

  @override
  String get designScale => 'Escala y cobertura';

  @override
  String get designWatermarkContent => 'Contenido';

  @override
  String get designCustom => 'Personalizado';

  @override
  String get designAppearance => 'Apariencia y geometría';

  @override
  String get designLiveSynced => 'Vista en vivo';

  @override
  String get designPalette => 'Color';

  @override
  String get designOpacityDensity => 'Opacidad';

  @override
  String get designDiagonal45 => 'Diagonal (45°)';

  @override
  String get designHorizontal0 => 'Horizontal (0°)';

  @override
  String get designTiledMatrix => 'Mosaico';

  @override
  String get designUnderlay => 'Detrás del texto (multiplicar)';

  @override
  String get designUnderlaySub => 'Se funde con la página y el texto de debajo sigue oscuro y legible';

  @override
  String get designApplicationScope => 'Páginas afectadas';

  @override
  String get designVectorTitle => 'Texto vectorial, no píxeles';

  @override
  String get designVectorBody => 'La marca se dibuja en el PDF como texto, nítida con cualquier zoom e impresión. El contenido original no se modifica.';

  @override
  String get designLandscape => 'Horizontal';

  @override
  String get designPortrait => 'Vertical';

  @override
  String get posMiddleLeft => 'Centro izquierda';

  @override
  String get posMiddleRight => 'Centro derecha';

  @override
  String get commonDecrease => 'Disminuir';

  @override
  String get commonIncrease => 'Aumentar';

  @override
  String get designActive => 'Activo';

  @override
  String get designReset => 'Restablecer numeración';

  @override
  String get designNumberingScope => 'Alcance de la numeración';

  @override
  String get designPositionAlign => 'Posición y alineación';

  @override
  String get designPositionAlignSub => 'Toca un lugar para fijar el número';

  @override
  String get designMarginDistance => 'Distancia al borde';

  @override
  String get designMarginTight => '5 mm (justo)';

  @override
  String get designMarginStandard => 'Estándar (15 mm)';

  @override
  String get designMarginSpacious => '35 mm (amplio)';

  @override
  String get designFormatStyle => 'Formato y estilo';

  @override
  String get designFormatStyleSub => 'Patrón del número y tipografía';

  @override
  String get designNumberFormat => 'Formato del número';

  @override
  String get designRoman => 'I, II, III (romanos)';

  @override
  String get designCustomFormat => 'Personalizado: REF-1…';

  @override
  String designCustomFormatHelp(String n, String total) {
    return '$n es el número y $total el último';
  }

  @override
  String get designStartFrom => 'Empezar a numerar desde';

  @override
  String get designStartFromSub => 'Avanza por las páginas elegidas';

  @override
  String get designFontInter => 'Inter (moderna)';

  @override
  String get designFontTimes => 'Times (formal)';

  @override
  String get designFontCourier => 'Courier (monoespaciada)';

  @override
  String get designSizePt => 'Tamaño (pt)';

  @override
  String get designInk => 'Color y tono';

  @override
  String get designLiveSample => 'Vista de la página';

  @override
  String get designNumbersSafeTitle => 'Tu texto sigue siendo buscable';

  @override
  String get designNumbersSafe => 'Los números se añaden encima; el texto vectorial original no cambia.';

  @override
  String get designExistingNumbers => 'Números de página añadidos con PDF NOVA';

  @override
  String get designExistingNumbersSub => 'Cámbialos abajo; al aplicar se reemplazan.';

  @override
  String get designForeignNumbers => 'Este PDF ya parece tener números de página. Se quedan como están.';

  @override
  String get designChoosePage => 'Elegir la página';

  @override
  String get designDragStamp => 'Arrastra el sello para colocarlo';

  @override
  String get designAuditStamps => 'Sellos';

  @override
  String get designLetterheadFrame => 'Membrete y marco';

  @override
  String designStampsAll(int count) {
    return 'Todos ($count)';
  }

  @override
  String get designStampsStatus => 'Estado y aprobaciones';

  @override
  String get designStampsLegal => 'Legal y seguridad';

  @override
  String get designStampsFinancial => 'Financiero';

  @override
  String get designStampsCustom => 'Personalizados';

  @override
  String get designNewStampTile => 'Nuevo sello';

  @override
  String get designStampProperties => 'Propiedades del sello';

  @override
  String get designVectorStamp => 'Sello vectorial';

  @override
  String get designDynamicDate => 'Fecha de hoy';

  @override
  String get designDateIso => 'ISO (2026-10-26)';

  @override
  String get designDateLocal => 'Formato local';

  @override
  String get designVerificationId => 'ID de verificación';

  @override
  String get designVerificationIdHelp => 'Se imprime bajo el texto, p. ej. un número de expediente';

  @override
  String get designInkDensity => 'Densidad';

  @override
  String get designHandTilt => 'Inclinación';

  @override
  String get designSnapTo => 'Ajustar a';

  @override
  String get letterheadPreset => 'Plantilla de membrete';

  @override
  String get letterheadAppliedAll => 'Todas las páginas';

  @override
  String get letterheadAppliedFirst => 'Primera página';

  @override
  String get letterheadHeader => 'Encabezado corporativo';

  @override
  String get letterheadHeaderSub => 'Banda de color, el nombre de tu organización y una línea';

  @override
  String get letterheadOrgHint => 'Nombre de la organización';

  @override
  String get letterheadTaglineHint => 'Dirección, n.º de registro o lema (opcional)';

  @override
  String get letterheadFrame => 'Marco geométrico';

  @override
  String get letterheadFrameSub => 'Borde doble con marcas en las esquinas';

  @override
  String get letterheadWatermark => 'Marca de agua de seguridad diagonal';

  @override
  String get letterheadWatermarkSub => 'Abre la herramienta de marca de agua';

  @override
  String get studyExportDeck => 'Exportar (Anki / PDF)';

  @override
  String get studyAiReady => 'IA lista';

  @override
  String get studyPracticeQuiz => 'Cuestionario';

  @override
  String get studySmartNotes => 'Notas';

  @override
  String studyGenerating(String kind) {
    return 'Creando $kind…';
  }

  @override
  String get studyNewSet => 'Nuevo conjunto';

  @override
  String get studyStartHint => 'Elige un modo y toca Generar. Cada tarjeta enlaza con su página.';

  @override
  String get studyKeyTopics => 'Temas clave del PDF';

  @override
  String studyTopicsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count secciones', one: '1 sección');
    return '$_temp0';
  }

  @override
  String get studyExamTitle => 'Simulación de examen';

  @override
  String studyExamSub(String scope) {
    return 'Preguntas tomadas de: $scope';
  }

  @override
  String get studyMcq => 'Opción múltiple';

  @override
  String studyQuestionsN(int count) {
    return '$count preguntas';
  }

  @override
  String studyMockTest(int count) {
    return 'Crear un examen de $count preguntas';
  }

  @override
  String get studyMoreModes => 'Todos los modos y el alcance';

  @override
  String get studyProgress => 'Progreso:';

  @override
  String studyCardOf(int n, int total) {
    return 'Tarjeta $n de $total';
  }

  @override
  String get studyDeckDone => 'Mazo completado';

  @override
  String get studyReviewAgainAll => 'Repasar el mazo';

  @override
  String studyFromPage(int page) {
    return 'De la página $page';
  }

  @override
  String get studyQuestion => 'Pregunta';

  @override
  String get studyAnswer => 'Respuesta';

  @override
  String get studyHardSub => 'Vuelve en 3 tarjetas';

  @override
  String get studyGoodSub => 'Vuelve al final';

  @override
  String get studyMasteredSub => 'Sale de la sesión';

  @override
  String get convertPng => 'Imágenes PNG';

  @override
  String get convertPngSub => 'Sin pérdida, una imagen por página';

  @override
  String get convertJpeg => 'Galería JPEG';

  @override
  String get convertJpegSub => 'Páginas comprimidas, ideales para fotos';

  @override
  String get convertPlainText => 'Texto plano (.txt)';

  @override
  String convertContinueTo(String target) {
    return 'Continuar: $target';
  }

  @override
  String convertTo(String target) {
    return 'Convertir a $target';
  }

  @override
  String convertPdfVersion(String version) {
    return 'PDF $version';
  }

  @override
  String get convertReadable => 'Se abre bien';

  @override
  String get convertChoose => 'Elegir';

  @override
  String get convertChange => 'Cambiar';

  @override
  String get convertOnDeviceEngine => '100 % en el dispositivo';

  @override
  String get convertEditable => 'Salida editable';

  @override
  String get convertOcrBadge => 'OCR de escaneos';

  @override
  String get convertImagesSection => 'Imágenes y gráficos';

  @override
  String get convertRasterize => 'Páginas a imagen';

  @override
  String get convertArchival => 'Archivo y texto';

  @override
  String get convertComplianceData => 'Cumplimiento y datos';

  @override
  String convertPagesDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count páginas', one: '1 página');
    return '$_temp0';
  }

  @override
  String get convertEngineConfig => 'Motor de conversión';

  @override
  String get convertOcr => 'OCR de páginas escaneadas';

  @override
  String get convertOcrSub => 'Las páginas sin texto se leen en el dispositivo y siguen siendo editables; si se desactiva, quedan como imágenes';

  @override
  String get convertOnDeviceTitle => 'Convertido en este teléfono';

  @override
  String get repairCritical => 'Crítico';

  @override
  String get repairIssueHeader => 'Cabecera dañada';

  @override
  String get repairIssueEof => 'Final truncado';

  @override
  String get repairIssueOpen => 'Árbol de páginas ilegible';

  @override
  String get repairIssueXref => 'Tabla de referencias rota';

  @override
  String repairChecksPassed(int passed, int total) {
    return '$passed de $total comprobaciones OK';
  }

  @override
  String get repairViability => 'Viabilidad de reconstrucción';

  @override
  String repairViabilityPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count páginas recuperables', one: '1 página recuperable');
    return '$_temp0';
  }

  @override
  String get repairViabilityNone => 'Nada que reconstruir';

  @override
  String get repairFactVectors => 'Conserva vectores e imágenes';

  @override
  String get repairFactText => 'Texto seleccionable';

  @override
  String get repairFactImages => 'Páginas como imágenes';

  @override
  String get repairFactTextOnly => 'PDF de texto plano';

  @override
  String get repairSalvage => 'Reglas de recuperación';

  @override
  String get repairFallback => 'Recurrir a imágenes';

  @override
  String get repairFallbackSub => 'Si falla la reconstrucción, las páginas se redibujan como imágenes';

  @override
  String get repairStripMeta => 'Quitar metadatos dañados';

  @override
  String get repairStripMetaSub => 'Elimina las propiedades del documento que bloquean algunos visores';

  @override
  String get repairBookmarks => 'Regenerar marcadores';

  @override
  String get repairBookmarksSub => 'Crea un índice a partir de los títulos del texto';

  @override
  String get repairPreview => 'Páginas que se muestran';

  @override
  String get repairPagesRender => 'Renderizado local';

  @override
  String repairPageRenders(int page) {
    return 'Página $page';
  }

  @override
  String get repairLocalShort => 'En este dispositivo • nada se sube';

  @override
  String get webConvertSave => 'Convertir y guardar';

  @override
  String get webEngine => 'Motor de impresión listo (en el teléfono)';

  @override
  String get webHttps => 'Descarga HTTPS';

  @override
  String get webLoading => 'Cargando…';

  @override
  String webLoaded(String seconds) {
    return 'Cargado • $seconds s';
  }

  @override
  String get webHint => 'Escribe o pega una dirección web';

  @override
  String get webLivePreview => 'Vista previa en vivo';

  @override
  String get webPreviewStale => 'Opciones cambiadas: toca Vista previa';

  @override
  String get webGuides => 'Mostrar márgenes';

  @override
  String get webGuidesSub => 'Dibuja los márgenes solo en la vista previa';

  @override
  String get webCaptureMode => 'Modo de captura';

  @override
  String get webReader => 'Lector limpio';

  @override
  String get webReaderSub => 'Solo el artículo, sin menús ni anuncios';

  @override
  String get webExact => 'Página web exacta';

  @override
  String get webExactSub => 'Como la imprime el sitio';

  @override
  String get webCleansing => 'Limpieza';

  @override
  String get webBanners => 'Ocultar avisos de cookies';

  @override
  String get webBannersSub => 'Solo se ocultan en el PDF; no se acepta nada por ti';

  @override
  String get webLight => 'Imprimir en colores claros';

  @override
  String get webLightSub => 'Fondo blanco incluso en sitios oscuros';

  @override
  String get webExpand => 'Expandir secciones';

  @override
  String get webExpandSub => 'Abre las secciones plegadas para imprimir su texto';

  @override
  String get webIso => 'ISO 216 / US';

  @override
  String get webMarginWidth => 'Márgenes';

  @override
  String get webMarginNarrow => 'Estrechos (6 mm)';

  @override
  String get webMarginNormal => 'Normales (13 mm)';

  @override
  String get webMarginNone => 'Ninguno (0 mm)';

  @override
  String get formsTabFillComplete => 'Rellenar';

  @override
  String get formsTabExport => 'Exportar';

  @override
  String get formsFlattenSave => 'Acoplar y guardar';

  @override
  String get formsReset => 'Borrar mis datos';

  @override
  String get formsProgress => 'Progreso';

  @override
  String formsProgressValue(int done, int total, int percent) {
    return '$done / $total campos ($percent %)';
  }

  @override
  String get formsValid => 'Rellenable';

  @override
  String formsFilledPending(int filled, int pending) {
    return '$filled completos • $pending pendientes';
  }

  @override
  String get formsExportTitle => 'Exportar los datos';

  @override
  String get formsExportSub => 'Los valores actuales (incluidos los no guardados)';

  @override
  String get formsExportCsv => 'Hoja de cálculo (.csv)';

  @override
  String get formsExportCsvSub => 'Campo, página y valor por fila';

  @override
  String get formsExportJson => 'Archivo de datos (.json)';

  @override
  String get formsExportJsonSub => 'Nombre del campo → valor, para otras apps';

  @override
  String formsRemain(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Quedan $count campos', one: 'Queda 1 campo');
    return '$_temp0';
  }

  @override
  String formsNext(String field) {
    return 'Siguiente: $field';
  }

  @override
  String get formsJump => 'Ir';

  @override
  String get formsAutofill => 'Perfil de autorrelleno';

  @override
  String get formsOnDevice => 'En este dispositivo';

  @override
  String get formsProfileEmpty => 'Sin perfil todavía';

  @override
  String get formsProfileEmptySub => 'Guarda tu nombre, correo, dirección… para rellenar los campos';

  @override
  String formsProfileMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Rellena $count campos vacíos', one: 'Rellena 1 campo vacío', zero: 'Ningún campo vacío coincide');
    return '$_temp0';
  }

  @override
  String get formsApply => 'Aplicar';

  @override
  String formsAutofilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count campos rellenados', one: '1 campo rellenado', zero: 'Nada que rellenar');
    return '$_temp0';
  }

  @override
  String get formsProfileTitle => 'Perfil de autorrelleno';

  @override
  String get formsProfileLocal => 'Solo se guarda en este teléfono. Solo se rellenan los campos vacíos que coinciden.';

  @override
  String get formsProfileFullName => 'Nombre completo';

  @override
  String get formsProfileFirst => 'Nombre';

  @override
  String get formsProfileLast => 'Apellido';

  @override
  String get formsProfileEmail => 'Correo';

  @override
  String get formsProfilePhone => 'Teléfono';

  @override
  String get formsProfileCompany => 'Empresa';

  @override
  String get formsProfileAddress => 'Dirección';

  @override
  String get formsProfileCity => 'Ciudad';

  @override
  String get formsProfilePostcode => 'Código postal';

  @override
  String get formsProfileCountry => 'País';

  @override
  String get formsEditable => 'Campo editable';

  @override
  String get formsSelected => 'Elegido';

  @override
  String get formsToolbox => 'Herramientas del formulario';

  @override
  String get formsToolboxSub => 'Abre el editor';

  @override
  String get formsAddText => '+ Campo de texto';

  @override
  String get formsAddCheckbox => '+ Casilla';

  @override
  String get formsAddSignature => '+ Línea de firma';

  @override
  String get readSleepTimer => 'Temporizador';

  @override
  String get readRemaining => 'Esta página';

  @override
  String readMinutesShort(int minutes) {
    return '~$minutes min';
  }

  @override
  String get readSyncView => 'Texto sincronizado';

  @override
  String get readPageView => 'Vista de página';

  @override
  String get readTapToJump => 'Toca para saltar';

  @override
  String get readAutoScrollOn => 'Desplazamiento automático: sí';

  @override
  String get readAutoScrollOff => 'Desplazamiento automático: no';

  @override
  String readSentenceShort(int n) {
    return 'Frase $n';
  }

  @override
  String get readDeviceVoice => 'Voz del teléfono, sin conexión';

  @override
  String get readSpeed => 'Velocidad de lectura';

  @override
  String get readPauseBetween => 'Pausa entre frases';

  @override
  String get readEnhancements => 'Opciones de escucha';

  @override
  String get readKeepAwake => 'Mantener la pantalla encendida';

  @override
  String get readKeepAwakeSub => 'El teléfono no se bloquea mientras lee';

  @override
  String get readSkipMargins => 'Omitir encabezados y pies';

  @override
  String get readSkipMarginsSub => 'No se leen los números de página ni las líneas cortas del borde';

  @override
  String get readAutoScroll => 'Seguir la lectura';

  @override
  String get readAutoScrollSub => 'Mantiene visible la frase que se lee';

  @override
  String hfApplyTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Aplicar a $count páginas', one: 'Aplicar a 1 página', zero: 'Aplicar');
    return '$_temp0';
  }

  @override
  String get hfReset => 'Restablecer';

  @override
  String hfPreviewing(int page, int total) {
    return 'Vista de la página $page de $total';
  }

  @override
  String hfPg(int page) {
    return 'Pág. $page';
  }

  @override
  String get hfLiveRender => 'Vista en vivo';

  @override
  String get hfMirrorsCaption => 'Los cambios se ven al instante en todas las páginas elegidas';

  @override
  String get hfHeaderSetup => 'Encabezado';

  @override
  String get hfFooterSetup => 'Pie de página';

  @override
  String get hfTokensRules => 'Variables y reglas';

  @override
  String get hfHeaderSlots => 'Encabezado en 3 zonas';

  @override
  String get hfFooterSlots => 'Pie en 3 zonas';

  @override
  String get hfSlotsSub => 'Texto y valores dinámicos, de izquierda a derecha';

  @override
  String get hfAutoAlign => 'Alineación automática';

  @override
  String get hfLeftSlot => 'Zona izquierda';

  @override
  String get hfCenterSlot => 'Zona central';

  @override
  String get hfRightSlot => 'Zona derecha';

  @override
  String get hfBlankSlot => 'Nada en esta zona';

  @override
  String hfValue(String value) {
    return 'Valor: $value';
  }

  @override
  String get hfDynamic => 'Dinámico';

  @override
  String get hfLocalized => 'Localizado';

  @override
  String get hfTypography => 'Tipografía y estilo';

  @override
  String get hfTypographySub => 'Fuente, tamaño, grosor y línea';

  @override
  String get hfTypeSize => 'Tamaño';

  @override
  String get hfWeight => 'Grosor';

  @override
  String get hfRegular => 'Normal';

  @override
  String get hfInk => 'Tono de tinta';

  @override
  String get hfTopMargin => 'Margen superior';

  @override
  String get hfBottomMargin => 'Margen inferior';

  @override
  String get hfTokens => 'Valores dinámicos';

  @override
  String get hfTokensSub => 'Toca uno para añadirlo a la zona de texto elegida';

  @override
  String get hfTokensHint => 'Los valores se calculan para cada página al guardar.';

  @override
  String hfDateFormatSub(String date) {
    return 'Lo usan la zona de fecha y $date';
  }

  @override
  String get hfScopeTitle => 'Páginas y excepciones';

  @override
  String get hfScopeSub => 'Dónde se añaden';

  @override
  String get hfAllPagesSub => 'Desactivado: elige un rango';

  @override
  String get hfEffectiveScope => 'Alcance real:';

  @override
  String hfScopePages(String pages, int count) {
    return 'Páginas $pages ($count en total)';
  }

  @override
  String get hfScopeNone => 'Ninguna página';

  @override
  String get ocrRun => 'Ejecutar OCR';

  @override
  String ocrTestPage(int page) {
    return 'Probar página $page';
  }

  @override
  String get ocrHasTextLayer => 'Tiene capa de texto';

  @override
  String get ocrScanDetected => 'Página escaneada (sin texto)';

  @override
  String get ocrOnDeviceEngine => 'Motor 100 % local';

  @override
  String get ocrNoUpload => 'No se sube nada: el reconocimiento se hace en este teléfono';

  @override
  String get ocrProfile => 'Perfil de reconocimiento';

  @override
  String get ocrAccuracy => 'Máxima precisión';

  @override
  String get ocrAccuracySub => 'Lectura a 400 PPP: letra pequeña y tablas densas; más lento';

  @override
  String get ocrBalanced => 'Equilibrado';

  @override
  String get ocrBalancedSub => '300 PPP: lo mejor para la mayoría de documentos';

  @override
  String get ocrSpeed => 'Borrador rápido';

  @override
  String get ocrSpeedSub => '200 PPP: texto simple y letra grande; lo más rápido';

  @override
  String get ocrEnhance => 'Limpieza de contraste';

  @override
  String get ocrEnhanceSub => 'Pasa a gris y refuerza los escaneos pálidos o de color antes de leer';

  @override
  String get ocrTextLayer => 'Capa de texto interactiva';

  @override
  String ocrConfidence(int percent) {
    return 'Confianza $percent %';
  }

  @override
  String get ocrTestHint => 'Toca «Probar página» para ver qué lee el motor antes de procesar todo el documento.';

  @override
  String get ocrCopyAll => 'Copiar todo';

  @override
  String get ocrRawScan => 'Página original';

  @override
  String get ocrExtracted => 'Texto extraído';

  @override
  String get ocrNothingRead => 'No se reconoció texto en esta página.';

  @override
  String get ocrOutput => 'Resultado';

  @override
  String get ocrEmbedLayer => 'Incrustar capa de texto invisible';

  @override
  String get ocrExtractTxt => 'Extraer texto (.txt)';

  @override
  String get ocrCopyToo => 'Copiar también el texto al portapapeles';

  @override
  String p2iConvertTo(String format, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Convertir a $format ($count páginas)', one: 'Convertir a $format (1 página)');
    return '$_temp0';
  }

  @override
  String get p2iOnDevice => 'Procesado en este dispositivo • nada se sube';

  @override
  String get p2iReady => 'Listo';

  @override
  String get p2iReplace => 'Cambiar archivo';

  @override
  String get p2iInspect => 'Vista rápida';

  @override
  String get p2iPngTitle => 'PNG (sin pérdida)';

  @override
  String get p2iResolutionSub => 'Nitidez y tamaño';

  @override
  String get p2iArchival => 'Archivo';

  @override
  String get p2iArchivalSub => 'Máximo detalle; archivos muy grandes';

  @override
  String get p2iFidelity => 'Calidad JPG';

  @override
  String get p2iSmaller => 'Archivos más ligeros';

  @override
  String get p2iSharper => 'Más nítido';

  @override
  String get p2iColor => 'Perfil de color';

  @override
  String get p2iGrayscale => 'Escala de grises';

  @override
  String get p2iZip => 'Empaquetar en un .zip';

  @override
  String get p2iZipSub => 'Un solo archivo en lugar de una imagen por página';

  @override
  String get p2iAssetsOnly => 'Extraer solo las imágenes';

  @override
  String get p2iAssetsOnlySub => 'Las fotos y logos del PDF, no las páginas';

  @override
  String p2iSelectAll(int count) {
    return 'Elegir todo ($count)';
  }

  @override
  String p2iSelectedN(int count) {
    return 'Páginas elegidas ($count)';
  }

  @override
  String p2iShowAll(int count) {
    return 'Mostrar las $count páginas';
  }

  @override
  String readingMinutesLeft(int minutes) {
    return 'quedan ~$minutes min';
  }

  @override
  String get readingCleanReflow => 'Texto adaptado';

  @override
  String get readingOriginalPage => 'Página original';

  @override
  String get readingMargins => 'Márgenes';

  @override
  String readingPg(int page, int total) {
    return 'Pág. $page / $total';
  }

  @override
  String get studyCrossQa => 'Preguntas cruzadas';

  @override
  String get studyComparative => 'Comparativo';

  @override
  String get studyExamQuiz => 'Examen';

  @override
  String get studyBundle => 'Paquete de estudio';

  @override
  String studyDocLabel(String label) {
    return 'Doc $label';
  }

  @override
  String studyIndexed(int percent) {
    return '$percent % texto';
  }

  @override
  String studyBundleReady(int count) {
    return 'Leído en este dispositivo: $count pasajes listos para citar';
  }

  @override
  String get zoomHint => 'Pellizca con dos dedos para ampliar';

  @override
  String get moreBelow => 'Más opciones abajo';

  @override
  String get savedOk => 'Guardado correctamente';

  @override
  String get viewFile => 'Ver archivo';

  @override
  String get unsavedTitle => 'Cambios sin guardar';

  @override
  String get unsavedBody => '¿Guardar los cambios antes de salir? Si los descartas, el documento original queda como estaba.';

  @override
  String get unsavedSave => 'Guardar y continuar';

  @override
  String get unsavedDiscard => 'Descartar cambios';

  @override
  String get searchRecent => 'Búsquedas recientes';

  @override
  String get searchClearHistory => 'Borrar historial';

  @override
  String searchRemoveItem(String item) {
    return 'Quitar $item del historial';
  }

  @override
  String get vaultTitle => 'PDF NOVA Vault Sync';

  @override
  String get vaultOff => 'Desactivada';

  @override
  String get vaultUpToDate => 'Al día';

  @override
  String get vaultSyncing => 'Sincronizando…';

  @override
  String get vaultOffline => 'Sin conexión';

  @override
  String get vaultFailed => 'Error de sincronización';

  @override
  String get vaultRemoved => 'Quitado del almacén';

  @override
  String vaultLastSync(String time) {
    return 'Última sincronización $time';
  }

  @override
  String get vaultNever => 'Aún sin sincronizar';

  @override
  String vaultProgress(String done, String total) {
    return '$done de $total';
  }

  @override
  String vaultPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count cambios pendientes de subir', one: '1 cambio pendiente de subir');
    return '$_temp0';
  }

  @override
  String vaultConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documentos cambiaron en dos dispositivos: se conservan ambas versiones',
      one: '1 documento cambió en dos dispositivos: se conservan ambas versiones',
    );
    return '$_temp0';
  }

  @override
  String get vaultWhat1 => 'Mantiene iguales tus documentos, nombres, carpetas y etiquetas en todos tus teléfonos y tabletas.';

  @override
  String get vaultWhat2 => 'Todo se cifra en este dispositivo (AES-256-GCM) antes de subirse. El servidor solo guarda datos cifrados.';

  @override
  String get vaultWhat3 => 'Tu código del almacén es la llave: PDF NOVA no puede leer tus documentos ni recuperar un código perdido.';

  @override
  String get vaultDeviceName => 'Nombre de este dispositivo';

  @override
  String get vaultDeviceNameDefault => 'Mi teléfono';

  @override
  String get vaultCreate => 'Crear un almacén en este dispositivo';

  @override
  String get vaultConnect => 'Conectar a un almacén existente';

  @override
  String get vaultCodeLabel => 'Código del almacén';

  @override
  String get vaultCodeHint => 'Pega o escribe el código que aparece en tu otro dispositivo';

  @override
  String get vaultCodeInvalid => 'Este código está incompleto o tiene un error.';

  @override
  String get vaultCodeWrong => 'Ningún almacén coincide con este código.';

  @override
  String get vaultConnectAction => 'Conectar';

  @override
  String get vaultCodeTitle => 'Tu código del almacén';

  @override
  String get vaultCodeBody => 'Introduce este código en tu otro dispositivo para conectarlo. Guárdalo en un lugar seguro: quien lo tenga puede abrir tu almacén y no se puede recuperar si lo pierdes.';

  @override
  String get vaultCodeSaved => 'He guardado mi código';

  @override
  String get vaultCopyCode => 'Copiar código';

  @override
  String get vaultShowCode => 'Mostrar código del almacén';

  @override
  String get vaultSyncNow => 'Sincronizar ahora';

  @override
  String vaultUsage(int count, String size, String max) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count documentos', one: '1 documento');
    return '$_temp0 · $size de $max usados';
  }

  @override
  String get vaultDevices => 'Dispositivos';

  @override
  String get vaultThisDevice => 'Este dispositivo';

  @override
  String vaultLastSeen(String time) {
    return 'Visto $time';
  }

  @override
  String get vaultRemoveDevice => 'Quitar dispositivo';

  @override
  String vaultRemoveDeviceBody(String name) {
    return '$name deja de sincronizar. Sus documentos se quedan en él.';
  }

  @override
  String get vaultTurnOff => 'Desactivar en este dispositivo';

  @override
  String get vaultTurnOffBody => 'Este dispositivo sale del almacén. Tus documentos se quedan en este teléfono y en el almacén.';

  @override
  String get vaultDelete => 'Eliminar el almacén del servidor';

  @override
  String get vaultDeleteBody => 'Se borra todo lo guardado en el almacén y todos los dispositivos dejan de sincronizar. Los documentos de tus dispositivos se conservan.';

  @override
  String get vaultConflictNote => 'Un documento cambiado en dos dispositivos antes de sincronizarse se guarda dos veces: no se sobrescribe nada.';

  @override
  String get vaultNotAvailable => 'Vault Sync necesita el servidor de PDF NOVA, que esta versión no tiene.';

  @override
  String get vaultRemovedBody => 'Este dispositivo se quitó del almacén desde otro dispositivo. Vuelve a configurarlo para sincronizar.';

  @override
  String get vaultSetUpAgain => 'Configurar de nuevo';

  @override
  String get vaultErrorFull => 'El almacén está lleno.';

  @override
  String get vaultSetupTitle => 'Configurar Vault Sync';

  @override
  String get infoWhat => 'Qué hace';

  @override
  String get infoStatus => 'Estado actual';

  @override
  String get infoRequired => 'Qué se necesita';

  @override
  String get cloudAiWhat1 => 'Resúmenes, respuestas, traducción y ayuda para estudiar con la IA.';

  @override
  String get cloudAiWhat2 => 'Solo se envía el texto necesario, con tu permiso. No se guarda nada en el servidor.';

  @override
  String get cloudAiReady => 'Listo: el procesamiento en la nube está activado.';

  @override
  String get cloudAiOfflineOn => 'En pausa: el modo sin conexión está activado, no se envía nada.';

  @override
  String get cloudAiMissing => 'No disponible en esta versión: no hay servidor de PDF NOVA configurado.';

  @override
  String get cloudAiNeeds => 'Conexión a internet y el procesamiento en la nube activado (modo sin conexión desactivado).';

  @override
  String get toolCertSign => 'Firma con certificado';

  @override
  String get toolCertSignSub => 'Firma con tu certificado .p12 / .pfx';

  @override
  String certCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count certificados', one: '1 certificado', zero: 'Sin configurar');
    return '$_temp0';
  }

  @override
  String get certImport => 'Importar certificado (.p12 / .pfx)';

  @override
  String get certPassword => 'Contraseña del certificado';

  @override
  String get certPasswordWrong => 'Contraseña incorrecta, o este archivo no es un certificado.';

  @override
  String certIssuedTo(String name) {
    return 'Emitido a $name';
  }

  @override
  String certIssuedBy(String name) {
    return 'Emitido por $name';
  }

  @override
  String certValidRange(String from, String to) {
    return 'Válido del $from al $to';
  }

  @override
  String get certExpired => 'Caducado';

  @override
  String get certDelete => 'Eliminar certificado';

  @override
  String get certDeleteBody => 'El certificado se quita de PDF NOVA. Los PDF ya firmados conservan su firma.';

  @override
  String get certSignAction => 'Firmar con certificado';

  @override
  String get certReason => 'Motivo (opcional)';

  @override
  String get certLocation => 'Lugar (opcional)';

  @override
  String get certVisible => 'Mostrar un recuadro de firma en la última página';

  @override
  String get certChoose => 'Certificado';

  @override
  String certSignedBy(String name) {
    return 'Firmado digitalmente por $name';
  }

  @override
  String get certWhat1 => 'Demuestra quién firmó el PDF y si se cambió después (PAdES/CAdES, SHA-256).';

  @override
  String get certWhat2 => 'Es distinto de Firmar PDF, que coloca una imagen de tu firma en la página.';

  @override
  String get certNeeds => 'Un archivo de certificado (.p12 o .pfx) de tu organización o de una autoridad de certificación, y su contraseña. La contraseña se pide en cada firma y nunca se guarda.';

  @override
  String get certStoredHere => 'Los certificados importados se quedan en el almacenamiento privado de PDF NOVA en este dispositivo.';

  @override
  String get certNoneYet => 'Aún no hay certificados importados.';

  @override
  String get translateEngineDevice => 'Traducción en el dispositivo lista';

  @override
  String get translateStaysHere => 'Se queda en este teléfono';

  @override
  String translateModelReady(String language) {
    return '$language: modelo listo';
  }

  @override
  String translateModelMissing(String language) {
    return '$language: modelo no descargado (unos 30 MB)';
  }

  @override
  String get translateDownloadModels => 'Descargar modelos';

  @override
  String translateDownloading(String language) {
    return 'Descargando el modelo de $language…';
  }

  @override
  String get translateManageModels => 'Gestionar modelos de idioma';

  @override
  String get translateModelsBody => 'Cada modelo ocupa unos 30 MB. Los modelos descargados se reutilizan y funcionan sin internet. El inglés está integrado.';

  @override
  String get translateModelDownloaded => 'Descargado';

  @override
  String get translateModelNotDownloaded => 'No descargado';

  @override
  String get translateModelBuiltIn => 'Integrado';

  @override
  String get translateModelFailed => 'No se pudo descargar el modelo. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get translateSourceAuto => 'Detectar automáticamente';

  @override
  String get translateSourceLanguage => 'Idioma de origen';

  @override
  String get translateCloudOnly => 'Solo IA en la nube';

  @override
  String get translateNeedSource => 'Elige el idioma de origen: hay muy poco texto para detectarlo.';

  @override
  String translateDeviceProgress(int done, int total) {
    return 'Traduciendo en este teléfono… $done/$total';
  }

  @override
  String get readExportMp3 => 'Exportar como MP3';

  @override
  String get readExportTitle => 'Guardar como archivo de audio';

  @override
  String get readExportBody => 'Las páginas se leen con la voz y la velocidad elegidas y se guardan en un MP3 que se reproduce en cualquier sitio. Todo ocurre en este teléfono.';

  @override
  String get readExportThisPage => 'Esta página';

  @override
  String get readExportAll => 'Todas las páginas';

  @override
  String get readExportRange => 'Rango de páginas';

  @override
  String get readExportGenerate => 'Crear MP3';

  @override
  String readExportReading(int done, int total) {
    return 'Leyendo el texto… $done/$total';
  }

  @override
  String readExportProgress(int done, int total) {
    return 'Creando el audio… parte $done de $total';
  }

  @override
  String readExportReady(String duration, String size) {
    return 'MP3 listo · $duration · $size';
  }

  @override
  String get readExportSave => 'Guardar MP3';

  @override
  String get readExportNoText => 'Estas páginas no tienen texto legible.';

  @override
  String get readExportFailed => 'No se pudo crear el audio con el motor de voz de este teléfono.';

  @override
  String get readPreviewPlay => 'Reproducir vista previa';

  @override
  String get readPreviewPause => 'Pausar vista previa';

  @override
  String get readingFontFamily => 'Tipo de letra';

  @override
  String get readingDyslexic => 'Dislexia';

  @override
  String get readingSize => 'Tamaño';

  @override
  String get readingLeading => 'Interlineado';

  @override
  String readingMinShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get readingNotes => 'Notas';

  @override
  String readingNoteFor(int page) {
    return 'Nota de la página $page';
  }

  @override
  String get readingNoteHint => 'Escribe una nota…';

  @override
  String get readingNoNotes => 'Aún no hay notas. Cada nota se guarda con su página.';

  @override
  String get readingSaveNote => 'Guardar nota';

  @override
  String get readingToc => 'Índice';

  @override
  String get readingNightToggle => 'Lectura nocturna';

  @override
  String get readingBackToReading => 'Volver al modo lectura';

  @override
  String get readExportNote => 'Generar el audio puede tardar alrededor de un minuto en documentos largos.';

  @override
  String readExportSections(int done, int total) {
    return 'Generando audio… $done / $total secciones';
  }

  @override
  String readExportEtaSec(int seconds) {
    return 'Tiempo estimado: ~$seconds s';
  }

  @override
  String readExportEtaMin(int minutes) {
    return 'Tiempo estimado: ~$minutes min';
  }

  @override
  String get readVoiceAuto => 'Sistema (auto)';

  @override
  String get readVoiceFemale => 'Femenina';

  @override
  String get readVoiceMale => 'Masculina';

  @override
  String homeCtaTitle(int count) {
    return 'Descubre más de $count herramientas PDF';
  }

  @override
  String get homeCtaBody => 'Todo lo que necesitas para tus documentos: editar, convertir, firmar y más.';

  @override
  String get homeCtaExplore => 'Ver herramientas';

  @override
  String get homeCtaUpgrade => 'Pasar a Pro';

  @override
  String get scanQualityTitle => '¿Repetir esta página?';

  @override
  String get scanQualityBlurry => 'parece borrosa';

  @override
  String get scanQualityDark => 'demasiado oscura';

  @override
  String get scanQualityBright => 'demasiado clara';

  @override
  String get scanQualityCutOff => 'una esquina está cortada';

  @override
  String get scanQualityPerspective => 'ángulo muy pronunciado';

  @override
  String get scanQualityLowConfidence => 'esquinas inciertas';

  @override
  String get scanQualityBorder => 'el contorno puede incluir la mesa';

  @override
  String get scanAlignPage => 'Alinea la página';

  @override
  String editFontDetected(String family, String style, String size) {
    return 'Detectado: $family · $style · $size pt';
  }

  @override
  String get editFontRegular => 'Normal';

  @override
  String get editFontLight => 'Ligera';

  @override
  String get editFontThin => 'Fina';

  @override
  String get editFontExtraLight => 'Extrafina';

  @override
  String get editFontMedium => 'Media';

  @override
  String get editFontSemiBold => 'Seminegrita';

  @override
  String get editFontExtraBold => 'Extranegrita';

  @override
  String get editFontBlack => 'Negra';

  @override
  String editFontSameFamily(String family) {
    return 'Misma familia: $family (fuente completa)';
  }

  @override
  String get editFontOriginal => 'Fuente original';

  @override
  String editFontMetric(String family) {
    return 'Compatible en métrica: $family';
  }

  @override
  String editFontSubstitute(String family) {
    return 'Sustituta: $family (la más parecida)';
  }

  @override
  String get editFontFailed => 'Ninguna fuente disponible puede escribir este texto, así que se mantiene el original.';

  @override
  String get editTextLonger => 'Más largo que el original:';

  @override
  String get editFitSize => 'Ajustar';

  @override
  String get editFitExpand => 'Ampliar';

  @override
  String get editFitWrap => 'Ajustar líneas';

  @override
  String get editResetStyle => 'Restablecer original';

  @override
  String get accentCrimson => 'Rojo PDF NOVA';

  @override
  String get ocrEditNoTextTitle => 'No se detectó texto editable';

  @override
  String get ocrEditNoTextBody => 'Esta página parece un escaneo o una imagen. El OCR puede convertir sus palabras en líneas editables; el original queda debajo.';

  @override
  String get ocrEditAction => 'Hacer el texto editable con OCR';

  @override
  String get ocrEditRerun => 'Volver a ejecutar el OCR';

  @override
  String get ocrEditSheetTitle => 'Hacer el texto editable';

  @override
  String get ocrEditSheetBody => 'El texto se reconoce en este dispositivo. El escaneo queda debajo y nada cambia en tu archivo hasta que guardes.';

  @override
  String get ocrEditLanguage => 'Idioma';

  @override
  String get ocrEditPages => 'Páginas';

  @override
  String get ocrEditScopeCurrent => 'Página actual';

  @override
  String get ocrEditScopeSelected => 'Páginas seleccionadas';

  @override
  String get ocrEditScopeAll => 'Documento completo';

  @override
  String get ocrEditStart => 'Reconocer texto';

  @override
  String ocrEditProgress(int page, int total) {
    return 'Reconociendo texto · Página $page / $total';
  }

  @override
  String ocrEditDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count líneas ya son editables. Toca una para editarla.', one: '1 línea ya es editable. Tócala para editarla.');
    return '$_temp0';
  }

  @override
  String get ocrEditNone => 'No se encontró texto en estas páginas.';

  @override
  String get ocrEditCancelled => 'Reconocimiento cancelado. No se cambió nada.';

  @override
  String get ocrEditHint => 'Texto reconocido: toca una línea para editarla o arrástrala para moverla.';

  @override
  String get ocrEditRecognized => 'Reconocido con OCR · estilo estimado a partir del escaneo';

  @override
  String get ocrEditBody => 'El escaneo queda debajo: esta línea se cubre con un fondo como el papel y tu texto se escribe encima.';

  @override
  String get cloudConnecting => 'Conectando…';

  @override
  String cloudConnectedAs(String account) {
    return 'Conectado · $account';
  }

  @override
  String get cloudSyncing => 'Sincronizando…';

  @override
  String get cloudAuthExpired => 'Autenticación caducada';

  @override
  String get cloudReconnect => 'Reconectar';

  @override
  String get cloudFailed => 'Error de conexión';

  @override
  String get cloudOffline => 'Sin conexión';

  @override
  String get cloudDisconnect => 'Desconectar';

  @override
  String cloudDisconnectTitle(String drive) {
    return '¿Desconectar $drive?';
  }

  @override
  String get cloudDisconnectBody => 'PDF NOVA elimina su acceso a esta cuenta en este dispositivo. Los archivos que ya están en tu biblioteca se quedan.';

  @override
  String cloudDisconnected(String drive) {
    return '$drive desconectado';
  }

  @override
  String get cloudBrowse => 'Explorar';

  @override
  String get cloudUploadFromLibrary => 'Subir un archivo';

  @override
  String get cloudFromDrive => 'Desde la nube';

  @override
  String get cloudSaveTo => 'Guardar en la nube';

  @override
  String get cloudPickDrive => 'Elige un servicio';

  @override
  String get cloudNoDrives => 'Aún no hay ningún servicio en la nube conectado.';

  @override
  String cloudSearchHint(String drive) {
    return 'Buscar en $drive';
  }

  @override
  String get cloudSupportedOnly => 'Solo PDF, Office e imágenes';

  @override
  String get cloudEmptyFolder => 'No hay nada aquí';

  @override
  String get cloudEmptyFolderBody => 'Esta carpeta no tiene archivos que PDF NOVA pueda abrir.';

  @override
  String cloudDownloading(String name) {
    return 'Descargando $name';
  }

  @override
  String cloudUploading(String name) {
    return 'Subiendo $name';
  }

  @override
  String cloudImported(String name) {
    return '$name añadido a tu biblioteca';
  }

  @override
  String get cloudSaveHere => 'Guardar aquí';

  @override
  String get cloudPickLibrary => 'Abre una biblioteca de documentos para guardar en ella';

  @override
  String cloudSavedTo(String drive) {
    return 'Guardado en $drive';
  }

  @override
  String cloudConflictTitle(String name) {
    return '«$name» ya existe';
  }

  @override
  String get cloudConflictBody => 'Ya hay un archivo con este nombre en esta carpeta.';

  @override
  String get cloudKeepBoth => 'Conservar ambos';

  @override
  String get cloudReplace => 'Reemplazar';

  @override
  String get cloudRootFiles => 'Mis archivos';

  @override
  String get cloudRootSites => 'Sitios';

  @override
  String get cloudLoadMore => 'Cargar más';

  @override
  String get cloudCancelled => 'Cancelado. No se cambió nada.';

  @override
  String get cloudErrAuth => 'Tu sesión caducó. Vuelve a conectar para continuar.';

  @override
  String get cloudErrOffline => 'Estás sin conexión o el modo sin conexión está activado. No se envió nada.';

  @override
  String get cloudErrRate => 'El servicio está ocupado. Inténtalo de nuevo en un momento.';

  @override
  String get cloudErrNotFound => 'Este elemento ya no existe en la nube.';

  @override
  String get cloudErrScope => 'PDF NOVA no tiene permiso para esto. Vuelve a conectar y permite el acceso.';

  @override
  String get cloudErrUnknown => 'Algo salió mal con la nube. Inténtalo de nuevo.';

  @override
  String get accountTitle => 'Cuenta de PDF NOVA';

  @override
  String get accountOptionalBody => 'Opcional. Todas las herramientas locales funcionan sin cuenta. Inicia sesión para conservar Pro y tus preferencias en tus dispositivos.';

  @override
  String get accountSignIn => 'Iniciar sesión';

  @override
  String get accountCreate => 'Crear cuenta';

  @override
  String get accountContinueWithout => 'Continuar sin cuenta';

  @override
  String get accountConfigRequired => 'Configuración necesaria';

  @override
  String get accountConfigRequiredBody => 'Las cuentas no están configuradas en esta versión de PDF NOVA. Todas las herramientas locales siguen funcionando sin cuenta.';

  @override
  String get accountProfile => 'Perfil';

  @override
  String get accountEmailUnverified => 'Correo no verificado';

  @override
  String get accountResendVerification => 'Reenviar correo de verificación';

  @override
  String get accountVerificationSent => 'Correo de verificación enviado';

  @override
  String get accountSubscription => 'Suscripción';

  @override
  String get accountPlanPro => 'PDF NOVA Pro';

  @override
  String get accountPlanFree => 'Plan gratuito';

  @override
  String get accountProFromAccount => 'Pro restaurado desde tu cuenta';

  @override
  String get accountManage => 'Gestionar';

  @override
  String get accountCloudDrives => 'Nubes conectadas';

  @override
  String get accountSync => 'Sincronización';

  @override
  String get accountSyncBody => 'Vault Sync cifrado de extremo a extremo';

  @override
  String get accountSecurity => 'Seguridad';

  @override
  String get accountSignOut => 'Cerrar sesión';

  @override
  String get accountSignedOut => 'Sesión cerrada. Las herramientas locales siguen funcionando.';

  @override
  String get accountEmail => 'Correo electrónico';

  @override
  String get accountPassword => 'Contraseña';

  @override
  String get accountName => 'Nombre (opcional)';

  @override
  String get accountShowPassword => 'Mostrar contraseña';

  @override
  String get accountForgotPassword => '¿Olvidaste la contraseña?';

  @override
  String accountResetSent(String email) {
    return 'Si existe una cuenta para $email, te llegará un enlace para restablecerla.';
  }

  @override
  String get accountOr => 'o';

  @override
  String get accountContinueGoogle => 'Continuar con Google';

  @override
  String get accountContinueMicrosoft => 'Continuar con Microsoft';

  @override
  String get accountNoAccount => '¿Aún sin cuenta? Crea una';

  @override
  String get accountHaveAccount => '¿Ya tienes cuenta? Inicia sesión';

  @override
  String get accountCreated => 'Cuenta creada. Revisa tu bandeja de entrada para verificar tu correo.';

  @override
  String get accountPasswordRule => 'Al menos 8 caracteres';

  @override
  String get accountEmailInvalidField => 'Introduce un correo válido';

  @override
  String get accountErrWrongPassword => 'Correo o contraseña incorrectos.';

  @override
  String get accountErrEmailInUse => 'Ya existe una cuenta con este correo.';

  @override
  String get accountErrWeakPassword => 'Esta contraseña es demasiado débil. Usa al menos 8 caracteres.';

  @override
  String get accountErrInvalidEmail => 'Esta dirección de correo no es válida.';

  @override
  String get accountErrNetwork => 'Sin conexión. Revisa tu red e inténtalo de nuevo.';

  @override
  String get accountErrCancelled => 'Inicio de sesión cancelado.';

  @override
  String get accountErrExpired => 'Autenticación caducada. Vuelve a iniciar sesión para continuar.';

  @override
  String get accountErrNotEnabled => 'No está habilitado para esta app.';

  @override
  String get accountErrDifferentProvider => 'Este correo ya usa otro método de inicio de sesión. Inicia sesión primero con ese.';

  @override
  String get accountErrTooMany => 'Demasiados intentos. Inténtalo más tarde.';

  @override
  String get accountErrUnknown => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get accountChangePassword => 'Cambiar contraseña';

  @override
  String get accountChangePasswordBody => 'También cierra la sesión en tus otros dispositivos.';

  @override
  String get accountCurrentPassword => 'Contraseña actual';

  @override
  String get accountNewPassword => 'Nueva contraseña';

  @override
  String get accountPasswordChanged => 'Contraseña cambiada';

  @override
  String get accountSendReset => 'Enviar correo para restablecer la contraseña';

  @override
  String get accountDelete => 'Eliminar cuenta';

  @override
  String get accountDeleteBody => 'Elimina tu cuenta de PDF NOVA y los ajustes sincronizados. Se conservan los archivos de este dispositivo y tus compras de Play.';

  @override
  String get accountDeleteReauth => 'Se te pedirá que vuelvas a iniciar sesión para confirmar.';

  @override
  String get accountDeleted => 'Cuenta eliminada';

  @override
  String get accountSigningIn => 'Iniciando sesión…';

  @override
  String get accountServerUnreachable => 'No se pudo conectar con el servidor de PDF NOVA. Tu cuenta sigue funcionando en este dispositivo.';

  @override
  String get accountSignInRequired => 'Inicia sesión para usar esto.';

  @override
  String get vaultSignedOut => 'Inicio de sesión necesario';

  @override
  String get vaultSignInTitle => 'Inicia sesión para usar Vault Sync';

  @override
  String get vaultSignInBody =>
      'Vault Sync funciona con tu cuenta de PDF NOVA. Los documentos se cifran en este dispositivo antes de subirlos, y los archivos de este dispositivo se quedan donde están.';

  @override
  String get vaultWrongAccount => 'Este almacén pertenece a otra cuenta de PDF NOVA. Inicia sesión con esa cuenta o desactiva Vault Sync en este dispositivo.';

  @override
  String get vaultLimitReached => 'Esta cuenta ya tiene 3 almacenes. Elimina uno desde un dispositivo que lo use y vuelve a intentarlo.';

  @override
  String get vaultPausedOffline => 'El modo sin conexión está activado: Vault Sync está en pausa y tus cambios esperan en este dispositivo.';

  @override
  String get accountEditName => 'Editar nombre';

  @override
  String get accountNameSaved => 'Nombre actualizado';

  @override
  String get accountDeleteLocal => 'En este dispositivo, Vault Sync se desactiva y las unidades en la nube conectadas se desconectan. Tus documentos se quedan en este dispositivo.';

  @override
  String get cloudErrTimeout => 'La unidad no respondió a tiempo. Comprueba tu conexión y vuelve a intentarlo.';

  @override
  String get editLongPressMore => 'Mantén pulsado para seleccionar más';

  @override
  String get toolStalled => 'Tardaba demasiado y se detuvo. Tu archivo original no ha cambiado. Inténtalo de nuevo o con menos páginas.';

  @override
  String get scanPartlySearchableTitle => 'Algunas páginas no permiten búsquedas';

  @override
  String scanOcrPartly(String pages) {
    return 'No se pudo comprobar el texto leído en la página $pages (por ejemplo, escritura a mano), así que no se añadió. Las demás páginas permiten búsquedas.';
  }

  @override
  String get accountCheckVerification => 'Actualizar el estado de verificación';

  @override
  String get accountStillUnverified => 'Aún no verificado. Abre el enlace del correo y vuelve a intentarlo.';

  @override
  String get accountNowVerified => 'Correo verificado';

  @override
  String accountResendWait(int seconds) {
    return 'Podrás enviar otro correo en $seconds s';
  }

  @override
  String get accountContinueFacebook => 'Continuar con Facebook';

  @override
  String get accountContinueEmail => 'Continuar con correo electrónico';

  @override
  String get filesShowMore => 'Mostrar más';

  @override
  String redactAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count zonas', one: '1 zona');
    return '$_temp0';
  }

  @override
  String get redactHowTo => 'Arrastra para marcar contenido. Toca un cuadro para moverlo, redimensionarlo o eliminarlo.';

  @override
  String get redactConfirmTitle => '¿Eliminar de forma permanente el contenido marcado?';

  @override
  String get redactConfirmBody => 'No se puede deshacer una vez guardado el nuevo PDF.';

  @override
  String get redactConfirmAction => 'Censurar definitivamente';

  @override
  String get redactColor => 'Color de censura';

  @override
  String get redactConfirmApplyTitle => '¿Aplicar la censura?';

  @override
  String get redactConfirmMessage => 'La censura elimina de forma permanente el contenido seleccionado y no se puede deshacer después de guardar.';

  @override
  String get redactConfirmApply => 'Aplicar censura';

  @override
  String get signNotDigitalShort => 'Firma de imagen · sin certificado';

  @override
  String get signSaveToVault => 'Guardar en la bóveda';

  @override
  String get signAddDate => 'Añadir fecha';

  @override
  String get convertUploadPdf => 'Elegir / subir PDF';

  @override
  String get convertChooseWord => 'Elegir documento de Word';

  @override
  String get toolExcelToPdf => 'Excel a PDF';

  @override
  String get toolExcelToPdfSub => 'Hojas de cálculo a PDF en este teléfono';

  @override
  String get convertChooseExcel => 'Elegir hoja de Excel';

  @override
  String get docFocusEnter => 'Pantalla completa';

  @override
  String get docFocusExit => 'Salir de pantalla completa';

  @override
  String get aiAdsTitle => 'Desbloquear esta acción de IA';

  @override
  String get aiAdsBody => 'Plan gratuito: cada acción de IA se desbloquea tras dos anuncios cortos. PDF NOVA Pro: todas las herramientas de IA, sin anuncios.';

  @override
  String aiAdsStep(int current, int total) {
    return 'Anuncio $current de $total';
  }

  @override
  String get aiAdsWatch => 'Ver anuncio';

  @override
  String get aiAdsDismissedBody => 'El anuncio se cerró antes de terminar, así que no se envió nada a PDF NOVA AI. Lo que escribiste se conserva.';

  @override
  String get aiAdsUnavailableBody => 'No se pudo cargar ningún anuncio ahora, así que no se envió nada. Lo que escribiste se conserva. Inténtalo de nuevo o hazte Pro para usar la IA sin anuncios.';

  @override
  String get aiProOnlyTitle => 'Preguntar al PDF y el estudio con IA son Pro';

  @override
  String get aiProOnlyBody =>
      'PDF NOVA Pro incluye Preguntar al PDF y las herramientas de estudio con IA, sin anuncios. En el plan gratuito, las demás herramientas de IA (resúmenes, tareas, traducción) se desbloquean tras dos anuncios cortos.';

  @override
  String get proRowAiPro => 'Preguntar al PDF y estudio con IA';

  @override
  String get proCellAiAds => '2 anuncios c/u';

  @override
  String get settingsQuickBar => 'Notificación de acciones rápidas';

  @override
  String get settingsQuickBarSub => 'Escanea, edita, firma o pregunta a la IA';

  @override
  String get quickBarDenied => 'Permite las notificaciones de PDF NOVA para mostrar las acciones rápidas.';

  @override
  String scanObjectsFound(String objects) {
    return 'Sobre la página: $objects';
  }

  @override
  String scanObjectsRemoved(String objects) {
    return 'Quitado de la página: $objects';
  }

  @override
  String get scanObjectsRemove => 'Quitar';

  @override
  String get scanObjectFinger => 'Dedo';

  @override
  String get scanObjectPen => 'Bolígrafo';

  @override
  String get scanObjectClip => 'Clip';

  @override
  String get errProNotVerified => 'PDF NOVA no pudo confirmar tu plan Pro con Google Play. Comprueba tu conexión o restaura tu compra y vuelve a intentarlo.';

  @override
  String get premiumLapsedEnded => 'Tu plan Pro ha terminado (caducado, cancelado o reembolsado en Google Play). Tus documentos no se tocan; vuelven los anuncios y los límites.';

  @override
  String get premiumLapsedUnconfirmed => 'Pro está en pausa: Google Play no ha confirmado tu plan desde hace más de 14 días. Conéctate a internet y vuelve a abrir PDF NOVA, o restaura tu compra.';

  @override
  String get premiumAwaitingPayment => 'Pago pendiente: Pro empieza en cuanto Google Play lo confirme, aunque cierres la app.';

  @override
  String premiumOfflineGrace(String checked, String until) {
    return 'Última confirmación de Google Play el $checked. Sin conexión, Pro sigue activo hasta el $until.';
  }

  @override
  String get myDesigns => 'Mis diseños';

  @override
  String get myDesignsSub => 'Tu propio membrete o fondo (PDF, imagen o Word), usado como una plantilla';

  @override
  String get myDesignsImport => 'Importar diseño';

  @override
  String get myDesignsImported => 'Diseño añadido a Mis diseños';

  @override
  String get myDesignsEmpty => 'Aún no hay diseños';

  @override
  String get myDesignsEmptyBody =>
      'Importa un PDF, una imagen (PNG, JPEG) o un documento de Word. Se queda en este teléfono y se convierte en el fondo de nuevos documentos o en un membrete para tus PDF.';

  @override
  String get myDesignsProTitle => 'Mis diseños son Pro';

  @override
  String get myDesignsProBody => 'Con PDF NOVA Pro, importa tu propio membrete o fondo y úsalo como una plantilla integrada. Las plantillas gratuitas siguen disponibles.';

  @override
  String get myDesignsUseAs => 'Crear un documento con este diseño';

  @override
  String get myDesignsRenameTitle => 'Cambiar nombre del diseño';

  @override
  String get myDesignsNameHint => 'Nombre del diseño';

  @override
  String get myDesignsDeleteTitle => '¿Eliminar este diseño?';

  @override
  String myDesignsDeleteBody(String name) {
    return '«$name» se quitará de Mis diseños. Los documentos que ya creaste con él no cambian.';
  }

  @override
  String get letterheadMyDesignSub => 'Un diseño guardado en Mis diseños, colocado detrás de cada página';

  @override
  String get settingsCloudOffInOffline => 'Desactivado en modo sin conexión';

  @override
  String get settingsCertSignSub => 'Tus certificados .p12 / .pfx';

  @override
  String rewardOfferDocs(int count) {
    return 'Mira un anuncio para desbloquear $count operaciones de documentos más';
  }

  @override
  String rewardDocsUnlocked(int count) {
    return '$count operaciones de documentos desbloqueadas';
  }

  @override
  String get aiAdsUnlocked => 'Acceso a la IA desbloqueado';

  @override
  String get rewardOffline => 'Se necesita conexión a Internet para desbloquear esta operación.';

  @override
  String get rewardAdNotNow => 'No hay ningún anuncio disponible en este momento.';

  @override
  String get rewardVerifying => 'Aún estamos verificando tu anuncio. Vuelve a comprobarlo en un momento; no tendrás que verlo otra vez.';

  @override
  String get rewardCheckAgain => 'Comprobar de nuevo';

  @override
  String get rewardRejected => 'No se pudo verificar este anuncio, así que no se desbloqueó nada.';

  @override
  String get settingsSecAccount => 'Cuenta y plan';

  @override
  String get settingsSecAppearance => 'Apariencia';

  @override
  String get settingsSecDocuments => 'Documentos y visor';

  @override
  String get settingsSecScan => 'Escaneo y OCR';

  @override
  String get settingsSecStorage => 'Almacenamiento';

  @override
  String get settingsSecNotifications => 'Notificaciones y acciones rápidas';

  @override
  String get settingsSecAbout => 'Acerca de';

  @override
  String get settingsAccountOptionalSub => 'Opcional. Las herramientas locales no lo necesitan.';

  @override
  String get settingsManageAccount => 'Gestionar cuenta';

  @override
  String get settingsConnectedAccount => 'Cuenta conectada';

  @override
  String get settingsQuickBarBlocked => 'Las notificaciones están bloqueadas para PDF NOVA.';

  @override
  String get premiumRestoreFailed => 'No se pudieron restaurar las compras. Inténtalo de nuevo.';

  @override
  String get fontLibSearch => 'Buscar fuentes…';

  @override
  String get fontLibDocument => 'Fuentes del documento';

  @override
  String get fontLibRecent => 'Usadas recientemente';

  @override
  String get fontLibSans => 'Sans serif';

  @override
  String get fontLibSerif => 'Serif';

  @override
  String get fontLibMono => 'Monoespaciada';

  @override
  String get fontLibArabic => 'Árabe';

  @override
  String get fontLibDisplay => 'Decorativa / manuscrita';

  @override
  String get fontLibCustom => 'Personalizadas';

  @override
  String get fontLibImport => 'Importar fuente';

  @override
  String fontLibCompatible(String fonts) {
    return 'Compatible con $fonts (mismos anchos)';
  }

  @override
  String fontLibSimilar(String fonts) {
    return 'Similar a $fonts';
  }

  @override
  String get fontLibDownload => 'Se descarga al usarla por primera vez';

  @override
  String fontLibOffline(String family) {
    return '$family aún no se ha descargado y no hay conexión. Conéctate una vez para usarla; después seguirá disponible sin conexión.';
  }

  @override
  String fontLibIntegrity(String family) {
    return 'No se pudo verificar $family, así que no se ha usado. Inténtalo de nuevo.';
  }

  @override
  String fontLibImported(String family) {
    return 'Fuente añadida: $family';
  }

  @override
  String get fontLibImportTooLarge => 'Este archivo de fuente supera los 15 MB.';

  @override
  String get fontLibImportInvalid => 'Este archivo no es una fuente TTF u OTF válida.';

  @override
  String get fontLibImportCollection => 'Las colecciones de fuentes (.ttc) no son compatibles. Elige un solo archivo TTF u OTF.';

  @override
  String get fontLibImportRestricted => 'La licencia de esta fuente no permite incrustarla en documentos.';

  @override
  String get fontLibNoResults => 'No se encontraron fuentes';

  @override
  String get fontLibMedium => 'Media';

  @override
  String get fontLibSemiBold => 'Seminegrita';

  @override
  String get fontLibExtraBold => 'Extranegrita';

  @override
  String get bgIce => 'Azul hielo';

  @override
  String get bgIvory => 'Marfil cálido';

  @override
  String get bgBeige => 'Beige suave';

  @override
  String get bgSage => 'Salvia';

  @override
  String get bgGray => 'Gris claro';

  @override
  String get accentBurgundy => 'Burdeos';

  @override
  String get accentCoral => 'Coral';

  @override
  String get accentCyan => 'Cian';

  @override
  String get accentTeal => 'Verde azulado';

  @override
  String get accentAmber => 'Ámbar';

  @override
  String get accentGraphite => 'Grafito';

  @override
  String get colorMore => 'Más colores';

  @override
  String get colorCustom => 'Personalizado';

  @override
  String get colorHue => 'Tono';

  @override
  String get colorSaturation => 'Saturación';

  @override
  String get colorLightness => 'Luminosidad';

  @override
  String get scanUseGoogle => 'Cambiar al escáner de Google';

  @override
  String get scanSwitchingToGoogle => 'Objeto detectado · abriendo el escáner de Google';

  @override
  String get scanGoogleUnavailable => 'El escáner de Google no está disponible en este teléfono. Sigue escaneando con PDF NOVA.';

  @override
  String get translateLayoutOnSub => 'Una copia de este PDF con la traducción en lugar del texto: mismas fuentes, colores y posiciones. En este teléfono; las páginas escaneadas quedan como están.';

  @override
  String get translateLayoutNeeds => 'Para un PDF traducido en este teléfono: elige En el dispositivo y un rango de páginas o todo el documento.';

  @override
  String get translateLayoutNoText => 'Nada que traducir en su sitio: estas páginas son escaneos. Desactiva «Conservar el diseño exacto» para traducir su texto reconocido.';

  @override
  String translateLayoutScansKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count páginas escaneadas se mantienen igual', one: '1 página escaneada se mantiene igual');
    return '$_temp0';
  }

  @override
  String translateLayoutKeptOriginal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasajes no se pudieron escribir y quedan en el idioma original',
      one: '1 pasaje no se pudo escribir y queda en el idioma original',
    );
    return '$_temp0';
  }

  @override
  String get scanEraser => 'Borrador mágico';

  @override
  String get scanEraserHint => 'Pinta sobre un dedo, una mancha, un sello o escritura a mano: lo sustituye el papel de alrededor.';

  @override
  String get scanEraserBrush => 'Tamaño del pincel';

  @override
  String get scanEraserUndo => 'Deshacer';

  @override
  String get scanEraserClear => 'Borrar todo';

  @override
  String get scanEraserApply => 'Borrar';

  @override
  String get scanEraserNothing => 'Primero pinta sobre lo que quieres quitar.';

  @override
  String get translateOnDeviceAbout =>
      'Se traduce en este teléfono: no se envía nada y funciona sin conexión. Cada idioma necesita su modelo (unos 30 MB, se descarga una vez y se puede borrar en Gestionar modelos). Necesario para «Conservar el diseño exacto».';

  @override
  String get translateCloudAbout =>
      'El texto elegido se envía al servicio de IA de PDF NOVA, se traduce y se devuelve; no se guarda nada. Mejor para textos largos, legales o técnicos, con registros (legal, negocios, académico, técnico) y bloqueo de glosario. Necesita conexión a Internet.';
}
