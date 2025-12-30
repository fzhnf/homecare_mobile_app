# HomeCare Mobile App Development Goals

## 🎯 Primary Objective
Create a Flutter mobile application that mirrors the look, feel, and functionality of the HomeCare web application. The mobile app should provide a seamless, consistent experience with the web version while leveraging native mobile capabilities.

---

## 📋 Overview

This document serves as the comprehensive AI prompt and development guide for building the HomeCare mobile application. The goal is to achieve **visual and functional parity** with the web application built using Laravel + Inertia.js + React + TailwindCSS + shadcn/ui.

### Context
- **Web Stack**: Laravel (PHP) backend, Inertia.js, React frontend, TailwindCSS with shadcn/ui components
- **Mobile Stack**: Flutter with BLoC pattern, clean architecture
- **API**: RESTful API endpoints at `/api/v1/*`

---

## 🎨 Design System & Visual Language

### Color Palette (OKLCH → Hex Approximations)

The web uses OKLCH color space. Below are the translated colors for Flutter:

#### Light Theme
```dart
class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF2563EB);           // Deep blue (#0C528D used in some components)
  static const Color primaryForeground = Color(0xFFFFFFFF); // White
  
  // Secondary Colors (Accent Green)
  static const Color secondary = Color(0xFF8FCF3A);         // Lime green
  static const Color secondaryForeground = Color(0xFF000000);
  
  // Accent Colors
  static const Color accent = Color(0xFF7C9CD4);            // Light blue-gray
  static const Color accentForeground = Color(0xFF000000);
  
  // Semantic Colors
  static const Color destructive = Color(0xFFEF4444);       // Red for errors/delete
  static const Color destructiveForeground = Color(0xFFFFFFFF);
  
  // Background & Surface
  static const Color background = Color(0xFFF8FAFC);        // Very light blue-gray
  static const Color foreground = Color(0xFF1E293B);        // Dark slate
  static const Color card = Color(0xFFFFFFFF);              // Pure white
  static const Color cardForeground = Color(0xFF1E293B);
  
  // Muted Colors
  static const Color muted = Color(0xFFE2E8F0);             // Light gray
  static const Color mutedForeground = Color(0xFF64748B);   // Medium gray
  
  // Border & Input
  static const Color border = Color(0xFFCBD5E1);            // Light border
  static const Color input = Color(0xFFCBD5E1);
  
  // Chart Colors
  static const Color chart1 = Color(0xFFE97A7A);            // Pinkish red
  static const Color chart2 = Color(0xFF7CC4D2);            // Cyan blue
  static const Color chart3 = Color(0xFFE8E85C);            // Yellow
  static const Color chart4 = Color(0xFFD97AB5);            // Pink purple
  static const Color chart5 = Color(0xFF6FCF90);            // Green
  
  // Status Colors (from web usage)
  static const Color statusPending = Color(0xFFFBBF24);     // Amber
  static const Color statusSuccess = Color(0xFF10B981);     // Emerald
  static const Color statusError = Color(0xFFEF4444);       // Red
  static const Color statusInfo = Color(0xFF3B82F6);        // Blue
  
  // Specific Brand Colors (used in web)
  static const Color hospitalBlue = Color(0xFF0C528D);      // Main brand blue
  static const Color hospitalGreen = Color(0xFF8FCF3A);     // Brand green
}
```

#### Dark Theme
```dart
class AppColorsDark {
  static const Color background = Color(0xFF1E1E2E);        // Dark blue-gray
  static const Color foreground = Color(0xFFE2E8F0);        // Light text
  static const Color card = Color(0xFF2D2D3D);              // Dark card
  static const Color cardForeground = Color(0xFFE2E8F0);
  static const Color primary = Color(0xFFD97AB5);           // Pink accent for dark
  static const Color primaryForeground = Color(0xFF000000);
  static const Color secondary = Color(0xFF6FCF90);         // Green in dark
  static const Color muted = Color(0xFF3D3D4D);
  static const Color mutedForeground = Color(0xFFA1A1AA);
  static const Color border = Color(0xFF3D3D4D);
}
```

