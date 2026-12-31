"""Short-horizon image-space proposals. Predictions may aim a crop, never supply a pose."""
import numpy as np
import cv2 as cv


def crop(image, box):
    x,y,h=box
    z=168/h
    return cv.warpAffine(image,np.float32([[z,0,160-x*z],[0,z,148-y*z]]),(320,320))


def body(points, box):
    """Head to midpoint of ankles, back in the full 30 fps frame."""
    head=points[0,:2]
    boots=points[11:13,:2].mean(axis=0)
    centre=(head+boots)*.5
    height=np.linalg.norm(head-boots)*1.16
    return np.r_[box[:2]+(centre-[160,148])*(box[2]/168),height*box[2]/168]


def appearance(image, points):
    """Coarse clothing colour; no faces or identity embeddings."""
    samples=[]
    for a,b in ((1,7),(2,8),(7,9),(8,10)):
        x,y=np.rint((points[a,:2]+points[b,:2])*.5).astype(int)
        if not (0<=x<320 and 0<=y<320):return None
        patch=image[max(0,y-5):y+6,max(0,x-5):x+6]
        if not patch.size:
            return None
        samples.append(np.median(patch,axis=(0,1)))
    return np.array(samples).reshape(2,2,3).mean(axis=1)


class Guide:
    def __init__(self):
        self.last=None
        self.at=-1
        self.velocity=np.zeros(2)
        self.colour=None
        self.lost=None
        self.template=None

    def predict(self, i):
        if self.last is None or not 0<i-self.at<=12:
            return None
        pred=self.last.copy()
        pred[:2]+=self.velocity*min(7,i-self.at)
        return pred

    def fallback(self, image, i):
        if self.template is None or self.lost is None or i-self.at>120:
            return None
        x,y,h=self.lost
        sf=64/h
        tile=cv.warpAffine(image,np.float32([[sf,0,72-x*sf],[0,sf,72-y*sf]]),(144,144))
        gray=cv.cvtColor(tile,cv.COLOR_BGR2GRAY)
        scores=cv.matchTemplate(gray,self.template,cv.TM_CCOEFF_NORMED)
        _,score,_,(u,v)=cv.minMaxLoc(scores)
        if score<.36 or np.std(self.template)<5:
            return None
        candidate=np.array([x+(u+16-72)/sf,y+(v+24-72)/sf,h])
        self.lost=candidate
        return candidate

    def proposals(self, i, anchor, excluded, image=None):
        pred=self.predict(i)
        near,weak=True,False
        if pred is not None:
            distance=np.linalg.norm(anchor[:2]-pred[:2])/pred[2]
            ratio=anchor[2]/pred[2]
            near=distance<=min(.66,.34+.055*(i-self.at)) and .51<=ratio<=1.93
            weak=distance>.15 or not .77<=ratio<=1.31
        if near and not excluded:
            yield anchor
        if pred is not None and (excluded or weak):
            yield pred
        if near and not excluded:
            yield anchor*[1,1,1/1.24]
            yield anchor*[1,1,1/.83]
        if image is not None and i>self.at+1:
            alt=self.fallback(image,i)
            if alt is not None:
                yield alt
                if not near or excluded:
                    yield alt*[1,1,1.23]
        if pred is not None and (not near or excluded):
            yield pred*[1,1,1.18]

    def observe(self, i, box, points, patch, shape):
        """Accept only a fresh in-frame observation with plausible motion."""
        state=body(points,box)
        ends=(points[[0,11,12],:2]-[160,148])*(box[2]/168)+box[:2]
        if (np.any(ends<0) or np.any(ends>=[shape[1],shape[0]]) or
                ends[0,1]<state[2]*.10 or max(ends[1:,1])>shape[0]-.05*state[2] or
                state[2]>.82*shape[0] or not .56<state[2]/box[2]<1.60):
            return False
        colour=appearance(patch,points)
        if colour is None:
            return False
        pred=self.predict(i)
        if pred is not None and self.last is not None and self.colour is not None:
            delta=i-self.at
            dist=np.linalg.norm(state[:2]-pred[:2])/pred[2]
            if dist>min(.63,.23+.07*delta) or not .60<state[2]/pred[2]<1.60:
                return False
            if np.abs(self.colour-colour).mean()>72:
                return False
            # Limit the influence of one bad pose on future search boxes.
            # The actual measurement is never replaced by a prediction.
            innovation=state[:2]-pred[:2]
            trust=min(1.,.09*delta/max(dist,1e-6))
            state[:2]=pred[:2]+trust*innovation
            self.velocity=.65*self.velocity+.35*(state[:2]-self.last[:2])/delta
            state[2]=.72*self.last[2]+.28*state[2]
            self.colour=.9*self.colour+.1*colour
        else:
            if self.colour is not None and np.abs(self.colour-colour).mean()>64:
                return False
            self.velocity=np.zeros(2)
            self.colour=colour
        # A visual match may guide the next crop, never count as a body.
        x,y,h=state
        u,v=(state[:2]-box[:2])*168/box[2]+[160,148]
        scale=64*box[2]/(168*h)
        tile=cv.warpAffine(patch,np.float32([[scale,0,16-u*scale],[0,scale,24-v*scale]]),(32,48))
        self.template=cv.cvtColor(tile,cv.COLOR_BGR2GRAY)
        self.lost=state.copy()
        self.last=state
        self.at=i
        return True


