[English](README.md) | Русский

# mcp-blender

Локальный мост между **Cursor** и **Blender 5.3** через [MCP for Blender](https://github.com/ahujasid/mcp-for-blender) (пакет PyPI: `mcp-for-blender`).

Cursor общается с MCP-сервером (`uvx mcp-for-blender`). Сервер подключается к сокету аддона в Blender. Из чата можно создавать объекты, материалы, свет, выполнять Python в Blender и т.д.

## Что лежит в папке

| Путь | Назначение |
| --- | --- |
| `addon/blender_mcp.py` | Аддон Blender (копия upstream MCP for Blender) |
| `.cursor/mcp.json` | MCP-конфиг Cursor для этого проекта (Windows) |
| `config/cursor-mcp.windows.json` | Готовый конфиг для Windows |
| `config/cursor-mcp.unix.json` | Готовый конфиг для macOS/Linux |
| `scripts/setup.ps1` | Полная настройка Windows (uv + аддон + Cursor) |
| `scripts/install-addon.ps1` | Копирует аддон в user-addons Blender |
| `scripts/merge-cursor-mcp.ps1` | Добавляет `blender` в `~/.cursor/mcp.json` |
| `scripts/create_oceanblue_sphere.py` | Демо-скрипт: создаёт металлическую сферу «океанский синий» и запускает MCP-сервер |

Blender на этой машине:

```text
C:\Program Files\Blender Foundation\Blender 5.3\blender.exe
```

Куда ставится аддон:

```text
%APPDATA%\Blender Foundation\Blender\5.3\scripts\addons\blender_mcp.py
```

## Что нужно

1. **Blender 5.3**
2. **[uv](https://docs.astral.sh/uv/)** — запускает MCP-сервер через `uvx`
3. **Cursor** с включённым MCP

Если `uv` ещё нет:

```powershell
winget install --id=astral-sh.uv -e
```

После установки закройте и снова откройте терминал.

## Быстрая установка (Windows)

Из этой папки:

```powershell
cd C:\Projects\mcp-blender
powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1
```

Скрипт:

1. Проверит / поставит `uv`
2. Установит `blender_mcp.py` в addons Blender 5.3
3. Запишет проектный `.cursor/mcp.json`
4. Добавит запись `blender` в `%USERPROFILE%\.cursor\mcp.json`

Дальше:

1. **Полностью закройте Cursor** (включая иконку в трее) и откройте снова
2. Откройте **Blender 5.3**
3. **Edit → Preferences → Add-ons** → включите **Interface: MCP for Blender**
4. В 3D Viewport нажмите **N** → вкладка **MCP for Blender** → **Start MCP Server** (если ещё не запущен)
5. В Cursor напишите, например: *создай красную металлическую сферу*

## Ручной конфиг Cursor

**Settings → MCP → Add new global MCP server** или файл `.cursor/mcp.json`:

```json
{
  "mcpServers": {
    "blender": {
      "command": "cmd",
      "args": ["/c", "uvx", "mcp-for-blender"]
    }
  }
}
```

GUI-приложения в Windows часто не видят `uvx` в `PATH`. Обёртка `cmd /c` убирает ошибку `spawn uvx ENOENT`. Если всё равно не находится — подставьте полный путь из `where.exe uvx`.

## Как это устроено

```text
Cursor  --stdio-->  uvx mcp-for-blender  --сокет-->  аддон Blender (MCP for Blender)
```

- К Blender должен быть подключён **только один** MCP-клиент (не Cursor и Claude Desktop одновременно).
- Blender должен быть открыт, сервер аддона — запущен.
- Первый запуск `uvx` скачает пакет с PyPI; дальше быстрее.

## Демо-скрипт: сфера «океанский синий»

`scripts/create_oceanblue_sphere.py` создаёт демо-сцену и запускает MCP-сервер, чтобы проверить Cursor → Blender одним шагом.

Что делает:

- Удаляет стандартный `Cube`, если он есть
- Создаёт UV-сферу (64 × 32 сегмента, радиус 1.0) **OceanBlueSphere** со сглаженным shading'ом
- Назначает материал **OceanBlueMetal**: Principled BSDF, базовый цвет `(0.0, 0.345, 0.655)` ≈ `#0077BE`, metallic = 1.0, roughness = 0.18
- Запускает MCP-сервер через `bpy.ops.blendermcp.start_server()` в таймере (первый интервал 1.5 с) — требуется включённый аддон

Запустите из рабочей области **Scripting** Blender (вставьте в текстовый редактор и нажмите `Alt+P`) или из командной строки:

```powershell
"C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --python scripts/create_oceanblue_sphere.py
```

Скрипт идемпотентен: если **OceanBlueSphere** уже существует, создание пропускается, а сервер остаётся запущенным (или запускается).

## Полезные команды

```powershell
# Переустановить аддон из локальной копии
.\scripts\install-addon.ps1

# Только обновить глобальный MCP в Cursor
.\scripts\merge-cursor-mcp.ps1

# Обновить аддон с GitHub
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/ahujasid/mcp-for-blender/main/addon.py" `
  -OutFile ".\addon\blender_mcp.py" -UseBasicParsing
.\scripts\install-addon.ps1

# Прогрев / обновление MCP-сервера
uvx mcp-for-blender --help
```

Официальный установщик (альтернатива этому проекту):

```powershell
irm https://www.mcp-for-blender.com/install.ps1 | iex
# или
uvx mcp-for-blender setup
```

## Если что-то не работает

| Симптом | Что сделать |
| --- | --- |
| `spawn uvx ENOENT` | Конфиг с `cmd /c uvx ...`; полный рестарт Cursor; проверить `where.exe uvx` |
| В Cursor нет инструментов blender | Рестарт Cursor из трея; Settings → MCP — статус `blender` зелёный |
| Нет связи с Blender | Открыть Blender, включить аддон, **N** → **Start MCP Server** |
| Аддона нет в списке | `.\scripts\install-addon.ps1`, перезапуск Blender, поиск `MCP` в Preferences |
| Порт / соединение занято | Закрыть другие MCP-клиенты; перезапустить сервер аддона |

## Upstream

- Репозиторий: https://github.com/ahujasid/mcp-for-blender
- Документация: https://www.mcp-for-blender.com/
- PyPI: `mcp-for-blender` (старое имя: `blender-mcp`)

Аддон в этой папке — локальная копия для офлайн-установки. Обновляйте с upstream, когда нужны новые возможности.
