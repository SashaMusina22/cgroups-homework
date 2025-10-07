import time

data = []
try:
    while True:
        data.append("x" * 10**6)
        time.sleep(0.1)
except KeyboardInterrupt:
    print("Stopped by user.")
