
from collections import deque

graph = {
    "Cart": ["Pricing"],
    "Pricing": ["Inventory"],
    "Inventory": ["Shipping"],
    "Shipping": [],
    "Payment": ["Inventory"]
}


# Topological sorting using BFS (Kahn's Algorithm)
def topological_sort(graph):
    indegree = {node: 0 for node in graph}

    for node in graph:
        for neighbor in graph[node]:
            indegree[neighbor] += 1

    queue = deque(
        [node for node in indegree if indegree[node] == 0]
    )

    result = []

    while queue:
        node = queue.popleft()
        result.append(node)

        for neighbor in graph[node]:
            indegree[neighbor] -= 1

            if indegree[neighbor] == 0:
                queue.append(neighbor)

    if len(result) != len(graph):
        print("Circular dependency detected!")
    else:
        print("Deployment Order:", result)


topological_sort(graph)


# Test circular dependency
cyclic_graph = {
    "Cart": ["Pricing"],
    "Pricing": ["Inventory"],
    "Inventory": ["Cart"]
}

topological_sort(cyclic_graph)
