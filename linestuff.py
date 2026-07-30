import cv2
import torch
import base64
import csv  
import numpy as np


# Bresenham's line algorithm to create an exportable line to matlab
def get_line_pixels(x0, y0, x1, y1):

    pixels = []

    dx = abs(x1 - x0)
    dy = abs(y1 - y0)
    sx = 1 if x0 < x1 else -1
    sy = 1 if y0 < y1 else -1
    
    err = dx - dy
    
    while True:
        pixels.append((x0, y0))
        if x0 == x1 and y0 == y1:
            break
            
        e2 = 2 * err
        if e2 > -dy:
            err -= dy
            x0 += sx
        if e2 < dx:
            err += dx
            y0 += sy

    return pixels
file_number = int(input("File number pls:" ))
### depth stuff too lazy to to in matlab ###
depth_data = np.load(f'/home/guest/depth_raw_transformed_{file_number:04d}.npy')
np.savetxt(f"/home/guest/depth_raw_transformed_{file_number:04d}.csv", depth_data, delimiter=",", fmt="%d")
### image to use and copy of the edited file ####

IMAGE_PATH = f"/home/guest/sam2/notebooks/images/color_{file_number:04d}.png"

image_bgr = cv2.imread(IMAGE_PATH)
image_rgb = cv2.cvtColor(image_bgr, cv2.COLOR_BGR2RGB)

### image for sake of reference
IMAGE_DISPLAY_COPY = image_bgr.copy()


###### point selection ######
clicked_points = []
ground_truth_points = []
def click(event, x ,y, flags, params):

    if event == cv2.EVENT_LBUTTONDOWN:
        clicked_points.append((x,y))
        cv2.circle(IMAGE_DISPLAY_COPY, (x,y),2,(255,0,0), -1)
    if event == cv2.EVENT_MBUTTONDOWN:
        clicked_points.append((x,y))
        ground_truth_points.append((x,y))
        cv2.circle(IMAGE_DISPLAY_COPY, (x,y),2,(0,0,255), -1)

image_bgr = cv2.imread(IMAGE_PATH)
image_rgb = cv2.cvtColor(image_bgr, cv2.COLOR_BGR2RGB)

window_name = "select points"
cv2.namedWindow(window_name)
cv2.setMouseCallback(window_name, click)

while True:
    while True:
        pos_click = True
        cv2.imshow(window_name,IMAGE_DISPLAY_COPY)
        key = cv2.waitKey(10) & 0xFF
        
        if key == 27:
            cv2.imwrite("/home/guest/IMAGE_DISPLAY_COPY.png", IMAGE_DISPLAY_COPY)
            break

    break

### get all pixel points
pixels_on_line= []
m_per_segment = []

for i in range(len(clicked_points) - 1):
    x0 = clicked_points[i][0]
    y0 = clicked_points[i][1]
    x1 = clicked_points[i+1][0]
    y1 = clicked_points[i+1][1]

    segment_pixels = get_line_pixels(x0,y0,x1,y1)
    if i ==0:
        pixels_on_line.extend(segment_pixels)
    else:
        pixels_on_line.extend(segment_pixels[1:])
  
    if x1 - x0 == 0:    
        m_temp = 100
    else:
        m_temp = (y1 - y0) / (x1 - x0)
    m_per_segment.append(m_temp)

#### save the data for export to and parsing in matlab
x_coords_clicked =[]
y_coords_clicked = []
for i in range(len(clicked_points)):
    x_coords_clicked.append(clicked_points[i][0])
    y_coords_clicked.append(clicked_points[i][1])

x_coords,y_coords = zip(*pixels_on_line)

GT_x_coords_clicked =[]
GT_y_coords_clicked = []
for i in range(len(ground_truth_points)):
    GT_x_coords_clicked.append(ground_truth_points[i][0])
    GT_y_coords_clicked.append(ground_truth_points[i][1])






file_path1 = "/home/guest/x_coords.csv"
file_path2 = "/home/guest/y_coords.csv"
file_path3 = "/home/guest/x_coords_clicked.csv"
file_path4 = "/home/guest/y_coords_clicked.csv"
file_path5 = "/home/guest/m_per_seg.csv"
file_path6 = "/home/guest/GT_x_coords_clicked.csv"
file_path7 = "/home/guest/GT_y_coords_clicked.csv"

with open(file_path1, "w", newline="") as f:
    writer = csv.writer(f)
    writer.writerows([x_coords])

with open(file_path2, "w", newline="") as f:
    writer = csv.writer(f)
    writer.writerows([y_coords])

with open(file_path3, "w", newline="") as f:
    writer = csv.writer(f)
    writer.writerows([x_coords_clicked])

with open(file_path4, "w", newline="") as f:
    writer = csv.writer(f)
    writer.writerows([y_coords_clicked])

with open(file_path5, "w", newline="") as f:
    writer = csv.writer(f)
    writer.writerows([m_per_segment])

with open(file_path6, "w", newline="") as f:
    writer = csv.writer(f)
    writer.writerows([GT_x_coords_clicked])    

with open(file_path7, "w", newline="") as f:
    writer = csv.writer(f)
    writer.writerows([GT_y_coords_clicked])          
    