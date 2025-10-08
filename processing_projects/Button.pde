class Button {
    float x, y, w, h;
    String label;
    
    Button(float x, float y, float w, float h, String label) {
        this.x = x;
        this.y = y;
        this.w = w;
        this.h = h;
        this.label = label;
    }
    
    void display() {
        // Shadow
        fill(0, 0, 0, 30);
        noStroke();
        rect(x + 2, y + 2, w, h, 8);
        
        // Button background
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
        
        fill(255);
        textAlign(CENTER, CENTER);
        textSize(14);
        text(label, x + w/2, y + h/2);
    }
    
    boolean isMouseOver() {
        return mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h;
    }
}
