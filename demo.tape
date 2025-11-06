Set FontSize 14
Set Width 1200
Set Height 600
Set Theme "Catppuccin Mocha"

# Show the directory structure first
Type "ls -la examples/hello-world/"
Enter
Sleep 1s

# Show the simple hello program
Type "cat examples/hello-world/hello.sh"
Enter
Sleep 2s

# Show the test script
Type "cat examples/hello-world/test.sh"
Enter
Sleep 3s

# Make the hello script executable
Type "chmod +x examples/hello-world/hello.sh"
Enter
Sleep 500ms

# Run the test framework
Type "cd examples/hello-world && ./test.sh"
Enter
Sleep 4s

# Show a successful run
Sleep 2s

Type "echo 'Demo complete! ✨'"
Enter
Sleep 1s
