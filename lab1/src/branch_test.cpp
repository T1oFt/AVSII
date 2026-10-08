#include <algorithm>
#include <cstdint>
#include <iostream>
#include <random>
#include <string>
#include <vector>

// Compile with -fno-if-conversion -fno-if-conversion2 -fno-tree-vectorize
// to preserve a conditional branch in this loop.
__attribute__((noinline))
std::uint64_t accumulate(const std::vector<std::uint8_t>& conditions,
                         const std::vector<std::uint32_t>& data,
                         std::uint64_t sum) {
    for (std::size_t i = 0; i < conditions.size(); ++i) {
        if (conditions[i]) {
            sum += data[i];
        }
    }
    return sum;
}

int main(int argc, char** argv) {
    if (argc != 2 || (std::string(argv[1]) != "predictable" &&
                      std::string(argv[1]) != "random")) {
        std::cerr << "Usage: " << argv[0] << " predictable|random\n";
        return 1;
    }

    constexpr std::size_t n = 1'000'000;
    constexpr std::size_t repeats = 100;
    const std::string mode = argv[1];
    std::vector<std::uint8_t> conditions(n, 0);
    std::fill(conditions.begin(), conditions.begin() + n / 2, 1);
    std::vector<std::uint32_t> data(n, 1);

    // Generate conditions once, before the repeated test loop.
    if (mode == "random") {
        std::mt19937 generator(42);
        std::shuffle(conditions.begin(), conditions.end(), generator);
    }

    std::uint64_t sum = 0;
    for (std::size_t r = 0; r < repeats; ++r) {
        sum = accumulate(conditions, data, sum);
    }

    std::cout << "mode: " << mode << '\n'
              << "n: " << n << '\n'
              << "repeats: " << repeats << '\n'
              << "true conditions per pass: " << n / 2 << '\n'
              << "checksum: " << sum << '\n';
    return sum == (n / 2) * repeats ? 0 : 1;
}
