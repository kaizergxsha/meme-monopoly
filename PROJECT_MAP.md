# PROJECT_MAP — meme-monopoly

> **Инструкция для AI-ассистента:**
> Пользователь прислал эту карту проекта и описал задачу или баг.
> **Не пиши код и не предлагай исправления вслепую.** Сначала определи и назови **1–3 конкретных файла** (точные относительные пути от корня `meme-monopoly/`), которые пользователю нужно прислать тебе в чат для анализа и редактирования, и кратко объясни, почему нужны именно они.

---

## Кратко о проекте
- **Стек:** React 18 + TypeScript + Vite + Tailwind CSS (клиент); Node.js + Express + Socket.IO + SQLite `better-sqlite3` (сервер).
- **Точки входа:** `src/main.tsx` → `src/App.tsx` (клиент), `server/index.ts` (сервер).

---

## Быстрая маршрутизация: Задача → Какой файл прислать

| Что нужно сделать / починить | Какой файл (или файлы) прислать |
| :--- | :--- |
| Типы комнат, игроков, клеток, Socket.IO событий | `shared/types.ts` |
| Правила игры, стартовые деньги, аренда, таймеры, лимиты кредитов | `shared/rules.ts` |
| Названия клеток поля, цены, сетка аренды, сектора | `shared/boardData.ts` |
| Тексты карточек «Шанс/Казна», мемные цитаты, список таунтов | `shared/memeContent.ts` |
| Главная серверная логика хода, покупок, тюрьмы, джекпота, банкротства | `server/gameEngine.ts` |
| Логика аукционов за недвижимость | `server/engine/auctionHandlers.ts` |
| Торговля/трейды между игроками | `server/engine/tradeHandlers.ts` |
| Голосование за кик игрока | `server/engine/kickVoteHandlers.ts` |
| Поведение и решения ботов | `server/botAi.ts` |
| База данных SQLite, профили, статистика, история матчей, скины | `server/db.ts` |
| Express HTTP API маршруты и Socket.IO сервер | `server/index.ts` |
| Дефолтные кастомные карточки шанса | `server/data/customCards.json` |
| Подключение к сокету на клиенте, методы действий игрока | `src/hooks/useGameSocket.ts` |
| Корневой экран, переключение лобби/игры, общие модалки, кокпит-режим | `src/App.tsx` (и `src/hooks/useCockpitMode.ts`) |
| Отрисовка 40 клеток доски, филиалы, залог, ховер-инфо | `src/components/BoardGrid.tsx` |
| Анимация перемещения фишек по полю | `src/components/BoardTokensLayer.tsx` |
| Арт и векторные логотипы клеток | `src/components/CellArtwork.tsx` |
| Центр доски: бросок кубиков, шанс, аукцион, джекпот, кнопки хода | `src/components/CenterStage.tsx`, `src/components/center/CenterDiceAndLogHelpers.tsx` |
| Боковая панель игроков (балансы, монополии, кнопки трейда/кика) | `src/components/PlayersSidebar.tsx` |
| Лобби, создание/поиск комнат, настройки партии | `src/components/LobbyView.tsx` |
| Модальные окна (трейд, залог/филиалы, правила, подтверждения) | `src/components/Modals.tsx` |
| Профиль игрока, статистика, редактор кастомных карточек, скины | `src/components/ProfileModal.tsx` |
| Звуки транзакций, кубиков и голосовые таунты | `src/utils/soundEngine.ts` |
| Глобальные CSS-стили, Tailwind, анимации, неоновые эффекты | `src/index.css` |
| Сквозные автотесты партий | `tests/qa_verify.ts` |
| Сборка, зависимости, прокси Vite, деплой (Render/Railway/Docker) | `package.json`, `vite.config.ts`, `render.yaml`, `railway.json`, `Dockerfile` |

---

## Полный реестр файлов проекта

### 1. Общая логика (`shared/`)
- **`shared/types.ts`** (~398 строк) — интерфейсы `Player`, `BoardCell`, `GameRoom`, `TradeOffer`, `AuctionState`, `ChanceCard`, события `SocketEvents`.
- **`shared/rules.ts`** (~380 строк) — константы (`START_MONEY`, `PASS_GO_REWARD`, `JAIL_FINE`, `TIMEOUTS`) и формулы (`calculateRent()`, стоимость филиалов, залог/выкуп).
- **`shared/boardData.ts`** (~827 строк) — массив `BOARD_CELLS` (40 клеток поля, цены, аренда, цвета, координаты).
- **`shared/memeContent.ts`** (~748 строк) — карточки «Шанс»/«Казна», мемные реплики, штрафы/награды, список таунтов.

