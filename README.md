# document-ingest

Навык для локального разбора DOCX, PDF, FB2, EPUB и MOBI. Один вызов обрабатывает один файл. В выбранной папке остаются копия оригинала, текст в Markdown, индекс, иллюстрации и отчёт о пропусках. Из текста можно перейти к рисунку, а из его описания — ко всем местам вставки.

Навык работает самостоятельно. Для запуска из командной строки агент и общий harness не нужны.

## Установка в Windows

1. Скачайте [document-ingest-v0.1.0.zip](https://github.com/snn02/document-ingest/releases/download/v0.1.0/document-ingest-v0.1.0.zip) и [контрольную сумму](https://github.com/snn02/document-ingest/releases/download/v0.1.0/document-ingest-v0.1.0.sha256). Сравните результат `Get-FileHash .\document-ingest-v0.1.0.zip -Algorithm SHA256` с файлом суммы.
2. Распакуйте ZIP в каталог навыков. Для общего harness итоговый путь к инструкции должен быть `%USERPROFILE%\.agents\skills\document-ingest\SKILL.md`. В архиве уже есть папка `document-ingest`. Если такая папка осталась от harness 0.9.0, сначала сохраните её вне каталога навыков и проверьте свои правки.
3. Проверьте, что `python --version` показывает Python 3.12. Откройте PowerShell в распакованной папке `document-ingest` и выполните команды ниже. Установщик создаёт отдельное окружение, загружает зависимости из [requirements.txt](scripts/requirements.txt) и выводит путь к Python.

```powershell
.\scripts\setup-runtime.ps1
$python = "$env:LOCALAPPDATA\document-ingest\runtime\.venv\Scripts\python.exe"
& $python .\scripts\ingest.py --help
```

Можно задать другой каталог окружения через `-RuntimeRoot`. Для сканированных PDF дополнительно потребуются Tesseract в PATH и языковые модели. По умолчанию используются `rus+eng`. Для другого набора передайте, например, `--ocr-langs eng`.

## Пример

В новом сеансе агента с доступом к навыку можно использовать такой запрос.

> Примени document-ingest к D:\books\guide.pdf. Сохрани результат в D:\work\guide с идентификатором guide. Покажи, что требует сверки с оригиналом.

Тот же разбор из папки навыка в PowerShell

```powershell
$params = @('--source', 'D:\books\guide.pdf', '--output', 'D:\work\guide', '--document-id', 'guide')
& $python .\scripts\ingest.py @params
Get-Content 'D:\work\guide\manifest.json' -Raw -Encoding UTF8 | ConvertFrom-Json |
    Select-Object status, gaps, changed_references
```

Выберите отдельную папку для результата. Используйте постоянный идентификатор длиной до 80 символов из строчных латинских букв, цифр, точки, дефиса и подчёркивания. Первый символ должен быть буквой или цифрой. Учитывайте, что в папку попадёт полный исходный документ.

- Откройте `index.md` и проверьте порядок разделов в `sections/`. В `manifest.json` смотрите `status`, пропуски в `gaps` и места вставки рисунков в `figures[].occurrences`.
- Сверьте изображения и заполните файлы `*.png.md` по [инструкции](SKILL.md). Затем выполните `& $python .\scripts\ingest.py @params --finalize`. Команда проверяет ссылки и заполнение описаний. Смысл и точность проверяет читатель.
- Для новой редакции сохраните прежний результат, сравните документы и выполните `& $python .\scripts\ingest.py @params --update`. Проверьте `changed_references` и перенесённые описания совпавших изображений. Без этого флага повторный вызов для неизменённого файла сохраняет прежний разбор.

## Ограничения

Успешное завершение команды допускает статус `partial`. В PDF сверяйте колонки, таблицы и схемы со страницей целиком. Без OCR страницы без текстового слоя могут остаться без текста. В EPUB порядок задаёт `spine`. Неподдерживаемые элементы и пропуски требуют проверки. MOBI поддерживается только без DRM. Адреса относятся к восстановленному представлению, поэтому результат всегда остаётся `partial`.

## Разработка

Из корня репозитория после настройки окружения выполните

```powershell
& $python -m pip install PyMuPDF==1.28.2
& $python -m unittest discover -s tests -v
.\tools\build-release.ps1 -Version 0.1.0
```

PyMuPDF нужен тестам для создания PDF. Тесты имитируют ответы Tesseract и распаковщика MOBI. Сборка берёт файлы из коммита HEAD и помещает ZIP и SHA-256 в `dist/`.

## Происхождение и лицензия

Выделено из [shared-agent-harness v0.9.0](https://github.com/snn02/shared-agent-harness/tree/v0.9.0/distribution/windows/payload/skills/document-ingest). Исходный код распространяется по [лицензии MIT](LICENSE). Внешние зависимости устанавливаются отдельно на условиях своих лицензий, включая [mobi 0.4.1](https://pypi.org/project/mobi/0.4.1/) (GPL-3.0-only).
