class Slider {
    float x, y, w, h;
    float minValue, maxValue, value;
    boolean pressed = false;
    
    Slider(float x, float y, float w, float h, float minValue, float maxValue) {
        this.x = x;
        this.y = y;
        this.w = w;
        this.h = h;
        this.minValue = minValue;
        this.maxValue = maxValue;
        this.value = minValue;
    }
    
    void display() {
        // Background track shadow
        fill(0, 0, 0, 20);
        noStroke();
        rect(x + 2, y + h/2 - 2, w, 8, 4);
        
        // Background track
        fill(200, 210, 230);
        rect(x, y + h/2 - 4, w, 8, 4);
        
        // Progress track
        float handleX = map(value, minValue, maxValue, x, x + w);
        fill(70, 120, 200);
        rect(x, y + h/2 - 4, handleX - x, 8, 4);
        
        // Handle shadow
        fill(0, 0, 0, 40);
        ellipse(handleX + 2, y + h/2 + 2, 22, 22);
        
        // Handle
        if (pressed || isMouseOver()) {
        fill(90, 140, 220);
        } else {
        fill(70, 120, 200);
        }
        stroke(255);
        strokeWeight(3);
        ellipse(handleX, y + h/2, 22, 22);
        
        // Year label
        fill(40);
        textAlign(CENTER);
        textSize(13);
        noStroke();
        text(int(value), handleX, y + h/2 - 20);
    }
    
    void update() {
        if (pressed) {
        float newValue = map(mouseX, x, x + w, minValue, maxValue);
        value = constrain(newValue, minValue, maxValue);
        }
    }
    
    boolean isMouseOver() {
        float handleX = map(value, minValue, maxValue, x, x + w);
        return dist(mouseX, mouseY, handleX, y + h/2) < 15;
    }
}
