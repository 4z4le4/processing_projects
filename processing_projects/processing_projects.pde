// Map projection variables
float mapWidth = 960;
float mapHeight = 483;
float mapX = 50;
float mapY = 120;

// Background map image
PImage mapImage;

// 3D Globe settings
float globeRadius = 200;
PShape globe;
PGraphics globeTexture;

// Dashboard panels
float panelX = 1050;
float panelY = 120;
float panelWidth = 350;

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
int playSpeed = 1;
int frameCounter = 0;
int[] speedFrames = {30, 15, 5};

// UI Elements
Button toggle3DButton;
Button fullscreenButton;
Button playButton;
Button resetButton;
Slider yearSlider;
SpeedSelector speedSelector;
FileSelector fileSelector;

// File selection
ArrayList<String> csvFiles;
String selectedFilePath = "";
boolean showFileMenu = false;

// Hovered meteorite
Meteorite hoveredMeteorite = null;

Meteorite displayedMeteorite = null;
float infoHideTimer = 0;

void setup() {
  size(1450, 900, P3D);
  smooth();
  
  mapImage = loadImage("data/MapChart_Map.png");
  if (mapImage != null) {
    mapImage.resize((int)mapWidth, (int)mapHeight);
  } else {
    println("Warning: MapChart_Map.png not found!");
  }
  
  fileSelector = new FileSelector(1050, mapY - 60, 350, 50);
  yearSlider = new Slider(mapX, 80, mapWidth, 25, minYear, maxYear);
  
  toggle3DButton = new Button(mapX + 10, mapY + mapHeight + 15, 100, 35, "3D View");
  fullscreenButton = new Button(mapX + 120, mapY + mapHeight + 15, 120, 35, "Fullscreen");
  playButton = new Button(mapX + 250, mapY + mapHeight + 15, 80, 35, "Play");
  resetButton = new Button(mapX + 340, mapY + mapHeight + 15, 80, 35, "Reset");
  speedSelector = new SpeedSelector(mapX + 430, mapY + mapHeight + 15, 150, 35);
  
  allMeteorites = new ArrayList<Meteorite>();
  filteredMeteorites = new ArrayList<Meteorite>();
  csvFiles = new ArrayList<String>();
  
  scanDatasetFolder();
  
  if (csvFiles.size() > 0) {
    selectedFilePath = "data/dataset/" + csvFiles.get(0);
    loadMeteorites();
    updateFilteredMeteorites();
  }
  
  createGlobeTexture();
  globe = createShape(SPHERE, globeRadius);
  globe.setTexture(globeTexture);
  globe.setStroke(false);
}

void scanDatasetFolder() {
  File datasetDir = new File(dataPath("dataset"));
  
  if (!datasetDir.exists()) {
    println("Error: data/dataset folder not found!");
    return;
  }
  
  File[] files = datasetDir.listFiles();
  if (files != null) {
    for (File f : files) {
      if (f.isFile() && f.getName().toLowerCase().endsWith(".csv")) {
        csvFiles.add(f.getName());
      }
    }
  }
  
  if (csvFiles.size() > 0) {
    println("Found " + csvFiles.size() + " CSV files:");
    for (String filename : csvFiles) {
      println("  - " + filename);
    }
  } else {
    println("Warning: No CSV files found in data/dataset folder!");
  }
}

void draw() {
  background(235, 245, 250);
  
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
  drawHeader();
  fileSelector.display();
  drawMapPanelBackground();
  yearSlider.display();
  hint(ENABLE_DEPTH_TEST);
  
  if (is3DMode) {
    draw3DGlobe();
  } else {
    hint(DISABLE_DEPTH_TEST);
    draw2DMap();
    hint(ENABLE_DEPTH_TEST);
  }
  
  hint(DISABLE_DEPTH_TEST);
  toggle3DButton.display();
  fullscreenButton.display();
  playButton.display();
  resetButton.display();
  speedSelector.display();
  drawInfoPanels();
  
  drawMeteoriteInfoBottom();
  
  if (showFileMenu) {
    drawFileMenu();
  }
  
  hint(ENABLE_DEPTH_TEST);
}


