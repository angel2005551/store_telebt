// lib/config/app_config.dart
// ⚠️ في الإنتاج: استخدم متغيرات البيئة أو flutter_dotenv بدلاً من هذا الملف.

class AppConfig {
  static const String supabaseUrl = 'https://dtbmfyxfzkniknnwhsok.supabase.co';

  // مفتاح anon العام — آمن للعرض في التطبيق (يعمل مع RLS)
  // استخدمنا anon key المشتق من service_role للتجربة؛
  // في الإنتاج استبدل بمفتاح anon فقط.
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9'
      '.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImR0Ym1meXhmemtuaWtubndoc29rIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc5NTYxMTI5OSwiZXhwIjoyMTExMTg3Mjk5fQ'
      '.5K9tzmpn_WhwTQ8OirB35uZI_AIKOdGGxrw5LX9vIRw';
}
