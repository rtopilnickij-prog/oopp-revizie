# POZ – Revízie

Webová aplikácia na evidenciu pracovníkov, prostriedkov osobného zabezpečenia (POZ), revízií a vytváranie PDF protokolov.

## Štruktúra

- `index.html` – aplikácia (HTML, CSS, JavaScript).
- `logo.png` – logo v PDF protokole.
- `podpis.png` – historický obrazový podklad; podpis konkrétnej revízie sa ukladá v databáze.
- `supabase/migrations/` – SQL migrácie databázových zmien.

## Prevádzka

Aplikácia je statická webová stránka. Súbor `index.html` a obrázky musia byť publikované z rovnakého koreňového adresára. Vyžaduje internetové pripojenie na načítanie Supabase JS klienta a knižníc na tvorbu PDF.

Prihlásenie a dáta spravuje Supabase. V prehliadači sa používa iba publishable API key; prístup k údajom je chránený autentifikáciou a Row Level Security (RLS). Nikdy nevkladajte do klientského kódu secret ani service-role key.

## Databázové pravidlá

- Každý záznam patrí vlastníkovi účtu cez `owner_id`.
- RLS politiky obmedzujú čítanie a zápis na prihláseného vlastníka.
- Čísla protokolov prideľuje databázová funkcia `next_oopp_protocol_number(date) – zachovaný interný názov databázovej funkcie; prefix protokolu je POZ` s transakčným zámkom.
- Čísla protokolov sú jedinečné v rámci účtu.
- Výstroj a revízne položky sa nesmú duplicitne priradiť k jednej revízii.
- Väzby na pracovníkov, výstroj a revízie používajú ochranu pred kaskádovým vymazaním histórie.
- Výsledok položky je obmedzený na `VYHOVUJE`, `NEVYHOVUJE` alebo `NEOVERENÉ`.

## PDF protokoly

PDF obsahuje údaje revízora, číslo protokolu, dátumy revízie a nasledujúcej revízie, miesto, zoznam vybavenia, výsledky, poznámky a uložený podpis. Nevyhodnotené položky a nevyhovujúce výrobky sú v PDF osobitne zvýraznené.

## Zmeny databázy

Nové databázové zmeny ukladajte ako SQL súbory v `supabase/migrations/` a aplikujte ich cez Supabase CLI alebo migrácie v Supabase. Po migrácii overte schému, RLS politiky, cudzie kľúče a Supabase Database Linter.
