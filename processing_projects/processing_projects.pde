// Map projection variables
float mapWidth = 800;
float mapHeight = 500;
float mapX = 50;
float mapY = 120;

// 3D Globe settings
float globeRadius = 200;
PShape globe;
PGraphics globeTexture;

// Dashboard panels
float panelX = 880;
float panelY = 120;
float panelWidth = 380;

// Meteorite data
ArrayList<Meteorite> allMeteorites;
ArrayList<Meteorite> filteredMeteorites;

// Stats
int totalMeteorites = 0;
float totalMass = 0;
int fellCount = 0;
int foundCount = 0;

// Rotation and view control
float rotationX = -0.5;
float rotationY = 0;
float targetRotationX = -0.5;
float targetRotationY = 0;
boolean isDragging = false;
float lastMouseX, lastMouseY;
float zoomScale = 1.0;
float targetZoom = 1.0;

// View modes
boolean is3DMode = false;
boolean isFullscreen = false;

// Year filter
int minYear = 9999;
int maxYear = 0;
int currentYear = 0;
boolean isPlaying = false;
int playSpeed = 1; // 1=slow, 2=medium, 3=fast
int frameCounter = 0;
int[] speedFrames = {30, 15, 5}; // frames per year update

// UI Elements
Button toggle3DButton;
Button fullscreenButton;
Button playButton;
Button resetButton;
Slider yearSlider;
SpeedSelector speedSelector;

void setup() {
  size(1300, 850, P3D);
  smooth();
  
  // Initialize UI elements
  toggle3DButton = new Button(mapX + 10, mapY + mapHeight - 45, 100, 35, "3D View");
  fullscreenButton = new Button(mapX + 120, mapY + mapHeight - 45, 120, 35, "Fullscreen");
  playButton = new Button(mapX + 250, mapY + mapHeight - 45, 80, 35, "Play");
  resetButton = new Button(mapX + 340, mapY + mapHeight - 45, 80, 35, "Reset");
  
  yearSlider = new Slider(mapX, 80, mapWidth, 25, minYear, maxYear);
  speedSelector = new SpeedSelector(mapX + 430, mapY + mapHeight - 45, 150, 35);
  
  // Initialize meteorite lists
  allMeteorites = new ArrayList<Meteorite>();
  filteredMeteorites = new ArrayList<Meteorite>();
  
  // Load data from CSV
  loadMeteorites();
  
  // Filter by current year
  updateFilteredMeteorites();
  
  // Create globe texture
  createGlobeTexture();
  
  // Create 3D sphere
  globe = createShape(SPHERE, globeRadius);
  globe.setTexture(globeTexture);
  globe.setStroke(false);
}

void draw() {
  background(250, 252, 255);
  
  // Update play animation
  if (isPlaying) {
    frameCounter++;
    if (frameCounter >= speedFrames[playSpeed - 1]) {
      frameCounter = 0;
      currentYear++;
      if (currentYear > maxYear) {
        currentYear = maxYear;
        isPlaying = false;
        playButton.label = "Play";
      }
      yearSlider.value = currentYear;
      updateFilteredMeteorites();
    }
  }
  
  if (!isFullscreen) {
    drawDashboard();
  } else {
    drawFullscreen3D();
  }
}

void drawDashboard() {
  hint(DISABLE_DEPTH_TEST);
  
  // Draw title and header
  drawHeader();
  
  // Draw year slider
  yearSlider.display();
  
  // Draw map panel background
  drawMapPanelBackground();
  
  hint(ENABLE_DEPTH_TEST);
  
  if (is3DMode) {
    draw3DGlobe();
  } else {
    hint(DISABLE_DEPTH_TEST);
    draw2DMap();
    hint(ENABLE_DEPTH_TEST);
  }
  
  // Draw UI controls
  hint(DISABLE_DEPTH_TEST);
  toggle3DButton.display();
  fullscreenButton.display();
  playButton.display();
  resetButton.display();
  speedSelector.display();
  
  // Draw info panels
  drawInfoPanels();
  
  hint(ENABLE_DEPTH_TEST);
}

