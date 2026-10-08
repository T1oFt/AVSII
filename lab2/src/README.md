# ЛР2. Базовые параллельные примитивы на GPU

Основной документ: [lab2.pdf](lab2.pdf). Его текст также доступен в [lab2.md](lab2.md).

Выполняется **один назначенный алгоритм**. Этот архив рассчитан на NVIDIA/CUDA: Linux, Windows с WSL2 или выделенная GPU-машина.

## Быстрый старт

Нужны CUDA Toolkit с `nvcc` и Thrust, NVIDIA-драйвер, C++17-компилятор, CMake >= 3.20, GoogleTest и Python 3. Для Ubuntu/Debian инструменты устанавливаются командой (CUDA и драйвер отдельно):

```bash
sudo apt update
sudo apt install build-essential cmake libgtest-dev python3 unzip
```

Все следующие команды — из корня распакованного `lab2/`.

```bash
mkdir -p build results
nvcc -std=c++17 nvidia/tools/device_info.cu -o build/device_info
./build/device_info
```

Перенесите своё значение `CMAKE_CUDA_ARCHITECTURES` из вывода в `ARCH`. Пример ниже подходит **только** для compute capability 8.9:

```bash
ARCH=89
ALG=reduce
cmake -S nvidia -B build \
  -DCMAKE_CUDA_ARCHITECTURES="$ARCH" \
  -DLAB_ALGORITHM="$ALG" -DCMAKE_BUILD_TYPE=Release
cmake --build build -j2
./build/gtest/test_${ALG} --gtest_filter='CPU.*:Reference.*'
```

Допустимые `ALG`: `reduce`, `prefix_sum`, `segmented_scan`, `group_by` (merge by key), `sort`, `histogram`.

## Что реализовать

Заполнить **только** `nvidia/student/<ALG>.cuh`. Функция подключена к проверкам и замерам; сигнатуру менять не нужно. Входы находятся на GPU и доступны только для чтения; выходные буферы выделены, но не инициализированы. Собственные kernels запускаются в stream 0. Готовые решения и вызовы Thrust в заготовках отсутствуют.

CPU/Thrust-эталоны и тестовую инфраструктуру изменять не нужно. В установленном CUDA Toolkit, Thrust и GoogleTest ничего не редактируется.

До реализации проверки `Student.*` сообщают `TODO: implement ...`. После реализации:

```bash
cmake --build build -j2
./build/gtest/test_${ALG} --gtest_output=xml:results/tests.xml
ctest --test-dir build --output-on-failure
```

GoogleTest работает локально и не требует Google-аккаунта. Зависимости устанавливаются заранее; CMake не скачивает их автоматически.

## Измерения

```bash
./build/benchmark/bench_${ALG} --help
./build/benchmark/bench_${ALG} \
  --n 65536 --threads 256 --repeat 10 \
  --impl all --csv results/baseline.csv
python3 scripts/run_series.py \
  --exe build/benchmark/bench_${ALG} --out results/series.csv
python3 scripts/summarize.py \
  --csv results/series.csv --out results/summary.csv
```

Таймеры, прогрев, повторные запуски, проверка результатов и запись CSV уже реализованы. При некорректном результате данный запуск не дописывается в CSV. Для отдельной серии используйте новое имя файла. В `lab2.md` определены измеряемые интервалы и требования к отчёту.

## Состав

- `nvidia/student/` — шесть заготовок, реализуется одна.
- `nvidia/include/` — данные, CPU/Thrust-эталоны, проверка и работа с GPU-памятью.
- `nvidia/gtest/` — локальные проверки выбранного алгоритма.
- `nvidia/benchmark/` — программа измерения выбранного алгоритма.
- `nvidia/tools/` — получение характеристик GPU.
- `scripts/` — серия экспериментов и сводка CSV; используется стандартная библиотека Python.

`build/` и `results/` создаются во время работы. Архив не содержит решений студенческих вариантов, готовых исполняемых файлов, сторонних библиотек или результатов экспериментов.
