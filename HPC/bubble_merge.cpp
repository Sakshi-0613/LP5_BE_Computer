#include <iostream>
#include <omp.h>
using namespace std;

// ================= SWAP =================
void swapValues(int &a, int &b)
{
    int temp = a;
    a = b;
    b = temp;
}

// ================= BUBBLE SORT =================

// Sequential Bubble Sort
void bubbleSortSequential(int arr[], int n)
{
    for (int i = 0; i < n - 1; i++)
    {
        for (int j = 0; j < n - i - 1; j++)
        {
            if (arr[j] > arr[j + 1])
                swapValues(arr[j], arr[j + 1]);
        }
    }
}

// Parallel Bubble Sort (Odd-Even)
void bubbleSortParallel(int arr[], int n)
{
#pragma omp parallel
    {
        for (int i = 0; i < n; i++)
        {
#pragma omp for
            for (int j = 0; j < n - 1; j += 2)
            {
                if (arr[j] > arr[j + 1])
                    swapValues(arr[j], arr[j + 1]);
            }

#pragma omp for
            for (int j = 1; j < n - 1; j += 2)
            {
                if (arr[j] > arr[j + 1])
                    swapValues(arr[j], arr[j + 1]);
            }
        }
    }
}

// ================= MERGE SORT =================

// Merge function (your version)
void merge(int arr[], int l, int m, int r)
{
    int n1 = m - l + 1; //size of array left
    int n2 = r - m; //right array size

    int *L = new int[n1];
    int *R = new int[n2];

    for(int i = 0; i < n1; i++)
        L[i] = arr[l + i];

    for(int j = 0; j < n2; j++)
        R[j] = arr[m + 1 + j];

    int i = 0, j = 0, k = l;

    while(i < n1 && j < n2)
    {
        if(L[i] <= R[j])
            arr[k++] = L[i++];
        else
            arr[k++] = R[j++];
    }

    while(i < n1)
        arr[k++] = L[i++];

    while(j < n2)
        arr[k++] = R[j++];

    delete[] L;
    delete[] R;
}

// Sequential Merge Sort
void mergeSortSequential(int arr[], int l, int r)
{
    if (l < r)
    {
        int m = (l + r) / 2;
        mergeSortSequential(arr, l, m);
        mergeSortSequential(arr, m + 1, r);
        merge(arr, l, m, r);
    }
}

// Parallel Merge Sort
void mergeSortParallel(int arr[], int l, int r)
{
    if (l < r)
    {
        int m = (l + r) / 2;

        #pragma omp parallel sections
        {
            #pragma omp section
            mergeSortParallel(arr, l, m);

            #pragma omp section
            mergeSortParallel(arr, m + 1, r);
        }

        merge(arr, l, m, r);
    }
}

// ================= PRINT =================
void printArray(int arr[], int n)
{
    for (int i = 0; i < n; i++)
        cout << arr[i] << " ";
    cout << endl;
}

// ================= MAIN =================
int main()
{
    int n;
    cout << "Enter number of elements: ";
    cin >> n;

    int *arr = new int[n];
    int *arr2 = new int[n];
    int *arr3 = new int[n];
    int *arr4 = new int[n];

    cout << "Enter elements:\n";
    for (int i = 0; i < n; i++)
    {
        cin >> arr[i];
        arr2[i] = arr[i];
        arr3[i] = arr[i];
        arr4[i] = arr[i];
    }

    // Bubble Sequential
    double start1 = omp_get_wtime();
    bubbleSortSequential(arr, n);
    double end1 = omp_get_wtime();

    // Bubble Parallel
    double start2 = omp_get_wtime();
    bubbleSortParallel(arr2, n);
    double end2 = omp_get_wtime();

    // Merge Sequential
    double start3 = omp_get_wtime();
    mergeSortSequential(arr3, 0, n - 1);
    double end3 = omp_get_wtime();

    // Merge Parallel
    double start4 = omp_get_wtime();
    mergeSortParallel(arr4, 0, n - 1);
    double end4 = omp_get_wtime();

    // Output
    cout << "\nBubble Sorted (Sequential): ";
    printArray(arr, n);

    cout << "Bubble Sorted (Parallel): ";
    printArray(arr2, n);

    cout << "\nMerge Sorted (Sequential): ";
    printArray(arr3, n);

    cout << "Merge Sorted (Parallel): ";
    printArray(arr4, n);

    cout << "\n\nTime Bubble Sequential: " << (end1 - start1);
    cout << "\nTime Bubble Parallel: " << (end2 - start2);

    cout << "\nTime Merge Sequential: " << (end3 - start3);
    cout << "\nTime Merge Parallel: " << (end4 - start4);

    return 0;
}

// g++ -fopenmp bubble_merge.cpp -o bubble_merge
// ./bubble_merge
