"""Host-side illustration of the reduction design; does not execute CUDA."""


def block_sum(values, block_size):
    shared = list(values) + [0] * (block_size - len(values))
    stride = block_size // 2
    while stride:
        for thread in range(stride):
            shared[thread] += shared[thread + stride]
        stride //= 2
    return shared[0]


small = [3, 1, 4, 2]
values = small + [0] * 28 + [5, 6, 7]
block_size = 32
partial = [block_sum(values[i:i + block_size], block_size)
           for i in range(0, len(values), block_size)]
answer = block_sum(partial, block_size)

print('Stage 3: reduction design')
print('CPU reference: std::accumulate(..., 0.0f)')
print(f'Known example: {small} -> {sum(small)}')
print('Host illustration; no CUDA kernels executed:')
print(f'N={len(values)}, B={block_size}')
print('Input: [3, 1, 4, 2] + 28 zeros + [5, 6, 7]')
print(f'Block 0: indices 0..31 -> {partial[0]}')
print(f'Block 1: indices 32..34 + 29 zeros -> {partial[1]}')
print(f'Next level: {partial} + 30 zeros -> {answer}')
print('Large-input plan, B=256:')
sizes = [1048576]
while sizes[-1] > 1:
    sizes.append((sizes[-1] + 255) // 256)
print(' -> '.join(map(str, sizes)))
print(f'{len(sizes) - 1} kernel launches; shared memory: 1024 bytes/block')
print('Student CUDA function is still a TODO (stage 4).')
