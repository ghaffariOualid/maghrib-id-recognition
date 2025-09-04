import 'dart:io';

import 'package:image/image.dart' as img;

void main() async {
  print('🎨 Génération des icônes pour ETAFAT_OCR...');
  
  // Lire le logo source
  final logoFile = File('lib/logo.png');
  if (!logoFile.existsSync()) {
    print('❌ Fichier logo.png non trouvé dans lib/');
    return;
  }
  
  final logoBytes = await logoFile.readAsBytes();
  final logoImage = img.decodeImage(logoBytes);
  
  if (logoImage == null) {
    print('❌ Impossible de décoder le logo');
    return;
  }
  
  print('✅ Logo chargé: ${logoImage.width}x${logoImage.height}');
  
  // Générer les icônes Android
  await generateAndroidIcons(logoImage);
  
  // Générer les icônes iOS
  await generateIOSIcons(logoImage);
  
  // Générer les icônes Web
  await generateWebIcons(logoImage);
  
  print('🎉 Génération terminée !');
}

Future<void> generateAndroidIcons(img.Image logo) async {
  print('📱 Génération des icônes Android...');
  
  final androidSizes = [
    {'size': 48, 'density': 'mdpi'},
    {'size': 72, 'density': 'hdpi'},
    {'size': 96, 'density': 'xhdpi'},
    {'size': 144, 'density': 'xxhdpi'},
    {'size': 192, 'density': 'xxxhdpi'},
  ];
  
  for (final config in androidSizes) {
    final size = config['size'] as int;
    final density = config['density'] as String;
    
    final resized = img.copyResize(logo, width: size, height: size);
    final pngBytes = img.encodePng(resized);
    
    final dir = Directory('android/app/src/main/res/mipmap-$density');
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    
    final file = File('${dir.path}/ic_launcher.png');
    await file.writeAsBytes(pngBytes);
    print('  ✅ ${file.path}');
  }
}

Future<void> generateIOSIcons(img.Image logo) async {
  print('🍎 Génération des icônes iOS...');
  
  final iosSizes = [
    20, 29, 40, 58, 60, 80, 87, 120, 152, 167, 180, 1024
  ];
  
  final dir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }
  
  for (final size in iosSizes) {
    final resized = img.copyResize(logo, width: size, height: size);
    final pngBytes = img.encodePng(resized);
    
    final file = File('${dir.path}/Icon-${size}.png');
    await file.writeAsBytes(pngBytes);
    print('  ✅ ${file.path}');
  }
}

Future<void> generateWebIcons(img.Image logo) async {
  print('🌐 Génération des icônes Web...');
  
  final webSizes = [192, 512];
  
  final dir = Directory('web/icons');
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }
  
  for (final size in webSizes) {
    final resized = img.copyResize(logo, width: size, height: size);
    final pngBytes = img.encodePng(resized);
    
    // Icône normale
    final file = File('${dir.path}/Icon-${size}.png');
    await file.writeAsBytes(pngBytes);
    print('  ✅ ${file.path}');
    
    // Icône maskable (avec padding)
    final maskable = img.Image(width: size, height: size);
    img.fill(maskable, color: img.ColorRgb8(0, 150, 136)); // Couleur teal
    
    final logoSize = (size * 0.8).round(); // 80% de la taille
    final logoResized = img.copyResize(logo, width: logoSize, height: logoSize);
    final offsetX = (size - logoSize) ~/ 2;
    final offsetY = (size - logoSize) ~/ 2;
    
    img.compositeImage(maskable, logoResized, dstX: offsetX, dstY: offsetY);
    
    final maskableBytes = img.encodePng(maskable);
    final maskableFile = File('${dir.path}/Icon-maskable-${size}.png');
    await file.writeAsBytes(maskableBytes);
    print('  ✅ ${maskableFile.path}');
  }
  
  // Favicon
  final favicon = img.copyResize(logo, width: 32, height: 32);
  final faviconBytes = img.encodePng(favicon);
  final faviconFile = File('web/favicon.png');
  await faviconFile.writeAsBytes(faviconBytes);
  print('  ✅ ${faviconFile.path}');
}
