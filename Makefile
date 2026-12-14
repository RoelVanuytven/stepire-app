.PHONY: setup build test lint format run

setup: ## Eerste keer: pakketten ophalen
	./scripts/setup.sh

build: ## Debug-APK bouwen
	flutter build apk --debug

test: ## Alle tests
	flutter test

lint: ## Code-analyse en opmaak controleren
	flutter analyze
	dart format --output=none --set-exit-if-changed lib test

format: ## Code automatisch opmaken
	dart format lib test

run: ## App starten op het aangesloten toestel of de emulator
	flutter run
