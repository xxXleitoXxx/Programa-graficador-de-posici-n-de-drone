import processing.serial.*;

Serial miPuerto;

// Variables globales para guardar la rotación
float yaw = 0;
float pitch = 0;
float roll = 0;

void setup() {
  size(900, 700, P3D); 
  
  printArray(Serial.list()); 
  
  // --- CAMBIAR ESTE ÍNDICE AL TUYO ---
  String puertoArduino = Serial.list()[0];
  miPuerto = new Serial(this, puertoArduino, 115200);
  
  // IMPORTANTE: esperar un poco para que Arduino reinicie
  delay(3000);

  // ← ENVIAR "1" APENAS SE CONECTA PARA ACTIVAR EL SENSOR
  miPuerto.write('1');
  println(">>> Enviado '1' al Arduino");

  miPuerto.bufferUntil('\n');
}

void draw() {
  background(20);
  lights();
  
  translate(width / 2, height / 2, 0);
  
  // Aplicar las rotaciones del MPU6050
  rotateZ(yaw);   
  rotateX(pitch); 
  rotateY(roll);  

  drawDrone();
}

void drawDrone() {
  stroke(255);
  fill(120, 160, 255);

  // Cuerpo central
  box(120, 20, 50);

  // Brazos
  strokeWeight(6);
  stroke(0, 200, 255);

  line(-150, 0, 0, 150, 0, 0);
  line(0, -150, 0, 0, 150, 0);

  // Hélices
  drawPropeller(-150, 0, 0);
  drawPropeller(150, 0, 0);
  drawPropeller(0, -150, 0);
  drawPropeller(0, 150, 0);
}

void drawPropeller(float x, float y, float z) {
  pushMatrix();
  translate(x, y, z);
  fill(180, 220, 255);
  ellipse(0, 0, 60, 60);
  popMatrix();
}

// ----------------------------
//   LECTURA DEL SERIAL
// ----------------------------
void serialEvent(Serial p) {
  String datos = p.readStringUntil('\n');
  if (datos == null) return;

  datos = trim(datos);

  if (!datos.startsWith("ypr")) return;

  String[] v = split(datos, '\t');

  if (v.length == 4) {
    try {
      yaw   = float(v[1]);
      pitch = float(v[2]);
      roll  = float(v[3]);
    } 
    catch (Exception e) {
      println("Error convirtiendo datos:", e);
    }
  }
}
