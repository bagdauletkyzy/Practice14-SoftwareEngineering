#!/usr/bin/env bash
# Practice #14 — Practice14-SoftwareEngineering
# Запускать в корне клона репозитория, куда скопированы файлы проекта Bolt
# (package.json, src/, vite.config.ts ...). Нужны git и Node.js.
#   bash run_practice.sh baseline   — автор, шаг 1
#   bash run_practice.sh feature    — автор, после создания Issue #1 и #2
#   bash run_practice.sh review     — автор, после комментариев ревьюера
set -euo pipefail
step="${1:-}"

case "$step" in
  baseline)
    test -f package.json || { echo "Нет package.json: сначала скопируйте сюда файлы проекта Bolt"; exit 1; }
    if git ls-files --others --exclude-standard | grep -q '^\.env'; then echo "СТОП: .env не игнорируется"; exit 1; fi
    npm ci
    npm test 2>&1 | tee baseline-tests.txt
    git add .
    git commit -m "chore: baseline Smart Campus checker (Bolt export)"
    git push origin main
    echo "BASELINE COMMIT: $(git rev-parse --short HEAD)"
    ;;
  feature)
    git checkout -b fix/duration-feedback
    node - <<'JS'
const fs = require('fs'); const p = 'src/utils.test.ts'; let s = fs.readFileSync(p, 'utf8');
const anchor = "  it('AC2: allows a booking of exactly 120 minutes'";
if (!s.includes(anchor)) { console.error('anchor not found in ' + p); process.exit(1); }
const test = `  it('AC2/AC6: 121-minute message tells the user how to fix it (Issue #2)', () => {
    const result = validateInterval(
      { start: 780, end: 901 },
      CURRENT_TIME,
      roomById('r5'),
      INITIAL_BOOKINGS,
    );
    expect(result.valid).toBe(false);
    expect(result.code).toBe('TOO_LONG');
    expect(result.reason).toContain('Your selected duration is 121 minutes');
    expect(result.reason).toContain('Choose an end time no later than 3:00 PM');
  });

`;
fs.writeFileSync(p, s.replace(anchor, test + anchor));
JS
    echo "=== новый тест ДО исправления (должен упасть):"
    npm test 2>&1 | tee before-fix-tests.txt || true
    git add src/utils.test.ts
    git commit -m "test: regression test for 121-minute validation message (#2)"
    node - <<'JS'
const fs = require('fs'); const p = 'src/utils.ts'; let s = fs.readFileSync(p, 'utf8');
const old = "Your selected duration is ${interval.end - interval.start} minutes.`,";
const neu = "Your selected duration is ${interval.end - interval.start} minutes. Choose an end time no later than ${minutesToLabel(interval.start + MAX_BOOKING_MINUTES)}.`,";
if (!s.includes(old)) { console.error('message not found in ' + p); process.exit(1); }
fs.writeFileSync(p, s.replace(old, neu));
JS
    git diff
    git commit -am "fix: actionable validation message for duration > 120 minutes (#1)"
    npm test 2>&1 | tee after-fix-tests.txt
    git push -u origin fix/duration-feedback
    echo "Теперь откройте PR на GitHub и назначьте ревьюера."
    ;;
  review)
    node - <<'JS'
const fs = require('fs'); const p = 'src/App.tsx'; let s = fs.readFileSync(p, 'utf8');
const old = 'exceeds the 120-minute limit</span>';
if (!s.includes(old)) { console.error('hint not found in ' + p); process.exit(1); }
fs.writeFileSync(p, s.replace(old, 'exceeds the {MAX_BOOKING_MINUTES}-minute limit</span>'));
JS
    git commit -am "refactor: use MAX_BOOKING_MINUTES in duration hint instead of hardcoded 120 (review)"
    npm test 2>&1 | tee final-tests.txt
    npm run typecheck && npm run build
    git push
    echo "PR обновлён. Ревьюер проверяет и мёржит на GitHub."
    ;;
  *) echo "usage: $0 baseline | feature | review"; exit 1;;
esac