### Typography
```dart
class AppTypography {
  // Primary Font: Montserrat (match web --font-sans)
  static const String fontFamily = 'Montserrat';
  
  // Font Weights
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  
  // Text Styles (matching web hierarchy)
  static TextStyle get h1 => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 30,
    fontWeight: bold,
    letterSpacing: -0.5,
  );
  
  static TextStyle get h2 => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: semiBold,
  );
  
  static TextStyle get h3 => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: semiBold,
  );
  
  static TextStyle get body => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: regular,
  );
  
  static TextStyle get bodySmall => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: regular,
  );
  
  static TextStyle get caption => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: medium,
    letterSpacing: 0.5,
  );
}
```

### Border Radius (matching web --radius)
```dart
class AppRadius {
  static const double sm = 4.0;   // --radius-sm: calc(0.5rem - 4px)
  static const double md = 6.0;   // --radius-md: calc(0.5rem - 2px)
  static const double lg = 8.0;   // --radius-lg: 0.5rem (base)
  static const double xl = 12.0;  // --radius-xl: calc(0.5rem + 4px)
  static const double xxl = 16.0; // For cards (rounded-2xl)
}
```

### Shadows (matching web shadow system)
```dart
class AppShadows {
  static const BoxShadow sm = BoxShadow(
    color: Color(0x1A000000),      // 10% black
    blurRadius: 3,
    offset: Offset(0, 1),
  );
  
  static const BoxShadow md = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 6,
    offset: Offset(0, 2),
  );
  
  static const BoxShadow lg = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 10,
    offset: Offset(0, 4),
  );
}
```

---

## 🏗️ Architecture Requirements

### Follow Clean Architecture
```
lib/
├── main.dart                    # Composition root
├── app.dart                     # MaterialApp widget
├── features/
│   ├── auth/
│   │   ├── presentation/        # UI, Blocs, Pages
│   │   │   ├── bloc/
│   │   │   ├── pages/
│   │   │   └── widgets/
│   │   ├── domain/              # Business logic, Models
│   │   │   ├── entities/
│   │   │   └── repositories/    # Interfaces
│   │   └── data/                # Data layer
│   │       ├── repositories/    # Implementations
│   │       ├── data_sources/
│   │       └── models/          # DTOs
│   ├── dashboard/
│   ├── pasien/
│   ├── registrasi/
│   ├── anamnesa/
│   ├── icd/
│   ├── tindakan/
│   ├── tagihan/
│   └── laporan/
├── core/
│   ├── widgets/                 # Shared widgets (AppButton, AppCard, etc.)
│   ├── theme/                   # Theme data
│   ├── utils/                   # Helpers
│   └── errors/                  # Error handling
└── l10n/                        # Localization files
```

### State Management: BLoC Pattern
- Use `flutter_bloc` for complex state
- Use `Cubit` for simpler state
- Follow event-driven architecture matching web's Inertia.js patterns

---

## 📱 Core Features (Matching Web)

### 1. Dashboard
**Web Reference**: `resources/js/pages/dashboard.tsx`

Features to implement:
- [ ] Stats cards (Total Pasien, Registrasi Hari Ini, Perlu Persetujuan, Perlu Dilengkapi, Siap Billing)
- [ ] Recent registrations list
- [ ] Registration trend chart (Area chart)
- [ ] Status distribution chart (Pie chart)
- [ ] Tagihan stats with chart
- [ ] Recent pending tagihan list
- [ ] Quick action navigation cards

UI Patterns:
- Card-based layout with subtle borders and shadows
- Stats cards with color-coded accent bars at bottom
- Icons in rounded containers with tinted backgrounds
- Gradient background cards for navigation links

### 2. Pasien (Patient Management)
**Web Reference**: `resources/js/pages/pasien/index.tsx`, `app/Http/Controllers/Web/PasienController.php`

Features:
- [ ] List all patients with search and filter
- [ ] Patient CRUD operations
- [ ] Filter by gender (L/P)
- [ ] Filter by registration period
- [ ] Statistics cards (Total, Baru, Laki-laki, Perempuan)
- [ ] Pagination support

Entity Fields:
```dart
class Pasien {
  final int id;
  final String mrn;           // Medical Record Number
  final String nama;
  final String? alamat;
  final String? telepon;
  final DateTime? tanggalLahir;
  final String? jenisKelamin; // 'L' or 'P'
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
```

