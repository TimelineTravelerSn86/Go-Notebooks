package main

import "fmt"

func greeting(name string) string {
	return fmt.Sprintf("Hello from %s!", name)
}

func main() {
	fmt.Println(greeting("go-notebooks"))
}
