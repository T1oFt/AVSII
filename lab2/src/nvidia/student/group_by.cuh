#pragma once
#include "cuda_utils.cuh"

namespace student {
// Sorted inputs; output size na + nb. Stable merge: A precedes B for equal keys.
// All pointers refer to GPU memory. Inputs are read-only; output is NOT initialized.
// Define your __global__ kernels here. Launch them in CUDA stream 0.
// Use threads to configure the block size. Use CUDA_CHECK for runtime calls.
inline void merge_by_key(const int* a_keys, const float* a_values, std::size_t na,
                         const int* b_keys, const float* b_values, std::size_t nb,
                         int* out_keys, float* out_values, int threads) {
    throw std::logic_error("TODO: implement student::merge_by_key in student/group_by.cuh");
}
} // namespace student
