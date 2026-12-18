import '../data/exercise_model.dart';

/// Bir egzersizin anatomik hedeflerini ve profesyonel uygulama rehberini tutan model
class ExerciseGuide {
  final String overview;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> steps;
  final List<String> proTips;
  final List<String> commonMistakes;
  final String recommendedRepRange;
  final String breathingCue;

  const ExerciseGuide({
    required this.overview,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.steps,
    required this.proTips,
    required this.commonMistakes,
    required this.recommendedRepRange,
    required this.breathingCue,
  });
}

/// Tüm egzersiz kütüphanesi (ve kullanıcının özel egzersizleri) için
/// anatomi ve biyomekanik temelli profesyonel uygulama rehberi üretir.
class ExerciseGuideEngine {
  ExerciseGuideEngine._();

  static ExerciseGuide forExercise(ExerciseModel exercise) {
    final lower = exercise.name.toLowerCase();

    // 1. Özel detaylı bileşik hareket profilleri
    if (lower.contains('bench press') && !lower.contains('close-grip')) {
      final isIncline = lower.contains('incline');
      final isDecline = lower.contains('decline');
      return ExerciseGuide(
        overview: isIncline
            ? 'Üst göğüs (klavikular baş) kaslarını öncelikli olarak hedefleyen temel üst vücut itme hareketidir.'
            : isDecline
                ? 'Alt göğüs liflerini yüksek mekanik gerilimle hedefleyen, omuz eklemine binen yükü azaltan bileşik itme hareketidir.'
                : 'Göğüs, ön omuz ve arka kol kaslarını birlikte geliştiren temel üst vücut kuvvet ve hipertrofi hareketidir.',
        primaryMuscles: [
          if (isIncline) 'Üst Göğüs (Pectoralis Major - Klavikular Baş)'
          else if (isDecline) 'Alt Göğüs (Pectoralis Major - Abdominal/Alt Lifler)'
          else 'Göğüs (Pectoralis Major - Sternal Baş)',
        ],
        secondaryMuscles: const [
          'Ön Omuz (Anterior Deltoid)',
          'Arka Kol (Triceps Brachii)',
          'Serratus Anterior & Core',
        ],
        steps: [
          'Sehpaya sırt üstü uzanın, ayaklarınızı yere sağlam basın ve kürek kemiklerinizi (skapula) geriye ve aşağıya doğru sıkıştırın.',
          'Ağırlığı omuz genişliğinden biraz daha geniş bir tutuşla kavrayın; bilekleriniz nötr ve ön kollarınız yere dik olsun.',
          'Derin bir nefes alıp gövdenizi sabitleyerek ağırlığı kontrollü biçimde (2-3 saniye) göğüs çizginize doğru indirin.',
          'Dirseklerinizi gövdenizle yaklaşık 45° açı yapacak şekilde konumlandırın; göğüste kısa bir kontrol sonrası güçlü bir şekilde yukarı itin.',
        ],
        proTips: const [
          'Kürek kemiklerinizi set boyunca sehpaya kilitli tutmak omuz sakatlığı riskini azaltır ve göğüs aktivasyonunu artırır.',
          'Ağırlığı göğüsten sektirmek yerine 1 saniyelik kontrollü duraklama (pause) uygulayarak kas gerilimini maksimize edin.',
        ],
        commonMistakes: const [
          'Dirsekleri 90° yana açmak (omuz ekleminde sıkışmaya yol açabilir).',
          'İtiş sırasında kalçayı sehpadan kaldırmak veya bilekleri geriye bükmek.',
        ],
        recommendedRepRange: '5–8 tekrar (Kuvvet) • 8–12 tekrar (Hipertrofi)',
        breathingCue: 'İndirirken nefes alın, tepeye doğru iterken nefes verin.',
      );
    }

    if (lower.contains('chest press')) {
      final isIncline = lower.contains('incline');
      final isDecline = lower.contains('decline');
      return ExerciseGuide(
        overview: isDecline
            ? 'Makine stabilitesi sayesinde alt göğüs liflerine güvenli ve yüksek yoğunluklu odaklanma sağlayan itme hareketidir.'
            : isIncline
                ? 'Üst göğüs kaslarını sabit yörüngeyle izole eden, yüksek kas gerilimi sunan makine itme hareketidir.'
                : 'Sabit hareket yörüngesi sayesinde denge ihtiyacını azaltarak doğrudan göğüs kasına odaklanmayı sağlayan makine itme hareketidir.',
        primaryMuscles: [
          if (isIncline) 'Üst Göğüs (Pectoralis Major - Üst Lifler)'
          else if (isDecline) 'Alt Göğüs (Pectoralis Major - Alt Lifler)'
          else 'Göğüs (Pectoralis Major)',
        ],
        secondaryMuscles: const [
          'Ön Omuz (Anterior Deltoid)',
          'Arka Kol (Triceps Brachii)',
        ],
        steps: [
          'Koltuk yüksekliğini tutamaçlar göğüs orta-alt hizasına gelecek şekilde ayarlayın.',
          'Sırtınızı ve başınızı mindere yaslayın, kürek kemiklerinizi geride sabitleyin.',
          'Nefes vererek kolları ileri doğru itin; tepe noktada dirsekleri tamamen kilitlemeden göğsü sıkın.',
          'Nefes alarak ağırlığı 2-3 saniyede kontrollü biçimde başlangıç noktasına geri getirin ve göğüste tam esnemeyi hissedin.',
        ],
        proTips: const [
          'Omuzlarınızı itiş sırasında öne doğru yuvarlamamaya dikkat edin; göğsü dışarıda tutun.',
          'Plakaların alt noktada birbirine çarpmasına izin vermeden sürekli gerilim (constant tension) koruyun.',
        ],
        commonMistakes: const [
          'Koltuk yüksekliğini çok alçak/yüksek ayarlayarak yükü omuzlara bindirmek.',
          'Ağırlığı hızlıca bırakıp ivme (momentum) ile itmek.',
        ],
        recommendedRepRange: '8–12 tekrar (Hipertrofi) • 12–15 tekrar (Metabolik)',
        breathingCue: 'İterken nefes verin, geri çekerken kontrollü nefes alın.',
      );
    }

    if (lower.contains('squat')) {
      return const ExerciseGuide(
        overview:
            'Alt vücut kuvvetinin ve kas kütlesinin temel taşı olan, ön bacak ve kalça kaslarını yüksek mekanik gerilimle çalıştıran bileşik harekettir.',
        primaryMuscles: [
          'Ön Bacak (Quadriceps)',
          'Kalça (Gluteus Maximus)',
        ],
        secondaryMuscles: [
          'Arka Bacak (Hamstrings)',
          'İç Bacak (Adductors)',
          'Bel ve Merkez Bölge (Erector Spinae & Core)',
        ],
        steps: [
          'Ayaklarınızı omuz genişliğinde veya biraz daha açık konumlandırın, ayak parmak uçlarınız hafifçe dışa (15–30°) baksın.',
          'Derin bir nefes alıp karın kaslarınızı sıkın (bracing) ve göğsünüzü dik tutun.',
          'Kalçayı geriye ve dizleri ayak parmak yönünde bükerek kalça kırımı diz hizasının altına inene kadar kontrollü alçalın.',
          'Tüm ayak tabanınızdan (topuk ve orta ayak) yere güçlüce iterek dik konuma yükselin.',
        ],
        proTips: [
          'Dizlerin içe çökmesini önlemek için yere vidalama hissiyle dizleri hafifçe dışa yönlendirin.',
          'Topuklarınız yerden kalkıyorsa ayak bileği mobilitesi üzerinde çalışın veya topuk yükseltici kullanın.',
        ],
        commonMistakes: [
          'Alt noktada belin aşırı yuvarlanması (butt wink) veya gövdenin fazla öne düşmesi.',
          'Yarım hareket açıklığı (half-rep) yaparak kalça ve quad gelişimini kısıtlamak.',
        ],
        recommendedRepRange: '5–8 tekrar (Kuvvet) • 8–12 tekrar (Hipertrofi)',
        breathingCue: 'İnmeden önce derin nefes alıp gövdeyi kilitleyin, yükselirken nefes verin.',
      );
    }

    if (lower.contains('deadlift') || lower.contains('rdl')) {
      final isRdl = lower.contains('romanian') ||
          lower.contains('rdl') ||
          lower.contains('stiff');
      return ExerciseGuide(
        overview: isRdl
            ? 'Kalça menteşesi (hip hinge) mekaniğiyle arka bacak ve kalça kaslarında derin eksantrik esneme yaratan temel arka zincir hareketidir.'
            : 'Vücuttaki neredeyse tüm arka zincir kaslarını aynı anda devreye sokan en güçlü bileşik çekiş hareketidir.',
        primaryMuscles: isRdl
            ? const [
                'Arka Bacak (Hamstrings)',
                'Kalça (Gluteus Maximus)',
              ]
            : const [
                'Arka Bacak (Hamstrings)',
                'Kalça (Gluteus Maximus)',
                'Bel ve Alt Sırt (Erector Spinae)',
              ],
        secondaryMuscles: const [
          'Sırt ve Trapez (Lats & Trapezius)',
          'Ön Kol ve Kavrama (Forearms)',
          'Merkez Bölge (Core)',
        ],
        steps: [
          'Ayaklarınızı kalça genişliğinde yerleştirin; barı/ağırlığı bacaklarınıza çok yakın (kaval kemiği hizasında) tutun.',
          'Sırtınızı düzleştirin, omuzları geriye çekip lat kaslarını aktive ederek gövdeyi sıkıca kilitleyin.',
          if (isRdl)
            'Dizlerinizi hafifçe kırık sabitleyin ve kalçanızı geriye iterek ağırlığı bacaklarınızı sıyıracak şekilde diz altına kadar indirin.'
          else
            'Bacaklarla yeri iterek barı düz bir dikey hat boyunca yukarı çekin ve kalçayı öne getirerek dik pozisyona kilitleyin.',
          'Tepe noktada belinizi geriye aşırı bükmeden kalçayı sıkın ve aynı kontrollü hatla ağırlığı indirin.',
        ],
        proTips: const [
          'Ağırlığı vücudunuzdan uzaklaştırmayın; bar bacaklarınıza ne kadar yakınsa beldeki tork o kadar azalır.',
          'Boynunuzu aynaya bakmak için geriye kırmayın; omurganızla nötr hizada tutun.',
        ],
        commonMistakes: const [
          'Çekiş sırasında belin kambur (fleksiyon) pozisyona geçmesi.',
          'Tepe noktada beli aşırı geriye doğru bükerek (hyperextension) omurgaya baskı yapmak.',
        ],
        recommendedRepRange: isRdl
            ? '8–12 tekrar (Hipertrofi)'
            : '3–6 tekrar (Kuvvet) • 6–8 tekrar (Hipertrofi)',
        breathingCue: 'Başlamadan önce derin karın nefesi alıp gövdeyi kilitleyin, tepe noktada nefes verin.',
      );
    }

    // 2. Kas grubu + ekipman + hareket paternine göre profesyonel genel rehber motoru
    return _buildPatternBasedGuide(exercise);
  }

