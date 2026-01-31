
def dump_file(filename):
    with open(filename, 'r', encoding='utf-8', errors='ignore') as f:
        lines = f.readlines()
    print(f"Total lines: {len(lines)}")
    for i, line in enumerate(lines[:50]):
        print(f"{i}: {line.rstrip()}")

if __name__ == "__main__":
    dump_file("test_unit_fails.txt")
