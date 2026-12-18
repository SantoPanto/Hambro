import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

/// Sıkça Sorulan Sorular (FAQ), Terimler Sözlüğü ve Hambro Kullanım Rehberi Ekranı
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FAQ • Spor Terimleri & Kullanım Rehberi'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            key: const Key('faq_list_view'),
            padding: const EdgeInsets.fromLTRB(
              AppSizes.p16,
              AppSizes.p12,
              AppSizes.p16,
              96,
            ),
            children: const [
              // 1. Toplam Hacim (Volume)
              _FaqSectionCard(
                cardKey: Key('faq_volume_card'),
                icon: Icons.scale_rounded,
                iconColor: AppColors.primary,
                title: '"Toplam Hacim" Nedir ve Orada Yazan Kilo Neyi İfade Eder?',
                subtitle: 'Ağırlık × Tekrar × Set formülüyle toplam mekanik iş',
                initiallyExpanded: true,
                body:
                    'Toplam Hacim (Volume), bir antrenmanda, günde veya belirli bir kas grubunda kaldırdığınız toplam tonajı (kilo cinsinden toplam işi) ifade eder.\n\n'
                    'Formül:  Toplam Hacim = Ağırlık (kg) × Tekrar Sayısı × Set Sayısı\n\n'
                    'Örnek Hesaplama:\n'
                    '• Bench Press hareketinde 80 kg ile 3 set × 10 tekrar yaptıysanız:\n'
                    '  80 kg × 10 tekrar × 3 set = 2.400 kg Toplam Hacim elde edersiniz.\n\n'
                    'Neden Önemlidir?\n'
                    'Kas gelişimi (hipertrofi) ve kuvvet artışının en güvenilir göstergelerinden biri, zaman içinde toplam hacminizi kontrollü biçimde artırabilmektir. '
                    'Ana Ekrandaki Isı Haritası (Heatmap) renk yoğunluğu ve Analiz sekmesindeki Kas Grubu Hacim Grafikleri bu değer üzerinden hesaplanır. '
                    'Lbs (pound) ile girdiğiniz setler istatistik tutarlılığı için arka planda otomatik olarak kilogram (kg) cinsine çevrilerek hacme eklenir.',
              ),
              SizedBox(height: AppSizes.p12),

              // 2. Set ve Tekrar (Reps)
              _FaqSectionCard(
                cardKey: Key('faq_sets_reps_card'),
                icon: Icons.repeat_rounded,
                iconColor: AppColors.accent,
                title: 'Set ve Tekrar (Reps) Ne Demektir?',
                subtitle: 'Antrenman planlamasının temel yapı taşları',
                body:
                    '• Tekrar (Rep): Bir egzersizi başlangıç pozisyonundan bitiş pozisyonuna kadar eksiksiz biçimde 1 kez yapmanızdır. '
                    '(Örneğin barı göğsünüze indirip tekrar yukarı itmeniz 1 tekrardır.)\n\n'
                    '• Set: Dinlenmeden art arda yaptığınız tekrarlar grubudur. '
                    'Örneğin "3 Set × 10 Tekrar" ifadesi; 10 tekrar yapıp dinlenmeniz ve bu döngüyü toplam 3 kez tekrarlamanız anlamına gelir.\n\n'
                    'Hedefe Göre Genel Tekrar Aralıkları:\n'
                    '• 1–5 Tekrar: Maksimal kuvvet ve sinir sistemi gücü\n'
                    '• 6–12 Tekrar: Kas kütlesi artışı (Hipertrofi)\n'
                    '• 12–20+ Tekrar: Kas dayanıklılığı ve metabolik stres',
              ),
              SizedBox(height: AppSizes.p12),

              // 3. RPE ve RIR Değerleri
              _FaqSectionCard(
                cardKey: Key('faq_rpe_rir_card'),
                icon: Icons.speed_rounded,
                iconColor: AppColors.warning,
                title: 'RPE ve RIR Değerleri Nedir?',
                subtitle: 'Setin zorluk derecesini (1–10) ve cepte kalan tekrarı ölçme',
                body:
                    'RPE (Rate of Perceived Exertion / Algılanan Zorluk Derecesi), tamamladığınız bir setin sizi 1 ile 10 arasında ne kadar zorladığını puanlamanızı sağlar.\n\n'
                    'RIR (Reps in Reserve / Cepte Kalan Tekrar) ise o seti bitirdiğinizde düzgün formla kaç tekrar daha yapabileceğinizi ifade eder:  RIR = 10 − RPE\n\n'
                    'Pratik RPE / RIR Rehberi:\n'
                    '• RPE 10 (0 RIR): Maksimum efor, 1 tekrar daha çıkmaz (tükeniş).\n'
                    '• RPE 9 (1 RIR): Çok zor, cepte yalnızca 1 tekrar kaldı.\n'
                    '• RPE 8 (2 RIR): Zorlayıcı ama kontrollü, cepte 2 tekrar var (hipertrofi için ideal bölge).\n'
                    '• RPE 7 (3 RIR): Orta-zor seviye, cepte 3 tekrar var.\n'
                    '• RPE 6 ve altı (4+ RIR): Isınma veya hafif teknik çalışma setleri.\n\n'
                    'Hambro\'da her setin altındaki RPE kaydırıcısını kullanarak zorluk puanı girebilirsiniz; Progressive Overload motoru bir sonraki idman hedefini önerirken bu puanları da dikkate alır.',
              ),
              SizedBox(height: AppSizes.p12),

              // 4. 1RM ve Progressive Overload
              _FaqSectionCard(
                cardKey: Key('faq_1rm_overload_card'),
                icon: Icons.trending_up_rounded,
                iconColor: Color(0xFFA855F7),
                title: '1RM (One Rep Max) ve Aşamalı Yüklenme (Progressive Overload) Nedir?',
                subtitle: 'Kuvvet tahmini ve akıllı ağırlık/tekrar artışı önerileri',
                body:
                    '• 1RM (One Rep Max): Bir harekette tek bir seferde kaldırabileceğiniz tahmini maksimum ağırlıktır. '
                    'Ağır tek tekrar denemesi yapmadan güvenle kuvvet gelişiminizi izlemek için Analiz sekmesinde bilimsel formüllerle otomatik hesaplanır.\n\n'
                    '• Progressive Overload (Aşamalı Yüklenme): Kasların büyümeye devam etmesi için zamanla daha fazla uyaran verilmesidir. '
                    'Hambro önceki antrenman verilerinizi ve RPE puanınızı analiz ederek idman sırasında "+2.5 kg artırmalısın" veya "+1 tekrar yapmalısın" şeklinde akıllı hedefler önerir.',
              ),
              SizedBox(height: AppSizes.p12),

              // 5. Epley ve Brzycki Formülleri (Detaylı)
              _FaqSectionCard(
                cardKey: Key('faq_epley_brzycki_card'),
                icon: Icons.functions_rounded,
                iconColor: AppColors.accent,
                title: 'Analiz Kısmındaki "Epley" ve "Brzycki" Formülleri Nedir?',
                subtitle: '1RM hesaplama formülleri, matematiksel farkları ve hangisini seçmelisiniz?',
                body:
                    'Spor salonunda gerçek 1RM (tek tekrarda kaldırabileceğiniz maksimum kilo) testi yapmak yüksek sakatlık riski ve yoğun yorgunluk oluşturur. '
                    'Analiz sekmesindeki Epley ve Brzycki formülleri, normal antrenman setlerinizde kaldırdığınız ağırlık ve tekrar sayısından 1RM değerinizi güvenli şekilde tahmin eden en yaygın iki bilimsel yöntemdir.\n\n'
                    '1) Epley Formülü (Boyd Epley, 1985):\n'
                    '• Formül:  1RM = Ağırlık × (1 + Tekrar / 30)\n'
                    '• Ne Anlama Gelir? Her ek tekrarın maksimum kapasiteye doğrusal (lineer) bir yüzde eklediğini varsayar. Özellikle orta ve yüksek tekrar aralıklarında (6–15 tekrar) dengeli sonuçlar verir.\n'
                    '• Örnek (100 kg × 5 tekrar):  100 × (1 + 5 / 30) = 116.7 kg\n'
                    '• Örnek (80 kg × 10 tekrar):  80 × (1 + 10 / 30) = 106.7 kg\n\n'
                    '2) Brzycki Formülü (Matt Brzycki, 1993):\n'
                    '• Formül:  1RM = Ağırlık × (36 / (37 − Tekrar))\n'
                    '• Ne Anlama Gelir? Tekrar sayısı arttıkça yorgunluk etkisini doğrusal olmayan şekilde hesaba katar. Düşük ve orta tekrar aralıklarında (2–10 tekrar) daha temkinli (gerçekçi alt sınır) tahminler sunmasıyla bilinir.\n'
                    '• Örnek (100 kg × 5 tekrar):  100 × (36 / 32) = 112.5 kg\n'
                    '• Örnek (80 kg × 10 tekrar):  80 × (36 / 27) = 106.7 kg\n\n'
                    'Hangisini Kullanmalıyım?\n'
                    '• Ağır kuvvet setleri (3–8 tekrar) yapıyorsanız Brzycki formülü genellikle daha gerçekçi ve güvenli bir tahmin verir.\n'
                    '• Hipertrofi ağırlıklı (8–12+ tekrar) çalışıyorsanız Epley formülü daha dengeli bir çizgi sunar.\n'
                    '• En önemlisi seçtiğiniz formülü sabit tutarak grafikteki uzun vadeli artış trendini izlemektir.',
              ),
              SizedBox(height: AppSizes.p12),

              // 6. Uygulamanın Genel Kullanım Rehberi
              _FaqSectionCard(
                cardKey: Key('faq_usage_guide_card'),
                icon: Icons.menu_book_rounded,
                iconColor: AppColors.primary,
                title: 'Hambro Uygulaması Nasıl Kullanılır? (Genel Rehber)',
                subtitle: 'Başlangıçtan ileri düzey analize adım adım kullanım',
                initiallyExpanded: true,
                body:
                    'Hambro tamamen çevrimdışı çalışan, spor salonunda en az dokunuşla veri girmeniz için tasarlanmış kişisel spor takip uygulamanızdır:\n\n'
                    '1. Egzersizler Sekmesi (Kütüphane & Hareket Rehberi):\n'
                    '   170+ hazır egzersizi kategori, kas grubu ve ekipmana göre filtreleyin. Herhangi bir hareketin üzerine tıklayarak hangi birincil/ikincil kasları çalıştırdığını ve adım adım nasıl yapıldığını inceleyin. Dilerseniz "Özel Egzersiz" butonuyla kendi hareketinizi ekleyin.\n\n'
                    '2. Şablonlar (Routines) Sekmesi:\n'
                    '   Sürekli aynı hareketleri tek tek seçmemek için "Push", "Pull", "Bacak Günü" gibi şablonlar oluşturun. Şablon oluştururken veya düzenlerken hareket sırasını değiştirebilir, her hareket için kg/lbs birimi ile başlangıç Ağırlık / Tekrar / RPE değerlerini ve şablona özel Dinlenme Süresini (en fazla 10 dk) ayarlayabilirsiniz.\n\n'
                    '3. Antrenman Sekmesi (Canlı Oturum & Geçmiş Kayıt):\n'
                    '   • Canlı Antrenman: "Boş Antrenmana Başla" veya kayıtlı bir şablonunuzla tek tuşla başlayın. Önceki idman verileriniz kutucuklarda silik metin (placeholder) olarak görünür. Bir seti tamamladığınızda (✓) şablona özel Dinlenme Süresi otomatik başlar; "Dinlenmeyi Bitir" ile dilediğiniz an kapatabilirsiniz.\n'
                    '   • Şablon Güncelleme: Şablonla yaptığınız idmanda ağırlık/tekrar/hareket değiştirdiyseniz "Bitir" dediğinizde değişikliklerin şablona kaydedilip kaydedilmeyeceği sorulur.\n'
                    '   • Önceden Yapılmış Antrenman Gir: Geçmiş bir günde yaptığınız idmanı kronometre ve dinlenme sayacı olmadan sisteme işleyebilirsiniz.\n'
                    '   • Geçmiş Antrenmanlar: Eski idmanlarınızı set/kilo/tekrar/RPE detaylarıyla görüntüleyebilir veya çöp kutusu ikonuyla tüm istatistiklerden kalıcı olarak silebilirsiniz.\n\n'
                    '4. Ana Ekran (Isı Haritası) & Analiz Sekmesi:\n'
                    '   Ana ekrandaki GitHub tarzı Isı Haritasından hangi gün ne kadar hacim kaldırdığınızı izleyin. Analiz sekmesinden yazı ile egzersiz arayarak 1RM gelişim grafiğinizi, haftalık kas grubu tonaj dağılımınızı ve vücut ağırlığı korelasyonunuzu takip edin.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqSectionCard extends StatelessWidget {
  final Key? cardKey;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String body;
  final bool initiallyExpanded;

  const _FaqSectionCard({
    this.cardKey,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.body,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      key: cardKey,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: ThemeData.dark().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(
            horizontal: AppSizes.p16,
            vertical: AppSizes.p8,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppSizes.p16,
            0,
            AppSizes.p16,
            AppSizes.p20,
          ),
          iconColor: AppColors.primary,
          collapsedIconColor: AppColors.textSecondary,
          leading: Container(
            padding: const EdgeInsets.all(AppSizes.p8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          children: [
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: AppSizes.p12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                body,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.55,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
