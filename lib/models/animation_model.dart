import 'package:flutter/material.dart';

class AnimationModel {
  final String id;
  final String name;
  final Color primaryColor;
  final Color secondaryColor;
  final AnimationType type;
  final AnimationCategory category;
  final String? gifAssetPath;

  const AnimationModel({
    required this.id,
    required this.name,
    required this.primaryColor,
    required this.secondaryColor,
    required this.type,
    required this.category,
    this.gifAssetPath,
  });

  bool get isGif => gifAssetPath != null && gifAssetPath!.endsWith('.gif');

  AnimationModel copyWith({Color? primaryColor, Color? secondaryColor}) =>
      AnimationModel(
        id: id,
        name: name,
        primaryColor: primaryColor ?? this.primaryColor,
        secondaryColor: secondaryColor ?? this.secondaryColor,
        type: type,
        category: category,
        gifAssetPath: gifAssetPath,
      );
}

enum AnimationType {
  // Electric
  neon,
  pulse,
  spark,
  matrix,
  plasma,
  hologram,
  // Energy
  fire,
  wave,
  glow,
  aurora,
  lavaLamp,
  neonSunset,
  // Fun
  candyJar,
  coffeeCup,
  beerGlass,
  fishTank,
  bubbleTea,
  potion,
  // iPhone
  iosBattery,
  magSafe,
  proMax,
  dynamicIsland,
  titanium,
  appleGlass,
  // Nature
  rain,
  forest,
  cherryBlossom,
  thunderStorm,
  snowfall,
  tropicalSunset,
  // Cosmic
  starField,
  galaxy,
  blackHole,
  nebula2,
  comet,
  milkyWay,
  // Capybara
  kapibaraKahve,
  kapibaraDans,
  kapibaraEkip,
  kapibaraPara,
  // Ninja
  ninjaSavasci,
  geceNinja,
  ninjaHareket,
  dovusNinja,
  ninjaKosuyor,
  ninjaGolge,
  // PowerGLOW
  powerGlow1,
  powerGlow2,
  powerGlow3,
  powerGlow4,
  powerGlow5,
  powerGlow6,
}

enum AnimationCategory {
  electric,
  energy,
  fun,
  iphone,
  nature,
  cosmic,
  capybara,
  ninja,
  powerglow,
}

extension AnimationTypeX on AnimationType {
  bool get isContainer =>
      this == AnimationType.candyJar ||
      this == AnimationType.coffeeCup ||
      this == AnimationType.beerGlass ||
      this == AnimationType.fishTank ||
      this == AnimationType.bubbleTea ||
      this == AnimationType.potion;
}

class CategoryInfo {
  final String emoji;
  final String name;
  final AnimationCategory category;
  const CategoryInfo(this.emoji, this.name, this.category);
}

const List<CategoryInfo> animationCategories = [
  CategoryInfo('⚡', 'Elektrik', AnimationCategory.electric),
  CategoryInfo('🔥', 'Enerji', AnimationCategory.energy),
  CategoryInfo('🎪', 'Eğlence', AnimationCategory.fun),
  CategoryInfo('🍎', 'iPhone', AnimationCategory.iphone),
  CategoryInfo('🌿', 'Doğa', AnimationCategory.nature),
  CategoryInfo('🌌', 'Uzay', AnimationCategory.cosmic),
  CategoryInfo('🦦', 'Kapibara', AnimationCategory.capybara),
  CategoryInfo('🥷', 'Ninja', AnimationCategory.ninja),
  CategoryInfo('🌟', 'PowerGLOW', AnimationCategory.powerglow),
];