void drawFullscreen3D() {
  background(15, 20, 30);
  
  lights();
  ambientLight(80, 80, 80);
  directionalLight(180, 180, 180, 0, 1, -1);
  
  pushMatrix();
  translate(width/2, height/2, 0);
  
  rotationX = lerp(rotationX, targetRotationX, 0.1);
  rotationY = lerp(rotationY, targetRotationY, 0.1);
  zoomScale = lerp(zoomScale, targetZoom, 0.1);
  
  scale(zoomScale);
  rotateX(rotationX);
  rotateY(rotationY);
  
  pushMatrix();
  rotateY(PI);
  shape(globe);
  popMatrix();
  
  draw3DMeteorites();
  
  popMatrix();
  
  hint(DISABLE_DEPTH_TEST);
  
  // Exit button with gradient
  fill(220, 50, 50);
  noStroke();
  rect(width - 130, 20, 110, 45, 10);
  fill(180, 30, 30);
  rect(width - 130, 20, 110, 22, 10, 10, 0, 0);
  
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(18);
  text("✕ Exit", width - 75, 42);
  
  // Control panel background
  fill(0, 0, 0, 180);
  noStroke();
  rect(20, height - 120, 300, 100, 10);
  
  fill(255, 240);
  textAlign(LEFT);
  textSize(13);
  text("Drag to rotate", 35, height - 95);
  text("Scroll to zoom", 35, height - 70);
  text("Year: " + currentYear, 35, height - 45);
  
  // Stats overlay
  fill(0, 0, 0, 180);
  noStroke();
  rect(20, 20, 280, 120, 10);
  
  fill(255);
  textSize(16);
  textAlign(LEFT);
  text("Statistics", 35, 45);
  
  textSize(13);
  text("Meteorites: " + nfc(totalMeteorites), 35, 70);
  text("Fell: " + fellCount + " | Found: " + foundCount, 35, 92);
  text("Total Mass: " + formatMass(totalMass), 35, 114);
  
  hint(ENABLE_DEPTH_TEST);
}

void drawHeader() {
  // Gradient background for header
  noStroke();
  for (int i = 0; i < 70; i++) {
    float alpha = map(i, 0, 70, 15, 0);
    fill(70, 120, 200, alpha);
    rect(0, i, width, 1);
  }
  
  fill(30, 50, 80);
  textAlign(LEFT);
  textSize(32);
  text("Meteorite Landing Dashboard", 50, 45);
  
  textSize(13);
  fill(100, 120, 150);
  text("Data: The Meteoritical Society via NASA Open Data Portal | Showing: " + currentYear, 50, 65);
}

void drawMapPanelBackground() {
  // Shadow effect
  fill(0, 0, 0, 15);
  noStroke();
  rect(mapX + 3, mapY + 3, mapWidth, mapHeight, 12);
  
  // Panel background with gradient
  for (int i = 0; i < mapHeight; i++) {
    float inter = map(i, 0, mapHeight, 0, 1);
    int c = lerpColor(color(255), color(245, 250, 255), inter);
    stroke(c);
    strokeWeight(1);
    line(mapX, mapY + i, mapX + mapWidth, mapY + i);
  }
  
  // Border
  stroke(180, 200, 230);
  strokeWeight(2);
  noFill();
  rect(mapX, mapY, mapWidth, mapHeight, 12);
}

void draw2DMap() {
  pushMatrix();
  translate(mapX, mapY);
  
  drawWorldMap();
  drawMeteoritePoints2D();
  
  popMatrix();
}

void draw3DGlobe() {
  lights();
  ambientLight(100, 100, 100);
  directionalLight(150, 150, 150, 0, 1, -1);
  
  pushMatrix();
  
  float centerX = mapX + mapWidth/2;
  float centerY = mapY + mapHeight/2;
  
  translate(centerX, centerY, 0);
  
  rotationX = lerp(rotationX, targetRotationX, 0.1);
  rotationY = lerp(rotationY, targetRotationY, 0.1);
  zoomScale = lerp(zoomScale, targetZoom, 0.1);
  
  scale(zoomScale);
  rotateX(rotationX);
  rotateY(rotationY);
  
  pushMatrix();
  rotateY(PI);
  shape(globe);
  popMatrix();
  
  draw3DMeteorites();
  
  popMatrix();
  
  noLights();
}