def sample(guide, frame, index, anchor, gap, infer, eligible):
    """A proposed crop is useful only if it yields a fresh, visible body."""
    for box in guide.proposals(index,anchor,gap,frame):
        patch=crop(frame,box)
        points=infer(patch)
        # Retry at alternate magnifications in the original anchor space.
        if not gap and np.array_equal(box[:2],anchor[:2]) and box[2]!=anchor[2]:
            points[:,:2]=(points[:,:2]-[160,148])*box[2]/anchor[2]+[160,148]
            box=anchor
            patch=crop(frame,box)
        if eligible(points[None])[0] and guide.observe(index,box,points,patch,frame.shape):
            return box,points,patch
    return anchor,np.zeros((13,3)),crop(frame,anchor)


def supported(mask):
    """Drop isolated bursts, e.g. a guessed head on a cropped torso."""
    result=mask.copy()
    indices=np.flatnonzero(mask)
    for cluster in np.split(indices,np.flatnonzero(np.diff(indices)>4)+1):
        if len(cluster)<4:
            result[cluster]=False
    # A few isolated measurements, far from the sustained track, do not
    # establish that a cropped or departed skier came back into view.
    indices=np.flatnonzero(result)
    for cluster in np.split(indices,np.flatnonzero(np.diff(indices)>4)+1):
        if 0<len(cluster)<11 and cluster[0]>22 and cluster[-1]<len(mask)-23:
            if not result[cluster[0]-22:cluster[0]].any() and not result[cluster[-1]+1:cluster[-1]+23].any():
                result[cluster]=False
    return result


def chosen_frame(mask, points, boxes, seed):
    """A click cannot validate a different skier before or after a long loss."""
    frame,x,y=seed
    indices=np.flatnonzero(mask)
    found=[]
    for i in indices[abs(indices-frame)<=3]:
        state=body(points[i],boxes[i])
        torso=points[i,[1,2,7,8],:2].mean(axis=0)
        centre=boxes[i,:2]+(torso-[160,148])*(boxes[i,2]/168)
        # The click is on the torso. A loose full-body radius would accept
        # snow beside a skier or the shoulder of a nearby person.
        if np.linalg.norm(centre-[x,y])<=.34*state[2]:
            found.append(i)
    if not found:
        raise ValueError('点选处无法确认全身，请在清晰帧点选躯干 / Click the torso in a clearer frame.')
    return min(found,key=lambda i:abs(i-frame))


def selected(mask, points, boxes, seed):
    from continuity import restrict
    first=chosen_frame(mask,points,boxes,seed)
    return restrict(mask,points,boxes,[],first)[0]


def in_frame(landmarks, boxes, width, height):
    xy=(landmarks[:,[0,1,2,7,8,11,12]]-[160,148])*(boxes[:,None,2:]/168)+boxes[:,None,:2]
    return np.all((xy>=0) & (xy<[width,height]),axis=(1,2))
