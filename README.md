# victory-lite-enhanced

Roda o GTA VI (dump do Xbox Series v1.0.2.1) direto no Windows, com foco em **rodar bem em PC modesto**: RTX 3050 8 GB, i3 de 4 núcleos e 32 GB de RAM.

A imagem sai em **1920x1080 nativo**. Vem com:

- **Controle de PS4 (DualShock 4)** funcionando por Bluetooth ou USB, sem Steam, sem DS4Windows.
- **Mouse e teclado**: mouse mexe a câmera, WASD anda.
- **FSR 3** (geração de frames da AMD, 2x).
- **DLSS Quality** da NVIDIA.
- Várias correções de CPU e VRAM para placa de 8 GB.

Este é um repositório independente, mantido por Ryanabcraft. O código é aberto (GPL-3.0).

---

## 1. O que você precisa antes de começar

1. **Windows 10 ou 11** (de preferência 11).
2. **Placa NVIDIA GeForce RTX** com driver atualizado.
3. **32 GB de RAM** (menos que isso vai travar).
4. **SSD**, com bastante espaço livre.
5. **O jogo**: sua própria cópia do dump do Xbox Series v1.0.2.1 — a pasta que contém `game_scarlett_master.exe`.
   Este repositório **não contém nenhum arquivo do jogo**.

---

## 2. Instalar (faça exatamente nessa ordem)

### Passo 1 — Instalar o Rust

1. Abra o navegador e entre em **https://rustup.rs**
2. Baixa o arquivo que aparece e abre.
3. Pressione **Enter** quando perguntar. Deixa ele instalar tudo.
4. Quando terminar, **feche e abra o PowerShell de novo** (importante).

### Passo 2 — Instalar o compilador da Microsoft

1. Abra **https://visualstudio.microsoft.com/visual-cpp-build-tools/**
2. Clique em **Baixar Build Tools**.
3. Abra o instalador.
4. Marque o item **"Desenvolvimento para desktop com C++"**.
5. Clique em **Instalar**. Pode demorar.
6. Quando terminar, reinicie o PC.

### Passo 3 — Baixar este repositório

Abra o PowerShell e cole, uma linha por vez (aperte Enter depois de cada uma):

```powershell
cd $env:USERPROFILE
git clone https://github.com/Ryanabcraft/victory-lite-enhanced.git
cd victory-lite-enhanced
```

Se `git` não for reconhecido, instale o Git: https://git-scm.com/download/win e abra o PowerShell de novo.

### Passo 4 — Compilar (só uma vez)

Ainda dentro da pasta `victory-lite-enhanced`, cole:

```powershell
cargo build --release --locked -p victory
```

Vai demorar alguns minutos. Quando aparecer `Finished`, deu certo.

### Passo 5 — Baixar os arquivos da NVIDIA e da AMD

Ainda na mesma pasta, cole:

```powershell
.\Get-NVIDIA-DLSS.cmd
powershell -ExecutionPolicy Bypass -File scripts\get-amd-fsr.ps1
```

O primeiro baixa ~70 MB da NVIDIA (DLSS). O segundo baixa ~30 MB da AMD (FSR 3).
Se a segunda der erro, rode no PowerShell normal de novo — é um problema conhecido do Windows com o comando de hash.

### Passo 6 — Aponte para o seu jogo

Abra o arquivo **`start-lite.bat`** com o Bloco de Notas.
Ache esta linha:

```bat
set "GAME=D:\Jogos\GTAVI\GTA6.Xbox.v1.0.2.1-CYBERLEEK\game_scarlett_master.exe"
```

Mude o caminho para a pasta **onde está o seu `game_scarlett_master.exe`**.
Salve e feche.

### Passo 7 — Jogar

Dê **duplo clique em `start-lite.bat`**.

Na primeira vez o jogo demora mais porque tem que traduzir os shaders. É normal.

---

## 3. Controles

| Ação | Tecla |
|---|---|
| Andar | **W A S D** |
| Olhar / câmera | **Mouse** |
| Atirar | **Botão esquerdo do mouse** |
| Mira | **Botão direito do mouse** |
| A / pular | **Shift** ou **Enter** |
| B / voltar | **R** ou **Backspace** |
| X | **Espaço** |
| Y | **F** |
| Menu | **Esc** |
| Ver mapa | **V** |

**Controle de PS4:** liga o controle antes de abrir o jogo. Ele funciona sozinho, por Bluetooth ou USB. Não precisa instalar nada.

**F1** abre o menu de ajustes. **F3** mostra o painel com FPS, memória e outros números.

Se o mouse não responder, clique dentro da janela do jogo primeiro.

---

## 4. Ajustes (opcional)

Tudo está no **`start-lite.bat`**. As linhas importantes:

```bat
set "VICTORY_DLSS_MODE=quality"      :: qualidade do upscaling
set "VICTORY_FSR_FRAMEGEN=1"         :: liga o FSR 3 (2x)
set "VICTORY_TEXTURE_ROOM_PERCENT=80":: guarda VRAM pro frame gen
set "VICTORY_FRAME_INTERVAL_US=33333":: limite de 30 FPS base
set "VICTORY_MNK=1"                  :: mouse e teclado
```

Quer **1080p 100% sem upscaling e sem frame gen**? Troca por:

```bat
set "VICTORY_DLSS_MODE=dlaa"
set "VICTORY_FSR_FRAMEGEN=0"
```

Fica mais nítido, mas perde frames.

Quer **desligar o mouse e teclado**? Muda `VICTORY_MNK=0`.

As teclas ficam no arquivo **`bindings.ini`**. Edita, salva e abre o jogo de novo.

---

## 5. Se der problema

| Problema | O que fazer |
|---|---|
| "victory.exe not found" | Falta compilar. Volte ao Passo 4. |
| "game_scarlett_master.exe not found" | O caminho no `start-lite.bat` está errado. Volte ao Passo 6. |
| Tela preta no começo | É normal, está traduzindo shaders. Espera alguns minutos. |
| Mouse não mexe | Clique dentro da janela do jogo. |
| Controle não responde | Desliga e liga de novo antes de abrir o jogo. |
| Trava em cena pesada | Tira o `VICTORY_FSR_FRAMEGEN=1` (muda pra `0`). |
| Quer voltar ao estado anterior | Use `victory-working-backup.exe` (se existir na pasta). |

Os logs ficam em:

```
C:\Users\<seu usuario>\AppData\Local\victory\logs
```

---

## 6. Branches

- **main** — versão estável, nunca mexe nela.
- **dev** — onde as melhorias novas são feitas. É a que está ativa agora.

---

## 7. Instalar um savegame

O ZIP **`savegame.zip`** já vem junto com este repositório. Um save completo precisa conter **as duas pastas** `saves\` e `storage\`. Se o ZIP tiver só `storage\`, o jogo não reconhece o save e o instalador avisa.

1. Dê duplo clique em **`savegame-city.bat`**.
2. Ele pega o `savegame.zip` que está ao lado dele, acha a pasta de dados do jogo neste PC, faz backup do save atual na Área de Trabalho e instala o novo.
3. Abra o jogo e use **Continuar / Load Game**.

Para conferir sem instalar nada:

```
savegame-city.bat -check
```

O save em si não está neste repositório. Cada pessoa precisa ter o ZIP dela.

---

## 8. Créditos e licença

Este código é baseado em VIctory e VIctory-NVIDIA, com contribuições da comunidade. Todos os créditos dos autores originais são mantidos.

Licença: **GPL-3.0**. O arquivo `LICENSE` está na raiz.