  static ExerciseGuide _buildPatternBasedGuide(ExerciseModel exercise) {
    final lower = exercise.name.toLowerCase();
    final muscle = exercise.muscleGroup;
    final eq = exercise.equipment;

    // Kas grubuna göre Birincil & İkincil kas haritası
    final muscleMap = _musclesForGroup(muscle, lower);

    // Hareket paternine göre adımlar
    final isPress = lower.contains('press') ||
        lower.contains('push-up') ||
        lower.contains('dip');
    final isFly = lower.contains('fly') ||
        lower.contains('crossover') ||
        lower.contains('pec deck');
    final isPullOrRow = lower.contains('row') ||
        lower.contains('pull') ||
        lower.contains('chin-up') ||
        lower.contains('lat');
    final isCurl = lower.contains('curl');
    final isExtension = lower.contains('extension') ||
        lower.contains('pushdown') ||
        lower.contains('skull crusher') ||
        lower.contains('kickback');
    final isRaise = lower.contains('raise') || lower.contains('shrug');
    final isCore = exercise.category == ExerciseCategories.core;
    final isCardio = exercise.category == ExerciseCategories.cardio;

    if (isCardio) {
      return ExerciseGuide(
        overview:
            'Kardiyovasküler dayanıklılığı, kalori harcamasını ve iş kapasitesini artıran kondisyon egzersizidir ($eq).',
        primaryMuscles: muscleMap.$1,
        secondaryMuscles: muscleMap.$2,
        steps: const [
          'İlk 3–5 dakika düşük tempoda ısınarak eklemleri ve kalp ritmini hazırlayın.',
          'Hedeflediğiniz antrenman tipine göre sabit tempo (LISS) veya aralıklı yüksek yoğunluk (HIIT) ritmine geçin.',
          'Duruşunuzu dik, omuzlarınızı rahat ve nefes ritminizi kontrollü tutun.',
          'Bitirişte 2–3 dakika düşük tempoda soğuma yaparak nabzınızı kademeli düşürün.',
        ],
        proTips: const [
          'Kuvvet antrenmanının kalitesini korumak için yoğun kardiyoyu ağırlık idmanı sonrasına veya ayrı günlere planlayın.',
          'Nefes kontrolünü kaybetmeden sürdürebileceğiniz hedef nabız bölgesini koruyun.',
        ],
        commonMistakes: const [
          'Isınmadan doğrudan maksimum tempoya çıkmak.',
          'Makine tutamaçlarına aşırı yaslanarak postürü bozmak.',
        ],
        recommendedRepRange: '15–45 dk (Sabit Tempo) • 10–20 dk (HIIT)',
        breathingCue: 'Ritimli, burundan derin alıp ağızdan vererek düzenli solunum sürdürün.',
      );
    }

    if (isCore) {
      return ExerciseGuide(
        overview:
            'Omurga stabilitesini ve merkez bölge (core) kuvvetini geliştiren hedef odaklı karın egzersizidir ($eq).',
        primaryMuscles: muscleMap.$1,
        secondaryMuscles: muscleMap.$2,
        steps: const [
          'Başlangıç pozisyonunu alın ve bel boşluğunuzu kontrol altına almak için karın kaslarınızı hafifçe kasın.',
          'Hareketi ivme almadan, tamamen karın/yan karın kaslarını sıkarak gerçekleştirin.',
          'Tepe kasılma noktasında 1 saniye duraklayıp tüm havayı kontrollü vererek kasılmayı derinleştirin.',
          'Yavaş ve kontrollü şekilde başlangıç pozisyonuna dönün.',
        ],
        proTips: const [
          'Boynunuzu ellerinizle öne çekmek yerine bakışlarınızı sabit tutun ve göğüs kafesini pelvise yaklaştırmaya odaklanın.',
          'Tekrar sayısından çok her tekrardaki kas kasılma kalitesine öncelik verin.',
        ],
        commonMistakes: const [
          'Kalça fleksörlerini aşırı devreye sokarak belde ağrı oluşturmak.',
          'Hareketi çok hızlı ve sallanarak yapmak.',
        ],
        recommendedRepRange: '12–20 tekrar veya 30–60 sn (İzometrik)',
        breathingCue: 'Kasılma anında nefesinizi tamamen verin, açılırken nefes alın.',
      );
    }

    final List<String> steps;
    final List<String> tips;
    final List<String> mistakes;
    final String repRange;
    final String breathing;

    if (isFly) {
      steps = [
        'Ekipmanı ($eq) göğüs/omuz hizanıza göre ayarlayın ve gövdenizi sabit tutun.',
        'Dirseklerinizi çok hafif kırık (10–15°) sabitleyerek kollarınızı kontrollü biçimde yana açın.',
        'Hedef kasta derin ama güvenli bir esneme hissettiğiniz noktada hareketi tersine çevirin.',
        'Kolları geniş bir yay çizerek ortada birleştirin ve 1 saniye sıkıştırma (squeeze) uygulayın.',
      ];
      tips = const [
        'Dirsek açısını set boyunca sabit tutun; hareketi bir press hareketine dönüştürmeyin.',
        'Aşırı ağır kilolar yerine tam hareket açıklığı ve kas-zihin bağlantısına odaklanın.',
      ];
      mistakes = const [
        'Omuzları öne yuvarlamak veya kolları arkaya fazla açıp ön omuz kapsülünü zorlamak.',
        'Gövdeyi sallayarak ivme kullanmak.',
      ];
      repRange = '10–15 tekrar (Hipertrofi & İzolasyon)';
      breathing = 'Kolları birleştirirken nefes verin, açarken nefes alın.';
    } else if (isPullOrRow) {
      steps = [
        'Tutamaç veya barı ($eq) sağlamca kavrayın, göğsünüzü dik ve omurganızı nötr pozisyonda sabitleyin.',
        'Çekişi kollarınızdan önce kürek kemiklerinizi (skapula) geriye/aşağıya çekerek başlatın.',
        'Dirseklerinizi gövdenize doğru çekerek sırt kaslarınızda tam kasılmayı hissedin ve 1 saniye tutun.',
        'Ağırlığı 2-3 saniyede kontrollü bırakarak sırt kaslarınızda tam esneme (stretch) elde edin.',
      ];
      tips = const [
        'Ellerinizi birer kanca gibi düşünün ve ağırlığı dirseklerinizle çekmeye odaklanın.',
        'Alt/uzama fazında omuzların kontrollü biçimde öne/yukarı uzamasına izin verin.',
      ];
      mistakes = const [
        'Gövdeyi geriye aşırı yatırarak ağırlığı bel ve ivmeyle çekmek.',
        'Sadece kollarla çekip sırt kasılmasını kaçırmak.',
      ];
      repRange = '8–12 tekrar (Hipertrofi) • 6–8 tekrar (Kuvvet)';
      breathing = 'Kendinize çekerken nefes verin, uzatırken nefes alın.';
    } else if (isCurl) {
      steps = [
        'Ayakta veya oturarak ($eq) dik durun; dirseklerinizi gövdenizin yanında sabitleyin.',
        'Avuç içlerinizi tutuş tipine göre konumlandırıp ağırlığı kontrollü biçimde yukarı kaldırın.',
        'Tepe noktada hedef kası 1 saniye boyunca bilinçli olarak sıkın.',
        'Ağırlığı 2-3 saniyede yavaşça indirerek alt noktada tam uzama sağlayın.',
      ];
      tips = const [
        'Dirsekleri öne veya geriye sallamadan sabit tutmak izole kas gelişimini maksimize eder.',
        'Bileklerinizi nötr ve düz tutarak ön kol/bilek zorlanmasını önleyin.',
      ];
      mistakes = const [
        'Belden ivme alarak (swing) ağırlığı savurmak.',
        'İndirme (eksantrik) fazını yerçekimine bırakıp kontrolsüz düşürmek.',
      ];
      repRange = '8–12 tekrar • 12–15 tekrar (İzolasyon)';
      breathing = 'Kaldırırken nefes verin, indirirken nefes alın.';
    } else if (isExtension) {
      steps = [
        'Ekipmanı ($eq) ayarlayın, üst kollarınızı/bacaklarınızı eksen etrafında sabit tutun.',
        'Hedef kası tamamen kasana kadar eklemi kontrollü biçimde açın/uzatın.',
        'Tepe kasılma noktasında 1 saniye duraklayarak gerilimi hissedin.',
        'Ağırlığı yavaşça başlangıç pozisyonuna geri getirerek tam esneme yakalayın.',
      ];
      tips = const [
        'Üst kolu veya kalçayı hareket ettirmeden yalnızca hedef eklemin çalışmasına odaklanın.',
        'Kablo veya makinede ağırlık plakalarının birbirine çarpmasını engelleyin.',
      ];
      mistakes = const [
        'Aşırı ağır kilo seçip gövde ağırlığıyla itmek.',
        'Hareket açıklığının sadece üst yarısını yapmak.',
      ];
      repRange = '10–15 tekrar (Hipertrofi & İzolasyon)';
      breathing = 'Ağırlığı iterken/uzatırken nefes verin, geri dönerken nefes alın.';
    } else if (isRaise) {
      steps = [
        'Gövdenizi dik tutun ve karın kaslarınızı hafifçe sıkarak ($eq) başlangıç pozisyonunu alın.',
        'Ağırlığı ivme almadan hedef kasın çalışma çizgisi boyunca kontrollü biçimde yükseltin.',
        'Tepe noktada kısa bir duraklama (0.5–1 sn) ile kas aktivasyonunu zirveye çıkarın.',
        'Ağırlığı yavaşça (2-3 sn) başlangıç noktasına indirin.',
      ];
      tips = const [
        'Omuz kaldırma hareketlerinde trapezlerin devreye girmesini azaltmak için omuzları kulaklardan uzak tutun.',
        'Baldır (calf) hareketlerinde en alt noktada 1–2 saniye esneme beklemesi yapmak gelişimi ciddi oranda artırır.',
      ];
      mistakes = const [
        'Gövdeyi sallayarak ağırlığı yukarı savurmak.',
        'Aşırı yüksek ağırlıkla hareket açıklığını yarım bırakmak.',
      ];
      repRange = '12–20 tekrar (İzolasyon & Metabolik Stres)';
      breathing = 'Yükseltirken nefes verin, indirirken nefes alın.';
    } else if (isPress) {
      steps = [
        'Ekipmanı ($eq) ve vücut pozisyonunuzu simetrik biçimde ayarlayın, merkez bölgenizi (core) sıkın.',
        'Ağırlığı kontrollü biçimde indirerek hedef kasta tam esneme oluşturun.',
        'Eklem hizanızı bozmadan güçlü ve akıcı bir şekilde itişi tamamlayın.',
        'Tepe noktada eklemleri sertçe kilitlemeden kas gerilimini koruyarak sonraki tekrara geçin.',
      ];
      tips = const [
        'Ayak ve sırt temas noktalarınızı set boyunca sabit tutarak güç aktarımını artırın.',
        'İndirme fazını 2–3 saniye tutarak kontrollü mekanik gerilim sağlayın.',
      ];
      mistakes = const [
        'İtiş sırasında beli aşırı çukurlaştırmak veya omuzları yukarı çekmek.',
        'Ağırlığı alt noktadan sektirerek kaldırmak.',
      ];
      repRange = '6–10 tekrar (Kuvvet/Hipertrofi) • 8–12 tekrar';
      breathing = 'İndirirken nefes alın, iterken nefes verin.';
    } else {
      steps = [
        'Ekipmanı ($eq) vücut ölçülerinize uygun biçimde konumlandırın ve güvenli duruş alın.',
        'Merkez bölgenizi (core) sabitleyerek hedef kas grubunu aktive edin.',
        'Hareketi tam açıklıkta, kontrollü hızda ve ivmesiz gerçekleştirin.',
        'Eksantrik (geri dönüş) fazını 2–3 saniyede yavaşça tamamlayarak gerilimi koruyun.',
      ];
      tips = const [
        'Her sette ağırlığı artırmadan önce hareket formunun ve tam açıklığın kusursuz olduğundan emin olun.',
        'Hafif ısınma setleri ile eklemleri ve sinir sistemini ana setlere hazırlayın.',
      ];
      mistakes = const [
        'Kontrolsüz hız ve ivme kullanarak hedef kastan yük çalmak.',
        'Hareket açıklığını kısaltmak veya nefesini set boyunca tutmak.',
      ];
      repRange = '8–12 tekrar (Hipertrofi)';
      breathing = 'Zorlanma (kaldırma) fazında nefes verin, indirme fazında nefes alın.';
    }

    return ExerciseGuide(
      overview:
          '${exercise.name}, $muscle bölgesini öncelikli olarak hedefleyen ($eq) etkili bir ${exercise.category.toLowerCase()} hareketidir.',
      primaryMuscles: muscleMap.$1,
      secondaryMuscles: muscleMap.$2,
      steps: steps,
      proTips: tips,
      commonMistakes: mistakes,
      recommendedRepRange: repRange,
      breathingCue: breathing,
    );
  }

