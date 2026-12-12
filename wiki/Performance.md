# Performance

Aurore Ultra is **heavy on purpose**. Measured on an RTX 5070 Laptop GPU at 2560×1300, Ultra profile: **31–44 FPS**.

| Profile | Target graphics card | Shadows | Clouds | Rays | Reflections |
|---|---|---|---|---|---|
| High | RTX 4060 / 5060 | 2048, 128 blocks | 24 steps | 12 | 16 |
| **Ultra** (default) | **RTX 5070 → ~30 FPS** | 4096, 192 blocks | 48 steps | 24 | 32 |
| Cinematic | **RTX 5090 → ~60 FPS** | 6144, 256 blocks | 96 steps | 48 | 64 |

Tips to gain FPS:
- Lower **Cloud quality** first (clouds are the most expensive part of the sky).
- Lower **Shadow detail** to 2048.
- Lower **Light ray quality**.
- Lower the render distance to 12–16 chunks.
- For older PCs use [Aurore Shaders](https://modrinth.com/shader/aurore-shaders) instead.

Make sure Minecraft runs on the **NVIDIA/AMD graphics card**, not the processor's graphics (Windows Settings → Display → Graphics → Java → High performance).
