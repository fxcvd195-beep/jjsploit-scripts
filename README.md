# JJSploit Scripts

Roblox scripts made for [JJSploit](https://wearedevs.net/). Paste the loadstring into JJSploit's editor and hit Execute.

## Scripts

### Main Hub (recommended)
Full-featured hub: tabbed UI (Player / Visuals / Fly / Misc), sliders for WalkSpeed, JumpPower, Gravity, FOV and Fly Speed, infinite jump, player ESP with name tags, WASD flight, full bright, respawn, and notifications. RightCtrl toggles the UI.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/fxcvd195-beep/jjsploit-scripts/main/Main.lua"))()
```

### Unanchor FX (fancy animated physics)
2000+ line animated playground for unanchored objects: 9 modes (Float, Orbit, Spin, Explode, Magnet, Rain, Dance, Shield, Off), glowing trails, particle bursts, rainbow color cycling, 5 color themes, animated notifications, sliders for every parameter. Keybinds: RightCtrl (UI), K (cycle modes), X (explode), Z (restore).

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/fxcvd195-beep/jjsploit-scripts/main/UnanchorFX.lua"))()
```

### World FX (visible to everyone)
Effects that live in the Workspace, so EVERY player sees them: orbiting glow orbs around you, a particle trail, an animated ground ring, a floating billboard nametag, a 3D message board, fireworks and light pillars. The control GUI is local, but all effects replicate. Keybinds: RightCtrl (UI), B (firework), G (ground ring).

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/fxcvd195-beep/jjsploit-scripts/main/WorldFX.lua"))()
```

### Hub
Simple draggable GUI hub with Speed, Jump, Fly and Inf Jump toggles.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/fxcvd195-beep/jjsploit-scripts/main/Hub.lua"))()
```

### FPS Boost
Removes effects and lowers graphics quality for maximum FPS.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/fxcvd195-beep/jjsploit-scripts/main/FPSBoost.lua"))()
```

## Notes
- Scripts use `game:GetService` and `task.wait` (modern Roblox API), which JJSploit supports.
- Feel free to request more scripts via Issues.