
import csv
import random
import time

order = []
with open(r"C:\Users\dhaks\Hexaware-DhaksitaR-FleetFlow\Daily Assessments\Day 1\order.csv", "r") as file:
    reader = csv.DictReader(file)
    for row in reader:
        order.append(row)
def linear_search(order, target):
    for order in order:
        if int(order["orderId"]) == target:
            return order
    return None

def binary_search(order, target):
    low = 0
    high = len(order) - 1

    while low <= high:
        mid = (low + high) // 2
        current = int(order[mid]["orderId"])

        if current == target:
            return order[mid]
        elif current < target:
            low = mid + 1
        else:
            high = mid - 1

    return None

order.sort(key=lambda x: int(x["orderId"]))

target = int(order[len(order) // 2]["orderId"])

start = time.perf_counter()
result1 = linear_search(order, target)
linear_time = time.perf_counter() - start

start = time.perf_counter()
result2 = binary_search(order, target)
binary_time = time.perf_counter() - start

print("Order ID:", target)
print("Linear Search Result:", result1)
print("Binary Search Result:", result2)

print("Linear Search Time:", linear_time)
print("Binary Search Time:", binary_time)