void draw3DMeteorites() {
  noStroke();
  
  for (Meteorite m : filteredMeteorites) {
    pushMatrix();
    
    float theta = radians(m.lon);
    float phi = radians(90 - m.lat);
    
    float x = globeRadius * sin(phi) * cos(theta);
    float y = -globeRadius * cos(phi);
    float z = globeRadius * sin(phi) * sin(theta);
    
    translate(x, y, z);
    
    float size = map(log(m.mass + 1), 0, 15, 3, 15);
    size = constrain(size, 3, 15);
    
    if (m.fell) {
      fill(255, 100, 100, 220);
      emissive(50, 0, 0);
    } else {
      fill(100, 150, 255, 220);
      emissive(0, 20, 50);
    }
    
    sphere(size/2);
    
    popMatrix();
  }
}

void createGlobeTexture() {
  globeTexture = createGraphics(800, 400);
  globeTexture.beginDraw();
  
  // Ocean gradient
  for (int i = 0; i < globeTexture.height; i++) {
    float inter = map(i, 0, globeTexture.height, 0, 1);
    int c = lerpColor(color(30, 70, 110), color(50, 100, 150), inter);
    globeTexture.stroke(c);
    globeTexture.line(0, i, globeTexture.width, i);
  }
  
  // Grid lines
  globeTexture.stroke(60, 110, 160, 120);
  globeTexture.strokeWeight(1);
  for (int i = 0; i < globeTexture.width; i += 80) {
    globeTexture.line(i, 0, i, globeTexture.height);
  }
  for (int i = 0; i < globeTexture.height; i += 80) {
    globeTexture.line(0, i, globeTexture.width, i);
  }
  
  globeTexture.endDraw();
}

void drawWorldMap() {
  // Grid lines with subtle style
  stroke(220, 230, 240);
  strokeWeight(1);
  
  for (int lat = -60; lat <= 60; lat += 30) {
    float y = map(lat, -90, 90, mapHeight, 0);
    line(0, y, mapWidth, y);
  }
  
  for (int lon = -120; lon <= 120; lon += 60) {
    float x = map(lon, -180, 180, 0, mapWidth);
    line(x, 0, x, mapHeight);
  }
}

void drawMeteoritePoints2D() {
  for (Meteorite m : filteredMeteorites) {
    float x = map(m.lon, -180, 180, 0, mapWidth);
    float y = map(m.lat, -90, 90, mapHeight, 0);
    
    float size = map(log(m.mass + 1), 0, 15, 3, 12);
    size = constrain(size, 3, 12);
    
    // Glow effect
    if (m.fell) {
      fill(255, 100, 100, 50);
      noStroke();
      ellipse(x, y, size * 2, size * 2);
      fill(255, 100, 100, 200);
    } else {
      fill(100, 150, 255, 50);
      noStroke();
      ellipse(x, y, size * 2, size * 2);
      fill(100, 150, 255, 200);
    }
    
    ellipse(x, y, size, size);
    
    // Hover tooltip
    if (!is3DMode && dist(mouseX - mapX, mouseY - mapY, x, y) < size/2 + 8) {
      drawTooltip(m, mouseX, mouseY);
    }
  }
}

void drawTooltip(Meteorite m, float x, float y) {
  // Shadow
  fill(0, 0, 0, 50);
  noStroke();
  rect(x + 13, y - 37, 200, 75, 8);
  
  // Background
  fill(40, 45, 55);
  stroke(255, 150);
  strokeWeight(1);
  rect(x + 10, y - 40, 200, 75, 8);
  
  fill(255);
  textSize(12);
  textAlign(LEFT);
  text("" + m.name, x + 18, y - 22);
  
  textSize(11);
  fill(200, 220, 255);
  text("Mass: " + formatMass(m.mass), x + 18, y - 5);
  text("Year: " + m.year, x + 18, y + 10);
  text("Status: " + (m.fell ? "Fell" : "Found"), x + 18, y + 25);
}

void drawInfoPanels() {
  float currentY = panelY;
  
  drawStatsPanel(currentY);
  currentY += 200;
  
  drawFellFoundPanel(currentY);
  currentY += 200;
  
  drawMassPanel(currentY);
}