void drawMeteoriteInfoBottom() {
  if (hoveredMeteorite != null) {
    displayedMeteorite = hoveredMeteorite;
    infoHideTimer = 300;
  } else if (infoHideTimer > 0) {
    infoHideTimer--;
  } else {
    displayedMeteorite = null;
  }
  
  if (displayedMeteorite != null) {
    float infoY = mapY + mapHeight + 55;
    float infoW = mapWidth;
    float infoH = 80;
    float infoX = mapX;
    
    fill(0, 0, 0, 20);
    noStroke();
    rect(infoX + 4, infoY + 4, infoW, infoH, 15);
    
    fill(20, 45, 60, 250);
    stroke(50, 200, 180, 200);
    strokeWeight(2);
    rect(infoX, infoY, infoW, infoH, 15);
    
    fill(40, 180, 160);
    noStroke();
    rect(infoX, infoY, infoW, 35, 15, 15, 0, 0);
    
    fill(255);
    textAlign(LEFT, CENTER);
    textSize(16);
    text(displayedMeteorite.name, infoX + 20, infoY + 17);    
    
    textSize(14);
    fill(200, 240, 235);
    float lineY = infoY + 50;
    
    String line1 = "Mass: " + formatMass(displayedMeteorite.mass) + 
                  "  |  Year: " + displayedMeteorite.year + 
                  "  |  Status: " + (displayedMeteorite.fell ? "Fell" : "Found") + 
                  "  |  Location: " + nf(displayedMeteorite.lat, 1, 2) + ", " + nf(displayedMeteorite.lon, 1, 2);
    text(line1, infoX + 20, lineY + 10);
  }
}

void drawFileMenu() {
  fill(0, 0, 0, 220);
  rect(0, 0, width, height);
  
  float menuY = 150;
  float menuHeight = min(csvFiles.size() * 50 + 40, 500);
  float menuX = (width - 400) / 2;
  
  fill(30, 50, 65);
  rect(menuX, menuY, 400, menuHeight + 20, 15);
  
  fill(30, 170, 150);
  textSize(18);
  textAlign(LEFT);
  text("SELECT CSV FILE", menuX + 20, menuY + 30);
  
  fill(100, 220, 200);
  textSize(28);
  textAlign(RIGHT);
  if (mouseX > menuX + 380 && mouseX < menuX + 400 && mouseY > menuY && mouseY < menuY + 20) {
    fill(150, 255, 235);
  }
  text("✕", menuX + 380, menuY + 20);
  
  float itemY = menuY + 50;
  int itemsToShow = min(csvFiles.size(), 9);
  
  for (int i = 0; i < itemsToShow; i++) {
    String filename = csvFiles.get(i);
    float itemX = menuX + 10;
    float itemW = 380;
    float itemH = 45;
    
    if (mouseX > itemX && mouseX < itemX + itemW && mouseY > itemY && mouseY < itemY + itemH) {
      fill(50, 200, 180, 150);
      rect(itemX, itemY, itemW, itemH, 8);
      fill(255);
    } else if (("data/dataset/" + filename).equals(selectedFilePath)) {
      fill(30, 170, 150, 120);
      rect(itemX, itemY, itemW, itemH, 8);
      fill(255);
    } else {
      fill(200, 230, 225);
    }
    
    textSize(14);
    textAlign(LEFT);
    text(filename, itemX + 15, itemY + 28);
    
    itemY += 50;
  }
}

void drawHeader() {
  noStroke();
  for (int i = 0; i < 70; i++) {
    float alpha = map(i, 0, 70, 25, 0);
    fill(30, 170, 150, alpha);
    rect(0, i, width, 1);
  }
  
  fill(20, 60, 75);
  textAlign(LEFT);
  textSize(32);
  text("Meteorite Landing Dashboard", 50, 35);
  
  textSize(13);
  fill(80, 140, 130);
  text("The Meteoritical Society via NASA Open Data Portal | Showing: " + currentYear, 50, 55);
}

