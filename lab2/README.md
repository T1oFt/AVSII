# Лабораторная работа 2 — вариант 1 (Reduction)

Работа завершена в Google Colab на Tesla T4, CUDA 13.0, ARCH=75.

- [Отчёт по этапам 1–9](report.md).
- [Ответы на контрольные вопросы](control_questions_answers.md).
- [Разбор задания и теория](analysis.md).
- [Собственная CUDA-реализация](src/nvidia/student/reduce.cuh).
- `results/`: исходные CSV, сводки, XML, протоколы, скриншоты и графики.
- [Локальная копия выполненного ноутбука](lab2.ipynb).
- [Ноутбук Colab](https://colab.research.google.com/drive/1U0uOaWfyl_mHsQXQyr1U2xRFwaM29y1I).

## Воспроизведение

В Colab выбрать GPU. Загрузить папку `src` в `/content/lab2/src` (через zip), установить GoogleTest, определить compute capability и использовать соответствующий ARCH. Для измеренного Tesla T4:

```bash
apt-get update
apt-get install -y libgtest-dev
cd /content/lab2/src
cmake -S nvidia -B build -DALG=reduce -DARCH=75 -DCMAKE_BUILD_TYPE=Release
cmake --build build -j2
mkdir -p results
./build/tools/device_info
./build/gtest/test_reduce --gtest_output=xml:results/tests.xml
ctest --test-dir build --output-on-failure
compute-sanitizer --tool memcheck --leak-check full --error-exitcode 1 \
  ./build/gtest/test_reduce --gtest_filter=Student.KnownExample
./build/benchmark/bench_reduce --n 65536 --threads 256 --warmup 3 \
  --repeat 10 --seed 42 --impl all --csv results/baseline.csv
./build/benchmark/bench_reduce --n 65536 --threads 256 --warmup 3 \
  --repeat 30 --seed 42 --impl all --csv results/repeats.csv
python3 scripts/run_series.py --exe build/benchmark/bench_reduce \
  --sizes 1024 16384 65536 1048576 --blocks 32 64 128 256 512 \
  --repeat 10 --out results/series.csv
./build/benchmark/bench_reduce --pattern ones --n 65536 --threads 256 \
  --warmup 3 --repeat 10 --seed 42 --impl all --csv results/ones.csv
```

Для каждого CSV запустить `python3 scripts/summarize.py --csv results/NAME.csv --out results/NAME_summary.csv`. Использовать новые имена файлов при повторении: benchmark дописывает CSV, серия и сводка отклоняют существующий выходной файл. Не смешивать разные GPU и конфигурации.

Графики воспроизводятся скриптом `results/stage9/analyze_results.py` из корня `src`, где находятся измеренные CSV в `results/`; требуется Matplotlib (доступен в использованном Colab). В локальном комплекте выполнить скрипт из `lab2`.

Результат: 7/7 GoogleTest, 3/3 CTest, 0 ошибок memcheck на малом примере; 750 корректных измерений. При N=1048576 лучший измеренный Student B=128 дал ускорение 1.333× по полному времени, Thrust — 1.363×. Отчёт описывает границы метрик и ограничения этих выводов.
