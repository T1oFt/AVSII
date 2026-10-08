#pragma once
#include "cuda_utils.cuh"

namespace student {
// Sort by increasing key, preserving all pairs. Stability for equal keys is not required.
// All pointers refer to GPU memory. Inputs are read-only; output is NOT initialized.
// Define your __global__ kernels here. Launch them in CUDA stream 0.
// Use threads to configure the block size. Use CUDA_CHECK for runtime calls.
inline void sort_by_key(const int* keys, const float* values, int* out_keys, float* out_values,
                        std::size_t n, int threads) {
    throw std::logic_error("TODO: implement student::sort_by_key in student/sort.cuh");
}
} // namespace student
