import std;
import matrix;
import random;

extern "C" float multiply_cuda(const double* A, const double* B, double* C,
                               int N, int block_size);

int main(int argc, char** argv) {
  try {
    if (argc < 5) {
      throw std::invalid_argument(
          "Usage: ./lab4 <path_A> <path_B> <path_res> <block_size>");
    }

    std::string path_a = argv[1];
    std::string path_b = argv[2];
    std::string path_res = argv[3];

    int block_size = std::stoi(argv[4]);

    if (block_size != 8 && block_size != 16 && block_size != 32) {
      throw std::invalid_argument("block_size must be 8 or 16 or 32");
    }

    square_matrix<double> a(1);
    square_matrix<double> b(1);

    a.load_binary(path_a);
    b.load_binary(path_b);

    if (a.size() != b.size()) {
      throw std::invalid_argument("matrix dimensions must match");
    }

    square_matrix<double> res(a.size());

    float kernel_execution_time_ms =
        multiply_cuda(a.data(), b.data(), res.data(), a.size(), block_size);

    res.save_binary(path_res);

    std::println("Block size: {}", block_size);
    std::println("Kernel execution time: {} ms", kernel_execution_time_ms);
  } catch (const std::exception& e) {
    std::cerr << e.what() << '\n';
    return 1;
  }

  return 0;
}