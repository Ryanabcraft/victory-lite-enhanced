# VIctory — como jogar no Windows

Roda o GTA VI (dump do Xbox Series v1.0.2.1) no Windows. Feito para PC modesto: RTX 3050 8 GB, i3 de 4 núcleos e 32 GB de RAM.

Repo independente, mantido por Ryanabcraft. Código aberto: GPL-3.0.

---

## 1. O que você precisa

1. Windows 10 ou 11.
2. Placa NVIDIA RTX com driver atualizado.
3. 32 GB de RAM.
4. SSD com espaço livre.
5. Sua própria cópia do dump do Xbox Series v1.0.2.1: a pasta que tem `game_scarlett_master.exe`.

Este repo **não contém arquivos do jogo**. Você precisa ter o seu.

---

## 2. Instalar (faça nessa ordem)

### Passo 1 — Instalar o Rust

1. Abra **https://rustup.rs** no navegador.
2. Baixe o arquivo e abra.
3. Aperte **Enter** e deixe instalar.
4. Feche e abra o PowerShell de novo.

### Passo 2 — Instalar o compilador da Microsoft

1. Abra **https://visualstudio.microsoft.com/visual-cpp-build-tools/**
2. Clique em **Baixar Build Tools** e abra o instalador.
3. Marque **"Desenvolvimento para desktop com C++"**.
4. Clique em **Instalar**. Depois reinicie o PC.

### Passo 3 — Baixar este repo

Cole no PowerShell, uma linha por vez (aperte Enter após cada uma):

```powershell
cd $env:USERPROFILE
git clone https://github.com/Ryanabcraft/victory-lite-enhanced.git
cd victory-lite-enhanced
```

Se `git` não for reconhecido, instale o Git (https://git-scm.com/download/win) e abra o PowerShell de novo.

### Passo 4 — Compilar (só uma vez)

Ainda na pasta do repo, cole:

```powershell
cargo build --release --locked -p victory
```

Quando aparecer `Finished`, deu certo.

### Passo 5 — Jogar

Dê **duplo clique em `start.bat`**.

Ele faz tudo sozinho:

- Acha o jogo.
- Vê sua placa de vídeo e sua RAM.
- Baixa as DLLs da NVIDIA e da AMD se faltarem.
- Aquece o jogo e abre.

Na primeira vez demora. Pode levar cerca de 8 minutos. Depois fica rápido.

Se ele não achar o jogo, abre uma janela do Windows para você escolher o `game_scarlett_master.exe`. O caminho fica salvo em `game-path.txt` (arquivo local, ignorado pelo git).

Perfil padrão:

- **RTX:** DLSS Quality, FSR 3 2x, 30 FPS base, imagem em 1080p.
- **Outras placas:** sem DLSS e sem frame gen.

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
| LB / RB | **Tab** / **Q** |
| Menu | **Esc** |
| Ver mapa | **V** |

Mouse e teclado já vem ligado. As teclas ficam em `bindings.ini`. Para mudar, edite o arquivo com o jogo fechado e abra de novo.

**Controle de PS4 ou DualSense:** ligue o controle antes de abrir o jogo. Funciona por Bluetooth ou USB. Não precisa de DS4Windows nem de Steam.

Se o mouse não mexer, clique dentro da janela do jogo primeiro.

---

## 4. Save da cidade

O `savegame.zip` e o `savegame-city.bat` já vêm no repo.

1. Dê **duplo clique em `savegame-city.bat`**.
2. Ele pega o `savegame.zip` que está ao lado dele.
3. Ele faz backup do seu save atual na Área de Trabalho.
4. Ele instala o save da cidade.

Abra o jogo e use **Continuar / Load Game**. Não precisa apertar F1.

O bat também copia o zip para a pasta `Saves` do jogo. Isso é opcional: serve para reimportar pelo F1 depois.

Quer conferir sem mudar nada? Na pasta do repo, rode:

```powershell
.\savegame-city.bat -check
```

Para compartilhar seu save, dê duplo clique em **`export-save.bat`**. Ele cria um `savegame.zip` ao lado dele.

---

## 5. As teclas F

| Tecla | O que faz |
|---|---|
| **F1** | Abre o menu: ajustes, EXPORT SAVE e IMPORT SAVE |
| **F2** | Caixa "WHAT LIMITS FPS" (diz o que está limitando os FPS) |
| **F3** | Painel com números e a tag do build |
| **F7 / F8** | Linhas de flush (limpeza da placa) |

No menu do F1: **Up/Down** escolhe, **Left/Right** muda o valor, **Enter** confirma e **Esc** fecha.

---

## 6. Ajustes opcionais

**Só mexa se souber o que está fazendo.**

Abra o `start.bat` com o Bloco de Notas. As linhas são estas:

```bat
set "VICTORY_MNK=1"                   :: mouse e teclado (0 desliga)
set "VICTORY_DLSS_MODE=quality"       :: qualidade do DLSS
set "VICTORY_FSR_FRAMEGEN=1"          :: FSR 3 2x (0 desliga)
set "VICTORY_FRAME_INTERVAL_US=33333" :: limite de 30 FPS
set "VICTORY_SECTION_MB=2"            :: menos travadas em placa de 8 GB
set "VICTORY_WIDE_THREADS=4"          :: threads extras para o processador
```

Salve e rode o `start.bat` de novo.

Se quiser apontar o jogo na mão, use a variável `VICTORY_GAME_DIR` com a pasta onde está o `game_scarlett_master.exe`.

---

## 7. Problemas comuns

| Problema | O que fazer |
|---|---|
| Está demorando na primeira vez | É o aquecimento. Espere. |
| Apareceu aviso de RAM | Seu PC tem menos de 30 GB. Pode travar. |
| Aviso de DLL da AMD | O `start.bat` baixa sozinho. Sem ela, o FSR 3 fica desligado. |
| "victory.exe not found" | Falta compilar. Volte ao Passo 4. |
| "game_scarlett_master.exe not found" | Escolha o .exe na janela que abriu. |
| Mouse não mexe | Clique dentro da janela do jogo. |
| Controle não responde | Desligue e ligue o controle antes de abrir o jogo. |

Os logs ficam em `%USERPROFILE%\AppData\Local\victory\logs`.

---

## 8. Licença

GPL-3.0. O arquivo `LICENSE` está na pasta do repo.