  static (List<String>, List<String>) _musclesForGroup(
    String muscleGroup,
    String lowerName,
  ) {
    switch (muscleGroup) {
      case MuscleGroups.chest:
        return (
          const ['Göğüs (Pectoralis Major)'],
          const ['Ön Omuz (Anterior Deltoid)', 'Arka Kol (Triceps Brachii)'],
        );
      case MuscleGroups.back:
        return (
          const ['Kanat ve Üst Sırt (Latissimus Dorsi & Rhomboids)'],
          const ['Arka Omuz (Rear Deltoid)', 'Biceps & Ön Kol', 'Orta Trapez'],
        );
      case MuscleGroups.traps:
        return (
          const ['Üst ve Orta Trapez (Trapezius)'],
          const ['Levator Scapulae', 'Ön Kol (Kavrama Kasları)'],
        );
      case MuscleGroups.lowerBack:
        return (
          const ['Bel / Alt Sırt (Erector Spinae)'],
          const ['Kalça (Glutes)', 'Arka Bacak (Hamstrings)', 'Core'],
        );
      case MuscleGroups.shoulders:
        if (lowerName.contains('lateral')) {
          return (
            const ['Yan Omuz (Lateral Deltoid)'],
            const ['Üst Trapez', 'Supraspinatus'],
          );
        }
        if (lowerName.contains('reverse') ||
            lowerName.contains('rear') ||
            lowerName.contains('face pull')) {
          return (
            const ['Arka Omuz (Posterior Deltoid)'],
            const ['Rhomboids', 'Orta Trapez', 'Rotator Cuff'],
          );
        }
        return (
          const ['Ön ve Yan Omuz (Anterior & Lateral Deltoid)'],
          const ['Arka Kol (Triceps)', 'Üst Trapez', 'Core'],
        );
      case MuscleGroups.biceps:
        return (
          const ['Ön Kol / Pazı (Biceps Brachii & Brachialis)'],
          const ['Ön Kol (Brachioradialis)', 'Ön Omuz (Stabilizatör)'],
        );
      case MuscleGroups.triceps:
        return (
          const ['Arka Kol (Triceps Brachii - Uzun, Yan ve Medial Baş)'],
          const ['Ön Omuz (Stabilizatör)', 'Göğüs (İtiş Varyasyonlarında)'],
        );
      case MuscleGroups.forearms:
        return (
          const ['Ön Kol Fleksör ve Ekstansörleri (Forearms)'],
          const ['Brachioradialis', 'Kavrama Kasları'],
        );
      case MuscleGroups.quads:
        if (lowerName.contains('adduction')) {
          return (
            const ['İç Bacak (Hip Adductors)'],
            const ['Kalça Stabilizatörleri', 'Core'],
          );
        }
        return (
          const ['Ön Bacak (Quadriceps Femoris)'],
          const ['Kalça (Glutes)', 'Arka Bacak (Hamstrings)', 'Core'],
        );
      case MuscleGroups.hamstrings:
        return (
          const ['Arka Bacak (Hamstrings)'],
          const ['Kalça (Glutes)', 'Alt Sırt', 'Baldır (Gastrocnemius)'],
        );
      case MuscleGroups.glutes:
        return (
          const ['Kalça (Gluteus Maximus, Medius & Minimus)'],
          const ['Arka Bacak (Hamstrings)', 'Ön Bacak (Quads)', 'Core'],
        );
      case MuscleGroups.calves:
        return (
          const ['Baldır (Gastrocnemius & Soleus)'],
          const ['Tibialis Anterior', 'Ayak Bileği Stabilizatörleri'],
        );
      case MuscleGroups.abs:
        return (
          const ['Karın Kasları (Rectus Abdominis)'],
          const ['Transverse Abdominis', 'Kalça Fleksörleri'],
        );
      case MuscleGroups.obliques:
        return (
          const ['Yan Karın (Internal & External Obliques)'],
          const ['Rectus Abdominis', 'Transverse Abdominis', 'Alt Sırt'],
        );
      case MuscleGroups.fullBody:
        return (
          const ['Tüm Vücut (Bacak, Kalça, Sırt, Omuz ve Core)'],
          const ['Kardiyovasküler Sistem', 'Stabilizatör Kas Grupları'],
        );
      case MuscleGroups.cardio:
        return (
          const ['Kardiyovasküler Sistem (Kalp & Akciğer Dayanıklılığı)'],
          const ['Alt Vücut (Quads, Hamstrings, Calves)', 'Core'],
        );
      default:
        return (
          [muscleGroup],
          const ['Yardımcı Stabilizatör Kaslar', 'Merkez Bölge (Core)'],
        );
    }
  }
}