### 3. Registrasi (Registration/Visit Management)
**Web Reference**: `resources/js/pages/registrasi/show.tsx`, `app/Http/Controllers/Api/V1/RegistrasiController.php`

Features:
- [ ] List all registrations with filters
- [ ] Create new registration
- [ ] View registration details
- [ ] Upload consent form (file_persetujuan)
- [ ] Manage anamnesa
- [ ] Manage ICD diagnoses
- [ ] Manage tindakan (procedures)
- [ ] Billing requirements checklist
- [ ] Generate/view tagihan

Entity Fields:
```dart
class Registrasi {
  final int id;
  final String noReg;
  final int pasienId;
  final DateTime tglJamReg;
  final String jenisKunjungan;
  final String? tipePasien;
  final String? penanggungNama;
  final String? penanggungNoPegawai;
  final String? penanggungAlamat;
  final String? penanggungTelepon;
  final String? penanggungId;
  final String? eselon;
  final String status;        // Enum: perlu_persetujuan, belum_diisi, belum_dibuat_tagihan, selesai, batal
  final String? filePersetujuan;
  
  // Relationships
  final Pasien? pasien;
  final Anamnesa? anamnesa;
  final List<Icd>? icd;
  final List<Tindakan>? tindakan;
  final Tagihan? tagihan;
}
```

Status Flow:
1. `perlu_persetujuan` → Need consent form upload
2. `belum_diisi` → Need to fill anamnesa, ICD, tindakan
3. `belum_dibuat_tagihan` → Ready for billing (all requirements met)
4. `selesai` → Billing generated
5. `batal` → Cancelled

### 4. Anamnesa (Medical History)
**Web Reference**: `resources/js/pages/anamnesa/`, `app/Http/Controllers/Api/V1/AnamnesaController.php`

Features:
- [ ] Create/edit anamnesa for a registration
- [ ] Vital signs input (tekanan darah, suhu, nadi, pernapasan)
- [ ] Physical measurements (berat badan, tinggi badan, IMT)
- [ ] Medical history and allergies
- [ ] Risk assessments
- [ ] Fall risk assessment
- [ ] Nutrition assessment

Fields include:
- keluhan, tekanan_darah, suhu, nadi, pernapasan
- berat_badan, tinggi_badan, imt, lingkar_kepala
- riwayat, riwayat_alergi
- pemeriksaan_fisik, rencana_dan_terapi
- resiko_jatuh, and many more...

### 5. ICD (Diagnosis Codes)
**Web Reference**: `app/Http/Controllers/Api/V1/IcdController.php`

Features:
- [ ] Search and add ICD codes to registration
- [ ] Mark primary ICD diagnosis
- [ ] Set case type (kasus)
- [ ] Remove ICD from registration

Entity:
```dart
class Icd {
  final int id;
  final String kode;
  final String nama;
  final String? katIcd;
  final bool isActive;
  final IcdPivot? pivot;  // For registrasi relationship
}

class IcdPivot {
  final bool isPrimary;
  final String? kasus;
}
```

### 6. Tindakan (Medical Procedures)
**Web Reference**: `app/Http/Controllers/Api/V1/TindakanController.php`

Features:
- [ ] Search and add tindakan to registration
- [ ] Set quantity, price, discount
- [ ] Add notes and operator name
- [ ] Mark as free (is_free)
- [ ] Remove tindakan from registration

Entity:
```dart
class Tindakan {
  final int id;
  final String tindakanId;
  final String kode;
  final String tindakanDesc;
  final double tarif;
  final bool isActive;
  final TindakanPivot? pivot;
}

class TindakanPivot {
  final int jumlah;
  final double hargaSatuan;
  final double diskon;
  final double? subtotal;
  final String petugasNama;
  final String? keterangan;
  final int? kunjunganKe;
  final bool? isFree;
  final DateTime? tanggalLayanan;
}
```

### 7. Tagihan (Invoice/Billing)
**Web Reference**: `resources/js/pages/tagihan/`, `app/Http/Controllers/Api/V1/TagihanController.php`

