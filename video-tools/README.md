# Video tools

![Video tools: a real run](../docs/img/video.png)

Command-line tools for editing reels on macOS, written in Swift with AVFoundation. Run any of them with `swift <tool>.swift <args>`. The first comment line of each file shows how to use it.

| Tool | What it does |
|---|---|
| `palabras` | Transcribes clips on-device (Apple Speech) and saves every word with its timing. |
| `alinear_palabras.py` | Matches the correct script to the recognized words, so every caption word gets its exact timing. |
| `audio_master` | Masters the audio of a reel. |
| `limpiar_ruido.py` · `sin_viento` | Reduces noise and removes wind from a clip. |
| `grade_clip` | Color correction for a clip. |
| `camara_lenta` | Slow motion with impact. |
| `hook_mask` | Opening effect where the subject appears to pass in front of the title, using a mask. |
| `sfx_mezcla` | Mixes sound effects into a video from a JSON list. |
| `recortar` | Trims a video without re-encoding. |
| `fotogramas` · `fotograma_full` | Exports frames to review a clip without opening an editor. |
| `secuencia_a_mp4` | Turns a PNG sequence into an H.264 MP4. |
| `probe` · `energy` | Reads a clip's properties and its audio energy to find the cuts. |
