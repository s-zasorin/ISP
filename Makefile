# ============================================================
# Makefile для симуляции isp_top_tb в Cadence Xcelium
# ============================================================

# Имя топового модуля тестбенча
TOP := isp_top_tb

# Файлы исходников (добавьте все .sv/.v файлы вашего проекта)
RTL_FILES := \
    isp_top.sv \
    $(wildcard *.sv) \
    $(wildcard *.v)

# Флаги xrun
XRUN_FLAGS := -64bit -sv -timescale 1ns/1ps -access +rwc

# Директория для результатов
XRUN_DIR := xrun_results

# Лог-файлы
COMP_LOG := xrun_compile.log
RUN_LOG  := xrun_run.log

# ============================================================
# Цели
# ============================================================

.PHONY: all compile run clean help

all: run

# Компиляция + элаборация (без симуляции)
compile:
	@echo "[MAKE] Компиляция и элаборация..."
	@mkdir -p $(XRUN_DIR)
	cd $(XRUN_DIR) && xrun $(XRUN_FLAGS) \
		-f $(abspath filelist.f) \
		-top $(TOP) \
		-elaborate \
		-l $(COMP_LOG)

# Запуск симуляции (использует уже собранный снапшот)
run: compile
	@echo "[MAKE] Запуск симуляции..."
	cd $(XRUN_DIR) && xrun -R \
		-xmlibdirname ./xcelium.d -gui \
		-l $(RUN_LOG)

# Очистка
clean:
	@echo "[MAKE] Очистка..."
	rm -rf $(XRUN_DIR) xcelium.d xrun.log xrun.history

# Справка
help:
	@echo "Доступные цели:"
	@echo "  make compile  - компиляция и элаборация"
	@echo "  make run      - компиляция + запуск симуляции"
	@echo "  make clean    - удалить артефакты"