### 2. Бэкенд (`server/`)
- **`server/index.ts`** (~537 строк) — Express HTTP API (`/api/stats`, `/api/profile`, `/api/leaderboard`, `/api/match-history`, `/api/export-sqlite`) + Socket.IO сервер.
- **`server/db.ts`** (~870 строк) — SQLite (`better-sqlite3`, WAL): схема БД, профили, статистика, история матчей, кастомные карточки, скины кубиков.
- **`server/gameEngine.ts`** (~2939 строк) — ядро `GameManager`: комнаты, ходы, броски, аренда, филиалы, залог, порталы, джекпот, кредиты, банкротство, таймеры.
- **`server/botAi.ts`** (~197 строк) — ИИ ботов (`handleBotTurn`, покупка, ставки на аукционе, трейды).
- **`server/engine/engineUtils.ts`** (~109 строк) — тип `ServerRoom`, `FULL_CHANCE_POOL`, генерация ID, перемешивание, бросок кубиков.
- **`server/engine/auctionHandlers.ts`** (~283 строки) — `buyProperty`, `declineProperty`, `placeAuctionBid`, `foldAuctionBid`, `finalizeAuction`.
- **`server/engine/tradeHandlers.ts`** (~213 строк) — `proposeTrade`, `respondTrade`, `cancelTrade`.
- **`server/engine/kickVoteHandlers.ts`** (~112 строк) — `startKickVote`, `castKickVote`, `resolveKickVote`.
- **`server/data/customCards.json`** (~22 строки) — пресеты пользовательских карточек шанса.

### 3. Фронтенд (`src/`)
- **`src/main.tsx`** (~9 строк) — точка входа React 18.
- **`src/App.tsx`** (~697 строк) — корневой компонент (переключение `LobbyView` и игры, модалки, панель звука, кокпит-режим).
- **`src/index.css`** (~714 строк) — Tailwind директивы, анимации, темы, стили сетки и фишек.
- **`src/hooks/useGameSocket.ts`** (~632 строки) — WebSocket-синхронизация с сервером и экшены игрока.
- **`src/hooks/useCockpitMode.ts`** (~56 строк) — адаптивный компактный режим интерфейса (Cockpit Mode).
- **`src/utils/soundEngine.ts`** (~621 строка) — Web Audio API движок звуков и голосовых таунтов.
- **`src/components/BoardGrid.tsx`** (~1657 строк) — 40 клеток поля, филиалы, залог, подсветка и инфо о клетке.
- **`src/components/BoardTokensLayer.tsx`** (~676 строк) — фишки игроков с анимацией перемещения.
- **`src/components/CellArtwork.tsx`** (~1799 строк) — визуальный арт и логотипы клеток.
- **`src/components/CenterStage.tsx`** (~1838 строк) — центр поля: кубики, действия, шанс, аукцион, джекпот, завершение хода.
- **`src/components/center/CenterDiceAndLogHelpers.tsx`** (~353 строки) — `M1DieBox`, `SpeedDieBox`, дуэльные плашки, форматирование лога.
- **`src/components/PlayersSidebar.tsx`** (~800 строк) — список игроков, балансы, капитал, монополии, кнопки трейда/кика.
- **`src/components/LobbyView.tsx`** (~1004 строки) — экран лобби, комнаты, настройки партии, выбор аватара.
- **`src/components/Modals.tsx`** (~611 строк) — модалки трейда, залогов/филиалов, правил, подтверждений.
- **`src/components/ProfileModal.tsx`** (~684 строки) — профиль, статистика, редактор кастомных карточек, скины.
- **`src/components/AvatarCreatorModal.tsx`** (~383 строки) — конструктор аватаров.
- **`src/components/CardIllustration.tsx`** (~656 строк) — иллюстрации карточек «Шанс» / «Фортуна».
- **`src/components/BankruptcyOverlay.tsx`** (~150 строк) — оверлей банкротства.
- **`src/components/ChatAndLog.tsx`** (~123 строки) — чат с быстрыми таунтами и лог матча.
- **`src/components/DiceSkinPreview.tsx`** (~163 строки) — превью скинов кубиков.
- **`src/components/PlayerAvatar.tsx`** (~41 строка) — компонент аватара.
- **`src/components/AppleEmoji.tsx`** (~136 строк) — кроссплатформенный рендерер эмодзи.

### 4. Тесты, ассеты и конфиги
- **`tests/qa_verify.ts`** (~1979 строк) — сквозной QA-тест симуляции партии с ботами через сокеты.
- **`public/art/`** — графика угловых и спец-клеток (`corner_start.png`, `corner_police.png`, `corner_tck.png`, `corner_uchebka.png`, `ind_delivery.png`).
- **`public/sounds/`** — звуковые эффекты (`gain.mp3`, `spend.mp3`) и голосовые мемные таунты (`taunt_*.mp3`).
- **`index.html`**, **`package.json`**, **`tsconfig.json`**, **`vite.config.ts`** — базовые конфиги сборки и проксирования на порт 3001.
- **`Dockerfile`**, **`.dockerignore`**, **`render.yaml`**, **`railway.json`** — конфиги деплоя в облако.
- **`start-server.bat`**, **`start-server.ps1`** — локальный запуск сборки + сервера.
- **`README.md`**, **`DESIGN.md`** — документация и дизайн-система.
