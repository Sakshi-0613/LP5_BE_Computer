#include <iostream>
#include <omp.h>
using namespace std;

int main() {
    int n, a[100];

    // Take number of elements from user
    cout << "Enter number of elements: ";
    cin >> n;

    // Check for invalid input
    if(n <= 0 || n > 100) {
        cout << "Invalid input. Please enter value between 1 and 100.";
        return 0;
        //2. Returns control to the OS 0 → means program ended successfully
        //Non-zero → usually means error (but not mandatory in simple programs)
        //If you remove it: Program will continue execution
    }

    // Take array elements as input
    cout << "Enter " << n << " elements:\n";
    for(int i = 0; i < n; i++) {
        cin >> a[i];
    }

    // Initialize variables for reduction
    int sum = 0;              // To store total sum
    int min_val = a[0];   // start with first element
    int max_val = a[0];   // start with first element
    /*
        Parallel Reduction using OpenMP:
        - reduction(+:sum) → adds values safely across threads
        - reduction(min:min_val) → finds minimum value
        - reduction(max:max_val) → finds maximum value

        Each thread works on part of the array and results are combined at the end.
    */
    #pragma omp parallel for reduction(+:sum) reduction(min:min_val) reduction(max:max_val)
    for(int i = 0; i < n; i++) 
    {
        sum += a[i];        // Add elements for sum
        min_val = min(min_val, a[i]); // OpenMP internally finds minimum
        max_val = max(max_val, a[i]); // OpenMP internally finds maximum
    }
       /*can use this as well:
            if (a[i] < min_val)
                min_val = a[i];

            if (a[i] > max_val)
                max_val = a[i];
        */

    // Calculate average
    double avg = (double)sum / n;

    // Display results
    cout << "\nSum: " << sum;
    cout << "\nMinimum: " << min_val;
    cout << "\nMaximum: " << max_val;
    cout << "\nAverage: " << avg;
    cout << "\nNumber of threads used: " << omp_get_max_threads(); // to check number of threads used. OpenMP decides automatically, Usually = number of CPU cores

    return 0;
}

/* 

we can also specific number of thredsa using following : 
export OMP_NUM_THREADS=4   // Linux
set OMP_NUM_THREADS=4      // Windows

on ubuntu : g++ -fopenmp file.cpp -o file
./file

on windows : 
g++ -fopenmp file.cpp -o file.exe
./file

sample input : Enter number of elements: 5
Enter elements:
5 2 9 1 3

output : Sum: 20
Minimum: 1
Maximum: 9
Average: 4
*/