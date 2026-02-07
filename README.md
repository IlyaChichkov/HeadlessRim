# HeadlessRim

**HeadlessRim** is a lightweight Harmony patcher that strips **RimWorld's** dependencies on GUI rendering, Audio output, and User Input.

It transforms the game client into a headless engine. Since the standard user interface is removed, interaction with the game is handled via [RimAPI](https://github.com/IlyaChichkov/RIMAPI), which provides a REST interface to control and query the game state. This allows RimWorld to run inside **Docker containers** or **headless Linux servers** without crashing due to missing display drivers or audio devices.

## 🚀 What it does

RimWorld (like most Unity games) assumes a GPU and Sound Card exist. If you try to run it on a server with `-batchmode -nographics`, the game loop often stalls or crashes when it attempts to:
1.  Draw UI Windows (e.g., "Dialog_MessageBox").
2.  Play spatialized Audio.
3.  Process Mouse/Keyboard events.

**HeadlessRim** uses Harmony patches to intercept and neutralize these calls before they reach the Unity Engine.

## 📦 Use Cases

* **Dedicated Servers:** The primary foundation for hosting.
* **Automated Testing:** Run integration tests on CI/CD pipelines without spinning up a desktop environment.
* **Mod Development:** Stress-test mods in a server environment to catch performance leaks.

## 🐳 Docker Compose Example

This setup assumes you have the game files locally and want to spin up a server.

```yaml
services:
  rimworld:
    build: .
    container_name: rimworld-headless
    restart: unless-stopped
    environment:
      - SDL_AUDIODRIVER=dummy
      - AUDIODEV=null
      - LIBGL_ALWAYS_SOFTWARE=1
      - GALLIUM_DRIVER=llvmpipe
      - DISPLAY=:99

    volumes:
      # Map the core game files (Executable, Data)
      - ./<path-to-rimworld>/game:/app/game
      - ./entrypoint.sh:/app/entrypoint.sh
      
      # --- CONFIG & SAVES VOLUME ---
      # This ensures your 'Active Mod List' and 'Save Games' persist.
      - ./docker_data/Config:/root/.config/unity3d/Ludeon Studios/RimWorld by Ludeon Studios

    ports:
      - "8765:8765" # RimAPI
      - "30502:30502/udp" # Multiplayer
      - "30502:30502/tcp"

    shm_size: '1gb'
```

Example directory tree:

```bash
├── docker-compose.yml
├── Dockerfile
├── entrypoint.sh
├── game
├── gameinfo
├── start.sh
├── support
└── uninstall-RimWorld.sh
```

Launch commands:

```bash
chmod +x entrypoint.sh start.sh
docker compose up -d
```

Use [RimAPI](https://github.com/IlyaChichkov/RIMAPI) mod to interruct with Rimworld game via REST API.

## License

This project is licensed under the **GNU General Public License v3.0**. See the [LICENSE](./LICENSE) file for the full legal text.

### ⚖️ Legal Disclaimer & Copyright
* **HeadlessRim** is an independent fan-made project and is not affiliated with, endorsed by, or supported by **Ludeon Studios**.
* **RimWorld** and all related assets, including but not limited to game code, art, and lore, are the exclusive property and copyright of **Tynan Sylvester** and **Ludeon Studios**.
* This tool is provided for educational and server-hosting purposes. It does not include any game files or assets; you must own a legitimate copy of RimWorld to use this project.
 
