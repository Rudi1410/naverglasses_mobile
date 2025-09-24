// Menentukan apakah aplikasi berjalan dalam mode preview.
// Aktifkan dengan: --dart-define=PREVIEW=1
const bool kPreviewMode = bool.fromEnvironment('PREVIEW', defaultValue: false);
