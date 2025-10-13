class SpeedSelector {
    float x, y, w, h;
    
    SpeedSelector(float x, float y, float w, float h) {
        this.x = x;
        this.y = y;
        this.w = w;
        this.h = h;
    }
    
    void display() {
        boolean hover = isMouseOver();
        
        fill(0, 0, 0, 12);
        noStroke();
        rect(x + 3, y + 3, w, h, 10);
        
        if (hover) {
        fill(50, 200, 180);
        } else {
        fill(30, 170, 150);
        }
        noStroke();
        rect(x, y, w, h, 10);
        
        fill(255);
        textAlign(CENTER, CENTER);
        textSize(14);
        text("Speed: " + playSpeed + "x", x + w/2, y + h/2);
    }
    
    boolean isMouseOver() {
        return mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h;
    }
}

