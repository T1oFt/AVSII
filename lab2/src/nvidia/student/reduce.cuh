#pragma once
#include "cuda_utils.cuh"

namespace student {
namespace detail {
// Every block produces one sum. Padding threads participate in all barriers.
__global__ void reduce_blocks(const float* input, float* partial, std::size_t n) {
    extern __shared__ float sums[];
    const unsigned int t = threadIdx.x;
    const std::size_t i = static_cast<std::size_t>(blockIdx.x) * blockDim.x + t;

    sums[t] = i < n ? input[i] : 0.0f;
    __syncthreads();

    for (unsigned int stride = blockDim.x / 2; stride > 0; stride /= 2) {
        if (t < stride) sums[t] += sums[t + stride];
        __syncthreads();
    }

    if (t == 0) partial[blockIdx.x] = sums[0];
}
} // namespace detail

// Input is read-only device memory; output is one uninitialized device float.
inline void reduce(const float* input, float* output, std::size_t n, int threads) {
    if (threads < 32 || threads > 512 || (threads & (threads - 1)) != 0)
        throw std::invalid_argument("threads must be 32, 64, 128, 256 or 512");

    if (n == 0) {
        CUDA_CHECK(cudaMemset(output, 0, sizeof(float)));
        return;
    }

    const auto block_size = static_cast<std::size_t>(threads);
    const auto shared_bytes = block_size * sizeof(float);
    const auto launch = [&](const float* in, float* out, std::size_t count) {
        const auto blocks = count / block_size + (count % block_size != 0);
        detail::reduce_blocks<<<blocks, threads, shared_bytes, 0>>>(in, out, count);
        CUDA_CHECK(cudaGetLastError());
    };

    if (n <= block_size) {
        launch(input, output, n);
        return;
    }

    const auto capacity = n / block_size + (n % block_size != 0);
    lab::DeviceBuffer<float> first(capacity), second(capacity);
    const float* current = input;
    float* next = first.data();
    auto remaining = n;

    while (remaining > block_size) {
        launch(current, next, remaining);
        remaining = remaining / block_size + (remaining % block_size != 0);
        current = next;
        next = next == first.data() ? second.data() : first.data();
    }

    // Stream 0 orders all levels. The last block overwrites the entire result.
    launch(current, output, remaining);
}
} // namespace student
