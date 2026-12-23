import sys
import numpy as np
from PIL import Image

# --- размеры после свёртки 3x3 без padding ---
W, H = 738, 412
N = W * H  # 304056

def main():
    # --- имена файлов: из аргументов или из консоли ---
    if len(sys.argv) >= 3:
        in_path, out_path = sys.argv[1], sys.argv[2]
    else:
        in_path = input("Входной файл (по умолчанию result.txt): ").strip() or "result.txt"
        out_path = input("Выходной PNG (по умолчанию result.png): ").strip() or "result.png"

    # --- читаем биты ---
    bits = []
    with open(in_path, "r") as f:
        for line in f:
            if len(bits) >= N:
                break
            line = line.strip()
            if line:
                bits.append(int(line))

    print(f"Прочитано бит: {len(bits)} (нужно {N})")

    if len(bits) < N:
        print(f"ВНИМАНИЕ: бит меньше, чем {N}. Картинка будет неполной/с ошибкой.")
        # можно либо дополнить нулями, либо выйти
        bits += [0] * (N - len(bits))

    # --- формируем изображение ---
    img = np.array(bits[:N], dtype=np.uint8).reshape(H, W) * 255
    Image.fromarray(img, mode="L").save(out_path)
    print(f"Готово: {out_path} ({W}x{H}, {N} пикселей)")

if __name__ == "__main__":
    main()