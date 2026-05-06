#include <iostream>
#include <vector>
#include <queue>
#include <stack>
#include <omp.h>
using namespace std;

int n, m;
vector<int> adj[100];
bool visited[100];

void parallelBFS(int start)
{
    queue<int> q;
    q.push(start);
    visited[start] = true;

    cout << "Parallel BFS: ";
    while (!q.empty())
    {
        int node = q.front();
        q.pop();
        cout << node << " ";

#pragma omp parallel for
        for (int i = 0; i < adj[node].size(); i++)
        {
            int v = adj[node][i];
            if (!visited[v])
            {
#pragma omp critical
                {
                    if (!visited[v])
                    {
                        visited[v] = true;
                        q.push(v);
                    }
                }
            }
        }
    }
    cout << endl;
}

void parallelDFS(int start)
{
    stack<int> s;
    s.push(start);
    visited[start] = true;

    cout << "Parallel DFS: ";
    while (!s.empty())
    {
        int node = s.top();
        s.pop();
        cout << node << " ";

#pragma omp parallel for
        for (int i = 0; i < adj[node].size(); i++)
        {
            int v = adj[node][i];
            if (!visited[v])
            {
#pragma omp critical
                {
                    if (!visited[v])
                    {
                        visited[v] = true;
                        s.push(v);
                    }
                }
            }
        }
    }
    cout << endl;
}

int main()
{
    cout << "Enter vertices and edges: ";
    cin >> n >> m;

    cout << "Enter edges (u v):\n";
    for (int i = 0; i < m; i++)
    {
        int u, v;
        cin >> u >> v;
        adj[u].push_back(v);
        adj[v].push_back(u);
    }

    int start;
    cout << "Enter start vertex: ";
    cin >> start;

    // BFS
    fill(visited, visited + n, false);
    parallelBFS(start);

    // DFS
    fill(visited, visited + n, false);
    parallelDFS(start);

    return 0;
}

