
def dump_file(filename):
    try:
        with open(filename, 'r', encoding='utf-16', errors='replace') as f:
            lines = f.readlines()
            print("Successfully read as UTF-16")
    except UnicodeError:
        print("UTF-16 failed, trying UTF-8")
        with open(filename, 'r', encoding='utf-8', errors='replace') as f:
            lines = f.readlines()
    
    print(f"Total lines: {len(lines)}")
    for i, line in enumerate(lines):
        print(f"{i}: {line.rstrip()}")

if __name__ == "__main__":
    dump_file("repro_fix.log")
