#pragma once
#include "cuda_utils.cuh"

namespace student {
// output: bins integer counters. Bin = abs(int(10 * x)) % bins. Initialize all counters.
// All pointers refer to GPU memory. Inputs are read-only; output is NOT initialized.
// Define your __global__ kernels here. Launch them in CUDA stream 0.
// Use threads to configure the block size. Use CUDA_CHECK for runtime calls.
inline void histogram(const float* input, int* output, std::size_t n, int bins, int threads) {
    throw std::logic_error("TODO: implement student::histogram in student/histogram.cuh");
}
} // namespace student
