#pragma once
#include "cuda_utils.cuh"

namespace student {
// input/output: n floats, separate buffers. Exclusive sum with initial value 0.
// All pointers refer to GPU memory. Inputs are read-only; output is NOT initialized.
// Define your __global__ kernels here. Launch them in CUDA stream 0.
// Use threads to configure the block size. Use CUDA_CHECK for runtime calls.
inline void exclusive_scan(const float* input, float* output, std::size_t n, int threads) {
    throw std::logic_error("TODO: implement student::exclusive_scan in student/prefix_sum.cuh");
}
} // namespace student