Features:
- [ ] List all invoices with search/filter
- [ ] View invoice details
- [ ] Mark as paid (tandai lunas)
- [ ] Print/preview PDF
- [ ] Invoice status management

Entity:
```dart
class Tagihan {
  final int id;
  final String noInvoice;
  final int registrasiId;
  final DateTime tanggalInvoice;
  final double totalBiaya;
  final double deposit;
  final double biayaYangHarusDibayar;
  final String statusPembayaran;  // belum_dicetak, belum_dibayar, sudah_dibayar
  final String? dicetakOleh;
  final DateTime? tanggalCetak;
  
  // Relationships
  final List<TagihanItem>? items;
  final Registrasi? registrasi;
}
```

### 8. Laporan (Reports)
**Web Reference**: `resources/js/pages/laporan/`

Features:
- [ ] Schedule report
- [ ] Filter by status
- [ ] Export functionality

---

## 🧩 UI Components (Matching shadcn/ui)

### Core Components to Build
Match the web's shadcn/ui component library:

#### 1. AppButton
```dart
// Variants: default, destructive, outline, secondary, ghost, link
// Sizes: default (h-9), sm (h-8), lg (h-10), icon
class AppButton extends StatelessWidget {
  final ButtonVariant variant;
  final ButtonSize size;
  final VoidCallback? onPressed;
  final Widget child;
  final bool isLoading;
  // ...
}
```

#### 2. AppCard
```dart
// Matching Card, CardHeader, CardTitle, CardDescription, CardContent, CardFooter
class AppCard extends StatelessWidget {
  final Widget? header;
  final Widget? title;
  final Widget? description;
  final Widget content;
  final Widget? footer;
  // Border radius: 16px (rounded-xl in web)
  // Padding: 24px (gap-6 in web)
}
```

#### 3. AppBadge
```dart
// Variants: default, secondary, destructive, outline
class AppBadge extends StatelessWidget {
  final BadgeVariant variant;
  final String label;
  final IconData? icon;
}
```

#### 4. AppInput
```dart
class AppInput extends StatelessWidget {
  final String? label;
  final String? placeholder;
  final String? errorText;
  final TextEditingController controller;
  final bool obscureText;
}
```

#### 5. AppSelect (Dropdown)
```dart
class AppSelect<T> extends StatelessWidget {
  final String? label;
  final T? value;
  final List<SelectItem<T>> items;
  final ValueChanged<T?> onChanged;
}
```

#### 6. AppDialog / AppBottomSheet
```dart
class AppDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final List<Widget>? actions;
}
```

#### 7. AppDataTable
```dart
class AppDataTable<T> extends StatelessWidget {
  final List<DataColumn> columns;
  final List<T> data;
  final DataRowBuilder<T> rowBuilder;
  final bool isLoading;
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChange;
}
```

#### 8. AppSkeleton
```dart
class AppSkeleton extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;
}
```

#### 9. Stats Card
```dart
// Match the web's stat card pattern:
// - Label at top (uppercase, small, muted)
// - Icon in tinted container (top right)
// - Large value number
// - Subtitle text
// - Colored accent bar at bottom
class StatsCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;
  final Color iconBackgroundColor;
}
```

---

## 🔌 API Integration

### Base API Structure
Match web's API controller structure:

```
/api/v1/pasien          - CRUD patients
/api/v1/registrasi      - CRUD registrations
/api/v1/registrasi/{id}/anamnesa
/api/v1/registrasi/{id}/icd
/api/v1/registrasi/{id}/tindakan
/api/v1/registrasi/{id}/tagihan/generate
/api/v1/tagihan         - CRUD invoices
/api/v1/icd             - Search ICD codes
/api/v1/tindakan        - Search procedures
/api/v1/dashboard       - Dashboard stats
/api/v1/laporan/*       - Reports
```

