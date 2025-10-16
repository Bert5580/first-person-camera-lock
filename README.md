# fplock

First‑person camera lock for FiveM. Provides a single **/fp** command that locks the player to first‑person while freezing non‑camera controls (optional). Includes an export for other resources and optional MySQL logging.

## Features

- `/fp [on|off|toggle]` (default: `toggle`)
- Keeps both on‑foot and in‑vehicle cameras in **first‑person**
- Freezes movement/action controls while allowing **look** axes
- Optional **mysql-async** logging of enable/disable actions
- Export: `exports('IsFirstPersonLocked')` -> returns boolean
- Safe auto‑unlock on death/cutscene/resource stop
- Lua 5.4 enabled; no heavy per‑frame allocations

## Installation

1. Copy the folder to your `resources/` as **fplock**.
2. Ensure it after your framework resources (ESX optional):
   ```cfg
   ensure mysql-async    # only if logging enabled
   ensure fplock
   ```
3. (Optional) Create the logging table:
   ```sql
   CREATE TABLE IF NOT EXISTS `fp_toggles` (
     `id` INT AUTO_INCREMENT PRIMARY KEY,
     `identifier` VARCHAR(64) NOT NULL,
     `action` ENUM('enable','disable') NOT NULL,
     `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
   ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
   ```

## Configuration

See **config.lua**:

- `Config.EnableLogging` — set `false` to disable DB logging.
- `Config.TableName` — table name for logging (default: `fp_toggles`).
- `Config.FreezeNonCameraControls` — disable movement/action controls when locked.
- `Config.DisabledControls` — list of control indices to disable while locked.
- `Config.AutoUnlockOnDeathOrCutscene` — prevent stuck locks.
- `Config.EnforceFirstPerson` — keep camera in FP without spamming each frame.

## Commands

- **/fp** — toggles the lock
- **/fp on** — enables the lock
- **/fp off** — disables the lock

## Exports

```lua
-- Returns true when first-person lock is active
local locked = exports.fplock:IsFirstPersonLocked()
```

## Notes & Edge Cases

- The script avoids repeatedly forcing the FP view every frame; it verifies and corrects **twice per second** to reduce overhead.
- If your server modifies controls elsewhere (e.g., inventory, menus), you may adjust `Config.DisabledControls` to avoid conflicts.
- If you have custom death states or cutscenes, keep `Config.AutoUnlockOnDeathOrCutscene = true`.

## License

MIT (see LICENSE if present)
