/*
 * CUDA Addition of Two Large Vectors
 *
 * Compile: nvcc vector_addition.cu -o vector_addition
 * Run:     ./vector_addition
 *
 * No input required.
 *
 * Expected Output:
 *   Sample Output:
 *   0 + 0 = 0
 *   1 + 2 = 3
 *   2 + 4 = 6
 *   3 + 6 = 9
 *   4 + 8 = 12
 */

#include <stdio.h>
#include <cuda.h>

#define N 1000000

__global__ void vectorAdd(int *A, int *B, int *C, int n)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n)
        C[i] = A[i] + B[i];
}

int main()
{
    int *h_A, *h_B, *h_C, *d_A, *d_B, *d_C;
    int size = N * sizeof(int);

    h_A = (int *)malloc(size);
    h_B = (int *)malloc(size);
    h_C = (int *)malloc(size);

    for (int i = 0; i < N; i++)
    {
        h_A[i] = i;
        h_B[i] = i * 2;
    }

    cudaMalloc((void **)&d_A, size);
    cudaMalloc((void **)&d_B, size);
    cudaMalloc((void **)&d_C, size);

    cudaMemcpy(d_A, h_A, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, h_B, size, cudaMemcpyHostToDevice);

    int threadsPerBlock = 256;
    int blocksPerGrid = (N + threadsPerBlock - 1) / threadsPerBlock;

    vectorAdd<<<blocksPerGrid, threadsPerBlock>>>(d_A, d_B, d_C, N);

    cudaMemcpy(h_C, d_C, size, cudaMemcpyDeviceToHost);

    printf("Sample Output:\n");
    for (int i = 0; i < 5; i++)
        printf("%d + %d = %d\n", h_A[i], h_B[i], h_C[i]);

    cudaFree(d_A);
    cudaFree(d_B);
    cudaFree(d_C);
    free(h_A);
    free(h_B);
    free(h_C);

    return 0;
}