/*
g++ bfs_dfs.cpp -fopenmp -o bfs
./bfs


Expected Input
Enter vertices and edges: 5 4

Enter edges (u v):
0 1
0 2
1 3
2 4

Enter start vertex: 0
Expected Output
Parallel BFS: 0 1 2 3 4
Parallel DFS: 0 2 4 1 3
IMPORTANT NOTE

DFS output order may change slightly sometimes because:

#pragma omp parallel for

runs threads in parallel.

So outputs like:

0 1 3 2 4

or

0 2 4 1 3

can BOTH be correct.

# HEADER FILES

```cpp id="1rf2q4"
#include <iostream>
```

Used for:

* input/output
* `cin`
* `cout`

---

```cpp id="0jlwm9"
#include <vector>
```

# Data Structure Used:

## Vector

Dynamic array in C++ STL.

Used here:

```cpp id="6jlwm0"
vector<int> adj[100];
```

Purpose:

* store adjacency list of graph
* size can grow dynamically

Why vector used?

* easier insertion
* memory efficient for sparse graphs

Alternative:

* adjacency matrix
* linked list

---

```cpp id="4jlwmx"
#include <queue>
```

# Data Structure Used:

## Queue

FIFO:

```text id="jlwmc1"
First In First Out
```

Used in BFS.

Why?
Because BFS traverses:

# level by level

Operations:

```cpp id="jlwmf2"
push()
pop()
front()
empty()
```

---

```cpp id="jlwmw3"
#include <stack>
```

# Data Structure Used:

## Stack

LIFO:

```text id="jlwmv4"
Last In First Out
```

Used in DFS.

Why?
DFS goes:

# depth-wise

Operations:

```cpp id="jlwmh5"
push()
pop()
top()
empty()
```

---

```cpp id="jlwmq6"
#include <omp.h>
```

Used for:

# OpenMP parallel programming

Provides:

* multithreading support
* parallel execution

---

# GLOBAL VARIABLES

```cpp id="jlwmu7"
int n, m;
```

* `n` = number of vertices
* `m` = number of edges

---

```cpp id="jlwmj8"
vector<int> adj[100];
```

# Adjacency List Representation

Graph stored as adjacency list.

Example:

If edge:

```text id="jlwmr9"
0 -- 1
0 -- 2
```

Then:

```text id="jlwm0a"
adj[0] = {1,2}
adj[1] = {0}
adj[2] = {0}
```

Why adjacency list?

* memory efficient
* faster neighbor traversal

Alternative:

* adjacency matrix

---

```cpp id="jlwm3b"
bool visited[100];
```

Visited array tracks visited nodes.

Why needed?
To:

* avoid revisiting nodes
* prevent infinite loops in cyclic graphs

---

# PARALLEL BFS

```cpp id="jlwm6c"
void parallelBFS(int start)
```

BFS function starts traversal from starting node.

---

# QUEUE CREATION

```cpp id="jlwm9d"
queue<int> q;
```

Queue used because BFS follows:

# FIFO order

---

# INSERT START NODE

```cpp id="jlwmce"
q.push(start);
visited[start] = true;
```

Start node inserted into queue and marked visited.

Why mark visited immediately?
To avoid duplicate insertion.

---

# BFS LOOP

```cpp id="jlwmff"
while (!q.empty())
```

Runs until queue becomes empty.

Meaning:
all reachable nodes processed.

---

# REMOVE FRONT ELEMENT

```cpp id="jlwmig"
int node = q.front();
q.pop();
```

`front()`:
gets first element.

`pop()`:
removes first element.

---

# PARALLEL LOOP

```cpp id="jlwmlh"
#pragma omp parallel for
```

# What it does?

Splits loop iterations among multiple threads.

Different neighbors processed in parallel.

---

# ADJACENT NODE ACCESS

```cpp id="jlwmoi"
adj[node][i]
```

Gets ith neighbor of current node.

---

# VISITED CHECK

```cpp id="jlwmrj"
if (!visited[v])
```

Ensures node not processed again.

---

# CRITICAL SECTION

```cpp id="jlwmuk"
#pragma omp critical
```

# Why needed?

Multiple threads may try:

```cpp id="jlwmxl"
q.push(v)
```

simultaneously.

Critical section prevents:

# race condition

Only one thread enters at a time.

---

# PARALLEL DFS

```cpp id="jlwm0m"
void parallelDFS(int start)
```

DFS traversal function.

---

# STACK CREATION

```cpp id="jlwm3n"
stack<int> s;
```

Stack used because DFS follows:

# LIFO order

---

# PUSH START NODE

```cpp id="jlwm6o"
s.push(start);
```

Insert starting node into stack.

---

# DFS LOOP

```cpp id="jlwm9p"
while (!s.empty())
```

Runs until stack becomes empty.

---

# GET TOP ELEMENT

```cpp id="jlwmcq"
int node = s.top();
s.pop();
```

`top()`:
returns top element.

`pop()`:
removes top element.

---

# DFS PARALLEL LOOP

```cpp id="jlwmft"
#pragma omp parallel for
```

Processes neighboring nodes in parallel.

---

# MAIN FUNCTION

```cpp id="jlwmiu"
int main()
```

Program execution starts here.

---

# INPUT

```cpp id="jlwmlx"
cin >> n >> m;
```

User inputs:

* number of vertices
* number of edges

---

# EDGE INPUT

```cpp id="jlwmoy"
adj[u].push_back(v);
adj[v].push_back(u);
```

Adds edges in adjacency list.

Undirected graph:
both directions stored.

---

# RESET VISITED ARRAY

```cpp id="jlwmr0"
fill(visited, visited + n, false);
```

Sets all visited values to false.

Alternative:
manual loop.

---

# IMPORTANT VIVA QUESTIONS

# 1. Why queue used in BFS?

Because BFS traverses level-by-level using FIFO order.

---

# 2. Why stack used in DFS?

Because DFS follows depth-first traversal using LIFO order.

---

# 3. What is adjacency list?

Graph representation where each node stores list of neighbors.

---

# 4. Why adjacency list preferred?

* memory efficient
* better for sparse graphs

---

# 5. Difference between BFS and DFS?

| BFS        | DFS        |
| ---------- | ---------- |
| Level-wise | Depth-wise |
| Queue      | Stack      |
| FIFO       | LIFO       |

---

# 6. What is OpenMP?

API for parallel programming using multithreading.

---

# 7. Why `parallel for` used?

To execute loop iterations concurrently.

---

# 8. What is race condition?

When multiple threads access shared data simultaneously causing inconsistent results.

---

# 9. Why critical section used?

To prevent race conditions.

---

# 10. Time Complexity?

## BFS

```text id="jlwmu1"
O(V + E)
```

## DFS

```text id="jlwmx2"
O(V + E)
```

Where:

* V = vertices
* E = edges

---

# 11. Why visited array required?

To avoid revisiting nodes and infinite loops.

---

# 12. What happens if visited array removed?

Traversal may:

* repeat nodes
* enter infinite loop in cyclic graphs

---

# 13. Why outputs may vary slightly?

Because parallel threads may execute in different order.

*/