void drawMapPanelBackground() {
  fill(0, 0, 0, 12);
  noStroke();
  rect(mapX + 4, mapY + 4, mapWidth, mapHeight, 15);
  
  for (int i = 0; i < mapHeight; i++) {
    float inter = map(i, 0, mapHeight, 0, 1);
    int c = lerpColor(color(255, 255, 255), color(240, 252, 250), inter);
    stroke(c);
    strokeWeight(1);
    line(mapX, mapY + i, mapX + mapWidth, mapY + i);
  }
  
  stroke(100, 220, 200);
  strokeWeight(2);
  noFill();
  rect(mapX, mapY, mapWidth, mapHeight, 15);
}

void draw2DMap() {
  pushMatrix();
  translate(mapX, mapY);
  
  if (mapImage != null) {
    image(mapImage, 0, 0);
  } else {
    drawWorldMap();
  }
  
  drawMeteoritePoints2D();
  popMatrix();
}

void draw3DGlobe() {
  fill(15, 25, 35);
  noStroke();
  rect(mapX, mapY, mapWidth, mapHeight);
  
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
    float z = -globeRadius * sin(phi) * sin(theta);
    
    translate(x, y, z);
    
    float size = map(log(m.mass + 1), 0, 15, 3, 15);
    size = constrain(size, 3, 15);
    
    if (m.fell) {
      fill(255, 120, 100, 230);
      emissive(60, 10, 0);
    } else {
      fill(80, 220, 200, 230);
      emissive(0, 40, 35);
    }
    
    sphere(size/2);
    popMatrix();
  }
}

void createGlobeTexture() {
  globeTexture = createGraphics(800, 400);
  globeTexture.beginDraw();
  
  if (mapImage != null) {
    PImage textureImg = mapImage.copy();
    textureImg.resize(800, 400);
    globeTexture.image(textureImg, 0, 0);
  } else {
    for (int i = 0; i < globeTexture.height; i++) {
      float inter = map(i, 0, globeTexture.height, 0, 1);
      int c = lerpColor(color(25, 85, 100), color(40, 120, 135), inter);
      globeTexture.stroke(c);
      globeTexture.line(0, i, globeTexture.width, i);
    }
    
    globeTexture.stroke(50, 150, 140, 100);
    globeTexture.strokeWeight(1);
    for (int i = 0; i < globeTexture.width; i += 80) {
      globeTexture.line(i, 0, i, globeTexture.height);
    }
    for (int i = 0; i < globeTexture.height; i += 80) {
      globeTexture.line(0, i, globeTexture.width, i);
    }
  }
  
  globeTexture.endDraw();
}

void drawWorldMap() {
  stroke(180, 220, 215);
  strokeWeight(1);
  
  for (int lat = -60; lat <= 60; lat += 30) {
    float y = map(lat, 90, -90, 0, mapHeight);
    line(0, y, mapWidth, y);
  }
  
  for (int lon = -120; lon <= 120; lon += 60) {
    float x = map(lon, -180, 180, 0, mapWidth);
    line(x, 0, x, mapHeight);
  }
}

