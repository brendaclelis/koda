# Universal Teacher Mode

Teacher Mode makes KODA behave like a screen-side professor. It is not code-only and it is not installed per repository. One installed app can teach any visible target after you prepare an external guide.

Targets can be:

- codebases and folders;
- apps and workflows;
- documents and PDFs;
- websites and dashboards;
- images, diagrams, designs, and screenshots;
- terminal sessions and local systems.

## Prepare any target

```bash
koda-teach /path/to/folder-or-repo
```

If `~/.local/bin` is not in your shell `PATH`:

```bash
$KODA_HOME/scripts/prepare-teacher-guide.sh /path/to/folder-or-repo
```

This writes:

```text
~/.config/koda/current-teacher-guide.md
~/.config/koda/current-teacher-target.env
```

It does not write into the target folder/repo. For non-code targets, the guide acts as a loose map; the live screen remains the source of truth.

## Voice commands

Activate:

```text
modo professor
me ensina isso
me ensina essa tela
me ensina esse assunto
me ensina esse projeto pasta por pasta
me explica esse documento
explica como professor
teacher mode
walk me through this
teach me this
```

Continue:

```text
continua
próximo
segue
next
```

Exit:

```text
sair do modo professor
exit teacher mode
stop teaching
```

## How it behaves

- Speaks in Portuguese if the user speaks Portuguese.
- Teaches one concept or action at a time.
- Uses the live screenshot as ground truth.
- Uses the active guide as a map, not as proof of what is currently visible.
- Points at visible folders, files, controls, paragraphs, diagrams, buttons, images, or code regions with the KODA cursor.
- If the target is not visible, points at the nearest navigation control and tells the user what to open next.
- Avoids fake exactness: it must not claim exact line contents unless the code is visible or another agent has filesystem access.

## Model routing

Teacher Mode uses `KodaModelRouter` before the model call:

- visual teaching/screen tasks route to `KODA_TEACHER_VISUAL_PROVIDER` and `KODA_TEACHER_VISUAL_MODEL`;
- general reasoning routes to `KODA_TEACHER_REASONING_PROVIDER` and `KODA_TEACHER_REASONING_MODEL`;
- provider failures fall back to Anthropic;
- spoken output is handled separately by `TTS_PROVIDER`.

Default local policy:

```env
KODA_TEACHER_MODEL_ROUTING=true
KODA_TEACHER_VISUAL_PROVIDER=google
KODA_TEACHER_VISUAL_MODEL=gemini-2.5-flash
KODA_TEACHER_REASONING_PROVIDER=anthropic
KODA_TEACHER_REASONING_MODEL=claude-sonnet-4-6
TTS_PROVIDER=vibevoice
```

Gateway policy:

```env
KODA_GATEWAY_API_KEY=...
ANTHROPIC_BASE_URL=https://your-gateway.example/anthropic
OPENAI_BASE_URL=https://your-gateway.example/openai/v1
GEMINI_BASE_URL=https://your-gateway.example/google/v1beta/openai
```

OpenAI voice output:

```env
TTS_PROVIDER=openai
OPENAI_TTS_MODEL=gpt-4o-mini-tts
OPENAI_TTS_VOICE=coral
```

## Best usage

1. Run `koda-teach /path/to/folder-or-repo` if you want a target map.
2. Open the target in Xcode, VS Code, Cursor, Terminal, browser, Preview, Figma, or another app.
3. Start KODA.
4. Hold `Control + Option` and say: `modo professor, me ensina isso passo a passo`.
5. Follow the instruction, open or click the next target, then press `Control + Option` again and say `continua`.

## Boundary

The app sees your screen and the generated guide. It does not silently crawl arbitrary repos or documents at runtime. If Codex/Claude is also running inside the repo with filesystem access, ask it for exact file-by-file or line-by-line proof there; KODA handles the live screen teaching layer.
