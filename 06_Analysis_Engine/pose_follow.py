"""Predict a crop center from externally supplied boxes and hip points."""
import numpy as np


def update(center, velocity, scale, boxes, hips):
    predicted = center + velocity
    options = []
    for j,(x,y,u,v,confidence) in enumerate(boxes):
        if confidence < .30 or not 95 < v-y < 285:
            continue
        midpoint = np.array([(x+u)/2,(y+v)/2])
        distance = np.linalg.norm(midpoint-192)
        if distance>80 or np.linalg.norm(hips[j]-192)>90:
            continue
        cost = distance+.28*abs(v-y-184)+.4*np.linalg.norm(hips[j]-192)-confidence*15
        options.append((cost,j,midpoint))
    options.sort(key=lambda t:t[0])
    if not options or (len(options)>1 and options[1][0]-options[0][0]<12):
        return predicted,velocity*.65,scale,False
    _,j,point = options[0]
    delta = (point-192)*scale/184
    height = (boxes[j,3]-boxes[j,1])/184
    return (predicted+delta*.78,velocity+.27*delta,
            scale*np.clip(.90+.10*height,.974,1.026),True)
