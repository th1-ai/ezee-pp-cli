.PHONY: build test lint install clean

build:
	go build -o bin/ezee-pp-cli ./cmd/ezee-pp-cli

test:
	go test ./...

lint:
	golangci-lint run

install:
	go install ./cmd/ezee-pp-cli

clean:
	rm -rf bin/

build-mcp:
	go build -o bin/ezee-pp-mcp ./cmd/ezee-pp-mcp

install-mcp:
	go install ./cmd/ezee-pp-mcp

build-all: build build-mcp