void drawStatsPanel(float y) {
  // Shadow
  fill(0, 0, 0, 15);
  noStroke();
  rect(panelX + 3, y + 3, panelWidth, 180, 12);
  
  // Background
  fill(255);
  stroke(200, 220, 240);
  strokeWeight(2);
  rect(panelX, y, panelWidth, 180, 12);
  
  // Header bar
  fill(70, 120, 200);
  noStroke();
  rect(panelX, y, panelWidth, 40, 12, 12, 0, 0);
  
  fill(255);
  textSize(18);
  textAlign(LEFT);
  text("Total Statistics", panelX + 15, y + 27);
  
  fill(80);
  textSize(14);
  text("Total Meteorites:", panelX + 15, y + 70);
  text("Total Mass:", panelX + 15, y + 100);
  text("Average Mass:", panelX + 15, y + 130);
  text("Date Range:", panelX + 15, y + 160);
  
  fill(40);
  textSize(18);
  textAlign(RIGHT);
  text(nfc(totalMeteorites), panelX + panelWidth - 15, y + 70);
  text(formatMass(totalMass), panelX + panelWidth - 15, y + 100);
  
  if (totalMeteorites > 0) {
    text(formatMass(totalMass/totalMeteorites), panelX + panelWidth - 15, y + 130);
  }
  
  textSize(14);
  text(minYear + " - " + currentYear, panelX + panelWidth - 15, y + 160);
}

void drawFellFoundPanel(float y) {
  // Shadow
  fill(0, 0, 0, 15);
  noStroke();
  rect(panelX + 3, y + 3, panelWidth, 180, 12);
  
  // Background
  fill(255);
  stroke(200, 220, 240);
  strokeWeight(2);
  rect(panelX, y, panelWidth, 180, 12);
  
  // Header
  fill(70, 120, 200);
  noStroke();
  rect(panelX, y, panelWidth, 40, 12, 12, 0, 0);
  
  fill(255);
  textSize(18);
  textAlign(LEFT);
  text("Fell vs Found", panelX + 15, y + 27);
  
  float centerX = panelX + panelWidth/2;
  float centerY = y + 105;
  float radius = 55;
  
  float fellAngle = totalMeteorites > 0 ? map(fellCount, 0, totalMeteorites, 0, TWO_PI) : 0;
  
  // Pie chart shadow
  fill(0, 0, 0, 30);
  noStroke();
  ellipse(centerX + 2, centerY + 2, radius*2 + 10, radius*2 + 10);
  
  // Pie chart
  noStroke();
  fill(255, 100, 100);
  arc(centerX, centerY, radius*2, radius*2, 0, fellAngle, PIE);
  
  fill(100, 150, 255);
  arc(centerX, centerY, radius*2, radius*2, fellAngle, TWO_PI, PIE);
  
  // Legend
  textSize(13);
  fill(255, 100, 100);
  noStroke();
  rect(panelX + 250, y + 75, 18, 18, 3);
  fill(80);
  textAlign(LEFT);
  text("Fell: " + nfc(fellCount), panelX + 275, y + 87);
  
  fill(100, 150, 255);
  rect(panelX + 250, y + 105, 18, 18, 3);
  fill(80);
  text("Found: " + nfc(foundCount), panelX + 275, y + 117);
  
  // Percentages
  textSize(11);
  fill(120);
  if (totalMeteorites > 0) {
    text(nf(100.0 * fellCount / totalMeteorites, 0, 1) + "%", panelX + 275, y + 100);
    text(nf(100.0 * foundCount / totalMeteorites, 0, 1) + "%", panelX + 275, y + 130);
  }
}