void drawMeteoritePoints2D() {
  hoveredMeteorite = null;
  
  for (Meteorite m : filteredMeteorites) {
    float x = map(m.lon, -180, 180, 0, mapWidth);
    float y = map(m.lat, 90, -90, 0, mapHeight);
    
    float size = map(log(m.mass + 1), 0, 15, 3, 12);
    size = constrain(size, 3, 12);
    
    if (m.fell) {
      fill(255, 120, 100, 60);
      noStroke();
      ellipse(x, y, size * 2.2, size * 2.2);
      fill(255, 120, 100, 220);
    } else {
      fill(80, 220, 200, 60);
      noStroke();
      ellipse(x, y, size * 2.2, size * 2.2);
      fill(80, 220, 200, 220);
    }
    
    ellipse(x, y, size, size);
    
    if (!is3DMode && dist(mouseX - mapX, mouseY - mapY, x, y) < size/2 + 8) {
      hoveredMeteorite = m;
    }
  }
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
  fill(0, 0, 0, 12);
  noStroke();
  rect(panelX + 4, y + 4, panelWidth, 180, 15);
  
  fill(255);
  rect(panelX, y, panelWidth, 180, 15);
  
  fill(30, 170, 150);
  noStroke();
  rect(panelX, y, panelWidth, 40, 15, 15, 0, 0);
  
  fill(255);
  textSize(18);
  textAlign(LEFT);
  text("Total Statistics", panelX + 15, y + 27);
  
  fill(60, 80, 90);
  textSize(14);
  text("Total Meteorites:", panelX + 15, y + 70);
  text("Total Mass:", panelX + 15, y + 100);
  text("Average Mass:", panelX + 15, y + 130);
  text("Date Range:", panelX + 15, y + 160);
  
  fill(30, 60, 75);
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
  fill(0, 0, 0, 12);
  noStroke();
  rect(panelX + 4, y + 4, panelWidth, 180, 15);
  
  fill(255);
  rect(panelX, y, panelWidth, 180, 15);
  
  fill(30, 170, 150);
  noStroke();
  rect(panelX, y, panelWidth, 40, 15, 15, 0, 0);
  
  fill(255);
  textSize(18);
  textAlign(LEFT);
  text("Fell vs Found", panelX + 15, y + 27);
  
  float centerX = panelX + panelWidth/2;
  float centerY = y + 105;
  float radius = 55;
  
  float fellAngle = totalMeteorites > 0 ? map(fellCount, 0, totalMeteorites, 0, TWO_PI) : 0;
  
  fill(0, 0, 0, 20);
  noStroke();
  ellipse(centerX + 2, centerY + 2, radius*2, radius*2);
  
  noStroke();
  fill(255, 120, 100);
  arc(centerX, centerY, radius*2, radius*2, 0, fellAngle, PIE);
  
  fill(80, 220, 200);
  arc(centerX, centerY, radius*2, radius*2, fellAngle, TWO_PI, PIE);
  
  textSize(13);
  fill(255, 120, 100);
  rect(panelX + 250, y + 75, 18, 18, 4);
  fill(60, 80, 90);
  textAlign(LEFT);
  text("Fell: " + nfc(fellCount), panelX + 275, y + 87);
  
  fill(80, 220, 200);
  rect(panelX + 250, y + 105, 18, 18, 4);
  fill(60, 80, 90);
  text("Found: " + nfc(foundCount), panelX + 275, y + 117);
  
  textSize(11);
  fill(100, 120, 130);
  if (totalMeteorites > 0) {
    text(nf(100.0 * fellCount / totalMeteorites, 0, 1) + "%", panelX + 275, y + 100);
    text(nf(100.0 * foundCount / totalMeteorites, 0, 1) + "%", panelX + 275, y + 130);
  }
}

