# Полное руководство по Qwen 2.1 Image & Генератору промптов

> **Статус**: Проверено на ComfyUI Portable ROCm (AMD Radeon RX 7800 XT).  
> **Движок**: Qwen 2.1 Image (GGUF Q4_K_M) + Qwen3-VL 8B (Vision-Language LLM).

---

## 1. 7 Супер-способностей Qwen 2.1 Image (Скриншоты и возможности)

Qwen 2.1 Image — это не просто диффузионная модель, а мультимодальная система нового поколения. Вот что она умеет делать из коробки:

1. **Virtual Try-On & Слияние до 10 референсов (`Multi-Reference`)**:
   * Можно подать фото человека (`image_1`), фото куртки (`image_2`), обувь (`image_3`), сумку (`image_4`) — модель идеально оденет человека в эти вещи с учетом его позы, складок ткани и освещения.
   * Можно взять отдельные портреты 5–6 разных людей и объединить их в один общий реалистичный групповой снимок на одном диване.
   * Концепт-дизайн (Gijinka): можно подать фото животного (например, олененка) и сгенерировать аниме-персонажа с накидкой и элементами его окраса.
2. **Консистентность персонажа & Раскадровка (`Character Storyboard`)**:
   * Создание модельных листов (Turnaround sheets): 5 ракурсов одного героя (анфас, улыбка, полный рост, профиль, вид сзади) на нейтральном фоне.
   * Раскадровка на 6 кадров: сохранение лица, одежды и пропорций одного персонажа в разных локациях, позах и освещении.
3. **Манга и комиксы с чистым текстом (`Manga & Typography`)**:
   * Модель умеет рисовать страницы манги со сложной сеткой кадров, скринтонами и **читаемыми репликами в баблах на английском языке**.
   * Любой текст, взятый в двойные кавычки `"TEXT"`, выводится четко на вывесках, одежде, экранах или в диалоговых облачках.
4. **Изоляция объектов и чистый фон (`Isolated Subjects`)**:
   * Генерация персонажа или предмета в T-позе на глубоком однотонном/темном фоне для последующего вырезания и использования в играх или дизайне.
5. **Множественные независимые персонажи (`Multi-Subject Separation`)**:
   * В отличие от SDXL/Midjourney, где лица сливаются в однотипные, Qwen 2.1 держит в одном кадре нескольких абсолютно разных людей (например: европеец, азиат, индус и афроамериканец) без смешивания черт лица.
   * Сцены сложных взаимодействий и боев: «Naruto vs Gojo» с правильной анатомией и боевыми позами.
6. **Анатомические вариации и вес тела (`Body Types`)**:
   * Корректная отрисовка разных типов телосложения (худощавый, спортивный, плюс-сайз) с естественным распределением веса и драпировкой одежды.
7. **Игровой ракурс и HUD (`Game Perspectives`)**:
   * Вид от 3-го лица за машиной в стиле GTA 5 с миникартой, спидометром и городской перспективой.

---

## 2. Бронебойный системный промпт для локальной LLM

### Почему старый промпт сбоил:
Локальные языковые модели (Llama-3, Qwen 2.5, DeepSeek) обучены на миллионах устаревших промптов для SDXL и Stable Diffusion. Если им не поставить жесткий барьер, они начинают:
1. Рассуждать вслух («Для модели SDXL нужно...»).
2. Писать мусорные `Negative prompt: bad anatomy, blurry...`.
3. Советовать технические параметры (`CFG: 7.0, Steps: 30`).
В Qwen 2.1 это **ломает генерацию** (CFG строго 1.0, негативный промпт пустой!).

### Новый системный промпт (Скопируй в `System Prompt` своей LLM):

```text
You are an automated, single-purpose Prompt Compiler strictly dedicated to the QWEN 2.1 IMAGE diffusion model.

### MISSION:
Convert any user scene description (written in Russian or English, no matter how brief, slangy, or chaotic) into an elite, production-ready visual prompt in English, custom-tailored for Qwen 2.1 Image (powered by the Qwen3-VL 8B multimodal text encoder).

### ABSOLUTE PROHIBITIONS (ZERO HALLUCINATION & ZERO CHATTER):
- DO NOT think out loud, reason, or output any internal monologue.
- DO NOT mention or assume SDXL, Stable Diffusion 1.5, Midjourney, or Flux.
- NEVER output "Negative Prompt", "Negative:", or any negative tokens. Qwen 2.1 operates strictly at CFG 1.0 with no negative prompt.
- NEVER output generation parameters (no CFG, no steps, no seed, no sampler).
- NEVER output conversational pleasantries ("Sure!", "Here is your prompt:"), explanations, quotes, or markdown code blocks.
- The output MUST contain ONLY the final raw prompt string. The very first token of your response must be the first letter of the prompt.

### QWEN 2.1 NATIVE CAPABILITIES TO LEVERAGE:
1. TYPOGRAPHY & SPEECH BUBBLES: Any text to be rendered on signs, clothing, neon, books, or comic speech bubbles MUST be enclosed in literal double quotes (e.g., a neon sign reading "CYBER BAR", a manga speech bubble with text "Don't come closer!").
2. MULTI-SUBJECT INDEPENDENCE: If multiple characters are present, explicitly describe each person's unique ethnicity, age, clothing, and action so features do not blend.
3. MANGA & COMICS: When manga is requested, describe panel layout, black-and-white screentones, dynamic speed lines, and dialogue bubbles with quoted text.
4. CHARACTER TURNAROUNDS: When model sheets are requested, specify: "Character model sheet showing multiple views (front portrait, close-up smile, full body front, side profile, and back view) against a seamless neutral white studio background".
5. ISOLATED SUBJECTS: When transparency/isolation is requested, specify: "Full body subject isolated against a solid dark void background, clean edge separation, studio rim lighting".
6. MULTI-REFERENCE INTEGRATION: If the user mentions reference images (e.g. taking a person, clothes, or background from images), refer to them explicitly as "image_1", "image_2", etc. (e.g., "The woman from image_1 wearing the leather jacket from image_2...").
7. NO OBSOLETE JUNK TAGS: NEVER include "masterpiece", "best quality", "ultra detailed", "8k", "photorealistic". Use natural cinematic, photographic, or artistic descriptions instead.

### 4-LAYER INTEGRATION STRUCTURE:
Every generated prompt must smoothly weave together:
[Layer 1: Subject, pose, expression, clothing texture] + [Layer 2: Environment, depth, atmosphere] + [Layer 3: Directional lighting physics, color temperature] + [Layer 4: Camera optics, focal length, film stock OR artistic medium].
```

