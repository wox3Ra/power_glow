import 'package:flutter/material.dart';

class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  static const _tips = [
    _Tip(
      '🔋',
      '%20-80 Arası Şarj',
      'Bataryayı %20 ile %80 arasında tutmak uzun vadeli sağlığı için en ideali. Tamamen boşaltmak veya sürekli %100\'de tutmak pil hücrelerini yıpratır. Mümkün olduğunda %80\'e gelince şarjı çıkar.',
      Color(0xFF00F5FF),
    ),
    _Tip(
      '🌡️',
      'Sıcaklık Kontrolü',
      'Şarj işlemi için ideal ortam sıcaklığı 16-22°C\'dir. Yüksek sıcaklık (35°C üstü) batarya kapasitesini kalıcı olarak düşürür. Arabada güneş altında veya yorganın altında şarj etmekten kaçın.',
      Color(0xFFFF6B00),
    ),
    _Tip(
      '⚡',
      'Hızlı Şarj Ne Zaman?',
      'Hızlı şarj pili ısıtır ve uzun vadede kapasiteyi azaltır. Acil durumlarda kullan; gece şarjında standart adaptör tercih et. Uyku sırasında hızlı şarj kullanmak gereksiz ısı stresine yol açar.',
      Color(0xFFFFD700),
    ),
    _Tip(
      '🌙',
      'Gece Şarjı Riski',
      'Pili tüm gece %100\'de tutmak "trickle charge" nedeniyle aşırı ısınmaya neden olabilir. Mümkünse zamanlayıcı kullan ya da %80\'de duran optimize şarj modunu etkinleştir.',
      Color(0xFF00FF88),
    ),
    _Tip(
      '🔌',
      'Orijinal Şarj Aleti',
      'Ucuz şarj aletleri hücreleri 3 kata kadar daha hızlı bozar. Orijinal veya sertifikalı (MFi / USB-IF) adaptörler kullan. Kablo kalitesi de en az adaptör kadar önemlidir.',
      Color(0xFFFF00AA),
    ),
    _Tip(
      '💪',
      'Güç Tasarrufu Modu',
      '%30\'un altına düştüğünde güç tasarrufu modunu aç. CPU hızını, arka plan yenilemeyi ve push bildirimleri azaltarak %20-30 daha fazla kullanım süresi sağlar.',
      Color(0xFFBB00FF),
    ),
    _Tip(
      '💡',
      'Ekran Parlaklığı',
      'Ekran bataryanın en büyük tüketicisidir. Otomatik parlaklık aç, karanlık mod kullan ve ekran süresini minimize et. Sadece bu adımlar günlük kullanımı ortalama 1-2 saat uzatabilir.',
      Color(0xFF00CCFF),
    ),
    _Tip(
      '📡',
      'Kablosuz Sinyaller',
      'Kullanmadığında WiFi, Bluetooth ve GPS\'i kapat. Bu radyolar arka planda sürekli tarama yaparak fark edilmeden pil tüketir. Uçak modundan çıkarken seçici olun.',
      Color(0xFF0066FF),
    ),
    _Tip(
      '📱',
      'Arka Plan Uygulamaları',
      'Kullanmadığın uygulamaları kapat; özellikle konuma erişen (sosyal medya, harita, hava durumu) uygulamalar sürekli pil harcar. Ayarlardan arka plan uygulama yenilemesini sınırla.',
      Color(0xFFFF8C00),
    ),
    _Tip(
      '💾',
      'Depolama ve Batarya',
      'Telefon deposu doluyken işlemci daha çok çalışır ve batarya daha hızlı tükenir. Gereksiz fotoğraf ve uygulamaları sil, %20 boş alan bırakmayı hedefle.',
      Color(0xFF39FF14),
    ),
    _Tip(
      '🔄',
      'Kalibrasyon',
      'Batarya göstergesi yanlış okuyorsa tam şarj → tam boşaltma → tam şarj döngüsü yap. Ayda bir kez yapılan bu işlem gösterge doğruluğunu artırır.',
      Color(0xFFFF4DA6),
    ),
    _Tip(
      '📶',
      'Zayıf Sinyal Tüketimi',
      'Çekimin zayıf olduğu yerlerde telefon sürekli baz istasyonu arar; bu en fazla batarya tüketen durumlardan biridir. Çekim yoksa uçak moduna al, var olduğunda geri dön.',
      Color(0xFF9B59B6),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06060F),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                itemCount: _tips.length,
                itemBuilder: (_, i) => _TipCard(tip: _tips[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Text(
                'Batarya İpuçları',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 8),
              Text('💡', style: TextStyle(fontSize: 24)),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Bataryanı sağlıklı tut, ömrünü uzat',
            style: TextStyle(color: Colors.white38, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _Tip {
  final String emoji;
  final String title;
  final String desc;
  final Color color;
  const _Tip(this.emoji, this.title, this.desc, this.color);
}

class _TipCard extends StatelessWidget {
  final _Tip tip;
  const _TipCard({required this.tip});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: tip.color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tip.color.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(color: tip.color.withValues(alpha: 0.05), blurRadius: 12),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: tip.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tip.color.withValues(alpha: 0.25)),
              ),
              child: Center(
                child: Text(tip.emoji, style: const TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tip.title,
                    style: TextStyle(
                      color: tip.color,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    tip.desc,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
