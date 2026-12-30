package main

import "testing"

func TestGreeting(t *testing.T) {
	got := greeting("world")
	want := "Hello from world!"
	if got != want {
		t.Fatalf("greeting(%q) = %q, want %q", "world", got, want)
	}
}
