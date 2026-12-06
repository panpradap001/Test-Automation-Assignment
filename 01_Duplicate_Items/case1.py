def find_duplicates(list_a, list_b):
    duplicates = []
    for item in list_a:
        if item in list_b and item not in duplicates:
            duplicates.append(item)
    return duplicates


if __name__ == '__main__':
    list_a = [1, 2, 3, 5, 6, 8, 9]
    list_b = [3, 2, 1, 5, 6, 0]

    result = find_duplicates(list_a, list_b)
    print(result)

    # assert result == [1, 2, 3, 5, 6]
