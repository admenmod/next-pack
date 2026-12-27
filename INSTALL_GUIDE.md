# Установка и обновление сборки Next Pack

- **Minecraft:** `1.20.1`
- **Загрузчик:** `Forge 47.3.39`
- **Установщик:** `packwiz-installer-bootstrap.jar` ([скачать последний релиз](https://github.com/packwiz/packwiz-installer-bootstrap/releases/latest))

---

## Вариант 1. Для обычных и старых лаунчеров (TLauncher, Legacy Launcher, официальный лаунчер и др.)

В этих лаунчерах нет автозапуска скриптов перед стартом игры, поэтому обновление запускается вручную перед входом.

### Windows (`update.bat`)
1. Установите в лаунчере версию **Minecraft 1.20.1 — Forge 47.3.39** (включите в настройках лаунчера отдельную папку для каждой версии, чтобы сборка не смешалась с другими модами).
2. Откройте корневую папку сборки (где лежат папки `mods`, `config` — если их ещё нет, один раз запустите чистый Forge и закройте игру).
3. Положите в эту папку файл **`packwiz-installer-bootstrap.jar`**.
4. Рядом создайте файл **`update.bat`** и вставьте в него:
   ```bat
   @echo off
   java -jar packwiz-installer-bootstrap.jar https://raw.githubusercontent.com/admenmod/next-pack/refs/heads/master/pack.toml
   pause
   ```
   *(Если система пишет, что `java` не найдена, замените `java` на полный путь в кавычках к `java.exe` от Java 17, которую использует ваш лаунчер).*
5. **Перед игрой (и каждый раз при выходе обновления)** запускайте **`update.bat`** двойным кликом, дождитесь сообщения *«Для продолжения нажмите любую клавишу...»*, закройте окно и запускайте игру.

### Linux / macOS (`update.sh`)
1. Положите **`packwiz-installer-bootstrap.jar`** в корневую папку сборки.
2. Создайте рядом файл **`update.sh`**:
   ```sh
   #!/bin/sh
   java -jar packwiz-installer-bootstrap.jar https://raw.githubusercontent.com/admenmod/next-pack/refs/heads/master/pack.toml
   ```
3. Выдайте права на выполнение (`chmod +x update.sh`) и запускайте перед стартом игры.

---

## Вариант 2. Для современных лаунчеров с автообновлением (Prism Launcher, MultiMC, PolyMC, ATLauncher)

Настраивается один раз — дальше при каждом нажатии кнопки «Играть» сборка сама проверяет и скачивает обновления.

1. Создайте новый профиль (инстанс) на **Minecraft 1.20.1** с загрузчиком **Forge 47.3.39**.
2. Откройте папку профиля (кнопка *«Открыть папку»* / *«Папка сборки»*, где лежат или появятся папки `mods`, `config`) и положите туда **`packwiz-installer-bootstrap.jar`**.
3. Откройте настройки профиля в лаунчере:
   - **Prism Launcher / MultiMC / PolyMC:** *Редактировать -> Настройки -> Пользовательские команды -> галочка «Пользовательские команды»*.
   - **ATLauncher:** *Edit Instance -> Settings -> Commands -> Pre-launch Command*.
4. В поле **«Команда перед запуском»** (Pre-launch command) вставьте:
   ```sh
   "$INST_JAVA" -jar packwiz-installer-bootstrap.jar https://raw.githubusercontent.com/admenmod/next-pack/refs/heads/master/pack.toml
   ```
5. Нажмите **«Играть»**. При первом запуске скачаются все моды, конфиги, скрипты и паки; при следующих запусках проверка обновлений займёт пару секунд.
