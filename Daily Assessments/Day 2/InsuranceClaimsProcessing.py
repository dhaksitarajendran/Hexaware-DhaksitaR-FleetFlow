
import time

class HashTable:
    def __init__(self, size):
        self.size = size
        self.table = [[] for _ in range(size)]

    def hash_function(self, key):
        return sum(ord(c) for c in key) % self.size

    def insert(self, key, value):
        index = self.hash_function(key)
        self.table[index].append((key, value))

    def search(self, key):
        index = self.hash_function(key)

        for k, v in self.table[index]:
            if k == key:
                return v

        return None


# Demonstrate collision
ht = HashTable(5)

ht.insert("SKU1", "Laptop")
ht.insert("SKU6", "Mobile")

print("Collision Table:", ht.table)
print("Search SKU1:", ht.search("SKU1"))
print("Search SKU6:", ht.search("SKU6"))


# Compare with built-in dictionary
custom = HashTable(200003)
builtin = {}

for i in range(100000):
    sku = "SKU" + str(i)
    custom.insert(sku, "Product" + str(i))
    builtin[sku] = "Product" + str(i)

target = "SKU99999"

start = time.perf_counter()
custom.search(target)
custom_time = time.perf_counter() - start

start = time.perf_counter()
builtin.get(target)
builtin_time = time.perf_counter() - start

print("Custom Hash Table:", custom_time)
print("Built-in Dictionary:", builtin_time)
