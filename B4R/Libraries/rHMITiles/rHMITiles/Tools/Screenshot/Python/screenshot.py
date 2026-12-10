import io
import time
import serial

try:
    from PIL import Image
    HAS_PIL = True
except ImportError:
    HAS_PIL = False

PORT = "COM4"       # Change to your ESP32 COM port
BAUD = 921600       # Match Serial1.Initialize(921600) in B4R
START_MARKER = b"===BMP_START==="
END_MARKER = b"===BMP_END==="

ser = serial.Serial(PORT, BAUD, timeout=0.2)
buf = bytearray()
print(f"Listening on {PORT} at {BAUD} baud... (Ctrl+C to stop)")

try:
    while True:
        chunk = ser.read(4096)
        if chunk:
            buf.extend(chunk)

            start_idx = buf.find(START_MARKER)
            if start_idx == -1:
                if len(buf) > len(START_MARKER):
                    del buf[:-len(START_MARKER)]
                continue

            bmp_start = start_idx + len(START_MARKER)
            while bmp_start < len(buf) and buf[bmp_start] in (10, 13):
                bmp_start += 1

            end_idx = buf.find(END_MARKER, bmp_start)
            if end_idx == -1:
                continue

            bmp_end = end_idx
            while bmp_end > bmp_start and buf[bmp_end - 1] in (10, 13):
                bmp_end -= 1

            bmp_data = bytes(buf[bmp_start:bmp_end])
            del buf[:end_idx + len(END_MARKER)]

            if len(bmp_data) > 66:
                stamp = time.strftime("%Y%m%d_%H%M%S")
                if HAS_PIL:
                    filename = f"hmi_{stamp}.png"
                    img = Image.open(io.BytesIO(bmp_data))
                    img.save(filename, "PNG")
                else:
                    filename = f"hmi_{stamp}.bmp"
                    with open(filename, "wb") as f:
                        f.write(bmp_data)
                print(f"[SAVED] {filename}")
except KeyboardInterrupt:
    print("\nStopped.")
finally:
    ser.close()