void drawMassPanel(float y) {
  // Shadow
  fill(0, 0, 0, 15);
  noStroke();
  rect(panelX + 3, y + 3, panelWidth, 180, 12);
  
  // Background
  fill(255);
  stroke(200, 220, 240);
  strokeWeight(2);
  rect(panelX, y, panelWidth, 180, 12);
  
  // Header
  fill(70, 120, 200);
  noStroke();
  rect(panelX, y, panelWidth, 40, 12, 12, 0, 0);
  
  fill(255);
  textSize(18);
  textAlign(LEFT);
  text("Mass Distribution", panelX + 15, y + 27);
  
  int[] bins = new int[5];
  for (Meteorite m : filteredMeteorites) {
    if (m.mass < 100) bins[0]++;
    else if (m.mass < 1000) bins[1]++;
    else if (m.mass < 10000) bins[2]++;
    else if (m.mass < 100000) bins[3]++;
    else bins[4]++;
  }
  
  float barWidth = 60;
  float barSpacing = 10;
  float startX = panelX + 25;
  float baseY = y + 155;
  
  int maxBin = max(bins);
  if (maxBin == 0) maxBin = 1;
  
  noStroke();
  for (int i = 0; i < bins.length; i++) {
    float barHeight = map(bins[i], 0, maxBin, 0, 90);
    
    // Bar gradient
    fill(70, 120, 200);
    rect(startX + i * (barWidth + barSpacing), baseY - barHeight, barWidth, barHeight, 4, 4, 0, 0);
    
    fill(100, 150, 255);
    rect(startX + i * (barWidth + barSpacing), baseY - barHeight, barWidth, barHeight/2, 4, 4, 0, 0);
    
    // Value on bar
    if (bins[i] > 0) {
      fill(255);
      textSize(11);
      textAlign(CENTER);
      text(bins[i], startX + i * (barWidth + barSpacing) + barWidth/2, baseY - barHeight - 5);
    }
    
    // Labels
    fill(80);
    textSize(10);
    String label = "";
    if (i == 0) label = "<100g";
    else if (i == 1) label = "<1kg";
    else if (i == 2) label = "<10kg";
    else if (i == 3) label = "<100kg";
    else label = ">100kg";
    text(label, startX + i * (barWidth + barSpacing) + barWidth/2, baseY + 15);
  }
}

void loadMeteorites() {
  Table table = loadTable("data/dataset/Meteorite_Landings.csv", "header");
  
  println("Loading " + table.getRowCount() + " meteorites from CSV...");
  
  for (TableRow row : table.rows()) {
    try {
      String name = row.getString("name");
      if (name == null || name.trim().equals("")) continue;
      
      // String recclass = row.getString("recclass");
      
      // Get mass
      float mass = 0;
      String massStr = row.getString("mass (g)");
      if (massStr != null && !massStr.trim().equals("")) {
        try {
          mass = Float.parseFloat(massStr);
        } catch (Exception e) {
          mass = 0;
        }
      }
      
      // Get fall status
      String fallStatus = row.getString("fall");
      boolean fell = fallStatus != null && fallStatus.equals("Fell");
      
      // Get year
      int year = 0;
      String yearStr = row.getString("year");
      if (yearStr != null && !yearStr.trim().equals("")) {
        try {
          if (yearStr.length() >= 4) {
            year = Integer.parseInt(yearStr.substring(0, 4));
          }
        } catch (Exception e) {
          year = 0;
        }
      }
      
      // Get location
      float lat = 0;
      float lon = 0;
      boolean hasLocation = false;
      
      String latStr = row.getString("reclat");
      String lonStr = row.getString("reclong");
      
      if (latStr != null && !latStr.trim().equals("") && 
          lonStr != null && !lonStr.trim().equals("")) {
        try {
          lat = Float.parseFloat(latStr);
          lon = Float.parseFloat(lonStr);
          
          if (lat != 0 || lon != 0) {
            hasLocation = true;
          }
        } catch (Exception e) {
          hasLocation = false;
        }
      }
      
      // Only add meteorites with valid location and year
      if (hasLocation && year > 0 && year <= 2025) {
        Meteorite m = new Meteorite(name, lat, lon, mass, fell, year);
        allMeteorites.add(m);
        
        if (year < minYear) minYear = year;
        if (year > maxYear) maxYear = year;
      }
    } catch (Exception e) {
      // Skip problematic rows
      continue;
    }
  }
  
  println("Loaded " + allMeteorites.size() + " valid meteorites");
  println("Year range: " + minYear + " - " + maxYear);
  
  // Initialize slider with actual data range
  if (allMeteorites.size() > 0) {
    yearSlider.minValue = minYear;
    yearSlider.maxValue = maxYear;
    yearSlider.value = minYear;
    currentYear = minYear;
  } else {
    println("Warning: No valid meteorites loaded!");
    minYear = 2000;
    maxYear = 2025;
    currentYear = 2000;
    yearSlider.minValue = minYear;
    yearSlider.maxValue = maxYear;
    yearSlider.value = minYear;
  }
}

