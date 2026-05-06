/*
 * CUDA Matrix Multiplication (A x B = C)
 *
 * Compile: nvcc matrix_mul.cu -o matrix_mul
 * Run:     ./matrix_mul
 *
 * No input required. A = 3x3, B = Identity matrix.
 *
 * Expected Output:
 *   Result Matrix:
 *   1 2 3
 *   4 5 6
 *   7 8 9
 */

#include <stdio.h>
#include <cuda.h>
#define N 3

__global__ void matrixMul(int A[N][N], int B[N][N], int C[N][N])
{
    int row = threadIdx.y;
    int col = threadIdx.x;

    int sum = 0;
    for (int k = 0; k < N; k++)
    {
        sum += A[row][k] * B[k][col];
    }
    C[row][col] = sum;
}

int main()
{
    int A[N][N], B[N][N], C[N][N];

    // Take input for Matrix A
    printf("Enter elements of Matrix A (%dx%d):\n", N, N);
    for (int i = 0; i < N; i++)
    {
        for (int j = 0; j < N; j++)
        {
            scanf("%d", &A[i][j]);
        }
    }

    // Take input for Matrix B
    printf("Enter elements of Matrix B (%dx%d):\n", N, N);
    for (int i = 0; i < N; i++)
    {
        for (int j = 0; j < N; j++)
        {
            scanf("%d", &B[i][j]);
        }
    }

    // Allocate device memory
    int (*d_A)[N], (*d_B)[N], (*d_C)[N];
    cudaMalloc((void **)&d_A, sizeof(int) * N * N);
    cudaMalloc((void **)&d_B, sizeof(int) * N * N);
    cudaMalloc((void **)&d_C, sizeof(int) * N * N);

    // Copy matrices to device
    cudaMemcpy(d_A, A, sizeof(int) * N * N, cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, B, sizeof(int) * N * N, cudaMemcpyHostToDevice);

    // Launch kernel
    dim3 threadsPerBlock(N, N);
    matrixMul<<<1, threadsPerBlock>>>(d_A, d_B, d_C);

    // Copy result back to host
    cudaMemcpy(C, d_C, sizeof(int) * N * N, cudaMemcpyDeviceToHost);

    // Display result
    printf("\nResult Matrix C = A × B:\n");
    for (int i = 0; i < N; i++)
    {
        for (int j = 0; j < N; j++)
        {
            printf("%d ", C[i][j]);
        }
        printf("\n");
    }

    // Free device memory
    cudaFree(d_A);
    cudaFree(d_B);
    cudaFree(d_C);

    return 0;
}

