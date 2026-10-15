# Aprendizajes — Entorno Arch Linux, AUR, Node y MCP en OpenCode

Notas de instalación y configuración, con los tropiezos y cómo se resolvieron. Todo en **Arch Linux**.

---

## 1. Dependencias base
```bash
sudo pacman -S --needed git curl nodejs npm unzip
```
- **Node ≥ 18** lo exige Pixelorama-MCP. Arch trae una versión moderna (OK).

## 2. Pixelorama (AUR)
En AUR hay tres paquetes (no está en los repos oficiales):

| Paquete | Versión | Notas |
|---|---|---|
| `pixelorama` | 1.2.3-1 | **Compila desde fuente**. Makedeps: `curl`, `godot>=4.3`, `godot-export-templates-linux`, `unzip` |
| `pixelorama-bin` | 1.1.10-1 | Binario, en la **versión mínima** soportada y marcado *out-of-date* |
| `pixelorama-git` | rolling | Compila desde fuente |

Se eligió **`pixelorama` (1.2.3, fuente)**.

### 2.1 Tropiezo con `yay` y el makedep (léelo antes de repetir)
`godot-export-templates-linux` es un **makedep** que tarda **~19 min** en compilar. Lo que pasó y cómo se arregló:

1. `yay -S pixelorama` compiló `godot-export-templates-linux`… y al ir a **instalarlo con sudo** dio:
   `sudo: timed out reading password` → ese paquete **no se instaló**.
2. Sin él, el build de `pixelorama` abortó: `Dependencias que faltan: godot-export-templates-linux` (`exit status 8`).
3. Se instaló aparte, pero **yay volvió a pedir quitarlo** (`¿Desea quitar estos paquetes? [S/n]`) y al pulsar **Enter** (valor por defecto **S = sí**) lo **eliminó otra vez**.

**Solución robusta:**
```bash
# 1) usar el paquete YA compilado de la caché (no recompilar los 19 min)
ls ~/.cache/yay/godot-export-templates-linux/*.pkg.tar.zst
# 2) instalarlo como paquete EXPLÍCITO (así yay ya no lo trata como makedep y no lo borra)
sudo pacman -U ~/.cache/yay/godot-export-templates-linux/godot-export-templates-linux-*.pkg.tar.zst
# 3) construir Pixelorama
yay -S pixelorama        # si al final pregunta por quitar paquetes, responder "n"
```
**Causa raíz** del `sudo` timeout: el build es largo y el prompt de sudo al final caduca. Alternativa: compilar a mano con `makepkg -si` (no borra makedeps).

**Godot:** el paquete `godot` (binario) y `godot-export-templates-linux` dejan **Godot 4.7.2** en `/usr/bin/godot`.

### 2.2 Bridge de Pixelorama
```bash
mkdir -p ~/.local/share/pixelorama/extensions
cp <Pixelorama-MCP>/pixelorama-plugin/PixMcpBridge.pck ~/.local/share/pixelorama/extensions/
```
Habilitar en **Edit → Preferences → Extensions**, reiniciar, y comprobar con `curl http://127.0.0.1:7373/health`.
(Modo portable: el `.pck` va en `pixelorama_data/Extensions/` junto al ejecutable.)

## 3. Pixelorama-MCP
```bash
git clone https://github.com/abidoo22/Pixelorama-MCP.git
cd Pixelorama-MCP/mcp-server && npm install && npm run build   # -> dist/index.js
```
- **Error:** `npm error code ERESOLVE` (`@eslint/js@10` vs `eslint@9`; **solo devDependencies**).
  **Solución:** `npm install --legacy-peer-deps` (o `--force`). No afecta al build (`tsc`) ni al runtime.

## 4. Configuración de MCP en OpenCode v2
- **v2 usa `mcp.servers.<nombre>`** (NO el formato plano `mcp.<nombre>` de v1) y **`disabled`** en vez de `enabled`. Con "abrir Pixelorama" nunca basta: hay que **comprobar la conexión**.
- Config de **proyecto**: `opencode.json` en la raíz del repo (se fusiona con la global de `~/.config/opencode/opencode.json`).
- Config que funcionó (proyecto):
  ```json
  {
    "$schema": "https://opencode.ai/config.json",
    "mcp": {
      "servers": {
        "pixelorama": {
          "type": "local",
          "command": ["node", "--max-old-space-size=4096",
                      "/home/<user>/Software/tools/Pixelorama-MCP/mcp-server/dist/index.js"]
        },
        "godot": {
          "type": "local",
          "command": ["npx", "-y", "godot-mcp-runtime"],
          "environment": { "GODOT_PATH": "/usr/bin/godot" }
        }
      }
    }
  }
  ```
- **Gotcha de verificación:** `opencode2 mcp list` desde la shell consulta el **servicio en segundo plano** (`opencode2 serve --service`), cuyo `cwd` es `$HOME`; por eso puede **mostrar solo los servers globales** y no los del proyecto. **No te fíes** de esa lista para la config de proyecto: verifica en una **sesión arrancada dentro del proyecto** (o con `opencode2 debug config`/tool catalog de la sesión).

## 5. Comprobaciones útiles
```bash
pixelorama                     # abrir el editor (necesario para el bridge MCP)
curl -s http://127.0.0.1:7373/health
Godot --version 2>/dev/null || godot --version
node --version && npm --version
```

## 6. Resumen de "trampas" a recordar
- Instalar el makedep **explícito** antes de construir Pixelorama; responder **`n`** a quitar paquetes.
- `npm install --legacy-peer-deps` para el servidor MCP.
- OpenCode **v2**: `mcp.servers`, archivo `opencode.json` en la raíz del proyecto.
- El **bridge** de Pixelorama necesita Pixelorama **abierto**.