void updateFilteredMeteorites() {
  filteredMeteorites.clear();
  totalMeteorites = 0;
  totalMass = 0;
  fellCount = 0;
  foundCount = 0;
  
  for (Meteorite m : allMeteorites) {
    if (m.year <= currentYear) {
      filteredMeteorites.add(m);
      totalMeteorites++;
      totalMass += m.mass;
      if (m.fell) fellCount++;
      else foundCount++;
    }
  }
}

String formatMass(float mass) {
  if (mass >= 1000000) {
    return nf(mass / 1000000, 0, 1) + " t";
  } else if (mass >= 1000) {
    return nf(mass / 1000, 0, 1) + " kg";
  } else {
    return nf(mass, 0, 1) + " g";
  }
}

void mousePressed() {
  if (isFullscreen) {
    if (mouseX > width - 130 && mouseX < width - 20 && mouseY > 20 && mouseY < 65) {
      isFullscreen = false;
      targetRotationX = -0.5;
      targetRotationY = 0;
      targetZoom = 1.0;
    } else {
      isDragging = true;
      lastMouseX = mouseX;
      lastMouseY = mouseY;
    }
  } else {
    // Check slider
    if (yearSlider.isMouseOver()) {
      yearSlider.pressed = true;
      isPlaying = false;
      playButton.label = "Play";
    }
    
    // Check buttons
    if (toggle3DButton.isMouseOver()) {
      is3DMode = !is3DMode;
      toggle3DButton.label = is3DMode ? "2D View" : "3D View";
      targetRotationX = -0.5;
      targetRotationY = 0;
      targetZoom = 1.0;
    }
    
    if (fullscreenButton.isMouseOver()) {
      isFullscreen = true;
      targetRotationX = -0.5;
      targetRotationY = 0;
      targetZoom = 1.5;
    }
    
    if (playButton.isMouseOver()) {
      isPlaying = !isPlaying;
      playButton.label = isPlaying ? "Pause" : "Play";
      if (currentYear >= maxYear) {
        currentYear = minYear;
        yearSlider.value = currentYear;
        updateFilteredMeteorites();
      }
    }
    
    if (resetButton.isMouseOver()) {
      currentYear = minYear;
      yearSlider.value = currentYear;
      isPlaying = false;
      playButton.label = "Play";
      updateFilteredMeteorites();
    }
    
    // Check speed selector
    if (speedSelector.isMouseOver()) {
      playSpeed = (playSpeed % 3) + 1;
    }
    
    // Check map dragging
    if (is3DMode && mouseX > mapX && mouseX < mapX + mapWidth && 
        mouseY > mapY && mouseY < mapY + mapHeight) {
      isDragging = true;
      lastMouseX = mouseX;
      lastMouseY = mouseY;
    }
  }
}

void mouseReleased() {
  isDragging = false;
  if (yearSlider.pressed) {
    yearSlider.pressed = false;
    int newYear = int(yearSlider.value);
    if (newYear != currentYear) {
      currentYear = newYear;
      updateFilteredMeteorites();
    }
  }
}

void mouseDragged() {
  if (yearSlider.pressed) {
    yearSlider.update();
    int newYear = int(yearSlider.value);
    if (newYear != currentYear) {
      currentYear = newYear;
      updateFilteredMeteorites();
    }
  } else if (isDragging) {
    float dx = mouseX - lastMouseX;
    float dy = mouseY - lastMouseY;
    
    targetRotationY += dx * 0.01;
    targetRotationX += dy * 0.01;
    targetRotationX = constrain(targetRotationX, -PI/2 + 0.1, PI/2 - 0.1);
    
    lastMouseX = mouseX;
    lastMouseY = mouseY;
  }
}

void mouseWheel(MouseEvent event) {
  float e = event.getCount();
  
  if (isFullscreen || is3DMode) {
    targetZoom -= e * 0.1;
    targetZoom = constrain(targetZoom, 0.5, 3.0);
  }
}
