#include <cstddef>
#include <cuda_runtime.h>
#include <stdexcept>

template <int BLOCK_SIZE>
__global__ void matrixMulShared(const double* A, const double* B, double* C,
                                int N) {
  __shared__ double bA[BLOCK_SIZE][BLOCK_SIZE];
  __shared__ double bB[BLOCK_SIZE][BLOCK_SIZE];

  int tx = threadIdx.x;
  int ty = threadIdx.y;

  int row = blockIdx.y * BLOCK_SIZE + ty;
  int col = blockIdx.x * BLOCK_SIZE + tx;

  double sum = 0.0;

  int numTiles = (N + BLOCK_SIZE - 1) / BLOCK_SIZE;

  for (int t = 0; t < numTiles; ++t) {
    int tiledCol = t * BLOCK_SIZE + tx;

    if (row < N && tiledCol < N) {
      bA[ty][tx] = A[row * N + tiledCol];
    } else {
      bA[ty][tx] = 0.0;
    }

    int tiledRow = t * BLOCK_SIZE + ty;

    if (tiledRow < N && col < N) {
      bB[ty][tx] = B[tiledRow * N + col];
    } else {
      bB[ty][tx] = 0.0;
    }

    __syncthreads();

    for (int k = 0; k < BLOCK_SIZE; ++k) {
      sum += bA[ty][k] * bB[k][tx];
    }

    __syncthreads();
  }

  if (row < N && col < N) {
    C[row * N + col] = sum;
  }
}

extern "C" float multiply_cuda(const double* A, const double* B, double* C,
                               int N, int block_size) {
  std::size_t bytes = static_cast<std::size_t>(N) * N * sizeof(double);

  double* d_A = nullptr;
  cudaMalloc((void**)&d_A, bytes);
  double* d_B = nullptr;
  cudaMalloc((void**)&d_B, bytes);
  double* d_C = nullptr;
  cudaMalloc((void**)&d_C, bytes);

  cudaMemcpy((void*)d_A, (const void*)A, bytes, cudaMemcpyHostToDevice);
  cudaMemcpy((void*)d_B, (const void*)B, bytes, cudaMemcpyHostToDevice);

  dim3 block(block_size, block_size);
  dim3 grid((N + block_size - 1) / block_size,
            (N + block_size - 1) / block_size);

  cudaEvent_t start, stop;
  cudaEventCreate(&start);
  cudaEventCreate(&stop);

  switch (block_size) {
  case 8:
    matrixMulShared<8><<<grid, block>>>(d_A, d_B, d_C, N);
    cudaEventRecord(start);
    matrixMulShared<8><<<grid, block>>>(d_A, d_B, d_C, N);
    cudaEventRecord(stop);
    break;
  case 16:
    matrixMulShared<16><<<grid, block>>>(d_A, d_B, d_C, N);
    cudaEventRecord(start);
    matrixMulShared<16><<<grid, block>>>(d_A, d_B, d_C, N);
    cudaEventRecord(stop);
    break;
  case 32:
    matrixMulShared<32><<<grid, block>>>(d_A, d_B, d_C, N);
    cudaEventRecord(start);
    matrixMulShared<32><<<grid, block>>>(d_A, d_B, d_C, N);
    cudaEventRecord(stop);
    break;
  }

  cudaEventSynchronize(stop);
  float ms = 0.0f;
  cudaEventElapsedTime(&ms, start, stop);

  cudaMemcpy((void*)C, (const void*)d_C, bytes, cudaMemcpyDeviceToHost);

  cudaEventDestroy(start);
  cudaEventDestroy(stop);

  cudaFree(d_A);
  cudaFree(d_B);
  cudaFree(d_C);

  return ms;
}