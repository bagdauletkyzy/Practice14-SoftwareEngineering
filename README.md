Students:
Bagdauletkyzy Akbota 24B030991
Razuan Togzhan 24B031966


https://github.com/bagdauletkyzy/Practice14-SoftwareEngineering/pull/3
# Smart Campus Room Availability Checker

AI-Driven Software Engineering — Practice #14. 

Live demo: https://smart-campus-room-av-1naw.bolt.host

## Стек
React 18 + TypeScript, Vite, Tailwind CSS, Vitest.

## Установка и запуск
```bash
npm install
npm run dev        # http://localhost:5173
```

## Проверки
```bash
npm test           # vitest run
npm run typecheck
npm run lint
npm run build
```

## Acceptance criteria
- AC1: start time is in the future
- AC2: duration > 0 and <= 120 minutes
- AC3: overlapping bookings are unavailable
- AC4: blocked room is unavailable
- AC5: result is clear; bookings remain unchanged
- AC6: invalid inputs show understandable feedback

## Workflow
Issue -> branch -> commit -> pull request -> review -> merge. Прямые push в `main` запрещены.
