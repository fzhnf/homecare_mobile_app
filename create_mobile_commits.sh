#!/bin/bash
set -e

cd /home/fzhnf/Public/projectRepos/homecare/web/homecare_mobile_app

# Ensure we're on master branch
git checkout master

# Reset any staged changes from the latest branch commit
git reset HEAD

echo "=== Creating professional commits for mobile repository ==="

# 1. Core - Network & Utils
echo "1. Committing core network and utilities..."
git add lib/core/network/ lib/core/utils/
git commit -m "feat(core): update API client, endpoints, and add app logger" || echo "No core network/utils changes"

# 2. Core - Theme
echo "2. Committing theme updates..."
git add lib/core/theme/
git commit -m "feat(theme): update app theme, typography, and decorations" || echo "No theme changes"

# 3. Core - Widgets
echo "3. Committing widget updates..."
git add lib/core/widgets/
git commit -m "feat(widgets): enhance reusable widgets (badge, button, card, dialog, input, select, skeleton)" || echo "No widget changes"

# 4. Dashboard Feature
echo "4. Committing dashboard feature..."
git add lib/features/dashboard/
git commit -m "feat(dashboard): add dashboard data models, repository, and BLoC" || echo "No dashboard changes"

# 5. Registrasi Feature
echo "5. Committing registrasi feature..."
git add lib/features/registrasi/
git commit -m "feat(registrasi): update registrasi repository, BLoC, and UI pages" || echo "No registrasi changes"

# 6. Tagihan Feature
echo "6. Committing tagihan feature..."
git add lib/features/tagihan/
git commit -m "feat(tagihan): update tagihan repository, BLoC, and detail/list pages" || echo "No tagihan changes"

# 7. Laporan Feature
echo "7. Committing laporan feature..."
git add lib/features/laporan/
git commit -m "feat(laporan): add laporan feature with schedule and report pages" || echo "No laporan changes"

# 8. Pasien Feature (AI Analysis)
echo "8. Committing pasien feature..."
git add lib/features/pasien/
git commit -m "feat(pasien): add AI analysis feature for patient risk profiling" || echo "No pasien changes"

# 9. Tindakan Feature
echo "9. Committing tindakan feature..."
git add lib/features/tindakan/
git commit -m "feat(tindakan): add tindakan repository, BLoC, and edit/search pages" || echo "No tindakan changes"

# 10. Anamnesa Feature
echo "10. Committing anamnesa feature..."
git add lib/features/anamnesa/
git commit -m "feat(anamnesa): update anamnesa repository and view page" || echo "No anamnesa changes"

# 11. ICD Feature
echo "11. Committing ICD feature..."
git add lib/features/icd/
git commit -m "feat(icd): update ICD repository" || echo "No ICD changes"

# 12. Auth Feature
echo "12. Committing auth feature..."
git add lib/features/auth/
git commit -m "feat(auth): update auth repository" || echo "No auth changes"

# 13. Main app and configuration
echo "13. Committing main app and config..."
git add lib/main.dart pubspec.yaml pubspec.lock
git commit -m "chore(config): update dependencies and main app initialization" || echo "No config changes"

# 14. Platform-specific files
echo "14. Committing platform files..."
git add macos/ android/ ios/ linux/ windows/ web/ test/
git commit -m "chore(platform): update platform-specific configurations" || echo "No platform changes"

# 15. Commit any remaining changes
echo "15. Checking for remaining changes..."
if [[ -n $(git status --porcelain) ]]; then
    git add .
    git commit -m "chore: commit remaining miscellaneous changes"
    echo "Committed remaining changes"
else
    echo "No remaining changes"
fi

echo ""
echo "=== All mobile commits created successfully! ==="
echo ""
echo "Commit log:"
git log --oneline -15
