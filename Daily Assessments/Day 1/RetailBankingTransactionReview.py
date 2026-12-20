
transactions = [
    {"id": 104, "date": "2023-12-05 10:30:00", "amount": 500},
    {"id": 102, "date": "2023-12-03 09:15:00", "amount": 200},
    {"id": 105, "date": "2023-12-05 10:30:00", "amount": 800},
    {"id": 101, "date": "2023-12-01 08:00:00", "amount": 100},
    {"id": 103, "date": "2023-12-04 11:00:00", "amount": 300}
]


# 1. Insertion Sort
def insertion_sort(data):
    arr = data.copy()

    for i in range(1, len(arr)):
        key = arr[i]
        j = i - 1

        while j >= 0 and arr[j]["date"] > key["date"]:
            arr[j + 1] = arr[j]
            j -= 1

        arr[j + 1] = key

    return arr


# 2. Merge Sort
def merge_sort(data):
    if len(data) <= 1:
        return data

    mid = len(data) // 2

    left = merge_sort(data[:mid])
    right = merge_sort(data[mid:])

    return merge(left, right)


def merge(left, right):
    result = []

    while left and right:
        if left[0]["date"] <= right[0]["date"]:
            result.append(left.pop(0))
        else:
            result.append(right.pop(0))

    result.extend(left)
    result.extend(right)

    return result


# Display Insertion Sort
print("Insertion Sort:")
for t in insertion_sort(transactions):
    print(t)


# Display Merge Sort
print("\nMerge Sort:")
for t in merge_sort(transactions):
    print(t)