void drawMassPanel(float y) {
  fill(0, 0, 0, 12);
  noStroke();
  rect(panelX + 4, y + 4, panelWidth, 180, 15);
  
  fill(255);
  rect(panelX, y, panelWidth, 180, 15);
  
  fill(30, 170, 150);
  noStroke();
  rect(panelX, y, panelWidth, 40, 15, 15, 0, 0);
  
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
  
  float barWidth = 55;
  float barSpacing = 10;
  float startX = panelX + 25;
  float baseY = y + 155;
  
  int maxBin = max(bins);
  if (maxBin == 0) maxBin = 1;
  
  noStroke();
  for (int i = 0; i < bins.length; i++) {
    float barHeight = map(bins[i], 0, maxBin, 0, 90);
    
    fill(30, 170, 150);
    rect(startX + i * (barWidth + barSpacing), baseY - barHeight, barWidth, barHeight, 6, 6, 0, 0);
    
    fill(80, 220, 200);
    rect(startX + i * (barWidth + barSpacing), baseY - barHeight, barWidth, barHeight/2, 6, 6, 0, 0);
    
    if (bins[i] > 0) {
      fill(255);
      textSize(11);
      textAlign(CENTER);
      text(bins[i], startX + i * (barWidth + barSpacing) + barWidth/2, baseY - barHeight - 5);
    }
    
    fill(60, 80, 90);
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
  if (selectedFilePath.isEmpty()) {
    println("Error: No file selected!");
    return;
  }
  
  Table table = loadTable(selectedFilePath, "header");
  
  if (table == null) {
    println("Error: Could not load file: " + selectedFilePath);
    return;
  }
  
  println("Loading " + table.getRowCount() + " meteorites from: " + selectedFilePath);
  
  allMeteorites.clear();
  minYear = 9999;
  maxYear = 0;
  
  for (TableRow row : table.rows()) {
    try {
      String name = row.getString("name");
      if (name == null || name.trim().equals("")) continue;
      
      float mass = 0;
      String massStr = row.getString("mass (g)");
      if (massStr != null && !massStr.trim().equals("")) {
        try {
          mass = Float.parseFloat(massStr);
        } catch (Exception e) {
          mass = 0;
        }
      }
      
      String fallStatus = row.getString("fall");
      boolean fell = fallStatus != null && fallStatus.equals("Fell");
      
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
      
      if (hasLocation && year > 0 && year <= 2025) {
        Meteorite m = new Meteorite(name, lat, lon, mass, fell, year);
        allMeteorites.add(m);
        
        if (year < minYear) minYear = year;
        if (year > maxYear) maxYear = year;
      }
    } catch (Exception e) {
      continue;
    }
  }
  
  println("Loaded " + allMeteorites.size() + " valid meteorites");
  println("Year range: " + minYear + " - " + maxYear);
  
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

void drawFullscreen3D() {
  background(20, 35, 45);
  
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
  
  fill(100, 220, 200);
  noStroke();
  rect(width - 130, 20, 110, 45, 12);
  fill(40, 180, 160);
  rect(width - 130, 20, 110, 22, 12, 12, 0, 0);
  
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(18);
  text("✕ Exit", width - 75, 42);
  
  fill(0, 0, 0, 200);
  noStroke();
  rect(20, 20, 280, 120, 12);
  
  fill(100, 220, 200);
  textSize(16);
  textAlign(LEFT);
  text("Statistics", 35, 45);
  
  fill(200, 240, 235);
  textSize(13);
  text("Meteorites: " + nfc(totalMeteorites), 35, 70);
  text("Fell: " + fellCount + " | Found: " + foundCount, 35, 92);
  text("Total Mass: " + formatMass(totalMass), 35, 114);
  
  hint(ENABLE_DEPTH_TEST);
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
  } else if (showFileMenu) {
    float menuX = (width - 400) / 2;
    if (mouseX > menuX + 380 && mouseX < menuX + 400 && mouseY > 150 && mouseY < 170) {
      showFileMenu = false;
      return;
    }
    
    float menuY = 150;
    float itemY = menuY + 50;
    int itemsToShow = min(csvFiles.size(), 9);
    
    for (int i = 0; i < itemsToShow; i++) {
      String filename = csvFiles.get(i);
      float itemX = menuX + 10;
      float itemW = 380;
      float itemH = 45;
      
      if (mouseX > itemX && mouseX < itemX + itemW && mouseY > itemY && mouseY < itemY + itemH) {
        selectedFilePath = "data/dataset/" + filename;
        showFileMenu = false;
        loadMeteorites();
        updateFilteredMeteorites();
        return;
      }
      
      itemY += 50;
    }
  } else {
    if (fileSelector.isMouseOver()) {
      showFileMenu = !showFileMenu;
      return;
    }
    
    if (yearSlider.isMouseOver()) {
      yearSlider.pressed = true;
      isPlaying = false;
      playButton.label = "Play";
    }
    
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
    
    if (speedSelector.isMouseOver()) {
      playSpeed = (playSpeed % 3) + 1;
    }
    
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
    targetRotationX -= dy * 0.01;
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

