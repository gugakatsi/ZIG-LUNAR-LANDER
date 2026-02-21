import random
import matplotlib.pyplot as plt

class Segment:
    def __init__(self, x1, y1, x2, y2, isPad=False, bonus=0):
        self.x1 = x1
        self.y1 = y1
        self.x2 = x2
        self.y2 = y2
        self.isPad = isPad
        self.bonus = bonus

def generate_terrain(width=800, height=400, segment_width=16, pad_count=5, seed=42):
    random.seed(seed)
    
    # 1. Generate pads (x position, width in segments, height, bonus)
    pads = []
    for _ in range(pad_count):
        pad_x = random.randint(0, width - segment_width * 4)
        pad_w = random.randint(1, 4)
        pad_y = random.uniform(height * 0.3, height * 0.8)
        bonus = {1: 25, 2: 15, 3: 8, 4: 5}[pad_w]
        pads.append((pad_x, pad_w, pad_y, bonus))
    pads.sort(key=lambda p: p[0])

    terrain = []
    x = 0
    y = height * 0.6
    pad_idx = 0

    while x < width:
        # Check if next pad is coming
        if pad_idx < len(pads) and x >= pads[pad_idx][0]:
            pad_x, pad_w, pad_y, bonus = pads[pad_idx]
            
            # If current y != pad_y, interpolate first segment to pad start
            if y != pad_y:
                terrain.append(Segment(x, y, x + segment_width, pad_y, isPad=False))
                x += segment_width
                y = pad_y
            
            # Add flat pad segments
            for i in range(pad_w):
                terrain.append(Segment(x, y, x + segment_width, y, isPad=True, bonus=bonus))
                x += segment_width
            pad_idx += 1
            continue

        # Normal random walk step
        x2 = x + segment_width
        dy = random.uniform(-30, 30)
        y2 = max(min(y + dy, height * 0.9), height * 0.2)
        terrain.append(Segment(x, y, x2, y2, isPad=False))
        x = x2
        y = y2

    return terrain

def visualize_terrain(terrain, width=800, height=400):
    plt.figure(figsize=(12, 6))
    for seg in terrain:
        color = "green" if seg.isPad else "brown"
        plt.plot([seg.x1, seg.x2], [seg.y1, seg.y2], color=color, linewidth=3)
    plt.xlim(0, width)
    plt.ylim(0, height)
    plt.title("Generated Lunar Lander Terrain")
    plt.xlabel("X")
    plt.ylabel("Y")
    plt.gca().invert_yaxis()
    plt.show()

# --- Example ---
terrain = generate_terrain(width=800, height=400, segment_width=16, pad_count=5)
visualize_terrain(terrain)