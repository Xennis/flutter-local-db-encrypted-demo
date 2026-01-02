.PHONY: check format format-check lint test generate generate-migrations

LIB_DIR = lib/
TEST_DIR = test/

check: lint test

format:
	@echo ">>> Flutter format"
	dart format -l 120 $(LIB_DIR) $(TEST_DIR)

format-check:
	@echo ">>> Check Dart format"
	dart format -l 120 --set-exit-if-changed $(LIB_DIR) $(TEST_DIR)

lint:
	@echo ">>> Flutter analyze"
	flutter analyze $(LIB_DIR) $(TEST_DIR)

test:
	@echo ">>> Flutter test"
	flutter test $(TEST_DIR)

generate:
	@echo ">>> Dart build"
	dart run build_runner build

generate-migrations:
	@echo ">>> Generate migrations"
	dart run drift_dev make-migrations