/*
# PURPOSE OF PROGRAM

This CUDA program performs:

# Vector Addition

Formula:
C[i] = A[i] + B[i]

using:

# GPU parallel processing

instead of CPU sequential execution.

---

# HEADER FILES

```cpp id="c0jlwm"
#include <stdio.h>
```

Used for:

* `printf()`

---

```cpp id="f3jlwm"
#include <cuda.h>
```

Provides CUDA functions:

* `cudaMalloc`
* `cudaMemcpy`
* kernel launch support

---

# VECTOR SIZE

```cpp id="i6jlwm"
#define N 1000000
```

Vector contains:

```text id="l9jlwm"
1,000,000 elements
```

Large size used to demonstrate:

# GPU parallelism benefits

---

# CUDA KERNEL FUNCTION

```cpp id="o2jlwm"
__global__ void vectorAdd(...)
```

# What is `__global__`?

Marks function as:

# CUDA kernel

Meaning:

* function runs on GPU
* called from CPU

---

# PARAMETERS

```cpp id="r5jlwm"
int *A, int *B, int *C
```

Pointers to vectors:

* A → first vector
* B → second vector
* C → result vector

---

```cpp id="u8jlwm"
int n
```

Stores vector size.

---

# THREAD INDEX CALCULATION

```cpp id="x1jlwm"
int i = blockIdx.x * blockDim.x + threadIdx.x;
```

# VERY IMPORTANT CUDA CONCEPT

Used to calculate:

# unique global index for each thread

---

# COMPONENTS

## blockIdx.x

Block number.

---

## blockDim.x

Number of threads in one block.

---

## threadIdx.x

Thread number inside block.

---

# WHY THIS FORMULA?

To ensure:

# every thread processes different vector element

Example:

* Thread 0 handles C[0]
* Thread 1 handles C[1]
* etc.

---

# VECTOR ADDITION

```cpp id="0jlwm2"
C[i] = A[i] + B[i];
```

Each thread computes:

# one vector element

in parallel.

---

# BOUNDARY CHECK

```cpp id="3jlwm5"
if (i < n)
```

Why needed?

Some extra threads may get created.

Prevents:

# out-of-bounds memory access

---

# MAIN FUNCTION

```cpp id="6jlwm8"
int main()
```

Program execution starts here.

---

# POINTER VARIABLES

```cpp id="9jlwmb"
int *h_A, *h_B, *h_C
```

# Host Memory (CPU)

Prefix:

```text id="cjlwmc"
h_
```

means:

# host variables

---

```cpp id="fjlwmd"
int *d_A, *d_B, *d_C
```

# Device Memory (GPU)

Prefix:

```text id="ijlwme"
d_
```

means:

# device/GPU variables

---

# VECTOR SIZE IN BYTES

```cpp id="ljlwmf"
int size = N * sizeof(int);
```

Calculates memory size required.

Example:

```text id="ojlwmg"
1000000 × 4 bytes
```

because integer usually takes:

```text id="rjlwmh"
4 bytes
```

---

# HOST MEMORY ALLOCATION

```cpp id="ujlwmi"
malloc(size)
```

Allocates memory on CPU.

---

# INITIALIZE VECTORS

```cpp id="xjlwmj"
h_A[i] = i;
h_B[i] = i * 2;
```

Example:

| A | B |
| - | - |
| 0 | 0 |
| 1 | 2 |
| 2 | 4 |

---

# GPU MEMORY ALLOCATION

```cpp id="0jlwmk"
cudaMalloc(...)
```

Allocates memory on:

# GPU

Equivalent to:

```cpp id="3jlwml"
malloc()
```

but for CUDA device memory.

---

# COPY DATA CPU → GPU

```cpp id="6jlwmm"
cudaMemcpy(... cudaMemcpyHostToDevice)
```

Transfers vectors:

```text id="9jlwmn"
Host → Device
```

because GPU cannot directly access CPU memory.

---

# THREADS PER BLOCK

```cpp id="cjlwmo"
int threadsPerBlock = 256;
```

Each block contains:

```text id="fjlwmp"
256 threads
```

---

# BLOCKS PER GRID

```cpp id="ijlwmq"
int blocksPerGrid =
(N + threadsPerBlock - 1) / threadsPerBlock;
```

Calculates required number of blocks.

Why?
To ensure:
all vector elements get assigned threads.

---

# KERNEL LAUNCH

```cpp id="ljlwmr"
vectorAdd<<<blocksPerGrid, threadsPerBlock>>>(...)
```

CUDA launch syntax:

```cpp id="ojlwms"
kernel<<<blocks, threads>>>
```

Meaning:

* multiple blocks created
* each block contains multiple threads

All execute in parallel.

---

# COPY RESULT GPU → CPU

```cpp id="rjlwmt"
cudaMemcpy(h_C, d_C, size, cudaMemcpyDeviceToHost)
```

Copies result vector:

```text id="ujlwmu"
GPU → CPU
```

Needed because:
CPU prints output.

---

# DISPLAY OUTPUT

```cpp id="xjlwmv"
printf("%d + %d = %d\n", ...)
```

Displays sample vector addition results.

---

# FREE GPU MEMORY

```cpp id="0jlwmw"
cudaFree(d_A)
```

Releases GPU memory.

Why?
To prevent:

# GPU memory leaks

---

# FREE CPU MEMORY

```cpp id="3jlwmx"
free(h_A)
```

Releases CPU memory.

---

# IMPORTANT CUDA TERMS

| Term   | Meaning              |
| ------ | -------------------- |
| Host   | CPU                  |
| Device | GPU                  |
| Kernel | GPU function         |
| Thread | Small execution unit |
| Block  | Group of threads     |
| Grid   | Collection of blocks |

---

# VERY IMPORTANT VIVA QUESTIONS

# 1. Why CUDA used?

To perform parallel computation on GPU.

---

# 2. What is kernel function?

GPU function executed in parallel.

---

# 3. Why `__global__` used?

Marks function executable on GPU and callable from CPU.

---

# 4. What is thread?

Smallest execution unit in CUDA.

---

# 5. Why thread indexing formula used?

To give each thread unique vector element.

---

# 6. What is block?

Group of threads.

---

# 7. Why boundary check used?

To avoid invalid memory access.

---

# 8. Difference between Host and Device?

| Host | Device |
| ---- | ------ |
| CPU  | GPU    |

---

# 9. What is `cudaMemcpy`?

Transfers data between CPU and GPU memory.

---

# 10. Why parallelism useful here?

Many vector additions performed simultaneously.

---

# 11. Why 256 threads per block?

Efficient and commonly used CUDA configuration.

---

# 12. Time Complexity?

Sequential:

```text id="6jlwmy"
O(N)
```

CUDA parallel:
effective execution faster due to simultaneous processing.

*/