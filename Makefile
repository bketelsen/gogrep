GO ?= go
DOCKER_IMAGE ?= gogrep
VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo dev)
BUILD_TIME ?= $(shell date -u '+%Y-%m-%d-%H:%M UTC')
LDFLAGS := -X 'main.Version=$(VERSION)' -X 'main.BuildTime=$(BUILD_TIME)'

.PHONY: all build test list cover format setup deps docker tags release clean clean-build clean-dist

all: test build

build:
	mkdir -p bin
	$(GO) build $(if $(V),-v) -ldflags="$(LDFLAGS)" -o bin/gogrep .

test:
	$(GO) vet ./...
	$(GO) test $(if $(V),-v) -race ./...

list:
	$(GO) list ./...

cover:
	mkdir -p build
	$(GO) test -coverprofile=build/coverage.out ./...
	$(GO) tool cover -html=build/coverage.out -o build/coverage.html
	$(GO) tool cover -func=build/coverage.out

format:
	$(GO) fmt ./...

setup: deps

deps:
	$(GO) mod download

docker:
	docker build -t $(DOCKER_IMAGE) .

tags:
	git tag

release: clean-dist build
	goreleaser

clean: clean-build
	rm -rf bin

clean-build:
	rm -rf build

clean-dist:
	rm -rf dist
