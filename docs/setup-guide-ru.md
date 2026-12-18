### Разбор инструкции простыми словами

  В инструкции со страницы модели описана современная модульная схема работы генеративных нейросетей:

  1. Почему модель разбита на три части:
      • Диффузионная модель (трансформер) — qwen-image-2.1-UC-Q4_K_M.gguf (~4.6 GB). Это сам «художник». GGUF с
      квантованием Q4_K_M сжимает веса до 4 бит, уменьшая объём почти в 4 раза без заметной потери качества.
      • Text Encoder (CLIP/LLM) — qwen3vl_8b_int8_convrot.safetensors (~8.7 GB). Это «мозг переводчика» на базе
      архитектуры Qwen3-VL (8B параметров). Он понимает сложные текстовые запросы на естественном языке и преобразует
      их в векторы для диффузионной модели.
      • VAE (Autoencoder) — qwen_image_2.1_vae_bf16.safetensors (~675 MB). Превращает латентное математическое
      представление в финальные пиксели картинки (PNG).
  2. Как это оптимально работает на твоём железе:
      • GPU: AMD Radeon RX 7800 XT (16 GB VRAM).
      • RAM: 32 GB оперативной памяти.
      • Распределение памяти: GGUF-модель (~4.6 GB) полностью загружается в ультрабыструю видеопамять (VRAM),
      обеспечивая максимальную скорость генерации на архитектуре AMD RDNA3. Текстовый энкодер (~8.7 GB) ComfyUI
      помещает в системную оперативную память (RAM), запуская его ровно один раз на старте промпта. Видеопамять
      свободна, вылеты по OOM (нехватке памяти) исключены.
  3. Почему нужен форк leejet/ComfyUI-GGUF:
      • В старом плагине city96/ComfyUI-GGUF архитектура Qwen 2.1 Image не распознавалась (Unknown model
      architecture!). Форк leejet содержит нативную поддержку Qwen 2.1 Image и правильное чтение проекций Qwen3-VL.

  ──────
  ### Что было сделано «под ключ»:

  1. Развернут ComfyUI Portable для AMD:
      • Встроенный PyTorch (2.9.1+rocm7.2.1) с нативной поддержкой AMD ROCm 7.2 на Windows успешно протестирован и
      напрямую работает с твоей AMD Radeon RX 7800 XT (gfx1101).
  2. Установлена нода ComfyUI-GGUF:
      • Форк leejet/ComfyUI-GGUF склонирован в custom_nodes, в изолированное Python-окружение установлены библиотеки
      gguf и protobuf.
  3. Все файлы разложены по своим местам:
      • Диффузионная модель перемещена в: ComfyUI_windows_portable\ComfyUI\models\diffusion_models\qwen-image-2.1-UC-
      Q4_K_M.gguf
      • VAE загружен в: ComfyUI_windows_portable\ComfyUI\models\vae\qwen_image_2.1_vae_bf16.safetensors
      • Text Encoder загружен в: ComfyUI_windows_portable\ComfyUI\models\text_encoders\qwen3vl_8b_int8_convrot.
      safetensors
  4. Собран готовый воркфлоу:
      • Создан файл схемы qwen_2_1_image_gguf_workflow.json (также скопирован в пользовательские шаблоны ComfyUI).
      Все связи (UnetLoaderGGUF → CLIPLoader с типом qwen_image → VAELoader → KSampler → VAEDecode → SaveImage) уже
      правильно соединены.
  5. Создан ярлык запуска:
      • В корне папки создан файл start_comfyui.bat.
  6. Выполнен тестовый запуск (smoke test):
      • Сервер ComfyUI и все узлы стартуют без единой ошибки