import json

def parse_test_results(filename):
    with open(filename, 'r', encoding='utf-8', errors='ignore') as f:
        lines = f.readlines()
        
    print(f"Total lines: {len(lines)}")
    tests_started = 0
    tests_failed = 0
    
    for i, line in enumerate(lines):
        line = line.strip()
        if not line: continue
        
        try:
            event = json.loads(line)
        except json.JSONDecodeError:
            print(f"[Line {i}] NOT JSON: {line}")
            continue
            
        type = event.get('type')
        if type == 'testStart':
            tests_started += 1
        elif type == 'testDone':
            result = event.get('result')
            if result != 'success':
                tests_failed += 1
                name = event.get('name', 'Unknown')
                print(f"[FAILURE] TestID {event.get('testID')}: Result={result}")
        elif type == 'error':
            print(f"[ERROR EVENT] {event.get('error')}")
            
    print(f"Tests Started: {tests_started}")
    print(f"Tests Failed: {tests_failed}")

if __name__ == "__main__":
    parse_test_results("test_machine.json")
