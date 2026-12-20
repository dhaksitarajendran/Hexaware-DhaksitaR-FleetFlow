
import random
import time

# Generate 20,000 patient IDs
patients = list(range(1001, 21001))

# Generate 1,000 search IDs
search_ids = random.sample(patients, 1000)


# Linear Search
def linear_search(data, target):
    for i in range(len(data)):
        if data[i] == target:
            return i
    return -1


# Binary Search
def binary_search(data, target):
    low = 0
    high = len(data) - 1

    while low <= high:
        mid = (low + high) // 2

        if data[mid] == target:
            return mid
        elif data[mid] < target:
            low = mid + 1
        else:
            high = mid - 1

    return -1


# Measure Linear Search
start = time.perf_counter()

for patient_id in search_ids:
    linear_search(patients, patient_id)

linear_time = time.perf_counter() - start


# Measure Binary Search
start = time.perf_counter()

for patient_id in search_ids:
    binary_search(patients, patient_id)

binary_time = time.perf_counter() - start


print("Linear Search Time:", linear_time)
print("Binary Search Time:", binary_time)
