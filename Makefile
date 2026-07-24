CC      = gcc
CFLAGS  = -Wall -Wextra -std=c11
SRC     = src/main.c src/fichier.c src/equipement.c
OBJ     = $(SRC:.c=.o)
BIN_DIR = bin
TARGET  = $(BIN_DIR)/inventaire

.PHONY: all clean debug run

all: $(TARGET)

$(TARGET): $(OBJ) | $(BIN_DIR)
	$(CC) $(CFLAGS) -o $(TARGET) $(OBJ)

$(BIN_DIR):
	mkdir -p $(BIN_DIR)

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

debug: CFLAGS += -g -O0
debug: clean all
	@echo "Binaire compilé avec symboles de debug : $(TARGET)"
	@echo "Lancez : gdb ./$(TARGET)"

run: all
	./$(TARGET)

clean:
	rm -f $(OBJ) $(TARGET)
	rmdir $(BIN_DIR) 2>/dev/null || true