/*
# PURPOSE OF PROGRAM

This CUDA program performs:

# Matrix Multiplication

```text id="4hnf6j"
C = A × B
```

using:

# GPU parallel processing

instead of CPU sequential execution.

---

# HEADER FILES

```cpp id="rbyzmd"
#include <stdio.h>
```

Used for:

* `printf()`
* `scanf()`

input/output operations.

---

```cpp id="70fc6k"
#include <cuda.h>
```

Provides CUDA functions like:

* `cudaMalloc`
* `cudaMemcpy`
* kernel launching

Needed for GPU programming.

---

# DEFINE MATRIX SIZE

```cpp id="5e4g6d"
#define N 3
```

Matrix size:

```text id="kl0lzd"
3 × 3
```

Meaning:

* 3 rows
* 3 columns

---

# CUDA KERNEL FUNCTION

```cpp id="r7ah8v"
__global__ void matrixMul(...)
```

# What is `__global__`?

CUDA kernel function.

Meaning:

* runs on GPU
* called from CPU

---

# PARAMETERS

```cpp id="r0xjlwm"
int A[N][N], int B[N][N], int C[N][N]
```

Matrices:

* A → first matrix
* B → second matrix
* C → result matrix

---

# THREAD INDEXING

```cpp id="dqjlwm"
int row = threadIdx.y;
int col = threadIdx.x;
```

# What is `threadIdx`?

Built-in CUDA variable.

Each GPU thread gets:

* x coordinate
* y coordinate

Used to identify:
which matrix element thread should calculate.

---

Example:

For:

```text id="jlwm4r"
threadIdx.x = 1
threadIdx.y = 2
```

Thread calculates:

```text id="jlwm7s"
C[2][1]
```

---

# MATRIX MULTIPLICATION LOGIC

```cpp id="jlwmat"
for (int k = 0; k < N; k++)
```

Standard matrix multiplication formula:

For:

```text id="4g98mr"
C[i][j]
```

Formula:
C[i][j]=\sum_{k=0}^{N-1} A[i][k] \times B[k][j]

---

# EXPLANATION

Example:

```text id="jlwmdu"
C[0][0]
=
A[0][0]*B[0][0]
+
A[0][1]*B[1][0]
+
A[0][2]*B[2][0]
```

Each thread computes:

# one element of result matrix

---

# STORE RESULT

```cpp id="jspbf3"
C[row][col] = sum;
```

Stores computed matrix value.

---

# MAIN FUNCTION

```cpp id="3jlwmv"
int main()
```

Program execution starts here.

---

# HOST MATRICES

```cpp id="6jlwmw"
int A[N][N], B[N][N], C[N][N];
```

Matrices stored in:

# CPU memory (Host memory)

---

# INPUT MATRICES

```cpp id="9jlwmx"
scanf("%d", &A[i][j]);
```

User enters matrix values.

---

# DEVICE MEMORY POINTERS

```cpp id="cjlwmz"
int (*d_A)[N], (*d_B)[N], (*d_C)[N];
```

# What are these?

Pointers to:

# GPU memory (Device memory)

Prefix:

```text id="fjlwm0"
d_
```

means:
device/GPU variable.

---

# CUDA MEMORY ALLOCATION

```cpp id="ijlwm1"
cudaMalloc(...)
```

# What does it do?

Allocates memory on:

# GPU

Similar to:

```cpp id="ljlwm2"
malloc()
```

but specifically for CUDA device memory.

---

# WHY GPU MEMORY NEEDED?

GPU cannot directly access CPU variables.

So data must be copied to GPU memory first.

---

# COPY DATA TO GPU

```cpp id="ojlwm3"
cudaMemcpy(... cudaMemcpyHostToDevice)
```

# Meaning

Copies matrices:

```text id="rjlwm4"
CPU → GPU
```

Host:
CPU memory

Device:
GPU memory

---

# KERNEL LAUNCH

```cpp id="ujlwm5"
matrixMul<<<1, threadsPerBlock>>>(...)
```

# CUDA Launch Syntax

Format:

```cpp id="xjlwm6"
kernel<<<blocks, threads>>>
```

---

# THREAD CONFIGURATION

```cpp id="0jlwm7"
dim3 threadsPerBlock(N, N);
```

Creates:

```text id="3jlwm8"
3 × 3 threads
```

Total:

```text id="6jlwm9"
9 threads
```

Each thread computes:
one matrix element.

---

# WHY PARALLEL?

Instead of:

* one CPU calculating entire matrix sequentially

GPU:

* multiple threads compute simultaneously.

---

# COPY RESULT BACK

```cpp id="9jlwmb"
cudaMemcpy(C, d_C, ..., cudaMemcpyDeviceToHost)
```

Copies result:

```text id="cjlwmc"
GPU → CPU
```

Needed because:
CPU prints output.

---

# DISPLAY RESULT

```cpp id="fjlwmd"
printf("%d ", C[i][j]);
```

Prints final matrix.

---

# FREE GPU MEMORY

```cpp id="ijlwme"
cudaFree(d_A);
```

Releases GPU memory.

Why?
To avoid:

# memory leaks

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

Function executed on GPU.

---

# 3. Why `__global__` used?

Marks function as CUDA kernel callable from CPU and executable on GPU.

---

# 4. What is `cudaMalloc`?

Allocates memory on GPU.

---

# 5. Why `cudaMemcpy` used?

To transfer data between CPU and GPU memory.

---

# 6. Difference between Host and Device?

| Host | Device |
| ---- | ------ |
| CPU  | GPU    |

---

# 7. What does each thread compute?

One element of result matrix.

---

# 8. Why threadIdx used?

To identify thread position and corresponding matrix element.

---

# 9. Why parallelism helps?

Multiple matrix elements computed simultaneously → faster execution.

---

# 10. Time Complexity?

Sequential:

```text id="ljlwmf"
O(N³)
```

Parallel CUDA:
reduced effective computation time due to simultaneous execution.

---

# 11. Why `dim3` used?

To create multidimensional thread configuration.

---

# 12. Why free device memory?

To avoid GPU memory leakage.
*/