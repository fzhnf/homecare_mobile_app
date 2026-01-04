/// API endpoint constants matching the Laravel API routes.
class ApiEndpoints {
  ApiEndpoints._();

  // ========================================
  // Authentication
  // ========================================
  static const String login = '/login';
  static const String logout = '/logout';
  static const String user = '/user';

  // ========================================
  // Dashboard
  // ========================================
  static const String dashboard = '/dashboard';

  // ========================================
  // Pasien (Patient)
  // ========================================
  static const String pasien = '/pasien';
  static const String pasienStore = '/pasien';
  static String pasienDetail(int id) => '/pasien/$id';
  static String pasienUpdate(int id) => '/pasien/$id';
  static String pasienDelete(int id) => '/pasien/$id';
  static String pasienAiAnalysis(int id) => '/pasien/$id/ai-analysis';

  // ========================================
  // Registrasi (Registration)
  // ========================================
  static const String registrasi = '/registrasi';
  static String registrasiDetail(int id) => '/registrasi/$id';

  // Nested resources under registrasi
  static String registrasiAnamnesa(int regId) => '/registrasi/$regId/anamnesa';
  static String registrasiAnamnesaCreate(int regId) =>
      '/registrasi/$regId/anamnesa/create';

  static String registrasiIcd(int regId) => '/registrasi/$regId/icd';
  static String registrasiIcdCreate(int regId) =>
      '/registrasi/$regId/icd/create';
  static String registrasiIcdEdit(int regId, int icdId) =>
      '/registrasi/$regId/icd/$icdId/edit';
  static String registrasiIcdUpdate(int regId, int icdId) =>
      '/registrasi/$regId/icd/$icdId';
  static String registrasiIcdDelete(int regId, int icdId) =>
      '/registrasi/$regId/icd/$icdId';

  static String registrasiTindakan(int regId) => '/registrasi/$regId/tindakan';
  static String registrasiTindakanCreate(int regId) =>
      '/registrasi/$regId/tindakan/create';
  static String registrasiTindakanEdit(int regId, int tindakanId) =>
      '/registrasi/$regId/tindakan/$tindakanId/edit';
  static String registrasiTindakanUpdate(int regId, int tindakanId) =>
      '/registrasi/$regId/tindakan/$tindakanId';
  static String registrasiTindakanDelete(int regId, int tindakanId) =>
      '/registrasi/$regId/tindakan/$tindakanId';

  static String registrasiTagihanCreate(int regId) =>
      '/registrasi/$regId/tagihan/create';
  static String registrasiTagihanStore(int regId) =>
      '/registrasi/$regId/tagihan';
  static String registrasiTagihanGenerate(int regId) =>
      '/registrasi/$regId/tagihan/generate';
  static String registrasiVerifyBilling(int regId) =>
      '/registrasi/$regId/verify-billing';
  static String registrasiUploadConsent(int regId) =>
      '/registrasi/$regId/upload-consent';

  // ========================================
  // Anamnesa (standalone)
  // ========================================
  static String anamnesaEdit(int id) => '/anamnesa/$id/edit';
  static String anamnesaUpdate(int id) => '/anamnesa/$id';
  static String anamnesaDelete(int id) => '/anamnesa/$id';

  // ========================================
  // Tagihan (Invoice)
  // ========================================
  static const String tagihan = '/tagihan';
  static String tagihanDetail(int id) => '/tagihan/$id';
  static String tagihanEdit(int id) => '/tagihan/$id/edit';
  static String tagihanUpdate(int id) => '/tagihan/$id';
  static String tagihanDelete(int id) => '/tagihan/$id';
  static String tagihanDownloadPdf(int id) => '/tagihan/$id/download-pdf';
  static String tagihanMarkPaid(int id) => '/tagihan/$id/mark-paid';

  // ========================================
  // Laporan (Reports)
  // ========================================
  static const String laporanSchedule = '/laporan/schedule';
  static const String laporanReport = '/laporan/report';
}
