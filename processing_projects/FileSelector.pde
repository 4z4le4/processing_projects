class FileSelector {
    float x, y, w, h;
    
    FileSelector(float x, float y, float w, float h) {
        this.x = x;
        this.y = y;
        this.w = w;
        this.h = h;
    }
    
    void display() {
        boolean hover = isMouseOver();
        
        fill(0, 0, 0, 12);
        noStroke();
        rect(x + 3, y + 3, w, h, 12);
        
        fill(255);
        rect(x, y, w, h, 12);
        
        if (hover) {
        fill(50, 200, 180);
        } else {
        fill(30, 170, 150);
        }
        noStroke();
        rect(x, y, w, 35, 12, 12, 0, 0);
        
        fill(255);
        textSize(16);
        textAlign(LEFT);
        text("Dataset Selection", x + 15, y + 20);
        
        fill(60, 80, 90);
        textSize(12);
        String filename = selectedFilePath.isEmpty() ? "No file selected" : selectedFilePath.substring(selectedFilePath.lastIndexOf("/") + 1);
        text(filename, x + 15, y + 45);
    }
    
    boolean isMouseOver() {
        return mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h;
    }
}