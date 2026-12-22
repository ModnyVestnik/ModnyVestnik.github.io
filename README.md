# Сертификаты «Модного вестника»

Страница для выпуска подарочных сертификатов к розыгрышам в Telegram-канале «Модный вестник»: https://modnyvestnik.github.io

- Три услуги: шопинг-сопровождение, ревизия гардероба, консультация.
- У каждого сертификата свой случайный код из 4 цифр и QR-код, который открывает проверку.
- Сертификат скачивается картинкой (4:5, для поста в Telegram) или PDF.
- «Реестр и проверка»: проверка кода, отметка «услуга оказана», список выданных сертификатов.
- Вход по почте (ссылка или код из письма). Реестр хранится в Supabase, доступ только у почт из списка `allowed_emails`.

## Настройка Supabase

1. SQL Editor → вставить `supabase-setup.sql`, подставить почты, Run.
2. Authentication → URL Configuration: Site URL `https://modnyvestnik.github.io`, в Redirect URLs добавить `https://modnyvestnik.github.io/**`.
3. Authentication → Emails → Magic Link: добавить в письмо строку `Код: {{ .Token }}`, чтобы можно было войти кодом.

В коде только публичный ключ (publishable). Секретный ключ сюда не кладётся.

## Файлы

- `index.html` — вся страница, без сборки. Внутри встроены qrcode-generator (MIT, Kazuhiko Arase) и petrovich (MIT) для склонения имён.
- `supabase.js` — @supabase/supabase-js 2.120.1 (MIT).
- `supabase-setup.sql` — таблицы и правила доступа.
