# Script to run tests with coverage
Write-Host "Running tests with coverage..."
flutter test --coverage

if ($?) {
    Write-Host "Tests passed. Generating HTML report requires lcov installed."
    Write-Host "Coverage data saved to coverage/lcov.info"
    
    # Check if perl/lcov is available (optional)
    # genhtml coverage/lcov.info -o coverage/html
} else {
    Write-Host "Tests failed."
}
