# HTML Viewer для iPhone (iOS 16+)

## Как получить приложение без Mac
1. Создайте репозиторий на github.com.
2. Загрузите в него всё из этой папки. Важно: папка `.github` тоже должна попасть.
   Если она не загрузилась, нажмите Add file → Create new file, назовите файл
   `.github/workflows/build.yml` и вставьте его содержимое.
3. Откройте вкладку Actions → Build IPA → дождитесь зелёной галочки.
4. Внизу страницы запуска скачайте `HTMLViewer-ipa` и распакуйте.
5. Установите `HTMLViewer.ipa` на iPhone через Sideloadly или AltStore (нужен компьютер и Apple ID).
   С бесплатным Apple ID подпись действует 7 дней, потом нужно обновить.

## Если есть Mac
`brew install xcodegen && xcodegen generate && open HTMLViewer.xcodeproj`,
выберите свою команду в Signing и нажмите Run.
