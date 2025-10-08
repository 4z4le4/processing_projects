class SpeedSelector {
    float x, y, w, h;
    
    SpeedSelector(float x, float y, float w, float h) {
        this.x = x;
        this.y = y;
        this.w = w;
        this.h = h;
    }
    
    void display() {
        // Shadow
        fill(0, 0, 0, 30);
        noStroke();
        rect(x + 2, y + 2, w, h, 8);
        
        // Background
        if (isMouseOver()) {
            fill(90, 140, 220);
        } else {
            fill(70, 120, 200);
        }
            stroke(255, 200);
            strokeWeight(2);
            rect(x, y, w, h, 8);
            
            // Gradient overlay
            fill(255, 255, 255, 30);
            noStroke();
            rect(x, y, w, h/2, 8, 8, 0, 0);
            
            // Speed icons
            fill(255);
            textAlign(CENTER, CENTER);
            textSize(12);
            
            String speedText = "";
            if (playSpeed == 1) speedText = "Speed: Slow";
            else if (playSpeed == 2) speedText = "Speed: Medium";
            else speedText = "Speed: Fast";
            
            text(speedText, x + w/2, y + h/2);
        }   
        boolean isMouseOver() {
            return mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h;
        }
}