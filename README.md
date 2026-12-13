# bench

Single-file Roblox client script. Menu shell, mouse-lane aim, trigger, ESP, FOV ring, fps cap, third person.

## run

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/v01dst/bench/main/bench.lua"))()
```

Hotkeys: `RightShift` toggles the window, hold the aim key (default `E`), `T` not used here — aim is bound in the menu.

## notes

- Aim rotates the camera through injected mouse delta, not by writing `Camera.CFrame`, so the local input-vs-view comparison stays consistent.
- `silent aim` rewrites the direction argument on the fire remote; turn it off if the fire payload carries a part instead of a vector.
- `unload` in the misc tab tears down every binding, hook and Drawing object.
- Config saves to `bench.json` in the executor workspace.