final List<AnimationModel> builtinAnimations = [
  // ⚡ Electric
  AnimationModel(
    id: '1',
    name: 'Neon Glow',
    primaryColor: Color(0xFF00F5FF),
    secondaryColor: Color(0xFF0080FF),
    type: AnimationType.neon,
    category: AnimationCategory.electric,
  ),
  AnimationModel(
    id: '3',
    name: 'Pulse Wave',
    primaryColor: Color(0xFF00FF88),
    secondaryColor: Color(0xFF00CCFF),
    type: AnimationType.pulse,
    category: AnimationCategory.electric,
  ),
  AnimationModel(
    id: '4',
    name: 'Spark Storm',
    primaryColor: Color(0xFFFFFF00),
    secondaryColor: Color(0xFFFF00FF),
    type: AnimationType.spark,
    category: AnimationCategory.electric,
  ),
  AnimationModel(
    id: '11',
    name: 'Matrix Rain',
    primaryColor: Color(0xFF00FF41),
    secondaryColor: Color(0xFF008F11),
    type: AnimationType.matrix,
    category: AnimationCategory.electric,
  ),
  AnimationModel(
    id: '12',
    name: 'Plasma Ball',
    primaryColor: Color(0xFF8800FF),
    secondaryColor: Color(0xFF00FFFF),
    type: AnimationType.plasma,
    category: AnimationCategory.electric,
  ),
  AnimationModel(
    id: '13',
    name: 'Hologram',
    primaryColor: Color(0xFF00CCFF),
    secondaryColor: Color(0xFF4400FF),
    type: AnimationType.hologram,
    category: AnimationCategory.electric,
  ),
  // 🔥 Energy
  AnimationModel(
    id: '2',
    name: 'Fire Charge',
    primaryColor: Color(0xFFFF6B00),
    secondaryColor: Color(0xFFFFD700),
    type: AnimationType.fire,
    category: AnimationCategory.energy,
  ),
  AnimationModel(
    id: '5',
    name: 'Ocean Wave',
    primaryColor: Color(0xFF0066FF),
    secondaryColor: Color(0xFF00FFCC),
    type: AnimationType.wave,
    category: AnimationCategory.energy,
  ),
  AnimationModel(
    id: '6',
    name: 'Purple Glow',
    primaryColor: Color(0xFFBB00FF),
    secondaryColor: Color(0xFFFF00AA),
    type: AnimationType.glow,
    category: AnimationCategory.energy,
  ),
  AnimationModel(
    id: '14',
    name: 'Aurora',
    primaryColor: Color(0xFF00FF88),
    secondaryColor: Color(0xFF8800FF),
    type: AnimationType.aurora,
    category: AnimationCategory.energy,
  ),
  AnimationModel(
    id: '15',
    name: 'Lava Lamp',
    primaryColor: Color(0xFFFF4400),
    secondaryColor: Color(0xFFFF8800),
    type: AnimationType.lavaLamp,
    category: AnimationCategory.energy,
  ),
  AnimationModel(
    id: '16',
    name: 'Neon Sunset',
    primaryColor: Color(0xFFFF6B35),
    secondaryColor: Color(0xFFFF00AA),
    type: AnimationType.neonSunset,
    category: AnimationCategory.energy,
  ),
  // 🍎 iPhone
  AnimationModel(
    id: '19',
    name: 'iOS Batarya',
    primaryColor: Color(0xFF32D74B),
    secondaryColor: Color(0xFF30D158),
    type: AnimationType.iosBattery,
    category: AnimationCategory.iphone,
  ),
  AnimationModel(
    id: '20',
    name: 'MagSafe',
    primaryColor: Color(0xFF32D74B),
    secondaryColor: Color(0xFF00C7BE),
    type: AnimationType.magSafe,
    category: AnimationCategory.iphone,
  ),
  AnimationModel(
    id: '21',
    name: 'Pro Max',
    primaryColor: Color(0xFF8E8E93),
    secondaryColor: Color(0xFF636366),
    type: AnimationType.proMax,
    category: AnimationCategory.iphone,
  ),
  AnimationModel(
    id: '22',
    name: 'Dynamic Island',
    primaryColor: Color(0xFF007AFF),
    secondaryColor: Color(0xFF5AC8FA),
    type: AnimationType.dynamicIsland,
    category: AnimationCategory.iphone,
  ),
  AnimationModel(
    id: '23',
    name: 'Titanium',
    primaryColor: Color(0xFFB0B0B8),
    secondaryColor: Color(0xFF6D6D6D),
    type: AnimationType.titanium,
    category: AnimationCategory.iphone,
  ),
  AnimationModel(
    id: '24',
    name: 'Apple Glass',
    primaryColor: Color(0xFF80DEEA),
    secondaryColor: Color(0xFFE0F7FA),
    type: AnimationType.appleGlass,
    category: AnimationCategory.iphone,
  ),
  // 🌿 Nature
  AnimationModel(
    id: '25',
    name: 'Yağmur',
    primaryColor: Color(0xFF4FC3F7),
    secondaryColor: Color(0xFF0288D1),
    type: AnimationType.rain,
    category: AnimationCategory.nature,
  ),
  AnimationModel(
    id: '26',
    name: 'Orman',
    primaryColor: Color(0xFF66BB6A),
    secondaryColor: Color(0xFF1B5E20),
    type: AnimationType.forest,
    category: AnimationCategory.nature,
  ),
  AnimationModel(
    id: '27',
    name: 'Kiraz Çiçeği',
    primaryColor: Color(0xFFFFB7C5),
    secondaryColor: Color(0xFFFF6B8A),
    type: AnimationType.cherryBlossom,
    category: AnimationCategory.nature,
  ),
  AnimationModel(
    id: '28',
    name: 'Fırtına',
    primaryColor: Color(0xFF78909C),
    secondaryColor: Color(0xFFFFCC02),
    type: AnimationType.thunderStorm,
    category: AnimationCategory.nature,
  ),
  AnimationModel(
    id: '29',
    name: 'Kar Yağışı',
    primaryColor: Color(0xFFE3F2FD),
    secondaryColor: Color(0xFF90CAF9),
    type: AnimationType.snowfall,
    category: AnimationCategory.nature,
  ),
  AnimationModel(
    id: '30',
    name: 'Gün Batımı',
    primaryColor: Color(0xFFFF6B35),
    secondaryColor: Color(0xFFFF4081),
    type: AnimationType.tropicalSunset,
    category: AnimationCategory.nature,
  ),
  // 🌌 Cosmic
  AnimationModel(
    id: '31',
    name: 'Yıldız Tarlası',
    primaryColor: Color(0xFFE0E0E0),
    secondaryColor: Color(0xFFFFD740),
    type: AnimationType.starField,
    category: AnimationCategory.cosmic,
  ),
  AnimationModel(
    id: '32',
    name: 'Galaksi',
    primaryColor: Color(0xFF7C4DFF),
    secondaryColor: Color(0xFF448AFF),
    type: AnimationType.galaxy,
    category: AnimationCategory.cosmic,
  ),
  AnimationModel(
    id: '33',
    name: 'Kara Delik',
    primaryColor: Color(0xFFFF6E40),
    secondaryColor: Color(0xFF7C4DFF),
    type: AnimationType.blackHole,
    category: AnimationCategory.cosmic,
  ),
  AnimationModel(
    id: '34',
    name: 'Nebula II',
    primaryColor: Color(0xFFEA80FC),
    secondaryColor: Color(0xFF82B1FF),
    type: AnimationType.nebula2,
    category: AnimationCategory.cosmic,
  ),
  AnimationModel(
    id: '35',
    name: 'Kuyruklu Yıldız',
    primaryColor: Color(0xFF80D8FF),
    secondaryColor: Color(0xFFFFFFFF),
    type: AnimationType.comet,
    category: AnimationCategory.cosmic,
  ),
  AnimationModel(
    id: '36',
    name: 'Samanyolu',
    primaryColor: Color(0xFFCE93D8),
    secondaryColor: Color(0xFF7E57C2),
    type: AnimationType.milkyWay,
    category: AnimationCategory.cosmic,
  ),
  // 🦦 Capybara
  AnimationModel(
    id: '37',
    name: 'Yorgun Kahve',
    primaryColor: Color(0xFF8B5E3C),
    secondaryColor: Color(0xFFD4A96A),
    type: AnimationType.kapibaraKahve,
    category: AnimationCategory.capybara,
    gifAssetPath: 'assets/gifs/Tired Coffee GIF.gif',
  ),
  AnimationModel(
    id: '38',
    name: 'Mutlu Dans',
    primaryColor: Color(0xFFFF6B8A),
    secondaryColor: Color(0xFFFFE66D),
    type: AnimationType.kapibaraDans,
    category: AnimationCategory.capybara,
    gifAssetPath: 'assets/gifs/Happy Dance GIF.gif',
  ),
  AnimationModel(
    id: '39',
    name: 'Ekip Wow',
    primaryColor: Color(0xFF00BCD4),
    secondaryColor: Color(0xFF4CAF50),
    type: AnimationType.kapibaraEkip,
    category: AnimationCategory.capybara,
    gifAssetPath: 'assets/gifs/Team Wow GIF.gif',
  ),
  AnimationModel(
    id: '40',
    name: 'Yorgun Para',
    primaryColor: Color(0xFFFFD700),
    secondaryColor: Color(0xFF66BB6A),
    type: AnimationType.kapibaraPara,
    category: AnimationCategory.capybara,
    gifAssetPath: 'assets/gifs/Tired Money GIF.gif',
  ),
  // 🥷 Ninja
  AnimationModel(
    id: '41',
    name: 'Ninja Savaşçı',
    primaryColor: Color(0xFF212121),
    secondaryColor: Color(0xFFFF1744),
    type: AnimationType.ninjaSavasci,
    category: AnimationCategory.ninja,
    gifAssetPath: 'assets/gifs/ninja1.gif',
  ),
  AnimationModel(
    id: '42',
    name: 'Gece Ninja',
    primaryColor: Color(0xFF1A237E),
    secondaryColor: Color(0xFF7C4DFF),
    type: AnimationType.geceNinja,
    category: AnimationCategory.ninja,
    gifAssetPath: 'assets/gifs/ninja2.gif',
  ),
  AnimationModel(
    id: '43',
    name: 'Ninja Hareket',
    primaryColor: Color(0xFF263238),
    secondaryColor: Color(0xFF00E5FF),
    type: AnimationType.ninjaHareket,
    category: AnimationCategory.ninja,
    gifAssetPath: 'assets/gifs/ninja3.gif',
  ),
  AnimationModel(
    id: '44',
    name: 'Dövüş Ninja',
    primaryColor: Color(0xFF37474F),
    secondaryColor: Color(0xFFFFD600),
    type: AnimationType.dovusNinja,
    category: AnimationCategory.ninja,
    gifAssetPath: 'assets/gifs/ninja4.gif',
  ),
  AnimationModel(
    id: '45',
    name: 'Koşan Ninja',
    primaryColor: Color(0xFF1B5E20),
    secondaryColor: Color(0xFF69F0AE),
    type: AnimationType.ninjaKosuyor,
    category: AnimationCategory.ninja,
    gifAssetPath: 'assets/gifs/ninja5.gif',
  ),
  AnimationModel(
    id: '46',
    name: 'Ninja Gölge',
    primaryColor: Color(0xFF0D0D0D),
    secondaryColor: Color(0xFFB0BEC5),
    type: AnimationType.ninjaGolge,
    category: AnimationCategory.ninja,
    gifAssetPath: 'assets/gifs/ninja6.gif',
  ),
  // 🌟 PowerGLOW
  AnimationModel(
    id: '47',
    name: 'PowerGLOW I',
    primaryColor: Color(0xFF00F5FF),
    secondaryColor: Color(0xFF7C4DFF),
    type: AnimationType.powerGlow1,
    category: AnimationCategory.powerglow,
    gifAssetPath: 'assets/gifs/PowerGLOW1.gif',
  ),
  AnimationModel(
    id: '48',
    name: 'PowerGLOW II',
    primaryColor: Color(0xFFFF6B35),
    secondaryColor: Color(0xFFFFD700),
    type: AnimationType.powerGlow2,
    category: AnimationCategory.powerglow,
    gifAssetPath: 'assets/gifs/PowerGLOW2.gif',
  ),
  AnimationModel(
    id: '49',
    name: 'PowerGLOW III',
    primaryColor: Color(0xFFBB00FF),
    secondaryColor: Color(0xFF00F5FF),
    type: AnimationType.powerGlow3,
    category: AnimationCategory.powerglow,
    gifAssetPath: 'assets/gifs/PowerGLOW3.gif',
  ),
  AnimationModel(
    id: '50',
    name: 'PowerGLOW IV',
    primaryColor: Color(0xFF00FF88),
    secondaryColor: Color(0xFF00CCFF),
    type: AnimationType.powerGlow4,
    category: AnimationCategory.powerglow,
    gifAssetPath: 'assets/gifs/PowerGLOW4.gif',
  ),
  AnimationModel(
    id: '51',
    name: 'PowerGLOW V',
    primaryColor: Color(0xFFFF00AA),
    secondaryColor: Color(0xFFFFD700),
    type: AnimationType.powerGlow5,
    category: AnimationCategory.powerglow,
    gifAssetPath: 'assets/gifs/PowerGLOW5.gif',
  ),
  AnimationModel(
    id: '52',
    name: 'PowerGLOW VI',
    primaryColor: Color(0xFFFFD700),
    secondaryColor: Color(0xFFFF6B35),
    type: AnimationType.powerGlow6,
    category: AnimationCategory.powerglow,
    gifAssetPath: 'assets/gifs/PowerGLOW6.gif',
  ),
  // 🎪 Fun
  AnimationModel(
    id: '7',
    name: 'Candy Jar',
    primaryColor: Color(0xFFFF6EB4),
    secondaryColor: Color(0xFFFFE66D),
    type: AnimationType.candyJar,
    category: AnimationCategory.fun,
  ),
  AnimationModel(
    id: '8',
    name: 'Coffee Cup',
    primaryColor: Color(0xFF8B5E3C),
    secondaryColor: Color(0xFFD4A96A),
    type: AnimationType.coffeeCup,
    category: AnimationCategory.fun,
  ),
  AnimationModel(
    id: '9',
    name: 'Beer Glass',
    primaryColor: Color(0xFFFFBB00),
    secondaryColor: Color(0xFFFF8C00),
    type: AnimationType.beerGlass,
    category: AnimationCategory.fun,
  ),
  AnimationModel(
    id: '10',
    name: 'Fish Tank',
    primaryColor: Color(0xFF00BFFF),
    secondaryColor: Color(0xFF00E5CC),
    type: AnimationType.fishTank,
    category: AnimationCategory.fun,
  ),
  AnimationModel(
    id: '17',
    name: 'Bubble Tea',
    primaryColor: Color(0xFFFF9ABE),
    secondaryColor: Color(0xFFD4A5D6),
    type: AnimationType.bubbleTea,
    category: AnimationCategory.fun,
  ),
  AnimationModel(
    id: '18',
    name: 'Potion',
    primaryColor: Color(0xFF8800FF),
    secondaryColor: Color(0xFF00FFAA),
    type: AnimationType.potion,
    category: AnimationCategory.fun,
  ),
];
