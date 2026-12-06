def simpleCipher(encrypted, k):
    k = int(k) % 26
    decrypted = []
    for char in encrypted:
        position = ord(char) - ord('A')
        decrypted.append(chr((position - k) % 26 + ord('A')))
    return ''.join(decrypted)


if __name__ == '__main__':
    print(simpleCipher('VTAOG', 2))
    assert simpleCipher('VTAOG', 2) == 'TRYME'
    assert simpleCipher('ABC', 2) == 'YZA'
    assert simpleCipher('HELLO', 0) == 'HELLO'
    assert simpleCipher('VTAOG', 28) == 'TRYME'