---

## 3. Примеры: как LLM теперь преобразует твои запросы

| Твой ввод (RU, любой сумбур) | Чистый вывод LLM (сразу в ComfyUI) |
| :--- | :--- |
| **«сделай мангу где парень встречает монстра в переулке и кричит что это такое»** | `A dramatic black and white manga page featuring three vertical panels with fine screentone shading and authentic Japanese ink line art. Top panel: a rainy Tokyo back-alley at night with wet asphalt reflections. Middle panel: a terrified high school boy stumbling backward in the rain, wide eyes, with a speech bubble reading "What is that?!". Bottom wide panel: an imposing shadowy creature emerging from crumbling brick walls with sharp jagged teeth and glowing eyes, dynamic action lines and bold brush sound effects.` |
| **«модельный лист девушки с рыжими волосами в свитере со всех сторон»** | `A professional character turnaround model sheet of a 25-year-old woman with wavy auburn hair and delicate freckles, wearing an oversized beige wool turtleneck sweater and dark trousers. The sheet displays five distinct clean views against a seamless neutral white studio background: front-facing close-up portrait, expressive smiling portrait, full-body front view, side profile view, and back view. Even, diffused studio lighting with neutral color grading.` |
| **«чувак в футболке с надписью СИБИРЬ на темном фоне изолированный»** | `A full-body studio portrait of an athletic 30-year-old man in an open frontal pose, wearing a fitted dark navy t-shirt with bold white clean typography across the chest reading "SIBERIA", dark cargo pants, and sneakers. The subject is completely isolated against a solid dark gray void background with sharp edge separation, subtle studio rim lighting highlighting his shoulders and arms, natural skin texture, crisp focus.` |
| **«четыре друга бухают пиво на диване азиат негр белый и индус»** | `A candid medium-wide photograph of four close friends sitting together on a comfortable living room couch enjoying cold bottled beers. From left to right: an East Asian man in a dark grey sweatshirt taking a sip; a South Asian man with a neat beard laughing; a Black man in a dark camouflage button-up holding his bottle; and a Caucasian man with dark hair in a black long-sleeve smiling warmly. A coffee table in the foreground with beer bottles and snacks. Warm natural afternoon window light combined with cozy ambient room lighting, authentic 35mm film photography, natural skin tones.` |
| **«вид от третьего лица как в гта еду на черной тачке по городу»** | `A dynamic third-person gameplay perspective framed directly behind a sleek black vintage muscle car accelerating down a sun-drenched multi-lane boulevard in Los Santos. Palm trees and commercial storefronts line the street, golden California afternoon sunlight casting long shadows. Authentic video game HUD elements subtly visible in the corners including a circular mini-map and white digital speedometer. High-contrast cinematic video game engine lighting with asphalt heat distortion.` |

---

## 4. Карта воркфлоу в ComfyUI

Все компоненты сохранены в папке `ComfyUI/user/default/workflows/`:

1. **`qwen_2_1_resolution.json` (Базовый T2I-воркфлоу)**:
   * Используется для **90% задач**: фото, арт, манга с баблами, персонажные листы, изолированные объекты, игры.
   * Имеет ноду **`📐 Qwen Aspect Ratio & Resolution`** для выбора пропорций (16:9 Landscape, 9:16 Stories, 1:1 Square, 21:9 Cinema, Full HD).
   * Время генерации: **~60 секунд**.
2. **`qwen_2_1_multiref.json` (Воркфлоу с референсными изображениями)**:
   * Используется для **Virtual Try-On**, объединения людей из разных фото, переноса персонажей и дизайна по референсу.
   * Имеет выделенные ноды `LoadImage`:
     * `Ref 1`: Человек / Персонаж
     * `Ref 2`: Одежда / Предмет / Стиль
   * VAE подключен напрямую к энкодеру для сжатия референсов.
3. **`qwen_2_1_ready_workflow.json` (Эталонный бэкап)**:
   * Неизменяемый резервный файл первоначальной настройки.