### API Service Structure
```dart
abstract class ApiService {
  // Pasien
  Future<PaginatedResponse<Pasien>> getPasien({
    String? search,
    String? gender,
    String? period,
    int page = 1,
  });
  Future<Pasien> createPasien(CreatePasienRequest request);
  Future<Pasien> updatePasien(int id, UpdatePasienRequest request);
  Future<void> deletePasien(int id);
  
  // Registrasi
  Future<PaginatedResponse<Registrasi>> getRegistrasi({
    String? search,
    String? status,
    String? period,
  });
  Future<RegistrasiDetail> getRegistrasiDetail(int id);
  Future<Registrasi> createRegistrasi(CreateRegistrasiRequest request);
  Future<Registrasi> updateRegistrasi(int id, UpdateRegistrasiRequest request);
  Future<void> verifyBilling(int registrasiId);
  Future<void> uploadConsent(int registrasiId, File file);
  
  // And so on for other entities...
}
```

---

## 🔄 State Patterns

### Loading States
Match web's loading patterns:
- Global loading overlay (during navigation)
- Local loading spinners in buttons
- Skeleton loading for lists/cards

### Error Handling
Match web's error handling:
- Toast/Snackbar notifications for success/error
- Form validation errors inline
- Error popups for critical errors

### Optimistic Updates
Where appropriate, update UI immediately and sync with server.

---

## 📲 Mobile-Specific Enhancements

While maintaining visual parity, add these mobile-specific features:

### 1. Navigation
- Bottom navigation bar for main sections
- Drawer/sidebar for additional options
- Pull-to-refresh on lists
- Infinite scroll or pagination

### 2. Gestures
- Swipe to delete (with confirmation)
- Long press for context menu
- Swipe between tabs

### 3. Native Features
- Camera integration for consent form upload
- File picker for documents
- Biometric authentication option
- Push notifications (future)

### 4. Offline Support (Future)
- Cache critical data locally
- Queue actions when offline
- Sync when online

---

## ✅ Success Criteria

### Visual Parity Checklist
- [ ] Color palette matches web exactly
- [ ] Typography (Montserrat font) matches web
- [ ] Border radius and shadows are consistent
- [ ] Cards and layouts feel identical
- [ ] Buttons and form inputs match
- [ ] Loading states match web patterns
- [ ] Error states match web patterns
- [ ] Status badges and colors match

### Functional Parity Checklist
- [ ] All CRUD operations work correctly
- [ ] Search and filter functionality matches
- [ ] Pagination works correctly
- [ ] Form validations match web
- [ ] Billing workflow matches web exactly
- [ ] All status transitions work correctly

### Code Quality Checklist
- [ ] Clean architecture followed
- [ ] BLoC pattern implemented correctly
- [ ] No global state or service locators
- [ ] Constructor injection used throughout
- [ ] Tests written for blocs and repositories
- [ ] Consistent code style

---

## 📚 Reference Files

### Key Web Files to Reference
- **Colors**: `resources/css/app.css` (lines 64-180)
- **Components**: `resources/js/components/ui/*`
- **Dashboard**: `resources/js/pages/dashboard.tsx`
- **Patient Page**: `resources/js/pages/pasien/index.tsx`
- **Registration Detail**: `resources/js/pages/registrasi/show.tsx`
- **Types**: `resources/js/types/index.ts`
- **API Controllers**: `app/Http/Controllers/Api/V1/*`
- **Models**: `app/Models/*`
- **Layout**: `resources/js/layouts/app-layout.tsx`

### AI_RULES.md
Always reference the existing `AI_RULES.md` file for Flutter-specific development guidelines, approved packages, and code patterns.

---

## 🚀 Development Priority

### Phase 1: Foundation
1. Set up project structure following clean architecture
2. Implement theme system with exact colors
3. Build core UI components (Button, Card, Input, etc.)
4. Set up API service layer

### Phase 2: Core Features
1. Authentication (if required)
2. Dashboard with stats
3. Patient management (CRUD)
4. Registration listing

### Phase 3: Registration Workflow
1. Registration detail view
2. Consent upload
3. Anamnesa management
4. ICD management
5. Tindakan management

### Phase 4: Billing
1. Billing requirements check
2. Generate tagihan
3. Tagihan list and detail
4. Payment status management

### Phase 5: Polish
1. Reports and exports
2. Offline support
3. Performance optimization
4. Final visual polish

---

## 📝 Notes

- Always test against the actual web application to ensure visual consistency
- Use Flutter DevTools to verify colors and spacing
- Consider using Golden tests for visual regression testing
- Document any intentional deviations from web design
- Maintain a mapping of web-to-mobile component equivalents
