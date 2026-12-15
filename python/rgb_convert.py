from PIL import Image
import numpy as np

def image_to_separate_files(input_path: str, prefix: str = "out"):
    img = Image.open(input_path).convert("RGB")
    arr = np.array(img, dtype=np.uint8)
    H, W, _ = arr.shape

    # Открываем 5 файлов
    f_r = open(f"{prefix}_r.hex", "w")
    f_g = open(f"{prefix}_g.hex", "w")
    f_b = open(f"{prefix}_b.hex", "w")
    f_hs = open(f"{prefix}_hs.hex", "w")
    f_vs = open(f"{prefix}_vs.hex", "w")

    for y in range(H):
        for x in range(W):
            f_r.write(f"{int(arr[y, x, 0]):02x}\n")
            f_g.write(f"{int(arr[y, x, 1]):02x}\n")
            f_b.write(f"{int(arr[y, x, 2]):02x}\n")

            hs = 1 if x == W - 1 else 0
            vs = 1 if (x == W - 1 and y == H - 1) else 0

            f_hs.write(f"{hs:x}\n")
            f_vs.write(f"{vs:x}\n")

    for f in (f_r, f_g, f_b, f_hs, f_vs):
        f.close()

    print(f"Готово: {prefix}_r/g/b/hs/vs.hex, пикселей: {W*H}")

if __name__ == "__main__":
    import sys
    if len(sys.argv) < 3:
        print("Использование: python img2sep.py input.jpg out_prefix")
        sys.exit(1)
    image_to_separate_files(sys.argv[1], sys.argv[2])