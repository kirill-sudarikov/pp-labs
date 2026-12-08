cmake_minimum_required(VERSION 4.4.3)

project("lab-4" LANGUAGES CXX CUDA)

add_executable("${PROJECT_NAME}")

set(CMAKE_CUDA_STANDARD 17)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)

set_target_properties("${PROJECT_NAME}" PROPERTIES
  CUDA_ARCHITECTURES "native"
  CUDA_SEPARABLE_COMPILATION ON
)

target_compile_features("${PROJECT_NAME}" PUBLIC cxx_std_23)
target_sources("${PROJECT_NAME}"
    PRIVATE
      "main.cpp"
      "kernel.cu"
      PRIVATE FILE_SET "modules" TYPE CXX_MODULES FILES
      "matrix.cppm"
      "random.cppm"
)