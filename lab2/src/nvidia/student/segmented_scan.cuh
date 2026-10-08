#pragma once
#include "cuda_utils.cuh"

namespace student {
// Adjacent equal keys form a segment. Reset the exclusive sum to 0 at each new segment.
// All pointers refer to GPU memory. Inputs are read-only; output is NOT initialized.
// Define your __global__ kernels here. Launch them in CUDA stream 0.
// Use threads to configure the block size. Use CUDA_CHECK for runtime calls.
inline void segmented_scan(const int* keys, const float* input, float* output,
                           std::size_t n, int threads) {
    throw std::logic_error("TODO: implement student::segmented_scan in student/segmented_scan.cuh");
}
} // namespace student
